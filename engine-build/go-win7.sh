#!/usr/bin/env bash
# Lays out the patched Go of engines.lock, whose programs also run on Windows 7
# to 8.1, and prints the path of its go command. A directory that already holds
# it is used as it is.
#
#   packaging/engines/go-win7.sh <destination>
set -euo pipefail

dest=${1:?destination directory}
host=host-$(go env GOHOSTOS)-$(go env GOHOSTARCH)
read -r _ _ digest url < <(awk -v h="$host" '$1 == "go-win7" && $2 == h' "$(dirname "$0")/engines.lock")
patch=$(cd "$(dirname "$0")" && pwd)/go-win7.patch
read -r _ _ roots_digest roots_url < <(awk '$1 == "roots"' "$(dirname "$0")/engines.lock")
state="$digest $(sha256sum <"$patch" | cut -d' ' -f1) $roots_digest"
[[ -n "$url" ]] || { echo "engines.lock: no Go for Windows 7 for $host" >&2; exit 1; }
if [[ "$(cat "$dest/.digest" 2>/dev/null)" != "$state" ]]; then
	mkdir -p "$dest"
	[[ -z "$(ls -A "$dest")" ]] || { echo "$dest is not empty" >&2; exit 1; }
	curl --fail --location --silent --show-error --retry 3 --proto '=https' --output "$dest/go.zip" "$url"
	echo "$digest  $dest/go.zip" | sha256sum --check --quiet --strict
	unzip -q "$dest/go.zip" -d "$dest"
	rm "$dest/go.zip"
	# The fork needs KB2533623 and up-to-date roots, which a Windows 7 without
	# updates lacks.
	patch --quiet --directory "$dest" --strip 1 <"$patch"
	curl --fail --silent --show-error --retry 3 --proto '=https' --output "$dest/src/crypto/x509/roots.pem" "$roots_url"
	echo "$roots_digest  $dest/src/crypto/x509/roots.pem" | sha256sum --check --quiet --strict
	echo "$state" >"$dest/.digest"
fi
echo "$(cd "$dest" && pwd)/bin/go"
