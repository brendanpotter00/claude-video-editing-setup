# The voice

A film can have one of three:

| Voice | Needs | Runs on |
| --- | --- | --- |
| **None:** captions only, timed from the script | nothing | everything |
| **Your own recording** | `./setup.sh hearing` | everything |
| **The made-up narrator** | `./setup.sh voice`, about 8 GB of free memory while it speaks | Mac with an Apple chip |

Everything runs on this computer. After setup no text and no sound leaves it.

```bash
PY=tools/voice/.venv/bin/python
$PY tools/voice/recording.py projects/<film> my-recording.m4a          # your own voice, for script.md
$PY tools/voice/narrator.py say "The words to say." -o line.wav        # one line from the narrator
$PY tools/voice/narrator.py say --lines lines.txt -o folder/           # many lines, with a report
```

For a whole film the narrator is called by `tools/film/voice.py`. Several films at once wait for each other (`scripts/lane.py`). Either way the film gets the same two files: `voice/vo.wav` and `voice/words.json` (each word with its start, end and line).

## Whose voice

- **`deep-british` is nobody.** A speech model invented it from a written description. No real person was recorded.
- **It is still generated speech. Label videos that use it as made with AI,** in the post or with the app's own switch.
- **Never use it to pose as a real person or to deceive anyone.** The model's own terms forbid "impersonation, fraud, or disinformation" ([VoxCPM2 model card](https://huggingface.co/openbmb/VoxCPM2)).
- **A real person's voice only with that person's written yes,** for this use. That includes yours: your voice belongs in your own copy, not in a public repo. Git ignores new sound files here.

## The files

| File | What it does |
| --- | --- |
| `narrator.py` | says lines, invents new voices, keeps one |
| `engine.py` | the speech model, the only file that knows it: [another one](../../docs/change-the-voice-engine.md) |
| `hearing.py` | speech recognition: which words are said, and when |
| `recording.py` | your own recording into the film |
| `sound.py` | trimming, loudness, pitch, comparing words |
| `narrators/` | one folder a voice: [add one](../../docs/add-a-narrator.md) |

## Good to know

- Each line is made a few times, and the one with the right words that sounds most like the sample wins. `WORDS DIFFER` or `DRIFTED` means: listen, then use another `--seed` or reword the line.
- A word that is always said wrong goes into the script's `Say:` line as it sounds (`Say: nginx = engine x`).
- The narrator stops itself when the Mac runs low on memory (exit code 3). Close something and start it again.
- English only as it stands. Other languages: `LANGUAGE` in `hearing.py`, `words()` in `sound.py`, and a sample in that language.
