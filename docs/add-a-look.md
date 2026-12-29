# Add a look

A look is a folder in `looks/` with a README, and a row in the list. Code is optional.

1. **Make the folder:** `looks/my-look/README.md`. Copy the shape of [glowing-diagrams](../looks/glowing-diagrams/README.md): Suits, Built with, Its bar, Typical failure, then what makes it this look, from a line to a picture, make one, how it moves, check.
   The two lines that help most are **Its bar** (what a good picture has) and **Typical failure** (what goes wrong when it is rushed).
2. **Add a row** to the table in [looks/README.md](../looks/README.md). Claude chooses from that table, so a look without a row is never used.
3. **Drawing code, if you have some:** put it in `looks/my-look/template/`, with an example that runs as it is. `looks/new-shot.sh my-look FOLDER` then copies it. A page called `picture.html` that loads `lib.js` gets the [shared helpers](../looks/shared/lib.js) too.
4. **Try it** on one hard moment: make the still, run `looks/shared/shoot.mjs`, look at the check picture.
5. `node scripts/check-links.mjs`

**Learning from a video you like?** Take what makes it work: pace, colour rules, how pictures change into each other. Say it in your own words and draw it yourself. Do not copy its characters, logo, pictures or name into the repo.

**Before you share your copy:** every picture, font and sound in the look needs a licence that allows it, and a line in [THIRD-PARTY.md](../THIRD-PARTY.md).
