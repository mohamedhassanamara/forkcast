import type { ImageMetadata } from 'astro';

/**
 * Screenshot names written by `tool/capture_screenshots.sh` into
 * `src/assets/screenshots/{light,dark}/<name>.png`. The site references only
 * these names, so regenerated screenshots drop straight in.
 */
export const SCREEN_NAMES = [
  'today',
  'capture_review',
  'food_search',
  'recipe_composer',
  'progress',
  'micros_heatmap',
  'game',
  'boss',
  'match_result',
  'tour_spotlight',
] as const;

export type ScreenName = (typeof SCREEN_NAMES)[number];

const files = import.meta.glob<{ default: ImageMetadata }>('../assets/screenshots/*/*.png', { eager: true });

export function screen(theme: 'light' | 'dark', name: ScreenName): ImageMetadata {
  const mod = files[`../assets/screenshots/${theme}/${name}.png`];
  if (!mod) throw new Error(`Missing screenshot: src/assets/screenshots/${theme}/${name}.png`);
  return mod.default;
}

/** Alt text: what each screen shows. */
export const SCREEN_ALT: Record<ScreenName, string> = {
  today:
    'Forkcast Today screen: a large calorie ring with calories left, protein, carbs and fat bars, the week strip and buttons to paste a capture or add food.',
  capture_review:
    'Capture review screen: the foods parsed from a pasted AI meal capture, each with grams, calories and a confidence note, ready to confirm.',
  food_search: 'Food search: results from the verified USDA food list with calories per portion.',
  recipe_composer: 'Recipe composer: ingredients with gram amounts adding up to per-serving calories and macros.',
  progress: 'Progress screen: weigh-ins with a smoothed trend line and the estimated energy expenditure.',
  micros_heatmap:
    'Micronutrient heatmap on the Progress screen: one row per vitamin or mineral, one cell per day, shaded by share of target.',
  game: 'Game screen: rank badge, level progress, recent match results and today’s quests.',
  boss: 'Plateau Boss card with its HP bar, the reason it appeared, and the walking quests that damage it.',
  match_result: 'Match result: the day is scored as a win, draw or loss, with the points earned.',
  tour_spotlight: 'Guided tour step: a spotlight on one part of the Today screen with a short explanation.',
};
