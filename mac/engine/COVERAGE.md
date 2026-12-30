# What `engine` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Play, pause, stop | set_transport | part | Pause holds position and pass through silence. Resume plays the same turn. Checked in the callback on Linux and macOS 27, not through the window. Stop lets tails ring. Live keys and previews sound while stopped. |
| Put the playhead somewhere, and it stays there | seek | part | Strokes and automation follow the playhead. Live fingers stay on the speaker clock. No scheduled notes. |
| Jump back to the start of the piece | seek | part | As for seek. |
| Read or change the pass | set_pass | yes | `Engine.pass` and `Engine.go` are connected to the desk. Stop resets the count. Seek and Pause keep it. |
| Give a sound its own loop length | set_realign | part | Audio tracks count their own passes, including level automation. Loop lengths round to the nearest sample, less than a sample from today's app in the first passes (0.2–0.6 samples measured in the third), drifting by up to half a sample per pass. |
| Set the piece's seed | set_seed | part | Stroke chance uses the seed and the counted pass. The Linux tests check draws against live-mix, including non-ASCII stroke ids. |
| Push and pull the tape: play a little faster or slower, by hand | set_tape_speed | part | Tape moves the playhead and strokes at 0.25–4×, keeping fractional frames across changes. Keys, inputs, previews and effects keep the speaker clock. Tested in the callback on macOS 27, not by hand. The caller must restore normal speed for recording. |
| Hear a click on every count of the bar while the piece plays | set_time | part | `click` sounds only in BPM mode, after master latency, outside the taps and export. A compiled KKF tick counted 3/8 at double tape speed through a loop on Linux and macOS 27. The app and Field send the order. No listening check from the window. |

On Linux the bounce and callback tests cover turn sources, including a
stroke that runs over the loop edge. A job pins all its turns. The tests
also cover a reversed slice, loops within a stroke in both directions, and
edits to chance, turn and direction on a sounding wave. A cut with unchanged
placement keeps one filter and gives the bits of the uncut stroke. Two
different levels cross over five milliseconds. These checks also
pass on macOS 27.

## Output and listening

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Pick the output device and buffer | set_audio_output, get_audio_output | part | The device worker has a Linux test with a blocked open, two more choices, a failed start and a disappearing device. On macOS 27 with a virtual device, no output frame was lost through two buffer sizes, a change of device and the loss of that device. No other hardware was tried. A missing device takes priority over a buffer mismatch (Linux stand-in only). The app polls `output_state` and `output_error`. |
| See how much of its time the sound thread uses | get_performance | yes | The app reads `load`, the callback's fraction of its period. Tested with a 2,048-frame call on Linux, and read on macOS 27: about 0.025 with the town playing. |
| Record the live input | set_recording | part | Two inputs feed the live strip. Dry and fader taps hear it with monitoring off. Voice over goes to the last master limiter or the end, outside both taps. Tested with simulated devices on Linux. On macOS 27 an app bundle with microphone permission recorded its own output through BlackHole. No real microphone was tried. |

With 512 and 256 frame buffers, the Mac loopback landed 77 frames after
the pre-limiter master at 48 kHz and 75.9–77 frames after it at 44.1 kHz.
The limiter accounts for 77 frames. Dry and fader taps lined up. Opening
the input and changing buffer size can discard frames as the ring refills.

The input worker is separate from the output worker. The window reads
their answers without calling CoreAudio. Each input has a 32,768-frame
ring. Its reader aims for at least 512 source frames and adjusts the rate
slowly. The input taps use the first input, or the second if it alone feeds
the strip. They subtract the time from capture to playback plus both devices'
and streams' latencies. Without host times they count the ring, both buffers
and both safety offsets instead. A large change of fill fades and refills.
Linux tests run three minutes of sound at 44.1 and 48 kHz, each clock both
200 ppm fast and 200 ppm slow. A bounce never reads either input.

`input_state(slot).missing` counts source frames missing between timestamped
callbacks since that input opened. Devices shows both counts and Mic flags a gap.
`get_live_input` reports `latency.missingFrames` and `latency.dropped` for the
first input and the same fields under `second` when that input is on.
`input_state(slot).dropped` still counts capture errors and ring losses.
The two counts can describe the same interruption. Do not sum them or
insert more silence in a take. An invalid clock cannot establish a gap.

When both callbacks pause, the engine puts silence before the next sound.
That increases buffered latency. Padding is limited to 100 ms per open,
at most a quarter of the ring, and never takes space needed by the arriving
buffer. A starving reader already supplies silence. The counter reports
the full detected gap even when the engine cannot preserve all its time.

On macOS 27, offline replay of a BlackHole capture at 48 kHz first differed
from the original at frame 78,248. After the fix those 984 missing frames
were silent and every other sample matched. Two more captures lost 832 and
804 frames. The following 128 zeros in each came from the device and stayed
in place. All three replays and an uninterrupted control matched the expected
192,000 samples each, with zero reader drops. No new microphone recording
was made for this check.

