// Words and time. Everything in the film runs on film time: 30 frames a second of the voice AS RECORDED. The final speed
// (src/speed.json) is applied once, in Film.tsx and Root.tsx. A cue is "this phrase in line 8", so a phrase said in several
// lines never lands on the wrong one, and a changed script stops the film instead of shifting it.
import words from './words.json';
export type Word = {w: string; s: number; e: number; l: number}; // seconds; l = line of script.md
export type Chunk = {s: number; e: number; words: Word[]};
export type SoundEvent = {id: string; fr: number; dur?: number; what: string; x?: number};
export const FPS = 30;
export const WORDS = words as Word[];
const norm = (s: string) => s.toLowerCase().replace(/[^a-z0-9']/g, '');
const find = (line: number, phrase: string, nth: number) => {
  const W = WORDS.filter((w) => w.l === line), p = phrase.split(/\s+/).map(norm), hits: Word[][] = [];
  for (let i = 0; i + p.length <= W.length; i++) if (p.every((x, j) => norm(W[i + j].w) === x)) hits.push(W.slice(i, i + p.length));
  if (!hits[nth]) throw new Error(`cue not found: line ${line} "${phrase}" #${nth}`);
  return hits[nth];
};
export const f = (sec: number) => Math.round(sec * FPS);
export const at = (line: number, phrase: string, nth = 0) => f(find(line, phrase, nth)[0].s);
export const till = (line: number, phrase: string, nth = 0) => f(find(line, phrase, nth).slice(-1)[0].e);
export const start = (line: number) => { const w = WORDS.find((x) => x.l === line); if (!w) throw new Error(`no line ${line} in words.json`); return f(w.s); };
export const VO_END = WORDS[WORDS.length - 1].e;
export const TOTAL = f(VO_END + 1.55);

// Captions: 2 to 4 words, broken where the sentence breaks. `byHand` replaces the automatic split; a mismatch with the words stops the film.
const WEAK = new Set('a an the of to in on at by for and but or so if is are it its your my that this with from as'.split(' ')), MOST = 24;
const split = (W: Word[]): Word[][] => {
  const n = W.length, best = [0, ...Array(n).fill(Infinity)], from = Array(n + 1).fill(0);
  for (let j = 1; j <= n; j++) for (let i = Math.max(0, j - 5); i < j; i++) {
    const g = W.slice(i, j), len = g.map((w) => w.w).join(' ').length, last = g[g.length - 1].w; if (len > MOST && g.length > 1) continue;
    let c = g.length === 1 ? 5 : g.length === 5 ? 4 : 0;
    for (const w of g.slice(0, -1)) c += /[.?!:]$/.test(w.w) ? 60 : /[,;]$/.test(w.w) ? 9 : 0;
    if (/[.?!:]$/.test(last)) c -= 1; else if (!/[,;]$/.test(last)) c += 2 + (WEAK.has(norm(last)) ? 4 : 0);
    if (g[g.length - 1].e - g[0].s < 0.5) c += 3;
    if (best[i] + c < best[j]) { best[j] = best[i] + c; from[j] = i; }
  }
  const out: Word[][] = []; for (let j = n; j > 0; j = from[j]) out.unshift(W.slice(from[j], j)); return out;
};
export const chunks = (byHand?: string[]): Chunk[] => {
  let groups: Word[][];
  if (byHand) {
    let i = 0; groups = byHand.map((l) => { const p = l.split(/\s+/), g = WORDS.slice(i, i + p.length); i += p.length; if (g.map((w) => norm(w.w)).join(' ') !== p.map(norm).join(' ')) throw new Error(`caption mismatch at "${l}" / "${g.map((w) => w.w).join(' ')}"`); return g; });
    if (i !== WORDS.length) throw new Error(`captions cover ${i} of ${WORDS.length} words`);
  } else groups = [...new Set(WORDS.map((w) => w.l))].flatMap((l) => split(WORDS.filter((w) => w.l === l)));
  return groups.map((g, k) => { const last = g[g.length - 1], next = groups[k + 1]?.[0]; return {s: g[0].s, e: next ? Math.min(next.s, last.e + 0.5) : last.e + 0.8, words: g}; });
};
