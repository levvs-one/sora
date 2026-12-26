#!/usr/bin/env bash
# Builds sora-core and lays out the engines the Android app ships. Android only
# runs files from an app's native library directory, so each one goes there as
# lib<name>.so; the geo databases go into the assets.
#
#   packaging/android/natives.sh <arm64|arm|amd64>...
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
lock="$root/packaging/engines/engines.lock"
sdk=${ANDROID_HOME:?ANDROID_HOME must point at the Android SDK}
ndk=${ANDROID_NDK_HOME:-$sdk/ndk/$(ls "$sdk/ndk" | sort -V | tail -1)}
clang="$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin"
jni="$root/app/android/app/src/main/jniLibs"
geo="$root/app/android/app/src/main/assets/geo"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fetch() { # engine arch destination
	local digest url
	read -r _ _ digest url < <(awk -v e="$1" -v a="$2" '$1 == e && $2 == a' "$lock")
	[[ -n "$url" ]] || { echo "engines.lock: no $1 for $2" >&2; exit 1; }
	curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$3" "$url"
	echo "$digest  $3" | sha256sum --check --quiet --strict
}

# The upstream Android binary reads /data/system/packages.xml before it opens
# the adapter, which only root can do. The cmfa tag, the one its Android app
# builds with, leaves that out. The tag also closes the controller API the core
# drives, so that one file goes. The source carries Sora's REALITY patch, like
# every other platform's build.
build_mihomo() { # arch clang output
	local toolchain
	if [[ ! -d "$work/mihomo-source" ]]; then
		mihomo_version=$(bash "$root/packaging/engines/mihomo-source.sh" "$work/mihomo-source")
		rm "$work/mihomo-source/hub/route/patch_android.go"
		cp "$root/packaging/android/mihomo-owner.go" "$work/mihomo-source/listener/sing_tun/owner_sora.go"
		patch --directory "$work/mihomo-source" --strip 1 --forward --quiet <"$root/packaging/android/mihomo-owner.patch"
	fi
	toolchain=$(awk '$1 == "mihomo" && $2 == "toolchain" { print $3 }' "$lock")
	(
		cd "$work/mihomo-source"
		GOTOOLCHAIN=$toolchain GOOS=android GOARCH=$1 CGO_ENABLED=1 CC="$2" go build -mod=readonly -buildvcs=false -trimpath \
			-tags with_gvisor,cmfa \
			-ldflags "-s -w -buildid= -X github.com/metacubex/mihomo/constant.Version=$mihomo_version" \
			-o "$3" .
	)
}

