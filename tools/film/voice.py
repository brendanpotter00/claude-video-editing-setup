#!/usr/bin/env python3
"""The narrator says the whole script.md of a film.

  PY=tools/voice/.venv/bin/python
  $PY tools/film/voice.py projects/NAME                 every line, five takes each; lines whose words did not change keep their takes
  $PY tools/film/voice.py projects/NAME --line 8        eight more takes of line 8, all its takes compete again
  $PY tools/film/voice.py projects/NAME --pick 8=3      take 3 of line 8, whatever the scores say (--pick 8=auto undoes it)
  $PY tools/film/voice.py projects/NAME --voice X       another narrator from tools/voice/narrators/; it is remembered for this film

Writes voice/vo.wav, voice/words.json [{w, s, e, l}] (seconds as recorded, l = line) and voice/doubtful.txt.
Loading takes 15 s, a take about as long as it sounds or a little more: 11 lines of five takes need about 10 minutes.
Your own recording instead: tools/voice/recording.py"""
import argparse, difflib, hashlib, json, re, subprocess, sys, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path[:0] = [str(HERE), str(ROOT / "tools/voice"), str(ROOT / "scripts")]
from filmscript import Script, plain
from lane import turn

LONGEST = 0.40  # no silence is longer than this, in seconds as recorded, unless script.md asks for it
PAUSE = 0.28  # before a line


def key(said, voice):
    return hashlib.sha1((voice + " " + " ".join(said.split())).encode()).hexdigest()[:6]


def names(lines, takes, voice):
    """NN-abc123: the number is the line's place, the letters its words and the narrator. A line that moved keeps its takes under the new number."""
    out = []
    for x in lines:
        k, want = key(x["said"], voice), f"{x['n']:02d}-{key(x['said'], voice)}"
        for f in list(takes.glob(f"*-{k}.*wav")) if not list(takes.glob(f"{want}.try*.wav")) else []:
            f.rename(takes / (want + f.name[len(want):]))
        out.append(want)
    return out


MAKE = """import sys, json; sys.path.insert(0, sys.argv[1])
from pathlib import Path
import soundfile as sf, narrator, sound
from engine import Voice
jobs, d, v = json.loads(sys.argv[2]), Path(sys.argv[3]), narrator.voice_dir(sys.argv[4])
todo = [(n, t, k) for n, t, tries in jobs for k in range(1, tries + 1) if not (d / f'{n}.try{k}.wav').exists()]
if todo:
    said = (v / 'voice.txt').read_text().strip()
    with Voice() as m:
        for n, t, k in todo:
            sf.write(d / 'half.wav', m.make(' ' + t, k, sample=v / 'voice.wav', sample_text=said), sound.SR, subtype='PCM_24')
            (d / 'half.wav').rename(d / f'{n}.try{k}.wav')
            print(f'{n}.try{k} made', flush=True)
"""


def take(jobs, takes, voice):
    """jobs [(name, text, tries)]. In a process of its own: the engine ends itself when memory runs low, finished takes are kept, so go on."""
    for go in range(40):
        r = subprocess.run([sys.executable, "-c", MAKE, str(ROOT / "tools/voice"), json.dumps(jobs), str(takes), voice])
        if r.returncode == 0:
            return
        if r.returncode != 3:
            sys.exit(f"the voice tool stopped with an error ({r.returncode})")
        print("memory ran low, going on in 20 s", flush=True)
        time.sleep(20)
    sys.exit("memory stayed too low for the voice model")


def judge(lines, ns, takes, picks, voice):
    """The best take of every line: right words first, then closest to the narrator in pitch, tone and pace."""
    import narrator as N, sound as S, soundfile as sf
    from hearing import hear
    d = N.voice_dir(voice)
    sample = sf.read(d / "voice.wav")[0]
    want, colour = S.facts(sample, (d / "voice.txt").read_text().strip()), S.tone(sample)
    files = {n: sorted(takes.glob(f"{n}.try*.wav"), key=lambda f: int(f.stem.split("try")[1])) for n in ns}
    heard = hear([f for v in files.values() for f in v])
    best = []
    for x, n in zip(lines, ns):
        rows = []
        for f in files[n]:
            h = heard[str(f)]
            m = N.judge(sf.read(f)[0], x["said"], " ".join(w["w"] for w in h), want, colour, want["pace"])[1]
            bad = wrong(x["said"], m["heard"])  # numbers and British spelling made equal, which N.judge does not do
            m["score"] += 10 * (bad - m["bad"])
            m.update(line=x["n"], take=int(f.stem.split("try")[1]), file=f.name, text=x["text"], bad=bad)
            rows.append(m)
        p = picks.get(n)
        m = next((r for r in rows if r["take"] == p), None) if p else None
        m = m or min(rows, key=lambda r: r["score"])
        m["picked"], m["of"], m["words"] = bool(p), len(rows), heard[str(takes / m["file"])]
        best.append(m)
        print(f"line {x['n']:2}: take {m['take']} of {len(rows)}{' (picked by hand)' if p else ''}, {m['secs']:.1f} s, pitch {m['pitch_off']:+.1f} st, tone {m['tone_off']:.1f} dB off" + (f", {m['bad']} WORDS DIFFER" if m["bad"] else ""), flush=True)
    return best


