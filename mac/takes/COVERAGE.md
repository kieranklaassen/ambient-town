# What `takes` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Walk: catch a sound with a remote's own microphone and have it land on the main station as a take | walk_catch, take_catch | no |  |
| Walk: have each catch laid as a stroke at the main station's playhead | walk_catch | no |  |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Merge the selected strokes into one stroke of one new sound | merge_strokes | part | The agent routes to Takes. Blood tests answer Render with samples, check Store and one replacement edit, and check cleanup on refusal. The app renders the full mix of the selection, including shared effects and without a tail. No listening test. |

## Instrument and effects

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| See the instruments of your own making, and which one the piece plays | list_instruments | yes | On 30 December on the Mac satellite, Mic → Made instruments listed both instruments and moved On keys when the selection loaded. |
| Hear a made instrument before loading it | audition_instrument, stop_audition | part | The Mac preview played through an offline KKF sampler and moved the output meter without changing the keys. Blood tests check Stop during decoding. Agent Stop still needs a joined app test. |
| Play a made instrument under the keys | load_instrument | yes | On the Mac, Undo switched back to Sine and Redo restored the instrument. The same key then gave the same pitch and peak in a kept WAV. The piece recovered the instrument after reopening. Load on keys also switched to a two-zone SFZ. |
| Rename a made instrument | rename_instrument | part | The editor offers Rename. Blood tests reopen a piece with the old name and check that refreshing its recipe keeps its own take number. Not tried on Mac. |
| Open an instrument file as an instrument of your own: an .sfz or a .dspreset with its samples |  | part | Open file took a folder with an SFZ and two WAVs through the Mac picker. Both readers matched the page on 2,000 generated files. WAV samples only. |
| Load less of an instrument file that did not fit the sample memory, or put its note away | import_instrument | part | All four thinning steps matched the page on generated files. Blood tests check Load less, dismissal and retry. No oversized instrument tried on Mac. |
| Export a made instrument as an SFZ or a .dspreset file with its samples | export_instrument | yes | The page read 1,000 generated exports. Blood tests unpack both kinds of zip. The Mac save panel wrote the SFZ and both WAVs in one zip. |
| Delete a made instrument | delete_instrument | part | The editor asks for confirmation. Blood tests check refusal while the piece plays it and deletion afterwards. Not tried on Mac. |
| Open the sounds of a made instrument: see where each starts and stops, its fades and its level | edit_instrument_sounds | yes | The Mac editor showed both WAVs, their durations and the five fields in seconds and dB. |
| Trim a sound of a made instrument: set where the sample starts and where it stops | edit_instrument_sounds | part | The cuts and adjusted zones matched the page on 1,400 random recipes. The Mac fields have not been exercised. |
| Fade a sound of a made instrument in and out | edit_instrument_sounds | part | Blood tests check overlapping fades and both channels. The Mac fields have not been exercised. |
| Set the level of one sound of a made instrument beside the others | edit_instrument_sounds | part | On the Mac satellite the same note peaked at 3,000 in a saved WAV, 1,503 after a −6 dB edit in the piece, and 3,000 after Undo. The edited levels and zone maps matched the page on 1,400 random recipes. |
| Give every sound of a made instrument the same fades | edit_instrument_sounds | part | Set fades for all sends only the two fades. Tested on a one-sound instrument only. |
| Hear one sound of a made instrument as it is edited | edit_instrument_sounds, stop_audition | part | Apply and hear changed just first.wav on the Mac. A Blood test checks its frames after trimming, fading and changing gain. Agent Stop still needs a joined app test. |
| Put a sound of a made instrument, or every sound, back as it was made | edit_instrument_sounds | part | Blood tests check Reset all and the empty edits list. Not tried on Mac. |
| See where an edit of a made instrument's sounds goes: to this piece, or to the instrument in the library | edit_instrument_sounds, list_instruments | yes | On the Mac, This piece lit after loading, and the note changed from following the library to keeping its own edits. |
| Save this piece's edits of a made instrument's sounds to the instrument in the library | edit_instrument_sounds | part | Blood tests check the local library and the Made request that refreshes the piece's recipe. Save to instrument not tried on Mac. |
| Save a made instrument as this piece plays it as a new instrument of the library | edit_instrument_sounds | part | Blood tests check one Made request with the piece's own take, rollback on refusal and both library recipes after simulated undo. No Mac history test yet. |
| Let go of this piece's own edits of a made instrument's sounds | edit_instrument_sounds | part | A Blood test checks that Revert removes the edits field and follows the library again. Not tried on Mac. |

