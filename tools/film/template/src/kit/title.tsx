// What the film explains: on the screen from frame 1 at full strength, 4 real seconds at any speed, then out in one move.
// It is back on the last frames, so the loop has no seam.
import React from 'react';
import {AREA, TITLE} from './area';
import {FONT, wide} from './text';
export type Row = {s: string; size: number; pill?: boolean};
const STAND = 4 * 30, LEAVE = 22; // frames of the finished film
export const titleUp = (fr: number, speed: number, end: number) => fr < (STAND + LEAVE) * speed || fr > end - 14;
export const Title: React.FC<{rows: Row[]; ink: [string, string]; c: string; fr: number; speed: number; end: number}> = ({rows, ink, c, fr, speed, end}) => {
  const late = fr > end - 14, out = Math.min(1, Math.max(0, (fr - STAND * speed) / (LEAVE * speed)));
  const away = late ? 0 : out * out * (3 - 2 * out), seen = late ? Math.min(1, (fr - (end - 14)) / 9) : 1; if (away >= 1 || seen <= 0) return null;
  const high = rows.reduce((h, r) => h + r.size * (r.pill ? 1.26 : 1.06) + 10, -10), top = TITLE.top + 8;
  for (const r of rows) if (wide(r.s, r.size, 850, -2.6) + (r.pill ? 80 : 0) > AREA.right - AREA.left) throw new Error(`title row "${r.s}" is too wide: make it smaller`);
  if (top + high > TITLE.bottom) throw new Error(`the title ends at y ${Math.round(top + high)}, it must end above ${TITLE.bottom}`);
  return <div style={{position: 'absolute', opacity: seen, left: AREA.left, width: AREA.right - AREA.left, top, transform: `translateY(${-660 * away}px)`, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 10, fontFamily: FONT, fontWeight: 850, letterSpacing: -2.6, whiteSpace: 'nowrap', filter: 'drop-shadow(0 6px 14px rgba(0,0,0,.75))'}}>
    {rows.map((r) => <div key={r.s} style={{fontSize: r.size, height: r.size * (r.pill ? 1.26 : 1.06), lineHeight: `${r.size * (r.pill ? 1.16 : 1.0)}px`, color: r.pill ? c : '#fff', background: r.pill ? `linear-gradient(${ink[0]},${ink[1]})` : undefined, borderRadius: 80, padding: r.pill ? '0 40px' : 0}}>{r.s}</div>)}
  </div>;
};
