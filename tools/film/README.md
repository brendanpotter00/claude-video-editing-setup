# The film kit

From `script.md` to a finished film. Run everything from the repo root, after `./setup.sh`. Heavy commands wait in line by themselves (`scripts/lane.py`), so never put a queue in front of them. Under 5 GB free, renders stop.

`P` is the film's folder (`projects/NAME`), `PY` is `tools/voice/.venv/bin/python`.

| # | Command | What it does | Takes, for a minute of film on an Apple chip |
| --- | --- | --- | --- |
| 1 | `scripts/new-project.sh NAME` | makes `P` with starter texts and `film/`, which renders as it stands: three.js. `--flat`: drawn lines | 1 s |
| 2 | `PY tools/film/filmscript.py P/script.md` | shows how the script is understood and how long it will be | 1 s |
| 3 | `PY tools/film/voice.py P` | the narrator: five takes a line, picks, joins: `voice/vo.wav`, `words.json`, `doubtful.txt` | 10 min |
| | `.. --line 8`, `.. --pick 8=3` | eight more takes of line 8; take 3 of line 8 by hand | 1 to 2 min |
| | `PY tools/voice/recording.py P FILE` | or your own recording instead | 1 min |
| | nothing | or captions only, see below | |
| 4 | `P/film/snap.sh OUT 0 2.5 heat2` | stills at seconds or at a moment named in `src/timing.ts`, covered parts in red; look at `OUT/sheet.png` | 2 s a still |
| | `P/film/calm.sh` | camera moves and rests, label times, caption split | 2 s |
| 5 | `P/film/draft.sh` | half size, whole film, sound, final speed: `renders/draft-N.mp4` | 3 min |
| | `tools/film/mute.sh VIDEO` | for a viewer who must judge the pictures: no sound, a bar over the captions | 10 s |
| | `P/film/tools/areas.sh VIDEO OUT` | one frame a second with the covered areas in red: `OUT-1.png` .. | 5 s |
| 6 | `P/film/render.sh NAME` | full size: `renders/NAME.mp4` | flat 3 min, 3D 8 to 30 min |
| | `FRAMES=300-389 .. x`, `SOUND=1 .. NAME` | only a stretch, silent; only the sound again | 30 s; 10 s |
| 7 | `P/film/phone.sh P/renders/NAME.mp4` | a copy under 28 MB, for sending | 1.5 min |
| 8 | `PY tools/film/check.py VIDEO` | every check below, exit code 1 on a FAIL | 45 s |
| 9 | `scripts/finish.sh NAME` | copies `renders/NAME.mp4` to `finished-videos/` | 1 s |

## script.md

    Title on screen: Why a ball stops bouncing
    Follow line: Follow for more short answers.
    Say: 5G = five gee                      (only for words the voice would say wrong; numbers in lines are best written out)

    1. Drop a ball, and every bounce is lower than the last.
    2. [0.4] Each time it lands, it squashes. [last why]
    3. Follow for more short answers.

    | Said | Label | Must be true in the picture |

- The numbered lines are what is spoken. **`Follow line:` holds the last spoken line, word for word, whatever it says:** that is how the scripts find the list. No call to action wanted? Put your real last line there.
- `[0.4]` is a pause before the line in seconds as recorded. `[last why]` marks the line that ends the answer.
- Labels are read from the table's Label column, several split by " / ".

## film/

Change only the files marked EDIT:

| File | What |
| --- | --- |
| `src/timing.ts` | every moment, taken from the words: `at(2, 'lands')` is when line 2 says "lands". Start here: after a new script the old cues stop the film with "cue not found" |
| `src/set.ts` (three.js) or `src/set.tsx` (flat) | the picture for any moment |
| `src/shots.ts` | the camera |
| `src/labels.ts`, `title.ts` | the words in the picture |
| `src/captions.ts` | only when the automatic split reads badly |
| `audio/sounds.py` | one sound for every event in `timing.ts`, made here or from `.claude/skills/video-edit/assets/sfx/catalog.json` |
| `src/speed.json` | the final speed, once for everything |

