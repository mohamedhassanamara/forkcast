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
23. **v1 is dark-only.** "Dark mode first" from the spec; a light theme exists in code but is not exposed until it has been designed.
24. **Accent colour is ember `#FF7A45` with violet `#9B8CFF` for rank and game accents.** The spec asks for a non-mint accent.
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
