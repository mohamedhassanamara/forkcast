import sharp from 'sharp';
import iconSvg from '../assets/icon.svg?raw';
import { config } from '../config';

const inner = (svg: string) => svg.replace(/<!--[\s\S]*?-->/g, '').replace(/^[\s\S]*?<svg[^>]*>/, '').replace(/<\/svg>\s*$/, '');

/** App icon as a square PNG (favicon, apple-touch-icon). */
export async function iconPng(size: number): Promise<ArrayBuffer> {
  const buf = await sharp(Buffer.from(iconSvg), { density: Math.max(72, Math.ceil((72 * size) / 1024) * 2) })
    .resize(size, size)
    .png({ compressionLevel: 9 })
    .toBuffer();
  return new Uint8Array(buf).buffer;
}

const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

/** 1200×630 Open Graph card: icon, name and tagline on the dark Ember background. */
export async function ogPng(): Promise<ArrayBuffer> {
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="630" viewBox="0 0 1200 630">
  <defs>
    <radialGradient id="glow" cx="300" cy="315" r="520" gradientUnits="userSpaceOnUse">
      <stop offset="0" stop-color="#FF7A45" stop-opacity="0.28"/>
      <stop offset="1" stop-color="#FF7A45" stop-opacity="0"/>
    </radialGradient>
    <clipPath id="r"><rect x="0" y="0" width="1024" height="1024" rx="230"/></clipPath>
  </defs>
  <rect width="1200" height="630" fill="#0E0D0C"/>
  <rect width="1200" height="630" fill="url(#glow)"/>
  <g transform="translate(120 175) scale(0.273)"><g clip-path="url(#r)">${inner(iconSvg)}</g></g>
  <g font-family="Helvetica Neue, Helvetica, Arial, DejaVu Sans, sans-serif">
    <text x="460" y="290" fill="#F5F2EE" font-size="96" font-weight="700" letter-spacing="-2">${esc(config.siteName)}</text>
    <text x="462" y="370" fill="#FF7A45" font-size="44" font-weight="600">${esc(config.tagline)}</text>
    <text x="462" y="430" fill="#A39C94" font-size="30">Food, micronutrient and weight tracker for iPhone</text>
  </g>
</svg>`;
  const buf = await sharp(Buffer.from(svg)).png({ compressionLevel: 9 }).toBuffer();
  return new Uint8Array(buf).buffer;
}
