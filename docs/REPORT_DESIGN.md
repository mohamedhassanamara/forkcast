# Design revamp report

Branch: `design-revamp`. `flutter analyze` reports no issues, and all 284 tests pass. The 15 skipped tests are the screenshot harness, which runs only with `SHOTS_DIR` set. The app was built and run on the iPhone 17 Pro simulator with demo data.

## 1. Direction and palette

The look is calm, premium "food plus energy": flat surfaces, warm neutrals instead of blue-black, and one accent, **Ember**, used sparingly. A screen shows at most two accent elements, usually the primary action and the active tab. Numbers carry the hierarchy: large, semibold and tabular, so they don't shift as they count. It is built to feel native to iOS:
- collapsing large titles
- grouped lists with inset hairlines
- Cupertino push and swipe-back, and modal sheets with a grabber
- swipe-to-delete
- haptics on key moments
- SF Pro from the platform, with nothing bundled

No mint, no HUD chrome and no neon. Gradients appear only on rank badges, the app icon and celebrations.

Everything visual lives in `lib/core/design/`:

| File | Contents |
|---|---|
| `colors.dart` | `ForkcastColors` ThemeExtension, plus derived helpers (`accentSoft`, `soft`, `over`, mineral and vitamin ramps, heat) and rank-tier gradients |
| `typography.dart` | `FcType` scale: display 40/44, title1 28, title2 22, headline 17, body 17, callout 16, subhead 15, footnote 13, caption 12, mono. Numbers are tabular |
| `spacing.dart` | spacing 4–40, screen padding 20, radii 10/16/24/pill, sizes, a single soft shadow in light mode only |
| `motion.dart` | `Motion` (150/250/400/900 ms, standard and emphasised curves, springs, Reduce Motion) and `Haptics` |
| `icons.dart` | `FcIcons`: Phosphor, bundled as icon fonts |
| `theme.dart` | Material and Cupertino theme built from the tokens |
| `brand.dart` | the Forkcast mark and launch colours |
| `components/` | buttons, rings and bars, meal sections, quest cards, match and rank badges, codex cards, empty states, sheets, pages, toast, skeletons |

`test/design/no_raw_styling_test.dart` fails if a screen uses a raw colour, font size, radius, padding, duration or `Icons.*`.

### Token changes from the spec table (WCAG AA)

`test/design/contrast_test.dart` checks every text token on `bg`, `surface1` and `surface2`, button labels on the accent, and key hues against the bar track.

| Token | Spec | Shipped | Why |
|---|---|---|---|
| dark `textTertiary` | `#6E6760` | `#867D75` | 3.4:1 → 4.5:1 on `bg` |
| light `textTertiary` | `#9A9189` | `#7A7169` | 3.0:1 → 4.5:1 |
| light `accent` | `#E85D25` | `#C84815` | white label 3.4:1 → 4.6:1 |
| dark `onAccent` (new) | white | `#1A0F0A` | white on `#FF7A45` is 2.6:1 |
| light `protein` | `#2F6FE0` | `#2C6DE0` | text contrast |
| light `carbs` | `#C99112` | `#956B0D` | 2.6:1 → 4.5:1 |
| light `fiber` / `verified` | `#23945A` | `#1F824F` | 4.5:1 as text |
| light `win` | `#1E9E61` | `#198250` | 4.5:1 as text |
| light `draw` | `#7D756D` | `#79716A` | 4.5:1 |
| light `loss` | `#D64545` | `#D33838` | 4.5:1 |
| light `warning` | `#B87700` | `#9E6700` | 4.5:1 |

All dark-mode hues, the surfaces, borders and primary/secondary text are exactly as specified. See DECISIONS #36–#55 for every design decision.

## 2. Before and after

Same names in `docs/screenshots/before/` (old UI, dark) and `docs/screenshots/after/`. The after set also has `light_*` and large-text `xl_*` versions. Side-by-side sheets:

- `docs/screenshots/compare/today_log_capture.png`: Today, Log, Capture review
- `docs/screenshots/compare/game_progress_settings.png`: Game, Progress, Settings
- `docs/screenshots/compare/reveal_onboarding_food.png`: Match reveal, Onboarding, Food detail

Simulator captures of the running app are in `docs/screenshots/simulator/`.

