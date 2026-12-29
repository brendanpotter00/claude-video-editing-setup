#!/usr/bin/env node
// Do the links and paths in the texts lead somewhere?   node scripts/check-links.mjs [file.md ...]
// Names like looks/my-look are examples and are skipped.
// Checks markdown links with their #headings, and `paths` in backticks. Exit code 1 when something is missing.
import fs from 'fs'; import path from 'path'; import { fileURLToPath } from 'url'; import { execSync } from 'child_process';
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const files = process.argv.length > 2 ? process.argv.slice(2).map(f => path.resolve(f))
  : execSync("git ls-files -co --exclude-standard -- '*.md' ':!patches'", { cwd: ROOT }).toString().trim().split('\n').map(f => path.join(ROOT, f)).filter(f => fs.existsSync(f));
const slug = h => h.replace(/[`*]/g, '').replace(/\[([^\]]*)\]\([^)]*\)/g, '$1').trim().toLowerCase().replace(/[^\p{L}\p{N}\s_-]/gu, '').replace(/\s/g, '-');
const INSIDE = new Set(['src/kit/', 'src/kit/three-canvas.tsx', 'audio/dsp.py', 'src/speed.json']); // stand inside a film's own folder
const LATER = /^(node_modules|models|tools\/voice\/\.venv(-hear)?|projects)(\/|$)/; // made by setup.sh or by you
const waiting = /^(tools\/film\/|scripts\/(new-project|finish|lane|_lib)\.sh)/; // ROUND 2: remove this line and its two uses
let bad = 0, n = 0, later = 0;
for (const f of files) {
  const raw = fs.readFileSync(f, 'utf8'), text = raw.replace(/```[\s\S]*?```/g, m => m.replace(/[^\n]/g, ' ')), dir = path.dirname(f), rel = path.relative(ROOT, f);
  const skill = rel.startsWith('.claude/skills/') ? path.join(ROOT, rel.split('/').slice(0, 3).join('/')) : ROOT;
  const say = (i, what) => { bad++; console.log(`${rel}:${text.slice(0, i).split('\n').length}  ${what}`); };
  for (const m of text.matchAll(/\]\(<?([^)>\s]+)>?\)/g)) {
    if (/^(https?:|mailto:|data:)/.test(m[1])) continue; n++;
    const [p, h] = decodeURIComponent(m[1]).split('#'), to = p ? path.resolve(dir, p) : f;
    if (!fs.existsSync(to)) say(m.index, `link ${m[1]}`);
    else if (h && to.endsWith('.md') && !fs.readFileSync(to, 'utf8').split('\n').some(l => /^#+ /.test(l) && slug(l.replace(/^#+ /, '')) === h)) say(m.index, `heading ${m[1]}`);
  }
  for (const m of text.matchAll(/`([^`\n]+)`/g)) for (const w of m[1].split(/\s+/)) { // a path: has a slash, starts at a top folder or in this skill, no placeholder
    const p = w.replace(/[,;:.]+$/, '').replace(/:\d+$/, '');
    if (!/^[\w@.][\w.@-]*\/[\w./@-]*$/.test(p) || /^\.\.?\/|\.\.\./.test(p) || INSIDE.has(p) || LATER.test(p) || /\/my-/.test(p)) continue;
    const top = p.split('/')[0], own = /\.\w{1,5}$|\/$/.test(p) && [dir, skill].some(d => fs.existsSync(path.join(d, top)));
    if (!own && !['.claude', 'docs', 'tools', 'scripts', 'looks', 'patches'].includes(top)) continue; n++;
    if ([ROOT, dir, skill].some(d => fs.existsSync(path.join(d, p)))) continue;
    if (waiting.test(p)) later++; else say(m.index, `path ${p}`);
  }
}
console.log(`${files.length} files, ${n} links and paths, ${bad} lead nowhere${later ? `, ${later} wait for ROUND 2` : ''}`); process.exit(bad ? 1 : 0);
