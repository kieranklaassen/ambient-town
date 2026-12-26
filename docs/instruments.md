# Instruments and effects: how they are filed, found and played

The instruments and the effects are the engine's. It gives each a name, a line that says what it is, its
knobs, its plate, and presets and chains in the bank. This page is about the little the app adds: where
each is listed, what it is found by, and what it is given so that it plays well under a hand. A new device
of the engine is in every list by itself, and the tables below are where it is told apart.

## Where each is listed

**An instrument is filed where most of its presets are** (`audio/families.ts`): Pads, Keys, Bass and on to
Drums, the groups the Presets list has. A few are filed by hand (`FILED_BY_HAND`), where a count of presets
puts a thing where nobody looks for it: Three Waves with the basses, Two Gates with the plucked, String
Section, Solo Violin, Solo Viola and Solo Cello with the strings, and Double Bass with the basses.

**An effect** is listed by its kind, which the engine says.

**A kit is not a drum.** Three instruments are kits (`isKitInstrument`, the engine's): each key is another
drum, so a kit is never tuned, the scale does not lock its keys, and a note maker waits. Struck
Filters is listed with the drums and is no kit: it is one drum, tuned to every key. A tuning, the scale and
the note makers hold for it as for a piano.

## What each is found by

A search in a picker, in the Presets and Chains lists and in the agent's lists reads a device's name, its
family, its line, and then the words of `audio/device-words.ts`: what a person types who has no name for the
thing. The words are shown nowhere, and none is a product's or a maker's.

| Typed | Found, among others |
| --- | --- |
| cello, bow | Solo Cello, Bow |
| violin, viola, double bass | Solo Violin, Solo Viola, Double Bass |
| orchestra | String Section, Chamber Strings |
| glass | Glass, Setting Glass, Fingertip |
| ribbon | Ribbon |
| organ | Flame Organ, Glow Organ, Reed Organ |
| strings | Ensemble Poly and the string instruments |
| acid line | Acid Bass, Step Line |
| bongo | Struck Filters, Two Gates |
| drum machine | Drum Kit, Struck Filters |
| console, mixer, desk | Channel Strip and the desks |
| tape echo | Tape Echo, Two Echoes |

In the instrument picker a name goes first, then a family, then a word, then presets. A new device whose own
line does not say what it is gets its words here, and `device-words.test.ts` holds the searches.

## Played by hand

- **A bass lies an octave lower.** Under an instrument of the Bass family the computer's keys and the glass
  begin an octave lower than under any other (`playsLow`), and the octave buttons go on from there. A keyboard
  plugged in plays the keys it has.
- **Voices that join.** Three Waves, Step Line, Ribbon, Fingertip, String Section and the four with one bow
  (Solo Violin, Solo Viola, Solo Cello, Double Bass) slide or join where
  a key goes down while another is held. The app hands them the keys as they are pressed, and joining is the
  instrument's own.
- **Fingers.** The Sine and thirteen instruments hear a finger that stays on its key: bend, press
  and slide, for that note alone ([fingers](fingers.md)). `hearsFingers` (`audio/hears-fingers.ts`) reads it
  from what the engine says of each, the glass goes by it, and an agent sees `fingers` in `get_device`.
- **A preset is heard on notes that show it.** Before one is taken it is played on a phrase. A bass gets a bass
  line, a voice that slides gets a line whose notes overlap, and a drum tuned to every key gets a few keys far
  apart (`PRESET_PHRASES` in `pages/live/instrument-presets.ts`).

### A clock of its own

Four instruments play by themselves while a key is down, at a number of beats a minute that is a knob of
theirs: Step Line and Two Gates have a row of steps, Struck Filters a row of hits, and Ensemble Poly an
arpeggio. The engine tells a device no tempo. So in a piece **counted in bars** the app keeps that knob with
the piece (`audio/own-clock.ts`):

- An instrument that is picked, or a preset of one, comes with its clock at the piece's tempo, or at twice or
  half of it where that is nearer to what the preset has. A slow row stays slow.
- When the tempo moves, a clock that is with it moves in the same step, so one undo takes back both. Tapping,
  Link and an agent's `set_tempo` go the same way.
- A clock turned to any other number is the person's, and is left alone.

In a piece counted in **time** each keeps its own.

What it does not do: the row starts with the first key that is held, so where it falls in the bar is the
player's. A piece that is changed from time to bars leaves the clock as it is until the instrument or a preset
is picked again. An instrument that a note maker plays beside the Keys' own, a sound made of notes, and the
sound a preset is heard by before it is taken keep the preset's clock.

### How loud the Sine is

The Sine's Gain now stands at 0.2 in a new piece, when the Sine is picked, and in its presets
(`audio/key-gain.ts`). It stood at 1, where three notes pressed hard ran past full scale. The figures are in
[fingers](fingers.md#how-loud-the-sine-is).

## Older pieces, and older builds

- **A piece from before** opens as it did. Its Sine says no Gain, and that still means 1. A clock in it stands
  where it was saved.
- **A piece saved now, opened on an earlier build**: the Sine's Gain and a clock are written in the piece as
  knobs that build has too, so they sound the same there. An instrument or effect it does not have stays in
  the piece under its name, with its preset and every setting. The instrument plays nothing there and the
  effect lets its sound through, the panel says it is not in this build, and a save there loses nothing
  (`audio/unknown-devices.ts`).
- **Stations** pair by number (`STATION_COMPAT`, 12). Two builds of 12 both have these instruments and effects,
  the Sine's Gain in the piece, and the clocks that go with the tempo.

## What has been checked, and where

- **By tests in Node**: where each is filed and what each search finds (`families.test.ts`,
  `device-words.test.ts`, `instrument-picker.test.ts`, `effect-picker.test.ts`), the clocks
  (`own-clock.test.ts`), the fingers (`hears-fingers.test.ts`), the phrases (`instrument-presets.test.ts`) and
  the keys of a bass (`keyboard.test.tsx`, `glass-layout.test.ts`).
- **In headless Chromium on Linux**, on the standalone build, each of the nine instruments:
  - **By hand**, in a piece of 96 beats a minute: one computer key, a second joined to it, both let go, then one
    finger slid along the glass with touches sent as a touch screen sends them. All nine sounded. Four and
    a half seconds after the last key what was left was 80 dB or more under full scale, and three and a half
    seconds after the finger 62 dB (Two Gates) to 90. The six that
    join (Three Waves, Step Line, Fingertip, Solo Cello, Two Gates, Ribbon) went from the first pitch to the
    second. The pitch followed the finger on every one, and peaks were between −4.2 and −15.3 dB under full scale.
  - **With the brush**: a sound made on each was painted, taken back, put on again, played, played again after a
    reload at the same level, and exported. Each export had sound, ended at −89 dB or lower and gave no warning.
  - **The clock**: Step Line at 96 went to 120 with the tempo, back to 96 with one undo, and to 120 with redo.
- **How loud** each instrument is on the app's measuring phrase: −29.1 to −20.8 dB at its loudest, where the
  middle of all the instruments is −23.7.
- **The plates** of the nine instruments and nine effects were looked at in the Studio look and in Flat, at
  1440 by 900 and 1024 by 1366, playing, and the effects on two of their presets each at 1440. The instruments
  were looked at on a phone of 390 by 844 as well. The instruments' displays moved while they were played, but
  for Solo Cello, which has none yet. Those of Iron Desk, Valve Desk, Punch Desk and Club Mixer hardly change
  on a held chord.

**Never tried**: a real touch screen, a real controller with a channel for each finger, a MIDI keyboard on any
of the nine, Safari, Link with a second machine, and an earlier build opening a piece saved now (what it does is
read from its code). **Nobody has listened**: what is said here of how something sounds was measured.
