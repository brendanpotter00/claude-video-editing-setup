// EDIT: the few words in the picture. A label only names what is happening at that moment; the same words stand in the Label column of script.md.
import type {Label} from './kit/labels';
import {T} from './timing';
const RED = {ink: '#fc6255', c: '#1c0503'}, WHITE = {ink: '#f2f0e9', c: '#0a0c12'};
export const LABELS: Label[] = [
  {s: 'lower', a: T.lower1 - 2, at: [215, 1000], size: 60, ...WHITE},
  {s: 'squashed', a: T.squash2 + 4, b: T.energy2 - 12, at: () => [0, 0.3, 0], dy: -240, ...WHITE},
  {s: 'heat', a: T.energy2 - 6, at: () => [0, 0, 0], dy: 90, size: 60, ...RED},
  {s: 'Follow', a: T.follow3 - 4, b: T.end - 40, at: () => [0.28, 0.8, 0], size: 84, ...WHITE},
];
