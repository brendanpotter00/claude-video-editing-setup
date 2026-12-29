"""EDIT: which sound belongs to which event of src/timing.ts. Light effects, no music, no beat. An event without a sound stops the build.
play(ev, group, rest): the id 'hit.2' comes as group 'hit', rest '2'. ev has fr, dur (seconds), what, x (-1 left .. 1 right).
Made here: D.* (audio/designed.py), whoosh, thud. Recordings of the pack: rec, cut, loop with the file name, e.g.
  lay(ev, cut('card-riffle', 0, .8), -17, file('card-riffle'))        all of them: catalog.json in .claude/skills/video-edit/assets/sfx
Peaks that sit well under a voice: soft detail -27 to -23, normal -22 to -18, the hits that matter -17 to -12."""
from mix import *


def play(ev, group, rest):
    t, dur = ev['fr'] / FPS, ev['dur']
    if group == 'hit': thud(ev, -13 - 2.5 * int(rest), 86 + 6 * int(rest), .35)
    elif group == 'near': whoosh(ev, dur, -23, 200, 1700)
    elif group == 'squash': thud(ev, -13, 60, .5); lay(ev, D.pop(300), -24, 'designed pop')
    elif group == 'heat': lay(ev, D.light_tone(1.6, 'F4'), -25, 'designed light_tone')
    elif group == 'sign': lay(ev, D.tick(1.2), -24, 'designed tick'); lay(ev, D.chime('C6', 1.4), -22, 'designed chime', t + .04)
    elif group == 'home': whoosh(ev, dur, -20, 160, 1800, 0, 0)


def air(seconds):
    under(lp(D.wind(seconds), 900), -46, 'designed wind')