# sing-box runs with the platform its Android library expects from an app, added
# as one file, so the adapter comes from VpnService. A second file and one line
# move its API from a loopback port to a private socket.
build_singbox() { # arch clang output
	local source commit url
	source="$work/sing-box-source"
	read -r _ _ commit url < <(awk '$1 == "sing-box" && $2 == "android-source"' "$lock")
	if [[ ! -d "$source" ]]; then
		git init --quiet "$source"
		git -C "$source" fetch --quiet --depth 1 "${url%#*}" "$commit"
		git -C "$source" -c advice.detachedHead=false checkout --quiet FETCH_HEAD
		git -C "$source" submodule update --quiet --init --depth 1 \
			submodules/wireguard-go submodules/sing-tun submodules/gvisor submodules/utls
		cp "$root/packaging/android/sing-box-platform.go" "$source/cmd/sing-box/platform_sora.go"
		cp "$root/packaging/android/sing-box-control.go" "$source/experimental/clashapi/control_sora.go"
		# Wrap whatever network sing-box picks for its API, so the patch fits
		# both "tcp" and the address-derived network of newer releases.
		sed -i 's/net\.Listen(\(.*\), s\.httpServer\.Addr)$/net.Listen(controlNetwork(s.httpServer.Addr, \1), s.httpServer.Addr)/' \
			"$source/experimental/clashapi/server.go"
		grep --quiet controlNetwork "$source/experimental/clashapi/server.go"
		cp "$root/packaging/android/sing-box-owner.go" "$source/route/owner_sora.go"
		sed -i 's/^\tif metadata\.InboundType == C\.TypeTun && metadata\.Protocol == C\.ProtocolDNS {$/\tif metadata.InboundType == C.TypeTun \&\& metadata.Protocol == C.ProtocolDNS \&\& !r.ownerDenied(ctx, \&metadata) {/' \
			"$source/route/route.go"
		[[ $(grep --count 'r\.ownerDenied' "$source/route/route.go") == 2 ]]
		# Android names no owner for a ping, so with app rules in force every
		# ping counts as one from an app the VPN must not carry.
		sed -i '/^\tdefault:$/{n;s/^\t\treturn nil, process\.ErrNotFound$/\t\treturn \&adapter.ConnectionOwner{UserId: deniedOwner}, nil/}' \
			"$source/route/platform_searcher.go"
		grep --quiet 'UserId: deniedOwner' "$source/route/platform_searcher.go"
	fi
	(
		cd "$source"
		GOOS=android GOARCH=$1 CGO_ENABLED=1 CC="$2" go build -buildvcs=false -trimpath \
			-tags with_gvisor,with_quic,with_wireguard,with_utls,with_clash_api,with_xhttp,with_awg,with_low_memory,badlinkname,tfogo_checklinkname0 \
			-ldflags "-s -w -buildid= -checklinkname=0 -X 'github.com/sagernet/sing-box/constant.Version=${url#*#}'" \
			-o "$3" ./cmd/sing-box
	)
}

# Xray publishes no 32-bit Android build, so it is made from the source of the
# same release with the command of its release workflow.
build_xray() { # arch clang output
	local source="$work/xray-source"
	if [[ ! -d "$source" ]]; then
		fetch xray source "$work/xray-source.tar.gz"
		mkdir "$source"
		tar --extract --gzip --file "$work/xray-source.tar.gz" --directory "$source" --strip-components=1
	fi
	(
		cd "$source"
		GOOS=android GOARCH=$1 CGO_ENABLED=1 CC="$2" go build -mod=readonly -trimpath -buildvcs=false -gcflags="all=-l=4" \
			-ldflags "-s -w -buildid= -checklinkname=0 -extldflags=-Wl,--pack-dyn-relocs=android" -o "$3" ./main
	)
}

# The rule sets of core/routing/presets.go, so sing-box connects without GitHub.
fetch_rule_sets() {
	local rules commit url name
	rules="$root/app/android/app/src/main/assets/rules"
	mkdir -p "$rules"
	read -r _ _ commit url < <(awk '$1 == "rule-set" && $2 == "geosite"' "$lock")
	for name in category-ads-all category-gov-ru category-bank-ru category-ru tld-ru yandex vk mailru category-ir category-tm cn; do
		curl --fail --location --silent --show-error --retry 3 --proto '=https' \
			--output "$rules/geosite-$name.srs" "$url/$commit/geosite-$name.srs"
	done
	read -r _ _ commit url < <(awk '$1 == "rule-set" && $2 == "geoip"' "$lock")
	for name in ru ir cn tm by kz ua uz tr; do
		curl --fail --location --silent --show-error --retry 3 --proto '=https' \
			--output "$rules/geoip-$name.srs" "$url/$commit/geoip-$name.srs"
	done
}

# The pinned source of the desktop packages, so both run the same revision.
olcrtc_revision=$(sed -n 's/^ *olcrtc_revision=//p' "$root/packaging/engines/fetch.sh")
olcrtc_digest=$(sed -n 's/^ *olcrtc_digest=//p' "$root/packaging/engines/fetch.sh")

