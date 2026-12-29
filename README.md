# claude-video-editing-setup

A folder for [Claude Code](https://claude.com/claude-code) that knows how to make short vertical explainer videos. You say what the video is about. Claude writes the script, checks its claims, draws every picture in code, adds a voice, captions and sound, and hands you an mp4.

What comes out: 1080 x 1920, about a minute, for TikTok, Reels and Shorts. No stock footage, no video generator, nothing uploaded.

## Start

```bash
git clone https://github.com/brendanpotter00/claude-video-editing-setup.git
cd claude-video-editing-setup
./setup.sh --check        # only looks: what is here, what is missing, how big it is
./setup.sh                # the film tools; asks before each download
```

1. Fill in [preferences.md](preferences.md): your name, last line, voice, looks.
2. Open the folder in Claude Code and say one of these:
   - "Make a video about why the sky is blue."
   - "Make a video about the project in ~/code/my-app. The question: why do requests wait in line?"
3. Claude shows you the script and two looks, then a draft. The film ends up in `projects/<name>/renders/`.

To see that everything works before you make your own:

```bash
scripts/new-project.sh try --flat          # an example film of 10 seconds, captions only
projects/try/film/draft.sh                 # projects/try/renders/draft-1.mp4
```

## What you need

- **Claude Code** with a paid plan or an API key. A film is a long job with several agents, so it uses a good part of a plan.
- **Node.js 22.19 or newer, FFmpeg, git,** and **Python 3.12 or 3.13** or [uv](https://docs.astral.sh/uv).

| Part | Command | Size on disk | Where it goes | Runs on |
| --- | --- | --- | --- | --- |
| Film: Remotion, three.js, React | `./setup.sh` | 0.4 GB | `node_modules/` | Mac, Linux, Windows with WSL |
| Film: a Chrome for drawing | `./setup.sh` | 0.6 GB (0.3 GB to download) | Playwright's own folder, shared with other projects | same |
| Film: Python packages | `./setup.sh` | 0.1 GB | `tools/voice/.venv/` | same |
| Hearing: your own recording as the voice | `./setup.sh hearing` | 2.7 GB on an Apple chip, 0.7 GB elsewhere | `tools/voice/.venv-hear/`, `models/` | same |
| Voice: the made-up narrator | `./setup.sh voice` | 5.5 GB more | `tools/voice/.venv/`, `models/` | **only a Mac with an Apple chip** |

To remove a part, delete its folder.

## Honest limits

- **Built and used on one Mac with an Apple chip.** Linux and WSL are meant to work for everything but the narrator and the 3D miniature look, but have not been tried.
- **The voice is optional.** Without it a film has captions only, or your own recording.
- **Claude makes mistakes.** It checks its claims and its pictures, but watch the film before you post it.
- **Rendering takes time:** minutes for a flat film, up to half an hour for 3D.
- **The check that reads the words in the picture** needs a Mac with Xcode's command line tools (`xcode-select --install`). Elsewhere you look yourself.
- English captions and speech recognition as it stands.

## What runs where

| On your computer | Sent out |
| --- | --- |
| drawing, voice, speech recognition, render | what Claude reads and writes goes to the Claude account you are signed in with; web searches for facts; downloads you agreed to |

**For a company's code** use an account your company allows, and check the film for internal names before you share it: [docs/software-project.md](docs/software-project.md).

**Remotion is free for individuals and companies with up to 3 employees.** Larger companies [need a licence](https://www.remotion.dev/docs/license), also for internal videos.

## The narrator

`deep-british` is a voice a speech model invented. Nobody real was recorded. It is generated speech all the same: **label videos that use it as made with AI, and never use it to pose as a real person.** More in [tools/voice/](tools/voice/README.md).

## Make it yours

| To | Read |
| --- | --- |
| change how every video turns out | [preferences.md](preferences.md) |
| explain a software project | [docs/software-project.md](docs/software-project.md) |
| add a look | [docs/add-a-look.md](docs/add-a-look.md) |
| add a narrator | [docs/add-a-narrator.md](docs/add-a-narrator.md) |
| use another voice model | [docs/change-the-voice-engine.md](docs/change-the-voice-engine.md) |
| move to a newer cstack | [docs/update-cstack.md](docs/update-cstack.md) |

Optional: [reav](https://github.com/kunchenguid/reav) (MIT) is a separate Claude skill that takes a video apart and writes down how it was made. Not included.

## What is where

| Folder | What |
| --- | --- |
| `CLAUDE.md` | what Claude follows here |
| `.claude/skills/` | four skills from [cstack](https://github.com/goodnight000/cstack), patched, and the area the apps cover |
| `looks/` | how pictures can look, with drawing code |
| `tools/film/` | from script to film |
| `tools/voice/` | narrator, your own recording, speech recognition |
| `projects/`, `finished-videos/` | your films; git ignores them |

## Credit and licence

The four skills are [cstack](https://github.com/goodnight000/cstack) by Charles Zheng (MIT); we patched them. Everything from others is listed in [THIRD-PARTY.md](THIRD-PARTY.md). Our own part is under the [MIT licence](LICENSE).
