# Forkcast: final report

28 December 2026, branch `next-level`. Nothing was pushed or deployed, and no other branch was touched.

**In short:** the app and the website are rebuilt and all automatic checks pass. **It has not run on a real iPhone.** Signing, smoothness, sounds and haptics need you (sections 6 and 7).

**Start point:** `2374bc4` (`fix/website-lighthouse`, the same as `origin/main`), the latest finished work. Local `main` is 18 commits behind it. Nothing else is unmerged.

## 1. Before and after

Each picture: light before, light after, dark before, dark after.

**First launch**

![First launch](after/first_launch.jpg)

**Your plan**

![Your plan](after/your_plan.jpg)

**Today**

![Today](after/today.jpg)

**Log**

![Log](after/log.jpg)

**Portion**

![Portion](after/portion.jpg)

**Capture review**

![Capture review](after/capture.jpg)

**Recipe**

![Recipe](after/recipe.jpg)

**Day result**

![Day result](after/result.jpg)

**Vitamins: heatmap before, Pantry after**

![Vitamins: heatmap before, Pantry after](after/vitamins.jpg)

**Progress**

![Progress](after/progress.jpg)

**Weekly review**

![Weekly review](after/week.jpg)

**Game**

![Game](after/game.jpg)

**Settings**

![Settings](after/settings.jpg)

**The three signature moments**

1. The plate sets itself when you paste: [paste.mp4](after/paste.mp4)
2. The lid lifts when you close the day: [lid.mp4](after/lid.mp4)
3. The medal turns under your thumb: [medal.mp4](after/medal.mp4)

## 2. What changed, and why

- **One idea runs through everything: your day is a plate.** Food lands on it, a ring shows the target, a dome covers the result.
- **New tabs:** Today, Pantry, (+), Progress, Game. Logging is one button away everywhere. Settings moved to Today.
- **Today** went from ten equal sections to a plate, one number and one suggestion. The rest is further down.
- **The Pantry** replaces the wall of orange squares. Each vitamin is a jar; an unknown one shows as unknown.
- **Capture review** shows one line per food and marks only what needs you. A broken reply can be repaired, or you can copy a request to send back.
- **Search** forgives typos and puts what you eat at that hour first.
- **Your target explains itself:** what moved, why, and from how many days.
- **The weekly review** is a short story that ends in a plan.
- **Fig**, the companion, says one short thing at a time and can be turned off. Fig never reacts badly to what you ate.
- **The shop** sells outfits, plate frames and themes for coins. Coins never come from eating less.
- **Extras:** Home and Lock Screen widgets, and a share extension for Gemini's reply.
- **Removed:** the greeting, the name question, duplicate cards, the old icon, and unused components.

Reasons are in [DECISIONS.md](DECISIONS.md), licences in [ASSETS.md](ASSETS.md).

## 3. Scores and taps

My own scores: clarity / beauty / motion / ease. Motion was judged on the simulator only.

| Screen | Before | After |
|---|---|---|
| First launch | 5/4/4/4 | 9/9/9/9 |
| Today | 6/5/6/6 | 9/9/9/9 |
| Log and search | 6/5/4/6 | 9/9/9/9 |
| Capture review | 5/4/5/5 | 9/9/9/9 |
| Broken capture | 5/4/3/3 | 9/8/8/9 |
| Recipes and foods | 6/4/3/5 | 9/9/8/9 |
| Closing the day | 7/5/6/7 | 9/9/9/9 |
| Progress | 6/5/5/6 | 9/8/8/9 |
| Weekly review | 6/4/3/6 | 9/9/9/9 |
| Game | 5/4/5/6 | 9/9/9/9 |
| Settings, Health, reminders | 7/5/4/7 | 9/8/8/9 |
| Tour | 7/6/6/7 | 9/8/8/9 |

**Why some stay at 8:**
- **Progress, Settings:** clear and calm, but conventional. Decorating a chart or a settings list would make it harder to read.
- **Broken capture:** a repair screen. It is quick and plain on purpose.
- **Recipes:** ingredients land on the plate, but editing a long list is still a form.
- **Tour:** it explains the new screens well, but it is still speech bubbles over an app.

| Way to log | Taps before | Taps now |
|---|---|---|
| Your usual meal | not possible | 1 |
| Food that fills a low vitamin | 1 | 1 |
| Paste from Gemini | 2, plus an iOS question | 2 |
| Saved meal | 2 | 2 |
| Recent food | 3 | 2 |
| Search | 3 | 3 |
| Quick calories | 3 | 3 |

**Weakest part today:** getting a photo of a meal into the app. It still means leaving for Gemini, copying the reply and coming back. That follows from "no AI calls from the app"; the share sheet only shortens it.

## 4. Bugs found and fixed

**Changes that affect numbers**

| Bug | Before | Now |
|---|---|---|
| Rounding could put the target below your minimum (minimum 1,784) | 1,780 kcal | 1,790 kcal |
| A target sitting on the minimum rounds up to the next 10 (minimum 2,050.6) | 2,051 kcal | 2,060 kcal |
| Calories estimated when a capture leaves them out (9 g protein, 20 g carbs, 8 g fiber, 0.4 g fat) | ignored how the fiber was counted | 104 kcal |
| Days before you joined, or before your first meal, were scored | losses | not scored |
| An empty day was forecast | "projected Win" at 0 kcal | "too early to call" |
| A meal at 01:00 | breakfast | snack; can count for the evening before |

