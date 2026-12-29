// One line, always in the same place: y 1182 to 1250, x 70 to 780. Only the words change. The word being said is white, the ones to come are dimmer.
import React, {useMemo} from 'react';
import {CAPTION} from './area';
import {FONT, wide} from './text';
import type {Chunk} from '../lib';
const SIZE = 49, WEIGHT = 750, GAP = -0.6, PAD = 22, EARLY = 1.2; // a caption stands 1.2 frames before its word
// A caption goes with the picture it belongs to: it neither lingers after a cut nor comes just before one.
const span = (c: Chunk, cuts: number[]) => {
  let a = c.s * 30 - EARLY, b = c.e * 30 - EARLY; const said = c.words[c.words.length - 1].e * 30;
  for (const q of cuts) { const x = q - 0.5; if (x > said - 4 && x < b) b = x; if (x > a && x <= a + 4) a = x; }
  return {a, b};
};
export const Captions: React.FC<{fr: number; chunks: Chunk[]; cuts: number[]}> = ({fr, chunks, cuts}) => {
  const rows = useMemo(() => chunks.map((c) => {
    const s = c.words.map((w) => w.w).join(' '), w = wide(s, SIZE, WEIGHT, GAP) + 2 * PAD;
    if (w > CAPTION.right - CAPTION.left) throw new Error(`caption "${s}" is ${Math.round(w)} px wide, there is room for ${CAPTION.right - CAPTION.left}: split it in src/captions.ts`);
    return {...c, ...span(c, cuts)};
  }), [chunks, cuts]);
  const c = rows.find((x) => fr >= x.a && fr < x.b); if (!c) return null;
  return <div style={{position: 'absolute', left: CAPTION.left, width: CAPTION.right - CAPTION.left, top: CAPTION.top, height: CAPTION.bottom - CAPTION.top, display: 'flex', alignItems: 'center', justifyContent: 'center'}}>
    <div style={{whiteSpace: 'nowrap', fontFamily: FONT, fontWeight: WEIGHT, fontSize: SIZE, lineHeight: '68px', letterSpacing: GAP, padding: `0 ${PAD}px`, borderRadius: 16, background: 'rgba(4,7,14,.66)', textShadow: '0 2px 4px rgba(0,0,0,.9)'}}>
      {c.words.map((w, i) => <span key={i} style={{color: fr >= w.s * 30 - EARLY ? '#fff' : 'rgba(214,226,250,.60)'}}>{w.w}{i < c.words.length - 1 ? ' ' : ''}</span>)}
    </div>
  </div>;
};
