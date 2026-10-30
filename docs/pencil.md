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
| The pen | Scratch back and forth | Rubs out the paint under the scratch: every stroke on the rows it covered, over the time it covered, out to the snap on both sides. Nothing is painted. Three turns within half a second make a scratch |
| The pen | Draw with Erase or Automate picked | Does what that tool does |
| A finger | Tap a stroke | Selects it. Its handles show under any tool |
| A finger | Drag a stroke | Moves it, wherever on it the finger lands |
| A finger | Rest on a stroke for half a second | Opens the stroke's menu, as a right-click does (`docs/stroke-chords.md`) |
| A finger | Drag the ends, the top corners or the level grip of the selected stroke | Trims, fades and levels it, as the Select tool does |
| A finger | Tap the open field | Lets go of the selection and puts the playhead there, when the finger lifts |
| A finger | Drag across the open field, zoomed in | Carries the loop along under it |
| Two fingers | Pinch, or move together | Zooms the loop in and out around the place between them, and carries it along |
| Two fingers | Tap together | Undo |
| Three fingers | Tap together | Redo |
| A finger | Hold a tool cell while the pen works | Lends the pen that tool until the finger lifts. A tap on the cell picks the tool as before |
| The eraser end of a pen that has one | Tap or drag | Erases, as the Erase tool does, whatever tool is picked and whether or not Pencil is lit |

One drag of the pen is one undo step, a scratch included.

## Fingers

These hold on any touch screen, a phone included, whether or not a pen has
been seen.

**Two fingers** that land within a quarter of a second of each other are a
pinch, on the open field or on strokes, with any tool. Whatever the first of
them had begun in that moment is taken back: the stroke it had started to
paint goes, the stroke it had taken hold of goes back where it stood. Further
apart zooms in, nearer zooms out, and the place that was between them stays
between them, so moving both carries the loop along. A second finger that
lands later is no pinch: the first keeps what it is doing. When one of the two
lifts, the other does nothing more until it lifts too, unless a finger comes
back beside it, and then they pinch again.

**Two fingers tapped together undo, and three redo**, as in a drawing app, on
the open field or on strokes, with any tool. A tap is fingers that land
within that quarter of a second, stay within 10 px of where they landed, and
are all gone again within 400 ms of the first landing
(`app/frontend/pages/live/finger-taps.ts`). Two that move are a pinch, two
that stay are a hand at rest, four are nothing, and a finger the system takes
back makes it no tap. A line says what the tap did ("Undo: Paint stroke",
"Nothing to redo") for a couple of seconds: in the top bar, under it on a
phone, and over the hand's bar in focus mode. The steps are the ones Mod+Z
takes (`docs/shortcuts.md`).

**A finger's press waits** when it would change the piece as it lands: the
brush laying a stroke, the brush keeping a proposed stroke, the Automate tool
adding a point. It may be the first of two, so it does nothing until it has
moved 10 px, lifted, or been alone for the quarter of a second. Then it does
what a mouse's press does at once. A tap with the brush therefore lays its
sound when the finger lifts, and the brush sounds only under a finger that
stays down. That is what lets a tap of two fingers leave the history alone:
no stroke laid and taken back again, and nothing lost from redo. A mouse and
a pen do not wait.

**One finger** on the open field, where it would only put the playhead (the
Select tool, or any tool with the pencil on), is heard when it lifts: a tap
puts the playhead there. Zoomed in, a drag carries the loop along instead.
A mouse still puts the playhead where it presses.

**A finger on a stroke** has no hover to show it the handles, and a fingertip
covers what it points at. So it takes hold of handles only on the stroke that
is selected, which shows them, and reaches 8 px further for each than a mouse
does; where two are in reach it takes the nearer. Any other stroke it moves,
wherever it lands on it: tap first, then trim.

