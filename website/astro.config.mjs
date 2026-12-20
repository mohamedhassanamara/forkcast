// @ts-check
import { defineConfig } from 'astro/config';
import sitemap from '@astrojs/sitemap';

// Where the site is served. Defaults to a GitHub Pages project site; set
// SITE_URL (origin only) and BASE_PATH for a custom domain, e.g.
// SITE_URL=https://forkcast.example BASE_PATH=/
const site = process.env.SITE_URL || 'https://OWNER.github.io';
const rawBase = process.env.BASE_PATH ?? '/forkcast/';
const base = rawBase.endsWith('/') ? rawBase : `${rawBase}/`;

export default defineConfig({
  site,
  base,
  output: 'static',
  trailingSlash: 'ignore',
  integrations: [sitemap()],
  build: {
    // One small stylesheet per page: inlining it removes a render-blocking request.
    inlineStylesheets: 'always',
    format: 'directory',
  },
  devToolbar: { enabled: false },
  prefetch: false,
});
