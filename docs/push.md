# Ableton Push 2 and Push 3

An Ableton Push plugged in over USB plays and controls Ambient Town the way
it does Live: the pads play the instrument in the key of the arrangement and
light the scale, or show the paint field with every stroke on it; the eight
encoders turn whatever the display shows above them; the buttons around the
display pick devices, channels, strokes, sounds and sessions; and the display
itself shows names, values, bars and lists in the app's own look. Every
button of the device does something.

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
also on the device: whether the pads are **Notes**, **Chords** or the
**Field**.

Every button of the device has a job. One that has nothing to do right now
says why on the display when it is pressed, and **Learn** (Push 3) or
**Shift** and **Setup** (Push 2) turns on Help: press any button and the
display says what it does, without doing it.

The display is also how the device answers. A press whose result is not on
the page in front of you is said across the title line for a moment: the
stroke a pad or an arrow came to, by name and place; what Undo took back;
why Record did not start; the octave the pads are in; the value the volume
encoder and the touch strip are at; what a shorter piece cut off.

## The pads

**Note** (the default): the instrument, in the arrangement's key. Rows are a
fourth apart, as on Push. The root is lit in the accent colour, the other
notes of the scale dimmer, and a pad that sounds is white, wherever that
note is on the grid. **Layout** switches between only the notes of the key
and all twelve (notes outside the key stay dark). **Octave up** and **down**
move the pads; **Accent** plays every pad at full level. How hard a pad is
hit is its level. Pads go through the same router as the keys, so **latch**
and **scale lock** apply.

**Note** again (Chords): the top four rows are the chord loop, one row for
each of its four places, with the key's seven chords across in the ring of
thirds the Chords panel uses. A pad puts that chord in that place. The
eighth pad of a row, or the scene button beside it, picks the place edits go
to. The bottom four rows stay notes.

**Session** (Field): the pads are the paint field. The whole piece lies
across the eight columns, whatever its length, and the room goes down the
eight rows from the front (top) to the back, three rows of the room to a
pad.

| On the pads | Shows |
| ----------- | ----- |
| A pad in a sound's colour | A stroke of that sound lies under it; dim when the stroke is muted |
| The same, breathing to white | The selected stroke |
| White | What sounds under the playhead, while it plays |
| Dull amber | Something played and not yet kept, where Keep would lay it |
| A faint column | Where the playhead is; red while a take is recorded |

| A press | Does |
| ------- | ---- |
| On a stroke | Selects it and says its name and place; again, the next stroke under that pad |
| On an empty pad | Paints the brush there: a column long, in the rows the pad stands for |
| On dull amber | Keeps that section as a stroke |
| With **Shift** | Sends the playhead to that column |
| With **Delete** held | Deletes the stroke under the pad |
| With **Duplicate** held | Duplicates it, right after itself |

With the field on the pads, **Octave up** and **down** move the selected
stroke a row nearer and further, and **Session** again shows the Piece page.

## The display and the eight encoders

The eight buttons above the display and the eight below it do what the
label next to them says. An encoder turns what is written under it; touching
it marks the value, and one touch is one undo step. **Shift** turns finely.
**Page left** and **right** show the next eight parameters when there are
more; past the last eight of a device they go on to the device beside it.
What a press came to is written across the title line for a moment.

| Page | Button | Above | Encoders | Below |
| ---- | ------ | ----- | -------- | ----- |
| Device | **Device**; again, the next channel | The devices of the shown channel: the instrument, each effect, Out. With **Delete** held, an effect is taken out | Eight parameters of the picked device | Keys, Strokes, Mic, Master; the preset before and after; the eighth turns the effect on and off |
| Mix | **Mix**; again Pans, then Channels | Levels, Pans, Channels | One painted sound each; or keys, mic, strokes, reverb and master | The painted sounds: a press picks one. In Channels, the channel's devices |
| Stroke | **Clip**; again, the next stroke | Mute, Reverse, To playhead, Clear auto, the stroke before and after | Start, Length, Row, Height, Level, Fade in, Fade out, how often it sounds | Its sound as the brush, Its effects, Deselect |
| Chords | **Note** twice | Play, Hold, Drift, New, Another | Feel, Rhythm, Length, Octave, Colour, the picked chord | The four chords by name; the chord before and after on the ring |
| Scale | **Scale** | In key, and six roots | Scale, Root, Pad octave | Lock keys, and the other six roots |
| Piece | **Session display** (Push 3), **Session** twice | Loop, Follow, Link, Reseed, Another, Plain, × 2, Marker | Tempo, Length, Depth, Seed, Comes round, Strokes age, Vibe, Vibe amount; then Zoom, Brush height, Keep hears | Marker before, Marker after, To start, Select, Paint, Erase, Automate, Sketch |
| Browse | **Add**, **Swap** (Push 3); **Browse**, **Add Track**, **Add Device** (Push 2) | Sounds, Presets, Chains, Instruments, Effects, Its presets; Hear; and what the list is for: Lay across, Load, Add | Any of them walks the list, a row every four clicks | The eight rows shown: a press picks one, another does what the list is for |
| Setup | **Setup** | Input on and off, Rec with FX, Measure, Beat light, Keys play, Info view | Input device, Channels, Input level, Monitor, Layers fade, Keep hears, Pad lights, Display | Sessions, Export, Piece |
| Sessions | **Sets** (Push 3), Setup then Sessions | Save, New, Refresh, Open | Any of them walks the list | The sessions shown: a press picks one, another opens it |
| Export | **Convert** | Export | Passes, Shape, Format, Fade out, Fade in, Comes in over | Sessions |

