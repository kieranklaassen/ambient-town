# Two input devices at once

A second device can play in beside the first on the Mic channel: a
microphone on its own lead and an audio interface, say, both sounding at
the same time. Each device is opened by itself, with channels and a level
of its own; from there both go through the one channel, so both are heard
together and both are in whatever is recorded.

## Where it is

- **Second input**, the tick over the device's list, at the end of the
  **Input** line of the **Live input** panel (the Mic tab of the device
  strip), switches a second device on and off. Its box is filled while one is on.
- **Second input**, a panel that stands beside the first while a second
  device is on:
  - the **device**: *Any other device* takes the first one the browser
    lists that the first input is not on, and stays on it while it can; or
    one named. The first input's own device is never offered (the same
    sound twice is only louder), under either of the two names a browser
    lists the system's device by.
  - its **channels**: Stereo, Mono, In 1, In 2, as on the first panel and
    with the same meaning, for this device alone.
  - its **meter**, read after its own level and before it meets the first
    device, so the two can be set against each other.
  - the line under the meter: the device that is playing, or why none is.
  - **Level**, in dB, from silence to +6.0, 0.0 as it comes in: how loud
    this device is against the first. An agent's `level` is the same as a
    factor, 0 to 2, with 1 as it comes in.
  - **Voice over**: sends this device past the effects, for a microphone
    to speak dry over the music (below).
  - the panel's power switch takes the second device out, as the tick does.
- **Settings, Audio, Second input**: the same choice in one list (Off, Any other
  device, or a device by name).
- An agent has `set_second_input` (on, deviceId or `"any"`, channels,
  level, voiceOver) and reads it back as `second` in `get_live_input`.

## What each device has, and what they share

| | First device | Second device |
|---|---|---|
| Device, channels, meter | its own | its own |
| Level against the other | (the measure: as it comes in) | **Level**, up to +6 dB |
| Effects, Level, Pan, Hear myself | the Mic channel's, over both | the same |
| Record, Keep and the other recording modes | hear both | hear both |
| Sing | not heard while a second device plays | heard alone |
| Measure (the round trip) | this device alone | not measured |

The two meet ahead of the channel's effects (`LiveEngine.inputJoin`), so
there is one Mic channel as before, with one chain. A take recorded with
effects or without holds both devices, at the levels they had against each
other. Whatever else listens to the input as it comes in (Keep, the other
modes of the Record panel) is tapped at the same place; that those hear
both is read from the code and the engine's tests, and Record's take is
what was measured in the built app.

**Sing is the exception: it listens to the second device alone** for as
long as one plays in. The second device is taken as the voice's
microphone, so a line is sung into it while an instrument plays on the
first, and the instrument is not sung along with. Sing hears it as it
comes in (after its channels, ahead of its own Level), a voice over or
not, and goes back to the first device when the second is switched off or
unplugged. Its status line says "Sing into the 2nd input" then, and
**+ Voice** keeps the second device's sound as the voice. The notes are
still placed by the first device's latency.

While that voice plays the Keys and is not kept too (Keep my voice too off),
the second device is out of the Mic channel: its way there is shut over a
few milliseconds, as a voice over's is, so Record, Keep and the channel hear
the first device without it. Sing still hears it, ahead of that way. It
comes back into the channel when Sing stops, when its notes are switched
off, or with Keep my voice too (`docs/sing.md`).

The second device follows the first: it is opened when the input comes on
and closed when it goes off, so the input's power switch and Record cover
both, and switching it on never opens a microphone by itself. Record waits
for it, for up to two seconds, so that a take does not begin on one device
of the two.

## Voice over

With **Voice over** on, the second device does not go through the Mic
channel at all. It goes into the master's limiter and nowhere else:

```
first device ─→ Mic channel (effects, Level, Pan, Hear myself) ─→ master fader ─→ plate reverb ─→ vibe's medium ─→ Tone ─→ master's effects ─┐
second device, as a voice over ─→ its channels ─→ its Level ─────────────────────────────────────────────────────────────────────────────────┴→ limiter ─→ out
```

So a voice stays out of the reverb while the instrument on the first
device is in it. What follows from where it goes in:

- Nothing of the Mic channel touches it: not its effects, Level or Pan,
  and not **Hear myself**. A voice over is heard whenever it is on; its own
  power switch and Level are what turn it off and down.
