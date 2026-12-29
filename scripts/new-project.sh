#!/usr/bin/env bash
# Start a film: projects/NAME/ with starter texts and a film that renders as it stands.
#
#   scripts/new-project.sh NAME             three.js: things with depth, light and a camera
#   scripts/new-project.sh NAME --flat      drawn lines: diagrams, systems, code
#
# NAME in lowercase with dashes, like why-queues-grow. How to go on: tools/film/README.md
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
name="" flat=""
for a in "$@"; do case "$a" in --flat) flat=1 ;; -h | --help) sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;; *) name="$a" ;; esac; done
[[ "$name" =~ ^[a-z0-9][a-z0-9-]*$ ]] || { sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
P="$ROOT/projects/$name"
[ ! -e "$P" ] || { echo "error: projects/$name is already there" >&2; exit 1; }
mkdir -p "$P"/{voice,renders,qa,film}
cp "$ROOT/tools/film/start/"*.md "$P/"
# what the template's own tests leave behind stays there
(cd "$ROOT/tools/film/template" && tar -c --exclude .bundle --exclude '.run.*' --exclude public --exclude __pycache__ \
  --exclude audio/cues.json --exclude audio/events.json --exclude audio/asset-manifest.json -f - .) | tar -x -C "$P/film" -f -
if [ -n "$flat" ]; then rm "$P/film/src/set.ts"; cp -R "$ROOT/tools/film/flat/." "$P/film/"; fi
echo "Created projects/$name. The film in it is an example: replace script.md and the files marked EDIT in film/src and film/audio."
echo "Next: tools/film/README.md"
