#!/usr/bin/env bash
set -euo pipefail
exe=$PWD/dvdnavtex
bbb=$(cd "$1" && pwd) || { echo 'Set BBB_DIR to a bbb_dvd_creator checkout' >&2; exit 1; }
work=$(mktemp -d "${TMPDIR:-/tmp}/dvdnavtex.XXXXXXXX")
trap 'rm -rf "$work"' EXIT
cd "$work"
mkdir empty output
if "$exe" empty; then echo 'Accepted a directory without a DVD' >&2; exit 1; fi

"$bbb/bbb_dvd_creator.sh" -q "$bbb/bbb_sunflower_1080p_30fps_normal_transcoded.mp4"
cd output
"$exe" ../custom_dvd | tee extraction.log
grep -Fxq 'Number of Titles: 3' extraction.log
for i in 1 2 3; do
  cmp "../custom_dvd/VIDEO_TS/VTS_0${i}_1.VOB" "title_0$i.vob"
  grep -Eq "^Title $i: .* [1-9][0-9]* NAV packets" extraction.log
done
echo 'keep' > title_01.vob
if "$exe" ../custom_dvd; then echo 'Accepted existing outputs' >&2; exit 1; fi
grep -Fxq keep title_01.vob
echo 'Verified three titles, navigation packets and failure handling.'
