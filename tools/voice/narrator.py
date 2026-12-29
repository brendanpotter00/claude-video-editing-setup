#!/usr/bin/env python3
"""The narrator: a made-up voice that says your lines. Works offline once ./setup.sh voice has run.

  PY=tools/voice/.venv/bin/python
  $PY tools/voice/narrator.py list                                        which narrators there are
  $PY tools/voice/narrator.py say "The words to say." -o line.wav         one line
  $PY tools/voice/narrator.py say --lines lines.txt -o folder/            one line per row: 01.wav, 02.wav ... and report.json
  $PY tools/voice/narrator.py invent voices.json -o folder/               try out new voices from a description
  $PY tools/voice/narrator.py keep NAME take.wav "Its exact words."       freeze one as narrators/NAME/

A narrator is a folder, narrators/NAME/: voice.wav, its exact words in voice.txt, and where it came from in about.txt.
`say` makes a few tries of each line and keeps the one with the right words whose pitch, tone and pace are closest to the sample.
Whose voice it may be: README.md beside this file. How to add one: docs/add-a-narrator.md"""
import argparse, json, sys, tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.append(str(HERE.parents[1] / "scripts"))
from lane import turn
VOICES = HERE / "narrators"
DEFAULT = "deep-british"
PITCH_DRIFT, TONE_DRIFT = 1.5, 3.0  # semitones, dB: past these a line no longer sounds like the sample
LONGEST = 60  # words in one go; the model drifts on longer text


def voices():
    return sorted(d.name for d in VOICES.iterdir() if (d / "voice.wav").exists() and (d / "voice.txt").exists())


def voice_dir(name):
    if name not in voices():
        sys.exit(f"no narrator called {name}. There are: {', '.join(voices()) or 'none'}")
    return VOICES / name


def judge(y, text, heard, want, colour, pace):
    """How far one try is from the sample. Smaller is better."""
    import numpy as np, sound as S
    r, c = S.levels(y), S.clean(y)
    m = S.facts(c, text)
    m.update(text=text, heard=heard, bad=S.wrong(text, heard), cut_off=bool(r[-2:].max() > np.percentile(r, 95) - 25),
             pitch_off=float(12 * np.log2(m["pitch"] / want["pitch"])), tone_off=float(np.sqrt(np.mean((S.tone(c) - colour) ** 2))))
    m["score"] = 10 * m["bad"] + 2 * m["cut_off"] + abs(m["pitch_off"]) / PITCH_DRIFT + m["tone_off"] / TONE_DRIFT + abs(m["pace"] - pace) / 0.4
    m["drift"] = abs(m["pitch_off"]) > PITCH_DRIFT or m["tone_off"] > TONE_DRIFT
    return c, m


def say_lines(texts, out, name=DEFAULT, tries=3, seed=1, pace=None):
    """Write out/NN.wav for every text and return what was measured. pace is words a second while talking; the sample's own when left out."""
    import soundfile as sf, sound as S
    from engine import Voice
    from hearing import hear, text as as_text
    d = voice_dir(name)
    said, sample = (d / "voice.txt").read_text().strip(), sf.read(d / "voice.wav")[0]
    want, colour = S.facts(sample, said), S.tone(sample)
    for t in texts:
        if len(S.words(t)) > LONGEST:
            sys.exit(f"over {LONGEST} words, split it: {t[:60]}...")
    out.mkdir(parents=True, exist_ok=True)
    made = [(i, k, out / f"{i:02d}.try{k}.wav") for i in range(1, len(texts) + 1) for k in range(seed, seed + tries)]
    with Voice() as v:
        for i, k, f in made:
            sf.write(f, v.make(" " + texts[i - 1], k, sample=d / "voice.wav", sample_text=said), S.SR, subtype="PCM_24")
            print(f"{f.stem} made", flush=True)
    heard, report = hear([f for *_, f in made]), []
    for i, t in enumerate(texts, 1):
        rows = [(*judge(sf.read(f)[0], t, as_text(heard[str(f)]), want, colour, pace or want["pace"]), k) for n, k, f in made if n == i]
        y, m, k = min(rows, key=lambda x: x[1]["score"])
        m.update(line=i, seed=k)
        sf.write(out / f"{i:02d}.wav", y, S.SR, subtype="PCM_24")
        report.append(m)
        print(f"{i:02d}: try {k}, {m['secs']:.1f} s, {m['wpm']:.0f} words a minute, pitch {m['pitch_off']:+.1f} semitones and tone {m['tone_off']:.1f} dB off the sample"
              + (f", {m['bad']} WORDS DIFFER, heard: {m['heard']}" if m["bad"] else "") + (", DRIFTED" if m["drift"] else "") + (", THE END IS CUT OFF" if m["cut_off"] else ""), flush=True)
    return report


