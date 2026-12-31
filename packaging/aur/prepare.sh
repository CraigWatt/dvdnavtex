#!/usr/bin/env bash
# Generate an AUR checkout locally. Never push package files automatically.
set -euo pipefail
cd "$(dirname "$0")"
version=$(cat ../../VERSION)
[[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || exit 1
archive="dvdnavtex-$version.tar.gz"
mkdir -p out
cd out
curl -fsSL --retry 3 "https://github.com/CraigWatt/dvdnavtex/archive/refs/tags/v$version.tar.gz" -o "$archive"
test "$(tar -xOf "$archive" "dvdnavtex-$version/VERSION")" = "$version"
digest=$(sha256sum "$archive" | cut -d ' ' -f1)
sed -e "s/@VERSION@/$version/g" -e "s/@SHA256@/$digest/g" ../PKGBUILD.in > PKGBUILD
makepkg --verifysource
makepkg --printsrcinfo > .SRCINFO
echo "Review PKGBUILD and .SRCINFO in $PWD"
