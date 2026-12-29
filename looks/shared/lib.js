// Small helpers every drawn look uses. A picture is one 1080 x 1920 SVG. looks/new-shot.sh copies this file beside each picture.html.
let _s = 7;
const seed = n => { _s = n; }; // same seed, same shakes: change it to redo the wobble
const rnd = (a = 1, b) => { _s = (_s * 16807) % 2147483647; const r = (_s % 100000) / 100000; return b === undefined ? r * a : a + r * (b - a); };
// A smooth line through points. wob > 0 shakes it.
function line(pts, { close = false, wob = 0, t = .5 } = {}) {
  const p = pts.map(([x, y]) => [x + (wob ? rnd(-wob, wob) : 0), y + (wob ? rnd(-wob, wob) : 0)]), n = p.length;
  const at = i => close ? p[(i + n) % n] : p[Math.max(0, Math.min(n - 1, i))], f = v => v.toFixed(1), k = t / 3;
  let d = `M${f(p[0][0])} ${f(p[0][1])}`;
  for (let i = 0; i < (close ? n : n - 1); i++) { const [a, b, c, e] = [at(i - 1), at(i), at(i + 1), at(i + 2)]; d += `C${f(b[0] + (c[0] - a[0]) * k)} ${f(b[1] + (c[1] - a[1]) * k)} ${f(c[0] - (e[0] - b[0]) * k)} ${f(c[1] - (e[1] - b[1]) * k)} ${f(c[0])} ${f(c[1])}`; }
  return d + (close ? 'Z' : '');
}
const poly = pts => 'M' + pts.map(p => p.join(' ')).join('L') + 'Z';
const g = (x, y, s, r, inner) => `<g transform="translate(${x} ${y}) rotate(${r || 0}) scale(${s})">${inner}</g>`;
// Name each thing that will move later: part('robot', ...)
const part = (id, inner) => `<g id="${id}">${inner}</g>`;
// Words that are only texture (tiny labels, a poster in the back): the safe zone check skips them.
const texture = inner => `<g data-texture="1">${inner}</g>`;
// Wrap the one or two things the point depends on: the check fails if they sit under the app's buttons or caption.
const must = inner => `<g data-must="1">${inner}</g>`;
const img = (f, x, y, w, h, more = '') => `<image href="${f}" x="${x}" y="${y}" width="${w}" height="${h}" preserveAspectRatio="none" ${more}/>`;
// Layout "face": a 1080 x 1920 still from the film. box is the head [x, y, w, h], so the check can tell when words cover it.
const filmed = (f, box) => img(f, 0, 0, 1080, 1920) + (box ? `<rect data-face="1" x="${box[0]}" y="${box[1]}" width="${box[2]}" height="${box[3]}" fill="none"/>` : '');
// Layout "split screen": the drawing fills the top 54%, the same still slides down underneath, never scaled.
const CUT = 1037;
const split = (f, inner, down = 392) => `<clipPath id="low"><rect y="${CUT}" width="1080" height="${1920 - CUT}"/></clipPath><clipPath id="top"><rect width="1080" height="${CUT}"/></clipPath><g clip-path="url(#low)">${img(f, 0, down, 1080, 1920)}</g><g clip-path="url(#top)">${inner}</g>`;
function draw(inner, defs = '') { document.body.style.margin = 0; document.body.insertAdjacentHTML('beforeend', `<svg xmlns="http://www.w3.org/2000/svg" width="1080" height="1920" viewBox="0 0 1080 1920" style="display:block"><defs>${defs}</defs>${inner}</svg>`); }
