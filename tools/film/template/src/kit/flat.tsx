// A drawn world without depth, seen by the same camera as a 3D one: shots.ts, labels on moving points, loop() and calm.sh work as they are.
// Inside <Flat> everything is in world units, x to the right and y UP, line widths w in pixels. The camera must stand straight (no yaw or pitch).
import React, {createContext, useContext} from 'react';
import {AbsoluteFill} from 'remotion';
import type {Camera} from './shots';
const Scale = createContext(1);
export const Flat: React.FC<{fr: number; cam: Camera; glow?: number; children: React.ReactNode}> = ({fr, cam, glow = 9, children}) => {
  const [x, y] = cam.pixel(fr, [0, 0, 0]), k = cam.pixel(fr, [1, 0, 0])[0] - x;
  if (Math.abs(cam.pixel(fr, [0, 1, 0])[0] - x) > 0.5 || Math.abs(cam.pixel(fr, [0, 1, 0])[1] - y + k) > 0.5) throw new Error('a flat film needs a straight camera: no yaw, no pitch in src/shots.ts');
  const world = <g transform={`translate(${x} ${y}) scale(${k} ${-k})`} fill="none" strokeLinecap="round" strokeLinejoin="round">{children}</g>;
  // the glow is a blurred copy underneath: one filter for the whole picture, because one a line gets slow
  return <Scale.Provider value={k}><AbsoluteFill><svg viewBox="0 0 1080 1920" width={1080} height={1920}>{glow > 0 && <g opacity={0.75} style={{filter: `blur(${glow}px)`}}>{world}</g>}{world}</svg></AbsoluteFill></Scale.Provider>;
};
type Look = {c: string; w?: number; o?: number; fill?: string}; // colour, width in pixels, opacity 0 to 1
// draw 0 to 1: how much of the line is there, from its start. A closed shape: end d with Z.
export const Line: React.FC<{d: string; draw?: number} & Look> = ({d, draw = 1, c, w = 5, o = 1, fill}) => { const k = useContext(Scale); return o <= 0 || draw <= 0 ? null : <path d={d} stroke={c} strokeWidth={w / k} opacity={o} fill={fill} {...(draw < 1 ? {pathLength: 1, strokeDasharray: `${draw} 2`} : {})} />; };
export const Ring: React.FC<{x: number; y: number; r: number; ry?: number} & Look> = ({x, y, r, ry = r, c, w = 5, o = 1, fill}) => { const k = useContext(Scale); return o <= 0 ? null : <ellipse cx={x} cy={y} rx={r} ry={ry} stroke={c} strokeWidth={w / k} opacity={o} fill={fill} />; };
export const Box: React.FC<{x: number; y: number; bw: number; bh: number; round?: number} & Look> = ({x, y, bw, bh, round = 0.06, c, w = 5, o = 1, fill}) => { const k = useContext(Scale); return o <= 0 ? null : <rect x={x - bw / 2} y={y - bh / 2} width={bw} height={bh} rx={round} stroke={c} strokeWidth={w / k} opacity={o} fill={fill} />; };
// faint squares behind everything, so black is a place; step in world units
export const Grid: React.FC<{step?: number; c?: string; o?: number}> = ({step = 0.5, c = '#58c4dd', o = 0.16}) => { const n = 40; return <>{Array.from({length: 2 * n + 1}, (_, i) => (i - n) * step).map((v) => <React.Fragment key={v}><Line d={`M${v} ${-n * step}V${n * step}`} c={c} w={1.5} o={o} /><Line d={`M${-n * step} ${v}H${n * step}`} c={c} w={1.5} o={o} /></React.Fragment>)}</>; };
