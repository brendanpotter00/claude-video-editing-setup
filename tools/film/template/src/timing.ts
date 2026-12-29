// EDIT: every moment of the film, in frames of film time, taken from the spoken words. Pictures, labels and sounds use the same numbers.
import {at, start, TOTAL, type SoundEvent} from './lib.ts';
export const T = {
  l1: 0, drop1: at(1, 'Drop'), lower1: at(1, 'lower'),
  l2: start(2) - 6, lands2: at(2, 'lands'), squash2: at(2, 'squashes'), energy2: at(2, 'energy'), heat2: at(2, 'heat'),
  l3: start(3) - 6, follow3: at(3, 'Follow'), end: TOTAL,
} as const;
// the ball: first fall, and what every bounce keeps
export const FALL = 22, KEEP = 0.78, GO = T.drop1 + 4;
export const HITS = Array.from({length: 9}, (_, i) => GO + FALL + (2 * FALL * KEEP * (1 - KEEP ** i)) / (1 - KEEP));
const ev = (id: string, fr: number, what: string, dur?: number, x?: number): SoundEvent => ({id, fr: Math.round(fr), what, dur, x});
export const EVENTS: SoundEvent[] = [
  ...HITS.filter((h) => h < T.l2 - 2).map((h, i) => ev(`hit.${i}`, h, 'the ball lands')),
  ev('near.2', T.l2, 'close to the floor', 20), ev('squash.2', T.squash2, 'the ball squashes'), ev('heat.2', T.heat2 - 4, 'the floor glows', 30),
  ev('sign.3', T.follow3 - 2, 'the sign lights'), ev('home.3', T.end - 42, 'back to the start', 36),
].sort((a, b) => a.fr - b.fr);
