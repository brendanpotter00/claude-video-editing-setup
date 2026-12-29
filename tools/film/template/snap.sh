#!/bin/bash
# Stills with the covered areas drawn on in red.   ./snap.sh OUTDIR 0 1.5 heat2 heat2+10 ..
# A number = seconds of the finished film; a name from src/timing.ts = that moment (+10 = ten frames of film time later).
# KEEP=1 uses the last bundle again. SAMPLES=24 SCALE=1 for the real picture. PLAIN=1 without the areas. OUTDIR/sheet.png shows all of them.
set -eo pipefail; cd "$(dirname "$0")"; out=${1:?outdir}; shift; mkdir -p "$out"; R=../../..; PY=$R/tools/voice/.venv/bin/python; v=${SPEED:-$(cat src/speed.json)}
[ -n "$KEEP" ] && [ -d .bundle ] || PICTURE=1 ./prepare.sh
fs=$(tools/run.sh tools/marks.mts | $PY -I -c "
import json,sys,re
T=json.load(sys.stdin); v=float(sys.argv[1]); end=round(T['end']/v)-1
for x in sys.argv[2:]:
    if re.fullmatch(r'[\d.]+',x): f=round(float(x)*30)
    else:
        m=re.fullmatch(r'(\w+?)([+-]\d+)?',x)
        if not m or m[1] not in T: sys.exit(f'no moment called {x} in src/timing.ts')
        f=round((T[m[1]]+int(m[2] or 0))/v)
    print(min(max(f,0),end))" "$v" "$@" | awk '!s[$0]++')
export out v; export PROPS="{\"samples\":${SAMPLES:-8},\"captions\":${CAP:-true},\"speed\":$v}"
for f in $fs; do echo $f; done | xargs -P 3 -I{} $R/scripts/lane.sh pics $R/node_modules/.bin/remotion still .bundle Film "$out/f{}.png" --frame={} --scale=${SCALE:-0.5} --props="$PROPS" --timeout=180000 --log=error > /dev/null
$PY -I - "$out" "${PLAIN:-}" $fs <<'P'
import sys, subprocess
out, plain, fs = sys.argv[1], sys.argv[2], sys.argv[3:]; n = len(fs); c = min(n, 6)
A = '' if plain else ',' + ','.join(f'drawbox={b}:red@0.28:fill' for b in ('0:0:1080:290', '0:1250:1080:670', '0:290:70:960', '890:290:190:960', '780:840:110:410'))
for f in fs: subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', f'{out}/f{f}.png', '-vf', f'scale=1080:1920{A}', f'{out}/t{int(f) / 30:05.2f}.png'], check=True)
fg = ''.join(f'[{i}]scale=360:640[v{i}];' for i in range(n)) + ''.join(f'[v{i}]' for i in range(n)) + (f'xstack=inputs={n}:fill=black:layout=' + '|'.join(f'{(i % c) * 364}_{(i // c) * 644}' for i in range(n)) if n > 1 else 'null')
subprocess.run(['ffmpeg', '-v', 'error', '-y', *sum((['-i', f'{out}/t{int(f) / 30:05.2f}.png'] for f in fs), []), '-filter_complex', fg, '-frames:v', '1', f'{out}/sheet.png'], check=True)
P
for f in $fs; do rm "$out/f$f.png"; done; echo "$out/sheet.png"
