#!/bin/bash
# Builds out/alice-unsigned.ipa on a Mac from the translated code in local/generated/default
# (tools/codegen.sh makes that).
#
#   tools/build_ios.sh --runtime FOLDER       use an iOS build of the ReXGlue runtime that you have
#   tools/build_ios.sh --download-runtime     download the one the README describes
#
# FOLDER holds rexglue-source/, xenios-gpu/ and licenses/. Read "The iOS runtime" in README.md
# before you choose --download-runtime: that package is not ours and has parts without a licence.
#
# Settings, as environment variables:
#   BUNDLE_ID      the app's identifier (default io.github.aadesousa.alicemr); saves belong to it
#   JOBS           compile jobs at a time (default 4)
#   OPTIMIZATION   O1 (default) or O2 for the translated code
#
# Safe to run again: downloads and finished compiles are kept.
set -euo pipefail
kit=$(cd "$(dirname "$0")/.." && pwd)

SDK_URL=https://github.com/rexglue/rexglue-sdk/releases/download/v0.13.1/rexglue-sdk-0.13.1-mac-arm64.zip
SDK_SHA256=95f16657b5299140a8aabea1524bca9f0f6a8df6d97a002842225e958ac03578
# Not ours and not ReXGlue's: see "The iOS runtime" in README.md.
RUNTIME_URL=https://raw.githubusercontent.com/ibuhs/ac3ios/eca23a965b16f45653880ccbc67d4ef51798c2e0/toolchain.tar.gz
RUNTIME_SHA256=aa88899b26a2ab7b4d0903eca7628345b1282acc7dabdb5f81fb36a45a2f8713

stop() { echo "build_ios: $*" >&2; exit 1; }

runtime=""
download=no
while [ $# -gt 0 ]; do
  case "$1" in
    --runtime) [ $# -ge 2 ] || stop "--runtime needs a folder"; runtime=$2; shift 2 ;;
    --download-runtime) download=yes; shift ;;
    *) sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
  esac
done
if [ -z "$runtime" ] && [ "$download" = no ]; then
  sed -n '2,16p' "$0" | sed 's/^# \{0,1\}//'
  exit 2
fi

[ "$(uname -s)" = Darwin ] || stop "this needs a Mac with Xcode"
for tool in cmake ninja python3 xcodebuild xcrun curl unzip; do
  command -v "$tool" >/dev/null || stop "'$tool' is missing (cmake and ninja: brew install cmake ninja)"
done
generated="$kit/local/generated/default"
[ -f "$generated/sources.cmake" ] || stop "no translated code in $generated. Run tools/codegen.sh \
IMAGE.iso first; if that ran on another computer, copy its local/generated folder to local/ here."

cd "$kit"
xcodebuild -version
python3 tools/check_ios_constants.py

# The official SDK for the Mac: headers and CMake files for the translated code.
if [ ! -f local/sdk/mac-arm64/include/rex/ppc/context.h ]; then
  sh tools/fetch.sh "$SDK_URL" local/downloads/rexglue-sdk-0.13.1-mac-arm64.zip "$SDK_SHA256"
  mkdir -p local/sdk
  unzip -q -o local/downloads/rexglue-sdk-0.13.1-mac-arm64.zip -d local/sdk
fi

if [ "$download" = yes ]; then
  runtime="$kit/local/runtime"
  if [ ! -f "$runtime/licenses/LICENSE" ]; then
    echo "The iOS runtime comes from github.com/ibuhs/ac3ios, not from this kit. Parts of it have"
    echo "no licence (README.md, \"The iOS runtime\"). Do not pass on it or an app built with it."
    sh tools/fetch.sh "$RUNTIME_URL" local/downloads/toolchain.tar.gz "$RUNTIME_SHA256"
    mkdir -p "$runtime"
    tar -xzf local/downloads/toolchain.tar.gz -C "$runtime"
  fi
fi
runtime=$(cd "$runtime" 2>/dev/null && pwd) || stop "there is no folder '$runtime'"

launcher=()
if command -v ccache >/dev/null; then
  launcher=(-DCMAKE_CXX_COMPILER_LAUNCHER=ccache -DCMAKE_OBJCXX_COMPILER_LAUNCHER=ccache)
  # Lets ccache keep files that use the precompiled header.
  export CCACHE_SLOPPINESS=${CCACHE_SLOPPINESS:-pch_defines,time_macros,include_file_mtime,include_file_ctime}
fi
cmake -S ios-app -B build -G Ninja \
  -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphoneos -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=26.0 -DCMAKE_BUILD_TYPE=Release ${launcher[@]+"${launcher[@]}"} \
  -DREXGLUE_SDK="$kit/local/sdk/mac-arm64" \
  -DREXGLUE_RECOMP_OPTIMIZATION="${OPTIMIZATION:-O1}" \
  -DREXGLUE_IOS_SOURCE="$runtime/rexglue-source" \
  -DALICE_METAL_DRIVER="$runtime/xenios-gpu/ios/librexgpu-xenos-metal.dylib" \
  -DALICE_RUNTIME_LICENSES="$runtime/licenses" \
  -DALICE_GENERATED_DIR="$generated" \
  -DALICE_BUNDLE_IDENTIFIER="${BUNDLE_ID:-io.github.aadesousa.alicemr}"

jobs=${JOBS:-4}
# The kit's own code first: it takes a minute and shows most mistakes.
ninja -C build -j "$jobs" alice_app alice_remoteio
echo "The translated game is next. This is the long part."
ninja -C build -j "$jobs" alice_ios_cpu
ninja -C build -j "$jobs" alice

plutil -lint build/alice.app/Info.plist
python3 tools/package_ipa.py build/alice.app out/alice-unsigned.ipa
shasum -a 256 out/alice-unsigned.ipa
echo "Done. The app contains the game's program: keep it to yourself."