All times are seconds of the voice as recorded. `src/kit/` keeps words inside the area and stops with an error when a title, caption or label does not fit. Change something, run `snap.sh`, look, change again.

**Flat or three.js?** Flat is for how a system works: [glowing-diagrams](../../looks/glowing-diagrams/README.md) and the like. `src/kit/flat.tsx` has `Line`, `Ring`, `Box`, `Grid`; anything else is plain SVG in world units, with y pointing up. Three.js is for things: see the `animated-video` skill.

**Framing a flat film.** In `src/shots.ts`, `p` is a point of the world, `px`, `py` where it stands on screen, `w` how many world units the whole width shows. The free area is 710 of 1080 pixels wide, so take `w` at least 1.5 times as wide as your drawing, with the middle of the drawing on `px: 425`, and `py` about 930 to 1060. The title is up for the first 4 seconds: nothing above y 600 until then, in the second shot too. Let `w` shrink by 4 percent or more during a shot: a drawing that stands quite still counts as frozen, and looks it. Something should move in the first second.

**A picture made elsewhere** (a still from `looks/`, a screenshot of code): copy it to `film/public/looks/`, and show it in `src/Film.tsx` before `<Labels>`: `{fr >= T.l2 && fr < T.l3 && <AbsoluteFill><Img src={staticFile('looks/shot-1.jpg')} /></AbsoluteFill>}`, `Img` and `staticFile` from `remotion`.

## Captions only

Leave `voice/` empty. The word times are guessed from the script, and the film has effects but no narrator. Set `src/speed.json` to `1`: nobody hears a voice, and reading takes longer than listening. `check.py` then skips what needs a voice.

## What check.py means

| Line | FAIL means |
| --- | --- |
| size, frame rate, codecs, colour, frame count | not 1080x1920 (draft 540x960), 30 a second, h264 and aac 48 kHz, bt709 in all tags; picture and sound differ in length |
| loudness | not within 1 of -14 LUFS, or a peak over -1 dB |
| black, frozen, flashes, scrambled, loop | a dark frame; the same frame 6 times; bright and back within 6 frames; a frame that does not belong or repeats in tiles (large plain areas can set this off too: look at the frame); the end does not lead to the start |
| title (3) | not readable on frame 1; not up for 3.3 s or not gone by 5.2 s; outside x 70 to 890, y 290 to 600 |
| captions (3) | missing while words are said; outside x 70 to 780, y 1182 to 1250; moving, growing or beside their place |
| labels (2) | words of the script outside the area (letters of the picture are listed, not judged); a label of the table never read |
| last line said, end, last why | not the follow line; not 0.3 to 3 s after the last word; more than 15 s after `[last why]` |
| script.md, transcript, in step | recorded words differ from the script; over 1.5 percent heard wrong; words.json over 0.2 s off the sound |
| phone copy | not there, 28 MB or more, or another length than the film |

"skip" means not checked, and says why. It sees words, not drawings, and whole frames only twice a second. **Look yourself at every cut and at one frame a second.**

## Traps

- Two 3D renders at once scramble frames: one place in the line, one page.
- Blur samples must stay inside their own shot and never before zero: `src/kit/motion/shutter.tsx` does that; use its time, not the frame number.
- The loop jumps unless everything stands at `T.end` as it does at 0. For the camera `CAM.loop()` does it, for the drawing you do.
- ffmpeg's `-shortest` beside a copied picture drops the last frames.
- A very short line always shows as "tone off" in `doubtful.txt`; that alone is no reason to record it again.
- `voice/takes/` keeps every take under its words, so rewording one line records only that line.
- The recogniser writes homophones its own way ("cue" for "queue"): listen before you record again.

## Whose

`template/` and `src/kit/` started as cstack's film template (MIT, its licence lies in `template/src/kit/LICENSE`). The words, area, title, labels, shots, flat layer and checks are ours.
