# Evidence

**Suits:** proving a claim: real code, a real page, a real number.
**Built with:** web pages (`template/`), one still a state, a second or two each.
**Its bar:** the real thing with its name and date, one yellow highlight, one red pen move, words 40 px or more.
**Typical failure:** too much marked, words too small, four small cards instead of one big one.

Read [the rules for every look](../shared/rules.md) first.

## What makes it this and not a generic infographic

1. **Real things.** Code, a page, a log, a chat, an app window. Not icons, not drawings.
2. **One yellow highlight** (`#ffd23a`) on the exact words that matter, slightly crooked. One per picture. If everything is yellow, nothing is.
3. **One red pen move** (`#fd4a3f`): a circle, an arrow, or one of each. It says "look here" when there is no sound.
4. **Near-black ground** (`#0f1015`), corners 22 to 26 px, one soft shadow.
5. **A tight sans serif.** The claim at 56 to 72 px, the document at 40 to 54 px, small facts in grey. A real source gets its name and date (`source()`); anything made up gets one EXAMPLE tag (`example()`).

## From a line to a picture

1. **What would someone say back?** "Says who?", "show me", "how many?". The picture answers that.
2. **Look for the real thing first.** You need the actual page or file: never write a quote, a number or a line of code from memory.
3. **An opinion?** Act it out as a document and mark it EXAMPLE.
4. **Choose the one phrase to highlight and the one thing to circle** before drawing. Together they tell the line without sound.
   Comparing two things? One card, two rows laid out alike, one big answer at the end of each.

## Make one

1. `looks/new-shot.sh evidence FOLDER`. `parts.js` is the kit; `picture.html` runs as it is.
2. **Code:** `code(lines, x, y, w, { first, mark, name })`. At most 9 lines of about 28 letters. Copy the lines from the file, cut with dots, never reword. Then `source('path/in/the/repo.py', 'commit abc1234, 12 May 2026')`.
3. **A page:** take the screenshot at phone width (about 390 px, 3 times the pixels) so the words come out big. Crop to the part talked about, and crop out artwork that is not yours. `hiOn()` highlights on a light page, `hiDark()` on a dark one.
4. Claim at y 300 to 560, the proof in the middle to y 1250. One card, 80 to 90 % of the width. Looks empty? Make the words bigger, do not add things.
5. **Hide names, faces, e-mails, internal addresses and numbers** of anyone who did not agree to be shown.
6. Red pen last, on top. It goes round one thing and cuts through no other word.

## How it moves

- The highlight wipes left to right in about 0.25 s, starting on the word. The pen draws itself right after.
- Cards rise from below or push sideways on the same curve. Numbers build: a counter runs up, results drop in one at a time.
- Dull are long pages too small to read, and one panel that stands for 10 seconds.

## Check before showing

With no sound, do the yellow words and the red mark alone tell the point? Is every real thing sourced, and every made-up thing marked EXAMPLE?
