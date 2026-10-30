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
  The whole of the old knob (0.1 to 20) lands between 1.01 and 10, inside
  the knob as it is now (still 0.1 to 20).
  Every other shape is left alone: its Q always was a plain number.
- A **lane** written on the Q or the Make-up has its points moved with it,
  and the value it holds the setting at when it has no point.
- A setting stored outside its knob is read as the device played it: held
  inside.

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
  written with version-1 numbers, and nothing carries it later. The same goes
  for a made sound it edits: the sound keeps what it says and gets the
  numbers of before.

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
  with which ones in a piece (`short`), and nothing says it for a made chain
  or a saved preset; nothing on the page says it either.
- **What moves a setting while the piece plays.** The app writes none of
  these on the two devices; a piece from elsewhere can hold one.
  - A lane on a threshold, a knee or a ratio: the Make-up holds what the node
    added at the device's own three settings, and old and new part where the
    lane moves away from them.
  - The line between two points of a lane on a cut's Q keeps the shape it is
    written with, which is not the line it was: a straight leg ran straight
    in decibels and now runs straight in the ratio.
  - A lane that turns a filter between a cut and another shape, and a
    modulator on a cut's Q.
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

Left alone, the same devices come out 3.6 to 16 dB quieter (compressor) and
20 dB lower to 9.6 dB higher at the corner (filter).

Whole pieces, made, saved and exported by the build before and then opened
and exported by this one: the level is the same to 0.006 dB, and a build from
before that opens and saves a carried piece keeps what it says and its
numbers. Two things a null test of whole pieces shows that are the engine's
and not the carry: an export leaves a switched-off device out, and at
44.1 kHz the other strips are lined up 264 samples late beside a compressor
where it was 265 (the node is 264 late), which leaves 28 dB under the piece
when a compressor sits on one sound of several.

## When a device changes again

`device-versions.test.ts` fails when a device in the library's two lists
(`NODE_DEVICES`, `STOCK_WASM_DEVICES`) goes past its first version without an
entry in `DEVICE_VERSIONS`, and when a preset or a default the carry reads is
retuned. It cannot see a meaning that changes without a version, as the
parametric EQ's and the delay's did. The fix is an entry in `DEVICE_VERSIONS`
and a branch in `carry` that says how a thing saved before is rewritten, or
that nothing in it needs to be.

A change that is in no device's numbers is carried another way: the pan that
came to take one channel as it takes two, by turning a fader down once the
sound's audio is here ([one-channel.md](one-channel.md)).