# anet, its way around Android hiding the interface list from apps, links into
# the net package and needs the linker check off.
build_olcrtc() {
	local source="$work/olcrtc-source"
	if [ ! -d "$source" ]; then
		curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$work/olcrtc.tar.gz" 			"https://codeload.github.com/openlibrecommunity/olcrtc/tar.gz/$olcrtc_revision"
		echo "$olcrtc_digest  $work/olcrtc.tar.gz" | sha256sum --check --quiet --strict
		mkdir "$source"
		tar --extract --gzip --file "$work/olcrtc.tar.gz" --directory "$source" --strip-components=1
	fi
	(cd "$source" && GOOS=android GOARCH=$1 CGO_ENABLED=1 CC="$2" go build -mod=readonly -trimpath -buildvcs=false 		-ldflags '-s -w -buildid= -checklinkname=0' -o "$3" ./cmd/olcrtc)
}

# Every app on a phone can reach a loopback port, so ByeDPI is built from its
# source with a patch that asks each client for a login and survives running out
# of descriptors.
build_byedpi() { # clang output
	local source="$work/byedpi-source"
	if [[ ! -d "$source" ]]; then
		fetch byedpi source "$work/byedpi.tar.gz"
		mkdir "$source"
		tar --extract --gzip --file "$work/byedpi.tar.gz" --directory "$source" --strip-components=1
		patch --directory "$source" --strip 1 --forward --quiet <"$root/packaging/android/byedpi.patch"
	fi
	(
		cd "$source"
		"$1" -D_DEFAULT_SOURCE -I. -std=c99 -O2 -s -o "$2" packets.c main.c conev.c proxy.c desync.c mpool.c extend.c
	)
}

fetch_rule_sets
for arch in "$@"; do
	case "$arch" in
	arm64) abi=arm64-v8a target=aarch64-linux-android24 ;;
	arm) abi=armeabi-v7a target=armv7a-linux-androideabi24 ;;
	amd64) abi=x86_64 target=x86_64-linux-android24 ;;
	*) echo "unknown architecture $arch" >&2; exit 1 ;;
	esac
	out="$jni/$abi"
	mkdir -p "$out" "$geo"
	(
		cd "$root/core"
		GOOS=android GOARCH=$arch CGO_ENABLED=1 CC="$clang/$target-clang" \
			go build -trimpath -ldflags "-s -w -X main.buildVersion=${SORA_VERSION:-dev}" \
			-o "$out/libsora_core.so" ./cmd/sora-core
	)
	(
		cd "$root/service/sync"
		GOOS=android GOARCH=$arch CGO_ENABLED=1 CC="$clang/$target-clang" \
			go build -trimpath -ldflags "-s -w" -o "$out/libsora_sync.so" ./cmd/sora-sync
	)
	if [[ "$arch" == arm ]]; then
		# No 32-bit Android release: the databases come from another archive.
		build_xray "$arch" "$clang/$target-clang" "$out/libxray.so"
		fetch xray android-arm64 "$work/xray.zip"
		unzip -o -q "$work/xray.zip" geosite.dat -d "$work/xray"
	else
		fetch xray "android-$arch" "$work/xray.zip"
		unzip -o -q "$work/xray.zip" xray geosite.dat -d "$work/xray"
		install -m 0755 "$work/xray/xray" "$out/libxray.so"
	fi
	install -m 0644 "$work/xray/geosite.dat" "$geo/"
	fetch geodata geoip "$geo/geoip.dat"
	build_mihomo "$arch" "$clang/$target-clang" "$out/libmihomo.so"
	build_singbox "$arch" "$clang/$target-clang" "$out/libsingbox.so"
	build_byedpi "$clang/$target-clang" "$out/libbyedpi.so"
	build_olcrtc "$arch" "$clang/$target-clang" "$out/libolcrtc.so"
	printf '{"Revision":"%s","SHA256":"%s"}
' "$olcrtc_revision" "$(sha256sum "$out/libolcrtc.so" | cut -d' ' -f1)" >"$geo/olcrtc-$abi.json"
	echo "$abi: done"
done