- Nothing on the master touches it but the limiter: not the master's
  fader, the reverb, a vibe's medium, the Tone dial of a performance, or
  an EQ, compressor or other effect on the master.
- The limiter is over it as over the mix: it holds the voice and the music
  together under its ceiling, and its Auto gain turns a quiet voice up as
  it does a quiet mix (a voice alone, with nothing else sounding, came up
  by 8 dB within six seconds in the check). With the limiter taken off the
  master the voice goes straight to the output.
- It is in no take of the input. Record, Keep and the other modes of the
  Record panel, listening to the input, hear the first device alone. Sing
  still listens to it: a voice over can be sung into melody. What records the output after the limiter has it: Tape set to
  Piece, Keep set to the whole mix while the limiter's Auto gain is off
  (with it on, Keep takes the mix as it goes into the limiter, where the
  voice is not), and the master sent over Link. That part is read from the
  code; the take of the input is what was measured.
- It is the second device that can be a voice over, not the first: takes
  are placed by the first device, so the instrument's interface belongs
  there and the voice's microphone beside it.

The switch is a crossfade of five milliseconds between the two ways
(`LiveEngine.setSecondInputVoiceOver`), on one capture: nothing is opened
again and nothing clicks. The way in follows the master's chain
(`pastMasterEffects`): when a piece is loaded or the chain is edited the
voice is pointed at the limiter that is there then. It is kept in the
browser with the rest (`voiceOver`).

## What it costs

- **Two clocks.** Each device keeps time by its own clock, and the sound
  goes out on one of them. The browser makes up the difference for the
  device that is not also the output by dropping or repeating a moment of
  its sound when the two have drifted a buffer apart. It is not a change of
  pitch. How often it happens with two real devices was not measured (see
  below). Where one interface is both the input and the output, that one
  shares the output's clock and should be the one that stays whole (from
  how the browser works, not measured); it also belongs as the first, since
  takes are placed by the first.
- **A few milliseconds apart.** The two devices have different latencies,
  so the same sound picked up by both arrives at two times: one source into
  both is combed. Two sources, one into each, are not.
- **Takes are placed by the first device.** A take is moved earlier by the
  round trip of the first device (`docs/live-input-latency.md`); the second
  lands off by the difference between the two, a few milliseconds. Measure
  times the first device alone, with the second out of the way.
- **The master's limiter is over both.** Two devices together are louder
  than one, and the limiter a piece starts with holds the mix at its
  ceiling: with it turning one device up as far as it goes, the second
  coming in brought the first down by 2.9 dB in the check below.

## Which browsers

- **Chrome and the desktop app** hold several input devices at once
  (run here in Chromium; the desktop app is built on it).
- **Safari**, on a Mac and on a phone, and every browser on a phone or
  tablet of Apple's, gives a page one input device at a time: opening a
  second ends or takes over the first (WebKit bug 235713, open on
  2026-10-06). There the second device is not asked for at all, and its
  panel says why. This is read from the browser's name
  (`oneCaptureAtATime`), since asking is the thing that breaks the first.
- Firefox is not refused, and was not tried.

## Where it is kept

In the browser, under `ambient-live.second-input` (on, device, channels,
level), as the first input's device is: it belongs to the machine, not the
piece. Nothing of it is in a saved piece, a session file or a shared copy,
and undo does not touch it.

## What is not there

- **A channel of its own for the second device**, with its own effects,
  pan, mixer strip and takes. That is a second input channel in the piece,
  which changes what a saved piece carries; it is a larger step than this.
  So a voice over has no EQ or compressor of its own: it is dry, with a
  level.
- **More than two devices.**
- A Link channel as the second input: it comes in as the first, and a
  device can be second beside it (from the code; not run).

## How it was checked

Unit tests: the engine's routing (`live-engine.test.ts`), the choice of
device and what is kept (`pages/live/second-input.test.ts`), the hook, the
panel, the 2nd cell and the settings row (`test/second-input.test.tsx`),
and the tool (`agent/tools/io.test.ts`).

In the built app, in headless Chromium:
`/mnt/project-files/ambient-live/two-inputs/check.mjs` (with `rig.mjs`
beside it). The microphones are made ones, each a steady tone on a side
from an audio context of its own, so each device is found at the output by
its pitch; the second runs at 48000 Hz against the app's 44100. It checks
that:

