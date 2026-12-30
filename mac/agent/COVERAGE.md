# What `agent` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Dock the agent at the right of the field, or float it as a window | set_layout | no |  |
| Say in words what no command of Find does and have the agent do it, without its window opening | find_tools, undo | no |  |
| Ask for a kind of sound by what it is for or by its name: something restful or relaxing, to wind down, for sleep, to study or concentrate, to breathe with, binaural beats, isochronic tones, a noise colour, 40 hertz, alpha or delta waves | get_notes | yes | Both pages and the list of topics. |
| Let an agent outside the app in over the local bridge, or shut it out; copy the line that connects Claude Code or Codex | set_outside_agent | part | Settings can ask for both commands and switch the door either way. No switch or copy button in the window yet. |
| Have the desktop app look on this computer for the API key its agent window runs on, or stop it looking; have it look again; see where the key came from | set_agent_key | no |  |
| Pick the model the desktop app's agent window and Make ask | set_agent_model | no |  |
| See whose API key the agent on the site asks its model with: your account's own or the server's | set_agent_key | no |  |
| Give your account an API key of your own for the agent on the site, or the desktop app one from the clipboard; send the app's key to your account; have either forget its key |  | no |  |
| Open and close the agent pane and the settings and pick a section of them, bring the piece's settings up in the row over the field, open and close the sheet of what plays the Keys, open and close More of the top bar and of the row over the field, and on a small screen open the top bar's menu |  | no |  |

## Making sounds, presets and chains

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Ask in words for a new sample, a new instrument preset or a new effect preset | create_sound, save_preset, save_chain, measure_patch | no |  |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Suggest strokes without painting them | propose_strokes | no |  |
| See what is proposed, who proposed it and why | list_proposals | no |  |
| Hear a proposed stroke's sound | audition_sound | no |  |
| Keep a proposed stroke, or all of them | resolve_proposals | no |  |
| Drop a proposed stroke, or all of them | resolve_proposals | no |  |
| Say what a sketch should sound like and have that sound made and put there | fill_sketch, create_sound, generate_sound | no |  |

## Mixing

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Listen to the piece, to one sound in it, to the keys or to the live input, and hear what a change did | listen | no |  |
| Hear a stretch of the piece, of one sound's channel or of a sound's own recording, or the seam where the loop comes round, as audio | render_audio_preview | no |  |

## The tools of every part

The command is `blood build town.agent.main -o build/town-stdio` from `mac`,
then `build/town-stdio`. It reads `bridge.json` in `AMBIENT_LIVE_HOME` or
`~/.ambient-live`. The app starts the listener, not the command. The command
can list the last tools without the app but cannot run them. Put `town-stdio`
beside the app's executable for the two connection commands to work.

The Linux tests use the piece that ships with the site. They check the asks,
not an edit applied to a running Mac app. The app still refuses Edit, Undo and
Redo. No tool that depends on one of them is marked yes. The agent pane, the
model and the connection buttons are not part of this build.

The previous door ran on a Mac: denied calls, listing, reads, seek and stdio.
The changes below ran on Linux. A stand-in window answered after 32 seconds
over stdio. The tests pass an errand and answer back, and shut and reopen the
listener through `Do`. The runner's file watch and quit hook still need the
app to call them. Neither wake-ups nor CPU use have been measured here.

| Tools | Works | What ran and what is missing |
|---|---|---|
| get_state | part | The transport, the piece's name, its sounds and stroke count. No history, account, engine status, settings or other panels. |
| list_sounds, get_sound | part | Numeric sources in the piece only. No catalog, tags, packs, recipes, source and family filters or fresh analysis. |
| list_strokes | part | The clips on brush tracks, with time and sound filters. No selection, variants or pass descriptions. |
| add_strokes, update_strokes, duplicate_strokes, split_strokes, remove_strokes, clear_strokes, set_tempo, set_length | no | Refused until Piece can write the strokes, crossfades, level lanes, ageing and beats together. |
| get_mix, set_sound_mix, set_channel_mix, set_control | part | The strips already in the piece and master level. No merged routing, tool states, meters, effects, monitor, reverb or device settings. Town does not report whether audio is available. |
| undo, redo | part | One ask for one step. No history counts or several steps at once. |
| set_transport, seek | part | Play here, stop and seek. No pause, placed start, brace or pass count. The test answers a seek, not the engine. |
| set_loop | part | Asks for loop on or off. The app still refuses the edit. |
| set_outside_agent | yes | Reports the agents and both connection commands. Only the app can reopen a closed door. |
| get_guide, get_notes, find_tools | yes | The local guide, two pages of notes, lookup by name, area or words. No remote station is connected. |
| set_theme | part | Dress reaches the desk. The Mac window has not been checked for the new colours. |
| new_session, save_session_file | no | New and Save are still refused by the app. Save is only requested for a piece already on a file, without Save As or an account choice. |
| ask_app_permission, get_performance, list_proposals, open_session_file, propose_strokes, render_audio_preview, resolve_proposals, save_now, set_age, set_agent_key, set_agent_model, set_app_update, set_depth, set_seed, set_start, set_tape_speed, set_vibe | no | Not built. Save to a file is not the browser's save_now. Open does not check recent files yet. |