`hear` plays through the master even while stopped, outside `Painted` and
the bounce. It comes up over 5 ms. `hush` and replacement let the old sound
leave over 30 ms. Callback tests passed on Linux and macOS 27. The app sends
`Hear` and polls `heard_at` on the window thread.

`cue` takes any loaded source, even outside the piece. Up to 32 strikes
overlap into `Painted`, at their own rate even with tape moving or stopped.
They keep the recording they started with and stay out of a bounce. The
Linux and macOS 27 callback tests cover both a `clips` group and no group.
The app and Library handle a factory sound that still needs rendering.

On Linux, `listen` and `heard` carry ten seconds per source. When full,
the ring keeps the oldest unread sound. The next `first` shows the gap.
Tests cover stopped sound, seeks to the same place, loop and tempo changes,
and finger events with and without a compiled instrument. `Painted` listens
to the `clips` group. Strip taps hear the fader before mute. `Master` hears
the mix before the first active limiter with auto gain, or after the last
insert otherwise. Each tap reports the delay in speaker frames and subtracts
it at the current tape speed. On macOS 27, `Master` and
`Painted` came without a gap for half a minute, through a seek and changes of
device. The Takes team also checked recording with BlackHole in the app.

`Before` hears the input trim, `After` a named insert, `reverb` or
`vibe-stage`, and `DrySecond` the second input before gain and routing.
Active inserts with `kk_shown` send their catalog readings every 4,000
stored frames. Adding or removing taps keeps the frame count and unread
blocks for taps that stay subscribed. The callback tests on Linux and
macOS 27 covered a skipped handover, two delayed inserts, both inputs,
and a compiled limiter beside a bypassed limiter. This has not been
checked while recording through the window.

`Freeze` accepts only local Takes requests. The KKF Sustainer hears Keys
after effects and level, before mute, or the first open input, or both.
It never opens an input. Closing or replacing the first input stops that
feed until Takes asks again. Empty sources leave the sound ringing. Removing
the device fades it out in 5 ms. Changing document or station clears it.
`After` on `takes:freeze` hears the result before the master. The bounce
does not. Linux and macOS 27 callback tests used compiled Sustainer and
simulated input, including a second input, feedback and device id collisions.
No physical microphone or window interaction was tested for Freeze here.

## Automation

Strip level, pan, input gain and Utility gain follow the timeline sample by
sample. Other knobs move once per render slice. LFOs keep their phase across
rate edits, seeks and stops. Macros and seeded random steps or drift can
share a knob with a lane. External phase has only its saved offset. A graph
replacement starts a new Utility join. The separate auto-gain pass does not
replay limiter automation.

In the first 30 seconds of two exports on macOS 27, the level lane and EQ
sweep lined up with the browser to the sample. Subtracting the browser left
−127.02 dB and −60.73 dB relative to it. The sweep was 0.0021 dB louder.
The unchanged town gave the same bytes as before on Linux and macOS 27.

## Mixer

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Read the mixer and the output meter | get_mix | part | The last block's stereo peaks after each gate, plus linear stereo RMS and total limiter reduction in dB after master inserts. The macOS 27 callback tests cover RMS and an idle or bypassed limiter. Older libraries without `kk_shown` give no reduction reading. Peak hold belongs to the desk. |
| Level, pan, mute and solo a sound | set_sound_mix | part | Audio strips, nested groups and returns work in the Linux tests. Sends leave after mute. Delay compensation includes sends on acyclic routes. No feedback routing. |
| Take solo off every strip | set_sound_mix, set_channel_mix | part | The engine follows the score's solo and solo-safe flags. The live input has not been checked with solo on hardware. |

The callback tests measure steps across live edits. A changed stroke,
strip or insert has five milliseconds to leave. A replacement insert with
latency fills its delay before fading in. The delayed dry path keeps moving
through bypass. The tests use a compiled Utility for bypass when `TOWN_SOUNDS`
is set, and dry delays for changes of latency. Clip and strip pan, input gain,
cutoff and sends follow the fader's five-millisecond time constant. A room
keeps ringing after the last stroke goes. The same tests pass
on macOS 27, where the piece also played on while its audio was given again
and the graph replaced about 200 times. Nobody has listened to these edits at
the speakers.

On Linux a room that sleeps after its last overlap gives the same bits on
waking as a room kept running. A stopped desk without devices, delays or
sends can rest once the controls settle and the tails end. The callback
keeps the rooms staggered. On macOS 27 the
sound thread of the stopped town took about 0.3 % of a processor without
sound libraries and about 2 % with its effects, against 13 % for both before
(built with `--lto thin`).

