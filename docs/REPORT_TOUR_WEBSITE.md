# Report: guided tour + landing website

Branch `tour-and-website`. `flutter analyze` reports no issues and the full suite passes (see Tests). Decisions are numbered 56–70 in [DECISIONS.md](DECISIONS.md), and progress is in [PROGRESS_TOUR_WEBSITE.md](PROGRESS_TOUR_WEBSITE.md).

## A. In-app tour

### Entry points
- **Settings → Help → Take a tour** opens the Tour hub. It shows 7 tours, each with its length, step count, a checkmark when finished and "Resume at step N" if one was interrupted.
- **After onboarding**, a one-time sheet asks "Want a 3-minute tour?" with **Start tour** and **Later**. After Later, a dismissible hint appears once on Today, starting the next day.
- **"?" in the nav bar** of Capture review, Recipe composer, Progress and Game opens the matching tour at that screen's first step (decision 59).

### Tours (52 steps)

| Tour | Steps | Length | Highlights |
|---|---|---|---|
| The essentials | 16 | ~3 min | Ring, macros, micros, match, projection. Then a guided "add 150 g Greek yogurt" (you tap Add food, search, pick, set grams and add; each step waits for you), paste capture, quests and walks, close the day plus the reveal, and where to go next |
| Capture with AI | 9 | ~2 min | Copy the prompt (a no-op in the tour), the 3-step guide, a sample Tunisian lunch (couscous, tabouna bread, olive oil), the Atwater warning, the low-confidence item, "Use verified values?", Save as food, and Save |
| Foods & recipes | 5 | ~1 min | Source filters, cooked weight, ingredients by weight, servings or grams, meal templates |
| Micronutrients | 6 | ~1 min | The strip, unknown ≠ zero, upper limits, gap fixes, the 14-day heatmap, the Codex |
| Weight & smart engine | 6 | ~2 min | Trend vs daily weight, daily jumps, TDEE, when progress stalls, walks before cuts, the weekly check-in |
| The game | 5 | ~1 min | XP and ranks, streaks and shields, the Plateau Boss, achievements, rest or sick days |
| Apple Health & reminders | 5 | ~1 min | Reads and writes, sync status, reminder types, quiet hours and the daily cap, backup |

All copy is in `lib/l10n/app_en.arb`, with a complete French translation in `app_fr.arb`. A unit test enforces the copy rules (titles ≤ 5 words, bodies ≤ 2 sentences) in both languages.

Screenshots of every step, taken on the iPhone 17 Pro simulator in light mode, are in [`docs/screenshots/tour/`](screenshots/tour/), one folder per tour, named `NN_step_id.png`. For example: [the ring](screenshots/tour/essentials/02_ess_ring.png), [the guided add](screenshots/tour/essentials/09_ess_pick.png), [the capture warning](screenshots/tour/capture/04_cap_warn.png), [the Plateau Boss](screenshots/tour/game/03_game_boss.png).

### Engine (`lib/features/tour/`)
- **Steps are declarative:** `TourStep(id, route, target, title, body, illustration, placement, advance: TapNext | TapTarget | WaitFor(event), checkpoint)`.
- **`TourController`** handles next, back, skip, finish and resume to a checkpoint. If a target is missing for 2 s, it falls back to a centred card with Next and logs a debug warning.
- **`TourOverlay`** draws the spotlight: a dimmed screen with a rounded cutout and accent ring. The hole morphs between targets and the card slides with the motion tokens; with Reduce Motion it uses fades only. It scrolls the target into view and follows rotation, keyboard and Dynamic Type changes every frame. Targets taller than 42 % of the screen keep only their top part.
- **Accessibility.** Each step is announced to VoiceOver, the card is its own route scope with a header title, and all controls are buttons with 44 pt hit areas. The card scrolls at large text sizes.
- **Persistence.** `tour_prefs.json` stores completed tours, the resume point, and the offer and hint flags.
- **UI.** `lib/core/design/components/tour.dart` holds the spotlight render object, `TourCard`, `TourProgress` and `TourBanner`, built only from design tokens.