def wrong(want, got):
    a, b = plain(want), plain(got)
    if "".join(a) == "".join(b):
        return 0
    return sum(max(j - i, l - k) for o, i, j, k, l in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes() if o != "equal")


def align(line, m):
    """Times for every written word, from the recogniser's words, matched letter by letter. -> [(start, end)], share matched"""
    ws = line["text"].split()
    flat = lambda w: "".join(plain(w))
    said = [flat(Say.spoken(w)) for w in ws]
    a, b, tb = "".join(said), "".join(flat(h["w"]) for h in m["words"]), []
    for h in m["words"]:
        n = len(flat(h["w"]))
        tb += [(h["s"] + (h["e"] - h["s"]) * k / n, h["s"] + (h["e"] - h["s"]) * (k + 1) / n) for k in range(n)]
    import numpy as np
    hit = [None] * len(a)
    for x, y, n in difflib.SequenceMatcher(None, a, b, autojunk=False).get_matching_blocks():
        for k in range(n):
            hit[x + k] = tb[y + k]
    known = [k for k in range(len(a)) if hit[k]]
    if not known:
        sys.exit(f"line {line['n']}: nothing of it was heard, heard: {m['heard']}")
    s, e = (np.interp(range(len(a)), known, [hit[k][i] for k in known]) for i in (0, 1))
    out, k = [], 0
    for w in said:
        n = max(1, len(w))
        k0 = min(k, len(a) - 1)
        out.append((float(s[k0]), float(e[min(k0 + n - 1, len(a) - 1)])))
        k += len(w)
    return out, len(known) / len(a)


def join(lines, best, takes, voice):
    import sound as S, soundfile as sf, numpy as np
    SR, buf, words, low = S.SR, [], [], {}
    for i, (x, m) in enumerate(zip(lines, best)):
        y = sf.read(takes / m["file"])[0]
        y = y if y.ndim == 1 else y.mean(1)
        y = S.low_cut(y)  # no trimming yet, so the recogniser's times keep holding
        loud = np.flatnonzero(np.convolve(np.abs(y), np.ones(480) / 480, "same") > 10 ** (-46 / 20) * np.abs(y).max())
        a, b = max(0, loud[0] - int(.03 * SR)), min(len(y), loud[-1] + int(.09 * SR))
        n = int(.008 * SR)
        t, share = align(x, m)
        if share < .85:
            low[x["n"]] = share
        y = y[a:b].copy()
        y[:n] *= np.linspace(0, 1, n)
        y[-3 * n:] *= np.linspace(1, 0, 3 * n)
        gap = x["pause"] if x["pause"] is not None else 0.10 if i == 0 else PAUSE + (.08 if i == len(lines) - 1 else 0)
        buf.append(np.zeros(int(gap * SR)))
        at = sum(map(len, buf)) / SR - a / SR
        words += [dict(w=w, s=at + s, e=at + e, l=x["n"]) for w, (s, e) in zip(x["text"].split(), t)]
        # long silences inside the line are shortened here, so a pause asked for in script.md stays as asked
        q = np.convolve(np.abs(y), np.ones(480) / 480, "same") < 10 ** (-44 / 20) * np.abs(y).max()
        ed = np.flatnonzero(np.diff(np.r_[0, q.astype(int), 0]))
        base, cuts = sum(map(len, buf)), []
        for p, r in zip(ed[::2], ed[1::2]):
            if p > 0 and r < len(y) and r - p > (LONGEST + .02) * SR:
                mid, h = (p + r) // 2, int(r - p - LONGEST * SR) // 2
                cuts.append((mid - h, mid + h))
        f = int(.006 * SR)
        out, p = [], 0
        for c, d in cuts + [(len(y), len(y))]:
            s = y[p:c].copy()
            if p: s[:f] *= np.linspace(0, 1, f)
            if c < len(y): s[-f:] *= np.linspace(1, 0, f)
            out.append(s)
            p = d
        buf.append(np.concatenate(out))
        mv = lambda t: t - sum(min(max(t * SR - base - c, 0), d - c) for c, d in cuts) / SR
        for w in words:
            if w["l"] == x["n"]:
                w["s"], w["e"] = mv(w["s"]), mv(w["e"])
    y = np.concatenate(buf + [np.zeros(int(1.6 * SR))])
    y *= 10 ** (-2 / 20) / max(1, np.abs(y).max())  # room above the hard consonants
    for w in words:
        w["s"], w["e"] = round(max(0, w["s"]), 3), round(w["e"], 3)
    sf.write(voice / "vo.wav", y, SR, subtype="PCM_24")
    (voice / "words.json").write_text(json.dumps(words, indent=0))
    return words, low, len(y) / SR


