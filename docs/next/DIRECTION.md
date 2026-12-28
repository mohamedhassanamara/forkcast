# Direction: "The Table"

Forkcast is a place you sit down at. Your day is a plate, your nutrients are jars on a shelf, and closing the day lifts a cloche.

**Feeling.** Warm, calm, appetising, a little playful. A kitchen in the evening, not a dashboard.

## Rules

- **One idea per screen.** Today is the plate. Pantry is the shelf. Progress is the line. Game is the medal. Review is a story.
- **No box by default.** Content sits on the page. A filled "tray" is used only when things belong together or can be pressed.
- **Say it, then show it.** One plain sentence leads each screen; numbers support it.
- **Quiet labels are still readable.** Nothing under 13 pt except tab labels.
- **Colour means food.** Tomato acts, butter is energy, leaf is covered, fig is the companion. Never mint, no glow, no gradients on interface surfaces.

| | Choice | Why |
|---|---|---|
| Type | SF Pro Rounded, heavy, for numbers and titles; SF Pro for reading | Warm, native, respects text size, adds no bytes |
| Dark | Aubergine-brown `#1C1416` with cream ink | Warm, so food colours look like food; near-black looked dead |
| Light | Cream paper `#FFF7EC`, brown ink | A real peer, not an inverted dark mode |
| Depth | Flat layers and one hard offset edge. No blur shadows | Cut-paper look, cheap to draw |
| Shape | Large superellipses, pills, circles | Plates and jars |
| Art | Flat cut-paper shapes drawn in code: a base, one shade, one highlight | Scales, recolours with themes, tiny |
| Motion | Things are *put down*: short drop, small squash, settle. Bars pour | One physical idea everywhere |
| Sound | Wood, ceramic and glass, under one second, synthesised by us | Kitchen, not arcade. Obeys the Silent switch |

## Structure

Tabs: **Today · Pantry · ( + ) · Progress · Game**. The plus is always the same thumb-reach away. Settings opens from Today.

- **Pantry** is new: micronutrients, gaps and the Codex in one place. Each nutrient is a jar. Low jars stand in front, full ones have a lid, unknown ones are dashed with a question mark. The jar's lid is its Codex tier.

## Signature moments

1. **The plate sets itself.** Paste Gemini's reply and each food drops onto the plate while the calories count up.
2. **Lifting the cloche.** Closing the day: the dome rattles, lifts, steam rolls out, the result is on the plate.
3. **The rank medal.** A struck metal medal you turn with your thumb, with light running across the relief.

The medal is a fragment shader over a height map drawn in code. Impeller compiles it ahead of time, so there is no first-use stutter; a 3D engine would add megabytes and a second renderer for one object.

## Companion

**Fig**, a small fig with a leaf for a mood. Drawn in code, breathes, blinks, reacts in one short sentence. Fig is never hungry, sick or sad because of what you ate, and can be muted.

## Not doing

Streak guilt, mystery boxes, food as a reward, red numbers for eating, confetti as the whole celebration.
