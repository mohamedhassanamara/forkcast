# Forkcast — progress

This checklist follows sections 3–13 of the build spec. Every item is done.

## 3. Data model
- [x] Drift schema v1 (26 tables + FTS5 index) with a versioned `MigrationStrategy`. The FTS5 table `food_fts` is kept in sync by triggers.
- [x] Repositories: foods, logs, profile, body (weights, steps, Health daily metrics).
- [x] Day service: close, reopen, reveal, rest days (at most 3 per month), manual quests.
- [x] DAO and repository tests (`test/data/repository_test.dart`).

## 4. AI capture
- [x] Capture schema `forkcast.capture.v1`.
- [x] Tolerant parser that handles fences, prose, smart quotes, trailing commas, comments, units, ranges and partial items.
- [x] 25 parser fixtures (`test/fixtures/captures`).
- [x] Capture prompt and a 3-step guide with a copy button and paste history.
- [x] Clipboard banner (uses `hasStrings`, so no iOS paste prompt) and a manual paste fallback.
- [x] Review screen:
  - Grams fields, with missing grams highlighted.
  - Confidence, assumptions and issues.
  - A diff against the verified match, with a "use verified" option.
  - Slot choice, Log / Save-as-food, and live totals.
- [x] Every paste is stored as a capture batch with its result (saved, discarded or failed).

## 5. Food database
- [x] 369 USDA SR Legacy foods with up to 39 nutrients, plus portions. Built by `tool/build_food_db.py`; sources in `assets/db/SOURCES.md`.
- [x] Search: FTS5 with prefix matching and ranking; filters for All / Verified / My foods / AI / Recipes; source badges.
- [x] Quick add (calories plus optional macros; unknown micros stay unknown).
- [x] Custom foods: per 100 g or per serving, with an Atwater sanity check; fill from a pasted JSON with a copyable template.
- [x] Recipes: nested recipes, servings and cooked weight. Meal templates.
- [x] Food detail: full nutrient list, with "unknown" shown separately from 0.

## 6. Nutrients
- [x] Catalog of 39 nutrients: energy, macros, fiber, sugars, fats, 14 vitamins, 12 minerals, plus water, caffeine and others.
- [x] DRI table (`assets/db/dri.json`) by sex and age band: RDA/AI/UL and targets.
- [x] Completeness-aware totals that never treat unknown as 0.

## 7. Engines (pure Dart, no `DateTime.now()`)
- [x] EMA trend (α 0.1) with a 14-day rate.
- [x] Adaptive TDEE over 21 days at 7,700 kcal/kg, with a confidence label and fallback to Mifflin–St Jeor × activity.
- [x] Targets:
  - Calorie floor of max(BMR × 1.1, 1500 M / 1200 F).
  - Rate caps: loss at most 1%/week, gain at most 0.5%/week.
  - Band of ±7%, or ±10% for maintain.
  - Protein, fat, carbs and fiber.
- [x] Drift detector: plateau, drifting slow/fast, adherence problem, insufficient data. Produces advice with reasons.
- [x] Day scoring: calories 30, protein 20, nutrients 15, activity 15, logging 10, weigh-in 10 → Win/Draw/Loss, plus a projection.
- [x] Walk planner: post-meal windows, verified against step samples.
- [x] Reminder planner: adaptive, respects quiet hours, uses stable IDs.

## 8. Coaching
- [x] Coach card with the top advice and a "Why?" explanation.
- [x] Gap fixer: familiar verified foods that close the largest gaps.
- [x] Weekly review: verdict, averages, best and worst days, the coming week's change.

## 9. Gamification
- [x] XP and levels; ranks Sprout → Titan with 3 divisions each. Division cost rises; the floor never demotes.
- [x] Logging and win streaks, shields (at most 2), 4-week seasons with W–D–L.
- [x] Daily quests, verified automatically (steps, logs, weigh-ins) or done manually.
- [x] Plateau Boss: spawns when the plateau is detected; damaged by walks, complete days and trend movement.
- [x] Nutrient Codex (bronze/silver/gold) and 26 achievements.
- [x] Guardrails: hide weight, under-fuel note, rest days (at most 3 per month), no streak loss on rest days.

## 10. Screens
- [x] Onboarding, Today, Log, Capture review, Food detail, Recipe composer, Custom food, Progress, Weekly review, Game.
- [x] Settings: Profile, Reminders, Apple Health, Capture prompt, Export / Import / Delete, About & sources.
- [x] Developer screen (debug builds only): demo seeder, sample capture, scheduled notifications, Health outbox.

## 11. HealthKit
- [x] Two-way sync with an outbox. UUIDs are stored per sample.
- [x] Deduplicates by own source and UUID. Windowed reads overlap by 1 day.
- [x] Status page, Sync now, Resync last 30 days.
- [x] Info.plist usage strings and HealthKit entitlement.

## 12. Notifications
- [x] Idempotent sync: stable IDs per day, slot and type, so stale reminders are cancelled. Actionable categories and deep-link payloads.

## 13. Testing & quality
- [x] 151 tests: 25+ parser fixtures, engine, game, DRI, repository, Health sync and engine-service tests, plus 5 widget flows.
- [x] `flutter analyze`: no issues (strict lints).
- [x] Built and run on the iPhone 17 Pro simulator. The demo seeder covers 60 days including a plateau.
- [x] Screenshots in `docs/screenshots/`.
- [x] Performance and accessibility pass: the demo seed takes about 1.4 s, search is FTS, charts stay bounded, there are semantics labels, and layouts tolerate large text.
