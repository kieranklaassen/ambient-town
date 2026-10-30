# Scrub

Drag across a sound's wave and hear it under the hand, as a reel pulled past
a head: forwards to the right, backwards to the left, as fast as the hand
goes, and silent while the hand is still. Keep makes the drag a take.

## Where it is

Inside **Grains** in the Record panel (`docs/grains.md`): the **Scrub** cell
beside **Hold**. Open a sound first, as for grains.

- **Scrub** switches it. Off at first. With it on, a press on the wave plays
  no grains: the wave is dragged instead.
- **The wave** is dragged with a mouse, a trackpad or a finger. The line is
  where the sound is being read, which runs a moment behind the hand. With
  the wave in focus the left and right arrows move through it a step at a
  time.
- **Keep** lays the last drag on the field: a take, `Scrub 1`, with its
  stroke where the playhead was when the drag began, from where the hand
  began to move to where it stopped, at most one pass of the loop and at
  most the last minute. A new drag takes the place of the one before. One
  undo step.
- Hold, Size, Spray, Dens and the keys are the grains' and do nothing to a
  drag.

## How it works

The same head that plays Tape's reel (`audio/reel-processor.ts`,
`docs/tape-reel.md`), with the open sound on it, chasing the hand instead of
running at a speed. The hand comes in steps, a pointer event at a time, so
the head follows it through two smoothing stages of 30 ms each: the steps
are not heard as a buzz, and the head arrives about 60 ms after the hand.
Below a fiftieth of the sound's own speed the head is silent. Every 128
frames the head notes where it stood, and Keep reads the sound again along
those places offline (`renderReelPath` in `audio/reel.ts`), so what is kept
is what was heard.

## What is and is not saved

A kept drag is a take and a stroke like any other. The piece carries nothing
else. Whether Scrub is on is remembered in the browser
(`ambient-live.grains`).

An agent has `scrub_grains`: `on` switches it, and `from`, `to` and
`seconds` make one drag at a steady speed. `keep_grains` keeps it.

## What was checked

Unit tests, and a headless run on the built app (`scrub-check.mjs` with the
project's files, 29 checks): a take of a sine dragged at its own speed
sounds at its own pitch, twice as fast an octave up, half as fast an octave
down, and backwards; a press that does not move is silent; the mouse drags
it; the kept stroke plays the drag back at the pitch it was heard at.

Not checked: how it sounds or feels. The "hand" here moved at a steady
speed, and the sound was a sine: nobody has scrubbed a real recording by
hand, and whether 60 ms behind the hand feels close enough is not known. No
finger touched a screen and no trackpad was used: both send the pointer
events the mouse does. The Mac app was not run.
