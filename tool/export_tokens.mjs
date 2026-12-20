#!/usr/bin/env node
// Exports the Ember design tokens from lib/core/design/*.dart to
// website/src/styles/tokens.css. No dependencies. Fails (exit 1) when a
// required token cannot be found, so the website never drifts silently.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const design = join(root, 'lib/core/design');
const out = join(root, 'website/src/styles/tokens.css');

const errors = [];
const read = (f) => readFileSync(join(design, f), 'utf8');
const kebab = (s) => s.replace(/([a-z0-9])([A-Z])/g, '$1-$2').toLowerCase();

// ---------- colours ----------
const COLOR_KEYS = [
  'bg', 'surface1', 'surface2', 'border', 'textPrimary', 'textSecondary', 'textTertiary',
  'accent', 'onAccent', 'protein', 'carbs', 'fat', 'fiber', 'win', 'draw', 'loss',
  'warning', 'verified', 'ai', 'scrim', 'shadow',
];

function argbToCss(hex) {
  const a = parseInt(hex.slice(0, 2), 16);
  const rgb = hex.slice(2).toLowerCase();
  if (a === 255) return `#${rgb}`;
  const [r, g, b] = [0, 2, 4].map((i) => parseInt(rgb.slice(i, i + 2), 16));
  return `rgb(${r} ${g} ${b} / ${+(a / 255).toFixed(3)})`;
}

function palette(src, name) {
  const m = src.match(new RegExp(`static const ${name} = ForkcastColors\\(([\\s\\S]*?)\\n\\s*\\);`));
  if (!m) { errors.push(`palette "${name}" not found in colors.dart`); return {}; }
  const vals = {};
  for (const [, k, hex] of m[1].matchAll(/(\w+):\s*Color\(0x([0-9A-Fa-f]{8})\)/g)) vals[k] = hex.toUpperCase();
  for (const k of COLOR_KEYS) if (!vals[k]) errors.push(`colour "${name}.${k}" not found`);
  return vals;
}

const colorsSrc = read('colors.dart');
const light = palette(colorsSrc, 'light');
const dark = palette(colorsSrc, 'dark');

const ember = colorsSrc.match(/static const ember = \[Color\(0x([0-9A-Fa-f]{8})\), Color\(0x([0-9A-Fa-f]{8})\)\]/);
if (!ember) errors.push('RankGradients.ember not found');
const tiersBlock = colorsSrc.match(/static const tiers = <List<Color>>\[([\s\S]*?)\];/);
const tiers = tiersBlock ? [...tiersBlock[1].matchAll(/\[Color\(0x([0-9A-Fa-f]{8})\), Color\(0x([0-9A-Fa-f]{8})\)\],\s*\/\/\s*(\w+)/g)] : [];
if (tiers.length !== 6) errors.push(`expected 6 rank tier gradients, found ${tiers.length}`);
const ink = colorsSrc.match(/static const ink = Color\(0x([0-9A-Fa-f]{8})\)/);
const glyph = colorsSrc.match(/static const glyph = Color\(0x([0-9A-Fa-f]{8})\)/);
if (!ink || !glyph) errors.push('RankGradients.ink / glyph not found');

// ---------- spacing & radii ----------
const spacingSrc = read('spacing.dart');
function block(src, cls) {
  const m = src.match(new RegExp(`abstract final class ${cls} \\{([\\s\\S]*?)\\n\\}`));
  if (!m) errors.push(`class ${cls} not found in spacing.dart`);
  return m ? m[1] : '';
}
function doubles(body, keys, cls) {
  const o = {};
  for (const k of keys) {
    const m = body.match(new RegExp(`static const double ${k} = ([0-9.]+);`));
    if (!m) errors.push(`${cls}.${k} not found`); else o[k] = Number(m[1]);
  }
  return o;
}
const space = doubles(block(spacingSrc, 'Space'), ['x1', 'x2', 'x3', 'x4', 'x5', 'x6', 'x8', 'x10'], 'Space');
const radii = doubles(block(spacingSrc, 'Radii'), ['chip', 'card', 'sheet', 'pill'], 'Radii');

// ---------- type scale ----------
const typeSrc = read('typography.dart');
const TYPE_KEYS = ['display', 'displaySmall', 'title1', 'title2', 'headline', 'body', 'callout', 'subhead', 'footnote', 'caption', 'mono', 'overline'];
const type = {};
for (const k of TYPE_KEYS) {
  const m = typeSrc.match(new RegExp(`static const ${k} = TextStyle\\(([^;]*)\\);`));
  if (!m) { errors.push(`FcType.${k} not found`); continue; }
  const size = m[1].match(/fontSize:\s*([0-9.]+)/);
  const height = m[1].match(/height:\s*([0-9.]+)\s*\/\s*([0-9.]+)/);
  const weight = m[1].match(/FontWeight\.w(\d00)/);
  const ls = m[1].match(/letterSpacing:\s*(-?[0-9.]+)/);
  if (!size || !height || !weight) { errors.push(`FcType.${k}: size/height/weight not parsed`); continue; }
  type[k] = { size: +size[1], line: +height[1], weight: +weight[1], tracking: ls ? +ls[1] : 0 };
}

