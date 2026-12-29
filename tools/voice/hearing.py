"""Speech recognition: which words are said, and when. Everything runs on this computer.

On a Mac with an Apple chip mlx-whisper with large-v3-turbo, elsewhere faster-whisper with small.en; ./setup.sh hearing fetches the right one.
English only as it stands: LANGUAGE below, and words() in sound.py keeps only a to z."""
import json, platform, subprocess, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PYTHON = HERE / ".venv-hear/bin/python"  # a place of its own: it needs other versions than the voice model
MODELS = HERE.parents[1] / "models"
APPLE = platform.system() == "Darwin" and platform.machine() == "arm64"
MODEL = MODELS / ("whisper-large-v3-turbo" if APPLE else "faster-whisper-small.en")
LANGUAGE = "en"

MLX = """import json, sys, mlx_whisper
model, lang, paths = json.loads(sys.stdin.read())
for p in paths:
    r = mlx_whisper.transcribe(p, path_or_hf_repo=model, language=lang, condition_on_previous_text=False, word_timestamps=True)
    print(json.dumps([p, [dict(w=x['word'].strip(), s=float(x['start']), e=float(x['end'])) for s in r['segments'] for x in s.get('words', [])]]), flush=True)"""
FASTER = """import json, sys
from faster_whisper import WhisperModel
model, lang, paths = json.loads(sys.stdin.read())
m = WhisperModel(model, compute_type='int8')
for p in paths:
    segs, _ = m.transcribe(p, language=lang, condition_on_previous_text=False, word_timestamps=True)
    print(json.dumps([p, [dict(w=x.word.strip(), s=float(x.start), e=float(x.end)) for s in segs for x in s.words]]), flush=True)"""


def ready():
    return "" if PYTHON.exists() and MODEL.exists() else "speech recognition is not set up yet: run ./setup.sh hearing"


def hear(paths):
    """{path: [{"w": word, "s": start, "e": end}, ...]}, times in seconds"""
    why = ready()
    if why:
        sys.exit(why)
    paths = [str(p) for p in paths]
    r = subprocess.run([str(PYTHON), "-c", MLX if APPLE else FASTER], input=json.dumps([str(MODEL), LANGUAGE, paths]), capture_output=True, text=True)
    out = dict(json.loads(x) for x in r.stdout.splitlines() if x.startswith("["))
    if len(out) < len(set(paths)):
        sys.exit("speech recognition failed: " + r.stderr[-800:])
    return out


def text(heard):
    return " ".join(x["w"] for x in heard)
