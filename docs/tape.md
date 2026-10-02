# Tape: push and pull the timeline by hand

Play, held, is a hand on the tape. Press it and the timeline plays; keep it
down and drag, and the timeline runs a little faster to the right and a little
slower to the left. Let go and it comes back up to speed, and plays on.

## What it does

| | |
|---|---|
| Press Play | Plays at once (a press does not wait to be let go). A short press on a playing timeline is still Pause, on its click. |
| Keep it down 180 ms, or move 3 px | The press is now a hand on the tape. The bar shows the drift where the loop's length was (`+1.2%`), and a mark under the button reaches as far as the hand has pushed. |
| Drag right / left | Faster / slower, up to 6% either way (about a semitone) at 180 px. Small movements stay small: the first third of the throw is 1%. |
| Let go | The tape comes back up to its own speed in about half a second and keeps playing. |

The speed glides (a reel has weight): it follows the hand with a 90 ms time
constant and returns with 220 ms.

Space, Shift+Space and Enter on the button are clicks and never a hold.

## What is on the tape

The transport itself runs faster or slower (`transport.setRate` in live-mix),
so everything that reads the timeline follows:

- **Painted strokes** play as tape does: higher and sooner, lower and later.
  Their fades, their ends and the level drawn on them move with them.
- **The playhead**, Follow, and where a click or an edit lands.
- **Generated chords** change with the tape. The notes they play are the
  instrument's and keep their pitch.

Not on the tape: the Keys instrument, the live input, the reverb and the other
effects (a room keeps ringing at the pitch it was fed, as a real one would
behind a tape machine). Strokes with the equal-power fade curve keep their
speed, as do stretched tracks.

The speed is a performance and is not saved with the arrangement, and a WAV
export plays at the tape's own speed.

## While a take is recorded

A recording counts the timeline off the audio clock, sample for sample, so
the tape is put back to its own speed as a recording begins and stays there
until the take has played through once (its stand-in plays on the clock too).
A hand on Play in that time moves nothing, and the bar reads `rec`. A speed
that was being held, by a hand that had stopped moving or by an agent, is put
back with it; the agent's is let go of and does not return afterwards.

## For an agent

`set_tape_speed { speed }` holds the tape at a speed from 0.94 to 1.06 until it
is set to 1 again; a person letting go of Play also brings it back.
`get_state().transport.tapeSpeed` says how fast it runs.

## For other things that set a speed

`LiveEngine.setSpeed(source, factor)` takes a factor from each named source
and runs the transport at their product. The hand is `'tape'`; a tempo
followed from elsewhere (Ableton Link) would be another, and the hand then
drifts around it. Every factor is refused while a take is recorded
(`speedHeld`). This is varispeed: a factor changes pitch as well as tempo.

## Where it lives

- `app/frontend/audio/tape.ts`: how far a drag pushes and how the speed glides. Pure.
- `app/frontend/pages/live/use-tape.ts`: the press that becomes a hold.
- `app/frontend/pages/live/transport.tsx`: the button, the mark and the readout.
- `app/frontend/audio/live-engine.ts`: `setSpeed`, `speedHeld`.
- live-mix `docs/concepts/time.md`, "Rate": what the library does with it.
