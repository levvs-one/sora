#!/usr/bin/env bash
# Downloads the engine builds of engines.lock for one architecture, refuses any
# file whose SHA-256 differs from the lock, builds mihomo from its pinned source,
# and lays them out as the core looks for them: sing-box, xray, mihomo,
# geoip.dat and geosite.dat in one directory. The geo databases come from the
# Xray archive, which is pinned like the rest.
#
#   packaging/engines/fetch.sh amd64|arm64|darwin-arm64|darwin-amd64|windows-amd64|win7-amd64|win7-386 <destination>
#
# The darwin ones need a Mac: ByeDPI has no build for it and is compiled there.
# SORA_GO_WIN7 names a directory that keeps the Go of win7-amd64 between runs.
set -euo pipefail

arch=${1:?architecture: amd64, arm64, darwin-arm64, darwin-amd64, windows-amd64, win7-amd64 or win7-386}
dest=${2:?destination directory}
lock="$(dirname "$0")/engines.lock"
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$dest"
dest=$(cd "$dest" && pwd)

found=0
while read -r engine line_arch digest url; do
	[[ "$engine" != sing-box && "$engine" != xray || "$line_arch" != "$arch" ]] && continue
	found=$((found + 1))
	file="$work/$(basename "$url")"
	curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$file" "$url"
	echo "$digest  $file" | sha256sum --check --quiet --strict
	if [[ "$arch" == windows-* || "$arch" == win7-* ]]; then
		# Every Windows build is a zip with one executable named after its
		# engine; Xray's also carries the geo databases.
		unzip -o -q "$file" -d "$work/$engine"
		exe=$(find "$work/$engine" -iname "${engine}*.exe" ! -iname 'wxray.exe' | head -1)
		[[ -n "$exe" ]] || { echo "engines.lock: no executable in $(basename "$url")" >&2; exit 1; }
		install -m 0755 "$exe" "$dest/$engine.exe"
		if [[ "$engine" == sing-box && "$arch" == windows-amd64 ]]; then
			# The DLL is version-coupled to the engine and covered by the archive checksum.
			cronet=$(find "$work/$engine" -name libcronet.dll -type f)
			[[ -n "$cronet" ]] || { echo "sing-box archive has no libcronet.dll" >&2; exit 1; }
			install -m 0644 "$cronet" "$dest/libcronet.dll"
		fi
		if [[ "$engine" == xray ]]; then
			install -m 0644 "$work/xray/geoip.dat" "$work/xray/geosite.dat" "$dest/"
		fi
		echo "$engine $arch: verified"
		continue
	fi
	case "$engine" in
	sing-box)
		tar --extract --gzip --file "$file" --directory "$work"
		install -m 0755 "$work"/sing-box-*/sing-box "$dest/sing-box"
		;;
	xray)
		unzip -o -q "$file" xray geoip.dat geosite.dat -d "$work/xray"
		install -m 0755 "$work/xray/xray" "$dest/xray"
		install -m 0644 "$work/xray/geoip.dat" "$work/xray/geosite.dat" "$dest/"
		;;
	esac
	echo "$engine $arch: verified"
done <"$lock"

expected=2
[[ "$arch" != win7-amd64 ]] || expected=1
if [[ "$found" -ne "$expected" ]]; then
	echo "engines.lock has $found engines for $arch, expected $expected" >&2
	exit 1
fi

