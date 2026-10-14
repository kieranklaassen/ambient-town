# A sound in one channel, and the pan it meets

A browser pans one channel by a law of its own: in the middle each side gets
it 3.01 dB down, where two channels pass the middle as they came. Until
live-mix #171 a pan in the engine panned by whichever law fitted what it was
handed. From #171 the pan of a strip, of a rack's chain and of the `utility`
takes two channels whatever it is handed, so a sound in one channel plays as
loud as the same sound in two.

## What that changes here

One thing in what a piece plays. Every sound's track starts with a `utility`,
its level trim (`soundOps`), and the trim's pan is the first a stroke can
meet.

| A stroke | Before #171 | From #171 |
| --- | --- | --- |
| With a place on the field: any Depth above 0, and a stroke turned past 12 dB at any Depth | Its own pan in the engine makes the level up for one channel and hands the track two | The same: that pan is not one of the three |
| With no place: Depth at 0 | A sound in one channel reaches the trim as one, and comes out 3.01 dB under the same sound in two | As loud as the same sound in two |

A sound in two channels, a factory sound, a made sound, an instrument and
the live input hand two channels and are where they were. A sound in one
channel is a take from one microphone (a take whose two sides are the same is
kept as one, `compactTake`) or a file in one channel.

So a piece saved before, with its Depth at 0, would open with each such sound
3.01 dB louder against the rest. Whatever else is on the sound makes no
difference to that: the trim comes first, and its fader, its pan and its
effects come after.

And one thing that is pressed. A cue, and a sound of the hand pressed on the
perform bar, has no place and plays on a track of its own with nothing set,
straight into the strip of all painted sound. While any sound is painted that
strip is handed two channels, and a cue is where it was. On a piece with
nothing painted at all a cue of a sound in one channel reached that strip
alone, as one channel, and came out 3.01 dB under; from #171 it does not.

## How it is carried

The piece cannot say which of its sounds have one channel: it keeps a sound's
name and where its audio is. So it is carried in two steps
(`app/frontend/audio/one-channel.ts`).

**As the piece comes in** it says which pan its levels are written for, in
`meta.oneChannel`:

| The piece | What it says from then on |
| --- | --- |
| New | `{ "pan": 2 }`: it is born saying it (`createArrangementScore`) |
| From before, Depth above 0 or never set | `{ "pan": 2 }`: nothing of it moved |
| From before, Depth at 0 | `{ "pan": 2, "unheard": ["brush-7", "brush-12"] }`: the sounds with a stroke that names no place, which are still to be heard. A factory sound is left out: it is rendered in two channels |

A sound on the list is named by its track, as everything else a piece keeps
for a sound is: a piece's sounds get other numbers where it is opened in
another browser, from a file or by the player (`renumberSounds`,
`soundsAsTakes`), and those rename a sound by its names, wherever they are.

That is in the `Arrangement`'s constructor and in `replace`, beside the carry
of the compressor and the filter ([device-versions.md](device-versions.md)):
every way a piece is opened, the player's included. Not for a piece held for
another station (`adopt`, `applyForeign`, `rebuild`).

**As a sound's audio arrives** (`Arrangement.heard`) a sound on that list is
struck off, and when its audio has one channel its fader is turned down by
the 3.01 dB first: its level times the square root of a half, to six places.
The page says so from the loader (`use-sample-loader.ts`), the player from
its own (`player/piece.ts`). A sound whose audio the page has already when a
piece comes in is not loaded again, so the page is asked for those at once
(`Arrangement.listenWith`). A Local sound is heard only from a file that is
that sound (`isLocalFileOf`). A folder added under Local is listed whatever
piece is open and may list another file under the sound's number, so there the
file has to have the sound's name. A file of the watched folder has a sound's number by that
folder's own rule, which knows the names a recording went by before it was
given a title (`watchedIds`), and is taken by its number.

Both are outside the history: there is nothing to undo. A clip of a sound
with no audio is not played, and the fader is turned down before the sound's
strokes are queued, so the sound is not heard at the level of today first.

The list is saved with the piece. A sound whose audio never arrives (a file
that has gone, a folder that is not open) stays on it until it does, in
whichever session that is. What is written back is written the way
everything else is: the browser's copy a moment after the next change, and
a sound struck off the list is such a change; the account's on Save. Until
then the piece as stored says nothing, and is carried again the next time:
the same comes out. A playable piece is never saved back, so it is carried
each time it is opened.

A build that does not know the entry keeps it: `meta` is patched by key.

## What is not carried

