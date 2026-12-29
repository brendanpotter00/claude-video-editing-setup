#!/usr/bin/env bash
# Copy a finished film to finished-videos/NAME.mp4 (git ignores that folder).   scripts/finish.sh NAME
# Takes projects/NAME/renders/NAME.mp4, never a draft or phone copy, and never overwrites.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[ $# -eq 1 ] || { sed -n '2,3p' "$0" | sed 's/^# //' >&2; exit 2; }
src="$ROOT/projects/$1/renders/$1.mp4" dst="$ROOT/finished-videos/$1.mp4"
[ -f "$src" ] || { echo "error: projects/$1/renders/$1.mp4 is not there yet (run: projects/$1/film/render.sh $1)" >&2; exit 1; }
[ ! -e "$dst" ] || { echo "error: finished-videos/$1.mp4 is already there; move or rename it first" >&2; exit 1; }
mkdir -p "$ROOT/finished-videos"
cp "$src" "$dst"
echo "Copied to finished-videos/$1.mp4"
