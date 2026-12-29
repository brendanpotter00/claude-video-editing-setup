#!/bin/bash
# The finished film, full size, at the final speed.   ./render.sh NAME   writes ../renders/NAME.mp4
#   SPEED=1.25    the speed of src/speed.json; every picture is rendered for its own moment, the sound keeps its pitch
#   SAMPLES=24    blur samples a frame       FRAMES=300-389   only a stretch, silent       SOUND=1   only the sound again, over the last picture
# One render page and one film at a time (lane 3d): with two, frames come out scrambled.
set -e; cd "$(dirname "$0")"; n=${1:?name}; v=${SPEED:-$(cat src/speed.json)}; R=../../..; PY=$R/tools/voice/.venv/bin/python; D=../renders; W=$D/.$n; mkdir -p $D
free=$(df -Pk . | awk 'NR==2 {printf "%d", $4 / 1048576}'); [ "$free" -ge 5 ] || { echo "only $free GB free, a render needs room: stop"; exit 1; }
[ -n "$KEEP" ] || ./prepare.sh
if [ -z "$SOUND" ]; then
  s=$(date +%s); $R/scripts/lane.sh 3d bash -c 'echo "in the lane after $(( $(date +%s) - $1 )) s"; shift; exec "$@"' - $s $R/node_modules/.bin/remotion render .bundle Film $W.silent.mp4 --props="{\"samples\":${SAMPLES:-24},\"captions\":true,\"speed\":$v}" --muted --concurrency=1 --crf=${CRF:-16} --scale=${SCALE:-1} ${FRAMES:+--frames=$FRAMES} --log=error --timeout=240000
  if [ -n "$FRAMES" ]; then mv $W.silent.mp4 $D/$n.mp4; echo "$D/$n.mp4 (silent stretch)"; exit; fi
  $PY tools/patch.py $W.silent.mp4 . $W.709.mp4 # to standard video colour (bt709)
fi
# no -shortest here: beside a copied picture it drops the last frames, and the loop jumps
# the sound: the other speed at the same pitch, one straight gain to -14 LUFS, a limiter for the peaks
# without a voice only effects: they keep the level they would have beside one
if [ ! -f public/vo.wav ]; then g=3; else g=$(ffmpeg -hide_banner -nostats -i public/mix.wav -af "atempo=$v,ebur128" -f null - 2>&1 | awk '/^ +I:/ {x=$2} END {print -14 - x + 0.5}') ; fi # half a dB more, for what the limiter takes away
ffmpeg -y -v error -i $W.709.mp4 -i public/mix.wav -map 0:v -map 1:a -c:v copy -map_metadata -1 -af "atempo=$v,volume=${g}dB,aresample=192000,alimiter=limit=0.70:attack=1:release=50:level=false,aresample=48000" -ar 48000 -c:a aac -b:a 192k -movflags +faststart $D/$n.mp4
rm -f $W.silent.mp4; echo $D/$n.mp4 # $W.709.mp4 stays for SOUND=1
