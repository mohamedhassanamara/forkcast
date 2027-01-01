/**
 * Site-wide settings. An empty string hides the matching button or link.
 */
const repo = process.env.GITHUB_REPOSITORY;

export const config = {
  siteName: 'Forkcast',
  tagline: 'Eat well. See it work.',
  description:
    'Forkcast is a food, vitamin, water and weight tracker for iPhone. Take a photo of your meal or of a nutrition label, search, or paste from your favorite AI chat. See which vitamins run low, and get a target that learns from you.',
  /** Repository link. GitHub Actions fills it in; set GITHUB_REPOSITORY=owner/name to see it locally. */
  githubUrl: repo ? `https://github.com/${repo}` : '',
  /** Optional: a `mailto:` address or a form URL for TestFlight requests. */
  testflightUrl: '',
  /** Optional contact address shown on the privacy page. */
  contactEmail: '',
} as const;

export type SiteConfig = typeof config;
