# What `agent` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Dock the agent at the right of the field, or float it as a window | set_layout | part | The pane opens on the right only. Panels still refuses set_layout. |
| Say in words what no command of Find does and have the agent do it, without its window opening | find_tools, undo | no |  |
| Ask for a kind of sound by what it is for or by its name: something restful or relaxing, to wind down, for sleep, to study or concentrate, to breathe with, binaural beats, isochronic tones, a noise colour, 40 hertz, alpha or delta waves | get_notes | yes | Both pages and the list of topics. |
| Let an agent outside the app in over the local bridge, or shut it out; copy the line that connects Claude Code or Codex | set_outside_agent | part | In Settings, click either command, then press Command-A and Command-C. Both full lines reached the Mac's clipboard on 30 December 2026. No Copy button. |
| Have the desktop app look on this computer for the API key its agent window runs on, or stop it looking; have it look again; see where the key came from | set_agent_key | part | Keychain, the app's environment and Claude Code's settings. No login shell. |
| Pick the model the desktop app's agent window and Make ask | set_agent_model | part | An errand or tool picks the next model. No picker or Make yet. |
| See whose API key the agent on the site asks its model with: your account's own or the server's | set_agent_key | no |  |
| Give your account an API key of your own for the agent on the site, or the desktop app one from the clipboard; send the app's key to your account; have either forget its key |  | part | Paste or forget the Mac app's key only. No account transfer. |
| Open and close the agent pane and the settings and pick a section of them, bring the piece's settings up in the row over the field, open and close the sheet of what plays the Keys, open and close More of the top bar and of the row over the field, and on a small screen open the top bar's menu |  | part | Only the agent pane and its own settings here. It starts closed. |

## Making sounds, presets and chains

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Ask in words for a new sample, a new instrument preset or a new effect preset | create_sound, save_preset, save_chain, measure_patch | no |  |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Suggest strokes without painting them | propose_strokes | part | Field draws the waiting strokes. No new variants. |
| See what is proposed, who proposed it and why | list_proposals | yes | Field's Info shows the note and agent. |
| Hear a proposed stroke's sound | audition_sound | no | Select does not audition a proposal yet. |
| Keep a proposed stroke, or all of them | resolve_proposals | yes | Paint or Keep all. One drag is one edit. |
| Drop a proposed stroke, or all of them | resolve_proposals | yes | Erase or Drop all. The piece stays unchanged. |
| Say what a sketch should sound like and have that sound made and put there | fill_sketch, create_sound, generate_sound | no |  |

## Mixing

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Listen to the piece, to one sound in it, to the keys or to the live input, and hear what a change did | listen | part | Takes checked the bridge on a Mac satellite. It measured 440 and 880 Hz notes, a 440 Hz rise in brightness and A3/E4 through BlackHole. It measured Utility on a painted sound from 2.25 to 2.75 s after a 1 s lead-in, restored the transport and ranked channels with the master muted. Equal temperament only. Refuses while recording. |
| Hear a stretch of the piece, of one sound's channel or of a sound's own recording, or the seam where the loop comes round, as audio | render_audio_preview | part | The master only. The door sends a WAV; the agent window gets measurements only. |

## Talking to the model

The pane sends one message at a time. The model gets 35 tools and `use_tool`.
Calls run in order, through the same checks and asks as the door. Stop does not
undo an ask already sent. New conversation lets the old messages go.

Linux tests used a headless pane, an in-memory Keychain, a private socket and
`town.net.Test`, not a Mac, real credentials or Anthropic. They checked the
request, failures and retry, two rounds of calls, stopping and a late answer.
On a Mac against a stand-in for Anthropic, the previous build was checked
with no key, a wrong key (401), the right key and two rounds of tools, Stop
during a slow answer, and Forget. The key was not in files, logs, arguments
or request bodies. The model worker sleeps when idle. The window checks for
answers only while a request or change of settings is outstanding.

On 30 December 2026 the Mac app showed the full Agent label, the new pane
layout, Settings in place of the conversation and the prompt for a missing
key. Enter to send, wrapping, three turns, wheel scrolling and a new answer
returning the view to the top were checked there. The newest turn appears
first, with its calls in the order they ran. Following only when already at
the end is still missing.

Panels owns the Agent button. In a Mac test build with `talk` initially on,
Hide returned the whole width to the field. Opening from the top bar was
not tested here. The Linux tests check that the draft survives Hide.

