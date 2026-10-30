# Instrument: sample an instrument

Play the notes of an instrument one at a time into the live input, and you
have an instrument: each note is caught, named for its key and laid over
the keyboard, and **Stop** puts the result under the keys.

## Where it is

**Instrument**, the last cell of the Record panel in the Mic chain
(`docs/sing.md` has the panel). On a page narrower than 1440 px the ways of
recording are one picker, and Instrument is in its list.

- **Record** starts listening to the live input, and opens it if it is off,
  as Record does elsewhere: the browser may ask for the microphone. A new
  recording starts with nothing caught. The cell then reads **Stop**.
- Play. Any note, in any order, one at a time. Beside the cell the last
  note caught is named, with how far off its key it was (`C3 −7 cents`) and
  how many keys are sampled. **×** lets that last note go: a wrong note, or
  a noise taken for one.
- **Replace / Take turns** is what a key played a second time does.
  **Replace**: the new take is the key's sound, so a note can be played over
  until it is right. **Take turns**: the takes are kept side by side, up to
  four, and the key plays the next one each time it is struck (round robin).
- **Next key** is the only time the app asks for anything. A press names
  the key that would be the most use to play next, rings it, and marks it
  on the keyboard; the cell reads **Play C5**. Octaves of the first note you
  played come first, then its fifths, then the middle of the widest gap,
  between C2 and C6. Play it, or play something else: every note is taken
  either way. With nothing sampled it asks for middle C.
- **The keyboard**, C1 to C7: a lit key was sampled, and the band under the
  keys shows how far each one reaches. A sampled key reaches halfway to its
  neighbours, and the lowest and highest to the ends of the keyboard, so
  every key plays something from the first note on.
- **Name** is what the instrument will be called. Left empty it is
  `Instrument`, with a number if that is taken.
- Beside the name, **the memory** the notes take of the Zone Sampler's
  61 MB (`1.0 of 61.0 MB`). When it is full no more notes are taken.
- **Stop** makes the instrument: it goes to the head of the browser's
  Presets, under **Made** (`docs/made-instruments.md`), and under the
  keys, in one undo step for the keys' instrument. Its sounds are one take
  under Takes, named as the instrument is. With nothing caught, nothing is
  made, and a note says so.

## How a note is caught

- **Its start** is where the level rises out of the room: 15 dB above the
  room's steady level, which is followed slowly, and never below −50 dB. A
  note struck while the last one still rings starts where the level jumps
  by 6 dB within a tenth of a second, and the ringing note ends there. Eight
  milliseconds before the rise are kept, so the attack is whole.
- **Its end** is where it has died away, 45 dB under its loudest, or the
  next note, or ten seconds. The last fiftieth of a second is faded out.
- **Its pitch** is read by the pitch tracker Sing uses (`audio/pitch.ts`),
  over the note's sounding part, from B0 to C8. The note goes on the nearest
  key and is tuned by the cents it was off, so a string a little flat plays
  in tune.
- **A sound without a steady pitch** (a knock, a breath, two notes at once)
  is let go and counted; the memory figure's info text says how many.
  Something shorter than 80 ms is a click, and let go.
- **Soft and loud.** Two takes of one key more than 9 dB apart are kept
  both, whatever the switch says: they become velocity layers, the soft take
  for soft playing and the loud one for loud. A key has at most three.

What it cannot do: chords, or two notes sounding at once, have no single
pitch and are let go; a slow swell that rises more than 6 dB late in the
note can be taken for two notes. It listens to the live input as takes
are recorded from it: with the input's effects where the Input tab's
**A take keeps** is on **With effects**, without them otherwise.

While **Next key** rings, the input is passed over for 1.4 s, so the ring
coming back through the microphone is not taken for a note.

## In the Mac app

The same, and the input can be any channel of an audio interface, which is
how an instrument is best recorded. Plug-ins on the input are in what is
caught only where the Input tab's **A take keeps** is on **With effects**.

## For agents

`sample_instrument`. An agent starts it only over a live input the person
has already switched on: it never opens the microphone. It cannot hear the
notes; it can read which keys are sampled and ask for the next one.

## Where the code is

`audio/note-catcher.ts` (starts, ends, pitch), `audio/instrument-zones.ts`
(which takes are kept, the zones, the next useful key),
`pages/live/use-sample-instrument.ts`, `pages/live/record-instrument.tsx`.
`instrument-check.mjs` with the project's files runs it in the built app
on a stand-in microphone and reads the pitch of the keys it made.
