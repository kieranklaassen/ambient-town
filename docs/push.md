# Ableton Push 2 and Push 3

An Ableton Push plugged in over USB plays and controls Ambient Town the way
it does Live: the pads play the instrument in the key of the arrangement and
light the scale, the eight encoders turn whatever the display shows above
them, the buttons around the display pick devices, channels and chords, and
the display itself shows names, values and bars in the app's own look.

Nothing here has run on a real Push yet. It is written from Ableton's
published interface manual and checked against a stand-in device that speaks
the same protocol (see "What has been checked" at the end). The first thing
to do with a real one is plug it in and say what is off.

## Is Push open?

Push 2's is. Ableton publishes the "Push 2 MIDI and Display Interface
Manual" at <https://github.com/Ableton/push-interface>: every pad, button and
encoder as a MIDI message, the sysex commands for colours, pressure and the
touch strip, and the USB format of the display. That manual is Ableton's
(all rights reserved): the code is written from it and links to it, and does
not copy it.

Push 3 has no such manual. In controller mode it speaks Push 2's protocol
with a few additions (its own USB product id, some new buttons, the jog
wheel, MPE). Those come from open-source drivers that already run on Push 3
and are marked so in the code (`@kieranklaassen/live-mix`, `docs/push.md`
there).

## Where it works

| Where                                            | Pads, buttons, encoders | Pad colours | Display |
| ------------------------------------------------ | ----------------------- | ----------- | ------- |
| Chrome or Edge, on `https` or `localhost`        | yes                     | yes         | yes     |
| The desktop app (`npm run desktop`)              | yes                     | yes         | yes     |
| Firefox                                          | yes                     | yes         | no (no WebUSB) |
| Safari                                           | no (no Web MIDI)        |             |         |
| The try-it page (a Claude artifact)              | no (the host blocks MIDI and USB) | |         |

Two things have to be out of the way first:

- **Quit Ableton Live**, or switch its Push control surface off. Live holds
  the display, and on Windows the MIDI ports too.
- A **Push 3 standalone** has to be in controller mode, on the USB-C port
  that goes to the computer.

On Windows a browser reaches a USB device only through the WinUSB driver.
Whether the driver Ableton installs for the Push display is that one has not
been checked; if **Connect screen** fails there, that is the first suspect.

## Connecting

1. Open the **Keys** channel in the bottom bar. Next to **MIDI** is a
   **Push** block.
2. **Connect Push**. The browser asks for MIDI with sysex the first time
   (sysex is how the pad colours get there). The pads light up.
3. **Connect screen**. The browser shows its USB chooser; pick the Push. In
   the desktop app there is no chooser: the Push that is plugged in is taken.

After that it comes back by itself: when the page opens, and when the cable
goes back in. **Disconnect** gives the Push back its own colours and
settings and stops that. While a Push is connected its ports leave the MIDI
block's list, so a pad is not also played as a plain MIDI key. (Before it is
connected as a Push it is a MIDI keyboard like any other there: the pads
play notes 36 to 99.)

The block shows a small copy of the display and has the one choice that is
also on the device: whether the pads are **Notes** or **Chords**.

## The pads

**Note** (the default): the instrument, in the arrangement's key. Rows are a
fourth apart, as on Push. The root is lit in the accent colour, the other
notes of the scale dimmer, and a pad that sounds is white, wherever that
note is on the grid. **Layout** switches between only the notes of the key
and all twelve (notes outside the key stay dark). **Octave up** and **down**
move the pads; **Accent** plays every pad at full level. How hard a pad is
hit is its level. Pads go through the same router as the keys, so **latch**
and **scale lock** apply.

**Session** (Chords): the top four rows are the chord loop, one row for each
of its four places, with the key's seven chords across in the ring of
thirds the Chords panel uses. A pad puts that chord in that place. The
eighth pad of a row, or the scene button beside it, picks the place edits go
to. The bottom four rows stay notes.

## The display and the eight encoders

The eight buttons above the display and the eight below it do what the
label next to them says. An encoder turns what is written under it; touching
it marks the value, and one touch is one undo step. **Shift** turns finely.
**Page left** and **right** show the next eight parameters when there are
more.

