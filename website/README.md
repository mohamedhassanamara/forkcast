# Forkcast website

The landing site for Forkcast: a static [Astro](https://astro.build) site with plain CSS, deployed to GitHub Pages by
`.github/workflows/website.yml`. It is independent of the Flutter app: nothing here is read by `flutter analyze` or
`flutter test`, and the app build does not need Node.

```text
website/
  astro.config.mjs        SITE_URL / BASE_PATH (see "Custom domain")
  lighthouserc.json       Lighthouse CI thresholds (mobile)
  scripts/check-base.mjs  fails if built HTML has root-absolute URLs outside the base path
  src/config.ts           site name, tagline, CTA links (edit me)
  src/styles/tokens.css   GENERATED from lib/core/design/*.dart; do not edit
  src/styles/global.css   site styles (tokens only for colour, radius, spacing, type)
  src/assets/screenshots/{light,dark}/<name>.png   real app screenshots
  src/pages/              index, privacy, og.png, favicons, robots.txt
```

## Run locally

Needs Node 22.23+ (LTS).

```bash
cd website
npm install
npm run dev        # http://localhost:4321/forkcast/
npm run build      # → dist/, then the base-path check
npm run preview    # serves dist/ at http://localhost:4321/forkcast/
npm run check      # tokens + astro check + tsc --noEmit
npm run lhci       # builds dist-lhci/ with BASE_PATH=/ and runs Lighthouse CI (set CHROME_PATH if Chrome is not found)
```

## Design tokens

`npm run tokens` runs `node ../tool/export_tokens.mjs`, which parses `lib/core/design/colors.dart`, `spacing.dart` and
`typography.dart` and writes `src/styles/tokens.css` (light values in `:root`, dark values under
`prefers-color-scheme: dark`). It exits non-zero if a token is missing or if a text/background pair the site uses falls
below WCAG AA (4.5:1). It runs automatically before `dev`, `build` and `check`. Commit the regenerated `tokens.css`;
CI fails if the committed file is stale.

## Screenshots

The site uses exactly these names, in `src/assets/screenshots/light/` and `src/assets/screenshots/dark/`:

`today, capture_review, food_search, recipe_composer, progress, micros_heatmap, game, boss, match_result, tour_spotlight`

Regenerate them from the real app (boots an iPhone simulator, runs `integration_test/screenshots_test.dart` and writes the
PNGs into those folders):

```bash
tool/capture_screenshots.sh
```

Astro turns them into responsive AVIF/WebP at build time. Each `<picture>` switches between the light and dark set with
`prefers-color-scheme`. Alt text lives in `src/lib/screens.ts`; update it if a screen changes.

## Deploy

Pushing to `main` with changes under `website/`, `tool/export_tokens.mjs` or `lib/core/design/` runs the workflow: export
tokens, `npm ci`, `npm run check`, `npm run build`, Lighthouse CI, then deploy to GitHub Pages. Pull requests run the
same build and checks but never deploy. It can also be started by hand (Actions › Website › Run workflow).

### One-time setup (repository owner)

1. GitHub repository **Settings › Pages › Build and deployment › Source: GitHub Actions**.
2. Set the CTA values in `src/config.ts`: `githubUrl` (the real repository URL) and, optionally, `testflightUrl` (a
   `mailto:` address or a form URL). An empty value hides its button.
3. Optional custom domain: add it in Settings › Pages and put a `CNAME` file containing the domain in `website/public/`.
   The workflow reads the site origin and base path from the Pages settings, so no code change is needed. For local
   builds use `SITE_URL=https://your.domain BASE_PATH=/ npm run build`.

## Notes

- No third-party requests, fonts, analytics or cookies. The system font stack is used.
- Animations use CSS scroll-driven animations where supported, with a small IntersectionObserver fallback
  (`src/scripts/reveal.ts`). With JavaScript off or with Reduce Motion on, every element is shown in its final state.
- `robots.txt` is generated with the sitemap URL. On a project site (`/forkcast/`) crawlers only read the domain's root
  `robots.txt`, so it takes effect with a custom domain; the sitemap is also linked from every page.