# 64-bit Windows 7 has everything Windows 10 has, except naive in sing-box: the
# Chromium library it needs starts on Windows 10.
go_win7=()
if [[ "$arch" == win7-amd64 ]]; then
	win7_go=$("$(dirname "$0")/go-win7.sh" "${SORA_GO_WIN7:-$work/go-win7}")
	go_win7=(env GOTOOLCHAIN=local "GOROOT=$(dirname "$(dirname "$win7_go")")" "$win7_go")
	read -r _ _ xray_digest xray_url < <(awk '$1 == "xray" && $2 == "source"' "$lock")
	curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$work/xray-source.tar.gz" "$xray_url"
	echo "$xray_digest  $work/xray-source.tar.gz" | sha256sum --check --quiet --strict
	mkdir "$work/xray-source"
	tar --extract --gzip --file "$work/xray-source.tar.gz" --directory "$work/xray-source" --strip-components=1
	(
		cd "$work/xray-source"
		CGO_ENABLED=0 GOOS=windows GOARCH=amd64 GOAMD64=v1 "${go_win7[@]}" build -buildvcs=false -trimpath \
			-gcflags="all=-l=4" -ldflags "-s -w -buildid=" -o "$dest/xray.exe" ./main
	)
	echo "xray $arch: source verified, built $(basename "$xray_url" .tar.gz)"
	read -r _ _ singbox_commit singbox_url < <(awk '$1 == "sing-box" && $2 == "android-source"' "$lock")
	git init --quiet "$work/sing-box-source"
	(
		cd "$work/sing-box-source"
		git fetch --quiet --depth 1 "${singbox_url%#*}" "$singbox_commit"
		git -c advice.detachedHead=false checkout --quiet FETCH_HEAD
		git submodule update --quiet --init --depth 1 submodules/wireguard-go submodules/sing-tun submodules/gvisor submodules/utls submodules/sing-quic
		patch --directory submodules/sing-tun --strip 1 --forward --quiet <"$here/sing-tun-win7.patch"
		CGO_ENABLED=0 GOOS=windows GOARCH=amd64 GOAMD64=v1 "${go_win7[@]}" build -buildvcs=false -trimpath \
			-tags "$(cat release/DEFAULT_BUILD_TAGS_OTHERS)" \
			-ldflags "-s -w -buildid= -checklinkname=0 -X 'github.com/sagernet/sing-box/constant.Version=${singbox_url#*#}'" \
			-o "$dest/sing-box.exe" ./cmd/sing-box
	)
	echo "sing-box $arch: source verified, built ${singbox_url#*#}"
fi

# mihomo is built the way upstream builds its release binaries, from the source
# mihomo-source.sh patches. Windows 7 takes Go 1.20 from the lock, the others
# the Go of upstream's release.
mihomo_version=$(bash "$(dirname "$0")/mihomo-source.sh" "$work/mihomo-source")
mihomo_go=(env "GOTOOLCHAIN=$(awk '$1 == "mihomo" && $2 == "toolchain" { print $3 }' "$lock")" go)
mihomo_output=$dest/mihomo
case "$arch" in
amd64 | arm64) mihomo_target=(GOOS=linux GOARCH=$arch) ;;
darwin-*) mihomo_target=(GOOS=darwin "GOARCH=${arch#darwin-}") ;;
windows-amd64) mihomo_target=(GOOS=windows GOARCH=amd64 GOAMD64=v1) ;;
win7-amd64)
	mihomo_target=(GOOS=windows GOARCH=amd64 GOAMD64=v1)
	mihomo_go=("${go_win7[@]}")
	(
		cd "$work/mihomo-source"
		"${go_win7[@]}" mod download github.com/metacubex/sing-tun
		cp -r "$("${go_win7[@]}" list -m -f '{{.Dir}}' github.com/metacubex/sing-tun)" "$work/sing-tun"
		chmod -R u+w "$work/sing-tun"
		patch --directory "$work/sing-tun" --strip 1 --forward --quiet <"$here/sing-tun-win7.patch"
		"${go_win7[@]}" mod edit -replace "github.com/metacubex/sing-tun=$work/sing-tun"
	)
	;;
