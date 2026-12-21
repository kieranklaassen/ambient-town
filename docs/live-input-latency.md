# Live input latency spike (U27)

Guitar/mic monitoring through the mix, with a number attached. Part of the
live-mix unified plan, unit U27 (requirements R15 partial, R16).

## What is wired

- `LiveEngine.openContext(output)` opens the context with a numeric
  `latencyHint` (0 for the smallest buffer the device gives) on the output
  device the person chose (`sinkId`). `'interactive'` was not the smallest:
  see "Output device and buffer" below.
- `LiveEngine.input` is a library `LiveInputTrack` named `input`, feeding the
  master like the synth and the clips do (so it goes through the plate and the
  master fader). It creates no nodes until a stream is attached.
- `enableLiveInput(stream)` attaches a `getUserMedia` stream captured with
  `LIVE_INPUT_CONSTRAINTS`: `echoCancellation`, `noiseSuppression` and
  `autoGainControl` off, and `latency: { ideal: 0 }`, which asks Chrome for
  the device's shortest capture buffer. Voice processing colours an
  instrument and adds its own buffering; without echo cancellation, monitor
  on headphones or expect feedback from speakers.
  On a screen worked with a finger (`(pointer: coarse)`: a phone, a tablet)
  the speaker stands beside the microphone and nobody can be assumed to wear
  headphones, so there `echoCancellation` alone is asked for
  (`liveInputConstraints(deviceId, true)`, `speakerBesideMicrophone`); see
  "On a phone" in `docs/sing.md`.
- Monitoring is the input strip's mute gate (`setLiveInputMonitor`), a 5 ms
  `setTargetAtTime` ramp, so toggling is click-free and the stream stays
  attached. Level and pan are the strip fader and panner.
- The "Live input" device panel (`pages/live/live-input-controls.tsx`) holds
  the power (enable/disable capture), monitor, level, pan, the latency readout
  and the measure button. Its controls are also MIDI targets
  (`input.level`, `input.pan`, `input.monitor`, see `midi-mapping.md`).

## Output device and buffer

Settings, Audio (`pages/live/audio-settings.tsx`, `use-audio-output.ts`,
`audio/audio-output.ts`):

- **Output** lists the outputs the browser offers (`enumerateDevices`,
  `audiooutput`). Picking one moves what is playing at once
  (`AudioContext.setSinkId`), and the next start opens the context on it, so
  it runs at that device's own sample rate. A chosen device that is unplugged
  hands over to the system's output and takes the sound back when it returns.
  A browser shows device names only after the microphone has been allowed
  once ("Show device names"); the desktop app shows them without asking.
  Safari and Firefox cannot choose an output and play to the system's.
- **Input** is the same input picker as the Mic tab. In the desktop app with
  Link on it also lists the channels other Link programs send, after the
  hardware inputs (`Link: Main (Studio)`); a loopback driver such as BlackHole
  is a hardware input here like any other. See "Link Audio in" in
  `docs/link.md`.
- **Buffer** is the buffer the output device is asked for: `Min` (one render
  quantum, 128 frames, where the device gives it), 256, 512, 1k, 2k frames.
  It is fixed when audio starts, so a change starts the app again (the
  piece is kept). The line under it reads what the device gave: rate,
  frames, milliseconds out.
- A browser takes the buffer as a length of time (`latencyHint`, seconds),
  so a size in frames is asked for at the rate of the device it is asked of
  (read from a throwaway context before the real one opens; 48 kHz where
  that fails), less half a frame so that rounding up lands on the size
  named. Chrome on a Mac rounds up to steps of 128 frames, so 256 gives 256
  there at any rate. Chromium on Linux gives 10 ms (441 frames at 44.1 kHz)
  for anything above the smallest. When what the device gave is not the size
  named, a note says so: "Asked for 256 frames; this output gave 441."
- Notes appear for what no setting removes: a Bluetooth headset in call mode
  (its microphone is in use, so it plays mono at 16 kHz), Bluetooth of any
  kind (its own delay, which the browser cannot see), and an output running
  at another rate than the app (resampled until the next start).
- All three belong to the machine, not to a piece: they are kept under
  `ambient-live.output` in local storage, never in an arrangement and never
  as an undo step. A measured round trip is kept with the output, rate and
  buffer it was measured on, and is only used on that same path.
- Agent tools: `get_audio_output`, `set_audio_output`. An agent's buffer
  choice waits for the next start; it never restarts the app by itself.
