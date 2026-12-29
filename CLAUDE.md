# Making videos in this repo

Read [preferences.md](preferences.md) first (`preferences.local.md` instead, if it exists). It wins over everything below and over the skills.

## Which way

| The user wants | Do |
| --- | --- |
| An explainer about anything | `scripts/new-project.sh NAME` (`--flat` for diagrams), then the stages below |
| A video about a software project | [docs/software-project.md](docs/software-project.md), then the stages below |
| A script only | the `video-script` skill |
| To edit filmed footage | the `video-edit` skill |
| Something not set up yet | `./setup.sh --check`, then say what is missing and how big it is |
| A look, a narrator, another voice model, a newer cstack | the how-to in [docs/](docs/) |

## An explainer, stage by stage

`P` is the film's folder. Read a stage's files when you reach it. Commands: [tools/film/README.md](tools/film/README.md).

| Stage | With | It ends when |
| --- | --- | --- |
| 1. Script | `video-script` skill | every claim in `P/script.md` has a source with a link or a file and line, and a fresh agent that tried to break the claims could not |
| 2. Idea for the pictures | `animated-video` skill, step 1 | `P/concept.md` says what each line shows and why |
| 3. Look | [looks/README.md](looks/README.md) | two looks tried as stills of the same hard moment, one chosen |
| 4. Voice | `tools/film/voice.py`, or [another way](tools/voice/README.md) | every word is heard right. Build on guessed timing meanwhile |
| 5. Build | `animated-video` skill, steps 4 and 5 | stills match the script's table row by row, labels measured inside the free area |
| 6. Draft | `P/film/draft.sh` | half size, with sound, looked at one frame a second and at every cut |
| 7. Fresh viewer | `tools/film/mute.sh` | an agent without the script retold the film from the silent copy; what it missed is fixed |
| 8. Final | `P/film/render.sh`, `phone.sh` | `tools/film/check.py` passes, first and last second looked at |

## Rules

- **Ask before every download or install.** Run `./setup.sh --yes PART` only after the user said yes to that part and its size.
- **Films live in `projects/`,** which git ignores. Never commit footage, voices, renders or anything from the user's work.
- **Never invent** a fact, a number, a quote or a line of code. Made-up examples say EXAMPLE on screen.
- **Pictures and sounds of others** only with a licence that allows it. Note title, maker, licence and page in `P/asset-manifest.json`.
- **A real person's voice** only with that person's written yes. The narrator is AI speech: remind the user to label it.
- **Heavy work one at a time:** never two 3D renders or two voice jobs at once. The kit's own commands wait in line by themselves. Under 5 GB free, stop and say so.
- **Stop only programs you started.** Nothing opens on the user's screen unless they asked.
- **Never publish or send.** Hand over the file, a one-line caption and 3 to 5 hashtags.
- The four cstack skills are someone else's work with our patch: after changing one, run `scripts/update-cstack.sh --make-patch`.
- After changing any text here: `node scripts/check-links.mjs`.
