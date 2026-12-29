#!/usr/bin/env bash
# Start a picture in one of the looks:   looks/new-shot.sh LOOK FOLDER
#   looks/new-shot.sh glowing-diagrams projects/explainer-01-queue/pictures/shot-1
# Copies the look's template (it runs as it is) and the shared helpers into FOLDER, which must not exist yet.
set -euo pipefail
L="$(cd "$(dirname "$0")" && pwd)"
if [ $# -ne 2 ]; then sed -n '2,4p' "$0" | sed 's/^# //' >&2; echo "looks: $(cd "$L" && ls -d */template | sed 's#/template##' | tr '\n' ' ')" >&2; exit 2; fi
[ -d "$L/$1/template" ] || { echo "error: looks/$1/template does not exist" >&2; exit 1; }
[ ! -e "$2" ] || { echo "error: $2 already exists" >&2; exit 1; }
mkdir -p "$(dirname "$2")"
cp -R "$L/$1/template" "$2"
if [ -f "$2/picture.html" ] && grep -q 'src="lib.js"' "$2/picture.html"; then cp "$L/shared/lib.js" "$2/"; fi
echo "$2 is ready. How to go on: looks/$1/README.md"
