import type { ImageMetadata } from 'astro';

/** Written by tool/website_assets.sh into src/assets/screenshots/{light,dark}/. Alt text says what each one shows. */
export const SCREENS = {
  today: 'Today in Forkcast: a plate with egg, toast, avocado and orange, a ring around it, 1,503 calories left, and what is left of protein, carbs and fat.',
  portion: 'Adding roasted chicken breast: a ruler set to 160 grams, 264 calories, and the vitamins that portion adds.',
  pantry: 'The Pantry: rows of jars, one per vitamin or mineral, each filled to today’s share of its target, the emptiest first.',
  jar: 'The vitamin D jar, open: 2.7 of 15 micrograms, and foods that fill it, each with a plus button.',
  review: 'A pasted meal on its plate: chicken and rice, 470 calories, one food marked as worth a look.',
  target: 'What your body uses: 2,074 calories a day, and each change of target with its reason and the days it came from.',
  week: 'The weekly story, first page: A steady week, with the result of each day.',
  path: 'The season path: 28 stepping stones with Fig standing on today, the Plateau boss, and a 59-day logging streak.',
  shop: 'The shop: a bow, scarf, sunglasses, hats and a crown for Fig, priced in coins earned in the app.',
  recipe: 'A chili recipe: ingredients on a plate, 264 calories per serving, each ingredient with its weight.',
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
