# Tuning

A tuning says where each of the twelve keys lies. Each piece has one, and any
instrument in it can have one of its own. **Equal** is how every piece has
always sounded, and it is still the default for every piece, new or old. The
other twenty-three move the keys away from equal temperament, each in its own
way, from a **root**: the note that stays where it is.

| Kind | Tuning | What one hears, and what it is for |
|---|---|---|
| Everyday | Equal | Twelve even steps, A = 440. Every key and chord is as good as any other. |
| | By ear | Each new note is pure against the chord that sounds as it starts, the way singers tune. For slow chords that change. |
| Pure | Just | Pure fifths and thirds above the root. For drones, and pieces that stay at home. |
| | Pythagorean | Pure fifths alone, with wide, bright thirds. For open fifths and single lines. |
| | Long piano | Pure thirds and fifths with a flat seventh two pure fourths up. For a piano that rings long. |
| | Sevens | Threes and sevens alone, with no pure major third. A run up the keys turns back twice. For long tones and clusters. |
| | Neutral | Thirds, sixths and sevenths between major and minor. For slow melodies. |
| From the overtones | Overtones | Each key is an overtone of one low root. For bright chords over a drone. |
| | Undertones | The same upside down. For low pads and bells. |
| | Blue | A flat third, fifth and seventh beside a pure major third. For riffs and seventh chords. |
| Old keyboards | Meantone | Pure major thirds, for slightly narrow fifths. For chords in keys near the root. |
| | Old organ | Every key can be played and each has a colour. For organs and pieces that wander. |
| | Sixth comma | About half way from Meantone to Equal. |
| | Third comma | Pure minor thirds. For soft minor chords near the root. |
| Other steps | Five equal, Seven equal | Five or seven even steps, on the keys of a major pentatonic and of a major scale. |
| | Slendro, Pelog | Five and seven steps of a gamelan, on a major pentatonic and a minor scale. |
| Maqam and dastgah | Rast, Bayati, Hijaz, Saba, Sikah, Shur | Melodic scales with their quarter tones. For a line over a drone. |

Each gamelan, maqam and dastgah tuning is one representative set of tones.
Real ensembles and players differ, and the list says so of each.

The pitches themselves are in live-mix's `src/dsp/tuning.ts` (`tuneKey`),
which the keys and the engine's renders both call, so a key cannot sound one
way when it is played and another when it is rendered. The names, the line on
each and the scale one is laid on are the engine's too (`KEY_TUNING_LABELS`,
`KEY_TUNING_NOTES`, `KEY_TUNING_SCALES`). The kinds are the app's
(`TUNING_KINDS` in `pages/live/tuning-info.ts`), and a tuning that comes with a
newer engine and is in none of them is listed under More.

## Choosing one

A cell says which tuning there is, and a press on it opens the **list of
tunings** (`pages/live/tuning-picker.tsx`). The same list opens from each
place a tuning is chosen:

| Whose | Where |
|---|---|
| The piece's | The top bar, after the key and the scale; Play in the Keys chain, on the key's line |
| The Keys' instrument alone | The Instrument block of the Keys chain, under the presets |
| A painted sound alone | A narrow block at the head of its chain, where the sound plays notes |

- **The list** has every tuning under its kind, with its shape at the row's
  end. A kind in the column, or a word in the search, narrows it. The search
  reads the name, the kind and the line on it: `drone`, `bells`, `organ`.
- **The picture** has the twelve keys from the root up. A dot stands as far
  over or under the line as its key lies above or below Equal, with the cents
  under it. The distance is drawn as its square root, since most tunings move a
  key by less than 20 cents and a few move one by a whole key. A key drawn faint
  is not one of the tuning's own. The pointer, or a finger, on a key says where
  it lies: "E lies 5/4 over C, −14 from Equal".
- **Chord** and **Scale** play it before it is taken, and the picture lights
  each key as it sounds. The play cell of a row plays the chord. They are heard
  on what would be tuned, dry: the instrument under the keys, or the painted
  sound's. **Plain tone** plays them on a held tone with eight overtones, where a
  wide third beats and a pure one stands still. Where an instrument does not
  show a tuning (it plays whole keys, is a kit, a sampler, mostly air or a
  hosted plug-in) the plain tone is what there is.
- **The root** is the key's until another is picked, and an instrument's own
  is the piece's.
- **Return** takes what is under the cursor, a double-click takes a row, and
  Shift and Return take it and leave the list open. Each is one undo step.
  Nothing changes before that.

What is heard here goes through the browser's preview, at its volume, so no
recording, take or export has it. Each phrase is brought to −22 dBFS on
average, or less where its peak would pass that of the other previews
(`audio/tuning-phrase.ts`).

**The agent** lists them with `list_tunings` (the cents of every key, and what
is in which tuning now), sets the piece's, the keys' or a sound's with
`set_tuning`, and plays one for the person with `audition_tuning`.
`set_play_tools` still takes `tuning` beside the key, in one undo step.

## A tuning of one instrument's own

An instrument follows the piece until it is given a tuning, and **As the
piece**, on top of its list, gives that up again. What has its own keeps it
when the piece moves to another. Its root follows the piece's until it is given
one. It never moves the scale of the piece: a painted sound in Rast lies on the
keys of a major scale while the piece stays in minor.

- **On the Keys** it holds for everything that plays them: the computer's keys,
  the glass, MIDI, a Push, the chords, a note maker, Answer, the grains, a held
  note in an export. Another preset or instrument leaves it as it is, unless it
  came with a preset: a preset that was saved with one brings it and takes it
  along when it goes.