`agent.json` keeps the model and automatic lookup. A key left there by the
older app is preserved but never used. Only a person's paste gives the new
app a key, under `town.ambient.agent.anthropic` in Keychain.

On a Mac, macOS ties the key to the build that saved it when the app is not
signed by a developer. The same build finds its key after a restart. Another
unsigned build cannot read it or paste over it until Forget key is pressed.
This was seen on 30 December 2026 with a test keychain. A signed app and the
Mac's own prompt for Keychain have not been tried.

## The tools of every part

The command is `blood build town.agent.main -o build/town-stdio` from `mac`,
then `build/town-stdio`. It reads `bridge.json` in `AMBIENT_LIVE_HOME` or
`~/.ambient-live`. The app starts the listener, not the command. The command
can list the last tools without the app but cannot run them. Put `town-stdio`
beside the app's executable for the two connection commands to work.

On 30 December 2026, list_strokes, add_strokes, update_strokes,
duplicate_strokes, split_strokes, remove_strokes, clear_strokes, set_tempo,
set_length (including duplicate), undo, redo, set_sound_mix and set_loop ran
through the door in the Mac app. One undo restored the piece before an edit. Redo, unchanged
calls and refusals were checked too.

On 30 December 2026, propose_strokes, list_proposals and resolve_proposals
also ran through the door in the Mac app, including keep, drop, a wait for
an answer and a wait that ran out. So did set_depth, set_age, set_seed and
undo and redo with several steps.

The audio preview ran there on the same day with twelve KKF sounds of the
town piece: ranges, a seam, a lower master, a stale revision, and 30 seconds
while other calls were answered. The WAV was measured, not listened to.
set_loop and its undo ran too, but its lane lengths were only checked on Linux.

In a Mac build that logged the lists reaching the desk, proposing, changing
tempo, undoing, keeping and dropping each sent one updated list. A refused
keep sent none. Field's Mac checks at `093ffc3c` covered keeping two
proposals in one Paint drag, undo, Erase, Keep all and Drop all. Linux tests
check that the person's answer wakes a waiting agent and opening another
piece clears the list.

On a Mac with Field at `73c214c4`, adding a 16-second drone at 2 seconds
in an 8-second loop gave the same offer in `add_strokes` and `get_state`.
Keep left 6 seconds of the drone. Extend made the loop 18 seconds and
restored all 16 seconds. Undo, explicit lengths and the last eligible sound
in a batch also worked. A reversed sound added in a separate call cleared
an earlier unanswered offer in that build.

The Linux tests check Find's matches without opening Panels.
With Ports at `d3acebfa` on a Mac,
`get_live_input` and `get_mix` agreed after `set_control` on `input.monitor`,
muting the Mic strip with `set_channel_mix`, and undoing each change.

Linux tests use the site's
sample piece and the same `town.piece.History` as the app. They apply edits,
read the answer from the changed piece and compare the score after undo
with the score before. They do not play the piece or run the Mac app.
The door tests send errands and switch the listener off and on through `Do`.

On a Mac, the door opened a listed file with quotes in its name. It refused
an unlisted file, an alias through `..` and an empty path. With a directory
blocking the recovery file, `save_now` reported failure. After removing
the directory and saving again, the edited seed came back on relaunch as
an unsaved piece with no file target. The original file was unchanged.

The Linux tests use the call and answer queue, not the Mac file dialogs.
They keep two proposals in one step, undo it, check a refused keep and drop
a proposal after a shorter piece leaves it past the end. They also check
unchanged depth, age and seed, and where a request for several undos stops.

