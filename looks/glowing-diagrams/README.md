# Glowing diagrams

**Suits:** one idea or relation, worked out in front of the viewer.
**Built with:** SVG lines. `template/` for stills, Remotion for the film.
**Its bar:** thin even lines on black, one colour one meaning, mostly black, each picture made from the parts of the last.
**Typical failure:** neon decoration without an argument; too full.

Read [the rules for every look](../shared/rules.md) first.

## What makes it this and not generic neon

1. **The picture is an argument, not a scene.** Something is equal, bigger, growing, crossing, waiting, turning into something else. It has a structure you could explain: a curve, a network, a queue, a tree, a balance.
2. **One colour, one meaning, for the whole video.** The kit has yellow `#ffe14a` (a person), blue `#58c4dd` (the machine), red `#fc6255` (the trouble), green `#83c167` (what works), white (the structure), grey `#8a93a3` (axes). At most three with a meaning in one picture. Decide the list once and keep it.
3. **Thin even lines on pure black.** 5 to 6 px for main things, 2.5 to 4 px for detail, round ends, no fills except tiny dots. The glow is a touch, never a bloom.
4. **Mostly black.** One main structure, 60 to 75 % of the width, with a few short labels beside its parts.
5. **One serif for everything**, 46 px or more, coloured like the thing it names. One formula at most.
6. **People are the plainest figure there is:** a circle, two dots, five lines.

## From a line to a picture

1. **Find the relation in the line.** More than, same as, turns into, depends on, waits for, over time.
2. **Pick the plainest structure that shows it:** a curve, two bars, a network, a path that splits, a row that waits.
3. **Follow one thing.** One request, one row, one ball goes through the whole film in one colour.
4. **Say it as a formula in your head.** If you cannot, the picture is decoration.

The template's example: "Add more servers, and the queue only gets longer." Relation: many against one. Five servers send into one database, and what does not fit waits.

## Make one

1. `looks/new-shot.sh glowing-diagrams FOLDER`. `parts.js` is the kit (every helper has a line that says what it draws), and `picture.html` runs as it is.
2. `ground()` first; `ground(0)` for no grid, `dimRoom()` to put it over a darkened film still.
3. Main structure in the middle, y 400 to 1100. The question or label above it, from y 300.
4. Draw curves from a rule: `curve(x => ..., from, to)`. Wrap whole groups in `glow()`, words stay out of it. One glow per line gets muddy and slow.
5. **Numbers on an axis are a claim.** Use real ones with a source, or leave the axis without numbers.
6. Take one thing away before you render. Then `shoot.mjs`, and open `out-check.jpg`.

## How it moves

- **The next picture is made from the parts of this one.** The canvas becomes a box, the boxes fly into a pile, the pile turns into a curve. Plan pairs of pictures, not single ones.
- Lines draw themselves on and labels are written on, in about 1 second, easing in and out, starting on the spoken word.
- The camera hardly moves. A change of colour or a ring says where to look.
- In Remotion many see-through groups at once can tear or slow down: fade one group at a time.

## Check before showing

Can you say the relation in one short sentence? Does the structure show it, or do the labels do all the work? Does any colour mean two things? At phone size, are the thinnest lines still there?