win7-386)
	mihomo_target=(GOOS=windows GOARCH=386 GO386=sse2)
	host=host-$(go env GOHOSTOS)-$(go env GOHOSTARCH)
	read -r _ _ go_digest go_url < <(awk -v h="$host" '$1 == "go1.20" && $2 == h' "$lock")
	[[ -n "$go_url" ]] || { echo "engines.lock: no Go 1.20 for $host" >&2; exit 1; }
	go_archive="$work/$(basename "$go_url")"
	curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$go_archive" "$go_url"
	echo "$go_digest  $go_archive" | sha256sum --check --quiet --strict
	case "$go_archive" in
	*.zip) unzip -q "$go_archive" -d "$work/go1.20" ;;
	*) mkdir "$work/go1.20" && tar --extract --gzip --file "$go_archive" --directory "$work/go1.20" ;;
	esac
	mihomo_go=(env GOTOOLCHAIN=local GOROOT="$work/go1.20/go" "$work/go1.20/go/bin/go")
	;;
esac
if [[ "$arch" == win* ]]; then
	mihomo_output=$dest/mihomo.exe
fi
(cd "$work/mihomo-source" && env CGO_ENABLED=0 "${mihomo_target[@]}" "${mihomo_go[@]}" build -mod=readonly -trimpath -buildvcs=false \
	-tags with_gvisor -ldflags "-s -w -buildid= -X github.com/metacubex/mihomo/constant.Version=$mihomo_version" -o "$mihomo_output" .)
echo "mihomo $arch: source verified, built $mihomo_version"

# The full country database replaces the one the Xray archive carries.
read -r _ _ geoip_digest geoip_url < <(awk '$1 == "geodata" && $2 == "geoip"' "$lock")
curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$work/geoip.dat" "$geoip_url"
echo "$geoip_digest  $work/geoip.dat" | sha256sum --check --quiet --strict
install -m 0644 "$work/geoip.dat" "$dest/geoip.dat"
echo "geoip: verified"

# The rule sets of core/routing/presets.go and of the services a person can
# choose, as packaging/android/natives.sh ships them. Without them sing-box downloads each one from GitHub through the
# server on its first start and refuses to start when that download fails.
# The core looks for them in <engines>/rules.
mkdir -p "$dest/rules"
read -r _ _ rules_commit rules_url < <(awk '$1 == "rule-set" && $2 == "geosite"' "$lock")
for name in category-ads-all category-gov-ru category-bank-ru category-ru tld-ru category-ir category-tm cn $(bash "$here/../services.sh"); do
	curl --fail --location --silent --show-error --retry 3 --proto '=https' \
		--output "$dest/rules/geosite-$name.srs" "$rules_url/$rules_commit/geosite-$name.srs"
done
read -r _ _ rules_commit rules_url < <(awk '$1 == "rule-set" && $2 == "geoip"' "$lock")
for name in ru ir cn tm by kz ua uz tr; do
	curl --fail --location --silent --show-error --retry 3 --proto '=https' \
		--output "$dest/rules/geoip-$name.srs" "$rules_url/$rules_commit/geoip-$name.srs"
done
echo "rule sets: pinned commits fetched"

# ByeDPI is a host-owned SOCKS backend, pinned separately for each Linux ABI.
if [[ "$arch" == amd64 || "$arch" == arm64 ]]; then
 case "$arch" in
  amd64)
   byedpi_name=byedpi-17.3-x86_64.tar.gz
   byedpi_member=ciadpi-x86_64
   byedpi_digest=98f73c32eacb571ebd88d790f6376ed9e70f02d44c1fe862472ecea75cd7117d
   byedpi_size=81074
   ;;
  arm64)
   byedpi_name=byedpi-17.3-aarch64.tar.gz
   byedpi_member=ciadpi-aarch64
   byedpi_digest=d5806504e159e8119ede5af1164a609251b0520cd4483a7db611b6d238b9404b
   byedpi_size=82351
   ;;
 esac
 byedpi_file="$work/$byedpi_name"
 curl --fail --location --silent --show-error --retry 3 --proto '=https' --proto-redir '=https' --max-filesize "$byedpi_size" --output "$byedpi_file" "https://github.com/hufrea/byedpi/releases/download/v0.17.3/$byedpi_name"
 echo "$byedpi_digest  $byedpi_file" | sha256sum --check --quiet --strict
 tar -xOzf "$byedpi_file" "$byedpi_member" >"$work/byedpi"
 install -m 0755 "$work/byedpi" "$dest/byedpi"
 install -m 0644 "$(dirname "$0")/byedpi.LICENSE" "$dest/byedpi.LICENSE"
 echo "byedpi $arch: verified v0.17.3"
