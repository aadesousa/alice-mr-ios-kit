#!/bin/sh
# Starts the Linux build on a virtual 1280x720 display inside a detached container, alice-run.
#   linux-app/run.sh /path/to/alice.iso [game options...]
# Then:
#   printf 'start\nwait 1\na\n' > local/run/input.txt     play the scripted pad (input_script.cpp)
#   linux-app/shot.sh name                                 save local/run/shots/name.png
#   docker logs alice-run                                  the game's log
#   docker stop alice-run                                  quit
# The sound goes to a virtual output; RUN_RECORD=1 records it to local/run/sound.wav.
# The logo films at start are skipped, as in the iPhone app; --kernel.command_line= brings them back.
set -eu
project=$(cd "$(dirname "$0")/.." && pwd)
iso=$(realpath "$1")
shift
mkdir -p "$project/local/run/shots"
rm -f "$project/local/run/input.txt"
docker rm -f alice-run >/dev/null 2>&1 || true
exec docker run -d --init --name alice-run --user "$(id -u):$(id -g)" --device /dev/dri/renderD128 \
  --memory 8g --cpus 6 --cpu-shares 256 --shm-size 2g --ulimit core=0 --cap-add SYS_PTRACE \
  -v "$project/local:/work" -v "$iso:/disc/alice.iso:ro" -w /work/run \
  -e HOME=/tmp -e XDG_RUNTIME_DIR=/tmp/xdg -e SDL_AUDIO_DRIVER=pulseaudio -e DISPLAY=:9 -e ALICE_INPUT=/work/run/input.txt \
  -e MESA_VK_WSI_DEBUG=sw -e RUN_RECORD="${RUN_RECORD:-0}" -e LAUNCH="${LAUNCH:-}" \
  alice-linux sh -c '
    mkdir -m 700 /tmp/xdg
    Xvfb :9 -screen 0 1280x720x24 >/dev/null 2>&1 &
    pulseaudio -n --exit-idle-time=-1 --daemonize=yes \
      -L "module-null-sink sink_name=out" -L "module-native-protocol-unix" >/dev/null 2>&1
    sleep 1
    [ "$RUN_RECORD" = 1 ] && parec -d out.monitor --file-format=wav /work/run/sound.wav &
    exec nice -n 10 $LAUNCH /work/build-linux/alice --app.root=/work/run --title.game_root=/disc/alice.iso \
      --hid.shared_pads=true --kernel.headless=true \
      --kernel.command_line=-nostartupmovies "$@"' sh "$@"