def invent(file, out, seeds):
    """file: {"text": "...", "voices": {"name": "description", ...}}. Every voice says the same text, one take a seed."""
    import soundfile as sf, sound as S
    from engine import Voice
    from hearing import hear, text as as_text
    j = json.loads(file.read_text())
    out.mkdir(parents=True, exist_ok=True)
    made = [(name, k, out / f"{name}.{k}.wav") for name in j["voices"] for k in seeds]
    with Voice() as v:
        for name, k, f in made:
            sf.write(f, S.clean(v.make(j["text"], k, description=j["voices"][name])), S.SR, subtype="PCM_24")
            print(f.name, "made", flush=True)
    heard = hear([f for *_, f in made])
    for name, k, f in made:
        m, h = S.facts(sf.read(f)[0], j["text"]), as_text(heard[str(f)])
        bad = S.wrong(j["text"], h)
        print(f"{f.name:28} {m['secs']:5.1f} s  {m['wpm']:4.0f} words a minute  {m['pitch']:4.0f} Hz" + (f"  {bad} words differ: {h}" if bad else ""))


def keep(name, take, text, about):
    import numpy as np, soundfile as sf, sound as S
    y, sr = sf.read(take)
    if sr != S.SR or y.ndim != 1 or not 5 <= len(y) / sr <= 30:
        sys.exit(f"the sample must be one channel, 48 kHz and 5 to 30 s long: ffmpeg -i {take} -ac 1 -ar 48000 -map_metadata -1 sample.wav")
    d = VOICES / name
    if (d / "voice.wav").exists():
        sys.exit(f"{d} already holds a voice. Move it away first, so a frozen voice is never lost by accident.")
    d.mkdir(parents=True, exist_ok=True)
    y = np.pad(S.clean(y, 0.05, 0.25), (0, S.SR // 5))
    sf.write(d / "voice.wav", y * 10 ** ((-20 - S.speech_level(y)) / 20), S.SR, subtype="PCM_24")
    (d / "voice.txt").write_text(text.strip() + "\n")
    (d / "about.txt").write_text(about.strip() + "\n")
    print("kept", d)


def main():
    q = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    s = q.add_subparsers(dest="do", required=True)
    s.add_parser("list")
    a = s.add_parser("say")
    a.add_argument("text", nargs="?")
    a.add_argument("--lines", type=Path)
    a.add_argument("-o", "--out", type=Path, required=True)
    a.add_argument("--voice", default=DEFAULT)
    a.add_argument("--tries", type=int, default=3)
    a.add_argument("--seed", type=int, default=1)
    a.add_argument("--pace", type=float, help="words a second while talking")
    b = s.add_parser("invent")
    b.add_argument("file", type=Path)
    b.add_argument("-o", "--out", type=Path, required=True)
    b.add_argument("--seeds", type=int, nargs="+", default=[1, 2, 3])
    c = s.add_parser("keep")
    c.add_argument("name")
    c.add_argument("take", type=Path)
    c.add_argument("text")
    c.add_argument("--about", required=True, help="where this voice came from: invented how, or whose it is and their written yes")
    o = q.parse_args()
    if o.do == "list":
        for n in voices():
            print(f"{n}{' (default)' if n == DEFAULT else ''}")
    elif o.do == "invent":
        with turn("voice"):
            invent(o.file, o.out, o.seeds)
    elif o.do == "keep":
        keep(o.name, o.take, o.text, o.about)
    elif o.lines:
        with turn("voice"):
            r = say_lines([x.strip() for x in o.lines.read_text().splitlines() if x.strip()], o.out, o.voice, o.tries, o.seed, o.pace)
        (o.out / "report.json").write_text(json.dumps(r, indent=1))
    elif o.text and o.out.suffix == ".wav":
        import soundfile as sf, sound as S
        with turn("voice"), tempfile.TemporaryDirectory() as d:
            r = say_lines([" ".join(o.text.split())], Path(d), o.voice, o.tries, o.seed, o.pace)
            y = sf.read(Path(d) / "01.wav")[0]
        o.out.parent.mkdir(parents=True, exist_ok=True)
        sf.write(o.out, S.finish(y), S.SR, subtype="PCM_24")
        if r[0]["bad"] or r[0]["drift"]:
            print("WARNING: listen before using it, or run again with another --seed.")
    else:
        sys.exit('give "words" and -o line.wav, or --lines file.txt and -o folder/')


if __name__ == "__main__":
    main()
