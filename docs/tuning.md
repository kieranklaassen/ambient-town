# Tuning

Each piece has a tuning, picked beside its key and scale. **Equal** is how
every piece has always sounded, and it is still the default for every piece,
new or old. The other eight move the keys away from equal temperament, each
in its own way, and every one of them is set on the piece's root.

| Tuning | What it does | What it suits |
|---|---|---|
| Equal | Every key equal, A = 440. | Anything; today's sound. |
| By ear | Each new note is pure against the chord that sounds as it starts, the way a cellist or a singer tunes. A note already sounding keeps its pitch when the chord changes, and the root never moves. | Drones and held chords. |
| Just | Pure triads on I, IV and V. | Drones and held chords. |
| Pythagorean | Pure fifths, stacked from the root. | Open fifths and melody. |
| Meantone | Pure major thirds (quarter-comma). | Moving chords. |
| Slendro | A gamelan tuning on the five keys of the major pentatonic. | Its own scale. |
| Pelog | A gamelan tuning on the seven keys of the minor scale. | Its own scale. |
| Rast | The major keys with the third and the seventh a quarter tone flat. | Its own scale. |
| Bayati | The minor keys with the second a quarter tone flat. | Its own scale. |

The pitches themselves are in live-mix's `src/dsp/tuning.ts` (`tuneKey`),
which the keys and the engine's renders both call, so a key cannot sound one
way when it is played and another when it is rendered.

## Where it is

- **The top bar's key control** has a third menu after the key and the scale.
- **The bottom bar's Key group** has the same menu on the key's line.
- **The agent** sets it with `set_play_tools` (`tuning`), the tool that sets
  the key, and its answer names the tuning beside the root and the scale.

Each picker's info entry says what the selected tuning suits.

## What it tunes

Every note the app plays from a key goes through the piece's tuning: the
on-screen and computer keys, MIDI, Push, the chords, Answer's call, the
grains, and the factory, generated and made sounds. A change of tuning is an
undo step, and the sounds that are rendered from notes render again, as they
do on a change of key. Under a tuning other than Equal, a change of root
renders them again too, since the tuning is set on the root.

What does not change:

- **Uploads, takes and the live input** play as they were recorded, as they
  already do on a change of key.
- **The drum kits.** Their keys pick drums, not pitches, so a kit is never
  tuned, on the keys or in a render.
- **Hosted plug-ins and the Felt piano** take whole keys only, so they play
  the nearest key. Teaching them a tuning would take per-note pitch bend or a
  tuning standard in the plug-in host, which is not built.
- **A device's own settings in hertz**, such as a beat rate or a carrier, are
  not retuned. The notes played into it are.
- **The root** keeps its equal-tempered pitch in every tuning, so a drone on
  the root sounds the same whichever tuning is picked.

A note that carries a fraction of its own (a varied stroke's touch, a
detuned note) keeps that fraction on top of its tuned pitch when it is more
than 2.5 cents. A smaller fraction is one of equal temperament's own
corrections (the nudge that lets a steady tone loop whole, or a generated
drone's pure fifth), and the tuning places that note itself. A sung note
between two keys passes through untouched.

### By ear

By ear reads the chord that sounds at the moment a note starts:

- for the keys, MIDI, Push, the agent, Answer and the grains, the chord the
  chord loop plays then (read from the loop's engine as the note starts, so a
  note struck on the beat of a change hears the new chord);
- for a painted factory stroke, the chord that stroke's audio stands on;
- for a generated sound, the chord it was generated on.

The chord's root sits at its Just ratio above the piece's root, so the ii
chord's D is 9/8 above C, the same D that V's fifth reaches. Each note is
then pure above that chord root, except the piece's own root, which never
moves. With no chord playing, By ear sounds the same as Just.

A key held by hand keeps its pitch through a change of chord. So does a note
the chord loop struck in one chord and strikes again in the next, whether the
feel's gate ended it before the change or not, so the two notes IV and ii
share do not jump by a comma. It keeps it only while the piece stays in the
same tuning on the same root; after a change of either it is tuned afresh.

### Slendro, Pelog, Rast and Bayati

Picking one of these also sets the scale lock, in the same undo step: Slendro
to the major pentatonic, Pelog and Bayati to minor, Rast to major. The root
stays. Picking another scale afterwards keeps the tuning.

The chords are drawn from a seven-note mode, so some of their notes fall
outside slendro's five or pelog's seven. Such a key sounds at the nearest
tone of the set. Each gamelan tuning is one representative set of tones; real
gamelans differ from one ensemble to the next.

## What a piece carries

The tuning is its own entry, `meta.tuning`, as `{ name }`. A piece in Equal
has no entry at all, so it saves byte for byte as it always did. The entry is
apart from `meta.key`, which a change of key rewrites as exactly the root and
the scale.

A build from before tuning opens a tuned piece and plays it in Equal. It will
not pair as a station with a build that has tuning, because `STATION_COMPAT`
went from 8 to 9.

## What has been checked, and where

In a Linux container, on 30 October 2026:

- **The sums.** live-mix's `src/dsp/__tests__/tuning.test.ts` checks every
  tuning's twelve keys against its ratios or cents, the root left where it
  is, By ear over each chord, the gamelan sets' nearest tone and a note's own
  fraction riding on top. Its `tuned-render.test.ts` measures a rendered
  organ: the third over C in Just sits within 2 cents of 5/4, where Equal's
  is 14 cents wide, and a kit, the Felt piano, a sound made from it and a
  render in Equal come out sample for sample as before.
- **The app's tests.** On a fresh `npm ci` of the pin, live-mix
  `d0f6e4e` (the merge of its tuning change): `npm test` passed 545 files and
  13,414 tests and exited 0, and `npm run check` and `npm run standalone`
  passed. The plug-in host was not built here: the container has no X11
  headers for it. live-mix's own checks built it on macOS and on Ubuntu at the
  head of that change, which touched no file of the host.
- **Heard in headless Chromium**, on the standalone build, through the
  agent's `listen` with a sine on the keys playing C4 and E4
  (`/mnt/project-files/ambient-live/tuning/check-tuning.mjs`). The E sat this
  many cents over the C: Equal 399.9, Just 386.1, By ear with no chord
  playing 386.1, Pythagorean 407.7, Slendro 473.9, Rast 349.8, each within
  0.2 cents of its sum. The piece saved `meta.tuning` as `{ name: "just" }`,
  opened again in Just after a reload, and saved no entry in Equal.
- **The width.** From 1000 to 1640 pixels the header's menu (90 pixels) and
  the bottom bar's (54 pixels) are drawn whole, overlap no other control,
  and the page does not scroll sideways.

Not tried: listening on a Mac, through a real sound card or in the Mac app;
By ear following a playing chord loop in the browser (the chord engine's
and the bounce's tests cover it, at each feel's gate); Answer and the grains
in the tuning, which no test drives either; Push and MIDI hardware; a station pairing between builds
with the old and the new compat number.
