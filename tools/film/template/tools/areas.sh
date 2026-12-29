#!/bin/bash
# One frame a second with the covered areas drawn on it in red (free: x 70 to 890, y 290 to 1250, and left of x 780 below y 840).   tools/areas.sh VIDEO OUT_PREFIX [frames a second]
set -e; v=$1; o=$2; f=${3:-1}; A="scale=1080:1920,drawbox=0:0:1080:290:red@0.28:fill,drawbox=0:1250:1080:670:red@0.28:fill,drawbox=0:290:70:960:red@0.28:fill,drawbox=890:290:190:960:red@0.28:fill,drawbox=780:840:110:410:red@0.28:fill"
rm -f "$o"-*.png; ffmpeg -v error -y -i "$v" -vf "fps=$f,$A,scale=270:480,tile=8x3:padding=4" "$o"-%d.png
