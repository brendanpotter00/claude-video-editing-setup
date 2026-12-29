"""Voice + effects, no music. The machine; what sounds when is sounds.py. prepare.sh runs it.
Every effect takes its frame from EVENTS in src/timing.ts. Writes public/mix.wav (about -14 LUFS, speed 1), audio/cues.json
(what sounds when, from which file) and ../asset-manifest.json (the recordings used, with maker and licence).
Levels: the voice at -17 dB RMS while it speaks, each effect at the peak given in sounds.py, effects 4 dB lower under words."""
import json, os, subprocess, sys
import numpy as np
from dsp import *
import designed as D

REPO = os.path.abspath(f'{ROOT}/../../..')
LIB = f'{REPO}/.claude/skills/video-edit/assets/sfx'
CAT = {x['file']: x for x in json.load(open(f'{LIB}/catalog.json'))}
E = json.load(open(f'{HERE}/events.json')); FPS = 30; TOT = E['total'] / FPS; N = int(TOT * SR) + SR
W = json.load(open(f'{ROOT}/src/words.json'))
fx, bed, cues, _c = np.zeros((N, 2)), np.zeros((N, 2)), [], {}


def rec(name):
    """A recording of the pack, by file name without its ending."""
    if name not in _c:
        f = next((f'{LIB}/{name}{e}' for e in ('.flac', '.wav') if os.path.exists(f'{LIB}/{name}{e}')), None) or sys.exit(f'no recording called {name} in {LIB}')
        _c[name] = (os.path.basename(f), read(f))
    return _c[name][1].copy()


def file(name):
    rec(name)
    return _c[name][0]


def lay(ev, x, peak, src, at=None):
    """Put sound x at the event (or at second `at`), its loudest sample at `peak` dBFS. src = the file name, or 'designed ..'."""
    t = max(0, ev['fr'] / FPS if at is None else at)
    put(fx, x * db(peak) / (np.abs(x).max() + 1e-9), t)
    cues.append({'t': round(t, 2), 'id': ev['id'], 'what': ev['what'], 'sound': src, 'peak_db': peak})


def pan(x, p): return stereo(x.mean(1), p) * 1.2


def speed(x, r):
    i = np.arange(0, len(x) - 1, r); a = i.astype(int); w = (i - a)[:, None]
    return x[a] * (1 - w) + x[a + 1] * w


def cut(name, a, d, r=.25, r0=.02): return fade(rec(name)[int(a * SR):int((a + d) * SR)], r0, r)


def loop(name, d, a=.3, r=.4):
    x = rec(name); k = int(np.ceil(d * SR / len(x))) + 1
    return fade(np.concatenate([x] * k)[:int(d * SR)], a, r)


def whoosh(ev, dur, peak, lo=220, hi=2200, a=-.3, b=.3, at=None): lay(ev, D.whoosh(dur, lo, hi, a, b), peak, 'designed whoosh', at)
def thud(ev, peak, f=70, d=.45, at=None): lay(ev, pan(D.thud(f, d), ev.get('x') or 0), peak, 'designed thud', at)


def under(x, rms, src):
    """Quiet air under the whole film, so the gaps are not dead."""
    x = x[:N]; bed[:len(x)] += x * db(rms) / (np.sqrt((x ** 2).mean()) + 1e-9)
    cues.append({'t': 0, 'id': 'bed', 'what': 'quiet air under everything', 'sound': src, 'peak_db': f'rms {rms}'})


def main():
    import sounds
    for ev in E['events']:
        ev = {**ev, 'dur': (ev.get('dur') or 20) / FPS}
        n = len(cues); sounds.play(ev, *ev['id'].partition('.')[::2])
        if len(cues) == n: sys.exit(f"no sound for {ev['id']} in sounds.py")
    sounds.air(N / SR)
    v, talk = np.zeros((N, 2)), np.zeros(N)
    voice = os.path.exists(f'{ROOT}/public/vo.wav')
    if voice:
        y = read(f'{ROOT}/public/vo.wav')[:N]; v[:len(y)] = y
        v *= db(-17) / np.sqrt((v ** 2).mean() / max(1e-9, (np.abs(v[:, 0]) > .01).mean()))
        for w in W: talk[int(max(0, w['s'] - .08) * SR):int((w['e'] + .12) * SR)] = 1
        talk = lp(talk, 6, 1).clip(0, 1)
    mix = fade((v + fx * (1 - .37 * talk[:, None]) + bed)[:int(TOT * SR)], .003, .12)
    out, tmp = f'{ROOT}/public/mix.wav', f'{ROOT}/public/_pre.wav'
    write(tmp, mix * db(-6)); g = 0
    for _ in range(4 if voice else 1):  # without a voice there is nothing to measure the loudness by
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', tmp, '-af', f'volume={g + 6}dB,aresample=192000,alimiter=limit=0.80:attack=4:release=80:level=false,aresample=48000', '-c:a', 'pcm_s16le', out], check=True)
        i = loudness(out)['I']; g += -14 - i
        if abs(-14 - i) < .15: break
    os.remove(tmp)
    json.dump(sorted(cues, key=lambda c: c['t']), open(f'{HERE}/cues.json', 'w'), indent=1)
    used = sorted({c['sound'].split(',')[0] for c in cues if not c['sound'].startswith('designed')})
    json.dump([{'file': u, **{q: CAT.get(u, {}).get(q) for q in ('id', 'title', 'creator', 'source_url', 'rights_status', 'license')}} for u in used], open(f'{ROOT}/../asset-manifest.json' if os.path.exists(f'{ROOT}/../script.md') else f'{HERE}/asset-manifest.json', 'w'), indent=1)
    print(f'sound: {len(cues)} cues, {len(used)} recordings, {TOT:.2f} s, {i:.1f} LUFS' + ('' if voice else ', NO VOICE'))
    doubt = [u for u in used if not CAT.get(u, {}).get('license')]
    if doubt: print('NO LICENCE IN catalog.json, find it out before you publish:', ', '.join(doubt))


if __name__ == '__main__':
    sys.modules['mix'] = sys.modules['__main__']  # sounds.py imports these helpers
    main()