The biggest changes:
- **Today:** The day has one hero: remaining kcal in a ring, with three macro bars under it. A week strip and match pill sit above. The Coach is one line with a "Why" sheet, micronutrients are a strip of mini rings, and quests and meal sections follow. A sticky Paste capture / Add food bar sits at the bottom, and Close day ends the page. Before, every element was a card competing for attention, and the primary button rendered as an empty box.
- **Log:** The search and filter header stays pinned, with one wide Paste tile and three quiet tiles. Results show name, source badge, protein and kcal per 100 g.
- **Capture review:** A summary header shows items, warnings and totals. Cards stagger in, warnings sit inline next to the item they concern, AI and Verified values show side by side, and Save morphs into a check.
- **Game:** A vector rank crest per tier and division (no emoji), streak tiles, season record pills, a boss HP bar that shakes on damage, codex medals and achievements.
- **Onboarding:** One question per screen, a Health permission screen of its own, and a closing "Your first match starts today" page with the target counting up.

The old onboarding had six pages, so `dark_01_onboarding_6_summary` has no after file of the same name. The new flow has seven, ending in `7_summary`.

## 3. App icon

**Concept:** a fork whose four tines step up from left to right like a bar chart, or a weight trend turning the right way. It is a flat cream glyph on an Ember gradient, with no text. It reads as food and progress at once and stays legible at 29 px.

- Source: `assets/icon/icon.svg`, `icon_dark.svg` (transparent background, ember glyph), `icon_tinted.svg` (greyscale glyph), `launch_glyph.svg`. All are generated from one definition by `tool/icon_glyph.py`.
- Render: `tool/render_icons.py` uses cairosvg to write the 1024 PNGs, the iOS asset catalog (one image each for any, dark and tinted; Xcode derives the sizes), the launch glyph @1x/2x/3x and `docs/icon/review.png`. The review sheet shows sizes 1024, 180, 120, 87, 60, 40 and 29 on light and dark strips, plus home screens on a light wallpaper and in dark and tinted appearance next to neighbour squares.
- Iterations, kept in `docs/icon/explorations/` with a review sheet each:
  1. `c0_fork_trend_narrow`: three tines, narrow. Too thin at 40 px.
  2. `c1_fork_trend_three_tines`: three tines on a curved bowl. It read as a cactus at small sizes, and its dark and tinted variants lost the handle (a gradient bug).
  3. `c3_fork_trend_tight`: four rising tines. Clearly a fork and a chart, but the tines merged at 29–40 px.
  4. Final: thinner tines with wider gaps. Clean at every size and in all three appearances.
- Rejected alternatives: `a_plate_ember` (a plate ring with a flame) was generic and close to fitness and calorie clichés. `b_plate_tick` (an open ring with a rising tick) looked like a check mark or a stock-trading app. `c2_fork_in_ring` lost the glyph inside the ring at 29 px.
- Launch screen: Ember `#EC5F30` with the cream glyph at 120 pt. Flutter's first frame draws the same mark on the same colour, so the hand-off doesn't flash.

## 4. Motion moments, and how to see them with demo data

Load the data from Settings → Developer → **Load 60-day demo data**. Everything respects Reduce Motion: the animation either jumps to its end state or cross-fades.

| Moment | What happens | How to trigger it |
|---|---|---|
| Ring and macro bars | Sweep from the previous value with the emphasised curve; kcal counts up. Crossing the target pulses the ring with a light haptic. | Log any food from Log and return to Today, or add enough to cross the target. |
| Logging feedback | A toast confirms what was added and where; on Today the new entry slides into its meal section. Deleting an entry offers Undo. | Log → search "chicken" → tap a result → Add. |
| Add and Save morph | The button turns into a check, then the sheet closes. | Add food sheet, Weigh-in sheet, Capture review → Save. |
| Capture review | Cards stagger in by 50 ms each, and Save morphs to a check. | Developer → Review a sample capture, or copy a capture and tap Paste capture. |
| Match reveal | Full screen: the emblem flips and scales on a spring, the score counts up, component bars fill in turn, the XP bar fills, then rank and streak tags appear. Win: confetti and a success haptic. Draw: calm. Loss: gentle, with an "Onwards" button and no red flash. | Today → Close day (at the end of the page). In the harness's demo day it reveals Under-fueled. |
| Rank-up | Badge springs in with a glow and particle burst and a heavy haptic. On dismiss the badge flies (Hero) into the Game screen. | Open Game right after loading demo data. |
| Quest check | The check draws on, "+XP" floats up, success haptic. | Today → Quests → Done on a manual quest. |
| Boss | The HP bar shakes and a light haptic plays when HP drops. | Shown on Game; it shakes when a new value is lower than the last. |
| Navigation | Tabs fade through; pushes use the native Cupertino transition and swipe-back. Large titles collapse into the bar. | Any tab switch, push or scroll. |
| Loading | Skeleton shimmer instead of spinners. | First launch, or cold start with a large database. |

