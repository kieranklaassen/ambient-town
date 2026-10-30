# Clean

Take the sudden loud parts out of a sound: a slammed door, a cough, a knock
on the stand. Clean finds them, rings them on the wave, and cuts the ones
you press out of a copy. The sound itself is never changed.

It finds what is loud and sudden, and nothing else. It does not know a voice
from a door: a voice that is no louder than what is around it is not found,
and a loud note that starts fast is. What it rings is a suggestion; what is
cut is what you press.

## Where it is

- **A sound's menu**, **Clean audio**: a right-click on its row in the
  browser (Factory, Made, Library, Local, Takes), or the menu key with the
  row picked. A finger has no right-click, so on a touch screen the row has a
  **⋯** cell that opens the same menu.
- **A stroke's menu**, **Clean audio** under Sound: a right-click on the
  stroke, or a finger that rests on it. It opens the stroke's whole sound.
- **A selected stroke**: **Clean** in the paint bar, with the select tool,
  beside Duplicate. It opens the stroke's whole sound.
- **Find**, "Clean audio": the sound in hand, which is the selected stroke's
  or else the brush's.

The rows of a sound in the browser had a scissors cell for this until it
moved into the menu. A key or pad that was mapped to that cell opens Clean
for the sound in hand.

Either opens the sound in a window over the page. Sounds of up to 600
seconds open.

- **The wave** is the sound from start to end. Each **ring** is a part that
  was found. A press on a ring cuts it (the ring fills) or puts it back.
- **A press anywhere else** on the wave marks a part by hand, a quarter of a
  second long and cut. Pressed again, it is gone.
- **The bar at either side of a ring** drags that edge, to take in all of a
  loud sound or to spare what lies beside it. With an edge in focus the left
  and right arrows move it a hundredth of a second.
- **1×, 4×, 16×** widen the wave for short parts; it then scrolls sideways.
- **Join** is how what is left is joined: **Close up** moves what comes
  after a cut up to what came before, so the copy is shorter; **Fill** keeps
  the length and fills each cut with the sound either side of it. Close up
  at first.
- **Fade** is the crossfade at each join, 2 to 500 ms, 30 at first.
- **Hear before** and **Hear after** play the sound as it is and the cleaned
  copy, both from 1.5 s ahead of the first cut, beside the piece.
- **Keep** makes the copy a take of its own, named after the sound (`Rain
  clean 4`), listed under Takes and put in hand as the brush, and shuts the
  window. No stroke is laid or changed: the stroke that was selected still
  plays the sound as it was.
- **Close**, Esc or a press on the dimmed page shuts it and keeps nothing.

## How it works

`audio/clean.ts`, with no state of its own. The level is read every 5 ms and
set against what is steady around it (the median over a second either side,
never under −50 dB). A part is a stretch at four times that or more (+12 dB)
that got there fast (the engine's onset finder, `detectOnsets` in the pinned
live-mix, hears it, or the level was near steady within 40 ms before) and is
over within 1.5 s. It runs from 12 ms ahead of the rise to where the level
has settled back within +4 dB, at most half a second on. A sound that is
loud all along has no parts.

**Close up** crossfades the end of what came before with the start of what
comes after, equal power, both taken from outside the cut, so the copy is
shorter by the cut and one fade. **Fill** writes into the cut the sound just
before it, turned round so it carries on from the join without a step, and
the sound just after it turned round the same way, with the one crossing to
the other in the middle over the fade. Where the two agree, as on one steady
tone, the crossing swells by up to 3 dB.

## What is and is not saved

A kept copy is a take like any other. The piece carries nothing else, and
the sound that was opened is untouched in the browser, in the folder and in
the account. Join and Fade are remembered in the browser
(`ambient-live.clean`).

An agent has `clean_sound` (opens, reports the parts, closes), `set_clean`
(cut, restore, add, edges, join, fadeMs, hear) and `keep_cleaned`.

## What was checked

Unit tests (`audio/clean.test.ts`, the window, the tools), and a headless
run on the built app (`clean-check.mjs` with the project's files, 46
checks): a take of a quiet tone with a burst of noise every two seconds was
opened; the bursts were found, about as long as they are and none cut; cut
by a press on the ring and by the agent; heard after, they were gone and the
tone still there, closed up and filled, with no silent gap in the fill; a
part marked by hand, its edge dragged and moved by key; the copy kept under
Takes with the original as it was and nothing laid on the field; the copy
opened again has nothing left to find; the cell on a take's row and on a
selected stroke open it.

Not checked: any real recording. The bursts were noise on a steady tone,
which is the easy case: what it rings in a room with a door, a cough and
music playing, how many loud notes it rings by mistake, and how a join
sounds on real room tone, nobody has heard. No voice was put through it and
it makes no claim about voices. The Mac app was not run.