| Tools | Works | What ran and what is missing |
|---|---|---|
| get_state | part | Transport, piece name, sounds, stroke and proposal counts, timeline revision, undo and redo, unsaved changes and Field's loop offer. Cached Cloud replies supply station, Kept, unreadable session sounds and account details, including a saved link alongside a local file and recent paths. Hints name devices that could not load. A follower gets only the station. The automatic chat snapshot omits paths, account details and the offer. Checked with supplied Cloud replies on Linux, not a live account. No engine status or settings. |
| list_sounds, get_sound | part | Library handles Factory and Takes, including filters and paging. When Library cannot find an id, get_sound can describe a numeric source in the open piece. No extra rows added to Library's pages or fresh analysis. Checked with supplied Library replies on Linux. |
| list_strokes | part | Piece's strokes in stacking order, filtered by time and sound, with selection, field settings, pass and chance draws for the current and first 16 lane passes. No selected span, place, variants, chords, ways or passes left. These omissions also apply to edit results. |
| add_strokes | part | Paints sounds already in the score, choosing free rows where needed. Asks Field about the last eligible whole sound after painting. No library lookup, new variants, selection or audio status. |
| update_strokes | part | Times, rows, size, fades, gain, mute, reverse, chance, offset, phase and automation. As for painting, a grid that restarts at each bar needs exact times with snap off. A change that does nothing makes no step. |
| duplicate_strokes | part | Copies after each original or at zero if it would not fit. Explicit shifts keep copies inside the field. Does not select the last copy. |
| split_strokes | part | Cuts at a second by id, sound or across the field. Reports unchanged named strokes and changes to fades and chance. Tested on a repeating stroke, not by listening. |
| remove_strokes, clear_strokes | part | Removes named strokes or clears the field, not the mixer strips. Does not change the selection. |
| set_tempo, set_length | yes | Piece changes tempo and length in bars or doubles the loop with its strokes. A length query reads the transport and stroke count. |
| set_depth | part | Piece rewrites the strokes in one edit. No place in the returned stroke descriptions or listening check. |
| set_age | part | Piece saves the rate and Field reads it. The app does not yet call Piece's `aged` on each pass. No passes left in the descriptions. |
| set_seed | yes | Reads, sets or draws a different seed. Reports which strokes sit out on their own lane's pass. Checked against live-mix draws on Linux. |
| propose_strokes | part | Up to 64 in memory for the open piece. Notes and free rows, using sounds already in the piece as for add_strokes. No factory variation. |
| list_proposals | yes | Waiting proposals, the last 64 answers and a timed wait for those already proposed. Answers distinguish a person from an agent. |
| resolve_proposals | part | Drop makes no edit. Keep paints the named proposals or all that fit, under the same ids, in one edit. No audio status. |
| get_mix, set_sound_mix, set_channel_mix, set_control | part | The strips already in the piece and master level. `input.monitor` is the inverse of input mute. Checked on a Mac at 0.49 and 0.5, out of range and with undo, without listening to a microphone. No merged routing, tool states, meters, effects or reverb. get_mix does not list devices. |
| undo, redo | part | Several steps, one ask at a time. Reports the count taken and canUndo and canRedo from the next labels, not the sizes of the stacks. No wait for fresh audio renders after a tempo change. |
| set_transport, seek | part | Play here, from the placed position or from the start, pause, stop and seek. Reports the resulting state, playhead, placed position and pass. Linux tests supply Desk answers, not engine playback. No loop brace in the report. |
| set_loop | yes | Changes the switch and settles the lane lengths in one step. The Linux test switches off independently looping lanes and undoes the edit. |
| set_outside_agent | yes | Reports the agents and both connection commands. Only the app can reopen a closed door. |
| get_guide, get_notes, find_tools | yes | The local guide, two pages of notes, lookup by name, area or words. Find can ask for matches with their actions and places from the web guide, including controls missing on the Mac. No remote station is connected. |
| set_theme | part | Dress reaches the desk. The Mac window has not been checked for the new colours. |
| new_session | no | The app still refuses New. |
| open_session_file, save_session_file | part | Open by picker or an exact path from `session.recentFiles`, Save and Save As, including cancellation. With `account: true` Cloud receives the unchanged arguments. Tested with a supplied Cloud reply, not an account. No file size or report of unreadable assets on local saves. |
| set_agent_key | part | Reports the source and hint, changes automatic lookup or looks again. No login shell or account. |
| set_agent_model | part | Reports the choices and saves a choice for the next request. Tested with a stand-in, not a live model. |
| ask_app_permission, set_app_update | no | The app has no permissions or updater interface. |
| get_performance | part | Audio callback load, engine rate, output latency and the app's resident memory. Missing readings are null with notes. No device breakdown, peak, dropouts or system-wide measures. Checked on Linux with supplied readings, not a live Mac. |
| render_audio_preview | part | Master ranges, wrap and seam on one pass, with revision checks. Up to 30 seconds, 15 each side of a seam. Render holds the whole lead-in in memory, so the cut must end within two minutes. No export-panel pass count, separate channel or original recording. Linux tests use supplied frames, not a running engine. |
| save_now | yes | Waits for the app's recovery copy. Success and refusal checked through the door on a Mac. |
| set_tape_speed | no | The app accepts Tape but Engine.tape does nothing. |
| set_start | part | Read, another start, a named hall, plain and undo ran through the door on a Mac. Field refuses space `plugin`. |
| set_vibe | part | Field receives the original arguments, including an amount without a new id. Checked the route on Linux, not the sound. |

