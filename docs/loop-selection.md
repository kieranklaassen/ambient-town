# Loop Selection

**Mod+L** with something selected puts the loop around it: the loop brace
goes around the selection, the loop is switched on, and the timeline comes
round on that stretch alone. Nothing is taken off the field. The strokes
outside the brace stay where they are, whole, and are not heard while the loop
is on; a stroke that crosses an end of the brace plays the part of itself that
lies inside.

## Where it is

| | Loops |
|---|---|
| **Mod+L** with a part selected (`docs/select-part.md`) | The part, from its start to its end |
| **Mod+L** with a stroke selected | That stroke |
| **Mod+L** with several strokes selected | From where the first of them starts to where the last of them ends |
| A right-click on a stroke, **Loop this stroke** (or **Loop the part**, **Loop N strokes**) | The same, about what was pressed |
| Find (Mod+K), **Loop the selection, or the loop on or off** | What the key does |
| The agent's `set_loop_brace` | Two seconds it names, or the strokes it names |

Pressed again on the same selection, or with nothing selected, Mod+L is the
loop's switch, as it was before there was a brace to move: it switches the
loop off, and on again. So the key always does something, and never needs a
selection.

A brace is never shorter than a quarter of a second, and never reaches past
the piece. A selection that comes to the whole piece is the whole piece: no
brace.

## The way back

- **Undo** (Mod+Z). The brace and the loop's switch are one step.
- **A double-click on the brace** on the ruler loops the whole piece again.
- Find, **Loop the whole piece**.
- The agent's `set_loop_brace` with `whole: true`.

Each of these is one undo step too.

## What is on the screen

The brace on the ruler is a soft band with a thin line at each end. Around
the whole piece it is as long as the ruler, and its end drags to make the
piece longer or shorter. With a brace around a part, the band is over that
part: lit while the loop is on, unlit while it is off. The whole piece keeps
its two ends, grey, and the last of them still drags. While the loop is on,
the field outside the brace is shaded. A line at the foot of the page says how long
the loop now is, what it is around, and the way back, and goes after a
moment.

## What plays

- **Loop on, with a brace.** The playhead runs from the brace's start to its
  end and comes round. A click on the ruler or the field inside the brace
  puts the playhead there; one outside it puts the playhead at the brace's
  start, and so do Home, a marker outside it, and Stop with the start marker
  outside it. A brace put around a part while the piece plays leaves the
  playhead where it is when that is inside the brace, and takes it to the
  brace's start when it is not. Taking the brace away leaves the playhead
  where it is on the piece.
- **Loop off.** The brace waits, unlit, and the timeline plays through from
  end to end once, every stroke heard.
- **A change of tempo** keeps the brace on its beats: it is saved in beats,
  as strokes are. A piece made shorter than where the brace ends reads it as
  far as the piece goes, and a piece that ends before it starts has none.

The brace is saved with the piece (`meta.brace`, two beats), so it is there
when the piece is opened again.

## What a brace does not touch

- **An export** is the whole piece, every pass as long as the piece, with
  what lies outside the brace in it. So are a merge of strokes and the
  renders the app keeps.
- **A published piece** is heard whole: the public player and the radio take
  no notice of the brace.
- **The strokes.** None is cut, moved or muted. The engine is handed a copy
  of the piece cut at the brace's ends (`pages/live/played-piece.ts`); the
  piece itself is never changed by it. In the copy a stroke plays the part
  of its sound it played there: one that repeats its sound goes on from
  where the brace's start fell in its repeat and comes round to the same
  top, however near its own start that is.

## What counts from the brace's start

While a brace plays, the engine's loop is the brace: as long as the brace,
starting at the brace's start. The page turns its seconds into the piece's
where it draws or writes on the field (`audio/loop-brace.ts`), so the
playhead, a recorded take, what Keep lays down and the record modes land
where they sounded on the timeline. A few things count from the start of the
loop that plays, and so from the brace's start:

- The metronome, the chords' loop, and the grids Sing and the prompt show:
  their first beat is the brace's start. With a brace that starts on a bar
  line that is the ruler's bar; with one that does not, the click's accent
  is off the ruler's bars.
- An Ableton Link session: the loop's first beat is the brace's start.
- **A pass** is once round the brace. Strokes left to chance are drawn on
  those passes.
- **Repeats** (`docs/loops-in-time.md`) waits: every sound comes round with
  the brace, the choice is locked and kept for the whole piece.
- **Age** waits: nothing ages while a brace plays.
- **Keep** starts listening afresh when the loop becomes another stretch of
  the piece, unless a section is held.

## The agent

`set_loop_brace` puts the brace by two seconds (`fromSec`, `toSec`) or around
strokes by id (`strokeIds`), and switches the loop on; with `whole: true` it
takes the brace off, back around the whole piece, and leaves the loop's
switch as it is. Its answer has the transport as it now is, how many strokes
lie outside the brace, and a hint that says the way back.
`get_state` and every transport tool name the brace as
`transport.loopBrace` (`fromSec`, `toSec`, `lengthSec`, or `null` for the
whole piece). `set_loop` is the switch alone. `seek` to a time outside the
brace lands on the brace's start, and says where it landed. `listen` plays
and measures the brace alone while one plays: the stretch it says it heard
is in the piece's seconds, with the brace beside it (`timeline.loopBrace`),
a `fromSec` outside the brace starts at the brace's start with a note that
says so, and a sound that is silent there is told that a stroke outside the
brace is not heard. What it says moved since the last listen (`change`)
counts a listen under another loop as another stretch, and says which loop
each was. After a listen that played from a `fromSec`, a start marker that
stood outside the brace stands at the brace's start: the playhead is put
back with a seek, and a seek lands inside the brace.

## What is left out

- Dragging the brace or its ends on the ruler, and typing its start and
  length: the brace is put by a selection, or by the agent in seconds.
- Punch-in and punch-out at the brace.
- A fade that an end of the brace falls inside. A stroke is cut at the
  brace's ends as Split cuts it, and a cut inside a fade leaves the fade
  off: under the brace the stroke starts, or ends, there at the level its
  line gives, where the whole piece is still fading it in or out. So a
  layer the brace's start catches halfway up its fade in is louder at the
  top of the loop than it is at that place in the piece. A fade that lies
  wholly inside the brace is kept, and so is the level line, cut at the
  level that was heard there.
- A brace put on while the piece plays, with the playhead further along the
  timeline than the brace is long: the engine's transport folds into the new
  length a moment before the strokes are laid for it, and a stroke lying
  where it folds to can start from the wrong place for as long as that
  takes, before the right one takes over (5 ms in the test rig). Nothing is
  left sounding. Not heard in a browser.
- The Mac app built before this (11 October) opens such a piece and plays it
  whole: it does not know the brace. A remote station on such a build draws
  the main station's playhead against the whole piece while a brace plays.

## What is measured

The rules are tested as plain functions (`loop-brace.test.ts`,
`played-piece.test.ts`, `loop-selection.test.ts`), the ruler, the menu and
the key on the page in a simulated browser, and the tool on the agent's test
host. On a build in headless Chromium on Linux, with a real keyboard and
mouse: the key with a stroke, two strokes and a part selected, the switch,
undo and redo while it plays, the playhead staying inside the brace, the
meters of the sound inside and the sound outside it, a click outside the
brace, the double-click, the menu's row, Find's row, a change of tempo, a
shorter piece, a reload, a new piece started under a brace, a stroke under
the playhead going on sounding through the brace coming, the loop switched
off, the brace going and undo, and an export read back as a file as long as
the piece with both sounds in it.

Not tried: a Mac (Cmd+L itself), Safari, the Mac app, a take recorded or
kept under a brace on a real input, Link with another program, Perform, and
a hardware controller. Nothing was heard by ear.
