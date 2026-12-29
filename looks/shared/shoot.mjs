// Turns a picture page into a 1080 x 1920 jpg and checks it.
//   node looks/shared/shoot.mjs <folder>/picture.html <folder>/out.jpg
//   node looks/shared/shoot.mjs <folder>/out.jpg      (a finished picture: only makes the check view)
// Also writes out-check.jpg: the picture at phone size, beside a copy with the covered areas in red and the head in green.
import { chromium } from 'playwright';
import { pathToFileURL } from 'node:url';
import path from 'node:path';
import fs from 'node:fs';

const page_ = process.argv[2], made = /\.(jpe?g|png)$/i.test(page_ || ''), out = process.argv[3] || (made && page_);
if (!page_ || !out) { console.error('usage: shoot.mjs picture.html out.jpg'); process.exit(2); }
// the numbers come from .claude/skills/tiktok-safe-area/SKILL.md
const ZONE = { left: 70, right: 890, top: 290, bottom: 1250, railFrom: 840, railX: 780 };
const problems = [], notes = [];

const browser = await chromium.launch();
const p = await browser.newPage({ viewport: { width: 1080, height: 1920 } });
p.on('pageerror', e => problems.push('SCRIPT ERROR: ' + e.message));
p.on('requestfailed', r => problems.push('MISSING FILE: ' + decodeURIComponent(r.url()).split('/').slice(-3).join('/')));
if (!made) await p.goto(pathToFileURL(path.resolve(page_)).href, { waitUntil: 'networkidle' });
await p.evaluate(() => document.fonts.ready);

const words = await p.evaluate(() => {
  const face = document.querySelector('[data-face]')?.getBoundingClientRect();
  return [...document.querySelectorAll('svg text, .words, .read')].filter(t => t.textContent.trim() && !t.closest('[data-texture]')).map(t => {
    const r = t.getBoundingClientRect(), m = t.getScreenCTM?.();
    const size = parseFloat(getComputedStyle(t).fontSize) * (m ? Math.sqrt(Math.abs(m.a * m.d - m.b * m.c)) : 1);
    const onFace = face && r.left < face.right - 8 && r.right > face.left + 8 && r.top < face.bottom - 8 && r.bottom > face.top + 8;
    return { t: t.textContent.trim().replace(/\s+/g, ' ').slice(0, 40), l: r.left, r: r.right, y: r.top + r.height * .12, b: r.bottom - r.height * .15, size, onFace };
  });
});
// must(...) pieces: the whole piece has to be in the clear area, give or take 40 px.
for (const m of await p.evaluate(() => [...document.querySelectorAll('[data-must]')].map(e => { const r = e.getBoundingClientRect(); return { n: e.closest('[id]')?.id || '?', l: r.left, r: r.right, y: r.top, b: r.bottom }; }))) {
  const right = m.b > ZONE.railFrom + 60 ? ZONE.railX : ZONE.right;
  if (m.l < ZONE.left - 40 || m.r > right + 40 || m.y < ZONE.top - 40 || m.b > ZONE.bottom + 40) problems.push(`MUST SEE "${m.n}": x ${m.l | 0} to ${m.r | 0}, y ${m.y | 0} to ${m.b | 0} runs out of the clear area`);
}
words.forEach((a, i) => words.slice(i + 1).forEach(b => { if (Math.min(a.r, b.r) - Math.max(a.l, b.l) > 6 && Math.min(a.b, b.b) - Math.max(a.y, b.y) > 6) problems.push(`WORDS "${a.t}" and "${b.t}" overlap`); }));
for (const t of await p.evaluate(() => [...document.querySelectorAll('[data-cover]')].flatMap(c => { const a = c.getBoundingClientRect(); // a bubble drawn over earlier words
  return [...document.querySelectorAll('svg text')].filter(t => !t.closest('[data-texture]') && t.compareDocumentPosition(c) & 4).filter(t => { const b = t.getBoundingClientRect(); return Math.min(a.right, b.right) - Math.max(a.left, b.left) > 12 && Math.min(a.bottom, b.bottom) - Math.max(a.top, b.top) > 12; }).map(t => t.textContent); }))) problems.push(`WORDS "${t}" are under a bubble`);
for (const w of words) {
  const why = [];
  if (w.l < ZONE.left) why.push(`starts at x ${w.l | 0}, wants ${ZONE.left}+`);
  const right = w.b > ZONE.railFrom ? ZONE.railX : ZONE.right;
  if (w.r > right) why.push(`ends at x ${w.r | 0}, wants ${right} or less`);
  if (w.y < ZONE.top) why.push(`top at y ${w.y | 0}, wants ${ZONE.top}+`);
  if (w.b > ZONE.bottom) why.push(`bottom at y ${w.b | 0}, wants ${ZONE.bottom} or less`);
  if (w.onFace) why.push('covers the face');
  if (why.length) problems.push(`WORDS "${w.t}": ${why.join('; ')}`);
  if (w.size < 39.5) notes.push(`SMALL "${w.t}": ${w.size | 0} px. Under 40 is hard to read on a phone.`);
}

fs.mkdirSync(path.dirname(path.resolve(out)), { recursive: true });
let q = 90; if (!made) do { await p.screenshot({ path: out, type: 'jpeg', quality: q }); q -= 6; } while (fs.statSync(out).size > 500000 && q > 50);

const src = `data:image/${/png$/i.test(out) ? 'png' : 'jpeg'};base64,` + fs.readFileSync(out).toString('base64');
const face = await p.evaluate(() => { const r = document.querySelector('[data-face]')?.getBoundingClientRect(); return r && [r.x, r.y, r.width, r.height]; });
const red = (x, y, w, h) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" fill="#f00" opacity=".3"/>`, Z = ZONE;
const c = await browser.newPage({ viewport: { width: 860, height: 960 } });
await c.setContent(`<body style="margin:0;background:#777;display:flex;gap:20px;align-items:flex-start"><img src="${src}" width="300" height="533"><svg width="540" height="960" viewBox="0 0 1080 1920"><image href="${src}" width="1080" height="1920"/>${red(0, 0, 1080, Z.top)}${red(0, Z.bottom, 1080, 1920 - Z.bottom)}${red(0, Z.top, Z.left, Z.bottom - Z.top)}${red(Z.right, Z.top, 1080 - Z.right, Z.railFrom - Z.top)}${red(Z.railX, Z.railFrom, 1080 - Z.railX, Z.bottom - Z.railFrom)}${face ? `<rect x="${face[0]}" y="${face[1]}" width="${face[2]}" height="${face[3]}" fill="none" stroke="#0f0" stroke-width="6"/>` : ''}</svg></body>`, { waitUntil: 'load' });
await c.screenshot({ path: out.replace(/\.(jpe?g|png)$/i, '') + '-check.jpg', type: 'jpeg', quality: 85 });
await browser.close();

console.log(`${out}  ${fs.statSync(out).size / 1000 | 0} KB, ${words.length} pieces of text`);
notes.forEach(n => console.log('  ' + n)); problems.forEach(n => console.log('  ' + n));
console.log(problems.length ? 'FIX THESE' : made ? 'Made the check view. Look at it: nothing was checked for you' : 'CHECK OK for words only. It cannot see drawings that cross, float or cover each other: look at the picture');
process.exit(problems.length ? 1 : 0);
