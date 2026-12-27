#!/usr/bin/env bash
# Builds olcrtc, the engine Sora does not ship with: the app downloads it when a
# server needs it. The upstream is archived and has no binary releases, so its
# source is pinned here, unchanged, and verified before Go touches it.
#
#   packaging/plugins/olcrtc.sh source <empty destination>
#   packaging/plugins/olcrtc.sh revision
#   packaging/plugins/olcrtc.sh desktop <linux|windows|darwin> <amd64|arm64|arm|mipsle> <output directory>
#   packaging/plugins/olcrtc.sh android <arm64|arm|amd64> <output directory>
#   packaging/plugins/olcrtc.sh sign <directory>
#
# arm and mipsle are the routers with OpenWrt, linux only.
# android signs with SORA_ANDROID_KEYSTORE, SORA_ANDROID_KEY_ALIAS and
# SORA_ANDROID_KEY_PASSWORD_FILE, the key of the app itself: the app takes the
# program of no other package. sign needs SORA_SIGNING_KEY, the team key.
set -euo pipefail

revision=f3ad8fb7c0d0fa981423f83269526fa94077c23d
digest=3a9d5af88f5d74daefab96e8d642409946be79fc89f35587c1b74722ca2c3a4f
toolchain=go1.27.3
package=io.github.levvs_one.sora.olcrtc
root=$(cd "$(dirname "$0")/../.." && pwd)
command=${1:?source, revision, desktop, android or sign}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

lay_source() { # destination
	curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$work/source.tar.gz" \
		"https://codeload.github.com/openlibrecommunity/olcrtc/tar.gz/$revision"
	echo "$digest  $work/source.tar.gz" | sha256sum --check --quiet --strict
	mkdir -p "$1"
	tar --extract --gzip --file "$work/source.tar.gz" --directory "$1" --strip-components=1
}

manifest() { # program: what the core compares the program with before it runs it
	printf '{"Revision":"%s","SHA256":"%s"}\n' "$revision" "$(sha256sum "$1" | cut -d' ' -f1)"
}

case "$command" in
source) lay_source "${2:?destination}" ;;
revision) echo "$revision" ;;
desktop)
	system=${2:?linux, windows or darwin} arch=${3:?architecture} out=${4:?output directory}
	name=olcrtc
	[[ $system != windows ]] || name=olcrtc.exe
	mkdir -p "$out" "$work/plugin"
	lay_source "$work/source"
	(cd "$work/source" && GOTOOLCHAIN=$toolchain CGO_ENABLED=0 GOOS=$system GOARCH=$arch GOARM=7 GOMIPS=softfloat \
		go build -mod=readonly -trimpath -buildvcs=false -ldflags='-s -w -buildid=' -o "$work/plugin/$name" ./cmd/olcrtc)
	manifest "$work/plugin/$name" >"$work/plugin/$name.json"
	cp "$work/source/LICENSE" "$work/plugin/olcrtc.LICENSE"
	tar --create --directory "$work/plugin" --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner --format=ustar \
		"$name" "$name.json" olcrtc.LICENSE | gzip -9 --no-name >"$out/sora-olcrtc-$system-$arch.tar.gz"
	;;
android)
	arch=${2:?architecture} out=${3:?output directory}
	: "${SORA_ANDROID_KEYSTORE:?release keystore}" "${SORA_ANDROID_KEY_ALIAS:?key alias}" "${SORA_ANDROID_KEY_PASSWORD_FILE:?password file}"
	case "$arch" in
	arm64) abi=arm64-v8a target=aarch64-linux-android24 ;;
	arm) abi=armeabi-v7a target=armv7a-linux-androideabi24 ;;
	amd64) abi=x86_64 target=x86_64-linux-android24 ;;
	*)
		echo "no architecture $arch" >&2
		exit 1
		;;
	esac
	tools=$(find "${ANDROID_HOME:?}/build-tools" -mindepth 1 -maxdepth 1 | sort -V | tail -1)
	platform=$(find "$ANDROID_HOME/platforms" -mindepth 1 -maxdepth 1 | sort -V | tail -1)
	clang=$(find "$ANDROID_HOME/ndk" -name "$target-clang" | sort -V | tail -1)
	mkdir -p "$out" "$work/apk/lib/$abi" "$work/assets"
	lay_source "$work/source"
	# anet, its way around Android hiding the interface list from apps, links into
	# the net package and needs the linker check off.
	(cd "$work/source" && GOTOOLCHAIN=$toolchain GOOS=android GOARCH=$arch CGO_ENABLED=1 CC="$clang" \
		go build -mod=readonly -trimpath -buildvcs=false -ldflags '-s -w -buildid= -checklinkname=0' \
		-o "$work/apk/lib/$abi/libolcrtc.so" ./cmd/olcrtc)
	manifest "$work/apk/lib/$abi/libolcrtc.so" >"$work/assets/olcrtc.json"
	cp "$work/source/LICENSE" "$work/assets/olcrtc.LICENSE"
	"$tools/aapt2" compile --dir "$root/packaging/plugins/android/res" -o "$work/res.zip"
	"$tools/aapt2" link -I "$platform/android.jar" --manifest "$root/packaging/plugins/android/AndroidManifest.xml" \
		--rename-manifest-package "$package" --version-code 1 --version-name "${revision:0:12}" \
		-A "$work/assets" -o "$work/bare.apk" "$work/res.zip"
	(cd "$work/apk" && zip -q -r -X "$work/bare.apk" lib)
	"$tools/zipalign" -p 4 "$work/bare.apk" "$work/aligned.apk"
	"$tools/apksigner" sign --ks "$SORA_ANDROID_KEYSTORE" --ks-key-alias "$SORA_ANDROID_KEY_ALIAS" \
		--ks-pass "file:$SORA_ANDROID_KEY_PASSWORD_FILE" --out "$out/sora-olcrtc-android-$abi.apk" "$work/aligned.apk"
	rm -f "$out/sora-olcrtc-android-$abi.apk.idsig"
	;;
sign) # the roles are those of core/plugin and app/lib/src/plugins.dart
	directory=${2:?directory}
	: "${SORA_SIGNING_KEY:?path to the release signing key}"
	(cd "$root/tools/sora-ext" && go build -o "$work/sora-ext" ./cmd/sora-ext)
	for file in "$directory"/sora-olcrtc-*; do
		target=$(basename "$file")
		target=${target#sora-olcrtc-}
		case "$target" in
		*.minisig) continue ;;
		*.tar.gz) target=${target%.tar.gz} ;;
		*.apk) target=${target%.apk} ;;
		esac
		"$work/sora-ext" sign-file --key "$SORA_SIGNING_KEY" --role "plugin:olcrtc:$revision:$target" "$file"
	done
	;;
*)
	echo "no command $command" >&2
	exit 1
	;;
esac