## Keys

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Play notes | note_on, note_off, play_notes | part | Live notes by track and finger. Three compiled instruments pass the callback test on Linux and macOS 27, and one was played live on macOS 27. Play schedules phrases on its own clock. No sample timing check for those phrases. |
| Bend, press and slide a note with the finger that holds it | bend_note, play_notes | part | Pitch and pressure by note id. A knob named `slide` gets the finger's travel through `kk_note_set`. Only the queued value was checked on Linux, not a compiled instrument with that knob. |

After the first `show` supplies a catalog, `zone` takes a made instrument's
sheet and recording. The next matching `show` puts it on `synth`. Supply it
again when switching back from another instrument. A missing sheet stays
silent. On Linux and macOS 27 the compiled sampler played four layers of a
24 kHz stereo recording, bent and released them as one finger, and changed
recordings while ringing. `read` advances the offline instrument between
notes. In the integrated Mac app Takes measured a peak of 3000, then 1503
after a −6 dB edit, then 3000 after Undo.

`lay` mixes maker voices into Keys before its effects. Each part keeps its
held notes through knob edits. The levels include Energy. Space changes
only the master plate. Tone crosses to a pair of compiled filters after the
plate and before the limiter. The cutoffs move once per render slice. Linux
and macOS 27 callback tests cover two makers, replacement, the Keys and
Painted taps, bypassed Space, and the return to exact dry sound at Tone's
midpoint. These performance changes stay out of the export.

## Export

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Export the piece to a file, of one pass of the loop or many | export_audio | part | A worker renders frames, including the requested lead and tail. The last limiter can take a lower ceiling. With auto gain and `kk_shown`, the lowest lift from one listen sets the gain from the first sample. Older libraries keep live gain. Checked on macOS 27 with a quiet opening and a loud ending. Live keys and Perform are not in the bounce. |
| See how far an export is, and how loud the file came out | get_state, export_audio | part | Progress and cancellation were checked with a worker on Linux and macOS 27. Ports measures integrated loudness and true peak on the file. No comparison here with an external meter. |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Set how much a stroke's height on the field changes its sound | set_depth | part | Piece writes level, filter and room send. The engine follows those edits. No end-to-end check of the depth control. |
| Pick the vibe of the piece and how much of it there is | set_vibe | part | The nine choices affect playback and export. Clean and zero give the stock bytes. A missing Patina appears in `silent` and leaves the changed room audible. No listening check from the window. |
| Set how fast strokes left alone sink through the room and fade | set_age | part | The app counts passes and gives the engine the changed strokes. Piece tests cover touched strokes and loop selection. No comparison by ear over successive passes. |

Blood builds a shared impulse and keeps separate tails for each track.
KKF Room Drive saturates the send before convolution and Room Drift moves
the wet return after it. A missing library skips just that stage.
The old room keeps its input until the setting holds for 150 ms, then rings
out. On the master, six choices use compiled KKF Patina after the plate.
The mix crosses to or from the direct path in 40 ms. Fog and Glass change
only the room.

On macOS 27 at 48 kHz, 30 seconds of the same level lane and EQ sweep at
70% amount gave these differences from the browser. The Mac export removes
the 271 frames of delay Patina reports. A second export of Tape and Fog
gave identical bytes for each.

| Vibe | Mac level minus browser | Residual after alignment | Mac start |
|---|---:|---:|---:|
| Tape | +0.0066 dB | −47.06 dB | 271 frames earlier |
| Fog | +0.0029 dB | −58.41 dB | same |
| Glass | +0.0019 dB | −62.10 dB | same |

Across three live Mac runs, median CPU during Tape fell from 18.33% of one
core to 10.57% with the KKF stages. Fog went from 12.48% to 12.29%.
Room Drive can give a DC offset on noise. On the 39.6 s Tape, Fog and Glass
renders the largest absolute channel mean at the output was 0.000299.

## Plug-in links

`plug` attaches a live helper by the device's instance id. A `native:` device
gets its delay from that link even in bypass. An effect without an answer
passes delayed dry sound; an instrument without one is silent. The callback
keeps sending blocks while stopped or muted and queues one wake per link per
device request. Notes, bends and explicit knob changes precede the block.
The instance's catalog entry takes precedence over the plug-in's. A knob not
set in the piece keeps the helper's saved value.

A bounce uses only the offline links handed to `job`, also by instance id.
Only the worker waits. A failed exchange discards the render and sets
`Job.failed()`; cancellation alone leaves it false. A device with no link
in the map passes through or stays silent, without borrowing the live one.

Checked on Linux and macOS 27 with shared memory and a stand-in helper,
including moving an effect between strips, bypass, loss and a separate
offline render. In a separate Mac app check the Plug-ins team played
AUReverb2 and Dexed at once. Killing one helper left the transport running
and the other plug-in working.