| Page | Button | Above | Encoders | Below |
| ---- | ------ | ----- | -------- | ----- |
| Device | **Device** | The devices of the shown channel: the instrument, each effect, Out | Eight parameters of the picked device | Keys, Strokes, Mic, Master; the eighth turns the effect on and off |
| Mix | **Mix** | Levels, Pans | One painted sound each | The painted sounds: a press picks one |
| Chords | **Clip**, or **Session** | Play, Hold, Drift, New, Another | Feel, Rhythm, Length, Octave, Colour, the picked chord | The four chords by name; the chord before and after on the ring |
| Scale | **Scale** | In key, and six roots | Scale, Root, Pad octave | Lock keys, and the other six roots |

**Device** and **Mix** also switch the bottom bar on screen between Chain
and Mix. **Master** shows the master channel, and again goes back.

## The rest of the device

| Control | Does |
| ------- | ---- |
| **Play** | Play and stop; with Shift, pause and continue |
| **Record** | Records the live input onto the field, like the red dot |
| **Undo** | Undo; with Shift, redo |
| **Delete**, **Duplicate** | The selected stroke |
| **Repeat** | Latch |
| **Stop Clip** | Stops the chords and lets go of latched notes |
| **Mute**, **Solo** | The picked sound |
| Arrows left and right | Move the playhead 2 s; with Shift, half a second |
| Tempo encoder (Push 2), jog wheel (Push 3) | Move the playhead, half a second a click |
| Master encoder | Master gain |
| Touch strip | Reverb mix, with its LEDs as a bar |
| Sustain pedal | Holds what the pads and keys play while it is down |

## For an agent

`get_push` says whether a Push is connected and reads back what its display
shows; `set_push` connects and disconnects it and sets pads, page, layout,
octave and accent. Everything a hand does on the device goes through the
functions the other tools call, so an agent and a Push can work the same
session.

## How it is built

- `@kieranklaassen/live-mix` has the device: `PushDevice` (MIDI in and out,
  LEDs, palette, touch strip), `PushDisplay` (frames over WebUSB),
  `pushPadPitches` (the note layouts) and `VirtualPush`, the stand-in.
- `app/frontend/push/script.ts` is what a Push means in this app: it reads
  the page as it stands and turns events into the page's own functions.
  `devices.ts` lists what each channel offers the encoders, `screen.ts` draws
  the display, `colors.ts` holds the LED and screen colours, and
  `connection.ts` finds the device, keeps it lit 25 times a second and sends
  the display a picture when what it shows changed.
- `app/frontend/pages/live/push-panel.tsx` is the block, `use-push.ts` the
  hook, `app/frontend/agent/tools/push.ts` the tools.
- `desktop/main.mjs` lets the page have MIDI with sysex and the USB device
  of a Push, and nothing else over USB.

## What has been checked, and what has not

Checked, without a Push:

- The message tables and the display's pixel format against the examples the
  manual prints (live-mix's tests).
- The script, the connection, the block and the tools against `VirtualPush`
  (`app/frontend/push/*.test.ts`, `app/frontend/test/push-panel.test.tsx`).
  The stand-in refuses anything outside the documented protocol, and every
  test ends by asserting it refused nothing.
- The built page in headless Chromium with the stand-in in place of the
  browser's MIDI and USB, as a Push 2 and as a Push 3: connect, take the
  display, play pads into the real engine (sound at the output), turn
  encoders, switch pages, start the chords, play and stop, disconnect; and a
  stand-in MIDI keyboard beside it, with its pedal. The pictures the stand-in
  decoded from the display frames are how the screen layout was looked at.

Not checked:

- Any of it on a real Push. The stand-in is written from the same reading of
  the manual as the driver, so a misreading would pass both.
- Push 3 in particular: its port names, its extra buttons and the jog wheel
  are from other drivers, not from Ableton.
- The LED colours. They are picked by number; how they look on the pads next
  to each other is for eyes.
- How the encoders feel (280 steps for a full turn of a parameter, 16 a step
  for a choice) and pad sensitivity.
- The desktop app's USB pick, beyond its test that the page has WebUSB there.
- The Push and the MIDI block side by side on a real browser. Each asks for
  MIDI by itself and counts on getting port objects of its own, as the Web
  MIDI specification says a request does. If a browser shared them, the MIDI
  block letting go of the Push's ports would cut the Push off: pads dead
  right after **Connect Push** with MIDI connected would be that.
- Windows, and Linux outside a test.
