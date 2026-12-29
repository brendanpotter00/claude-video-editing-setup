"""The speech model behind the narrator. To use another one, change this file only: docs/change-the-voice-engine.md

Everything else needs just this:

    with Voice() as v:
        y = v.make(text, seed, sample=PATH, sample_text=ITS_EXACT_WORDS)     the voice of the sample says the text
        y = v.make(text, seed, description="A calm woman ...")               a new, invented voice says the text

make() gives back a numpy array of floats, one channel, 48 kHz (sound.SR). The same text, seed and sample give the same sound."""
import gc, os, platform, re, subprocess, sys, threading, time
from pathlib import Path
import numpy as np
from sound import SR, words

NAME = "VoxCPM2"
MODEL = Path(__file__).resolve().parents[2] / "models/VoxCPM2-bf16"  # ./setup.sh voice fetches it
STEPS, GUIDE = 20, 2.0
START_FREE, STOP_FREE = 50, 15  # percent of the Mac's memory: wait below the first, stop below the second


def ready():
    """What is missing before this engine can speak, or an empty string."""
    if platform.system() != "Darwin" or platform.machine() != "arm64":
        return f"{NAME} runs here only on a Mac with an Apple chip. Use your own recording (tools/voice/recording.py) or captions only."
    if not (MODEL / "config.json").exists():
        return "the voice model is not here yet: run ./setup.sh voice"
    return ""


def free_memory():
    out = subprocess.run(["memory_pressure"], capture_output=True, text=True).stdout
    m = re.search(r"free percentage:\s*(\d+)%", out)
    return int(m[1]) if m else sys.exit("cannot read free memory, so not starting")


def wait_for_memory(minutes=15):
    for n in range(minutes * 6 + 1):
        free = free_memory()
        if free >= START_FREE:
            return
        if n % 6 == 0:
            print(f"memory is {free}% free, waiting for {START_FREE}%", flush=True)
        time.sleep(10)
    sys.exit(f"memory stayed under {START_FREE}% free for {minutes} minutes. Close something and run again.")


def guard(done):
    """Ends this program, and nothing else, when the Mac runs low. Exit code 3: close something and start again."""
    while not done.wait(1):
        free = free_memory()
        if free < STOP_FREE:
            print(f"stopped: memory fell to {free}% free", file=sys.stderr, flush=True)
            os._exit(3)


class Voice:
    """The model, loaded once for as many lines as needed. About 7.5 GB of memory."""

    def __enter__(self):
        why = ready()
        if why:
            sys.exit(why)
        for k in ("HF_HUB_OFFLINE", "TRANSFORMERS_OFFLINE", "HF_HUB_DISABLE_TELEMETRY", "DO_NOT_TRACK"):
            os.environ[k] = "1"  # speaking needs no network
        wait_for_memory()
        self.done = threading.Event()
        threading.Thread(target=guard, args=(self.done,), daemon=True).start()
        import mlx.core as mx
        from mlx_audio.tts.utils import load
        self.mx = mx
        mx.set_cache_limit(256 * 1024 ** 2)
        self.model = load(MODEL)
        return self

    def __exit__(self, *_):
        del self.model  # speech recognition needs the room
        gc.collect()
        self.mx.clear_cache()
        self.done.set()

    def make(self, text, seed, sample=None, sample_text="", description=""):
        how = dict(ref_audio=str(sample), prompt_audio=str(sample), prompt_text=sample_text) if sample else dict(instruct=description)
        self.mx.random.seed(seed)
        r = next(self.model.generate(text, inference_timesteps=STEPS, cfg_value=GUIDE, max_tokens=60 + 6 * len(words(text)), **how))
        y = np.array(r.audio.astype(self.mx.float32), dtype=np.float64)
        del r
        self.mx.clear_cache()
        return y
