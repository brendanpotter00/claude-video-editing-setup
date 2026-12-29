// Evidence kit: dark ground, real things on white cards, yellow highlighter, red pen. Needs lib.js first.
const BG = '#0f1015', PANEL = '#1b1e26', YELLOW = '#ffd23a', RED = '#fd4a3f', INK = '#14161c', GREY = '#8b8f99', PALE = '#d7dae0', WHITE = '#fff';
// sh: the shadow under every card and cut-out. bw: black and white with a bit more punch, for old photos. loud: cheap thumbnail colour.
const DEFS = `<filter id="sh" x="-20%" y="-20%" width="140%" height="150%"><feDropShadow dx="0" dy="14" stdDeviation="14" flood-color="#000" flood-opacity=".5"/></filter>
<filter id="bw"><feColorMatrix type="saturate" values="0"/><feComponentTransfer><feFuncR type="linear" slope="1.15" intercept="-.02"/><feFuncG type="linear" slope="1.15" intercept="-.02"/><feFuncB type="linear" slope="1.15" intercept="-.02"/></feComponentTransfer></filter>
<filter id="trim"><feMorphology in="SourceAlpha" operator="erode" radius="2.2" result="e"/><feComposite in="SourceGraphic" in2="e" operator="in"/></filter>
<filter id="loud"><feColorMatrix type="saturate" values="1.7"/><feComponentTransfer><feFuncR type="linear" slope="1.15"/><feFuncG type="linear" slope="1.05"/><feFuncB type="linear" slope="1.1"/></feComponentTransfer></filter>`;
const shadow = (inner, r = 0, cx = 540, cy = 960) => `<g filter="url(#sh)" transform="rotate(${r} ${cx} ${cy})">${inner}</g>`;
const R = (x, y, w, h, fill, radius = 0, more = '') => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${radius}" fill="${fill}" ${more}/>`;
// Words: Helvetica Neue, tight. weight 800 for the claim, 600 for a document, 500 grey for small facts. a: start, middle, end.
const T = (s, x, y, size, c = INK, weight = 600, a = 'start', more = '') => `<text x="${x}" y="${y}" text-anchor="${a}" font-family="Helvetica Neue, Helvetica, Arial, sans-serif" font-weight="${weight}" font-size="${size}" fill="${c}" letter-spacing="${-size * .012}" ${more}>${s}</text>`;
// Width of a T() line, so a highlight or a card can fit its words.
const wide = (s, size, weight = 600) => { const c = wide.c ||= document.createElement('canvas').getContext('2d'); c.font = `${weight} ${size}px "Helvetica Neue", Helvetica, Arial, sans-serif`; return c.measureText(s).width - s.length * size * .012; };
// One line of words with one phrase highlighted. The yellow starts a little left of x: line other words up with x. marked('Every request waits for the lock.', 'waits for the lock.', 68, 400, 46)
function marked(s, phrase, x, y, size, weight = 600) {
  const i = s.indexOf(phrase); if (i < 0) throw Error('phrase not in line: ' + phrase);
  return hi(x + wide(s.slice(0, i), size, weight) - size * .12, y - size * .86, wide(phrase, size, weight) + size * .24, size * 1.14) + T(s, x, y, size, INK, weight);
}
// hi: draw it before our own words (INK on the yellow, also on a black page). hiOn: after a photo of a light page.
// hiDark: after a photo of a black page; its white words turn dark blue on the yellow.
const hiOn = (...a) => `<g style="mix-blend-mode:multiply">${hi(...a)}</g>`, hiDark = (...a) => `<g style="mix-blend-mode:difference">${hi(...a)}</g>`;
const hi = (x, y, w, h) => `<path class="hi" d="M${x} ${y + 4}L${x + w} ${y - 2}L${x + w + 5} ${y + h}L${x - 3} ${y + h + 3}Z" fill="${YELLOW}"/>`;
// Red pen, 9 to 11 px, slightly shaky.
const pen = (pts, w = 9) => `<path d="${line(pts, { wob: 2, t: .55 })}" fill="none" stroke="${RED}" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
// Circle round the proof. It overshoots its own start, like a marker on paper.
const circle = (cx, cy, rx, ry, w = 10, start = -2) => pen(Array.from({ length: 16 }, (_, i) => { const a = start + i / 13.4 * 6.283, k = 1 + i * .006; return [cx + Math.cos(a) * rx * k, cy + Math.sin(a) * ry * k]; }), w);
// Arrow through points; the head follows the last bit.
function arrow(pts, w = 10, head = 44) { const [a, b] = pts.slice(-2), t = Math.atan2(b[1] - a[1], b[0] - a[0]), h = d => [b[0] - Math.cos(t + d) * head, b[1] - Math.sin(t + d) * head]; return pen(pts, w) + pen([h(.62), b, h(-.62)], w); }
// Anything made up carries this: 40 px on a dark plate, so it reads over white cards, black pages and photos. right: where it ends. y: bottom of the letters.
const example = (right = 888, y = 332, word = 'EXAMPLE', s = 40) => { const w = wide(word, s, 800) + s * .9; return R(right - w, y - s * 1.02, w, s * 1.36, BG, 8, `stroke="${PALE}" stroke-width="3"`) + T(word, right - w / 2, y, s, WHITE, 800, 'middle'); };
// Where a real thing comes from. Real sources get this instead of EXAMPLE.
const source = (title, date, x, y, c = WHITE) => T(title, x, y, 46, c, 800) + T(date, x, y + 50, 40, GREY, 500);
const card = (x, y, w, h, inner = '', r = 22) => shadow(R(x, y, w, h, WHITE, r)) + inner;
// Browser or app window: card plus a grey top bar 84 high. Content starts at y + 110.
const app = (x, y, w, h, inner = '') => shadow(R(x, y, w, h, WHITE, 26)) + R(x, y, w, 84, '#eef0f3', 26) + R(x, y + 44, w, 40, '#eef0f3') + [46, 80, 114].map(d => `<circle cx="${x + d}" cy="${y + 42}" r="11" fill="${PALE}"/>`).join('') + inner;
const avatar = (x, y, r = 30) => `<g transform="translate(${x} ${y}) scale(${r / 30})"><circle r="30" fill="${PALE}"/><circle cy="-8" r="11" fill="#fff"/><path d="M-20 18C-18 0 18 0 20 18Z" fill="#fff"/></g>`;
const button = (s, x, y, w, h, size = 60) => R(x, y, w, h, '#1f5cff', h * .19) + T(s, x + w / 2, y + h / 2 + size * .34, size, '#fff', 800, 'middle');
const cursor = (x, y, s = 1) => g(x, y, s, 0, '<path d="M0 0V122L30 94L52 142L78 130L57 83L98 80Z" fill="#111" stroke="#fff" stroke-width="7" stroke-linejoin="round"/>');
// Comment bubble, sized to its words; r tilts it. tagged: carries EXAMPLE itself (when no other tag is in the picture).
const comment = (s, x, y, size = 56, r = 0, tagged = false) => { const w = Math.max(wide(s, size, 800), tagged ? 200 : 0) + size * 2.1, top = tagged ? 58 : 0, h = size * 1.75 + top; return `<g transform="translate(${x} ${y}) rotate(${r})" filter="url(#sh)"><path d="M16 0H${w - 16}Q${w} 0 ${w} 16V${h - 16}Q${w} ${h} ${w - 16} ${h}H52L14 ${h + 30}V${h}Q0 ${h - 2} 0 ${h - 16}V16Q0 0 16 0Z" fill="#fff"/>${tagged ? T('EXAMPLE', size * 1.55, 56, 40, '#6b7079', 800) : ''}${avatar(size * .8, top + size * .88, size * .5)}${T(s, size * 1.55, top + size * 1.2, size, INK, 800)}</g>`; };
// Part of a photo in a box. f is W x H. The part starts at (cx, cy) and is cw wide; it lands at (x, y), w x h. fx: 'bw' or 'loud'. For a png with a clear background, put an R() behind it.
// over: something drawn on the photo, in the photo's own pixels. It moves and is cut off with the photo, so it cannot spill out.
const photo = (f, W, H, cx, cy, cw, x, y, w, h, fx = '', over = '') => { const id = 'p' + (photo.n = (photo.n || 0) + 1), s = w / cw; return `<clipPath id="${id}"><rect x="${x}" y="${y}" width="${w}" height="${h}"/></clipPath><g clip-path="url(#${id})" ${fx && `filter="url(#${fx})"`}>${img(f, x - cx * s, y - cy * s, W * s, H * s)}${over && `<g transform="translate(${x - cx * s} ${y - cy * s}) scale(${s})">${over}</g>`}</g>`; };
// Printed photo with a white edge, a little crooked.
const print = (f, W, H, cx, cy, cw, x, y, w, h, r = -2, fx = 'bw') => shadow(R(x - 14, y - 14, w + 28, h + 28, WHITE) + photo(f, W, H, cx, cy, cw, x, y, w, h, fx), r, x + w / 2, y + h / 2);
// Someone cut out (a png with a clear background), standing on the dark ground. It keeps its proportions inside w x h and sits on
// the bottom of that box. The edge is trimmed 2 px to lose the pale fringe.
const cutout = (f, x, y, w, h, fx = 'bw') => `<g filter="url(#sh)"><g filter="url(#trim)"><g ${fx && `filter="url(#${fx})"`}><image href="${f}" x="${x}" y="${y}" width="${w}" height="${h}" preserveAspectRatio="xMidYMax meet"/></g></g></g>`;
// A code window. lines: plain text, one string a line, first: the number of the first line. mark: which line (counted from 0) gets the yellow.
// Real code gets source('the file', 'commit abc1234, 12 May 2026') under it. Crop to the few lines that matter: 9 at most, about 28 letters each at size 44.
const CODE = 'Menlo, Consolas, monospace';
const code = (lines, x, y, w, { size = 44, first = 1, mark = -1, name = '' } = {}) => { const step = size * 1.62, h = 110 + lines.length * step + 24, esc = t => t.replace(/&/g, '&amp;').replace(/</g, '&lt;');
  const row = (t, i) => { const by = y + 110 + step * (i + .72), on = i === mark; return (on ? hi(x + size * 1.9, by - size * .95, t.trimEnd().length * size * .602 + size * .7, size * 1.36) : '') + texture(`<text x="${x + size * 1.35}" y="${by}" text-anchor="end" font-family="${CODE}" font-size="${size * .72}" fill="${GREY}">${first + i}</text>`) + `<text x="${x + size * 2.1}" y="${by}" font-family="${CODE}" font-size="${size}" font-weight="${on ? 700 : 400}" fill="${on ? INK : PALE}" xml:space="preserve">${esc(t)}</text>`; };
  return shadow(R(x, y, w, h, PANEL, 22)) + [46, 80, 114].map(d => `<circle cx="${x + d}" cy="${y + 46}" r="11" fill="#3a3f4b"/>`).join('') + (name ? T(name, x + 150, y + 61, 40, GREY, 500) : '') + lines.map(row).join(''); };
