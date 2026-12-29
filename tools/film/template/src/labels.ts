// EDIT: the few words in the picture. A label only names what is happening at that moment; the same words stand in the Label column of script.md.
import type {Label} from './kit/labels';
import {T} from './timing';
const AMBER = {ink: '#ffb347', c: '#2a1503'}, WHITE = {ink: '#f4f7ff', c: '#0c1424'};
export const LABELS: Label[] = [
  {s: 'lower', a: T.lower1 - 2, at: [215, 1000], size: 60, ...WHITE},
  {s: 'squashed', a: T.squash2 + 4, b: T.energy2 - 12, at: () => [0, 0.3, 0], dy: -190, ...WHITE},
  {s: 'heat', a: T.energy2 - 6, at: () => [0, 0, 0.2], dy: 30, size: 60, ...AMBER},
];