**No: routed, the part does not answer yet.** These 208 tools go to the parts
in `routes.blood`. The groups below are the areas from the tool catalog.

- devices: get_channel, show_channel, set_instrument, set_instrument_params, audition_instrument_preset, audition_effect_preset, add_effect, update_effect, set_knob_lfo, remove_knob_lfo, move_effect, remove_effect, replace_effect, save_effect_preset, delete_effect_preset, open_device_window, get_plugins, scan_plugins, stop_plugin_scan, set_plugin_buffer, pull_instrument, import_instrument, export_instrument, list_instruments, audition_instrument, edit_instrument_sounds, load_instrument, rename_instrument, delete_instrument
- input: sample_instrument, walk_catch, take_catch, set_live_input, get_live_input, set_input_source, set_second_input, get_audio_output, set_audio_output, set_recording, keep_played, set_keep_source, set_sing, map_voice, unmap_voice, keep_sung, save_take, delete_take, measure_latency, get_midi_map, map_midi_control, unmap_midi_control, export_audio, set_record_mode, freeze_moment, keep_frozen, open_grains, play_grains, keep_grains, answer_piece, keep_answer, show_prompt, tape_reel, shadow_playing, keep_tape, scrub_grains, clean_sound, set_clean, keep_cleaned, open_window, keep_moment, get_soundcloud, set_soundcloud, upload_to_soundcloud, get_published, set_published, unpublish_piece, get_kept_exports, set_keep_exports, save_kept_export, delete_kept_export, get_map, set_map_mode, map_control, unmap_control, get_push, set_push
- making: list_devices, get_device, create_sound, update_sound, delete_sound, generate_sound
- mix: merge_channels, split_channel, reset_peaks, set_strip_tools, set_desk, listen
- patches: list_patches, list_packs, get_patch, load_preset, load_chain, add_chain, audition_patch, measure_patch, save_preset, save_chain, delete_patch
- performing: get_perform, go_to_scene, set_sound_in, set_dial, play_cue, add_cue, remove_cue, capture_scene, edit_scene, remove_scene, set_perform_options, reset_performance
- playing: note_on, note_off, bend_note, play_notes, set_play_tools, get_chords, set_chords, swap_chord, generate_chords, list_tunings, set_tuning, audition_tuning, set_glass, list_note_makers, set_note_maker
- session: start_audio, set_plate_look, set_layout, get_picks, set_starred, list_saved_sessions, save_session, open_session, delete_saved_session, sync_session, settle_newer_save, set_account_name, invite_person, share_session, copy_shared_session, get_stations, set_station
- sounds: audition_sound, stop_audition, save_sound_to_library, delete_library_sound, list_local_folders, remove_local_folder, clear_local_sounds, set_watched_folder
- strokes: vary_strokes, set_stroke_chords, list_stroke_ways, set_stroke_way, list_stroke_passes, play_stroke_pass, set_stroke_stay, erase_span, select_span, edit_span, select_stroke, merge_strokes, set_paint_tool, set_brush, sketch_sound, list_sketches, fill_sketch, drop_sketches, get_hand, deal_hand, set_hand, scatter_hand, list_visual_styles, list_visual_presets, get_visuals, add_visual, update_visual, randomize_visual, list_visual_looks, save_visual_look, delete_visual_look, remove_visual, set_visual_look, show_visuals, get_visual_sync, lay_pedal, lift_pedal
- transport: set_timeline_view, set_loop_brace, answer_loop_offer, set_time, set_realign, set_pass, set_link, set_marker, remove_marker, go_to_marker