### Sandbox and isolation test
`TourSandbox` creates its own `ProviderContainer`:
- an in-memory Drift database seeded by `DemoSeeder` (60 days, a plateau with an active Boss, and a recipe);
- a fake Health gateway;
- a no-op notification scheduler.

The real app stays mounted but offstage and paused. The persistent banner reads "Tour mode — your data is safe". Finishing, skipping or leaving a tour disposes the sandbox, and the real app is exactly as it was. No engine, parser, schema, Health-sync or notification logic changed.

`test/tour/tour_flow_test.dart` runs the whole Essentials tour, which logs a food and closes a day in the sandbox. It then checks:
- zero table-update events on the real database;
- identical row counts in every table;
- no Health samples written;
- no notifications scheduled.

### Tests

| Area | What it covers |
|---|---|
| Unit (`tour_definitions_test`, `tour_controller_test`) | Every route can be opened; every target is wrapped by a `TourAnchor` somewhere in `lib/`; step ids are unique; help topics point at real steps; resume uses checkpoints; copy rules in EN and FR; EN and FR have the same ARB keys; controller next, back, skip, finish, resume and the fallback. |
| Widget flows (`tour_flow_test`) | Essentials end to end, with tap-target and wait-for steps and the isolation checks. Capture with AI end to end, including a check that the clipboard is never touched. Every other tour runs to the end, and no step loses its target. |
| Entry points (`tour_entry_test`) | Hub rows and checkmarks; offer → Later → hint the next day, shown only once; Start tour opens the sandbox; the "?" on Progress opens the engine tour at the chart. |
| Goldens | `test/design/goldens/tour_spotlight_{light,dark}.png` |

Full run: all tests pass, and 15 large-text and golden tests are skipped on machines without the macOS system font.

### Bugs found and fixed on the way
- On the device, text in the tour card and banner had yellow underlines, because the overlay had no `Material` ancestor. It does now.
- The tour banner was drawn on black in light mode, because its soft tint was translucent. It now sits on the page colour.
- Back and Next were stacked on two lines with a full-width Next. They now share one row, with Next hugging its label.
- The rank-up celebration covered the Game tour. It is now suppressed inside the sandbox.
- A toast from the previous action covered the Paste spotlight. Toasts are now hidden on each step change.
- The website shots were first taken at 13:10, so closing the day showed "Under-fueled", and the Game shots caught the rank-up celebration. The capture now logs a dessert in the evening before closing the day, which gives a Win (90/100), and marks the rank as seen. Today and the tour steps are captured at mid-day.
- Text overflowed in the Progress weight header, the Health status line and the recipe energy header. These were found by the every-tour test and were real at large text sizes too.

## B. Website (`website/`)

- **Stack.** Astro 7, static output, TypeScript and plain CSS with system fonts. There's no client framework; one small script adds IntersectionObserver reveals where CSS scroll timelines aren't supported.
- **Tokens.** `tool/export_tokens.mjs` (Node, no dependencies) reads the Flutter colour, spacing, radius and type tokens and writes `website/src/styles/tokens.css`, light and dark. It fails if a text/background pair the site uses is below 4.5:1. CI fails if the committed `tokens.css` is stale.
- **Screenshots.** They come from the real app on the iPhone 17 Pro simulator (`tool/capture_screenshots.sh` → `integration_test/screenshots_test.dart` → `test_driver/integration_test.dart`). There are 10 screens, each in light and dark, in `website/src/assets/screenshots/{light,dark}/`. They are shown in a CSS phone frame (no Apple artwork) and served as AVIF and WebP by `astro:assets`, switching with the page's colour scheme.
- **Pages.** The landing page has sections 1–9 from the brief. `/privacy` matches the code: no analytics or crash SDKs, everything stays on the device, and Settings has "Delete all data". The SEO meta, OG image, favicons, `robots.txt` and the sitemap are generated at build time.
- **Honesty.** There are no testimonials, user counts or health claims. The footer says Forkcast is not medical advice, and the food-data sources are credited (decisions 67–68).
- **CTA.** `website/src/config.ts` controls the buttons: `githubUrl` gives "View on GitHub", `testflightUrl` an optional TestFlight button, and `contactEmail` an optional contact line. An empty value hides that element.
- **Base path.** `SITE_URL` and `BASE_PATH` are set by environment variables, and in CI from `actions/configure-pages`. `scripts/check-base.mjs` runs after every build and fails on any root-relative link that skips the base.
- **CI.** `.github/workflows/website.yml` runs on pushes to `main` that touch the website, tokens or design files, on pull requests (build only) and on manual dispatch. The build job uses the Node cache, then runs token export, the stale-token check, `npm ci`, `astro check` with `tsc`, the build, Lighthouse CI and the Pages artifact upload. The deploy job runs only on `main`, with `pages: write` and `id-token: write`, under a `pages` concurrency group.