- Export preview plays to the chosen output too.

The trade is the usual one: a smaller buffer answers sooner and forgives
less. A block that is late once is a click. The performance panel counts
dropouts; dropouts with load to spare ask for a larger buffer.

## The readout

| Row | Source | Meaning |
|---|---|---|
| Base | `AudioContext.baseLatency` | Render quantum → output buffer hand-off. |
| Output | `AudioContext.outputLatency` | Output buffer → DAC. Chrome fills it in once audio flows (polled with the meter); Safari reports nothing, shown as `—`. |
| Input | `MediaStreamTrack.getSettings().latency` | The capture buffer Chrome reports for the input device; `—` elsewhere. |
| Round trip | measured | Output → input on the audio clock, see below. |

While the input is a Link channel, the **Input** row gives way to **Link**:
how far behind its sender the channel plays, as its receiver says (`settling`
until its first audio has arrived). **Trip** reads `not used` and **Measure**
is off.

`Base + Output` is what a synth note pays on the way out. The round trip is
what a player hears when monitoring: input path + graph + output path, plus
whatever the sound travelled through between the speaker and the microphone.

## Measurement method

`audio/latency.ts` (pure) and `audio/latency-probe.ts` (graph):

1. A capture `AudioWorkletNode` (`latency-probe-processor.ts`) is connected to
   the live input's source node. On `arm` it records the next second of input
   and notes the render frame it started on (`currentFrame`).
2. A 30 ms Hann-windowed linear chirp (400 → 4000 Hz, −6 dBFS) is scheduled on
   an `AudioBufferSourceNode` at `t₀ = currentTime + 0.15 s`, connected straight
   to `context.destination`, bypassing the mix so the plate does not smear it.
3. When the capture comes back, it is cross-correlated against the chirp. The
   lag of the peak gives the arrival time on the same clock:
   `roundTrip = (captureStartFrame + lag) / sampleRate − t₀`.
4. Two gates reject false readings:
   - the peak must stand at least 8× above the RMS of the correlation
     (`MIN_PROBE_CONFIDENCE`), which rejects plain noise;
   - the measurement runs three passes and reports their median only when the
     passes agree within 2 ms (`agreeingRoundTrip`). A real loopback repeats to
     the sample; a microphone hearing something else (a beep, a voice)
     correlates somewhere different each time and reads as
     "no loopback heard".

Every pass is audible. The probe never touches the reverb or the master fader.

## Results

### This VM (headless Chrome 148, Linux, no audio hardware)

Run from `/tmp` with a Vite-built harness importing the same modules, driven
over the DevTools protocol. Chrome ran with its fake audio output and
`--use-fake-device-for-media-stream`.

| Figure | Value |
|---|---|
| `sampleRate` | 44 100 Hz |
| `baseLatency` | 10.0 ms (441 frames) |
| `outputLatency` | 0 at start, 30.0 ms once audio flowed |
| Fake input track `latency` | 10.0 ms |
| **In-graph MediaStream loopback** (`MediaStreamDestination` → `MediaStreamSource`), 3 runs × 3 passes | **21.61 ms** (953 frames) on 9 of 9 passes, confidence 59.9 |
| Fake microphone (a beep, no loopback) | passes 354 / 294 / 226 ms disagree → `null`, as intended |

The loopback number isolates Chrome's own MediaStream plumbing with no device
in the path: output side (`MediaStreamDestination`) plus input side
(`MediaStreamSource`) add about 21.6 ms between the graph and itself. A
microphone path pays the input half of that plus the device's capture buffer
plus the output buffer.

### Buffer by hint (2026-10-02)

What `baseLatency` and `outputLatency` read for each way of asking, with a
tone playing.

| Where | Asked | Rate | Buffer | Output | Total out |
|---|---|---|---|---|---|
| Headless Chromium 141, Linux, fake output | `'interactive'` | 44.1 kHz | 441 frames, 10.0 ms | 30 ms | 40 ms |
| same | `0` | 44.1 kHz | 128 frames, 2.9 ms | 9 ms | 11.9 ms |
| Kieran's Mac (Electron 44.5, Chrome 152, arm64), MacBook Pro speakers | `'interactive'` | 48 kHz | 256 frames, 5.33 ms | 28 ms | 33.3 ms |
| same | `0` | 48 kHz | 128 frames, 2.67 ms | 23 ms | 25.7 ms |
| same Mac, Bluetooth headset in call mode (the system default that day) | `'interactive'` | 16 kHz | 256 frames, 16 ms | not read | |
| same | `0` | 16 kHz | 128 frames, 8 ms | not read | |

