# Freeze a moment

Hold a cell while the keys or the live input sound, and the sound of that
instant goes on: still, endless, for as long as it is held. Keep makes it a
take with its stroke on the field.

## Where it is

The **Record** panel in the device strip, beside **Input** on the Mic
channel: the **Freeze** cell of its mode cells (`docs/sing.md` says how the
panel is laid out).

- **Freeze** holds the moment while it is held down: by the pointer, by a
  finger, or by Space or Enter with the cell in focus. Pressed in silence it
  waits, and holds the next sound that comes. Let go, the sound dies away in
  about a second.
- **Under a foot.** A sustain pedal, a pad or a key given to the cell in
  MIDI Map or Key Map (`docs/markers-and-mapping.md`) holds it as the
  pointer does: down holds, up lets go, and with Latch a press holds until
  the next. It works whatever the page shows, so the foot freezes while the
  hands play. A sustain pedal given to Freeze no longer sustains the keys.
- **Latch** makes a press hold until the next press, so the hands are free to
  play over it. Switching it off lets go of what is held.
- **Keep** lays the last moment held on the field: a take, `Freeze 1`, with
  its stroke where the hold began, as long as it sounded and at most one pass
  of the loop (past the end of the loop it is two strokes of one take). A
  moment that is still held is let go first. One undo step.

Under the cells the held sound is drawn as it is now, a bar for each band of
it, low on the left; and a line says what Freeze listens to: the keys as
they are heard, after their effects, and the live input as it comes in while
it is on. Freeze never opens the microphone.

## What it stands on

The engine's **Sustain** device (`sustainer` in the pinned live-mix), set to
Latch and to the held sound alone (`FREEZE_PARAMS` in
`pages/live/use-freeze.ts`). In Latch its Hold switch catches the sound of
the moment it is switched on and lets it go when it is switched off, which
is this mode whole; no new signal processing was written. Of the three
devices that can hold an instant it is the one built for it: the spectral
blur's freeze drifts and smears on purpose, and the grain cloud's freeze
replays the last eight seconds, which is a stretch of time and not an
instant.

The device is the engine's own (`LiveEngine.recordVoice`,
`audio/record-voice.ts`): it is not in the arrangement, it sounds straight
into the master, and it has a capture of its own that holds the last moment
for Keep. Keep hands that to `use-keep.ts`, which makes the take and the
stroke as it does for anything played (`docs/keep.md`).

The voice is made by the first press that asks for it, and Sustain catches a
moment from the last tenth of a second it heard (its frame and half a hop:
96 to 105 ms at the usual rates). Told to hold before it has heard that
much, it catches a sliver of the sound: near silent and at no pitch, while
the pad says Holding. So a hold first lets the voice hear `FREEZE_LISTEN_SEC`
(0.15 s) of what feeds it (`RecordVoice.heardSec`, counted on the audio
clock from when its newest source was connected). Only the first hold of a
visit waits, and the first one after the live input is switched on, which
is when the voice is given the input; every other one finds the voice
listening and holds at once.

## What is and is not saved

A kept moment is a take and a stroke like any other. The piece carries
nothing new: not the device, not what it holds, not the latch. The latch is
remembered in the browser (`ambient-live.freeze`).

An agent has `freeze_moment` (`hold` true holds until `hold` false) and
`keep_frozen`, and gives the cell a pedal, a pad or a key with `map_control`
(`action:freeze.hold`; a sustain pedal is `kind: "cc", number: 64`).

## What was checked

Unit tests beside each module, and a headless run on the built app
(`freeze-check.mjs` with the project's files, 41 checks): a note held by the
agent's hold, the pointer, Space and the latch still sounded at its own
pitch seconds after its key came up, no quieter two seconds on; let go it
died away; kept, the stroke lay where the hold began and played the held
sound; a moment of a stand-in microphone was held after the microphone had
gone quiet; the stored piece was the same before and during a hold.

The pedal was checked the same way (`pedal-check.mjs` with the project's
files): a stand-in MIDI keyboard sent controller 64, given to the cell in
MIDI Map by a click and a press, and the moment was held while it was down,
with the Record panel showing and with it put away.

The first hold of a visit was measured by itself (`first-hold-probe.mjs`
beside the pedal check): 24 visits on a busy machine, a note, the agent's
hold 0.4 s into it, the level three seconds on. Before the wait 6 of the 24
first holds were near silent (rms 0.0005 against 0.26); with it none was.

Not checked: nobody has listened to it, and no real pedal has been plugged
in. What was frozen was a sine and a
plain harmonic tone: what Sustain makes of a piano, a voice or a noisy room
is not known from this. No touch screen, no real microphone.
