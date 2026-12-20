/**
 * Site-wide settings. Edit the CTA values here; an empty string hides that button.
 */
export const config = {
  siteName: 'Forkcast',
  tagline: 'Eat smarter. Win the day.',
  description:
    'Forkcast is an iOS food, micronutrient and weight tracker. Paste an AI meal capture or search verified USDA foods, track 24 vitamins and minerals, and turn every day into a match.',
  /** Repository link. Primary call to action ("View on GitHub"). Empty → hidden. */
  githubUrl: 'https://github.com/OWNER/forkcast',
  /** Optional: a `mailto:` address or a form URL for TestFlight requests. Empty → hidden. */
  testflightUrl: '',
  /** Optional contact address shown on the privacy page. Empty → hidden. */
  contactEmail: '',
} as const;

export type SiteConfig = typeof config;
