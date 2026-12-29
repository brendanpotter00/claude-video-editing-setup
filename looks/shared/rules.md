# Rules for every look

How to draw, crop and check. What the user wants is in [preferences.md](../../preferences.md), and that file wins.

## Evidence first

Every picture proves its line, or moves the story on, or goes out.

1. For every line ask: **what real thing proves this?** The user's own things first (code, screen, recording, numbers), then a primary source with its date.
2. Nothing real exists? Then the picture says something the words do not.
3. Before a storyboard is shown, mark every picture **evidence**, **story** or **filler**. No filler, and more evidence than story wherever the lines make claims.
4. Never invent proof. Made-up things say EXAMPLE on them. A claim nobody can prove is reported, not decorated.

## The frame

- **Vertical, 1080 x 1920.** The free area is in the `tiktok-safe-area` skill. Words, drawings and the point stay inside; the world runs to every edge.
- Words are 40 px or more, 46 is better. Texture nobody has to read goes in `texture()`.
- **At most 7 words on a card,** up for at least 0.5 s plus 0.3 s a word. At most two text cards in a row.
- Code, chats and pages: crop to the line that matters. The rest is dimmed or cut off.
- Do not show the same example twice in nearby scenes.
- **Never cover a face.** Footage of a person is only cropped: one scale both ways, never stretched.

## What to draw

- One idea per picture. **Say it in one breath before you draw.** Two sentences? Find another idea.
- Real people play no part they did not agree to: no quote, grade or claim on someone who can be named.
- Pictures of others only with a licence that allows it (public domain, CC0, CC BY with credit). Write title, maker, licence and page into the project. Git ignores images in `projects/`.

## Making a still

```bash
looks/new-shot.sh LOOK P/pictures/shot-1
node looks/shared/shoot.mjs P/pictures/shot-1/picture.html P/pictures/shot-1/out.jpg
```

It writes the jpg, prints what is wrong (missing files, words under the apps' buttons, on the face, on each other or too small) and makes
`out-check.jpg`: phone size on the left, covered areas in red on the right. Fix until it says CHECK OK.

- **It checks words, not drawings.** Wrap what the point depends on in `must(...)` and it checks that too. Crossing lines, a hand that misses, a covered face: only looking finds those.
- Name everything that will move later with `part('name', ...)`.
- Fonts come from the computer. Each kit names a font and what to fall back on; put a font file with an open licence into the shot's folder if it must look the same everywhere.

## Into the film

The film in `tools/film/` adds title, captions, call to action and sound, so its checks work for every look.

- Best: draw the look straight in Remotion, with the numbers from the look's kit.
- Or hand over one still, clip or picture sequence a shot: 1080 x 1920, 30 pictures a second, no title, captions or sound in it. Put it in the film's `public/looks/`; Remotion plays it with `<Img>` or `<OffthreadVideo muted>`.
- Time it from the film's `voice/words.json`. **A new voice means those shots are made again:** lock the voice first, draft small.

## Before you show it

1. At phone size in `out-check.jpg`: can you say the idea in two seconds?
2. Cover the script line. Is the point still clear without sound?
3. Is nothing important in the red?
4. At full size: no overlapping words, floating objects or cut-off labels.

**The fresh viewer** is an agent that knows nothing of the project. It gets a silent copy with the captions covered and no script. It says second by
second what happens and what it explains, and where it got lost. Fix that, then a second fresh viewer watches the new draft. They are AI, not people: say so when you report.
