// EDIT: the drawing and how it stands at any moment. Scene gives everything for film time t (a float) as a pure function of t: no clock, no
// Math.random (use rand from kit/motion/time.ts). At T.end everything must stand as it does at 0, or the loop jumps.
// World units: x to the right, y up. One colour, one meaning, for the whole film. Words are labels.ts, not drawn here.
import React from 'react';
import {T, HITS, GO, FALL, KEEP} from './timing';
import {clamp01, easeInOut, lerp} from './kit/motion/time.ts';
import {Grid, Line, Ring} from './kit/flat';
export const GROUND = '#000000';
const BLUE = '#58c4dd', RED = '#fc6255', WHITE = '#f2f0e9', GREY = '#8a93a3';
const R = 0.26, HIGH = 1.2, X = [-0.75, 0.85], sm = (t: number, a: number, b: number) => easeInOut(clamp01((t - a) / (b - a)));
// height of the ball's lowest point, and which bounce it is in
const fall = (t: number) => {
  if (t < GO) return HIGH; if (t < HITS[0]) return HIGH * (1 - ((t - GO) / FALL) ** 2);
  for (let i = 0; i < HITS.length - 1; i++) if (t < HITS[i + 1]) { const u = (t - HITS[i]) / (HITS[i + 1] - HITS[i]); return HIGH * KEEP ** (2 * i + 2) * 4 * u * (1 - u); }
  return 0;
};
export const Scene: React.FC<{t: number; shot: string}> = ({t, shot}) => {
  const xAt = (u: number) => lerp(X[0], X[1], clamp01((u - GO) / (T.l2 - GO)));
  let x = 0, y = 0, flat = 0;
  if (shot === 'bounce') { x = xAt(t); y = fall(t); }
  if (shot === 'squash') { const down = clamp01((t - T.lands2 + 4) / (T.squash2 - T.lands2 + 4)), up = sm(t, T.heat2 + 6, T.heat2 + 30); y = 0.62 * (1 - down * down) + 0.16 * up; flat = 0.36 * sm(t, T.squash2, T.squash2 + 9) * (1 - up); }
  if (shot === 'follow') { const back = sm(t, T.end - 42, T.end - 4); x = X[0] * back - 0.42 * (1 - back); y = HIGH * back; }
  const heat = shot === 'squash' ? sm(t, T.energy2, T.heat2 + 6) : 0;
  // the top of every bounce leaves a mark, each lower than the one before
  const tops = [0, 1, 2, 3].map((i) => ({x: xAt(i ? (HITS[i - 1] + HITS[i]) / 2 : GO), y: HIGH * KEEP ** (2 * i) + R, when: i ? (HITS[i - 1] + HITS[i]) / 2 : GO}));
  return <>
    <Grid />
    <Line d="M-9 0H9" c={WHITE} w={6} />
    {shot === 'bounce' && tops.map((m, i) => <Ring key={i} x={m.x} y={m.y} r={R} c={GREY} w={3} o={0.8 * sm(t, m.when, m.when + 8)} />)}
    {[0, 1, 2].map((i) => <Line key={i} d={`M${-0.34 - 0.16 * i} -0.07H${0.34 + 0.16 * i}`} c={RED} w={8 - 2 * i} o={heat * (1 - 0.28 * i)} />)}
    <Ring x={x} y={y + R * (1 - flat)} r={R / Math.sqrt(1 - flat)} ry={R * (1 - flat)} c={BLUE} w={7} fill="#0a2530" />
  </>;
};