Logged entries keep their values. Your past results are worked out again with the rules above, so **your rank or win count may change**. I compared old and new code on the 60-day demo history: one day differs, 29 November. The demo meals follow the target, so that day went from 2,034 kcal (under the 2,051 minimum) to 2,056 (over it), from Under-fueled to Win.

**Your data**
- A damaged backup file could wipe everything on import.
- Undoing a delete lost some of the entry's details.
- Editing an entry after changing time zone could move it to another day.
- "Delete all data" left the app's own backups behind.
- A quick tap on the theme could overwrite other preferences.

**Apple Health**
- Meals could be written twice.
- Deleting during a write, or deleting a body-fat entry, left samples behind.
- Imports you removed came back.

**Reminders**
- The close-day reminder never came if your bedtime was after midnight.
- "Every other day" slipped when the clocks changed.
- You could be reminded of a meal you had already logged.

**Food data**
- Correct foods got false fiber and carb warnings.
- 29 foods had the wrong picture (a steak was a cup of tea).

**Screens**
- The day's result was visible before the lid lifted.
- Large text was cut off in several places, some VoiceOver labels were read twice, and a frame was blank when changing tabs.

**Mistakes of mine, caught in the final check**
- One-tap foods for low vitamins had become three taps for most of the day. They are back, with a test.
- The launch screen still showed the old fork on phones that had the old app.

**Upgrade safety:** the database moves to version 2. The app writes a full backup first; if that fails, nothing changes. The upgrade is tested from a version 1 database.

## 5. Website

| Before | After |
|---|---|
| ![before](website/before_1440.jpg) | ![after](website/after_1440.jpg) |

Phone width: [before](website/before_360.jpg), [after](website/after_360.jpg).

| Lighthouse, mobile | Performance | Accessibility | Best practices | SEO | Main content visible |
|---|---|---|---|---|---|
| Home before | 100 | 100 | 100 | 100 | 1.1 s |
| **Home now** | **100** | **100** | **100** | **100** | **0.8 s** |
| Privacy before | 100 | 100 | 100 | 100 | 0.6 s |
| **Privacy now** | **100** | **100** | **100** | **100** | **0.6 s** |

- **New page:** the plate and the lid move as you scroll, with recordings of all three moments. Every picture is new.
- **The GitHub button works.** It used to lead to a page that doesn't exist.
- **Privacy page:** now covers widgets, the share sheet, the paste button and automatic backups.
- **Checked** at 360, 768 and 1440 px, in light and dark, with Reduce Motion, and without JavaScript. All 117 internal addresses work under `/forkcast/`.
- **Workflow:** unchanged. It builds and checks pull requests and deploys only from `main`.

## 6. Not finished or not verified

- **No real iPhone.** Yours was not available. Smoothness, sounds, haptics and the paste button's feel are unchecked there.
- **Signing.** The app builds without signing (27.3 MB). A signed build with the widgets and share extension has not been tried.
- **Apple Health** was tested with a stand-in, not with real Health data.
- **Widgets:** I saw the medium widget on a dark Home Screen. The Lock Screen widgets, the light look and the final small one have not been seen in place.
- **Motion in light mode** was not recorded.
- **Your own data** has not been through the upgrade. That is why step 1 below is a backup.
- **Launch screen:** correct on a new install. After updating over the old app, iOS may show a plain background for a while.
- **Website in Safari and Firefox:** not opened there. I tested the simpler animation for browsers without scroll effects in Chromium.
- **One website link**, to the NIH fact sheets, refuses automated checks. Click it once.

**Last checks:** 776 tests passed, 22 skipped (they only draw pictures), analyzer clean, simulator and unsigned release builds succeed.

## 7. What needs you

**Signing, once.** Open `ios/Runner.xcworkspace` in Xcode. For **Runner**, **ForkcastWidgets** and **ForkcastShare**, open *Signing & Capabilities*, choose your team and check that the App Group `group.com.hassan.forkcast` is ticked. If a free Apple account refuses the App Group, remove the two extensions; the app works without them.

**Website, when you want it live.** Set *GitHub › Settings › Pages › Source* to **GitHub Actions**, then merge to `main`.

**On your iPhone**

1. In the app you have **now**: Settings › Export backup. Save the file outside the app, in Files or iCloud Drive.
2. Write down today's calories, your latest weight and your streak.
3. Install this version over the old one. Don't delete the old app first.
4. Open it. Compare the numbers from step 2.
5. Open three older days and check that their meals are all there.
6. Paste a Gemini reply from Today. iOS should not ask for permission.
7. Log your usual meal with one tap, then undo it.
8. Turn sound on and close the day. Watch the lid; feel and listen.
9. Turn the medal in Game. It should stay smooth.
10. Scroll Today, Pantry and Progress quickly, in light and dark.
11. In Apple Health, check that a new meal appears once, and disappears when you delete it.
12. Add the small and medium widgets, and one on the Lock Screen. Log something and see them change.
13. Share a Gemini reply to Forkcast, then open the app. The meal should be waiting.
14. Turn on the largest text, Reduce Motion and VoiceOver, one at a time, and log a food with each.
15. Export a new backup from this version and keep both files.

If step 4 or 5 is wrong, stop, and keep the file from step 1: it is your way back. The app also keeps its own copy from before the upgrade, but only Xcode can reach it (*Devices and Simulators › Forkcast › Download Container*).
