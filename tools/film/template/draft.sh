#!/bin/bash
# The whole film at half size and at the final speed, with voice, title, captions and sound: ../renders/draft-1.mp4, draft-2.mp4 ..   About 4 minutes for a minute of film.
set -e; cd "$(dirname "$0")"; i=1; while [ -e ../renders/draft-$i.mp4 ]; do i=$((i + 1)); done
SCALE=0.5 SAMPLES=${SAMPLES:-8} CRF=18 ./render.sh draft-$i; rm -f ../renders/.draft-$i.709.mp4
