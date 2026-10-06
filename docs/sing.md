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

On a page 1439 px wide or narrower the panel gives way so that the Mic chain
fits beside the mix at 1280: it is 220 px wide in place of 380, and its mode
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

## On a phone

Sing is where it is everywhere, and a phone gets there by presses: the app
opens in focus mode, so **Leave**, the bottom bar's **Mix** row, **Chain** on
the Mic strip, then a swipe along the chain past Input to **Record**. On its
side a phone shows Record without the swipe. A press anywhere in a Record
panel that the edge of the bar cuts brings the whole panel into the bar.

What is different under a finger (`(pointer: coarse)`):

- **Sing** and **Keep** share the first row, which is two cells tall (40 px),
  with what Sing is doing between them. Voice, Hits, Snap and + Voice share
  the row under it, a cell tall, each a quarter of the panel wide.
- The microphone is asked for with **echo cancelling**, and with the rest of
  the browser's voice processing off. A phone's speaker stands beside its
  microphone: without it the instrument that a sung note plays is heard by
  the microphone, read as that same note, and held for as long as it rings.
  This is for every use of the live input on a touch screen, not Sing alone.
  It is the default and there is no switch for it: with headphones on a
  phone the echo cancelling is not needed, and still on.
- A microphone that is refused says what to do there: load the page again
  and allow it when asked, or allow the browser the microphone in the
  device's settings. A browser that has no microphone to ask for (a page not
  on https, a page shown inside another app) says to open the page in the
  phone's own browser.

What was there already and is relied on: the sound starts on the first press
anywhere (`use-audio-start.ts`: every press asks a context that is not
running to run, and so does coming back to the page, which is what a phone
needs after a call, a screen lock or another app has interrupted it); the
microphone is asked for from the press on Sing; Sing's capture is told which
frames it missed and drops what it had half heard.

How long a pitch has to stay put before it is a note is counted in seconds
(`SING_SETTLE_SEC`), so it is the same whether the device runs at 44.1 kHz,
48 kHz, or the 16 kHz of a headset over the air.

Assumed, from what is written about Safari on iOS and not from a phone:
that it gives a page an `AudioWorklet` and `getUserMedia` (iOS 14.5 on, over
https), honours `echoCancellation`, ignores the `latency` constraint it does
not know, and reports an interrupted context through `statechange`.

Nobody has tried any of this on a phone. `sing-phone-check.mjs` with the
project's files walks the whole way in headless Chromium at 390 × 844 and
844 × 390 with touch, a phone's user agent and a stand-in microphone: the
taps and the swipe, the notes heard, the instrument sounding, Keep making
its takes, the boxes of the panel, the refusal read whole. That is Chromium
at the size of a phone, not Safari. It cannot show: what the phone's speaker
does once the microphone is open (quiet, or the earpiece); how much of the
instrument the echo cancelling leaves, and what it does to a sung pitch;
how late the notes come; whether the microphone comes back after a call or
a lock without Sing being pressed again; a headset over the air.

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
