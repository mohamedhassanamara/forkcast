#!/usr/bin/env node
// Copies the pictures the site uses from a render folder (tool/website_assets.sh)
// into src/assets, at the sizes the site needs. Usage: place-assets.mjs <folder>
import { mkdirSync, rmSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import sharp from 'sharp';

const from = process.argv[2];
if (!from) throw new Error('Usage: place-assets.mjs <folder with rendered images>');
const assets = join(dirname(fileURLToPath(import.meta.url)), '../src/assets');

/** Site name → render name (without the light_/dark_ prefix). */
const SCREENS = {
  today: '02_today_midday_1',
  portion: '03_log_add_sheet',
  pantry: '03_pantry_1',
  jar: '03_jar',
  review: '04_capture_review_1',
  target: '06_progress_2',
  week: '06_weekly_review_1',
  path: '07_game_2',
  shop: '07_shop_1',
  recipe: '09_recipe_full_1',
};
const ART = {
  ...Object.fromEntries(['egg', 'avocado', 'fish', 'broccoli', 'berries', 'rice', 'drumstick', 'tomato', 'citrus'].map((n) => [`food_${n}`, 240])),
  ...Object.fromEntries(['happy', 'curious', 'sleepy', 'cheer', 'celebrate'].map((n) => [`fig_${n}`, 640])),
  ...Object.fromEntries(['scarf', 'toque', 'shades'].map((n) => [`fig_wears_${n}`, 400])),
  ...Object.fromEntries([0, 1, 2, 3, 4, 5].map((n) => [`medal_${n}`, 400])),
  boss: 640,
  icon: 1024,
  og: 1200,
};

for (const d of ['art', 'screenshots/light', 'screenshots/dark']) {
  rmSync(join(assets, d), { recursive: true, force: true });
  mkdirSync(join(assets, d), { recursive: true });
}
const png = { compressionLevel: 9, palette: true, quality: 95 };
const jobs = [];
for (const [name, file] of Object.entries(SCREENS))
  for (const theme of ['light', 'dark'])
    jobs.push(sharp(join(from, `${theme}_${file}.png`)).resize(804).png(png).toFile(join(assets, 'screenshots', theme, `${name}.png`)));
for (const [name, width] of Object.entries(ART)) jobs.push(sharp(join(from, `${name}.png`)).resize(width).png(png).toFile(join(assets, 'art', `${name}.png`)));
await Promise.all(jobs);
console.log(`place-assets: ${jobs.length} images`);
