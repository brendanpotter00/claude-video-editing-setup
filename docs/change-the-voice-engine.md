# Use another voice model

Only [tools/voice/engine.py](../tools/voice/engine.py) knows the model. Replace what is inside and keep its shape:

```python
def ready() -> str: ...          # what is missing, or ""

class Voice:                     # used as: with Voice() as v
    def __enter__(self): ...     # load once, return self
    def __exit__(self, *_): ...  # free the memory
    def make(self, text, seed, sample=None, sample_text="", description=""):
        ...                      # a numpy array of floats, one channel, 48 kHz
```

`sample` and `sample_text` mean "say it in this voice", `description` means "invent a voice". A model that cannot do one of them may stop with a clear message. Give another sample rate? Resample to 48 kHz before you return it.

Then:

1. `tools/voice/requirements-voice-mac.txt`: the packages, with versions.
2. `setup.sh`: name, commit and size of the model (`VREPO`, `VREV`, `VMODEL` and the text in `say_of`). Runs on other computers than a Mac? Take the check for `apple` out there and in `ready()`.
3. Try: `tools/voice/.venv/bin/python tools/voice/narrator.py say "One queue, one door." -o projects/try.wav`
4. Read the model's licence: may you use it for this, may you share what it says, and does it ask for a label? Update [THIRD-PARTY.md](../THIRD-PARTY.md) and [tools/voice/README.md](../tools/voice/README.md).

**A paid service** fits the same way. Then the text leaves your computer and every try costs money: say so in `ready()`, and read the key from the environment, never from a file in this repo.

Speech recognition is separate: [tools/voice/hearing.py](../tools/voice/hearing.py) needs one function, `hear(paths)`, that gives words with start and end.
