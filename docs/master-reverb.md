# The master's reverb is an effect of its chain

Every piece ran into a plate reverb on the Master. The engine built that
plate itself, in front of everything else there, and its four knobs were an
entry of the piece's `meta`. So it was drawn by a block of its own in the
bottom bar, a plain frame beside the boxes every other effect has, and it
could not be moved, swapped or taken off: with another reverb on the Master
the piece had two, one of them switched off and still on screen.

Now the plate is one of the Master's effects: a `plate-reverb` device with
the id `reverb`, the first of the chain. It is drawn as the other effects
are, and it is turned, switched off, moved, swapped, given an LFO and removed
as they are. A piece need not have one.

## What a piece plays

| The piece | Its master |
| --- | --- |
| New, plain | Plate at its starting settings, then the limiter: as before |
| New, on a start | The start's space first (the plate with its knobs set, or another reverb in the plate's place), the EQ, the compressor, the limiter ([piece-start.md](piece-start.md)) |
| Saved before, plate in the mix | The plate on the knobs it had, first in the chain, then what was on the Master |
| Saved before, plate's Mix at 0 (the Reverb block switched off, or a start on another space) | What was on the Master, and no plate |

The medium of a vibe (the tape, the record, the radio: `vibe-stage.ts`) and
the Tone filter of a performance are still the engine's own, and nobody sees
them among the effects. They stand where they stood: right behind the plate,
so the mix with its reverb is what goes onto the tape, and at the head of a
master that has no plate (`audio/master-stages.ts`).

```
fader ─► plate ─► vibe's medium ─► Tone ─► the other effects ─► limiter
fader ─► vibe's medium ─► Tone ─► effects ─► limiter              (no plate)
```

The plate can be dragged: the medium and Tone follow it, and what is in front
of the plate is then in front of them too. They do not follow it past the
limiter: with the plate behind the limiter they stand in front of the
limiter, so the medium never leaves the page unlimited.

```
fader ─► effects ─► vibe's medium ─► Tone ─► limiter ─► plate   (the plate behind the limiter)
```

Swapped for another effect in its swap cell, the plate is gone from the
piece like one that was removed: what comes in its place is an effect with
an id of its own, and the medium stands at the head of the chain. That goes
for a Plate Reverb picked from the effects too: it is a reverb like a hall
picked there, behind the medium, and neither the Reverb controls nor the
Space dial are its. The master's own plate is the one a piece starts or is
carried with, and the one Mix brings back.

## How a saved piece is carried

`mixUpgradeOps` (`audio/arrangement-score.ts`) carries a piece over as it
comes in, where the page takes a piece and where the engine does, the
player's included, and it is no undo step:

- `meta.reverb` with a Mix above 0, or no entry at all (such a piece played
  the plate at its starting settings): a `plate-reverb` with those knobs is
  added at the head of the Master's chain, and the entry's Mix is set to 0.
  Decay and Damping are held to 0.99, as the Reverb block held them.
- Mix at 0: nothing. The plate was not in the sound, and no box is put on
  the chain for it.

`meta.reverb` stays in the piece with its Mix at 0. That is how a piece says
it has been carried, and it is what a build from before reads: its own plate
turned all the way down, with the carried one playing among the effects. A
new piece is born with `{ "mix": 0 }`.

## The controls that named it

`reverb.mix`, `reverb.decay`, `reverb.damping` and `reverb.predelayMs`
(`audio/live-controls.ts`) are still controls, for a MIDI mapping, the Push
(the Reverb encoder of the Channels page and the touch strip), the agent's
`set_control` and the Space dial of a performance. Each is the plate's knob:
its target was always `{ device: 'reverb', param }`, and a mapping made on
the plate's box has the same one, so a saved map lands where it did.

In a piece without the plate, Mix turned above 0 puts the plate back at the
head of the chain on its starting settings, and the other three do nothing.
That goes for a controller too: the surface is answered for the plate while
it is away (`absentPlate` in `audio/live-controls.ts`), Mix reading 0, and
goes on being answered from the piece while the plate is being made, so a
knob swept up from nothing lands where the sweep ends. The plate comes back
under its own id, `reverb`, unless another device of the piece has that id;
then nothing is added, and that device is written as any effect is.

## The Space dial

The Space dial of a performance gives the mix more or less of the plate than
the piece has, and the piece keeps its own mix. The plate is made with the
dial under its Mix (`withSpace` in `audio/space-dial.ts`): what its knob
shows, what a turn of that knob starts from and what is saved is the mix the
piece has, and what is heard is that mix with the dial on it. An edit of the
piece's mix in the middle of a performance lands as the performed mix, and
an export reads the piece's. A piece without the plate has nothing for the
dial to turn.

