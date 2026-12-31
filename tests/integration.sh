#!/usr/bin/env bash
set -euo pipefail
exe=${DVDNAVTEX_EXE:-$PWD/dvdnavtex}
version=$(cat VERSION)
if [[ -n ${DVD_FIXTURE:-} ]]; then
  dvd=$(cd "$DVD_FIXTURE" && pwd)
  test -s "$dvd/VIDEO_TS/VIDEO_TS.IFO"
else
  bbb=$(cd "$1" && pwd) || { echo 'Set BBB_DIR to a bbb_dvd_creator checkout' >&2; exit 1; }
fi
work=$(mktemp -d "${TMPDIR:-/tmp}/dvdnavtex.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
mkdir empty output
for flag in --help -h; do
  "$exe" "$flag" | grep -F 'Usage: dvdnavtex'
done
for flag in --version -V; do
  test "$("$exe" "$flag")" = "dvdnavtex $version"
done
if "$exe" || "$exe" --bad-option || "$exe" --help extra || "$exe" missing; then
  echo "Unexpected success for invalid arguments" >&2
  exit 1
fi
if "$exe" empty; then echo 'Accepted a directory without a DVD' >&2; exit 1; fi

if [[ -z ${DVD_FIXTURE:-} ]]; then
  "$bbb/bbb_dvd_creator.sh" -q "$bbb/bbb_sunflower_1080p_30fps_normal_transcoded.mp4"
  dvd=$PWD/custom_dvd
fi
cd output
"$exe" -- "$dvd" | tee extraction.log
grep -Fxq 'Number of Titles: 3' extraction.log
for i in 1 2 3; do
  cmp "$dvd/VIDEO_TS/VTS_0${i}_1.VOB" "title_0$i.vob"
  grep -Eq "^Title $i: .* [1-9][0-9]* NAV packets" extraction.log
done
echo 'keep' > title_01.vob
if "$exe" "$dvd"; then echo 'Accepted existing outputs' >&2; exit 1; fi
grep -Fxq keep title_01.vob
echo 'Verified three titles, navigation packets and failure handling.'
