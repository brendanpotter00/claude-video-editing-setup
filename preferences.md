# Preferences

Claude reads this before every video, and it wins over the skills. **Change it to fit you.** Lines with `FILL IN` are yours; until then Claude asks or leaves them out.
To keep yours out of git, copy this file to `preferences.local.md`: if that one exists, Claude reads it instead.

## You

| What | Yours |
| --- | --- |
| Name on screen | FILL IN, or `none` |
| Handle | FILL IN, like `@name`, or `none` |
| Last spoken line | FILL IN, like "Follow for more on how software works." or `none` |
| Who watches | People who know nothing about the topic |
| Language | English |
| Voice | `deep-british` (the made-up narrator), or `my recording`, or `captions only` |
| Looks you like | FILL IN, from [looks/README.md](looks/README.md), or `Claude picks` |
| Looks you never want | FILL IN |
| Your own footage, photos, asset library | FILL IN the folder, or `none` |

## Every video

- **Format:** 1080 x 1920, 50 to 60 s, about 195 to 215 spoken words.
- **Speed:** 1.25. Voice and picture are made at normal speed and sped up at the end; set once in the film's `src/speed.json`. Every length here means the finished film.
- **One question, one answer.** One thing to follow, one colour a thing, always the why. End once: no recap, stop within 15 s of the answer.
- **Title** from the first frame for about 4 s: 5 to 8 words that say what the film explains.
- **First frame:** a stranger knows the topic in one second.
- **Captions never move:** one place, one size, 2 to 4 words at a time.
- **Calm:** the camera rests 1.5 s or more between moves, a move takes 0.7 s or more, no picture stands under 1.5 s.
- **Text cards:** at most 7 words, never three in a row. Labels 40 px or more, up for a second or more.
- **Evidence, no filler:** every picture proves or explains its line.
- **Free area:** the `tiktok-safe-area` skill. The world fills every edge; words and the point stay inside.
- **Sound:** effects on things you see. Music only if you ask for it and give a file you may use.
- **Tools:** FFmpeg and Remotion. DaVinci Resolve only when you name it.
- **The narrator is labelled as AI** when you post.

## When Claude asks you

Change this list if you want to be asked more or less.

1. Before the build: the script (every claim with its source) and two looks as stills of the same moment.
2. The first half-size draft, as soon as it can be watched.
3. Always: before anything is installed, downloaded, paid for, sent or published.

Everything else Claude decides and writes down with its reason in the film's `run-log.md`.

## What you learned

Add a line when something should always or never happen again.
