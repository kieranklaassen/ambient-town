# Grains

Open any sound as a wave, press a spot of it, and small grains of the sound
play from there for as long as it is pressed. The keys set their pitch. Keep
makes what was heard a take; Instrument puts the sound under the keys.

## Where it is

The **Record** panel in the device strip, beside **Input** on the Mic
channel: the **Grains** cell of its mode cells (`docs/sing.md` says how the
panel is laid out).

- **Open** opens a sound as the wave: the sound of the selected stroke, with
  the spot where the stroke begins in it, or else the sound in hand in the
  browser. So any sample, take or stroke can be opened. Selecting a stroke
  may bring up that stroke's own chain; the Mic chain has the panel.
- **The wave** is the sound from its start on the left to its end on the
  right. Press a spot and grains play from there; drag and they follow. The
  line is the spot, and the marks on it are the grains as they sound. With
  the wave in focus the left and right arrows move the spot and play it, and
  Space or Enter plays it where it is.
- **Hold** keeps the grains sounding after the press is let go, so the hands
  are free. Switching it off lets them go.
- **Size** is how long a grain lasts (10 to 2000 ms, 180 at first), **Spray**
  how far from the spot a grain may start (0 to 1, 0.15 at first), **Dens**
  how many overlap (1 to 16, 8 at first). Each is typed or dragged, and heard
  at once.
- **The keys** set the pitch: C4 (note 60) is the sound at its own pitch.
  While grains sound a key is theirs and does not play the instrument; while
  none do, a key plays the instrument as ever and the next press takes its
  pitch. The readout beside the sound's name says the pitch.
- **Scrub** makes the wave a reel dragged under the hand instead of a
  place grains are taken from (`docs/scrub.md`).
- **Keep** lays what was heard on the field: a take, `Grains 1`, with its
  stroke where the first press was, as long as it sounded and at most one
  pass of the loop. Presses with less than two seconds between them are one
  phrase. One undo step.
- **Instrument** puts the Grain instrument under the keys on this spot, Size,
  Spray and Density, playing the open sound, which becomes the sound in
  hand. One undo step takes the instrument back.

## What it stands on

The engine's **Grain** instrument (`grain-synth` in the pinned live-mix),
loaded with the open sound, with Position on the spot and Scan at 0 so it
stands still there, played with one note (`grainParams` in
`pages/live/use-grains.ts`). No new signal processing was written. The
device does not say where its grains are, so the marks on the wave are
worked out from the same settings by the device's own rules
(`audio/grain-picture.ts`): they show how wide and how thick the cloud is,
not the very grains that sound. They are drawn straight onto the page each
frame, outside React.

The device is the engine's own (`LiveEngine.recordVoice`,
`audio/record-voice.ts`), as Freeze's is: not in the arrangement, straight
into the master, with a capture of its own that Keep cuts the phrase from.

## What is and is not saved

A kept phrase is a take and a stroke like any other, and Instrument is the
ordinary change of instrument. Beyond those the piece carries nothing new:
not the open sound, the spot or the pitch. Hold and the three settings are
remembered in the browser (`ambient-live.grains`).

An agent has `open_grains`, `play_grains` (`on` true plays until `on`
false) and `keep_grains` (`as` "instrument" for Instrument).

## What was checked

Unit tests beside each module, and a headless run on the built app
(`grains-check.mjs` with the project's files, 45 checks): a take of a sine
was opened and played from a spot by the agent, the pointer and Space; it
sounded at its own pitch, an octave up at pitch 72, and at the pitch of a
key played while it sounded; one short grain at a time left gaps; Hold kept
it sounding; let go it died away; kept, the stroke lay where the press was;
a stroke's sound opened with the spot where the stroke begins; Instrument
put the Grain instrument under the keys and a key played the sound; the
stored piece was the same before and during play.

Not checked: nobody has listened to it. The sound opened was a sine: what
the grains make of a recording is not known from this. No touch screen. The
marks were checked to be drawn and to move, not to match the grains heard.
