import type { ImageMetadata } from 'astro';

/** Written by tool/website_assets.sh into src/assets/screenshots/{light,dark}/. Alt text says what each one shows. */
export const SCREENS = {
  photo: 'A photo of an egg, an avocado and a tomato, and under it the three foods Forkcast found, each ticked, with its weight and calories, and a button that says Add 3 foods to lunch.',
  label: 'A new food: the photo of a granola label, tilted, under the words Compare with the label.',
  filled: 'The same food filled in from the label: energy, fat, carbs, fiber and protein per 100 grams, and a Save food button.',
  pantry: 'The Pantry: rows of jars, one per vitamin or mineral, each filled to today’s share of its target, the emptiest first.',
  jar: 'The vitamin D jar, open: 2.7 of 15 micrograms, and foods that fill it, each with a plus button.',
  target: 'What your body uses: 2,074 calories a day, and each change of target with its reason and the days it came from.',
  path: 'The season path: 28 stepping stones with Fig standing on today, the Plateau boss, and a 59-day logging streak.',
  water: 'Water on Today: 1 of 2.7 liters, four of eleven drops filled, the last glass at 12:40, and a button that says Drank a glass.',
} as const;

export type ScreenName = keyof typeof SCREENS;

const files = import.meta.glob<{ default: ImageMetadata }>('../assets/screenshots/*/*.png', { eager: true });

export function screen(theme: 'light' | 'dark', name: ScreenName): ImageMetadata {
  const mod = files[`../assets/screenshots/${theme}/${name}.png`];
  if (!mod) throw new Error(`Missing screenshot: src/assets/screenshots/${theme}/${name}.png`);
  return mod.default;
}

const art = import.meta.glob<{ default: ImageMetadata }>('../assets/art/*.png', { eager: true });

/** A drawing rendered from the app's own painters. */
export function drawing(name: string): ImageMetadata {
  const mod = art[`../assets/art/${name}.png`];
  if (!mod) throw new Error(`Missing drawing: src/assets/art/${name}.png`);
  return mod.default;
}
