# Decisions

1. **Base branch.** `next-level` starts from `2374bc4` (`fix/website-lighthouse`, same commit as `origin/main`). It already contains the design revamp, the tour and the website. Local `main` is 18 commits behind it; nothing else is unmerged.
2. **Old notes stay.** `docs/DECISIONS.md` (1–70) is history; this file takes over.
3. **Five places, Settings not one of them.** A Pantry tab is worth more than a Settings tab. Settings opens from Today.
4. **SF Pro Rounded, not a bundled font.** It ships with iOS, follows accessibility sizes and needs no licence.
5. **Art is code.** No image or 3D files: everything recolours with themes and stays sharp.
6. **Coins are replayed, spending is stored.** Coins earned come from the same deterministic replay as XP, so they cannot drift. Only purchases are saved.
7. **Calorie-band quests give no coins.** Coins come from logging, walks, weigh-ins, protein and fibre, so no coin can ever be earned by eating less.

## 8. Data fixes, schema v2 (done before any screen work)
- **Carbohydrate = total, fibre included** (USDA). Imports convert once: when the source says "excluding fiber"/net carbs, when fibre > carbohydrate (impossible for a total), or when only the separate reading explains the stated energy. The energy check accepts fibre at 0–4 kcal/g. The prompt and the food template now state the convention.
- **Schema v2** adds `food_corrections`, `purchases`, `ignored_samples`, `weight_entries.body_fat_uuid`. A full JSON backup is written to `Documents/Backups` first; if that fails, the upgrade stops and nothing changes. Own/AI foods with fibre > carbohydrate get their total; verified foods and log entries are not touched.
- **Safety floor rounding**: rounded *up* to the next 10 when rounding would land below (1,784 → 1,790, was 1,780).
- **Matches start when you join.** Imported Health weigh-ins used to stretch the scored period back 60 days and fill it with losses. Days before joining only count if the user logged or closed them; the joining day only if complete.
- **Projection** says "too early to call" until a third of the day's calories are in, instead of "projected Win" on an empty day.
- **Undo restores the same row** (id, confidence, batch, time), for deletes and edits.
- **00:00–04:00 is a snack**, not breakfast, and can be booked on the evening before (`LogDraft.day`), keeping the real time.
