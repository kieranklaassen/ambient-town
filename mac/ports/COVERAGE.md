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

On macOS 27 the Devices button in the status bar and Export in the top bar opened these sheets with Panels `ad5c4354`. Escape and a click outside closed them. The checks used a virtual MIDI keyboard, BlackHole and an aggregate device, not physical hardware. VoiceOver was not tested.

Ports lists all MIDI input and output names on the desk. Play can reserve one input alongside the keyboard picker. With the picker off, a virtual CoreMIDI source sent a note to the reserved input and releasing it sent `MidiGone`. This does not lock the device against other apps. A read-only Blood probe found no Push USB interface on the Mac satellite. Display transfers are not implemented.

The app bundle needs `NSMicrophoneUsageDescription`. With an output that also takes input, macOS can ask at launch. The window and agent stayed usable during the prompt. With BlackHole on both sides, mute the Mic strip to avoid feeding the output back into itself. Changing the buffer during a take can lose input while the engine refills it.

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Turn the live input on and off | set_live_input, get_live_input | yes | Checked permission granted, refused and switched off while waiting. The engine received 48 kHz audio. |
| Hear myself (the monitor), level and pan of the live input | set_control, set_channel_mix, get_live_input | part | The Mic strip's M and `set_channel_mix` mute the monitor. `get_live_input` reports the inverse of mute, level and pan. `set_control` still refuses `input.monitor`. |
| Measure round-trip latency | measure_latency | no | Refused with its reason: the engine cannot measure it yet. |
| Pick the input device and its channels: stereo, mono, or one input alone | set_input_source, get_live_input | yes | A UID or unique name picks the device. Checked Right, restart and unplugging and reconnecting a named device. Ports sends the choice to the desk and asks Takes about recording settings. |
| Play two input devices in at the same time: a second device beside the first, with its own channels and level | set_second_input, get_live_input | yes | Both opened and closed together. Any other device skips the first. |
| Make the second input device a voice over: dry over the music, past the reverb | set_second_input, get_live_input | part | The engine reported the second input playing with voice over on. The dry path was not checked by ear. |
| Take another program's audio in as the live input: a channel it sends over Ableton Link | get_live_input, set_input_source, set_live_input, get_state | no | Waits for the same choice. |
| Pick the output device the sound goes to | set_audio_output, get_audio_output | yes | The engine switched outputs and fell back to the system output on unplug. The desk reports frames and delay, not the actual device UID. |
| Pick the buffer the output device is asked for, from the smallest to 2048 frames | set_audio_output, get_audio_output | yes | Min asks for 128 within the device range. At 48 kHz, BlackHole gave 128 frames (2.7 ms) and 512 (10.7 ms). A matching reading is hidden for up to 300 ms after a change, not an acknowledgement from the device. |
| Connect MIDI keyboards, choose which is listened to, and hold notes with the sustain pedal |  | part | Devices remembers a keyboard. Ports sends whole messages and disconnections to Play. Playing notes and holding them under the sustain pedal are pending in Play. Two keyboards with the same name share a disconnection notice. |
| Export the piece to a file, of one pass of the loop or many | export_audio | part | The town piece in Downloads lasted 39.6 s, as today, at −19.8 LUFS against −20.1. The four source renders differed by up to 0.8 dB. Whole-file Auto gain is missing. |
| Choose what an export writes: a WAV, an MP3 or both | export_audio | yes | Both use one render. The Blood MP3 encoder was checked by decoding and measuring, not by ear. |
| Choose an export's shape: a one shot with its tail, a loop that ends on the loop's edge, or a fade-out that plays on past the last pass and fades to silence | export_audio | yes | All three checked through the running app. |
| Set how many seconds an export's fade-out takes | export_audio | yes | |
| Choose how an export comes in: as the piece is, the whole of it on one slow fade, or layer by layer | export_audio | part | As it is, or on one fade. Layer by layer needs a fade for each stroke in the engine. |
| Set how many seconds an export takes to come in | export_audio | yes | For the whole piece. |
| Set how many passes an export holds | export_audio | yes | |
| See how far an export is, and how loud the file came out | get_state, export_audio | part | The sheet shows progress, loudness, peak and length, can call a render off and shows the file in Finder. `get_state` lacks progress. |
| Play an exported file back, or save it again; play a kept export back from the account |  | no | Show in Finder opens the folder. Playback and saving again are missing. Cloud owns kept exports. |