- **On a painted sound** every stroke of it is rendered again in it, with its
  variants and the ways it is played. A sound made here whose recipe names a
  tuning says **As it was made** in place of As the piece, since it is in that
  one until it is given its own.
- **Drums** and what has no notes (an upload, a take, weather, effects alone)
  have no cell.
- **What plays whole keys** says so under its cell, once a tuning is on: the
  Felt piano, Thesis and every hosted plug-in play the key nearest a tuned
  pitch.

A phrase kept from the Keys is written as the keys that were struck, so it is
tuned once, in the tuning the sound it becomes is in.

**A finger's bend** starts from the tuned pitch and passes through the tuned
pitch of each key it crosses, and one that settles does so onto a tuned key
([fingers](fingers.md)).

## What it tunes

Every note the app plays from a key goes through the tuning of what plays it, its own or the piece's: the
on-screen and computer keys, MIDI, Push, the chords, Answer's call, the
grains, and the factory, generated and made sounds. A change of tuning is an
undo step, and the sounds that are rendered from notes render again, as they
do on a change of key. Under a tuning other than Equal, a change of root
renders them again too, since the tuning is set on the root.

What does not change:

- **Uploads, takes and the live input** play as they were recorded, as they
  already do on a change of key.
- **The drum kits.** Their keys pick drums, not pitches, so a kit is never
  tuned, on the keys or in a render. Struck Filters is no kit: it is one drum
  tuned to every key, and a tuning holds for it.
- **Hosted plug-ins, the Felt piano and Thesis** take whole keys only, so they
  play the nearest key. Teaching them a tuning would take per-note pitch bend or a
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

### The tunings that are laid on a scale

Five equal, Seven equal, Slendro, Pelog, Rast, Bayati, Sikah and Shur each lie
on the keys of a scale. When the piece takes one, its scale goes there in the
same undo step, and the root stays. Another scale picked afterwards keeps the
tuning. Hijaz and Saba lie on keys that are no scale of the app's, so the scale
is left and the picture shows which keys are theirs.

The chords are drawn from a seven-note mode, so some of their notes fall
outside the five keys of Five equal and Slendro. A key outside a set of steps
sounds at the nearest tone of the set.

## What a piece carries

- `meta.tuning` is the piece's: `{ name }`, and `root` where it is not the
  key's. A piece in Equal has no entry at all, so it saves byte for byte as it
  always did. The entry is apart from `meta.key`, which a change of key rewrites
  as exactly the root and the scale.
- `meta.tunings` has those of one instrument alone, by its track: `synth` for
  the Keys and `brush-<sound id>` for a painted sound, each
  `{ name, root?, preset? }`. With none there is no entry.

A piece from before opens and sounds as it did. `STATION_COMPAT` stays 12, and
12 stands for these words too (`station/compat.test.ts`).

**A piece saved now, on an older build.** One from before the fifteen newer
tunings plays a name it does not know in Equal. It does not read `root`, so the
piece's tuning stands on the key, and it does not read `meta.tunings`, so
everything follows the piece. It keeps both entries as they came, and saving
there loses neither. Picking a tuning for the piece there writes its entry
anew, without the root. A build from before there were tunings plays it all in
Equal.

**The player of a published piece** (`player/piece.ts`) plays each sound in its
own tuning or the piece's. Until now it played sounds made in the app in Equal,
whatever the piece was in.

## What has been checked, and where

In a Linux container, on 26 December 2026, with the engine's branch that has
all twenty-four built into `node_modules`:

- **The sums and the renders.** `audio/own-tuning.test.ts` renders a held sine
  in every tuning and finds it within half a cent of `tuneKey`, in the piece's
  tuning, in a patch's and in one of its own. `audio/tuning-phrase.test.ts`
  finds each pitch of the chords on the plain tone within 3 cents, and holds the level.
- **The list.** `test/tuning-picker.test.tsx` opens it for the piece and for an
  instrument, searches, narrows, hears, sets a root, takes and gives up, and
  finds every control described in each state.
- **Heard in headless Chromium**, on the standalone build, through the agent's
  tools. A sound of one held E was painted in C and cut from the exported loop,
  and the same E was played on the keys and read by `listen`, to about half a
  cent:

  | | Painted, cents from Equal | Keys, cents from Equal |
  |---|---|---|
  | All in Equal | 0.0 | −0.1 |
  | The sound in Just, the keys in Rast | −13.7 | −50.2 |
  | The piece then moved to Pythagorean | −13.7 | −50.2 |
  | Both as the piece again | +7.8 | +7.7 |
  | The piece's root on E | 0.0 | −0.1 |
  | The sound in Just and the keys in Rast on C, after a reload | −13.7 | −50.2 |

- **The level** of a chord and a scale on the Sine and of the plain tone, on the
  master's meter there: about −15 to −19 dBFS RMS once it sounded, where three
  factory drones and a flute read −10 to −25.
- **Looked at** in Chromium at 1440 by 900, 1024 by 1366 and 390 by 844, dark
  and light, and at 844 by 390 dark. The list was also looked at in the other
  seven color schemes at 1440 by 900.

Not tried since: anyone listening, by ear, to a tuning or to how a preview sits
beside a playing piece; a phone, a tablet, a Mac or the Mac app; MIDI, a Push
or a hosted plug-in with an instrument's own tuning, which go through the note
router the tests cover; two stations with it.

A piece with a tuning of its own for the piece, the Keys and one sound was
opened on the production build from before (pairing number 11) on 26 December
2026, and saved there untouched and again after more work. `meta.tunings` came
back as it was both times.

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
