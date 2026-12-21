# Note makers

A note maker stands between what is played and the instrument. The keys, a
MIDI keyboard, a Push, the chords and a sung note go into it, and the
instrument plays what it writes: a second voice, a mirror of the line, a bass's
chords, a melody over a held chord. The rules are live-mix's (`NOTE_MAKERS`,
its `docs/makers.md`); this says how the app holds one.

## Where it is

- **The Keys chain**, the **Notes** block between Chords and the instrument: a
  list that says **As played** or the maker, the instrument each voice plays, the maker's own panel
  with its presets, a switch and a ×, and **Writes**, a picture of what the
  rule writes of an example in the piece's key.
- **A preset** of the bank or a made one can bring a maker (`Patch.maker`). A
  preset without one takes out the one that is there: a preset is what plays
  the notes, whole. Picking another instrument in the list keeps the maker.
- **An agent** has `list_note_makers` and `set_note_maker`. `save_preset` that
  captures the Keys takes the maker with it.

## What is kept

`score.meta.maker` (`MAKER_META`): the maker's id, its preset, the controls
that were turned over it, the instruments of its voices, and whether it is
off. No key: a maker counts in the key of the piece (`meta.key`), so another
key is the same music moved. A maker this build does not have stays in the
piece as it came, and the notes go straight to the instrument.

A station of an older build would play such a piece without the maker, so it
is one of the words `STATION_COMPAT` stands for (10 since it was added).

## How it plays

`KeysMaker` (`audio/note-maker.ts`) sits in `LiveEngine` in front of the
instrument, after everything that listens to what is *played*: another
station, Grains, Answer and the visuals are told of the keys, not of what is
written from them. Keep and the meters hear what sounds.

- With none, one that is off, one that is not known here, or a kit under the
  keys, every note goes through exactly as it came.
- A change of maker under held keys lets go of what sounded and takes the
  keys into the next one. A swap of the instrument forgets what was down, as
  the engine does.
- A written note is tuned as a key is, against what the keys are tuned to when
  it sounds.
- A level is counted the same on every instrument. The sine core is played
  softer than the others by a constant factor, which is taken out before the
  rule and put back after it.
- A voice with an instrument of its own plays it into the Keys' own strip,
  before the effects. Kits, the sampler, the granular synth, made instruments
  and hosted plug-ins cannot play a voice. One that does not load, or has not
  yet, plays the Keys' instrument.

## In an export

`planNotes` runs the same rule over the whole render (`madeKeyNotes`), and the
offline engine is told the notes ahead of time. A rule that walks on over time
is where it has got to when the piece starts, behind a loop's lead-in, so a
walk is not the same at the two ends of a loop's join.

## What is not there

- A MIDI controller or an LFO cannot be put on a maker's control.
- A maker stands in front of the Keys alone. A painted stroke has its notes
  from its sound; the ways of playing are for those
  ([stroke-ways](stroke-ways.md)).
- The settings of a voice's instrument are the ones it starts on, or those of
  the preset that brought it: the block picks an instrument and no knob of it.

## What has been checked, and where

In vitest: the rule under a hand against the rule in a bounce, the engine on
the library's mocks, the block, the tools. In headless Chromium, in the built
page: each maker put in from the block, its panel and picture drawn, three
notes played through it with no error in the page, a voice given an instrument,
and a reload that keeps both. Nobody has listened to any of it, and no real
keyboard has been played through one.

On the pin these came with (live-mix `6bbc76f`, installed with `npm install`,
on 24 November 2026): `npm test` passed 552 files and 13,485 tests and exited
0, and `npm run check` and `npm run standalone` passed. The Rails tests ran on
Ruby 3.3.6, which is not the app's: 1,052 runs with one error, of
`ScreensControllerTest`, which is on `main` too. `bin/rubocop` found nothing.
Of the desktop tests only `publish.test.mjs` ran, with 55 of 56 passing: the
other reads a desktop package that was not installed. The plug-in host was not
built, for the container has not its headers. Not tried: the Mac app,
Push, a phone, and the live page behind Rails.
