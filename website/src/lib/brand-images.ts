import { join } from 'node:path';
import sharp from 'sharp';

/** Built from the project root, by `astro build`. Both images are rendered by the app (tool/website_assets.sh). */
const art = (name: string) => join(process.cwd(), 'src/assets/art', `${name}.png`);
const bytes = (b: Buffer) => new Uint8Array(b).buffer;

/** App icon as a square PNG. `rounded` cuts the corners, for browser tabs. */
export async function iconPng(size: number, rounded = false): Promise<ArrayBuffer> {
  const icon = sharp(art('icon')).resize(size, size).ensureAlpha();
  if (rounded) {
    const mask = `<svg width="${size}" height="${size}"><rect width="${size}" height="${size}" rx="${size * 0.225}"/></svg>`;
    icon.composite([{ input: Buffer.from(mask), blend: 'dest-in' }]);
  }
  return bytes(await icon.png({ compressionLevel: 9 }).toBuffer());
}

/** 1200×630 share card. */
export async function ogPng(): Promise<ArrayBuffer> {
  return bytes(await sharp(art('og')).png({ compressionLevel: 9, palette: true }).toBuffer());
}
