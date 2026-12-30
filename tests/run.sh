#!/bin/sh
# tests/run.sh INCLUDE: builds and runs the controller test. INCLUDE is the include folder of a
# ReXGlue 0.13.1 SDK, for example local/sdk-linux/linux-amd64/include after tools/codegen.sh.
# Needs a compiler for C++23 (CXX, default clang++; g++ 13 works too).
set -eu
[ $# -eq 1 ] || { echo "usage: tests/run.sh INCLUDE" >&2; exit 2; }
here=$(cd "$(dirname "$0")" && pwd)
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
${CXX:-clang++} -std=c++23 -O1 -g -fsanitize="${SANITIZE:-address,undefined}" -Wall -fno-char8_t \
  -pthread -I"$1" "$here/pad_input_test.cpp" -o "$out/test"
"$out/test"
