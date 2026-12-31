#!/usr/bin/env bash
# Keep instrumentation separate from the release executable.
set -euo pipefail
if [[ $(uname -s) == Darwin ]]; then
  LLVM_COV=${LLVM_COV:-$(xcrun --find llvm-cov)}
  LLVM_PROFDATA=${LLVM_PROFDATA:-$(xcrun --find llvm-profdata)}
fi
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
make -B build CC="${CLANG:-clang}" CFLAGS="-O0 -g -fprofile-instr-generate -fcoverage-mapping" \
  TARGET="$work/dvdnavtex"
export LLVM_PROFILE_FILE="$work/run-%p.profraw"
DVDNAVTEX_EXE="$work/dvdnavtex" bash tests/integration.sh "$1"
"${LLVM_PROFDATA:-llvm-profdata}" merge -sparse "$work"/*.profraw -o "$work/test.profdata"
mkdir -p coverage
args=("$work/dvdnavtex" "-instr-profile=$work/test.profdata")
"${LLVM_COV:-llvm-cov}" report "${args[@]}" | tee coverage/summary.txt
"${LLVM_COV:-llvm-cov}" show "${args[@]}" -show-branches=count -format=html > coverage/index.html