Animated painters (ring, bars, confetti, particles, live dot) sit behind `RepaintBoundary`.

## 5. Deviations, and things that would need logic changes

Not changed, because they would need logic outside the UI. The protected areas are the engine, parser, schema, Health sync and notification scheduling.
- **Projected win alongside the under-fuelling warning.** On Today, the projection can say "On pace for a Win" while the safety-floor note says calorie wins are paused. The projection engine doesn't consider the under-fuelling rule.
- **Empty-profile season record.** A brand-new profile shows "0 W · 0 D · 3 L" for its first days, because the engine counts days before the first log.
- **Coach and projection text use raw numbers** ("1494 kcal") without thousands separators. The engine composes these strings.
- **TDEE "±" band** on Progress is for display only: the engine's confidence is mapped to ±100, ±200 or ±350 kcal. The engine has no interval.
- **Templates log at "now" on the chosen day,** while single foods use the meal's default time.
- **Food group is a raw lowercase string** in the database, so the UI capitalises it.

Design-side deviations, each logged in DECISIONS:
- No Hero from Today to Game (it's a tab switch) and none from food to detail (a duplicate-tag risk). The rank badge Hero runs from the rank-up celebration into Game.
- The clipboard banner is hidden on Today (which has its own Paste button) and Settings.
- The appearance override is stored in `ui_prefs.json`, not the database (schema untouched).
- Phosphor is bundled as fonts, because the package doesn't compile on Flutter 3.50.
- `flutter_launcher_icons` isn't used: a single-size asset catalog with dark and tinted entries does the job.
- Large-text tests and goldens need the macOS system font; elsewhere they skip.

Fixed in UI code along the way:
- An existing unmounted-`ref` bug after Close day.
- Duplicate "Save" buttons on Create food.
- Tappable rows weren't announced as buttons, and icon buttons read their label twice ("Back Back").

## 6. Manual checklist for a real iPhone

- [ ] Light and dark: switch iOS appearance with Settings → Appearance on System, then force Light and Dark. Check Today, Log, the Capture review, the match reveal and Game in each.
- [ ] Dynamic Type: Settings → Accessibility → Larger Text at the largest accessibility size. Today's title wraps, the actions stack, and the macros go one per row. Log, the Capture review and Game don't clip.
- [ ] Reduce Motion: on. Ring and bars jump to value, no confetti or particles, the reveal shows its final state at once, and tabs cross-fade.
- [ ] Home screen icon: light, then Dark and Tinted (long-press the home screen → Edit → Customize). The simulator here kept the light style even in dark mode, so the dark and tinted variants were checked only in the compiled asset catalog, not on screen.
- [ ] Launch screen: cold-launch the app. It shows the Ember background with the glyph, and the hand-off to the app's first frame doesn't flash.
- [ ] Match reveal: after 21:00, Close day. Feel the haptics on device: success on Win, heavy on rank-up, light otherwise. Confetti appears only for a Win.
- [ ] Haptics on target hit: log food until the kcal ring crosses the target.
- [ ] VoiceOver: tab bar, Settings rows (announced as buttons), meal entries (swipe actions include Delete), quest cards.

## 7. Next polish ideas

1. Food → detail shared-element transition, with tags scoped to each list to avoid duplicates.
2. An interactive Today week strip that previews past days in place, as a read-only sheet.
3. Animated rank-tier crests: a subtle sheen sweep on the Game hero badge, off under Reduce Motion.
4. A widget and Live Activity showing remaining kcal and the match state, in the Ember style.
5. Engine-side: let the projection respect the under-fuelling rule, and format numbers in engine strings, so the copy matches the UI.
