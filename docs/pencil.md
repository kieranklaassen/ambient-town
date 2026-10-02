# Pen and hand on the paint field

On a touch screen with a pen (an iPad with an Apple Pencil, a Surface, a
tablet with a stylus) the pen paints and the hand selects, without a tool
being picked first. Everything here is built on what a browser tells a web
page about a pen; the rules are in `app/frontend/pages/live/pen-input.ts` and
the field's handlers in `timeline.tsx`.

## What the pen and the hand do

Until a pen has touched the screen nothing changes: a finger, like a mouse,
does what the tool that is picked does. That is how a phone paints.

Once a pen has been seen, with the **Pencil** cell lit:

| With | Do | And |
|---|---|---|
| The pen | Drag across the field | Paints the brush, whichever of Select and Paint is picked. Press harder and the stroke plays louder there: the pressure is drawn as the stroke's level line, the same line the Automate tool draws |
| The pen | Tap | Lays the whole sound from that point |
| The pen | Scratch back and forth | Rubs out the paint under the scratch: every stroke on the rows it covered, over the time it covered, out to the beat on both sides. Nothing is painted. Three turns within half a second make a scratch |
| The pen | Draw with Erase or Automate picked | Does what that tool does |
| A finger | Tap a stroke | Selects it. Its handles show under any tool |
| A finger | Drag a stroke, its ends, its top corners, its level grip | Moves, trims, fades and levels it, as the Select tool does |
| A finger | Tap the open field | Lets go of the selection and puts the playhead there, when the finger lifts |
| A finger | Hold a tool cell while the pen works | Lends the pen that tool until the finger lifts. A tap on the cell picks the tool as before |
| The eraser end of a pen that has one | Tap or drag | Erases, as the Erase tool does, whatever tool is picked and whether or not Pencil is lit |

One drag of the pen is one undo step, a scratch included.

## Palms

With Pencil lit, a touch that lands while the pen is on the screen, or within
350 ms of its lifting, is the palm of the hand holding it: nothing it does is
heard until it lifts. A pen that only hovers keeps no touch out, so the other
hand can select while it waits over the screen. A hand that landed first
and took hold of a stroke lets go of it when the pen comes down, or when the
tablet takes the touch back on seeing the pen: the stroke goes back where it
stood, and the selection to what it was. A finger resting on the open field is
no tap: a tap is under 600 ms and moves under 10 px, and it gives way to
another finger that comes down meanwhile.

A second finger never takes over a stroke the first one holds.

Any pointer the system takes back (`pointercancel`) undoes what it was doing:
a stroke being painted goes, a stroke being dragged goes back, an eraser takes
nothing.

## The Pencil cell

**Pencil** shows in the paint toolbar once a pen has touched or hovered over
the screen. Lit, the rules above hold. Unlit, pen and finger both use the tool
that is picked. It is the person's own setting (`ambient-live.pencil` in the
browser), and until they choose it is on where the screen takes fingers and
off where it does not: a pen on a drawing tablet beside a mouse has no hand on
the screen to select with. Agents set it with `set_paint_tool { pencil }` and
read it, with whether a pen has been seen, in `get_state().painting.pencil`.

## What a web page is and is not told

Checked against MDN's browser compatibility data (2026-10-01):

- Safari on iPadOS 13 and later sends pointer events that say `pen`, with
  `pressure`, `tiltX` and `tiltY`. From 18.2 it also has `altitudeAngle`,
  `azimuthAngle` and the coalesced events between frames.
- No browser has an event for an Apple Pencil's double tap or squeeze. They
  reach native apps only.
- The Pointer Events standard has an eraser button (`buttons` 32, `button` 5)
  for pens with an eraser end. No Apple Pencil has one, so turning it around
  tells the iPad nothing. That is why erasing is a scratch.

Not used yet: tilt, the barrel roll of an Apple Pencil Pro (`twist`), hover.

## What has not been checked

Nobody has held a pen to this. It is tested with pen and touch events made by
the DevTools protocol in headless Chromium the size of an iPad
(`/mnt/project-files/ambient-live/pencil/check.mjs`), and in
`app/frontend/test/pencil.test.tsx`. Not known until someone tries an iPad:
how hard an Apple Pencil has to press to reach full level (`PEN_FULL_PRESSURE`
is 0.5 of its range), whether the scratch is too easy or too hard to make
(`SCRATCH_*`), how much of the palm iPadOS already keeps from the page, and
what Safari sends while the pencil hovers.
