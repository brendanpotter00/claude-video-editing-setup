#!/bin/bash
# strip.sh VIDEO OUT.jpg EVERY(frames) [COLS] [START]: one frame in every N, side by side
v=$1; o=$2; n=$3; c=${4:-9}; s=${5:-0}; t=$(ffprobe -v error -select_streams v -show_entries stream=nb_frames -of csv=p=0 "$v" | tr -d ,); k=$(( (t-s+n-1)/n )); r=$(( (k+c-1)/c ))
ffmpeg -v error -y -i "$v" -vf "select='gte(n,$s)*not(mod(n-$s,$n))',scale=${W:-210}:-2,tile=${c}x${r}" -frames:v 1 -fps_mode vfr -q:v 3 "$o"
