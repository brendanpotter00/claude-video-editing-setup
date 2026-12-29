#!/bin/bash
# The copy to send: same pixels, same sound, under 28 MB, two passes.   ./phone.sh ../renders/NAME.mp4   About 1.5 minutes.
set -e; R=$(cd "$(dirname "$0")/../../.." && pwd); [ -n "$PHONE_IN_LANE" ] || PHONE_IN_LANE=1 exec "$R/scripts/lane.sh" video "$0" "$@"
f=$(cd "$(dirname "${1:?video}")" && pwd)/$(basename "$1"); o=${f%.mp4}-phone.mp4; t=$(mktemp -d "${TMPDIR:-/tmp}/phone.XXXXXX"); trap 'rm -f "$t/p-0.log" "$t/p-0.log.mbtree"; rmdir "$t"' EXIT
# small enough already: only a copy, a second coding makes nothing better
if [ "$(wc -c < "$f")" -lt 27000000 ]; then ffmpeg -y -v error -i "$f" -c copy -map_metadata -1 -movflags +faststart "$o"; echo "$o"; exit; fi
d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$f"); b=$($R/tools/voice/.venv/bin/python -c "print(min(12000, int(26.6e6*8/$d/1000-196)))")
C="-c:v libx264 -preset slow -b:v ${b}k -maxrate $((b*2))k -bufsize $((b*3))k -pix_fmt yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv -passlogfile $t/p"
ffmpeg -y -v error -i "$f" $C -pass 1 -an -f null -; ffmpeg -y -v error -i "$f" $C -pass 2 -c:a copy -map_metadata -1 -movflags +faststart "$o"; ls -l "$o" | awk '{printf "%.1f MB  ", $5/1e6}'; echo "$o"
