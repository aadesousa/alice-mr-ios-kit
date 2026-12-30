#!/bin/sh
# tools/codegen.sh IMAGE.iso
#
# Checks your disc image, takes default.xex out of it and lets ReXGlue's code generator translate
# it to C++ in local/generated/default. The first run downloads the official ReXGlue 0.13.1 SDK for
# this computer from ReXGlue's own release page and checks its checksum.
#
# Runs on Linux (x86-64) and on a Mac with Apple silicon. Everything it makes is in local/, which
# git ignores: that folder holds the game's program and must never be shared.
set -eu
[ $# -eq 1 ] || { echo "usage: tools/codegen.sh IMAGE.iso" >&2; exit 2; }
kit=$(cd "$(dirname "$0")/.." && pwd)
image=$1

release=https://github.com/rexglue/rexglue-sdk/releases/download/v0.13.1
case "$(uname -s) $(uname -m)" in
  "Linux x86_64")
    package=linux-amd64 folder=sdk-linux
    checksum=ea928eeeda906e8e1b6d0bc3d67c0a8969e1c35be42a349e3a2f94cdf003162c ;;
  "Darwin arm64")
    package=mac-arm64 folder=sdk
    checksum=95f16657b5299140a8aabea1524bca9f0f6a8df6d97a002842225e958ac03578 ;;
  *)
    echo "This script knows no ReXGlue code generator for this computer ($(uname -s) $(uname -m))." >&2
    echo "Run it on Linux (x86-64) or on a Mac with Apple silicon, then copy local/generated to" >&2
    echo "the Mac that builds the app." >&2
    exit 1 ;;
esac

python3 "$kit/stage.py" "$image"

sdk="$kit/local/$folder/$package"
if [ ! -x "$sdk/bin/rexglue" ]; then
  archive="$kit/local/downloads/rexglue-sdk-0.13.1-$package.zip"
  sh "$kit/tools/fetch.sh" "$release/rexglue-sdk-0.13.1-$package.zip" "$archive" "$checksum"
  mkdir -p "$kit/local/$folder"
  unzip -q -o "$archive" -d "$kit/local/$folder"
fi

cd "$kit/local"
"$sdk/bin/rexglue" codegen alice_manifest.toml
[ -f generated/default/sources.cmake ] || { echo "The code generator wrote no sources.cmake." >&2; exit 1; }
echo "Translated code: $kit/local/generated/default ($(ls generated/default | wc -l | tr -d ' ') files). Keep it to yourself."