An LFO on the plate's Mix swings around the mix as it sounds: the dial moves
where the swing is centred and not how wide it is, so with the dial all the
way down the swing still lets some reverb through, and the knob's bright arc
(the value now) is drawn where the sound is, the dial included.

## Exports

A bounce reads the Master's effects off the running engine, the plate among
them, and how many of them the medium stands behind on the graph
(`MixState.masterStagesAt`, `audio/bounce.ts`), and builds them again in
that order.

## The agent's ears

`listen` on the Master reads its chain as the effects stand, the plate among
them: what goes in is what the fader sends, and each effect has a row for
what it puts out and what it changed. The vibe's medium and the Tone filter
stand right behind the plate and are no rows of the chain, so the effect
behind them is told what they handed it (`before` in `LiveEngine.openEars`):
its row gives that as `afterVibe`, and its change is counted from there and
not from what the plate put out. Where they stand first (a piece without
the plate, or with the plate behind the limiter) the way in is taken from
behind them.

## Two stations

`STATION_COMPAT` (`app/frontend/station/compat.ts`) is raised to 5 with
this: a build from before plays `meta.reverb` and this one plays the device,
so the two would not play the same piece the same way. A copy of the desktop
app from before no longer pairs with the site until it is updated; opened by
itself it plays a carried piece with the plate behind the medium of the vibe
instead of in front of it, and shows its own Reverb block at Mix 0 beside
the plate's box. A Mix turned up on that block there is a second plate in
the sound, and this build carries it as one: a second Plate Reverb box in
front of the first.

## What was measured

Nobody heard any of this. Every number below was measured in a headless
Chromium on the standalone page, by `compare.mjs` (kept with the project's
files, not in this repository): the build from before is main at `74f59b6`,
the build after is this change at its commit `7dc9916` (pull request 449),
and what was committed after that touches no code that makes sound.

For each of ten pieces the build from before makes the piece, saves it and
exports it twice. The second export against the first is what one build
leaves between two exports of one piece: next to nothing for a piece without
a medium, and more for one with a medium, which is not the same noise twice.
This build then opens what the browser kept and exports it. What is left
when the one export is taken from the other is given in dB against the
export itself, beside that floor.

| Piece | Two exports of the build before | This build against the build before |
|---|---|---|
| plain (the plate as every piece had it) | -124.8 | -270.8 |
| the four knobs turned | -125.0 | -125.0 |
| a tape vibe, Mix 0.5 | -62.7 | -63.6 |
| a cassette vibe, EQ, compressor and a delay on the Master | -76.2 | -76.8 |
| a radio vibe | -78.5 | -78.6 |
| Mix at 0 and a hall on the Master (the piece of the report) | -272.2 | -128.4 |
| Mix at 0 | -132.0 | -271.7 |
| a start drawn on the plate, a dust vibe | -76.9 | -76.0 |
| a start drawn on a hall, a tape vibe | -75.0 | -74.2 |
| the limiter as a new piece has it (Auto gain on), a tape vibe | -60.4 | -59.9 |

In all ten the level is the same to 0 dB, the two files are the same number
of frames long, and neither page logged an error. The old Reverb block is
drawn once by the build from before and not at all by this one. The seven
pieces whose plate was in the mix open with a Plate Reverb box first on the
Master, on the knobs they had; the three whose Mix was at 0 open with none.
Opened a second time, a piece has the same devices as the first time:
nothing is carried twice.

The build from before, opening a piece this build has carried, exports the
same as it did where the piece has no medium (-124.8 plain, -125.0 knobs,
-272.2 and -132.0 with Mix at 0, -74.2 for the start on a hall). Where the
piece has a medium it does not (-9.1 tape, -5.9 cassette, -11.0 radio,
-7.4 the start on the plate, -14.2 with the limiter as new): there it plays
the plate behind the medium, as "Two stations" says.

Measured once more on this change merged with main as it stood on 14
October (`9f574c8`), against that main without it: the ten pieces come out
as above, and so does an eleventh, a piece with a tape vibe, Mix at 0.5 and
the loop brace around 6 to 18 seconds (-60.7 between two exports of the
build before, -60.9 for this build against it). Its file is the whole
piece, not the part the loop is around. A medium's noise is the same in two
exports at one time and not at another: in this run the two exports of the
cassette piece by the build before were the same to -269.2, where they were
-76.2 apart in the first run, and this build is -76.9 from them, as it was.

Run locally on that merged code, all passing: the typecheck, the whole
front-end suite (12,530 tests in 504 files), the Rails tests (1,115 runs)
and both builds. GitHub Actions started no jobs for this change.