- **A stroke turned past 12 dB.** It names the middle whatever the Depth
  (`regions-to-clips.ts`) and never was under. On a sound whose fader is
  turned down here such a stroke is 3.01 dB lower than it was. A sound with
  no other strokes is not on the list at all.
- **The Depth turned up afterwards.** The piece is carried as it was saved.
  The build before brought a sound in one channel up by 3.01 dB as soon as
  its strokes had a place; a sound turned down here stays down.
- **A fader moved, or a channel merged, before the sound's audio has arrived,
  and undone after** (or redone, or a typed level let go with Escape). The
  history puts the fader back where it stood, which was before it was turned
  down.
- **A sound under a merged channel** is turned down on its own track, which
  the mix does not show: the channel's fader is where it was.
- **A merge made afterwards.** Merged into another channel, a sound takes
  that channel's strip and its own track is left with nothing set
  (`channel-merge.ts`). A sound that was turned down here then plays at the
  channel's level, 3.01 dB over where the build before had it after the same
  merge; and a sound in two channels merged into a channel that was turned
  down here plays 3.01 dB under. What the strip shows is what is heard.
- **A cue pressed on a piece with nothing painted,** of a sound in one
  channel, is 3.01 dB louder than it was. Where it was, it went up by as much
  at the first stroke painted, and the piece keeps no level for a cue made
  here: there is nothing to turn down that would hold either way.
- **A take that stands in while it is recorded** (the loop recorder), at
  Depth 0 and in one channel, is 3.01 dB louder than it was, as its stroke
  is. It is no part of a saved piece.
- **A build from before, on the engine from before,** plays a piece carried
  here with its sounds in one channel 3.01 dB under where it played them: it
  takes them down itself, and the fader is down as well. That, and the entry
  the piece now holds, is why two stations pair only on the same
  `STATION_COMPAT`, raised to 3 with this.

## How close

Measured in headless Chromium, never heard: a file in one channel and the
same file in two, as sounds of a piece made, saved and exported by the build
before (main on live-mix `abfe6d5`), then opened and exported by this one.
Each side of the output, this build against the build before:

| The piece | Left alone | Carried |
| --- | --- | --- |
| One channel, Depth 0 | +3.01 dB | 0.000 dB; what is left when one is taken from the other is 110 dB under the piece |
| One channel, Depth 0, the fader moved, panned hard left or half right | +3.01 dB each side | 0.000 dB each side, 118 dB under |
| One channel, Depth 0, behind a compressor or a filter | +3.01 dB | 0.000 dB, 110 dB under |
| One channel beside the same sound in two, Depth 0 | the one +3.01 dB, the other where it was | 0.000 dB, 115 dB under |
| One channel, Depth 0, strokes turned past 12 dB | 0.00 dB | nothing to carry: the same to the last bit the browser keeps |
| One channel, Depth 1 or 0.5 | 0.00 dB | nothing to carry: the same to the last bit |
| Two channels, all of the above | 0.00 dB | nothing to carry: the same to the last bit |

A Local file in one channel, painted at Depth 0 from a folder added by hand
and found again by its name when the folder is added on this build, is
carried the same: 0.000 dB each side, 110 dB under; the same file in two
channels is left where it is.

What is pressed is in no export, so it was read where the page's output
leaves it, the largest sample on each side, this build against the build
before:

| Pressed | The file in one channel | The same file in two |
| --- | --- | --- |
| A cue, its own sound painted, Depth 1 or 0 | 0.00 dB | 0.00 dB |
| A cue, another sound painted and standing still | 0.00 dB | 0.00 dB |
| A cue, nothing painted | +3.01 dB | 0.00 dB |
| A row played from the list, with or without a sound painted | 0.00 dB | 0.00 dB |

Opened and saved by this build and opened again, a carried piece comes out
the same and its fader is not turned down twice. A piece with its Depth above
0 is left as it is stored until something in it changes; one that was
carried has its browser's copy written once its sounds are heard.

The scripts and the figures are in
`/mnt/project-files/ambient-live/one-channel-171/measure/` of the project.

## When a pan changes again

Nothing in the app's tests hears a level. `one-channel.test.ts` holds what
the carry stands on: that a sound's track starts with the `utility` and that
a stroke past 12 dB names the middle; `arrangement-one-channel.test.ts` that
the Depth is read at 0 exactly where the field reads it at 0. The level itself is held by the engine's own
check (`browser-tests/specs/one-and-two-channels.spec.ts` in live-mix) and by
the rehearsal's `check-mono`.
