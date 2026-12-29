#!/usr/bin/env python3
"""Your own recording as the film's voice, on any computer that ./setup.sh hearing ran on.

  tools/voice/.venv/bin/python tools/voice/recording.py PROJECT RECORDING      any sound or film file ffmpeg can read

Writes PROJECT/voice/vo.wav and PROJECT/voice/words.json [{w, s, e, l}], the same two files the narrator writes, so the film goes on from there.
Read script.md aloud in one go, retakes cut out. Where what you said differs from script.md it is printed: change the script, or record again."""
import argparse, difflib, json, subprocess, sys, tempfile
from pathlib import Path
import numpy as np
import soundfile as sf
import sound as S
from hearing import hear

HERE = Path(__file__).resolve().parent
sys.path += [str(HERE.parent / "film"), str(HERE.parents[1] / "scripts")]
from filmscript import Script, plain
from lane import turn


def flat(w):
    """A word as bare letters, numbers in words"""
    return "".join(plain(w))


def load(path):
    """One channel at 48 kHz. Of a stereo file the one with the louder speech: a phone's two channels can cancel each other when mixed."""
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / "x.wav"
        r = subprocess.run(["ffmpeg", "-v", "error", "-nostdin", "-i", str(path), "-vn", "-map_metadata", "-1", "-ar", str(S.SR), "-c:a", "pcm_f32le", str(f)], capture_output=True, text=True)
        if r.returncode:
            sys.exit(f"cannot read {path}: {r.stderr.strip()[-300:]}")
        y = sf.read(f, always_2d=True)[0]
    return max((y[:, i].copy() for i in range(y.shape[1])), key=S.speech_level)


def align(written, heard):
    """[(word, how it is said, line)] and the heard words with their times -> [{w, s, e, l}], share of the letters found, what differs"""
    a, b, tb = "".join(flat(q) for _, q, _ in written), "".join(flat(h["w"]) for h in heard), []
    for h in heard:
        n = len(flat(h["w"]))
        tb += [(h["s"] + (h["e"] - h["s"]) * k / n, h["s"] + (h["e"] - h["s"]) * (k + 1) / n) for k in range(n)]
    hit = [None] * len(a)
    for x, y, n in difflib.SequenceMatcher(None, a, b, autojunk=False).get_matching_blocks():
        for k in range(n):
            hit[x + k] = tb[y + k]
    known = [k for k in range(len(a)) if hit[k]]
    if not known:
        return [], 0, []
    s, e = (np.interp(range(len(a)), known, [hit[k][i] for k in known]) for i in (0, 1))
    out, k = [], 0
    for w, q, line in written:
        n = max(1, len(flat(q)))
        k0 = min(k, len(a) - 1)
        out.append(dict(w=w, s=float(s[k0]), e=float(e[min(k0 + n - 1, len(a) - 1)]), l=line))
        k += len(flat(q))
    p, q = [t for _, x, _ in written for t in plain(x)], [t for h in heard for t in plain(h["w"])]
    diff = [(" ".join(p[i:j]) or "nothing", " ".join(q[m:n]) or "nothing") for o, i, j, m, n in difflib.SequenceMatcher(None, p, q, autojunk=False).get_opcodes() if o != "equal" and "".join(p[i:j]) != "".join(q[m:n])]
    return out, len(known) / len(a), diff


def main():
    q = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    q.add_argument("project", type=Path)
    q.add_argument("recording", type=Path)
    o = q.parse_args()
    script = o.project / "script.md"
    if not script.exists():
        sys.exit(f"{script} is not there")
    film = Script(script)
    lines = film.lines
    if not lines:
        sys.exit(f"no spoken lines in {script}: a numbered list 1. 2. 3. whose last line says the same as 'Follow line:'")
    y = S.low_cut(load(o.recording))
    a, b, _ = S.talking(y)
    y = S.fade(y[max(0, int((a - 0.1) * S.SR)):int((b + 0.15) * S.SR)].copy())
    y = np.concatenate([S.limit(y * 10 ** ((S.LOUDNESS - S.loudness(y)) / 20), 10 ** (S.CEILING / 20)), np.zeros(int(1.6 * S.SR))])
    voice = o.project / "voice"
    voice.mkdir(exist_ok=True)
    if (voice / "vo.wav").exists():
        sys.exit(f"{voice / 'vo.wav'} is already there. Move it away first, so a voice is never lost by accident.")
    sf.write(voice / "vo.wav", y, S.SR, subtype="PCM_24")
    with turn("voice"):
        heard = [h for h in hear([voice / "vo.wav"])[str(voice / "vo.wav")] if flat(h["w"])]
    words, share, diff = align([(w, film.spoken(w), x["n"]) for x in lines for w in x["text"].split()], heard)
    if share < 0.85:
        (voice / "vo.wav").unlink()
        sys.exit(f"only {share * 100:.0f} percent of script.md was heard in this recording, so nothing was written. Heard: {' '.join(h['w'] for h in heard)}")
    for w in words:
        w["s"], w["e"] = round(max(0, w["s"]), 3), round(w["e"], 3)
    (voice / "words.json").write_text(json.dumps(words, indent=0))
    print(f"voice/vo.wav: {len(words)} words, the last one ends at {words[-1]['e']:.1f} s")
    for p, h in diff:
        print(f"differs: script.md says {p}, heard {h}")


if __name__ == "__main__":
    main()
