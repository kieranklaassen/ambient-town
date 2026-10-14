# A start of its own for every new piece

A new piece does not open on the same thing twice. It is drawn a reverb, small
to large, a key and a seed, and the Master's EQ and compressor are on at gentle
settings in front of the limiter. The empty field says what was drawn:
`Starts in E minor, a large Hall, seed 4821`.

## What is drawn

| | |
|---|---|
| A space | One of ten: Plate (the Master's own plate, the first effect of its chain, its knobs set) and Hall more often; Wash, Tides and Expanse; and now and then Shimmer, Bloom, Choir, Cavern or Spring. All but Plate are an effect on the Master, first in its chain, in the plate's place: the plate is taken off. |
| A size | From small to large. It sets the space's decay, pre-delay, damping and how far it is mixed in, between two settings each space names; never mixed in over 42%. |
| A key | Any root, in major or minor most often, then dorian and lydian, then mixolydian and the two pentatonics. The factory sounds and the chords follow it as they follow any key. |
| A seed | 1 to 9999. |
| EQ and compressor | The Master's own tools at the settings their cells start on (`Master`, `Glue`), written out in the piece. The limiter stays last, with a ceiling at -0.3 dB and its Auto gain at 12 dB. |

All of it is the piece's own and is saved with it: Key, Seed and the Master's
chain, where the reverb is, change it like anything else. `meta.start` in the
document says what was drawn and which device on the Master is the start's.

## When

- The app opens and the browser kept no piece, or the piece it kept is still
  exactly its start (nobody has painted, played or turned anything). A piece
  somebody has touched, or one that belongs to a saved session, opens as it is.
- New.

Opening a saved piece changes nothing in it.

## Another, and Plain

On the empty field, under its first line, with no brush picked (with a brush
the field is for painting and the line is only read):

- **Another** draws another start: never the space the piece is in. One undo
  step.
- **Plain** puts the plate back as it always was, takes the start's reverb off
  and switches the EQ and compressor off. The key and the seed stay. One undo
  step. The line then reads `A plain start` and offers `Draw a start`.

The draw a new piece opens on is no undo step: there is nothing before it.

On a field too narrow for one row (a phone, a wide browser pane) the two
buttons go under the sentence and a sentence still too long breaks, so the
line is never wider than the field. Under a finger the buttons are 30 px tall.

An agent has both as `set_start`, which also takes a space and a size. With
strokes on the field it changes only the space unless told `all`: the key and
the seed are the piece's by then.

## A hosted reverb (desktop app)

About one start in four lands on a hosted plug-in instead, where there is one:
ValhallaVintageVerb, ValhallaRoom or ValhallaPlate, by the name the host
reports. No other plug-in is ever loaded for a start. The app looks at each of
the three once, when audio first runs, to find its Mix parameter, and keeps
that in the browser's storage (`ambient-live:start-plugins`); one with no Mix
is left out. Only Mix is set, from 20% (small) to 36% (large); the rest is the
plug-in's own default.

The piece the app opens on is drawn before the host has said which plug-ins
are here. Once it has, that piece gets its one draw in four, and where the
draw lands on a hosted reverb the piece moves there with no undo step
(`pages/live/use-opening-start.ts`): at once where the Mix is known from an
earlier visit, a moment later on the first visit, and not at all after 15
seconds. Only the piece as it opened moves. After Another, Plain, an undo, a
new piece or anything painted it is someone's, and stays as it is.

Opened where the plug-in is missing, the piece plays with a stand-in that
passes the sound through: dry on the Master, never silent. The plate is at 0
and can be turned up.

## Loudness

A start may not make a piece loud. Two measures in `piece-start.test.ts`, both
on the real modules, and both with the limiter's Auto gain left off: it brings
any mix up to the ceiling, which would make up exactly what is measured here
(what a space and the tools do to the level in front of it):

- **A held pad.** Painted pads and drones are held, and a long reverb fills up
  under a held sound in a way a phrase of short notes does not show. Ten
  seconds of a held chord go through every space at five sizes: what comes out
  is never more than 1.5 dB over what went in, and never more than 3.5 dB over
  the plain start (which is the plate at its own mix, about 2 dB under what
  went in).
- **A phrase.** Every space at its small, middle and large setting is held to
  what the factory chains are held to (`CHAIN_LIMITS`), and closer: within
  4 dB of the dry phrase, peaks under -6 dBFS.

How far a space is mixed in does little to the level (as the reverb comes up
the dry sound goes down); a reverb that rings up does. Wash is a Freeverb, and
with its room at the top its combs ring on single low notes: its first largest
setting came out 9 LU over the plain start on one piece. Its largest setting
now stays under the top of the room (size 0.78, decay 8 s) and is mixed in
less than its small one (25% small, 20% large).

In the built app (headless Chromium, three painted factory sounds, a one-pass
export of each space small and large, `/mnt/project-files/ambient-live/start/check.mjs`):
every start between 2.6 LU under and 0.2 LU over the same piece with no reverb
at all, true peaks under -4 dBTP; the plain start 2.0 to 2.5 LU under (measured
before the limiter had Auto gain; with it on, every export is brought to the
ceiling, so those differences are no longer in the file). The
factory sounds are rendered in the piece's key, so the largest Hall, Wash,
Expanse and Shimmer were also exported in seven keys (`keys.mjs` there): from
0.9 LU under to 1.3 LU over dry.

A hosted plug-in cannot be rendered in a test; its Mix range is what keeps it
in bounds.

## For a run that has to repeat

A start drawn by chance makes two runs differ. Three places ask for the plain
piece instead (the limiter alone on the Master, C major, seed 1):

| | |
|---|---|
| The unit tests | `test/setup.ts` takes chance away; a test of the start hands its own numbers in (`setStartChance`). |
| A page driven by a script | Set `ambient-live.start` to `plain` in the browser's storage before the page's script runs. `script/perf/rig.mjs` does unless told `plain: false`. |
| The desktop app | Launch it with `AMBIENT_LIVE_START=plain`. The desktop test does. |

None of these is a setting of the app.
