/**
 * Site-wide settings. An empty string hides the matching button or link.
 */
export const config = {
  siteName: 'Forkcast',
  tagline: 'Eat well. See it work.',
  description:
    'Forkcast is a food, vitamin, water and weight tracker, coming soon on the App Store and Google Play. Take a photo of your meal or of a nutrition label, search, or paste from your favorite AI chat. See which vitamins run low, and get a target that learns from you.',
  /** Optional: a `mailto:` address or a form URL for TestFlight requests. */
  testflightUrl: '',
  /** Optional contact address shown on the privacy page. */
  contactEmail: '',
} as const;

export type SiteConfig = typeof config;
