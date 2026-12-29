# The film kit

> **ROUND 2: not in this repo yet.** This page holds its place. Until it is here, no film can be made from this folder.

What it will be: from `script.md` to a finished film, in one folder a film.

| Command, from the repo root | What it does |
| --- | --- |
| `scripts/new-project.sh NAME` | makes `projects/NAME/` with starter texts and a film that renders as it stands |
| `tools/film/filmscript.py P/script.md` | shows how the script is understood and how long it will be |
| `tools/voice/.venv/bin/python tools/film/voice.py P` | the narrator says the whole script |
| `P/film/snap.sh`, `draft.sh`, `render.sh` | stills, a half-size draft, the full film |
| `tools/film/mute.sh VIDEO` | a silent copy for a fresh viewer |
| `tools/film/check.py VIDEO` | size, loudness, words inside the free area, captions, transcript |

## ROUND 2: what to bring over

- `voice.py`, `filmscript.py`, `check.py`, `mute.sh`, `readtext.swift`
- `start/`: `brief.md`, `concept.md`, `run-log.md`, `script.md`
- `template/`: `package.json`, `remotion.config.ts`, `tsconfig.json`, `prepare.sh`, `draft.sh`, `render.sh`, `snap.sh`, `phone.sh`, `calm.sh`, `audio/*.py`, `src/` with `src/kit/` and its LICENSE, `tools/`. Not `.bundle/`, `.work/`, `public/` or made sound files
- from `scripts/`: `new-project.sh` (only the part for explainers), `finish.sh`, `lane.sh`, `_lib.sh`

And what to change in it:

1. The voice comes from `tools/voice/`: `narrator.say_lines` and `voice_dir`, `hearing.hear`, `sound`; the Python is `tools/voice/.venv`. Room sound and breaths go, or get code of their own.
2. No voice folder: captions only, on the timing guessed from the script, and the checks for sound are skipped with a word about it. `recording.py` uses `Script` from `filmscript.py`, and could use its `plain()` so that numbers and `Say:` words are not listed as different.
3. The sound mix knows only the effects in `.claude/skills/video-edit/assets/sfx/catalog.json`; every rule and warning about numbers 1 to 28 goes.
4. What only a Mac has gets a second way or a clear message: `df -g`, `lockf`, `memory_pressure`, `readtext.swift` (text reader), `--gl=angle`.
5. The follow line and the title come from `script.md`, the speed from the film's `speed.json`; preferences.md gives the defaults.
6. Private words in comments and starter texts go. Credit: the template and `src/kit/` started as cstack's (MIT).
7. Then remove every line in this repo that says ROUND 2: `grep -rn "ROUND 2" --exclude-dir=node_modules --exclude-dir=.git .`
