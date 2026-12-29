#!/bin/bash
# Voice and words in, sound laid, code checked, film bundled. draft.sh and render.sh call it; about 10 s.
# Without a voice it takes word times guessed from script.md: for captions only, or to build pictures before the voice is there.   PICTURE=1: no sound, for snap.sh.
set -e; cd "$(dirname "$0")"; R=../../..; B=$R/node_modules/.bin; PY=$R/tools/voice/.venv/bin/python; mkdir -p public
if [ -s ../voice/words.json ]; then cp ../voice/words.json src/words.json; cp ../voice/vo.wav public/vo.wav
else rm -f public/vo.wav; [ ! -f ../script.md ] || $PY $R/tools/film/filmscript.py ../script.md --standin src/words.json; echo "no voice/words.json: captions only, word times guessed from the script"; fi
$B/tsc -p .
if [ -z "$PICTURE" ]; then tools/run.sh tools/marks.mts events > audio/events.json; $PY audio/mix.py; fi
rm -rf ./.bundle; $B/remotion bundle src/index.ts --out-dir .bundle --log=error > /dev/null
