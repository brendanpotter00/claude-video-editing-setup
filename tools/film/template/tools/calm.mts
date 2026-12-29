// The camera against the rule, at the final speed: a move takes 0.7 s or longer, a rest 1.5 s or longer, no shot is under 1.5 s.
// "w/s" = how fast the picture slides or grows, in picture widths a second; under 0.10 it only drifts.
// A move is what shots.ts calls move: true. Then every label: how long it stands (1 s at least), and how the captions are split.
import {CAM} from '../src/shots.ts'; import {T} from '../src/timing.ts'; import {LABELS} from '../src/labels.ts'; import {life} from '../src/kit/labels.tsx'; import {CHUNKS} from '../src/captions.ts'; import SPEED from '../src/speed.json'; import * as THREE from 'three';
const SP = SPEED as number, sec = (f: number) => (f / 30 / SP).toFixed(2); let bad = 0;
const cam = (t: number, i: number) => { const c = CAM.SHOTS[i].rig(t), k = new THREE.PerspectiveCamera(2 * Math.atan(18 / c.mm) * 180 / Math.PI, 9 / 16, 0.1, 900); k.position.copy(c.pos); k.lookAt(c.look); k.updateMatrixWorld(); return {k, d: c.pos.distanceTo(c.look)}; };
const speed = (t: number) => { const i = CAM.shotAt(t), a = cam(t, i), b = cam(t + 1, i), tn = Math.tan(a.k.fov / 2 * Math.PI / 180); let m = 0; for (const [x, y] of [[0, 0], [-0.6, 0.4], [0.6, 0.4], [-0.6, -0.2], [0.6, -0.2]]) { const q = new THREE.Vector3(x * tn * 9 / 16 * a.d, y * tn * a.d, -a.d).applyMatrix4(a.k.matrixWorld).project(b.k); m = Math.max(m, Math.hypot((q.x - x) / 2, ((q.y - y) / 2) * (16 / 9)) * 30 * SP); } return m; };
const row = (what: string, a: number, b: number, least: number) => { let pk = 0; for (let t = Math.ceil(a); t < b - 1; t++) if (CAM.shotAt(t) === CAM.shotAt(t + 1)) pk = Math.max(pk, speed(t)); const s = (b - a) / 30 / SP, short = s < least - 0.01, fast = what === 'rests' && pk > 0.16; if (short || fast) bad++; console.log(`  ${what.padEnd(6)}${sec(a).padStart(6)} to ${sec(b).padStart(6)}  ${s.toFixed(2)} s  peak ${pk.toFixed(2)} w/s${short ? '  <-- TOO SHORT' : ''}${fast ? '  <-- TOO FAST FOR A REST: write move: true' : ''}`); };
CAM.SHOTS.forEach((s, i) => {
  const end = CAM.SHOTS[i + 1]?.from ?? T.end, last = i === CAM.SHOTS.length - 1; let from = s.from; console.log('shot', s.name); if ((end - s.from) / 30 / SP < 1.49) { bad++; console.log('  the whole shot is under 1.5 s  <-- TOO SHORT'); }
  s.keys.forEach((k, j) => { if (!k.move || !j) return; const a = Math.max(s.from, s.keys[j - 1].at), b = Math.min(end, k.at); if (a > from) row('rests', from, a, 1.5); row('moves', a, b, 0.7); from = b; });
  if (from < end) row('rests', from, end, last && from > s.from ? 0 : 1.5); // the end of the last shot runs on into the first
});
console.log('labels'); for (const l of LABELS) { const v = life(l, CAM, T.end), short = (v.to - v.from) / 30 / SP < 1; if (short) bad++; console.log(`  ${sec(v.from).padStart(6)} to ${sec(v.to).padStart(6)}  ${sec(v.to - v.from)} s  ${l.s.replace('\n', ' ')}${short ? '  <-- UNDER A SECOND' : ''}`); }
console.log('captions: ' + CHUNKS.map((c) => c.words.map((w) => w.w).join(' ')).join(' | '));
console.log(bad ? `${bad} to fix` : 'calm: ok'); process.exitCode = bad ? 1 : 0;
