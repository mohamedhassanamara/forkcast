# Decisions

Each line is a decision and the reason for it. Items 1–6 cover data, 7–18 the engine and game, 19–29 the app, and 30–34 tooling and tests.

1. **Food DB uses USDA SR Legacy only.** CIQUAL was unreachable from the build environment, and SR Legacy has the widest micronutrient coverage. Sriracha stands in for harissa.
2. **Food DB is built offline** by `tool/build_food_db.py` into `assets/db/foods.json` and seeded on first launch. The app ships with no network dependency, and the build can be reproduced.
3. **Atwater check accepts either carb convention** (total carbs, or carbs minus fiber) within tolerance. USDA uses food-specific factors, so 8 of 369 foods (mushrooms, capers, lemon, …) are allowed exceptions.
4. **Unknown ≠ 0.** Nutrient maps keep `null`, totals track completeness, and the UI shows "unknown" or "—". A missing micro must never look like a deficiency or a pass.
5. **Water is written to Health only for drinks under 5 kcal.** This avoids counting food moisture as hydration.
6. **HealthKit nutrition is written as one sample per nutrient** (UUIDs stored as `TYPE:uuid`), not as a food correlation. The `health` plugin has no correlation writes, and per-sample UUIDs make edits and deletes exact.
7. **Health reads use windows that overlap by 1 day**, de-duplicated by UUID and source, instead of anchored queries. The plugin does not expose anchors, and the overlap catches late-arriving samples.
8. **Extra drift state `driftingFast`.** Losing faster than planned (and above the 1%/week cap) gets its own advice: eat more.
9. **A plateau needs both a flat 28-day slope (< 0.1 kg/week) and good adherence** (≥ 80% complete days and ≥ 80% in band). Otherwise the state is `adherenceProblem`, so we never cut calories for someone who isn't logging.
10. **Weekly calorie adjustment is ±125 kcal per check-in, capped at ±300 from the formula target**, and never below the floor. Changes stay slow and safe.
11. **Nutrient score uses completeness weighting of 0.5 + 0.5c.** A day logged with incomplete micros cannot score full nutrient points from a few known values.
12. **Post-meal walk quests are offered only after the 2 largest meals.** This keeps quests achievable and reminders sparse.
13. **Game state is rebuilt by a deterministic replay** of day results and events, not stored as mutable counters. It cannot drift, is easy to test, and rule changes apply retroactively.
14. **Ranks never demote below a division floor, and division cost rises** (100 + 25 × division). The first demo pass reached Titan in 60 days; the curve now puts 60 good days at around Hunter, so the top ranks take months.
15. **Shields: at most 2, earned every 7 logging days, and they protect logging streaks only.** A rest day pauses streaks without using a shield.
16. **Rest days are capped at 3 per month** and excluded from scoring. The spec's guardrail stops abuse.
17. **Seasons last 4 weeks (28 days) from the profile's start date.** They are short enough to reset motivation.
18. **Quests are evaluated only up to the day being refreshed.** A replay of past days (the demo seeder while the app is open) had been marking today's quests as missed.
19. **Notification IDs are `yyMMdd` × 100 plus a slot code**, re-planned idempotently. Stable IDs make re-syncs replace reminders instead of duplicating them.
20. **No app badge.** The spec prefers gentle, non-nagging reminders.
21. **The clipboard banner uses `Clipboard.hasStrings()`** and reads content only when the user taps Paste. This avoids the iOS paste-permission prompt on every foreground.
22. **Manual paste fallback.** If the clipboard is empty or unreadable (paste access denied), a sheet lets the user paste through the system edit menu, which needs no permission.
23. ~~**v1 is dark-only.**~~ *Superseded by #36.* "Dark mode first" from the spec; a light theme exists in code but is not exposed until it has been designed.
24. ~~**Accent colour is ember `#FF7A45` with violet `#9B8CFF` for rank and game accents.**~~ *Superseded by #37.* The spec asks for a non-mint accent.
25. **Portrait only on iPhone.** Charts and the ring are designed for portrait; landscape adds little for a tracker.
26. **Tap outside a field dismisses the keyboard** (global `GestureDetector`). iOS number pads have no Done key.
27. **The onboarding target preview uses BMR × activity factor** and the same `TargetEngine` as the app, so the first number matches what Today shows.
28. **Riverpod reactivity comes from bumping a `dataVersionProvider` counter** after writes, rather than many fine-grained streams. It is simple and predictable, and a full engine refresh is cheap enough to run on every change.
29. **The Developer screen is debug-only** (`kDebugMode`). It holds the demo seeder, a sample capture for QA, scheduled notifications and the Health outbox.
30. **The demo plateau is simulated by expenditure adapting to intake** (from day 22). A realistic plateau with good adherence is what the drift detector must call a plateau.
31. **The `async_return_with_no_await` lint is disabled.** It conflicts with Drift and Riverpod idioms and adds noise without catching bugs.
32. **Widget tests use bounded pumps and close the DB while pumping.** `pumpAndSettle` can spin on cursor and focus frames, and Drift's lock is released inside the fake-async zone.
33. **iOS minimum is 15.0.** This is required by the `health` and notification plugins.
34. **Material is imported from `package:material_ui`.** `flutter/material.dart` is deprecated in Flutter 3.50.
35. **Custom foods can be filled from JSON (`forkcast.food.v1`).** A copyable template (the same nutrient keys as the capture prompt) can be filled by hand or by an AI from a label photo; it fills the form for review rather than saving directly, and a pasted food replaces every field, so values it leaves out stay unknown.

## Design revamp (branch `design-revamp`)

