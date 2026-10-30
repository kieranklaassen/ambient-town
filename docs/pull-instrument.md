# Pull instrument

Make an instrument out of a recording you already have: a take of someone
playing, a file from a folder, a sound you made. Its notes and hits are
found and named, you keep the ones you want, and they become an instrument
under the keys.

## Where it is

**Pull instrument** in a sound's menu: a right-click on its row in the
browser, whichever list it is in, or on a stroke of it, where it is under
Sound and opens the stroke's whole sound. The menu key opens the picked
row's menu, and a finger, which has no right-click, has a **⋯** cell on the
row and a rest on a stroke. **Find** has "Pull instrument" for the sound in
hand: the selected stroke's, or else the brush's. It was a ♪ cell on the
rows under Made, Local and Takes until it moved into the menu; a key or pad
that was mapped to that cell opens the window for the sound in hand.

It opens the sound in a window over the page. The sound itself is never
changed, and nothing is in the piece until Make instrument.

- **The wave**, from the sound's start to its end, with every moment that
  was found marked on it: a **note**, named for its key (`C3`), in a solid
  frame, or a **hit**, a sound with a start and an end and no steady pitch,
  in a dashed one. `1×`, `4×` and `16×` widen the wave.
- **Press a moment to hear it; press it again to keep it.** A kept moment
  is filled. The same two presses let it go again. A press on another
  moment hears that one and keeps nothing.
- **Keep all notes** keeps every note at once; hits are kept one by one.
  **None** lets everything go.
- **Kept notes land on their keys.** Each is tuned by the cents it was off.
  Two kept notes of one key take turns each time the key is played, or, if
  they are more than 9 dB apart in level, become a soft and a loud velocity
  layer.
- **Kept hits land on keys of their own**, one each, in the order they
  sound: the first on the key **Hits from** names (C1 to begin with), the
  next on the keys above, passing over a key that a kept note has. A hit
  plays at its own pitch whatever its key, and its mark then reads that key.
- **The readout** counts the notes and hits found, how many are kept, and
  the memory they take of the Zone Sampler's 61 MB. A moment that would not
  fit is not kept, and the readout says so.
- **Name**, then **Make instrument**: the instrument goes into **Your
  instruments** at the head of the browser's Presets and under the keys
  (`docs/made-instruments.md`), its sounds become one take under Takes, and
  the window shuts. Left empty, the name is the sound's with "instrument".
  Each note reaches halfway to its neighbours and the ends to the ends of
  the keyboard, stopping short of a key that holds a hit.
- **Close**, Esc or a press on the dimmed page shuts the window and makes
  nothing.

## What it finds, and what it does not

It finds moments the way Instrument catches notes played live
(`docs/sample-instrument.md`, "How a note is caught"): a rise out of the
quiet, or a jump while a note still rings, to the dying away or the next
moment. So it suits a recording of single notes and single hits with a
little air between them.

It does not separate notes that sound together: a chord is one moment, and
has no single pitch, so it is marked a hit. It does not find notes inside a
legato line that never dips. A sound of up to 600 s is opened; at most 512
moments are marked.

## In the Mac app

The same. **Local** there is a folder of this computer, so a folder of
recordings can be gone through one sound at a time.

## For agents

`pull_instrument`: it opens a sound, reports the moments, keeps and lets go
by id, and makes the instrument. An agent cannot hear the moments.

## Where the code is

`audio/note-catcher.ts` (`catchNotes`), `audio/instrument-zones.ts`,
`pages/live/use-pull-instrument.ts`, `pages/live/pull-window.tsx`.
`pull-check.mjs` with the project's files runs it in the built app on a
take of a stand-in microphone.
