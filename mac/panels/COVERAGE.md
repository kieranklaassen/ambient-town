# What `panels` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| See the whole session | get_state, get_guide | no |  |
| Start a new session | new_session | part | File and ⌘N ask New, and the info view says it cannot be done yet. The window does not handle New yet. |
| Open a session from a file | open_session_file | part | File and ⌘O ask Open (Linux preview). No recent files in Town. |
| Save the session to a file on disk, and as another file | save_session_file | part | File, the save state, ⌘S and ⇧⌘S ask Save or SaveAs. ⇧⌘S opens the Mac's save window; no file was written in that check. |
| Export the piece to a file | export_audio | part | Export opens the sheet (checked on macOS 27).  |
| Show and hide the agent | set_layout | no | No ask to hide or show the column. |
| Have audio running; try again when it failed to start | start_audio | no |  |
| Click or press a key once so the browser lets sound through |  | no |  |
| Change the colour scheme | set_theme | no |  |
| Change how the effects and instruments are drawn: studio (3D, photographed from above) or flat | set_plate_look | no |  |
| Resize the browser, the bottom bar and the docked agent pane | set_layout | no |  |
| Switch the bottom bar between the chain and the mix | set_layout | part | Mix draws the strips. Sound still shows only track names. The mixer was checked on macOS 27. |
| Jump to the mixer along the bottom, and put it away again | set_layout | part | The Mix cell of the status bar and M do it (checked on macOS 27). Not in focus mode, which is not there yet. |
| Show and hide the info view: the box in the bottom left corner that says what the control under the pointer does | set_layout, find_tools | part | Mix, the tabs, status bar and info view have entries. Long text scrolls. ? shows and hides it (checked on macOS 27). The top bar and its menus have entries too. |
| Show the browser and put it away; on a narrow screen it is a drawer over the field | set_layout | no | Side chooses Library or Visuals, not whether the column shows. |
| Fold the bottom bar down to one row, and open it again | set_layout | part | Folds every tab. |
| Fold Randomize at the head of a sound's chain to a spine, and open it again | set_layout | no |  |
| Draw the whole page larger on a touch screen, for a finger | set_layout | no |  |
| Go full screen, and back to the window | set_layout | no |  |
| Find anything the app can do by its name, and do it or read where it is done | find_tools | no |  |
| Open the keyboard-shortcut sheet | set_layout | no |  |

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Play, pause, stop | set_transport | part | Play, Pause, Stop and the clock (checked on macOS 27). No separate pause state or last ruler position in Town. |
| Loop on or off | set_loop | part | Top bar edits only the loop switch (checked on macOS 27). No tool here. |
| Record the input, keep a pass and choose what to keep | set_recording, keep_played, set_keep_source | part | The buttons and list ask Takes. Keep and its list were checked on macOS 27, Record not: no microphone. |
| Set the key of the piece | set_play_tools | part | One edit for the root or scale; a root and its undo were checked on macOS 27. |
| Set the tuning of the piece, and the note it is built on | set_play_tools, set_tuning | part | The list changes tuning and any associated scale together (checked on macOS 27). No tuning root picker. |
| Make the piece longer or shorter | set_length | no |  |
| Choose how long before the piece comes round to the same place: every pass, a time, or never | set_realign | no |  |
| See which pass of the loop is playing; go on or back a pass, or to the first | set_pass | part | More shows the pass and goes on, back or to the first (going on was checked on macOS 27).  |
| Tap the tempo in | set_tempo | no |  |
| Set the tempo | set_tempo | no |  |

## Mixing

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Read the mixer and the output meter | get_mix | part | The strips show left and right peaks. Top bar shows the louder side of Master (Linux preview). Town has no RMS or limiter reduction. No get_mix yet. |
| Read what an effect's display shows while the sound plays: a compressor's gain reduction, where an LFO stands, what a tracker follows | listen, get_mix | no |  |
| Level, pan, mute and solo a sound | set_sound_mix | part | In Mix, including sounds sharing a strip. No tool yet. |
| Mute and solo the keys and the mic | set_channel_mix | part | In Mix. No tool yet. |
| Reset the highest peak a strip holds, or every strip's | reset_peaks, get_mix | part | Press the peak, the meter or Reset peaks, or call reset_peaks. No get_mix yet. |
| Merge two channels of the mix into one | merge_channels, get_mix | no |  |
| Split a merged sound off its channel again | split_channel, get_mix | no |  |
| Put the mix on a desk or take it off, turn how much of the desk there is and its hiss, and hold it against the desk before | set_desk, get_mix | no |  |
| Take one channel off the desk of the mix, and put it back | set_desk, remove_effect, get_channel | no |  |
| Take solo off every strip | set_sound_mix, set_channel_mix | part | Clear in Mix. No tools yet. |
| Switch a strip's ambient EQ and compressor, and the master's limiter, on and off | set_strip_tools | part | In Mix. No tool yet. |
| Set the Master's reverb (its mix, decay, damping and pre-delay) and gain | set_control | part | Gain in Mix. No reverb controls or tool yet. |
| Level and pan of the Keys, of all strokes together and of the Mic | set_control | part | Keys and Mic in Mix. No all-strokes controls or tool yet. |

## Instrument and effects

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Show the chain of another channel: a sound, the Keys, the Mic or the Master | show_channel | part | The tabs and `show_channel` turn to it. No chain is drawn yet. |
| Open the effects of the sound a stroke or a sample plays | show_channel | no |  |
| Read a channel's instrument and effects | get_channel | no |  |
| Turn the instrument's knobs | set_instrument_params | no |  |
| Turn an effect's knobs, bypass it | update_effect | no |  |
| Put an LFO on a knob of an effect, so the knob's value swings by itself | set_knob_lfo | no |  |
| Set an LFO's shape, its rate and its depth | set_knob_lfo | no |  |
| See which knobs an LFO moves, and how | get_channel | no |  |
| Take an LFO off a knob | remove_knob_lfo | no |  |
| Put a knob, a fader or a dial back to its default | update_effect, set_instrument_params, set_channel_mix, set_control, set_dial | no |  |
| Drag a point on an effect's display: an EQ band, a filter's cutoff, a compressor's threshold | update_effect | no |  |
| Reorder effects | move_effect | no |  |
| Remove an effect | remove_effect | no |  |
| Drag an effect into a chain, between two of its effects | add_effect | no |  |
| Swap an effect for another, in its place in the chain | replace_effect | no |  |