- the first device plays on with no gap and no step as the second comes
  in, as it goes out, and when it is unplugged, and the second plays on
  while the first input moves to another device, without jumping to
  another device itself;
- the second device is as loud as it comes in, with its two sides where
  they are and at its own pitch; its Level halves and doubles it and leaves
  the first alone; each of its four channel modes does what it says and
  the first device's modes do not touch it, nor the other way round;
- *Any other device* takes neither the system's stand-in entry nor the
  first input's own device; an agent naming the first input's device is
  refused; a named device that is unplugged is waited for and says so;
- with Hear myself off neither is heard and both meters move; with the input
  off both are let go of;
- Record, started with the input off, begins with both devices in, and the
  take holds both at the ratio they had live, with effects and dry;
- the choice is kept in the browser and nothing of it is in the piece;
- under Safari's name the second device is refused and the browser is
  never asked;
- Chromium's own two fake devices open at once through the real
  `getUserMedia`, and sound comes in from both.

It passes, 62 checks. With the master's limiter off, the first device read
within 0.5 dB of itself in every 20 ms across each of those switches, and
the take held the two devices at the ratio they had live to within 0.01 dB.

**Dropped moments.** The made devices cannot stand in for two clocks: each
is an audio context in the same computer. `dips.mjs` beside the check
counts moments of silence in each device's tone anyway, to see whether the
second input's path drops any of its own. Over three minutes each, on a
shared 4-core cloud machine: with a second device at 48000 Hz beside a
first at 44100, neither dropped anything; with one device alone at 48000
(the app as it was before this) there was one burst of four dips, 11 to
91 ms; with two devices at 44100 there was one moment where both dipped
together, 21 to 61 ms. The app's own audio thread dropped no block in any
of them. So the dips are the made devices stalling on that machine, with
or without a second input, and say nothing about real hardware.

One check failed once and not again: after Hear myself was switched off,
sound was still at the output half a second later, in one run of
seventeen. Hear myself is the channel's mute, after the place the two devices
meet, and this change does not touch it; the cause was not found.

**Voice over:** `voice.mjs` in the same folder, 38 checks, all passing.
With the limiter off, the voice over came out at exactly the level it came
in at (0.2000 for a tone of 0.2) while the first device was under the
master's fader (0.1600), and stayed there to within 0.01 dB through each
of: the Mic channel's Level at a quarter and Pan hard left, an effect on
the Mic channel taking 12 dB off, Hear myself off, the master's fader halved,
the plate at 0.8, and a vibe's medium. Half a second after the second
device stopped, 1 dB less of it was still ringing in the plate when it
went through the channel, and nothing (−96 dB) as a voice over. With the
limiter on, a voice twice as loud and pushed 12 dB further peaked at
0.912, under the ceiling. A take recorded meanwhile held the first device
and nothing of the voice (−164 dB). The first device read the same to
0.01 dB in every 20 ms across the switch, and the voice was never quieter
than on the quieter of its two ways.

**Sing:** `sing.mjs`, 15 checks, all passing. The first made device hums
a D and the second an A, so the note Sing hears names the device: a D with
one device, an A from the moment the second plays in (as a voice over too,
and with its Level at nothing), a D again when the second is switched off
or unplugged while Sing listens.

**A voice that plays the Keys:** `two.mjs` in
`/mnt/project-files/ambient-live/voice-plays-keys/`, 15 checks, all
passing. With Sing listening to the second device and its notes playing,
the second device read 164 dB down at the output and in a recorded take,
the first as loud as before (0.0 dB), and Sing still heard a note. With
Keep my voice too, and with Sing off, the second was back as loud as it
was, and a take held both at the ratio they had live.

## What nobody has tried

Two real devices: everything above is made microphones in one computer.
A voice over was not heard either: that it sounds dry beside a wet
instrument, and how the limiter's Auto gain treats speech with pauses in
it, is for ears.
Whether the two of them open together on a Mac (the browser side says
yes), how often the device that is not the output drops a moment, how far
apart the two arrive, and how any of it sounds, only two devices and a
pair of ears can say. Safari was not run: its refusal rests on WebKit's
bug report.