The 23 to 28 ms "output" on the built-in speakers is the Mac's own speaker
processing; an audio interface reports far less, and none was connected, so
that figure is not measured. A context built with `sinkId` took the device's
own rate (48 kHz on the speakers while the system default sat at 16 kHz);
`setSinkId` on a running context keeps the context's rate.

How the Mac rounds a hint, read on the headset at 16 kHz: 2.67 and 5.33 ms
gave 128 frames, 10.67 ms gave 256, 21.33 ms gave 384, 42.67 ms gave 768,
`'playback'` gave 512. That is the hint times the rate, rounded up to the
next multiple of 128.

A `sinkId` the browser cannot open does not throw from the constructor: the
context fires `error`, sits suspended and reads `sinkId` as `''`; `resume()`
brings it up on the system's output. `setSinkId` with such an id rejects with
`NotFoundError`. The capture constraint `latency: { ideal: 0 }` could not be
measured: the fake device has one buffer (10 ms), and the Mac session had no
microphone permission.

### Dropouts by buffer (2026-10-02, a shared 4-core cloud VM)

The dense benchmark piece (`script/perf/bench.mjs`, 32 strokes), which takes
about half of the audio thread on this machine. `PERF_BUFFER=256` asks for
256 frames; the fake output rounds it to 441.

| Buffer | Audio thread | Block p99 (budget 2 902 µs) | Dropouts in 30 s, Electron shell, two runs |
|---|---|---|---|
| 128 frames | 53.2 %, 51.8 % | 2 643, 2 743 µs | 54 (160 ms), 79 (230 ms) |
| 441 frames | 50.6 %, 49.1 % | 3 040, 2 671 µs | 4 (40 ms), 6 (60 ms) |

So on a machine where a piece takes half the audio thread and blocks run
close to their budget, the smallest buffer drops about thirteen times as
often. A current Mac renders the same piece several times faster; whether it
drops at 128 frames is for the performance panel on that Mac to say.

### On a real machine (to be recorded by Kieran)

The acceptance line for U27 is "monitoring playable, ~50 ms or better".
Steps:

1. `bin/dev`, open the workstation. Audio starts by itself; click once if the header asks.
2. Settings, Audio: pick the interface under **Output** and **Input**, leave
   **Buffer** on Min. Power on **Live input** and allow the microphone. The
   readout shows Base / Output / Input.
3. Either put the speakers within reach of the microphone, or on an audio
   interface run a loopback cable (output → input). Press **Measure round
   trip** and note the number. If the passes disagree the readout says "no
   loopback heard": turn the output up, or move closer.
4. Speak or play with **Hear myself** on and judge.

Expected ballpark for Chrome on macOS (a guess until measured): built-in mic
and speakers, 35–50 ms round trip (`baseLatency` 2.7 ms at 48 kHz,
`outputLatency` measured at 23 ms); a class-compliant interface at a
128-frame buffer, 10–20 ms. Safari cannot show `outputLatency` and its
capture is demo-grade by the app's own assumptions.

Hosted VST and Audio Unit plug-ins (desktop app) add their own delay on top:
the bridge holds each one `device buffer + 512` frames behind
(`bridgeLatencyFor` in live-mix), 640 frames or 13.3 ms at 48 kHz on the
smallest buffer.

## What the round trip is used for

Recorded takes are moved earlier by it, so an overdub sits where it was played
(`docs/live-looping.md`). A measured round trip is kept per input device and
used from then on; until one has been measured the takes use
`Base + Output + Input` from the readout, with 10 ms assumed for an input the
browser says nothing about. The readout's **Takes** line shows which.

A Link channel has no round trip, and none is used: its takes are moved
earlier by the channel's delay plus what the master's chain holds back, the
beat Link carries (`docs/link.md`, "Link Audio in"). A round trip measured on
a device is kept for that device and comes back when the input returns to it.

## Limits and follow-ups

- No plugin-delay compensation on the live path; the plate reports
  `latencySec = 0` and the strip adds none, so the graph contributes one
  render quantum.
- The probe is mono and plays through the default output even when the
  engine's output router is in element mode (not used by ambient-live).
- Library note (no change needed for this unit): a `LiveInputTrack` that
  exposed the `MediaStreamTrack` settings, or an engine-level
  `latency()` helper, would let consumers drop the small adapters here.
