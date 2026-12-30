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
| Turn the live input on and off | set_live_input, get_live_input | no |  |
| Hear myself (the monitor), level and pan of the live input | set_control | no |  |
| Measure round-trip latency | measure_latency | no |  |
| Pick the input device and its channels: stereo, mono, or one input alone | set_input_source, get_live_input | no |  |
| Play two input devices in at the same time: a second device beside the first, with its own channels and level | set_second_input, get_live_input | no |  |
| Make the second input device a voice over: dry over the music, past the reverb | set_second_input, get_live_input | no |  |
| Take another program's audio in as the live input: a channel it sends over Ableton Link | get_live_input, set_input_source, set_live_input, get_state | no | Waits for the same choice. |
| Pick the output device the sound goes to | set_audio_output, get_audio_output | no |  |
| Pick the buffer the output device is asked for, from the smallest to 2048 frames | set_audio_output, get_audio_output | no |  |
| Connect MIDI keyboards, choose which is listened to, and hold notes with the sustain pedal |  | part | Keyboards connect by themselves, one can be chosen and is remembered, and whole messages go to Play (checked on macOS 27 with a virtual keyboard, no real one). The picker is not drawn. Play decides the notes and holds them under the pedal. Two keyboards with the same name are let go of together. |
| Export the piece to a file, of one pass of the loop or many | export_audio | part | `export_audio` writes to Downloads from the running app (checked on macOS 27 with the town piece, by an agent in a terminal). The app does not give the engine the piece's sounds when it opens, so until then every export is silent and says so. No sheet. |
| Choose what an export writes: a WAV, an MP3 or both | export_audio | part | WAV, MP3 or both from one render, by `export_audio`. No sheet. |
| Choose an export's shape: a one shot with its tail, a loop that ends on the loop's edge, or a fade-out that plays on past the last pass and fades to silence | export_audio | part | All three, by `export_audio`. No sheet. |
| Set how many seconds an export's fade-out takes | export_audio | part | From `export_audio`. No sheet. |
| Choose how an export comes in: as the piece is, the whole of it on one slow fade, or layer by layer | export_audio | part | As it is, or on one fade. Layer by layer is refused: it needs a fade for each stroke in the engine. |
| Set how many seconds an export takes to come in | export_audio | part | From `export_audio`. No sheet. |
| Set how many passes an export holds | export_audio | part | From `export_audio`. No sheet. |
| See how far an export is, and how loud the file came out | get_state, export_audio | part | Loudness, peak and length come back with the file, and `Town.bounce` says how far the render is. `get_state` has none of it, and no sheet shows it. Auto gain is not yet applied to the whole file as today. |
| Play an exported file back, or save it again; play a kept export back from the account |  | no |  |