// ---------- contrast (WCAG AA, 4.5:1) ----------
function lum(hex) {
  const c = [2, 4, 6].map((i) => parseInt(hex.slice(i, i + 2), 16) / 255).map((v) => (v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4));
  return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
}
const ratio = (a, b) => { const [x, y] = [lum(a), lum(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };
// Text pairs the website actually uses. surface2 (chips, tracks) only ever
// carries primary/secondary text; tertiary and hue text sit on bg/surface1.
const PAIRS = [
  ...['textPrimary', 'textSecondary'].flatMap((t) => ['bg', 'surface1', 'surface2'].map((s) => [t, s])),
  ...['textTertiary', 'win', 'loss', 'draw', 'verified', 'ai', 'protein', 'carbs', 'fat', 'fiber'].flatMap((t) => ['bg', 'surface1'].map((s) => [t, s])),
];
const report = [];
for (const [name, p] of [['light', light], ['dark', dark]]) {
  if (!p.bg) continue;
  for (const [t, s] of PAIRS) {
    const r = ratio(p[t], p[s]);
    if (r < 4.5) errors.push(`contrast ${name} ${t} on ${s} is ${r.toFixed(2)}:1 (< 4.5)`);
  }
  // Accent is used for text only on bg and surface1 (links, labels).
  for (const s of ['bg', 'surface1']) {
    const r = ratio(p.accent, p[s]);
    report.push(`${name} accent on ${s}: ${r.toFixed(2)}:1`);
    if (r < 4.5) errors.push(`contrast ${name} accent on ${s} is ${r.toFixed(2)}:1 (< 4.5)`);
  }
  const btn = ratio(p.onAccent, p.accent);
  report.push(`${name} onAccent on accent: ${btn.toFixed(2)}:1`);
  if (btn < 4.5) errors.push(`contrast ${name} onAccent on accent is ${btn.toFixed(2)}:1`);
}

if (errors.length) {
  console.error('export_tokens: FAILED\n  - ' + errors.join('\n  - '));
  process.exit(1);
}

// ---------- write ----------
const colorVars = (p) => COLOR_KEYS.map((k) => `  --fc-${kebab(k)}: ${argbToCss(p[k])};`).join('\n');
const px = (n) => (n === 0 ? '0' : `${n / 16}rem`);
const lines = [];
lines.push('/* GENERATED by tool/export_tokens.mjs from lib/core/design/*.dart. Do not edit by hand. */');
lines.push(':root {');
lines.push('  color-scheme: light dark;');
lines.push(colorVars(light));
lines.push(`  --fc-ember-from: ${argbToCss(ember[1])};`);
lines.push(`  --fc-ember-to: ${argbToCss(ember[2])};`);
lines.push(`  --fc-rank-ink: ${argbToCss(ink[1])};`);
lines.push(`  --fc-rank-glyph: ${argbToCss(glyph[1])};`);
for (const [, a, b, n] of tiers) {
  lines.push(`  --fc-rank-${n.toLowerCase()}-from: ${argbToCss(a)};`);
  lines.push(`  --fc-rank-${n.toLowerCase()}-to: ${argbToCss(b)};`);
}
for (const [k, v] of Object.entries(space)) lines.push(`  --fc-space-${k.slice(1)}: ${px(v)};`);
for (const [k, v] of Object.entries(radii)) lines.push(`  --fc-radius-${k}: ${k === 'pill' ? '999px' : px(v)};`);
for (const [k, t] of Object.entries(type)) {
  const n = kebab(k);
  lines.push(`  --fc-type-${n}-size: ${px(t.size)};`);
  lines.push(`  --fc-type-${n}-line: ${+(t.line / t.size).toFixed(4)};`);
  lines.push(`  --fc-type-${n}-weight: ${t.weight};`);
  lines.push(`  --fc-type-${n}-tracking: ${+(t.tracking / t.size).toFixed(4)}em;`);
}
lines.push('}');
lines.push('');
lines.push('@media (prefers-color-scheme: dark) {');
lines.push('  :root {');
lines.push(colorVars(dark).replace(/^/gm, '  '));
lines.push('  }');
lines.push('}');
lines.push('');

mkdirSync(dirname(out), { recursive: true });
writeFileSync(out, lines.join('\n'));
console.log(`export_tokens: wrote ${out.replace(root + '/', '')}`);
for (const r of report) console.log(`  ${r}`);
