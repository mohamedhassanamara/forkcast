#!/usr/bin/env node
// Fails if built HTML/CSS contains root-absolute URLs ("/foo") that are not
// prefixed with the base path, which would break on GitHub Pages project sites.
// Usage: node scripts/check-base.mjs [distDir] [basePath]
import { readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

const dist = process.argv[2] ?? 'dist';
const rawBase = process.argv[3] ?? process.env.BASE_PATH ?? '/forkcast/';
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;

function* walk(dir) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) yield* walk(p);
    else if (/\.(html|css)$/.test(name)) yield p;
  }
}

let files = 0;
const problems = [];
// href/src/srcset/content/action attributes and CSS url().
const attr = /\b(href|src|srcset|action|content|poster)\s*=\s*("([^"]*)"|'([^']*)')/gi;
const cssUrl = /url\(\s*['"]?([^'")]+)['"]?\s*\)/gi;

function check(file, value) {
  for (const part of value.split(',')) {
    const u = part.trim().split(/\s+/)[0] ?? '';
    if (!u.startsWith('/') || u.startsWith('//')) continue; // relative, absolute URL or protocol-relative
    if (base !== '/' && !u.startsWith(base)) problems.push(`${relative(dist, file)}: ${u}`);
  }
}

try {
  statSync(dist);
} catch {
  console.error(`check-base: ${dist}/ not found. Run the build first.`);
  process.exit(1);
}

for (const file of walk(dist)) {
  files++;
  const text = readFileSync(file, 'utf8');
  for (const m of text.matchAll(attr)) {
    if (m[1].toLowerCase() === 'content' && !(m[3] ?? m[4] ?? '').startsWith('/')) continue;
    check(file, m[3] ?? m[4] ?? '');
  }
  for (const m of text.matchAll(cssUrl)) check(file, m[1]);
}

if (problems.length) {
  console.error(`check-base: ${problems.length} URL(s) not under base "${base}":`);
  for (const p of [...new Set(problems)]) console.error(`  - ${p}`);
  process.exit(1);
}
console.log(`check-base: OK (${files} files, base "${base}")`);
