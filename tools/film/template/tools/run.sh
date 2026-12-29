#!/bin/bash
# Runs a small .mts tool that imports the film's own code.   tools/run.sh tools/calm.mts [arguments]
cd "$(dirname "$0")/.."; m=$1; shift; t=$(mktemp ./.run.XXXXXX); trap 'rm -f "$t"' EXIT
../../../node_modules/.bin/esbuild "$m" --bundle --platform=node --format=esm --jsx=automatic --packages=bundle --external:react --external:remotion --loader:.json=json --log-level=error > "$t" && node --input-type=module - "$@" < "$t"