### Lighthouse (mobile, `npm run lhci`)

| Page | Performance | Accessibility | Best Practices | SEO |
|---|---|---|---|---|
| `/` | 100 | 100 | 100 | 100 |
| `/privacy/` | 100 | 100 | 100 | 100 |

On `/` the LCP is 1.1 s, CLS is 0 and TBT is 0 ms. These are from the final build with the real simulator screenshots. CI asserts at least 95 / 100 / 95 / 95.

### Screenshots of the site
`docs/screenshots/website/` has the full page at 360, 768, 1024 and 1440 px, light and dark. It also has three frames of the scroll-driven capture section and the page with JavaScript off.

### Local URL
```bash
cd website && npm install && npm run build && npm run preview
```
Then open http://localhost:4321/forkcast/ (or use `npm run dev`).

## One-time setup (needs you)
1. **GitHub Pages:** in the repository, go to Settings → Pages → Source and choose **GitHub Actions**.
2. **CTA:** set `githubUrl` in `website/src/config.ts` to the real repository URL. The repo has no remote here, so it's a placeholder (`https://github.com/OWNER/forkcast`). `testflightUrl` and `contactEmail` are optional.
3. **Custom domain (optional):** add it under Settings → Pages and add `website/public/CNAME`. The workflow picks up the new origin and base path by itself.
4. Push the branch and open a PR to see the workflow run on GitHub. It has only been run locally so far.

## Manual checklist
- [ ] On a device, take the Essentials tour and add the yogurt yourself. Check that your real Today is unchanged afterwards.
- [ ] Turn on VoiceOver and step through a tour; each card should be announced and every button reachable.
- [ ] Use the largest Dynamic Type size and rotate the phone during a tour; the card should stay on screen.
- [ ] Turn on Reduce Motion: the hole should jump and the cards fade.
- [ ] Choose "Later" on the offer, then change the device date to tomorrow: the hint should show once.
- [ ] Open the site on a phone, in light and dark, and with JavaScript off.

## Deviations
- **The "?" buttons open hub tours at the right step** instead of separate mini-tours, so each topic has one set of copy (decision 59).
- **French covers the tour only.** The rest of the app is still English-only.
- **Formatter churn.** `dart format` reformatted five files in `lib/features/today/` while anchors were added; two of them (`entry_sheets.dart`, `weight_sheet.dart`) have formatting-only changes (decision 66).
- **No status bar in the screenshots.** The status bar is pinned to 9:41 on the simulator, but Flutter's screenshot API captures only the app's view, so the website's phone frame draws the status bar.
- **Lighthouse ran locally with Microsoft Edge,** because Chrome isn't installed on this Mac. CI uses the runner's Chrome.

## Next ideas
1. A "Show me" link in empty states (for example, no weigh-ins yet) that opens the right tour step.
2. Record a short tour video from the integration test for the website hero.
3. Translate the rest of the app now that `gen-l10n` is in place.
4. Run the tour flows in CI on a macOS runner with goldens enabled.
5. A changelog section on the website generated from release tags.
