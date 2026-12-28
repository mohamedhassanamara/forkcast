# Forkcast, seen as a stranger

Two runs on an iPhone 17 Pro simulator (iOS 27.2): empty as a new user, and with 60 days of demo data.
Evidence: [`before/screens/`](before/screens) (96 screens, dark and light), [`before/run_newuser.mp4`](before/run_newuser.mp4), [`before/run_demo.mp4`](before/run_demo.mp4).
Tap counts were read from the code and not timed.

## What the app is really about

**Forkcast turns "what did I eat?" into "what should I do next?"**: it learns what your body really burns, and makes every honestly logged day worth playing.

## The five things that make it feel generated or unfinished

1. **Everything is the same grey rounded box.** Ring, coach, quests, meals, boss and achievements all have one size, one radius and one weight. Nothing leads.
2. **There is no food in a food app.** No plate, no colour from what was eaten, only icons and digits on near-black.
3. **It shows its database.** The micronutrients are a 30-row table, the capture review compares AI and verified values line by line for every item, and coach text prints strings like "+0.02 kg/week vs plan -0.50".
4. **The game is a settings list with medals.** The boss is a font icon with a bar, all ranks are one shield in different colours, the Codex is twenty identical coins, and a rank-up is an icon that scales up.
5. **A new user meets all of it at once.** Seven onboarding steps end in a tour offer, not a meal. Then an empty Today shows micros, coach, five quests, four empty meals, a predicted win and a season record that already has losses.

## Scores before

| Screen | Clarity | Beauty | Motion | Ease | Why |
|---|---|---|---|---|---|
| First launch | 5 | 4 | 4 | 4 | Seven steps, text walls, a Material date picker, "Continue" disabled with no reason, placeholders that look like entered values |
| Today | 6 | 5 | 6 | 6 | Good ring, but ten sections of equal weight in one very long scroll |
| Log / search | 6 | 5 | 4 | 6 | Fast, but "bananna" finds nothing, the clipboard banner covers results, and portions are a bare number field |
| Capture review | 5 | 4 | 5 | 5 | Every item is a full card with two tables, so real problems do not stand out |
| Broken capture | 5 | 4 | 3 | 3 | Names the error but offers no fix and nothing to send back |
| Recipes and foods | 6 | 4 | 3 | 5 | Correct, but it is a form |
| Close day | 7 | 5 | 6 | 7 | Clear, but the moment is an icon in a circle over six bars |
| Progress | 6 | 5 | 5 | 6 | Good trend chart; the heatmap is a wall of orange squares |
| Weekly review | 6 | 4 | 3 | 6 | Four tables. No story, no plan |
| Game | 5 | 4 | 5 | 6 | A list. Boss and Codex have no character |
| Settings, Health, reminders | 7 | 5 | 4 | 7 | Tidy and conventional |
| Tour | 7 | 6 | 6 | 7 | Works well in its sandbox |

## Taps to log food

Counted from Today, app open, typing not counted.

| Way | Taps | Steps |
|---|---|---|
| Search | 3 | Add food, result, Add |
| Paste from Gemini | 2 | Paste capture, Save |
| Recent food | 3 | Log tab, food, Add |
| Saved meal | 2 | Log tab, log icon |
| Quick calories | 3 | Log tab, Quick add, Add |
| Gap suggestion | 1 | chip on Today |

## Cut, merge, hide, reveal later

- **Cut:** AI/verified comparison tables, per-item cards in review, the nutrient chip strip, "projected win" before anything is logged.
- **Merge:** coach + projection + top quest become one "next" line. Micros, gaps and Codex become one place.
- **Hide one level down:** macro grams beyond protein, engine reasoning, activity, full nutrient table.
- **Reveal later:** quests after the first meal; projection after a third of the day's food; season after the first closed day; boss only when there is one; shop with the first coins.
- **Move:** Settings leaves the tab bar.

## Already good, keep

The adaptive engine and its safety rules. The tolerant capture parser. Unknown shown as unknown. The verified food data. The tour's sandbox. Token discipline and the tests that enforce it. Accessibility labels. Numbers that count from their old value.
