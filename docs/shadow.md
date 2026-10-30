# Shadow

What is played comes back a few seconds later as something else: at half
speed, backwards, or an octave down. It keeps coming back as the playing
goes on, so a line is played against its own shadow.

## Where it is

Inside **Tape** in the Record panel (`docs/tape-reel.md`), on its fourth
row.

- **Shadow** switches it on and off. It follows what Tape's **From** says:
  **Keys** or **Input** (which it opens, as Record does). It does not follow
  **Piece**, and says so.
- **After** is how many seconds later the shadow returns: 1 to 12 in half
  seconds, 4 at first.
- **The list beside it** is how it comes back: **Half speed** (twice as
  long, an octave down), **Backwards**, or **Octave down** (in its own
  time). Half speed at first.
- **Keep**, with the list beside it on **Line**, **Shadow** or **Both**,
  lays what was played, what came back, or the two as two strokes, each a
  take of its own (`Line 1`, `Shadow 2`), where they sounded. Switching
  Shadow on sets the list to Both. At most the last minute is held, and at
  most one pass of the loop is laid. One undo step.

## How it works

The line is taken a stretch at a time, each stretch After long. When a
stretch is over its shadow is made and played, 0.15 s later, at 0.8 of the
line's level, straight into the master (`audio/shadow.ts`, played from
`pages/live/use-reel.ts`). So a note comes back between After and twice
After later, by where in its stretch it fell; at half speed a shadow is
twice as long as its stretch and overlaps the next one. A stretch in which
nothing sounded has no shadow. Changing After, the kind or From begins the
line afresh. Octave down is made of overlapping 80 ms grains read at half
speed, so it has a slight grain to it.

Keep renders the shadows of the whole line again by the same function that
made them, so what is kept is what was heard.

## What is and is not saved

Kept lines and shadows are takes and strokes like any other. The piece
carries nothing else: Shadow is off whenever the page opens. After and the
kind are remembered in the browser (`ambient-live.tape`).

An agent has `shadow_playing` (on, afterSec, kind) and `keep_tape` (what
"line", "shadow" or "both"), and plays under it with `play_notes`.

## What was checked

Unit tests (`audio/shadow.test.ts`), and a headless run on the built app
(`shadow-check.mjs` with the project's files, 37 checks): a C5 on the keys
came back by itself about After later as C4 and twice as long; two notes
came back in the other order backwards; a note came back an octave down in
its own time; Keep with Both laid two strokes, the shadow behind the line as
it sounded, which play back at those pitches; Line and Shadow alone; a
stand-in microphone has a shadow; nothing sounds once it is off.

Not checked: how it sounds. Nobody has played against it: whether 4 s at
half speed makes a line worth answering, and how grainy Octave down is on a
real instrument, is not known. The Mac app was not run.
