# What is in here from others

Our own part (everything not listed here) is under the [MIT licence](LICENSE).

## In this repo

| File or folder | From | Licence | What we changed |
| --- | --- | --- | --- |
| `.claude/skills/video-script/`, `animated-video/`, `video-edit/`, `asset-library/` | [cstack](https://github.com/goodnight000/cstack) by Charles Zheng, commit [72c4a9be](https://github.com/goodnight000/cstack/tree/72c4a9be18c1a7d455ecc3f5a4d4547725970a10) | MIT, text in [cstack-LICENSE](.claude/skills/cstack-LICENSE) | 11 files in [patches/cstack.patch](patches/cstack.patch): one preferences file, this repo's film kit and area numbers. 3 more in [scripts/filter-cstack.py](scripts/filter-cstack.py): the notes on sounds. The list of sounds is shorter. Its example shot lies inside `animated-video/` |
| `tools/film/template/audio/designed.py`, `audio/dsp.py`, `src/kit/finish.tsx`, `three-canvas.tsx`, `src/kit/motion/`, `src/kit/realism/`; the start of `src/lib.ts`, `audio/mix.py` | cstack's film template, same commit | MIT, text in [src/kit/LICENSE](tools/film/template/src/kit/LICENSE) | the listed files as they were, but one line in `three-canvas.tsx`; `lib.ts` and `mix.py` largely rewritten |
| `.claude/skills/video-edit/assets/sfx/*.flac` (32 sounds) | [Freesound](https://freesound.org), by way of cstack; each page is listed below | CC0 1.0 (public domain), read on each page on 2026-12-29 | cstack cut and converted them; we left out 29 others |
| `.claude/skills/animated-video/templates/parts/public/earth_day.jpg`, `earth_night.jpg` | NASA: Blue Marble (2004) and Black Marble (2016), by way of cstack | public domain; credit NASA | cstack resized them |
| `tools/voice/narrators/deep-british/voice.wav` | made by us with the speech model [VoxCPM2](https://huggingface.co/openbmb/VoxCPM2) (OpenBMB) | model: Apache-2.0. Its card sets no limit on sharing generated sound, forbids "impersonation, fraud, or disinformation" and asks to label it as AI | the voice is invented, nobody was recorded |

Not taken from cstack: 28 sounds cut from other people's posts without a proven licence, one sound whose page is gone, and its test cases.

## Fetched by setup.sh, not in this repo

| What | Licence |
| --- | --- |
| [Remotion](https://www.remotion.dev) | **its own licence, not open source:** free for individuals, companies with up to 3 employees, non-profits and for trying it out. Larger companies need a [company licence](https://www.remotion.dev/docs/license) |
| three.js, React, React Three Fiber | MIT |
| Playwright, TypeScript | Apache-2.0 |
| Chrome for Testing (fetched by Playwright) | Google's build of Chromium, under Google's terms; the notices are in the browser at `chrome://credits` |
| VoxCPM2 model, converted by [mlx-community](https://huggingface.co/mlx-community/VoxCPM2-bf16) | Apache-2.0 |
| [mlx-audio](https://github.com/Blaizzy/mlx-audio), [mlx-whisper](https://github.com/ml-explore/mlx-examples) | MIT |
| Whisper large-v3-turbo (OpenAI), converted by [mlx-community](https://huggingface.co/mlx-community/whisper-large-v3-turbo) | MIT for Whisper; the converted copy's page states no licence of its own |
| [faster-whisper](https://github.com/SYSTRAN/faster-whisper) and its small.en model | MIT |

You install these yourself: Node.js, Python, git, [FFmpeg](https://ffmpeg.org/legal.html) (LGPL or GPL, depending on the build).

The full list of npm packages with their licences is in `package-lock.json`.

## The 32 sounds

| Sound | By | Page |
| --- | --- | --- |
| sfx-29 Bubble burst | ristooooo1 | [539823](https://freesound.org/people/ristooooo1/sounds/539823/) |
| sfx-30 Water plunge | adviseme333 | [679407](https://freesound.org/people/adviseme333/sounds/679407/) |
| sfx-31 Wooden ship creak | laft2k | [397620](https://freesound.org/people/laft2k/sounds/397620/) |
| sfx-32 Lock close clunk | Vrymaa | [734641](https://freesound.org/people/Vrymaa/sounds/734641/) |
| sfx-33 Padlock open click | Rudmer_Rotteveel | [536414](https://freesound.org/people/Rudmer_Rotteveel/sounds/536414/) |
| sfx-35 Servo motor move | JoontheFloof | [740247](https://freesound.org/people/JoontheFloof/sounds/740247/) |
| sfx-36 Blade slice | SamuelGremaud | [573300](https://freesound.org/people/SamuelGremaud/sounds/573300/) |
| sfx-37 Phone vibrating on a table | steeltowngaming | [537738](https://freesound.org/people/steeltowngaming/sounds/537738/) |
| sfx-38 Screen tap | vacuumfan7072 | [332713](https://freesound.org/people/vacuumfan7072/sounds/332713/) |
| sfx-39 Clock ticks (12 s) | felix.blume | [170445](https://freesound.org/people/felix.blume/sounds/170445/) |
| sfx-40 Card riffle | Kodack | [256508](https://freesound.org/people/Kodack/sounds/256508/) |
| sfx-41 Glass ting | fleurescence | [573157](https://freesound.org/people/fleurescence/sounds/573157/) |
| sfx-42 Electric zap | michael_grinnell | [512471](https://freesound.org/people/michael_grinnell/sounds/512471/) |
| sfx-43 Electric spark crackle | weaveofkev | [396240](https://freesound.org/people/weaveofkev/sounds/396240/) |
| sfx-44 Heavy switch clack | Deathscyp | [404049](https://freesound.org/people/Deathscyp/sounds/404049/) |
| sfx-45 Pigeon flock take-off | TRP | [616623](https://freesound.org/people/TRP/sounds/616623/) |
| sfx-46 Fast whoosh | qubodup | [60013](https://freesound.org/people/qubodup/sounds/60013/) |
| sfx-47 Deep whoosh | Paul368 | [237980](https://freesound.org/people/Paul368/sounds/237980/) |
| sfx-48 Deep impact boom | rhapsodize | [255111](https://freesound.org/people/rhapsodize/sounds/255111/) |
| sfx-49 DSLR shutter | xef6 | [61059](https://freesound.org/people/xef6/sounds/61059/) |
| sfx-50 Sonar ping | Peter_Gross | [12677](https://freesound.org/people/Peter_Gross/sounds/12677/) |
| sfx-51 Distant foghorn | Danjocross | [507471](https://freesound.org/people/Danjocross/sounds/507471/) |
| sfx-52 Rope pulley run | mikewest | [394222](https://freesound.org/people/mikewest/sounds/394222/) |
| sfx-53 Tiles falling | Detective_Lemons | [785585](https://freesound.org/people/Detective_Lemons/sounds/785585/) |
| sfx-54 Soft pop | ImAFoley | [537061](https://freesound.org/people/ImAFoley/sounds/537061/) |
| sfx-55 Rubber stamp | I.fekry | [470710](https://freesound.org/people/I.fekry/sounds/470710/) |
| sfx-56 Deep underwater ambience (loop bed) | jhumbucker | [193822](https://freesound.org/people/jhumbucker/sounds/193822/) |
| sfx-57 City at night ambience (loop bed) | janbezouska | [330427](https://freesound.org/people/janbezouska/sounds/330427/) |
| sfx-58 Server room fans (loop bed) | Nox_Sound | [465613](https://freesound.org/people/Nox_Sound/sounds/465613/) |
| sfx-59 Water against a hull (loop bed) | Pfannkuchn | [360631](https://freesound.org/people/Pfannkuchn/sounds/360631/) |
| sfx-60 Transformer hum, 60 Hz (loop bed) | kyles | [453445](https://freesound.org/people/kyles/sounds/453445/) |
| sfx-61 Drifting radio static (loop bed) | Cloud-10 | [545962](https://freesound.org/people/Cloud-10/sounds/545962/) |
