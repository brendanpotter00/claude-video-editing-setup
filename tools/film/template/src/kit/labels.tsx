// Labels: the few words in the picture. A label cannot leave the free area: its real size is measured and it is moved
// back in, also when it hangs on a moving point; one that can never fit stops the render. It ends with its shot.
import React from 'react';
import {AREA, LABEL_BOTTOM, TITLE} from './area';
import {FONT, wide} from './text';
import type {Camera} from './shots';
export type Label = {
  s: string; // \n for a second line
  a: number; b?: number; // first and last frame; without b it stands to the end of its shot
  at: [number, number] | ((t: number) => [number, number, number]); // the middle: a pixel, or a point of the world to hang on
  dx?: number; dy?: number; size?: number; // pixels
  ink: string; c: string; // the pill, the letters
};
export const IN = 7, OUT = 5; // frames to fade in and out
const clamp = (x: number, a: number, b: number) => Math.min(b, Math.max(a, x)), sm = (t: number, a: number, b: number) => { const x = clamp((t - a) / (b - a), 0, 1); return x * x * (3 - 2 * x); };
// frames in which a label is seen, clipped to its shot
export const life = (l: Label, cam: Camera, end: number) => { const i = cam.shotAt(l.a), next = cam.SHOTS[i + 1]?.from ?? end; return {from: l.a, to: Math.min((l.b ?? next) + (l.b === undefined ? 0 : OUT), next), first: l.a <= cam.SHOTS[i].from + 1, last: next}; };
export const place = (x: number, y: number, w: number, h: number, titleUp: boolean, name: string) => {
  const top = titleUp ? TITLE.bottom + 12 : AREA.top; if (w > AREA.right - AREA.left || h > LABEL_BOTTOM - top) throw new Error(`label "${name}" does not fit: ${Math.round(w)} x ${Math.round(h)} px`);
  y = clamp(y, top + h / 2, LABEL_BOTTOM - h / 2);
  const right = AREA.right - (AREA.right - AREA.rightLow) * clamp((y + h / 2 - (AREA.lowFrom - 40)) / 40, 0, 1); // gives way smoothly, so a label that sinks past the line does not jump
  if (w > right - AREA.left) throw new Error(`label "${name}" is too wide for its height: ${Math.round(w)} px of ${Math.round(right - AREA.left)}`);
  return [clamp(x, AREA.left + w / 2, right - w / 2), y];
};
export const Labels: React.FC<{list: Label[]; fr: number; cam: Camera; end: number; titleUp: boolean}> = ({list, fr, cam, end, titleUp}) => <>{list.map((l, i) => {
  const v = life(l, cam, end); if (fr < v.from - 0.5 || fr >= v.to - 0.5) return null;
  const k = (v.first ? 1 : sm(fr, v.from - 1, v.from + IN)) * (l.b === undefined ? 1 : 1 - sm(fr, l.b, l.b + OUT)); if (k <= 0) return null;
  const size = l.size ?? 56, rows = l.s.split('\n'), w = Math.max(...rows.map((r) => wide(r, size, 800, -0.8))) + 60, h = rows.length * size * 1.08 + 16;
  const [x0, y0] = typeof l.at === 'function' ? cam.pixel(fr, l.at(cam.inShot(fr, fr))) : l.at, [x, y] = place(x0 + (l.dx ?? 0), y0 + (l.dy ?? 0), w, h, titleUp, l.s);
  return <div key={i} style={{position: 'absolute', left: x - w / 2, top: y - h / 2, width: w, height: h, boxSizing: 'border-box', padding: '5px 0 11px', borderRadius: 44, background: l.ink, color: l.c, opacity: k, fontFamily: FONT, fontWeight: 800, fontSize: size, letterSpacing: -0.8, lineHeight: 1.08, whiteSpace: 'pre', textAlign: 'center', boxShadow: '0 8px 26px rgba(0,0,0,.45)'}}>{l.s}</div>;
})}</>;