**Device** and **Mix** also switch the bottom bar on screen between Chain
and Mix. **Master** shows the master channel, and again goes back. Scale,
Piece, Browse, Setup, Sessions and Export go back to the page before them
when their button is pressed again.

In the browser, **Sounds** pressed again goes round its tabs (Factory, Made,
Library, Local, Takes), and the row the cursor comes to is the brush. The
factory sounds are in the order of the browser on screen, by kind (drones,
pads and so on), with the kind written over each name; **Shift** and
**Page left** or **right** go to the kind before and after. Presets
and instruments go on the keys and chains and effects on the channel in
view, as the person's own hand: nothing an agent is holding is refused, and
each is one undo step. **Its presets** lists the presets of the device the
encoders are on, and loads the row the cursor comes to.

A new piece, and opening a session over one that is not saved, are asked for
twice: the first press says so on the display, the second within four
seconds does it.

## The rest of the device

| Control | Does |
| ------- | ---- |
| **Play** | Play and stop; with Shift, pause and continue |
| **Record** | Records the live input onto the field from the playhead, and ends the take; with Shift, Keep |
| **Capture** (Push 3) | Keep: what was just played becomes strokes on the field. Lit while there is something to keep |
| **Tap Tempo** | Tapped in time, sets the tempo. Blinks on the beat while the beat light is on |
| **Metronome** | The beat light, on and off: nothing is heard. With Shift, joins and leaves Link |
| **Fixed Length** | Tapped, the loop on and off. Held, the upper buttons set the piece to 1, 2, 4 ... 128 bars. A shorter piece says how many strokes past its end went; Undo brings them back |
| **Double Loop** | Doubles the piece, with everything painted again in the second half |
| **Stop Clip** | Stops the chords, lets go of latched notes, and stops whatever is being listened to in the browser. Lit while there is something to stop |
| **Undo** | Undo, and says what it took back; with Shift, redo |
| **Delete** | The selected stroke or marker. Held: a pad of the field, a scene button, a device button |
| **Duplicate** | The selected stroke. Held: a pad of the field |
| **Quantize** | The selected stroke onto the beat; with Shift, onto the bar. A take or a sample that plays once keeps its length: it is not stretched into a loop |
| **Automate** | The Automate tool on screen, on and off; with Shift, clears the selected stroke's level curve |
| **New** | A new piece (asked twice when this one is not saved); with Shift, another start for this piece |
| **Save** (Push 3) | Saves: in this browser, and over the session's file or saved session where it has one |
| **Mute**, **Solo** | The picked sound |
| **Repeat** | Latch |
| **Accent** | Every pad at full level |
| **Lock** (Push 3) | Scale lock |
| **Select** | The stroke under the playhead; again, the next one there; with Shift, lets go of the selection |
| **User** | MIDI Map on screen, on and off; with Shift, Key Map |
| **Learn** (Push 3) | Help: a button says what it does. On a Push 2, Shift and Setup |
| Arrows left and right | Move the playhead a bar; with Shift, a beat. On a list, a row |
| Arrows up and down | The stroke before and after on the field, said by name. On a list, eight rows |
| D-pad centre (Push 3) | Sends the playhead to the selected stroke; with none, selects the one under the playhead. On a list, Return |
| Scene buttons | Markers 1 to 8: a lit one sends the playhead there, the dim one after them sets the next where the playhead is, and Delete held removes one. Beside the chord grid: the four places, then Play, Hold, Drift, New |
| Tempo encoder | The tempo, a beat a minute a click |
| Swing encoder (Push 2) | The tape: pushed or pulled while it is held, back at its own speed when let go |
| Tempo encoder press (Push 3) | Switches that encoder between the tempo and the tape |
| Jog wheel (Push 3) | Moves the playhead a beat a click; on a list, walks it. Its press sets or removes a marker (on a list, Return); its sides go to the marker before and after (on a list, the tab before and after) |
| Master encoder | Master gain; after its press (Push 3), the level of the live input. The display says which and the value |
| Touch strip | Reverb mix, with its LEDs as a bar; the display says the value |
| Sustain pedal | Holds what the pads and keys play while it is down |
| Second pedal | Record, under a foot |

