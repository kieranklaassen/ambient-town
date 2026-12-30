# What `ports` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Keep in time with other Link apps: join and leave the session | set_link | no | Off until Kieran chooses how: Ableton's library is GPL or by agreement. |
| Share play and stop with Link peers | set_link | no | Waits for the same choice. |
| Send the master to Link peers as audio | set_link | no | Waits for the same choice. |
| See which programs are in the Link session, by name where they have one | set_link | no | Waits for the same choice. |

## Input, MIDI and export

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Turn the live input on and off | set_live_input, get_live_input | part | macOS is asked for the microphone the first time it is switched on; allowed, refused and switched off meanwhile were each checked on macOS 27, in an app bundle that says what the microphone is for. The app needs `NSMicrophoneUsageDescription` when it is packaged. It waits for the engine to open inputs, so nothing is heard yet. In the Devices sheet too, which nothing in the window opens yet. |
| Hear myself (the monitor), level and pan of the live input | set_control | no |  |
| Measure round-trip latency | measure_latency | no | Refused with its reason: the engine cannot measure it yet. |
| Pick the input device and its channels: stereo, mono, or one input alone | set_input_source, get_live_input | part | The devices are listed and followed as they come and go, and the choice is remembered (checked on macOS 27 with virtual devices, no real one). It waits for the engine to open inputs, so nothing is heard yet. In the Devices sheet too, which nothing in the window opens yet. |
| Play two input devices in at the same time: a second device beside the first, with its own channels and level | set_second_input, get_live_input | part | Chosen, remembered and never the first input's device (virtual devices only). It waits for the engine to open inputs, so nothing is heard yet. In the Devices sheet too, which nothing in the window opens yet. |
| Make the second input device a voice over: dry over the music, past the reverb | set_second_input, get_live_input | part | Chosen and remembered. It waits for the engine to open inputs, so nothing is heard yet. In the Devices sheet too, which nothing in the window opens yet. |
| Take another program's audio in as the live input: a channel it sends over Ableton Link | get_live_input, set_input_source, set_live_input, get_state | no | Waits for the same choice. |
| Pick the output device the sound goes to | set_audio_output, get_audio_output | part | Chosen and remembered, back to the Mac's own output while it is unplugged. The engine does not move the sound yet. In the Devices sheet too, which nothing in the window opens yet. |
| Pick the buffer the output device is asked for, from the smallest to 2048 frames | set_audio_output, get_audio_output | part | Chosen and remembered. The engine does not take it up yet. In the Devices sheet too, which nothing in the window opens yet. |
| Connect MIDI keyboards, choose which is listened to, and hold notes with the sustain pedal |  | part | Keyboards connect by themselves, one can be chosen and is remembered, and whole messages go to Play (checked on macOS 27 with a virtual keyboard, no real one). The picker is in the Devices sheet, which nothing in the window opens yet. Play decides the notes and holds them under the pedal. Two keyboards with the same name are let go of together. |
| Export the piece to a file, of one pass of the loop or many | export_audio | part | `export_audio` writes to Downloads from the running app (checked on macOS 27 with the town piece, by an agent in a terminal). The town piece is as long as today's and 0.3 dB louder: the four sounds the app renders come out up to 0.8 dB louder or quieter than today's. In the Export sheet too, which nothing in the window opens yet. |
| Choose what an export writes: a WAV, an MP3 or both | export_audio | part | WAV, MP3 or both from one render, by `export_audio`. In the Export sheet too, which nothing in the window opens yet. |
| Choose an export's shape: a one shot with its tail, a loop that ends on the loop's edge, or a fade-out that plays on past the last pass and fades to silence | export_audio | part | All three, by `export_audio`. In the Export sheet too, which nothing in the window opens yet. |
| Set how many seconds an export's fade-out takes | export_audio | part | From `export_audio`. In the Export sheet too, which nothing in the window opens yet. |
| Choose how an export comes in: as the piece is, the whole of it on one slow fade, or layer by layer | export_audio | part | As it is, or on one fade. Layer by layer is refused: it needs a fade for each stroke in the engine. In the Export sheet too, which nothing in the window opens yet. |
| Set how many seconds an export takes to come in | export_audio | part | From `export_audio`. In the Export sheet too, which nothing in the window opens yet. |
| Set how many passes an export holds | export_audio | part | From `export_audio`. In the Export sheet too, which nothing in the window opens yet. |
| See how far an export is, and how loud the file came out | get_state, export_audio | part | Loudness, peak and length come back with the file, and `Town.bounce` says how far the render is. `get_state` has none of it. The Export sheet shows both, can call a render off and shows the file in Finder, but nothing in the window opens it yet. Auto gain is not yet applied to the whole file as today. |
| Play an exported file back, or save it again; play a kept export back from the account |  | no |  |
