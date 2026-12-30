#!/bin/sh
# tools/fetch.sh URL FILE SHA256: downloads URL to FILE unless FILE is already there, then checks
# the SHA-256 checksum. A file with another checksum is refused and removed.
set -eu
[ $# -eq 3 ] || { echo "usage: tools/fetch.sh URL FILE SHA256" >&2; exit 2; }
url=$1 file=$2 wanted=$3
sum() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1
}
mkdir -p "$(dirname "$file")"
if [ ! -f "$file" ]; then
  echo "Downloading $url"
  curl -fL --retry 3 -o "$file.part" "$url"
  mv "$file.part" "$file"
fi
found=$(sum "$file")
if [ "$found" != "$wanted" ]; then
  rm -f "$file"
  echo "$file has the checksum $found, not $wanted. It was removed; nothing of it was used." >&2
  exit 1
fi
echo "$(basename "$file"): checksum right"
