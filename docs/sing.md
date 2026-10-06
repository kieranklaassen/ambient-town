# Sing it in: notes or hits from the voice

Hum, whistle or sing into the live input and the line becomes notes on the
loaded instrument. Switch to hits and mouth sounds become short slices of
your own voice, on the grid. Either is kept as paint the way Keep keeps what
was played.

## Where it is

The **Record** panel in the device strip, beside **Input** on the Mic
channel. The panel has a row of mode cells, one for each way of recording
(one picker on a narrow screen), and under it the controls of the way that
is picked; **Sing** is the first. Picking another cell only shows that way:
Sing goes on listening, with a mark on its cell. A way joins the panel by an
entry in `pages/live/record-modes.ts` and files of its own.

On a page 1365 px wide or narrower the panel gives way so that the Mic chain
fits beside the mix at 1280: it is 220 px wide in place of 300, and its mode
cells are the one picker. A note that says why a way did nothing stands over
all of that way's controls under the cells until its Close cell shuts it, so it is read whole
(`record-mode-note.tsx`; `layout-check.mjs` with the project's files
measures both).

- **Sing** switches listening on and off. On, it asks for the live input if
  it is not on yet. Nothing else opens the microphone: Keep never does.
- **Voice** and **Hits** choose what is listened for.
- **Snap** takes each note to the piece's key (the Key in the header), and
  each hit to the nearest quarter of a beat. Off, a note is the nearest key
  of the keyboard and a hit stays where it fell.
- **+ Voice** keeps the voice itself beside the notes, as an Input take.
- **Keep** keeps what was sung in the last pass of the loop.

The display shows the last six seconds: the pitch as a thin line, each note
as a bar once it has settled, each hit as a tick at one of three heights.
Under it the panel says what the voice plays.

Wear headphones. With speakers, the instrument is heard by the microphone
and sung back in.

## Voice

The pitch is read about 86 times a second (`app/frontend/audio/pitch.ts`,
between 70 and 2500 Hz). A note begins when the pitch has stayed within
half a semitone for about 60 ms, holds through vibrato and small drift, and
ends when the voice has stopped for about 60 ms
(`app/frontend/audio/sing-notes.ts`). A slide between two notes is nobody's
note.

Each note plays the instrument live, so it is heard, drawn on the field as a
ghost with its notes, and held by Keep's buffer as keys playing. **Keep** in
the panel makes it a `Keys N` take. The instrument comes in a moment after
the voice, because the pitch has to settle first; the kept stroke is moved
earlier by that much, so it lands where the line was sung.

## Hits

Each mouth sound is found as an onset and sorted by how bright it is: low
under 800 Hz, high from 3200 Hz, mid between
(`app/frontend/audio/sing-hits.ts`). Nothing plays as it is sung. **Keep**
cuts a short slice of the voice at each hit (0.18 s low, 0.11 s mid, 0.06 s
high, each faded out), sets the slices in silence where the hits fell or on
the grid, and keeps the phrase as one take, `Hits N`, with its stroke where
it was sung.

## What is and is not saved

A kept phrase is a take and a stroke like any other, so it is saved, undone
and exported as they are. The piece carries nothing new. Mode, Snap and
+ Voice are remembered in the browser (`ambient-live.sing`); Sing itself is
off whenever the app opens.

An agent has `set_sing` and `keep_sung`, and `set_record_mode` for the cells.

## What was checked

Unit tests beside each module, and a headless run with a stand-in microphone
(a hummed line with one flat note; thumps, hisses and clicks): the notes
heard, where the kept stroke lands, what it plays, six slices on the grid.

Not checked: nobody has listened to it or sung into it. The thresholds were
set against synthetic tones and noise, not a voice in a room.
