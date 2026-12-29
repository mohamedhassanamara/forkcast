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

## 9. App
- **Tabs**: Today · Pantry · (+) · Progress · Game. Logging opens from (+) on every tab.
- **First run asks no name.** It ends with a first logged meal. Reminders are offered after that meal; the tour on the next launch.
- **Matches begin** the day after joining, or on the first own meal if that is later.
- **Apple's paste button** is used on Today, so pasting needs no permission question.
- **American spelling** everywhere. Stand-in foods were renamed in the food database only; logged entries keep their names.
- **A day slightly under the minimum stays "Under-fueled"**, even for someone whose target sits on it. The engine rule is unchanged.
- **The result is hidden until the lid lifts**, on Today too. Celebrations follow it whichever way the reveal is closed.
- **The plate is sized by screen height**, so the summary clears the paste button on small iPhones.
- **Food pictures match whole words** ("steak" no longer finds "tea").
- **Foods that fill the emptiest jars** sit under them on Today, one tap each, as before the redesign.
- **"Delete all data" also deletes the app's own backups** and the widget summary.
- **Icon and launch screen**: Fig on a plate; the launch screen follows light and dark.

## 10. Extras
- Widgets and the share extension read and write one App Group. The share extension cannot open the app (iOS does not allow it), so the meal waits and opens for review next time.
- Widgets never show "Loss": a lost day reads "Day closed".

## 11. Website
- **All pictures come from the app's code** (`tool/website_assets.sh`). The simulator-driven `integration_test` that made the old ones no longer compiled and only took pictures; it and its package are gone.
- **The GitHub button** uses the repository that runs the workflow. It pointed at a placeholder before.
- **Scroll scenes use CSS timelines**, with a play-once fallback. Without JavaScript or with Reduce Motion, everything is simply in place.
- **Videos load only near the screen** and have a pause button.

## 12. Tempo (after the report)
- **Tempo replaces the "From Gemini" tab.** It has its own photo prompt and keeps each dish whole. Its foods are offered for 24 hours after they are saved, then disappear from every list and search.
- **What was logged stays in the diary.** The food's row is hidden, not deleted, so meals and recipes made with it keep working. No schema change.
- **"Keep for good"** on the review moves a food to My foods instead.
- **My foods now also lists foods kept from an AI chat.** They used to be only under "From Gemini".
- **The website says "your favorite AI chat"**; no product is named, in words or in recordings.
- **The app names no AI product either.** Buttons, the tour (English and French), the share sheet and error messages say "AI chat" or "the AI".
- **Today shows eaten and left together**, for calories and each macro, with nothing to tap. The plate is a little smaller so it all still fits above the paste button.
- **My foods always offers "Create food"**, not only when it is empty.