**A finger that rests on a stroke** is the right-click a touch screen does
not have: half a second anywhere on a stroke, wherever a finger takes
hold of strokes, and the stroke's menu opens where the finger landed, with
the stroke selected. A finger takes hold of strokes with the Select tool in
hand, and with any tool once a pen has been seen and Pencil is lit. A touch
screen opens in focus mode with the brush in hand, so on a phone Select is
picked first, from the bar under the field. Until then the
stroke stays where it is while the finger strays no further than a tap may
(10 px), so a fingertip that wobbles nudges nothing; past that it is a drag,
measured from where the finger landed, and no long press however long it
then rests. It asks from a handle of the selected stroke as from its body:
on a phone the handles of a short stroke leave little else to rest on. So an
end, a fade or the level is also dragged only once the finger has strayed
those 10 px, and a tap that wobbles on one trims nothing.
The finger is still down when the menu opens, with the menu under
it: lifting it presses nothing there, and the next tap in the menu is the
first press. Some browsers say a long press themselves (an Android phone
does, after the time set in its own settings): where that word comes before
the half second it opens the menu then; where it comes after, the menu
stays. Where a finger does what the tool does (the brush, the eraser,
Automate or Sketch in hand, with no pen seen or Pencil off) it paints, rubs
out or draws as before, and the menu is reached from Chords on the selected
stroke's row. While the piece is performed a press plays, and there is no
menu.

## Palms

With Pencil lit, a touch that lands while the pen is on the screen, or within
350 ms of its lifting, is the palm of the hand holding it: nothing it does is
heard until it lifts. A pen that only hovers keeps no touch out, so the other
hand can select while it waits over the screen. A hand that landed first
and took hold of a stroke lets go of it when the pen comes down, or when the
tablet takes the touch back on seeing the pen: the stroke goes back where it
stood, and the selection to what it was. A hand that had rested on the stroke
long enough to ask for its menu, and is still down when the pen comes down on
the field or the tablet takes the touch back, is the same hand: the menu is
shut again and the selection given back. Once it has lifted it was a finger,
and its menu stays. A touch that has rested its half second while the pen is
at work anywhere on the screen asks for no menu. A finger resting on the open field is
no tap: a tap is under 600 ms and moves under 10 px, and it gives way to
another finger that comes down meanwhile.

A second finger never takes over a stroke the first one holds: landing with
the first it makes a pinch, and the stroke goes back; landing later it is not
heard.

With Pencil lit, touches beside a pen at work are its hand and never a tap:
not while the pen is down, not within 350 ms of its lifting, and not when the
pen comes down between their landing and lifting.

Two touches of a resting hand can land together and look like a pinch. They
hold the view only once they have moved 8 px, and if the pen then comes down
the view goes back to what it was before the pen's stroke begins.

Any pointer the system takes back (`pointercancel`) undoes what it was doing:
a stroke being painted goes, a stroke being dragged goes back, an eraser takes
nothing. A painted stroke that goes this way, or because a second finger made
a pinch of it, leaves no step on the history.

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
(`SCRATCH_*`), how much of the palm iPadOS already keeps from the page,
what Safari sends while the pencil hovers, whether Safari leaves a pinch on
the field to the page (the field asks it to with `touch-action: none`) or
zooms the whole page as well, and whether a quarter of a second is the right
measure of two fingers landing together. For the taps: whether 400 ms and
10 px make a tap easy to do and hard to do by accident, whether a palm laid
down and lifted quickly is ever taken for one, and whether iPadOS keeps a tap
of three fingers for itself (it has gestures of its own for three fingers
where text is edited). For the long press: whether half a second is the right
rest, and what a phone or an iPad does of its own while a finger rests on a
stroke. In headless Chromium, with touches made by the DevTools protocol
(`/mnt/project-files/ambient-live/stroke-chords/check-finger.mjs`), the
browser says no long press itself, and makes a click of the lift on whatever
is under the finger by then, which is why the menu takes no click whose press
did not begin in it: each lift is read for whether it ends a press that began
in the menu, so a second finger at work there does not let the first one's
lift through. An Android phone is expected to say the long press, and
both orders of that word and the half second are in the tests; what Safari on
an iPhone sends has not been seen.
