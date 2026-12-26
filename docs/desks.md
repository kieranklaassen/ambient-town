# The desk of the mix

A whole mix can stand on one mixing desk. Every channel then ends in a strip
of that desk and the Master begins with its sum, so each sound is coloured by
a strip of its own and all of them together by the sum. A new piece is on no
desk, and a piece from before the desks opens and sounds as it did.

The desks are the engine's: seven devices that each know whether they stand on
a channel, a group or the sum. Their names, their knobs and their plates are
live-mix's. The app gives each one plain word.

| Desk | Its word | What it does |
| --- | --- | --- |
| Iron Desk | Weight | Thick and heavy: the lows bloom in iron, and the middle steps forward. |
| Valve Desk | Bloom | Soft and glowing: what is loud sinks a little, turns fuller, and comes back slowly. |
| Punch Desk | Front | Quick and close: the front of every sound jumps out and its body thickens. |
| Glue Desk | Together | One thing out of many: the loud moments lean on each other and the mix moves as one. |
| Broadcast Desk | Clear | Open and plain: a little weight under the mix, and nothing in its way. |
| Cassette Desk | Worn | Small and used: tape that wavers a little, with its edges rubbed off. |
| Club Mixer | Loud | Warm and pushed: the lows swell as the mix leans on it. |

The list comes from the engine (`desksHere` in `app/frontend/audio/desks.ts`).
A desk the engine has only the name of is offered nowhere, and is there once
the engine has its device.

## Where it is

- **The Desk cell**, at the end of the tabs while the Mix shows, says which
  desk the mix is on and opens the desks side by side. A press on a front puts
  the mix on it and the panel stays open, so the next one can be tried.
- **Amount** is how much of the desk there is, on every strip and the sum at
  once: 100 % is the desk as it was made, 0 % adds nothing, 200 % is twice
  that. **Hiss** is how much of the desk's own noise there is, and is none
  until a person turns it up. Both go along to the next desk.
- **Compare**, in the panel and beside the cell, changes places with the desk
  before, or with none, and back with the next press. Each comes back as it
  was left, with what was turned by hand on one strip. On a phone it is in the
  panel alone.
- **The foot of every strip** has an edge in the colour of the desk's plate,
  and the Master's says its name. A press on it opens the strip in the
  channel's chain. A channel that is off the desk has a dashed edge.
- **In a chain** the strip is a plate like any other, with its display and its
  knobs. Beside it stands "Desk of the mix" and **Take off**. Taken off there,
  or with the cross on its plate, the one channel goes to the Master without
  the desk and the rest stay on it. It stays off when the desk is changed. The
  chain and the panel both say so and have **Put back**.
- **Find** has a row for each desk, for none and for Compare.

An effect that is added to a channel goes in front of its strip, and so do its
EQ and compressor. A chain that is loaded leaves the strip where it is.

## What is one undo step

A press on a front. A turn of Amount or Hiss, however long. Take off, and Put
back. Compare pressed to and fro is one step together, and none once it is
back where it began. A sound that is painted brings its strip in the step that
paints it, and one that goes takes its strip along in the step that takes it.

## Which channels have a strip

What a person sees as a channel of the mix (`deskSeats`): the Keys, the Mic,
every sound that has strokes, and each merged channel once. The app has no
returns. The bus all painted sound runs through has none, and neither has the
track of a sound that plays through another's channel: put on the desk as well
they would send the same sound through it twice.

Two channels that are merged have the strip of the one they went into. One
that is split off comes out with the settings of the strip it was on, and with
a number of its own: the engine draws the small faults of a strip from that.

## How a piece keeps it

There is no switch in the piece that says "on a desk". The strips are devices
in the chains under ids of their own (`desk:` and the channel), and the app
reads off them which desk the mix is on, how much of it, and who is off it.
Only the desk before is kept beside them, in `score.meta.desk` as `last`, for
Compare. So a piece opened anywhere has the desk it was saved with.

**On a build from before the desks**, a piece that is on one opens and plays
without it. The strips stay in the piece as devices that build cannot make,
which let the sound through. A sound painted there gets no strip: back here it
reads as off the desk, with Put back. A sound merged there carries its strip
along as an ordinary effect.

**On a build that lacks one desk**, the panel says that this version cannot
play it, the piece keeps it, and another can be picked.

What a piece carries of this is under `STATION_COMPAT` 12
([stations](stations.md)), so a station from before the desks is not paired
with one that has them.

## Changing desks while it plays

`app/frontend/audio/desk-seam.ts`. The new strips are made and started one
after the other while the old desk plays on. Then two gates close, one where
the channels come together in the Master and one on its way out, the renderer
changes the graph, and both open again. The first gate is for the plate reverb
of the Master, which rings with a sound that is cut and would be heard to once
the way out is open.

