# Progress — guided tour + landing website

## Part A — In-app tour
- [x] Sandbox (in-memory DB + demo seed, fake Health, no-op notifications, own container)
- [x] Engine: declarative steps, controller, spotlight overlay, anchors, a11y, Reduce Motion
- [x] Content: 7 tours, 52 steps, EN + FR
- [x] Entry points: Settings → Help, post-onboarding offer, Today hint, "?" on 4 screens
- [x] Tests: unit, flows (all 7 tours), isolation, entry points, goldens
- [x] Simulator run: every step captured (docs/screenshots/tour/), two critique-and-fix passes

## Part B — Website
- [x] Astro site, token export, CTA config, privacy page, SEO/OG/favicons/sitemap
- [x] Real screenshots from the simulator (tool/capture_screenshots.sh)
- [x] Workflow (build on PR, deploy on main), Lighthouse 100/100/100/100
- [x] Site screenshots at 360/768/1024/1440, two critique-and-fix passes

## Left for the owner
- [ ] Settings → Pages → Source: GitHub Actions
- [ ] Real `githubUrl` in website/src/config.ts