**Routed to other parts.** These 212 tools go to the parts in `routes.blood`.
Field handles select_stroke, set_paint_tool, set_start and set_timeline_view in part;
Visuals handles get_visuals, list_visual_styles and show_visuals; Ports handles
export_audio; Takes handles listen, set_recording, set_keep_source, keep_played,
save_take and delete_take. See each part's coverage for its limits. These
routes were not checked end to end here. For the other names in the groups
below: **no, routed, the part does not answer yet.**

- devices: get_channel, show_channel, set_instrument, set_instrument_params, audition_instrument_preset, audition_effect_preset, add_effect, update_effect, set_knob_lfo, remove_knob_lfo, move_effect, remove_effect, replace_effect, save_effect_preset, delete_effect_preset, open_device_window, get_plugins, scan_plugins, stop_plugin_scan, set_plugin_buffer, pull_instrument, import_instrument, export_instrument, list_instruments, audition_instrument, edit_instrument_sounds, load_instrument, rename_instrument, delete_instrument
- input: sample_instrument, walk_catch, take_catch, set_live_input, get_live_input, set_input_source, set_second_input, get_audio_output, set_audio_output, set_recording, keep_played, set_keep_source, set_sing, map_voice, unmap_voice, keep_sung, save_take, delete_take, measure_latency, get_midi_map, map_midi_control, unmap_midi_control, export_audio, set_record_mode, freeze_moment, keep_frozen, open_grains, play_grains, keep_grains, answer_piece, keep_answer, show_prompt, tape_reel, shadow_playing, keep_tape, scrub_grains, clean_sound, set_clean, keep_cleaned, open_window, keep_moment, get_soundcloud, set_soundcloud, upload_to_soundcloud, get_published, set_published, unpublish_piece, get_kept_exports, set_keep_exports, save_kept_export, delete_kept_export, get_map, set_map_mode, map_control, unmap_control, get_push, set_push
- making: list_devices, get_device, create_sound, update_sound, delete_sound, generate_sound
- mix: merge_channels, split_channel, reset_peaks, set_strip_tools, set_desk
- patches: list_patches, list_packs, get_patch, load_preset, load_chain, add_chain, audition_patch, measure_patch, save_preset, save_chain, delete_patch
- performing: get_perform, go_to_scene, set_sound_in, set_dial, play_cue, add_cue, remove_cue, capture_scene, edit_scene, remove_scene, set_perform_options, reset_performance
- playing: note_on, note_off, bend_note, play_notes, set_play_tools, get_chords, set_chords, swap_chord, generate_chords, list_tunings, set_tuning, audition_tuning, set_glass, list_note_makers, set_note_maker
- session: start_audio, set_start, set_plate_look, set_layout, get_picks, set_starred, list_saved_sessions, save_session, open_session, delete_saved_session, sync_session, settle_newer_save, set_account_name, invite_person, share_session, copy_shared_session, get_stations, set_station
- sounds: audition_sound, stop_audition, save_sound_to_library, delete_library_sound, list_local_folders, remove_local_folder, clear_local_sounds, set_watched_folder
- strokes: vary_strokes, set_stroke_chords, list_stroke_ways, set_stroke_way, list_stroke_passes, play_stroke_pass, set_stroke_stay, erase_span, select_span, edit_span, select_stroke, merge_strokes, set_paint_tool, set_brush, sketch_sound, list_sketches, fill_sketch, drop_sketches, get_hand, deal_hand, set_hand, scatter_hand, list_visual_styles, list_visual_presets, get_visuals, add_visual, update_visual, randomize_visual, list_visual_looks, save_visual_look, delete_visual_look, remove_visual, set_visual_look, show_visuals, get_visual_sync, lay_pedal, lift_pedal
- transport: set_timeline_view, set_loop_brace, answer_loop_offer, set_time, set_realign, set_pass, set_link, set_marker, remove_marker, go_to_marker
