#!/bin/bash
# The copy for a viewer who must judge the pictures alone: no sound, no metadata, a neutral name, a plain bar over the caption line.
#   tools/film/mute.sh VIDEO [FOLDER]     writes FOLDER/clip.mp4; without a folder a new one with a meaningless name
# Captions never move, so one fixed bar hides them: x 60 to 790, y 1172 to 1260 of a 1080 x 1920 frame, scaled with the video. About 10 s.
set -euo pipefail
[ $# -ge 1 ] && [ -f "$1" ] || { echo "usage: tools/film/mute.sh VIDEO [FOLDER]" >&2; exit 2; }
if [ -n "${2:-}" ]; then mkdir -p "$2"; d=$(cd "$2" && pwd); else d=$(mktemp -d "${TMPDIR:-/tmp}/clip.XXXXXX"); fi
[ ! -e "$d/clip.mp4" ] || { echo "$d/clip.mp4 is there already, give another folder" >&2; exit 1; }
bar="drawbox=x=iw*60/1080:y=ih*1172/1920:w=iw*730/1080:h=ih*88/1920:color=0x7f7f7f:t=fill"
"$(cd "$(dirname "$0")/../.." && pwd)/scripts/lane.sh" video ffmpeg -nostdin -v error -i "$1" -map 0:v:0 -an -sn -dn -vf "$bar" -c:v libx264 -preset fast -crf 19 -pix_fmt yuv420p \
  -colorspace bt709 -color_primaries bt709 -color_trc bt709 -map_metadata -1 -map_chapters -1 -fflags +bitexact -flags:v +bitexact -movflags +faststart "$d/clip.mp4"
echo "$d/clip.mp4"
echo "Tell the viewer: A grey bar hides part of the picture on purpose."
