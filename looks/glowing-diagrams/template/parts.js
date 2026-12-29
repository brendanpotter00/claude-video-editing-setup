// Glowing diagrams kit: thin bright lines on black. Needs lib.js first.
// One colour is one meaning for the whole video: yellow a person, blue the machine or system, red the bad thing, green a second good thing, white the maths, grey furniture.
const YELLOW = '#ffe14a', BLUE = '#58c4dd', RED = '#fc6255', GREEN = '#83c167', WHITE = '#f4f6fa', GREY = '#8a93a3';
const DEFS = `<filter id="gl" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur stdDeviation="9" result="b"/><feColorMatrix in="b" values="1 0 0 0 0 0 1 0 0 0 0 0 1 0 0 0 0 0 .75 0" result="c"/><feMerge><feMergeNode in="c"/><feMergeNode in="SourceGraphic"/></feMerge></filter>`;
const glow = inner => `<g filter="url(#gl)">${inner}</g>`; // put lines in here, not words
// L: a path you write yourself. S: a smooth line through points. O: a circle. 5 to 6 px for the main things, 2.5 to 4 for detail.
const L = (d, c = WHITE, w = 5, more = '') => `<path d="${d}" fill="none" stroke="${c}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round" ${more}/>`;
const S = (pts, c = WHITE, w = 6, more = '') => L(line(pts), c, w, more);
const O = (x, y, r, c = WHITE, w = 5, fill = 'none', more = '') => `<circle cx="${x}" cy="${y}" r="${r}" fill="${fill}" stroke="${c}" stroke-width="${w}" ${more}/>`;
// One serif for everything: labels, numbers, formulas. italic for a letter that stands for a number.
const T = (s, x, y, size = 50, c = WHITE, { italic = false, a = 'middle' } = {}) => `<text x="${x}" y="${y}" text-anchor="${a}" font-family="STIX Two Text, STIXGeneral, Cambria, Times New Roman, serif" font-size="${size}" fill="${c}" ${italic ? 'font-style="italic"' : ''}>${s}</text>`;
const ground = (op = .4) => { let s = ''; for (let x = 0; x <= 1080; x += 90) s += `<path d="M${x} 0V1920"/>`; for (let y = 60; y <= 1920; y += 90) s += `<path d="M0 ${y}H1080"/>`; return `<rect width="1080" height="1920" fill="#000"/><g stroke="#155068" stroke-width="1.5" opacity="${op}">${s}</g>`; };
// The room behind a filmed person, nearly blacked out, so the lines glow. Then draw their cut-out on top.
const dimRoom = f => img(f, 0, 0, 1080, 1920) + `<rect width="1080" height="1920" fill="#000" opacity=".9"/>`;
const arrow = (x1, y1, x2, y2, c = WHITE, w = 6, h = 34) => { const t = Math.atan2(y2 - y1, x2 - x1), p = d => `${x2 - Math.cos(t + d) * h} ${y2 - Math.sin(t + d) * h}`; return L(`M${x1} ${y1}L${x2} ${y2}M${p(.75)}L${x2} ${y2}L${p(-.75)}`, c, w); };
// Person. (x, y) is between the feet, about 236 tall at s = 1. arms: lists of points from the shoulder [0, -134].
// eyes: open or shut. mood: smile, flat or down. look [x, y] moves the eyes: [0, -10] looks up, [10, 0] right.
// A point [px, py] of an arm lands on the frame at [x + px * s, y + py * s].
const person = (x, y, s = 1, { arms = [[[0, -134], [-34, -106], [-28, -70]], [[0, -134], [34, -106], [28, -70]]], eyes = 'open', mood = 'smile', look = [0, 0], c = YELLOW } = {}) => { const w = 6 / s;
  const eye = X => eyes === 'open' ? O(X + look[0], -200 + look[1], 4, c, 2, c) : L(`M${X - 9} -202Q${X} -194 ${X + 9} -202`, c, 4 / s);
  return `<g transform="translate(${x} ${y}) scale(${s})">${O(0, -196, 40, c, w)}${eye(-13)}${eye(13)}${L({ smile: 'M-11 -183Q0 -173 11 -183', flat: 'M-10 -180H10', down: 'M-10 -176Q0 -184 10 -176' }[mood], c, 4 / s)}${S([[0, -156], [2, -100], [0, -62]], c, w)}${S([[0, -62], [-20, -30], [-26, 0]], c, w)}${S([[0, -62], [20, -30], [26, 0]], c, w)}${arms.map(a => S(a, c, w)).join('')}</g>`; };
