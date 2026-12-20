# Forkcast — build report

## What was built

Forkcast is an iOS-only Flutter app for food, micronutrient and weight tracking, with game mechanics. It is about 14k lines of Dart, excluding generated code.

**Capture.** Any AI assistant can describe a meal as JSON. The user pastes it, and a tolerant parser turns it into reviewable items:
- Grams fields, with missing grams highlighted.
- Confidence, assumptions and issues for each item.
- A diff against the matched verified food.

**Food database.** 369 verified USDA SR Legacy foods with up to 39 nutrients and household portions.
- Fast FTS5 search with filters and source badges.
- Quick add, custom foods, nested recipes and meal templates.

**Nutrients.** Macros and 26 vitamins and minerals are tracked against sex- and age-specific DRIs. Unknown values stay unknown and are never counted as 0.

**Adaptive engine** (pure Dart, deterministic):
- EMA weight trend.
- Adaptive TDEE over 21 days.
- Safe targets: a calorie floor and rate caps.
- Weekly adjustments.
- A drift detector: plateau, too slow, too fast, adherence problem.
- A day score of Win, Draw or Loss, with a live projection.

**Coaching.** A coach card with "Why?" explanations, a gap fixer that suggests familiar verified foods, and a weekly review.

**Game:**
- XP and levels; ranks Sprout → Titan with divisions.
- Logging and win streaks, with shields.
- 4-week seasons.
- Auto-verified daily quests, including step-verified post-meal walks.
- A Plateau Boss.
- A Nutrient Codex and 26 achievements.
- Guardrails: hide weight, under-fuel note, rest days.

**Apple Health:**
- Two-way sync through an offline-safe outbox. Nutrition and weight are written; weight, body fat, steps, activity, sleep, heart rate and workouts are read.
- UUID de-duplication.
- A status page with Resync 30 days.

**Notifications.** Adaptive reminders that respect quiet hours and back off when ignored. Each has a stable ID, and sync is idempotent.

**Data.** JSON backup export and import, and delete-all.

**Developer screen** (debug only): a 60-day demo seeder with a plateau, a sample capture, the scheduled-notification list, and the Health outbox.

## How to run

```bash
flutter pub get
```

```bash
flutter test
```

```bash
flutter run -d "iPhone 17 Pro"
```

- **Demo data:** Settings › Developer › *Load 60-day demo data* (debug builds).
- **Rebuild the food DB** (optional; downloads USDA SR Legacy into `tool/.cache/`):

```bash
python3 -I tool/build_food_db.py
```

- **Regenerate Drift code** after changing the schema:

```bash
dart run build_runner build -d
```

## Deviations from the spec

See `docs/DECISIONS.md` for all of them. The main ones:
- Foods come from USDA SR Legacy only; CIQUAL was unreachable.
- Health nutrition is written as one sample per nutrient, not as a food correlation, because the plugin has no correlation API.
- Health reads use windows with a 1-day overlap instead of anchored queries.
- v1 is dark-only and portrait-only.
- There is an extra drift state, "drifting fast".
- Rank cost rises with each division.
- There is a manual paste fallback when the clipboard can't be read.

## Known limitations

- **HealthKit needs signing.** HealthKit and notification permissions can only be fully checked on a real device signed with a team that has the HealthKit capability. The entitlement and Info.plist strings are in place, but signing is not configured (blocker: Apple Developer account).
- **Simulator pasteboard.** In the simulator, `Clipboard.getData` returned empty while the iOS paste permission was not granted. The manual paste sheet covers this. A real device shows the standard "Allow Paste" prompt.
- **Food coverage.** The DB covers common whole foods (369). Branded and restaurant items come through AI capture or custom foods; there is no barcode scanner.
- **Missing USDA values.** Some USDA foods lack certain micros (e.g. vitamin D, K, iodine). These show as unknown and reduce completeness.
- **No cloud sync.** Data is on-device only, with JSON backup.
- **No localisation.** UI strings are English only. Number formats follow the device locale.

## Manual verification checklist