A button that does one thing tapped and another held (**Delete**,
**Duplicate**, **Fixed Length**) does the tapped thing only when it is let
go within 0.6 seconds with nothing else pressed or turned meanwhile. Held
longer, or with another button, a pad or an encoder used under it, it does
nothing when let go: a hand that hovered has not deleted a stroke.

Push 3 has no Browse button and Push 2 no Add, Swap, Capture, Sets, Save,
Learn, Lock or Session display: every one of those has another way on the
other model, as the tables say. The Push 3 table in live-mix also lists Add
Device, Add Track and Master, which a Push 3 may not have as buttons; they
have jobs here in case it sends them.

## For an agent

`get_push` says whether a Push is connected, reads back what its display
shows (the rows of a list and what it is saying for a moment too), and
lists every button of the device with what it does as the page stands and
whether it is lit. `set_push` connects and disconnects it and sets pads
(notes, chords, field), page, layout, octave, accent, the beat light and the
brightness of its lights. Everything a hand does on the device goes through
the functions the other tools call, so an agent and a Push can work the same
session.

## How it is built

- `@kieranklaassen/live-mix` has the device: `PushDevice` (MIDI in and out,
  LEDs, palette, touch strip), `PushDisplay` (frames over WebUSB),
  `pushPadPitches` (the note layouts) and `VirtualPush`, the stand-in.
- `app/frontend/push/script.ts` is what a Push means in this app: it reads
  the page as it stands and turns events into the page's own functions. Its
  `jobs` is the whole button map: one entry a button, with what it does, what
  its light shows and the sentence Help says. `pages.ts` builds each page of
  the display, `field.ts` is the geometry of the field on the pads,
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
- That no button is dead (`app/frontend/push/buttons.test.ts`): for a Push 3
  and a Push 2, every button the model has is pressed in the middle of a
  session and has to change something that can be seen, has to say what it
  does in Help, and has to light somewhere.
- The built page in headless Chromium with the stand-in in place of the
  browser's MIDI and USB, as a Push 2 and as a Push 3: connect, take the
  display, play pads into the real engine (sound at the output), turn
  encoders, switch pages, start the chords, play and stop, disconnect; and a
  stand-in MIDI keyboard beside it, with its pedal. The pictures the stand-in
  decoded from the display frames are how the screen layout was looked at.
- A whole session in that page, with a recorded guitar phrase as the
  microphone: takes with Record and the second pedal, Keep, the field on the
  pads, every page, an export, and every button of both models pressed one
  after another with the piece put back between presses. What it found and
  what was fixed is in
  `docs/dogfood-reports/2026-10-03-claude-project-thread-8dgl5b-dogfood.md`.

Not checked:

- Any of it on a real Push. The stand-in is written from the same reading of
  the manual as the driver, so a misreading would pass both.
- Push 3 in particular: its port names, its extra buttons and the jog wheel
  are from other drivers, not from Ableton.
- The LED colours. They are picked by number; how they look on the pads next
  to each other is for eyes.
- How the encoders feel (280 steps for a full turn of a parameter, 16 a step
  for a choice, 4 for a line of the grid or a row of a list) and pad
  sensitivity.
- Which buttons a Push 3 really sends. Add Device, Add Track and Master are
  in its table and may not be on the device; if the three are missing,
  nothing is lost, since Add, Swap and the lower buttons reach the same.
- The second pedal, the jog wheel's press and sides, and the two encoder
  presses: their numbers are from other drivers.
- The brightness commands on a real device. The stand-in takes them (0 to
  127 for the lights, 0 to 255 for the display, which the setting's share is
  scaled to); how dim 5 % is on the pads is for eyes.
- The desktop app's USB pick, beyond its test that the page has WebUSB there.
- The Push and the MIDI block side by side on a real browser. Each asks for
  MIDI by itself and counts on getting port objects of its own, as the Web
  MIDI specification says a request does. If a browser shared them, the MIDI
  block letting go of the Push's ports would cut the Push off: pads dead
  right after **Connect Push** with MIDI connected would be that.
- Windows, and Linux outside a test.
