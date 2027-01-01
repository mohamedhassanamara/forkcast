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


## Guided tour + landing website (branch `tour-and-website`)

56. **The tour runs in a separate provider container, not as overrides of the real one.** `TourSandbox` builds its own `ProviderContainer` with an in-memory Drift database (seeded by the existing `DemoSeeder`: 60 days, a plateau so the Plateau Boss is live, the "Weeknight veggie chili" recipe), a fake Health store that reports "available", a no-op notification scheduler and developer mode off. A second `MaterialApp` renders it on top. The real app stays mounted but offstage, with tickers off and focus excluded, so ending the tour (finish, skip or Back out) disposes the sandbox and the real app is exactly as it was: same tab, same routes, same scroll. `test/tour/tour_flow_test.dart` checks this: zero table updates on the real database, same row counts in every table, no Health writes and no scheduled notifications.
57. **Tour progress lives in `tour_prefs.json`, not the database,** like the appearance setting (decision 36), so the Drift schema is unchanged. It holds the completed tours, where an interrupted tour stopped, and the offer, Later and hint flags.
58. **Resume goes back to the nearest checkpoint.** Steps that only make sense mid-action (search results, the add sheet, the reveal) aren't checkpoints. Resuming one of those starts at the step that began the action ("Add your first food"), because the sandbox is rebuilt fresh each time.
59. **"?" opens the matching hub tour at that screen's first step** rather than a separate mini-tour. Capture review → Capture with AI (warnings step); Recipe composer → Foods & recipes; Progress → Weight & smart engine; Game → The game. This keeps one set of steps and copy per topic. The "?" is hidden inside the tour.
60. **User-driven steps (tap the target, or wait for an event) let touches through the spotlight hole only.** The rest of the screen is blocked, so the user can't wander off. Events are detected by polling the sandbox database (new log entry, day marked complete, new food) or by the next screen's anchor appearing. If a target isn't on screen within 2 s (`Motion.tourTargetWait`), the card centres with a Next button and logs a debug warning, so a tour can never get stuck.
61. **The sample capture is a Tunisian lunch** (couscous with chicken and vegetables, tabouna bread, olive oil). The couscous's energy doesn't match its macros (an Atwater warning) and the bread has low confidence, so the review screen shows both warnings. "Copy prompt" is a no-op with a toast inside the tour, so it never touches the user's clipboard.
62. **The app now uses `gen-l10n`.** Tour copy is in `lib/l10n/app_en.arb` and `app_fr.arb`, both complete. The rest of the app is still in English, so French tour text appears only on a French device. Copy rules (titles ≤ 5 words, bodies ≤ 2 sentences, both languages) are a unit test.
63. **The tour scrim uses the theme's scrim token at 66 %:** a dark veil in dark mode and a cream veil in light mode. The screen behind stays recognisable, and the accent ring marks the target.
64. **`FcBuildAhead`** makes large-title pages inside the sandbox build 8000 px of off-screen content, so the overlay can find and scroll to a target below the fold. Outside the tour, nothing changes.
65. **No rank-up celebration inside the tour.** The demo history ranks up, and its full-screen celebration would cover the Game tour.
66. **Formatter churn in `lib/features/today/`.** `dart format` reflowed `today_screen.dart`, `coach.dart`, `close_day.dart`, `entry_sheets.dart` and `weight_sheet.dart` while anchors were added. The last two have formatting-only changes. They don't change behaviour, and reverting them was not possible in this run.
67. **Website: "24 vitamins and minerals".** `NutrientCatalog` has 11 minerals and 13 vitamins. The README and `docs/REPORT.md` say 26; the site uses the counted number.
68. **Website: no "free" or "open source" wording, and no testimonials or health claims.** The repo has no licence file. The copy says you can read the code and build it yourself, and the footer says Forkcast isn't medical advice. Only USDA SR Legacy (CC0) and the NIH ODS fact sheets are credited, because CIQUAL was considered but not used.
69. **Website screenshots come from a real iOS simulator** (`tool/capture_screenshots.sh` → `integration_test/screenshots_test.dart`). The app runs on the same in-memory demo data as the tour, at a fixed date and time (16 Dec 2026, 13:10). The status bar is pinned to 9:41, but Flutter's screenshot captures only the app's view, so the website's CSS phone frame draws the status bar.
70. **Website build details.** OG image and favicons are rendered with sharp at build time, so no image binaries are committed. Lighthouse CI runs on a second build served at `/`, because its static server has no base path. The committed `tokens.css` must match `tool/export_tokens.mjs` output, or CI fails.
71. **No Paste button or clipboard banner over the tabs.** There are now several ways to log (photo, label, search, paste, quick calories), so none of them sits above the others: they are side by side under Add food. This replaces 21 and 45. The share sheet, the widget's Paste button and Settings still lead to pasting.
72. **Website pictures of the photo screens use drawn stand-ins.** `test/screenshots/shot_photos.dart` draws a breakfast and a granola label; the foods and words shown are what the real recognizers found in those two pictures.
73. **Android shares everything but five native pieces** (`android/app/src/main/kotlin`): label text (ML Kit's bundled Latin model), sounds, the share sheet and links, reminders and Health Connect. The channels are the same as on iOS. `lib/core/phone.dart` holds the words that differ.
74. **The Android app has no internet permission.** The manifest removes what libraries ask for, so ML Kit can't send its usage statistics and "it never leaves your phone" is enforced by the system. Cloud backup is off for the same reason; moving to a new phone keeps the data.
75. **A food is one record in Health Connect**, not one per nutrient as in HealthKit. The plugin doesn't return its id, so Forkcast gives it one (`NUTRITION:ours:<id>`) to edit or delete it later.
76. **Arabic on Android is read by PaddleOCR's models, in Dart.** ML Kit has no Arabic. Tesseract was tried on the same label photos and returned mostly noise. Two models (find the lines, read them) add 6.5 MB to the Android app and nothing to iOS, which reads Arabic itself. They run only when the first look, in Latin letters, leaves something open. Numbers beside Arabic text are cut out and read twice; if the readings differ, the value is marked. Numbers in Eastern digits (٠١٢) are always marked, because they are still misread too often.
77. **Two sure values or none.** Unless at least two of calories, protein, carbs and fat were read without a doubt, every number on a label is marked for checking. Wrong numbers that look certain are worse than missing ones.
78. **The Android widget is plain RemoteViews and XML**, without Glance: one layout for small sizes, one for wide. It shows the same stored summary as the iPhone widget, and an alarm at midnight empties the plate.
