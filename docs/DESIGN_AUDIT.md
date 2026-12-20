# Design audit (before the revamp)

Screens captured with `SHOTS_DIR=docs/screenshots/before flutter test test/screenshots` (demo seed, 16 Dec 2026, iPhone 17 Pro size, real SF Pro). Some button labels render as black boxes in these captures: the old theme overrode button text styles without a font family, so the test renderer fell back to its box font. On a device those used the system font.

## Global

- **Neutrals are blue-black** (`#0E1014`, `#161920`), which fights the warm ember accent and reads "dev tool", not "food". Light mode was never designed and isn't reachable.
- **Accent overload.** Ember is used for the primary button, the ring, every section icon, every "Why?"/"Done" link, chips, the nav indicator, date pills and empty-state art — typically 6–10 accent elements on one screen. Nothing stands out because everything does.
- **Rainbow of secondary hues.** Violet (rank, quests, TDEE chips), gold (XP, draw, warnings, carbs-ish), blue (carbs, under-fueled, info, "My food"), green (fiber, win, verified). The same hue means different things on different screens (gold = fat *and* draw *and* warning; blue = carbs *and* under-fueled).
- **Boxes inside boxes.** Every section is a bordered card; inside cards there are more filled containers (projection pill row, verified comparison, macro chips). Heavy, busy.
- **Section headers all look the same** (icon + title in a card), so hierarchy is flat: Coach, Quests, Gap fixer, Micros and Activity all shout equally.
- **Numbers aren't the hero.** Remaining kcal is 34 pt in a ring squeezed to one side; macro values are tiny labels; no tabular figures anywhere, so counts jiggle while animating.
- **Mixed icon styles** (Material outlined + filled + emoji 🐉🏆 + emoji achievements).
- **Clipboard banner** sits above the tab bar on every tab permanently, eating ~70 pt and adding another accent.
- **Material 3 look**: tonal nav indicator, M3 chips with check marks, segmented buttons with check marks, Android-style dialogs and snackbars. Doesn't feel native on iPhone.
- **No large titles**, no collapse on scroll; titles are plain 24 pt text in the list.
- **Spacing is ad hoc** (6, 10, 14, 18 appear alongside 8/12/16); side padding 16.
- **Motion**: only implicit tweens (ring 900 ms, bars 600 ms from 0 every rebuild). No logging feedback, no stagger, no Reduce Motion handling. The reveal uses `elasticOut`, which feels floaty.
- **Spinners** for loading content (search, add sheet).

## Onboarding
- Progress bar is fine but the brand moment is weak: a tiny fork-and-plate doodle with violet cutlery, then a dense bullet list.
- Body step stacks five unrelated inputs on one screen; "Birth date" is an outlined button that looks unlike the fields around it.
- Health and reminders share one screen; Health permission is an inline toggle-row, with no visual of what's read and written.
- Ends on a text summary — no "first match starts today" moment.

## Today
- Greeting + rank pill + overflow compete in the header; rank pill is violet, the only violet thing up top.
- Ring sits left with macros crammed right; four macro bars with tiny 11 pt labels; target band arc is a faint green line nobody understands.
- Over-target draws red over the ring (alarming).
- Paste / Quick add / Weigh-in row is a mixed bag: one huge pill + two small squares.
- Coach card shows three violet chips (TDEE, check-in, steps) — engine internals as decoration.
- Quests list is long (5 rows with 2-line descriptions) and pushed above meals.
- Gap fixer is a separate card from Micros though they're about the same thing.
- Micro strip uses tiny circular progress indicators coloured ember at varying opacity — reads like loading spinners.
- Meals are four separate cards; empty meals take a full card each ("Nothing yet").
- Close day is a full-width ember button at the very end, a second primary action.

## Log / search
- Date strip and meal chips take ~130 pt before the search field; the search field isn't pinned.
- Four outlined action buttons (Paste, Quick add, Create food, New recipe) all in accent.
- Recents as a wall of chips; frequent rows show a big green "USDA" pill on every row (badge noise).
- No feedback after adding except a snackbar.
- Add sheet: portion chips, stepper, five coloured macro pills, four meal chips and a button — dense, five colours.

## Capture review
- Title "Review 3 items" with no totals or warning count at the top.
- Each item card is a form (Name / Grams fields) with chips, confidence badge, assumptions, comparison table and controls; warnings sit at the bottom of the card in small gold text.
- "Use verified values" is a bare switch beside a cramped AI/Verified table.
- Save bar shows totals but its button label renders as boxes in tests (font fallback).

## Match reveal / rank-up
- Reveal overlays a translucent black on Today, so the list shows through behind the result — muddy.
- "UNDER-FUELED" in 56 pt heavy blue caps wraps onto two lines.
- Component bars all in the result colour; chips in four colours.
- Rank-up is an M3 dialog over the game screen with a grey hexagon "H / I" — no glow, no burst.

## Progress
- Weight chart: area gradient fill under the trend line, grey dots, no goal band.
- Energy chart: 28 saturated ember bars + green step line + violet dashed line — loud.
- Heatmap uses red/gold/green traffic-light colours; red cells read as failure for "unknown/low".
- Range selector is an M3 segmented button with tiny 11 pt labels.

## Game
- Rank card uses a violet→ember gradient background (gradients outside badges).
- Rank badge is a flat grey hexagon with a letter — generic.
- Three stat cards with three icon colours; season W/D/L as coloured numbers only.
- Boss uses an emoji dragon and a red HP bar.
- Codex: gold-bordered tiles all look identical; locked/bronze/silver/gold hard to tell apart.
- Achievements use emoji.

## Settings
- Grouped cards OK, but icons are mixed Material outlines with no consistent tint; Delete is red text in the list.
- Health screen: four switches, three greyed, plus a big sparkle illustration that pushes nothing.

## Food detail / recipe composer / custom food
- Food detail repeats the name twice (app bar and body); nutrient table is a flat list with ember category headers, no % of target.
- Composer has no live totals header; "Save" is a text link in the app bar.

## Empty states
- Same plate doodle everywhere; copy is two to three lines; actions often missing (empty Today has no single obvious first step).
- Empty Game shows "0 / 0 / 0/2" stat cards — looks broken rather than inviting.

## Touch targets / overflow
- Day pills 48×58 fine; meal overflow `...` and add icons ~40 pt; quest "Done" text buttons small.
- At large text the greeting wraps to 2–3 lines and pushes the ring down; macro labels use FittedBox to shrink rather than reflow.