// A network: the machine, a system, a model. cols is dots per column. (x, y) is the top left, gap x and gap y between dots. Returns a picture; net.at(col, row) is a dot's place.
function net(x, y, { cols = [3, 4, 3], gx = 120, gy = 88, r = 19, c = BLUE } = {}) {
  const max = Math.max(...cols), at = (i, j) => [x + i * gx, y + (max - cols[i]) * gy / 2 + j * gy]; net.at = at; let s = '';
  cols.slice(0, -1).forEach((n, i) => { for (let a = 0; a < n; a++) for (let b = 0; b < cols[i + 1]; b++) s += L(`M${at(i, a)}L${at(i + 1, b)}`, c, 2.5, `opacity="${.35 + ((a * 7 + b * 3 + i) % 6) / 10}"`); });
  cols.forEach((n, i) => { for (let a = 0; a < n; a++) s += O(...at(i, a), r, c, 4.5, (i * 3 + a * 5) % 4 < 2 ? c : '#06141b'); });
  return s;
}
// Shapes that stand for "a thing somebody made": a flower curve with k petals and a spiral. Both give a path for L().
// The flower reaches 1.55 * s from its middle. from/to 0 to 1 draws part of it; n whole petals: from -.5 / k to (n - .5) / k.
const petals = (cx, cy, s, k, from = 0, to = 1, n = 260) => { let d = ''; for (let i = 0; i <= n; i++) { const a = (from + (to - from) * i / n) * 6.28318, x = cx + s * (Math.cos(a) + .55 * Math.cos((1 - k) * a)), y = cy + s * (Math.sin(a) + .55 * Math.sin((1 - k) * a)); d += (i ? 'L' : 'M') + x.toFixed(1) + ' ' + y.toFixed(1); } return d; };
const spiral = (cx, cy, r, turns) => { let d = ''; for (let i = 0; i <= 160; i++) { const a = i / 160 * turns * 6.28318, q = r * i / 160; d += (i ? 'L' : 'M') + (cx + q * Math.cos(a)).toFixed(1) + ' ' + (cy + q * Math.sin(a)).toFixed(1); } return d; };
// A curve from a rule: curve(x => ..., x from, x to), all in frame pixels. step 1 or 2 where it is steep.
const curve = (f, a, b, step = 8) => { let d = ''; for (let x = a; ; x = Math.min(b, x + step)) { d += (d ? 'L' : 'M') + x + ' ' + f(x).toFixed(1); if (x >= b) return d; } };
// Axes: corner at (x, y), w wide, h high. Grey. nx, ny: how many parts; tick i is at x + w * i / nx. 0 for no ticks.
const axes = (x, y, w, h, nx = 5, ny = 0) => { let s = `M${x} ${y - h}V${y}H${x + w}`; for (let i = 1; i < nx; i++) s += `M${x + w * i / nx} ${y - 10}V${y + 10}`; for (let i = 1; i < ny; i++) s += `M${x - 10} ${y - h * i / ny}H${x + 10}`; return L(s, GREY, 4); };
// Speech bubble: red outline, dark fill, sized to its words. tip is where the tail ends.
const bubble = (s, x, y, tip, size = 56, c = RED) => { const w = s.length * size * .5 + 64, h = size * 1.75, k = Math.max(x + 40, Math.min(x + w - 70, tip[0])), up = tip[1] < y; const d = up ? `M${x + 26} ${y}H${k}L${tip}L${k + 34} ${y}H${x + w - 26}` : `M${x + 26} ${y}H${x + w - 26}`, e = up ? `H${x + 26}` : `H${k + 34}L${tip}L${k} ${y + h}H${x + 26}`;
  return glow(`<path d="${d}Q${x + w} ${y} ${x + w} ${y + 26}V${y + h - 26}Q${x + w} ${y + h} ${x + w - 26} ${y + h}${e}Q${x} ${y + h} ${x} ${y + h - 26}V${y + 26}Q${x} ${y} ${x + 26} ${y}Z" fill="#0b0b0f" stroke="${c}" stroke-width="4.5" stroke-linejoin="round"/>`) + T(s, x + w / 2, y + h / 2 + size * .33, size, c); };
