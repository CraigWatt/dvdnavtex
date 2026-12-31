#!/usr/bin/env bash
# Run at the source root on a native Ubuntu runner.
set -euo pipefail
case "$(uname -m)" in
  x86_64) arch=x86_64; machine='Advanced Micro Devices X86-64' ;;
  aarch64) arch=arm64; machine=AArch64 ;;
  *) echo "Unsupported Linux architecture" >&2; exit 1 ;;
esac
export LC_ALL=C
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
name=dvdnavtex-linux-$arch
stage=$work/$name
mkdir -p "$stage/source/scripts" "$work/test"
lib=libdvdread-6.1.3
archive=$lib.tar.bz2
(
  cd "$work"
  curl --fail --location --retry 3 --silent --show-error \
    "https://download.videolan.org/pub/videolan/libdvdread/6.1.3/$archive" -o "$archive"
  echo "ce35454997a208cbe50e91232f0e73fb1ac3471965813a13b8730a8f18a15369  $archive" | sha256sum -c -
  tar -xjf "$archive"
  cd "$lib"
  CC=musl-gcc ./configure --prefix="$work/prefix" --disable-shared --enable-static \
    --disable-apidoc --disable-maintainer-mode
  make -j2
  make install
)

export PKG_CONFIG_LIBDIR="$work/prefix/lib/pkgconfig"
unset PKG_CONFIG_PATH
make clean
make build CC=musl-gcc LDFLAGS=-static LDLIBS=-ldl
strip dvdnavtex
readelf -h dvdnavtex | grep -F "Machine:" | grep -F "$machine"
if readelf -l dvdnavtex | grep -w INTERP || readelf -d dvdnavtex | grep -w NEEDED; then
  echo "Unexpected dynamic dependency" >&2
  exit 1
fi

install -m 755 dvdnavtex "$stage/"
cp README.md LICENSE VERSION "$stage/"
mkdir -p "$stage/source/docs"
cp docs/dvdnavtex.1 "$stage/source/docs/"
cp "$work/$lib/COPYING" "$stage/libdvdread-COPYING"
cp /usr/share/doc/musl/copyright "$stage/musl-copyright"
cp extractor.c Makefile VERSION LICENSE "$work/$archive" "$stage/source/"
cp scripts/package-linux.sh scripts/coverage.sh "$stage/source/scripts/"
cp -R tests "$stage/source/"
tar -czf "$name.tar.gz" -C "$work" "$name"

# Exercise the packaged file, including its executable bit.
tar -xzf "$name.tar.gz" -C "$work/test"
repo=$PWD
cd "$work/test/$name"
test -x dvdnavtex
bash "$repo/tests/integration.sh" "$repo/fixture"