36. **Light and dark themes both ship; the app follows the system by default.** Settings → Appearance overrides to Light or Dark. The choice is stored in `ui_prefs.json` in the app support folder, not in the database, so the Drift schema is untouched and the theme is known before the database opens.
37. **One accent: Ember.** Violet is gone. Gradients appear only on rank badges, the app icon and celebrations. Rank tiers use their own two-stop gradients (Sprout green, Forager bronze, Hunter silver, Chef gold, Alchemist violet, Titan ember).
38. **Ember token changes for WCAG AA** (checked by `test/design/contrast_test.dart`):
    - Dark `textTertiary` `#6E6760` → `#867D75` (4.5:1 on `bg` and `surface1`).
    - Light `textTertiary` `#9A9189` → `#7A7169`.
    - Light `accent` `#E85D25` → `#C84815`, so white button labels reach 4.5:1. The dark accent is unchanged.
    - Dark primary buttons use a near-black label (`onAccent` `#1A0F0A`); white on `#FF7A45` is only 2.6:1.
    - Light hues darkened to reach at least 3:1 as bars and chips and 4.5:1 as text where used as text: `protein` `#2F6FE0` → `#2C6DE0`, `carbs` `#C99112` → `#956B0D`, `fiber`/`verified` `#23945A` → `#1F824F`, `win` `#1E9E61` → `#198250`, `draw` `#7D756D` → `#79716A`, `loss` `#D64545` → `#D33838`, `warning` `#B87700` → `#9E6700`.
39. **Minerals use a cool hue ramp, vitamins a warm one,** both generated from tokens (`ForkcastColors.mineral(i, n)` and `vitamin(i, n)`), never hand-picked per screen.
40. **Body text uses the platform's SF Pro through the `CupertinoSystemText` family alias.** No font is bundled. The type scale sets this family explicitly so iOS resolves it to the system font; the screenshot harness loads the macOS SF file under the same alias.
41. **Icons are Phosphor, bundled as three icon fonts** (Regular, Fill, Bold; MIT licence in `assets/fonts/`). The `phosphor_flutter` package doesn't compile on Flutter 3.50 (`IconData` is now final), so `FcIcons` declares `IconData` constants against the bundled fonts.
42. **`cupertino_ui` is a dependency** for `CupertinoPageTransitionsBuilder` (native push and swipe-back), since `material_ui` no longer re-exports it.
43. **No raw styling in `lib/features/`.** `test/design/no_raw_styling_test.dart` fails on `Color(0x…)`, `Colors.*` (except `transparent`), `Icons.*`, numeric `EdgeInsets`, `fontSize:` literals, numeric radii and `Duration(…)` literals. Everything comes from `lib/core/design/`.
44. **Large titles are a custom sliver header** (`LargeTitlePage`), not `CupertinoSliverNavigationBar`. It keeps the 34 pt title, collapses to a centred 17 pt title with a hairline, and at large text sizes wraps the big title up to three lines instead of truncating it.
45. **The clipboard "Copied a capture?" banner is hidden on Today and Settings.** Today has a permanent Paste capture button, and in Settings the banner covered the list. It shows on Log, Progress and Game.
46. **Today's week strip doesn't select a day in place.** Tapping a past day opens Log for that day. Today has one meaning: the day in play. Quick add moved into Today's ⋯ menu next to Rest day and Reopen.
47. **Quest card states "upcoming" and "verifying" are derived in the UI** from the quest's window and the clock (before the window: upcoming; after an auto-step window: verifying). The engine is unchanged. Timed quest titles already contain their window, so the card doesn't repeat it.
48. **The match reveal is a full-screen route with its own timeline,** not a dialog: emblem flip, score count-up, component bars, XP bar, then rank and streak tags. Confetti plays only for a Win. A Loss gets a calm "Onwards" button and no red flash.
49. **Hero transitions:** the rank badge flies from the rank-up celebration into Game. Today → Game is a tab switch, not a route push, so there is no Hero there. Food → detail has no Hero, because one food can appear in several Log lists at once, which would duplicate the tag.
50. **The app icon is a fork whose four tines step up like a rising trend.** The SVG source is generated by `tool/icon_glyph.py` and rendered by `tool/render_icons.py` (cairosvg). The iOS app icon is a single 1024 image per appearance (any, dark, tinted) in the asset catalog, and Xcode derives every size. `flutter_launcher_icons` isn't needed. Rejected concepts are in `docs/icon/explorations/`.
51. **The launch screen is Ember `#EC5F30` with the cream glyph at 120 pt.** Flutter's first frame draws the same mark on the same colour (`LaunchGlyph`), so the hand-off doesn't flash.
52. **Large-text widget tests and goldens use the macOS system font** and are skipped where it is missing. The test font's square glyphs are far wider than SF Pro, so they would report false overflows. On a non-Mac CI runner these tests skip, and every other test still runs.
53. **The screenshot harness (`test/screenshots/`) renders the real app** with demo data at iPhone 17 Pro size and safe-area insets, in dark, light and 1.8× text. It runs only when `SHOTS_DIR` is set.
54. **Close-day reads its service before awaiting.** The Close-day button that owns the `ref` is replaced as soon as the day closes, so marking the reveal as seen afterwards used an unmounted ref (an existing bug, fixed in UI code only).
55. **Two motion helpers, no motion packages in screens.** Durations, curves and springs come from `Motion`; haptics come from `Haptics`. Every animation checks `Motion.reduced(context)` (Reduce Motion) and either jumps to the end state or cross-fades. The shipped motion uses only implicit and explicit Flutter animations, so no motion package (flutter_animate, Lottie, Rive) is a dependency.

