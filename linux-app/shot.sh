#!/bin/sh
# Saves what the virtual display shows as local/run/shots/<name>.png.
set -eu
docker exec alice-run sh -c 'import -window root "/work/run/shots/'"$1"'.png"'