1. Fresh install → onboarding: enter body data, activity and goal. The preview target appears, with a safety-floor note if it applies. Tap *Start tracking* and Today appears.
2. Today: the ring, macro bars and Win projection update after logging. *Close day* shows the result reveal (score, components, XP, rank).
3. Log: search "salmon" → USDA results → sheet → change grams → *Add*. The entry appears under the chosen meal. Swipe to delete, then Undo.
4. Paste capture: copy an AI JSON reply and tap *Paste capture*. Review shows the items; missing grams block saving until filled. Save logs them.
5. Clipboard is empty or access denied → the manual paste sheet appears.
6. Create a custom food, per serving, with micros. It appears under *My foods*. An implausible kcal shows the Atwater warning. *Copy template* puts a food JSON on the clipboard; *Paste JSON* fills the form (the manual sheet appears if the clipboard can't be read).
7. Compose a recipe from foods and another recipe. Per-serving nutrition is shown, and it can be logged by servings.
8. Progress: weight chart ranges (7D/30D/90D/All), the energy chart with target and TDEE, the micronutrient heatmap, and the weekly review.
9. Game: rank card, streaks and shields, season record, boss HP, quests, Codex, achievements. A rank-up dialog appears once per new division.
10. Settings › Profile: switch to imperial (kg/lb conversions), hide weight (weights masked everywhere), quiet hours.
11. Settings › Reminders: toggle types. The Developer list shows the planned notifications with stable IDs. Re-plan does not duplicate them.
12. Settings › Apple Health (on device): connect, grant access, *Sync now*. Meals appear in Health › Nutrition with Forkcast as source; editing or deleting a log updates Health. *Resync 30 days* adds no duplicates.
13. Export a backup → Delete all data → Import the backup. Everything is restored.
14. Demo data: Developer › *Load 60-day demo data* → Today shows *Plateau* coaching, the Game shows the Plateau Boss, and Progress shows about 60 days of history.

## Test summary

`flutter analyze` reports no issues (strict lint set). `flutter test` passes 151 tests:

| Suite | Tests | What it covers |
|---|---|---|
| `domain/parser_test` | 30 | 25 capture fixtures (fences, prose, smart quotes, comments, units, ranges, broken JSON) plus edge cases |
| `domain/engine_test` | 55 | Trend, TDEE, targets and floors, drift states, scoring, walk planner, reminder planner, gap fixer, recipe math |
| `domain/game_test` | 10 | XP, ranks, streaks, shields, seasons, boss, Codex, achievements |
| `domain/dri_test` | 5 | DRI lookup by sex and age band |
| `data/repository_test` | 18 | Schema, FTS search, recipes, logs, day statuses, backup round-trip |
| `data/health_sync_test` | 10 | Outbox, UUIDs, de-duplication, retries, resync |
| `data/food_db_test` | 5 | Food DB integrity, Atwater, portions |
| `data/engine_service_test` | 7 | 60-day demo: plateau detected, boss spawns, TDEE ≈ intake, idempotent refresh, weekly review, notification idempotency, quest replay safety |
| `domain/food_json_test` | 6 | Food JSON template round-trip, per serving, aliases and units, kJ, wrappers, errors |
| `widget/flows_test` | 5 | Onboarding happy path; paste → review → save; search → log; close day → result; create food from JSON |

Bugs found during the simulator pass and fixed (each covered by a test or seen on device):
- Search never updated in debug builds: `setState` returned a Future.
- Today's quests were marked missed during the demo replay.
- Layout overflows in the macro row, meal header and capture review.
- Chart axis labels collided.
- Rank pacing was too fast.

## Next improvements (max 10)

1. Barcode scanning (Open Food Facts) for packaged foods, marked as unverified.
2. On-device photo capture through a built-in model, as an alternative to an external AI assistant.
3. iCloud (CloudKit) sync and automatic backups.
4. Home-screen and Lock Screen widgets (ring, quests), plus a Live Activity for walk quests.
5. Light theme and Dynamic Type audit at the largest accessibility sizes.
6. Localisation (de, fr, es) and metric/imperial defaults by locale.
7. More food data: CIQUAL and FoodData Central Foundation foods, with source-level confidence.
8. HealthKit anchored queries through a small native channel, to replace the overlapping windows.
9. Golden tests for key screens, and integration tests on a device farm.
10. Social seasons (opt-in): private leagues with friends, comparing W–D–L only and never weight.