def main():
    global Say
    q = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    q.add_argument("project", type=Path, help="the project folder, or its script.md")
    q.add_argument("--tries", type=int, help="takes a line (5; with --line: 8 more)")
    q.add_argument("--line", type=int, action="append", default=[], help="more takes of this line; may be given again")
    q.add_argument("--pick", action="append", default=[], help="8=3: take 3 of line 8; 8=auto: the best score again")
    q.add_argument("--voice", help="a narrator of tools/voice/narrators/")
    o = q.parse_args()
    script = o.project if o.project.suffix == ".md" else o.project / "script.md"
    voice = script.parent / "voice"
    takes = voice / "takes"
    Say = Script(script)
    L = Say.lines
    if not L:
        sys.exit(f"no spoken lines in {script}: a numbered list 1. 2. 3. whose last line says the same as 'Follow line:'")
    for x in L:
        if len(x["said"].split()) > 60:
            sys.exit(f"line {x['n']} has over 60 words, split it")
        if re.search(r"\d", x["said"]):
            print(f"line {x['n']}: digits in the text. Write the number in words, or add a row 'Say: 90% = ninety percent'")
    n = sum(len(x["said"].split()) for x in L)
    print(f"{len(L)} lines, {n} words: about {n / 190 * 60 + 2:.0f} s as recorded, {(n / 190 * 60 + 2) / 1.25:.0f} s at 1.25", flush=True)
    if (voice / "vo.wav").exists() and not takes.exists():
        sys.exit(f"{voice / 'vo.wav'} is a recording of your own. Move it away first, so it is never lost by accident.")
    takes.mkdir(parents=True, exist_ok=True)
    from narrator import DEFAULT, voice_dir
    nf = voice / "narrator.txt"
    who = o.voice or (nf.read_text().strip() if nf.exists() else DEFAULT)
    voice_dir(who)
    nf.write_text(who + "\n")
    with turn("voice"):
        t0 = time.time()
        ns = names(L, takes, who)
        pf = voice / "pick.json"
        picks = json.loads(pf.read_text()) if pf.exists() else {}
        for p in o.pick:
            i, k = p.split("=")
            name = ns[int(i) - 1]
            if k == "auto":
                picks.pop(name, None)
            elif not (takes / f"{name}.try{int(k)}.wav").exists():
                sys.exit(f"line {i} has no take {k}")
            else:
                picks[name] = int(k)
        if o.pick:
            pf.write_text(json.dumps(picks, indent=1))
        have = [len(list(takes.glob(f"{m}.try*.wav"))) for m in ns]
        jobs = [[m, x["said"], h + (o.tries or 8) if x["n"] in o.line else max(h, 1 if o.line or o.pick and h else o.tries or 5)] for m, x, h in zip(ns, L, have)]
        take(jobs, takes, who)
        best = judge(L, ns, takes, picks, who)
        words, low, secs = join(L, best, takes, voice)
        from hearing import hear, text
        got = text(list(hear([voice / "vo.wav"]).values())[0])
    a, b = plain(" ".join(x["said"] for x in L)), plain(got)
    diff = [(a[i:j], b[k:l]) for op, i, j, k, l in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes() if op != "equal" and "".join(a[i:j]) != "".join(b[k:l])]
    doubt = []
    for x, m in zip(L, best):
        why = ([f"{m['bad']} words differ, heard: {m['heard']}"] if m["bad"] else []) + (["the end is cut off"] if m["cut_off"] else []) + ([f"does not sound like the narrator: pitch {m['pitch_off']:+.1f} st (limit 1.5), tone {m['tone_off']:.1f} dB (limit 3.0)" + (", usual for a line this short" if m["secs"] < 3 else "")] if m["drift"] else []) \
            + ([f"only {low[x['n']] * 100:.0f} percent of its letters were heard, so its word times are guesses"] if x["n"] in low else [])
        doubt += [f"line {x['n']}, take {m['take']} of {m['of']}: {w}\n    {x['text']}" for w in why]
    doubt += [f"second hearing of the whole voice: script says {' '.join(p) or '-'}, heard {' '.join(r) or '-'}" for p, r in diff]
    (voice / "doubtful.txt").write_text("\n".join(doubt) + "\n" if doubt else "nothing\n")
    (voice / "report.json").write_text(json.dumps([{k: v for k, v in m.items() if k != "words"} for m in best], indent=1))
    e = words[-1]["e"]
    print(f"voice/vo.wav: {len(words)} words, last word ends at {e:.1f} s as recorded, {e / 1.25:.1f} s at 1.25; {len(words) / (e - words[0]['s']) * 60:.0f} words a minute; made in {time.time() - t0:.0f} s")
    print(f"doubtful: {len(doubt)}" + "".join("\n  " + d for d in doubt))


if __name__ == "__main__":
    main()