The gates hang on a switch with a filter behind it, not on a ramp set to the
clock. The page reads the clock behind the audio thread, and on a machine that
is short of time a ramp was over before the audio thread heard of it: a step,
and a click.

A strip that comes with a sound's first stroke needs no gate. It lets the
sound through as it is until it runs, and crosses over in 30 ms. A bounce has
none of this, since its mix does not change under it.

Measured by recording what goes to the speakers, headless Chromium at
44.1 kHz on a shared four-core server at 2.6 GHz that was busy with other work
(load 10 to 20):

- **A held sine at about −7 dB**, through all seven desks, none, and Compare
  six times, four times over: 60 changes, and what is above 6 kHz stayed at
  −79 dB or lower in every one. Where a change did click, before the gates and
  the order on the Master were as they are now, it was at −15 to −55 dB.
- **Eight drones**, every sound decoded first, nine times over: 99 changes. In
  98 there was no more above 6 kHz than in the same drones with no change
  (−35 to −49 dB). One Compare was at −25 dB, which would be heard as a tick.
  What made it was not found, and six runs after it did not show it again.
  The page had well under half of the time it needed in these runs.
- **The dip** is a moment of quiet: 66 ms in the middle of those 60 changes,
  28 at the least, 182 at the most. It is longer the shorter of time the
  machine is. One with time to spare was not measured.
- **The level** of the sine goes down by about half a dB on Iron, Punch and
  Broadcast and by just under 2 on Valve and Glue, and up by about 1 on
  Cassette and Club. That is the desks' own doing. A louder desk can seem a
  better one.

The vibe's stage and the Tone filter have a place of their own on the Master,
and a render can leave them out of it. They are put back while the gates are
closed (`putMasterInOrder` in `live-engine.ts`): done after, it was a click.

## What it costs

A town of eight channels with the Keys and the Mic has eleven devices of a
desk: ten strips and the sum. The app's own meter
([performance-meter](performance-meter.md)) reads the share of real time the
engine's devices take. Eight drones playing, six readings each, the median, on
the server named above:

| The mix is on | All devices | The desk's eleven |
| --- | --- | --- |
| None | 2 % | |
| Iron | 29 % | 25 % |
| Valve | 26 % | 22 % |
| Punch | 22 % | 18 % |
| Glue | 16 % | 12 % |
| Broadcast | 29 % | 25 % |
| Cassette | 29 % | 25 % |
| Club | 18 % | 14 % |

One strip alone, run flat out in Node on the same machine
(`scripts/bench-devices.mjs` of live-mix), takes from 1.2 % (Club) to 2.7 %
(Iron) of real time. A strip nothing plays through costs next to nothing.
Each device holds 4 MB.

So a desk is the dearest thing most pieces have, and a phone or an old laptop
can run short on one with many channels. Glue and Club cost about half of the
rest, one channel can be taken off, and channels that are merged share one
strip. The output ran dry on that server with no desk as well, so nothing here
says how many channels a given machine can carry.

## Takes, merges and bounces

- A **bounce** has the desk as it is heard.
- A take recorded or kept **With effects** has the sound of its channel's
  strip in it, and passes a strip again on the channel it is painted to.
  **Dry** leaves it out.
- **Strokes that are merged** are rendered without the strip, and the merged
  stroke's channel has its own.

## For an agent

`set_desk` does all of it: a desk or `"none"`, `amount` (0 to 2), `hiss` (0 to
1), `compare`, and `onDesk` with a channel. One call is one undo step. It is
run through `use_tool`. `get_mix` says which desk the mix is on and which
channels are off it, and says nothing of one where there is none. In a chain
the strip is marked `deskOfTheMix`; `update_effect` turns its knobs, and
`replace_effect` leaves it to `set_desk`.

## What has been checked, and where

- The rules of the piece, the panel in each of its states, the tool, the rows
  of Find, a change of desks on a mock of the audio graph: Vitest, with five
  desks in the engine and with seven.
- The standalone build in headless Chromium at 1440 by 900, 1024 by 1366, 1024
  by 640, 844 by 390 and 390 by 844, in the graphite and the paper theme, with
  the pictures looked at. Every one of the eight channels had a level on every
  desk.
- The figures above. The desks were still being tuned in the engine when they
  were taken, so levels and costs can move a little.

Not tried: a person listening, real speakers, a phone or a tablet in the hand,
Firefox and Safari, the Mac app, and two stations over a real line.

A piece on a desk was opened on the production build from before (pairing
number 11) on 26 December 2026 and saved there: the desk and every chain came
back as they were. A sound painted there is off the desk when the piece comes
back.
