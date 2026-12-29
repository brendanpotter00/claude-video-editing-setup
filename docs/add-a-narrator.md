# Add a narrator

A narrator is a folder in `tools/voice/narrators/`: `voice.wav` (5 to 30 s, one channel, 48 kHz), `voice.txt` (exactly the words in it) and `about.txt` (where it came from). Needs `./setup.sh voice`.

## Invent one

1. Describe a few voices in a file, `voices.json`:

   ```json
   {"text": "Every request waits its turn. One queue, one door, and I'll show you why adding servers makes it worse.",
    "voices": {
      "warm-woman": "A warm woman in her forties, calm, clear, a little amused, documentary narrator",
      "young-man": "A young man, bright and quick, friendly, like explaining to a friend"}}
   ```

   Age, tone, pace and mood work. Do not name or describe a real person.
2. `tools/voice/.venv/bin/python tools/voice/narrator.py invent voices.json -o projects/voices/`
   makes three takes of each and prints pace, pitch and words heard wrong.
3. Listen, pick one, keep it:

   ```bash
   tools/voice/.venv/bin/python tools/voice/narrator.py keep warm-woman projects/voices/warm-woman.2.wav \
     "Every request waits its turn. One queue, one door, and I'll show you why adding servers makes it worse." \
     --about "Invented by VoxCPM2 from a written description, seed 2. Nobody real."
   ```
4. Try it: `narrator.py say "A new line." -o projects/voices/try.wav --voice warm-woman`
5. Put its name into [preferences.md](../preferences.md), row Voice. `DEFAULT` in `narrator.py` is what is used without a name.

The words must match the sound exactly, or every new line drifts. A sample that sounds curious gives curious lines: the mood comes along.

## A real voice

Only with that person's written yes, for this use, and `about.txt` says so. Record 10 to 20 s in a quiet room, then `keep` it as above.
**Keep it out of public copies.** Git ignores new sound files here; an invented voice you want to share needs its own line in [.gitignore](../.gitignore) and a row in [THIRD-PARTY.md](../THIRD-PARTY.md).
