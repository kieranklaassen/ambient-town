# Tape

A reel in the Record panel. Record onto it, play it back with the piece, and
move its speed by hand while it plays: the pitch follows the speed, as on a
machine. Keep makes what was heard a take, speed moves and all.

This is not the hand on the transport (`docs/tape.md`), which pushes and
pulls the whole timeline a little. The reel is a sound of its own beside the
piece.

## Where it is

The **Record** panel in the device strip, beside **Input** on the Mic
channel: the **Tape** cell of its mode cells (`docs/sing.md` says how the
panel is laid out).

- **Rec** records onto the reel until it is pressed again, or for a minute at
  most. A new recording takes the old one's place. A recording in which
  nothing sounded leaves the reel as it was, and says so.
- **From** is what the reel hears: **Input** (the live input, which Rec opens
  as Record does), **Keys** (the instrument, at first) or **Piece** (the
  piece's own output, after the master).
- **Fast** records with the reel running at double speed, so at normal speed
  it plays back twice as long and an octave down. Off at first. Set before
  recording.
- **Play** plays the reel straight into the master, round and round, with
  the piece or without it, until it is pressed again.
- **Half**, **Normal**, **Double** set the speed to 0.5, 1 or 2 at a press,
  and **Reverse** turns the reel the other way at the speed it has.
- **The Speed strip** is the speed under the hand, from −2 on the left
  through a standstill in the middle to 2 on the right: drag it with the
  pointer or a finger, or use the left and right arrows with it in focus
  (Home is normal speed, and so is a double click). The reel glides to a new
  speed over 80 ms and falls silent at a standstill. The figure beside it
  reads the speed.
- **Wob** is wobble, 0 to 1, 0 at first: a slow drift and a fast flutter of
  the speed, so the pitch is unsteady.
- **Keep** lays the pass that was heard on the field: a take, `Tape 1`, with
  its stroke where Play was pressed, at most one pass of the loop and at most
  the last minute. The speed moves are in the sound. One undo step. The
  list beside it says what Keep keeps: **Reel** here; the other three are
  Shadow's (`docs/shadow.md`).
- **The readout** says where the head stands and how long the reel is, in
  seconds, or how long the recording is so far.

## How it works

The head is an audio worklet (`audio/reel-processor.ts`) reading the reel at
whatever speed it has, with linear interpolation. Every 128 frames it notes
where it stood, and the page keeps those places for the pass
(`audio/reel-player.ts`). Keep reads the reel again along the same places,
offline (`renderReelPath` in `audio/reel.ts`): the same arithmetic, so what
is kept is what was heard, to within rounding. The reel is recorded off a tap
on the source (`LiveEngine.modeEar`), not through the piece.

## What is and is not saved

A kept pass is a take and a stroke like any other. Beyond that the piece
carries nothing new: not the reel, the speed or the wobble, which are gone
when the page is. From, Fast, Wob and what Keep keeps are remembered in the
browser (`ambient-live.tape`).

An agent has `tape_reel` (record, play, speed, wobble, from, fast; with no
arguments it reports the reel) and `keep_tape`.

## What was checked

Unit tests beside each module, and a headless run on the built app
(`tape-check.mjs` with the project's files, 59 checks): a reel of a sine on
the keys played at half, double, one and a half times and backwards at the
pitches those give; a standstill is silent and the reel glides out of it;
the strip was dragged with the mouse and moved with the arrow keys; Wobble
unsteadies the pitch; a kept pass with a move to half speed in it plays that
move back as a stroke; Fast; a reel of a stand-in microphone and of the
piece's output; a silent recording.

Not checked: how any of it sounds. Nobody has listened to it: the reel held
a sine or a plain tone, and what a voice or a real instrument is like at
half speed, or whether the glide and the wobble feel like a machine, is not
known. A finger on a touch screen was not tried (the strip uses pointer
events, which a finger sends). The Mac app was not run.