fi

if [[ "$arch" == darwin-* ]]; then
	machine=${arch#darwin-}
	[[ $machine == arm64 ]] || machine=x86_64
	read -r _ _ byedpi_digest byedpi_url < <(awk '$1 == "byedpi" && $2 == "source"' "$lock")
	curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$work/byedpi.tar.gz" "$byedpi_url"
	echo "$byedpi_digest  $work/byedpi.tar.gz" | sha256sum --check --quiet --strict
	mkdir "$work/byedpi-source"
	tar --extract --gzip --file "$work/byedpi.tar.gz" --directory "$work/byedpi-source" --strip-components=1
	make -C "$work/byedpi-source" CC="xcrun --sdk macosx clang -arch $machine -mmacosx-version-min=12.0"
	install -m 0755 "$work/byedpi-source/ciadpi" "$dest/byedpi"
	install -m 0644 "$here/byedpi.LICENSE" "$dest/byedpi.LICENSE"
	echo "byedpi $arch: source verified, built"
fi

# Windows uses a native, driver-free SOCKS reshaper; packet interception is
# deliberately not part of this backend. Its upstream release is MIT licensed.
if [[ "$arch" == win*-amd64 ]]; then
 byedpi_digest=70d2c94147193cb915f9c6eb5144b8d404dacbcfa90bda2383b6b211afafa456
 byedpi_file="$work/byedpi.zip"
 curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$byedpi_file" 'https://github.com/hufrea/byedpi/releases/download/v0.17.3/byedpi-17.3-x86_64-w64.zip'
 echo "$byedpi_digest  $byedpi_file" | sha256sum --check --quiet --strict
 unzip -p "$byedpi_file" ciadpi.exe >"$dest/byedpi.exe"
 install -m 0644 "$(dirname "$0")/byedpi.LICENSE" "$dest/byedpi.LICENSE"
 echo "byedpi $arch: verified v0.17.3"
fi


# Keep Winws and its version-coupled DLLs in their own directory. Installing the
# bundle copies files only; the optional runtime owns loading after user consent.
if [[ "$arch" == win*-amd64 ]]; then
 winws_dir="$dest/winws"
 mkdir -p "$winws_dir/licenses" "$winws_dir/sources"
 zapret_archive="$work/zapret-v72.13.zip"
 curl --fail --location --silent --show-error --retry 3 --proto '=https' --proto-redir '=https' --max-filesize 7959200 --output "$zapret_archive" 'https://github.com/bol-van/zapret/releases/download/v72.13/zapret-v72.13.zip'
 echo "c493e33a0dc4eba23a8686efdaba55f59755ad6ade3564aebd9d13f4c65e2e0c  $zapret_archive" | sha256sum --check --quiet --strict
 while read -r name digest; do
  unzip -p "$zapret_archive" "zapret-v72.13/binaries/windows-x86_64/$name" >"$work/$name"
  echo "$digest  $work/$name" | sha256sum --check --quiet --strict
  install -m 0644 "$work/$name" "$winws_dir/$name"
 done <<'WINWS_COMPONENTS'
winws.exe a14bff1df6234ea555d2e0c61b589f0707c0b12d6c9b7eeccda76012154996e8
WinDivert.dll c1e060ee19444a259b2162f8af0f3fe8c4428a1c6f694dce20de194ac8d7d9a2
WinDivert64.sys 8da085332782708d8767bcace5327a6ec7283c17cfb85e40b03cd2323a90ddc2
cygwin1.dll 103104a52e5293ce418944725df19e2bf81ad9269b9a120d71d39028e821499b
WINWS_COMPONENTS
 windivert_version=2.2.2
 windivert_source='300c1b14e08652e0f8647bf06e9b212f924af76cb2459bd0f88da481c9b08336 164606'
 if [[ "$arch" == win7-amd64 ]]; then
  # Windows 7 refuses the signature of the driver above.
  windivert_version=2.2.0
  windivert_source='30d69b17194021c86de221722d8af5ed356bdedf2bb197cd392b0a0ca61b116d 163912'
  windivert_archive="$work/WinDivert-2.2.0-C.zip"
  curl --fail --location --silent --show-error --retry 3 --proto '=https' --proto-redir '=https' --max-filesize 393068 --output "$windivert_archive" 'https://github.com/basil00/WinDivert/releases/download/v2.2.0/WinDivert-2.2.0-C.zip'
  echo "bb66d1a8fa068c91fd9ec0710288da882464552e211fa8f903c8f0185880f915  $windivert_archive" | sha256sum --check --quiet --strict
  for name in WinDivert.dll WinDivert64.sys; do
   unzip -p "$windivert_archive" "WinDivert-2.2.0-C/x64/$name" >"$work/$name"
   install -m 0644 "$work/$name" "$winws_dir/$name"
  done
 fi
 # Defender flags the zapret archive itself, so licenses/README.txt names its
 # address and SHA-256 instead of shipping it; winws is unmodified upstream.
 install -m 0644 "$(dirname "$0")"/winws-licenses/*.txt "$winws_dir/licenses/"
 while read -r name digest size url; do
  curl --fail --location --silent --show-error --retry 3 --proto '=https' --proto-redir '=https' --max-filesize "$size" --output "$work/$name" "$url"
  echo "$digest  $work/$name" | sha256sum --check --quiet --strict
  install -m 0644 "$work/$name" "$winws_dir/sources/$name"
 done <<WINWS_SOURCES
WinDivert-v$windivert_version-source.tar.gz $windivert_source https://codeload.github.com/basil00/WinDivert/tar.gz/refs/tags/v$windivert_version
cygwin-3.4.10-1-src.tar.xz ac70af0d4e644732f74946f55f7bafe010bab9b9da39a9327c3f0367f1fa43a2 8964220 https://ftp.cvut.cz/mirrors/cygwin.com/x86_64/release/cygwin/cygwin-3.4.10-1-src.tar.xz
WINWS_SOURCES
 echo "winws $arch: verified v72.13, native libraries, licences and WinDivert and Cygwin sources"
fi

# olcrtc is a plugin the app downloads (packaging/plugins/olcrtc.sh). Sora Legacy
# carries it instead: Windows 7 needs a build of its own Go.
if [[ "$arch" == win7-amd64 ]]; then
 "$here/../plugins/olcrtc.sh" source "$work/olcrtc-source"
 (cd "$work/olcrtc-source" && CGO_ENABLED=0 GOOS=windows GOARCH=amd64 "${go_win7[@]}" build -mod=readonly -trimpath -buildvcs=false -ldflags='-s -w -buildid=' -o "$dest/olcrtc.exe" ./cmd/olcrtc)
 olcrtc_revision=$("$here/../plugins/olcrtc.sh" revision)
 printf '{"Revision":"%s","SHA256":"%s"}\n' "$olcrtc_revision" "$(sha256sum "$dest/olcrtc.exe" | cut -d' ' -f1)" >"$dest/olcrtc.exe.json"
 install -m 0644 "$work/olcrtc-source/LICENSE" "$dest/olcrtc.LICENSE"
 echo "olcrtc $arch: source verified, built $olcrtc_revision"
fi
