# When a device's numbers change what they mean

A piece keeps each effect as numbers: a compressor's Make-up of 6, a filter's
Q of 2. What a number means is the device's to say, and the engine can change
it without changing the name. It did so twice in live-mix #156, and both
devices went to version 2:

| Device | Version 1 | Version 2 |
| --- | --- | --- |
| `compressor` | The browser's compressor adds a gain of its own behind its curve (3.66 dB as it comes, more the harder it is set). That was on top of Make-up. | The device takes that gain off again. Make-up is all the gain there is. |
| `filter` | The browser reads the Q of a low-pass and of a high-pass in decibels. The knob's number went to it as it stood. | The knob is a plain ratio for every shape (0.707 is a cut with no peak), and the device turns it into decibels for those two. |

So a compressor or a cut saved at version 1 would open quieter, or with
another peak at its corner, though no number in it had changed. The app
rewrites those numbers once so that the thing sounds as it did
(`app/frontend/audio/device-versions.ts`):

- **Make-up** becomes what it was plus what the node was adding at the
  compressor's threshold, knee and ratio (`compressorNodeMakeupDb`), to a
  hundredth of a dB.
- **Q** of a low-pass or a high-pass becomes ten to the power of a twentieth
  of what it was: the ratio whose decibels are the old number, to four places.
  The whole of the old knob (0.1 to 20) lands inside the new one (1.01 to 10).
  Every other shape is left alone: its Q always was a plain number.
- A **lane** written on the Q or the Make-up is moved with it, point for
  point.

## How a thing says which version it is written for

Whether something is from before cannot be read off its numbers, so each kind
of thing says it:

| What | Where it says it | Says nothing |
| --- | --- | --- |
| A piece | `meta.deviceVersions`, as `{ "compressor": 2, "filter": 2 }` | It is from before, and is carried over |
| A made sound, preset or chain | `deviceVersions` beside its devices, only when it holds one of the two | It holds neither, or is from before and is carried over |
| A saved preset of one effect | the `deviceVersion` it always had | |

A new piece is born saying it (`createArrangementScore`), so an effect added
to it is never carried.

## Where it happens

In the page, as a thing comes in. Nothing on the server is rewritten.

- **A piece**: in the `Arrangement`'s constructor and in `replace`, beside the
  rename of device ids (`audio/device-ids.ts`). That is every way a piece is
  opened: the browser's own copy at page load, a saved session from the
  account, a session file, a shared piece, and a playable piece in the player
  (the Square, the standalone player, the town demo), which makes its own
  `Arrangement`. It is outside the history: there is nothing to undo.
- **Not a piece held for another station** (`adopt`, `applyForeign`,
  `rebuild`): the main station has carried it, and every change comes from
  there.
- **The made library**: as it is read (`readMadeLibrary`), and as a session's
  made sounds are brought in (`currentMadeSound`). What is kept from then on
  says it is written for the devices of today (`saveSound`, `savePatch`).

The rewritten numbers are written back the way everything else is: the
browser's copy a moment after the next change, the account's copy on Save, a
file when it is saved. Until then the old numbers are still what is stored,
and they are carried again the next time: the same numbers come out.
A playable piece is never saved back, so it is carried each time it is opened.

## An older build

An older build keeps what it does not know: `meta` is free-form and is patched
by key, and the made library keeps its entries whole. So a piece or a chain
this build has carried over still says so after an older build has saved it,
and it is not carried twice.

Two things an older build cannot do right, and why two stations pair only on
the same `STATION_COMPAT` (raised to 2 with this):

- It plays the rewritten numbers on the engine of before: a carried compressor
  is louder there by what the node adds, and a carried cut has another peak.
- A compressor or a cut it adds to a piece that already says version 2 is
  written with version-1 numbers, and nothing carries it later.

## What is not carried

- **The parametric EQ's low cut and high cut, and the delay's damping.** Their
  Q is fixed in the engine, and went from a small peak to none. No setting of
  theirs brings the peak back. Measured, new against old: 3.7 dB lower at the
  corner, 2.4 to 2.9 dB lower half an octave either side, 1.4 dB lower an
  octave either side. An EQ as it comes has its cuts at 20 Hz and 20 kHz, so
  it stands 1.2 dB lower at 16 kHz and 1.4 dB lower at 40 Hz than it did. A
  delay's first repeat is the same; its second is 3.7 dB lower at the damping
  frequency than it was, its third 7.4 dB, and so on.
- **A Make-up over the top of the knob.** The knob stops at 24 dB. A
  compressor set so hard that the node was adding more than the knob has room
  for stops there and is quieter by the rest: a threshold of -60 dB with no
  knee at 20:1 was getting 34.2 dB from the node. `carryScoreOver` answers
  with which ones (`short`); nothing on the page says it.
- **A lane on a threshold, a knee or a ratio.** The node's gain moved with
  such a lane; the Make-up now holds what it was where the lane starts from.
- **A device that is switched off.** It plays its dry sound as late as the
  device is when it works (a compressor: 6 ms), where it played it at once:
  switching it off and on no longer moves the sound in time.

## How close

Measured in headless Chromium, never heard. The engine of before with the
numbers as saved, against the engine of today with the numbers carried:

| Device | Bound | Measured |
| --- | --- | --- |
| Compressor | 0.01 dB in level | 0.004 dB at worst over eleven settings, on bursts from -40 to 0 dB and on steady tones at four levels; what is left when one is taken from the other is 65 dB under the sound or lower |
| Filter, low-pass and high-pass | 0.01 dB at any frequency | 0.01 dB at worst at a quarter, a half, once, twice and four times the corner, for Q from 0.1 to 20 |
| Filter, every other shape | none: nothing is rewritten | the same to the last bit the browser keeps |

Left alone, the same pieces come out 3.6 to 16 dB quieter (compressor) and
20 dB lower to 9.6 dB higher at the corner (filter).

## When a device changes again

`device-versions.test.ts` fails when any device of the library goes past its
first version without an entry in `DEVICE_VERSIONS`, and when a preset or a
default the carry reads is retuned. The fix is an entry in `DEVICE_VERSIONS`
and a branch in `carry` that says how a thing saved before is rewritten, or
that nothing in it needs to be.