## Input, MIDI and export

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Record takes with or without the input's effects; let earlier layers fade each pass | set_input_source | part | On 30 December the Mac remembered In 1, Dry and 3 dB a pass. Ports reported all three and Record captured BlackHole. Tests switch taps mid-pass and check earlier layers. A wet effect is still to be compared by ear. |
| Record the live input onto the field, in time with the loop; on and off while the loop plays | set_recording | part | On 30 December on the Mac satellite, Record started at 30 s and cut at 32 s after exactly 96,000 frames. The two WAVs joined across the wrap matched all 48,000 frames of a tone played into BlackHole (correlation 0.9999999991). The input reported 640 dropped frames on opening and none when already open. No physical microphone test. |
| Read why Record did not start, and go to the Mic tab from there | set_recording, get_live_input, show_channel | part | Mic shows the input refusal and reports a failed press. No shortcut from the refusal to Mic. |
| Keep everything that was just played as strokes, with nothing armed | keep_played | part | On 30 December on a Mac, computer keys played over the piece became takes with strokes where they were played, also across the loop edge, and Undo took the strokes away. The mix and the painted sounds became 32 s brushes. Two passes of the painted sounds, saved as WAV, line up to the frame. Keys and input together tested only in Blood. |
| See what is being played on the field, notes and sound, and press a section to keep it | set_keep_source, keep_played | part | On 30 December on a Mac, played keys were drawn with their notes as they sounded, and a press on the section kept it where it was drawn. The live input was not tried. |
| Keep what was just played into the live input, with nothing recording | keep_played, set_keep_source | yes | On 30 December with the BlackHole monitor muted, Keep took 0.773 s of dry input at the stopped playhead, 4.608 s. |
| Choose what Keep listens to: everything played, the keys, the mic, all painted sound, or the mix | set_keep_source | yes | Keep and the picker are in the top bar. All five choices were kept on the Mac on 30 December. |
| Go into a way of recording in the Record panel, see which ways are at work, and go back to the list of them | set_record_mode | part | Sing and Freeze open on the Mac without starting the microphone. Back keeps listening in Blood tests. Other ways are missing. |
| Sing, hum or whistle a line in and have it play the instrument as notes | set_sing | part | A WAV through BlackHole on the Mac returned 57.001, 64.001 and 69.001 for A3, E4 and A4. The Zone Sampler played three notes. No human singer or second input tested. |
| Play the Keys with the voice, from where the Keys are played | set_sing, set_record_mode | part | Keys has the Voice switch. Started listening from Mic only on the Mac. |
| Make mouth percussion: beatbox hits sorted into low, middle and high | set_sing | part | Three synthetic attacks through BlackHole on the Mac read low, mid, high. No human beatboxer tried. |
| Snap sung notes to the key of the piece, or sung hits to the grid | set_sing | part | Play receives the pitch and pull. Blood tests measure hit placement at three strengths. |
| Set how much Sing quantizes: what a sung note is pulled to (the piece's key, the nearest key, or nothing) and how far | set_sing | part | Blood checks a half pull to the nearest key. No Mac pitch comparison yet. |
| Have a sung note wait for its step of the grid, and move kept hits onto a grid, all the way or part of it | set_sing | part | Voice waits on the capture clock. No measurement yet. |
| Choose how readily a turn of the voice is a new note: quick, even or steady | set_sing | part | Tests count frames to the first note for each choice and check a slow drift. No human singer tried. |
| Have how loud the voice is set how loud each sung note plays | set_sing | part | Tested on synthetic audio in Blood, not on a singer. |
| Give a knob or a fader to the vowel the voice shapes, or to how loud it is, so that singing moves it | map_voice, unmap_voice, set_sing | part | On the Mac, Pick a knob assigned loudness to Perform tone. The bridge read 1 during a BlackHole tone and 0.5 in silence. The list replaces picking on the control itself. |
| Put a filter on the Keys that opens as the vowel opens | map_voice | yes | On the Mac with the KKF filter installed, synthetic oh and ah through BlackHole moved Filter Frequency from 44.7% to 79.3%. Undo removed the filter in one step. |
| Choose the two vowels a knob goes between, or learn them from the voice | set_sing | part | Blood tests use synthetic vowels. No human singer tried. |
| Shape the sound with the voice while the hands play: sung notes off, the knobs still moved | set_sing | part | On the Mac, Perform tone moved with Play notes off. No simultaneous keyboard trial. |
| Keep the voice itself too when keeping sung notes | set_sing | part | Sing keeps both channels independently of the top bar. No joined test yet. |
| Keep what was sung: the notes as the instrument played them, or the hits as slices of the voice | keep_sung | part | On 30 December the Mac kept three notes as Keys 10 (1.83 s) and three attacks as Hits 11 (0.91 s). Mute the master for this loopback test or the microphone hears the keys again. Hits cut at the press without waiting for a ringing tail. |
| See the pitch and the notes or hits that Sing hears, and read why it did not switch on | set_sing | part | Last note in Mic, six seconds of notes by agent. No pitch trace. |
| Freeze a moment: the instant that sounds now goes on as an endless still sound | freeze_moment | yes | On the Mac a silent press caught the next note. Five seconds into the kept sound, a 0.6 s A4 still read 440.1 Hz. Live input not tried. |
| Hold Freeze from a sustain pedal, a pad or a key, so a foot freezes while the hands play | map_control, get_map, unmap_control | part | Takes reports the hold to Play. No hardware pedal tried. |
| Latch a frozen moment so it sounds on with the hands free | freeze_moment | yes | Clicked Latch and the pad on the Mac. The moment stayed held until Keep. |
| Keep the frozen moment as a take with its stroke | keep_frozen | yes | On the Mac kept 11.36 s by agent and undid in one step. Also kept by button. |
| See the held sound drawn, and read why nothing was held or kept | freeze_moment | yes | Saw Waiting for sound and the held spectrum on the Mac. Blood tests cover the empty catch. |
| Open a sample, a take or a stroke as a wave to play grains from | open_grains | no |  |
| Press a spot of the wave and hear grains play from there, and drag it | play_grains | no |  |
| Keep grains sounding after the press is let go | play_grains | no |  |
| Set how long grains are, how far they scatter and how many overlap | play_grains | no |  |
| Set the pitch of the grains from the keys | play_grains | no |  |
| Scrub: switch the wave to a reel dragged under the hand | scrub_grains | no |  |
| Drag across the wave and hear the sound under the hand, either way | scrub_grains | no |  |
| Keep the last drag across the wave as a take with its stroke | keep_grains | no |  |
| Keep what the grains played as a take with its stroke | keep_grains | no |  |
| Make the open sound the instrument, as grains from the spot | keep_grains | no |  |
| See the wave, the spot and the grains drawn, and read why nothing opened, played or was kept | play_grains | no |  |
| Have a short call sound and room left to answer it, round after round | answer_piece | no |  |
| Choose where the call comes from: the key and the chord that sounds, or the selected stroke | answer_piece | no |  |
| Set how long the call and the room for the answer are | answer_piece | no |  |
| Let the answer just played become the next call | answer_piece | no |  |
| Keep what was played in answer, without the call | keep_answer | no |  |
| See where the round is and the room for the answer on the field, and read why it did not start | answer_piece | no |  |
| See something to play: a chord, a pattern or a phrase in the key, on the chord that sounds | show_prompt | no |  |
| Ask for another prompt of the same kind | show_prompt | no |  |
| Read the prompt on a stave, as ghost notes on the field and as marked keys, with its line of words | show_prompt | no |  |
| Keep what was played to a prompt | keep_played | no |  |
| Record the live input, the keys or the piece onto a tape reel | tape_reel | no |  |
| Record fast: record with the reel running at double, so playback is slow and low | tape_reel | no |  |
| Play the reel with the piece and stop it | tape_reel | no |  |
| Drag how fast the reel runs while it plays, so the pitch follows | tape_reel | no |  |
| Run the reel at half, normal or double, or reverse it | tape_reel | no |  |
| Make the tape wobble: an unsteady, drifting pitch | tape_reel | no |  |
| Play your shadow: what is played comes back seconds later, slower, backwards or lower | shadow_playing | no |  |
| Set how many seconds later the shadow returns, and how it comes back | shadow_playing | no |  |
| Keep what the reel played, moves and all, as a take with its stroke | keep_tape | no |  |
| Keep the line played under the shadow, the shadow, or both as two strokes | keep_tape, tape_reel | no |  |
| See where the head of the reel stands and how long it is, and read why nothing was recorded, played or kept | tape_reel | no |  |
| Open a sound to clean: find its sudden loud parts and ring them | clean_sound | no |  |
| Cut a ringed loud part out of the copy, or put it back | set_clean | no |  |
| Mark and cut a part that was not found | set_clean | no |  |
| Drag the edges of a part to take in more or less | set_clean | no |  |
| Choose how a cut is joined: closed up, or filled | set_clean | no |  |
| Set the crossfade length at a join | set_clean | no |  |
| Hear a sound before and after cleaning | set_clean | no |  |
| Keep the cleaned copy as a take; the original stays as it is | keep_cleaned | no |  |
| Close Clean without keeping, zoom its wave, and read what was found | clean_sound | no |  |
| Long listen: open the window, leave the input listening and keep only what stood out | open_window | no |  |
| Set how far a sound must stand out from the room to be kept | open_window | no |  |
| See what stood out, each with its clock time, and hear one | open_window | no |  |
| Keep a moment as a take | keep_moment | no |  |
| Hand all the moments to Grains | keep_moment | no |  |
| Let a moment go, or all of them | open_window | no |  |
| Sample an instrument: play its notes into the live input and have each caught and laid over the keys | sample_instrument | no |  |
| Stop, and make an instrument of the notes caught | sample_instrument | no |  |
| Choose what a key played again does: replace, or take turns | sample_instrument | no |  |
| Ask for the key that would be the most use to play next, and hear it rung | sample_instrument | no |  |
| Let the last note caught go | sample_instrument | no |  |
| Name the instrument that is being sampled | sample_instrument | no |  |
| See the keys sampled, how far each reaches, and the sample memory used | sample_instrument | no |  |
| Open a recording to pull an instrument out of: find and name its notes and hits | pull_instrument | no |  |
| Hear a moment, then keep it or let it go | pull_instrument | no |  |
| Keep every note at once, or none | pull_instrument | no |  |
| Choose the key the kept hits start from | pull_instrument | no |  |
| Name the instrument and make it from what is kept | pull_instrument | no |  |
| Close Pull instrument without making anything, zoom its wave, and read what was found | pull_instrument | no |  |
| Browse the takes and paint with one | list_sounds, set_brush, set_layout | no |  |
| Save a take as a WAV file | save_take | part | On 30 December the agent's errand wrote takes through the Mac's save panel, at full length. No control yet. |
| Delete a take | delete_take | part | On 30 December the agent's errand deleted a take on the Mac and refused one with strokes. No control yet. |
