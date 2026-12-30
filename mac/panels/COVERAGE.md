# What `panels` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| See the whole session | get_state, get_guide | part | Agent returned session, transport, timeline, kept items and the guide on macOS 27. The report does not cover every pane. |
| Start a new session | new_session | yes | File and ⌘N ask for confirmation first. On macOS 27 Escape left the piece alone and New session cleared it. Agent handles new_session. |
| Open a session from a file | open_session_file | yes | File → Open loaded town.ambient on macOS 27. After relaunch, Open recent reopened it. Agent handles open_session_file. |
| Save the session to a file on disk, and as another file | save_session_file | part | File, the save state, ⌘S and ⇧⌘S ask Save or SaveAs. ⇧⌘S opens the Mac's save window; no file was written in that check. |
| Export the piece to a file | export_audio | part | Export opens the sheet (checked on macOS 27).  |
| Show and hide the agent | set_layout | part | Agent asks Talk. Only a person can open or close it. The layout reports `agentOpen` (Linux tests). |
| Have audio running; try again when it failed to start | start_audio | part | On macOS 27 start_audio returned live at 48 kHz. A failed output retries the system default, not the last device. Not tested with a failed device on Mac. |
| Click or press a key once so the browser lets sound through |  | yes | The native window starts audio without a browser gesture. |
| Change the colour scheme | set_theme | yes | Nine schemes in Settings. Graphite to Paper and back on macOS 27. Agent handles set_theme. |
| Change how the effects and instruments are drawn: studio (3D, photographed from above) or flat | set_plate_look | part | Settings and the tool switch Studio and Flat on macOS 27. Studio draws raised dials, lamps and bevels in Blood, not a 3D scene. The choice lasts until quit. Colours follow the catalog category. |
| Resize the browser, the bottom bar and the docked agent pane | set_layout | no | The window sets fixed pane sizes. |
| Switch the bottom bar between the chain and the mix | set_layout | part | Mix draws the strips (macOS 27). Sound shows the picked chain or a list of sounds (Linux preview). |
| Jump to the mixer along the bottom, and put it away again | set_layout | part | Mix and M work on macOS 27. Linux tests check the separate Focus bar and Escape. The window still needs to mount the bar in Focus. |
| Enter focus mode and leave it | set_layout | part | Focus, Escape to leave and `focus` ask the window (Linux tests). The window decides what stays visible. |
| Show and hide the info view: the box in the bottom left corner that says what the control under the pointer does | set_layout, find_tools | part | Mix, the tabs, status bar and info view have entries. Long text scrolls. ? shows and hides it (checked on macOS 27). The top bar and its menus have entries too. |
| Show the browser and put it away; on a narrow screen it is a drawer over the field | set_layout | part | Browser hides and restores the column (macOS 27). `browserShown` asks the window (Linux tests). No drawer here. |
| Fold the bottom bar down to one row, and open it again | set_layout | part | Folds every tab. |
| Fold Randomize at the head of a sound's chain to a spine, and open it again | set_layout | no | No Randomize plate. |
| Draw the whole page larger on a touch screen, for a finger | set_layout | no | No touch scale in the native window. |
| Go full screen, and back to the window | set_layout | no | No full-screen request in the window contract. |
| Find anything the app can do by its name, and do it or read where it is done | find_tools | part | ⌘K runs panel commands, field tools and marker jumps. It lists up to five web references from Agent. References cannot run. |
| Open the keyboard-shortcut sheet | set_layout | part | ⌘/ and Settings open the shortcuts. The list covers panel keys, field tools and marker jumps only. |

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Play, pause, stop | set_transport | yes | On macOS 27, Pause held at 9.97 s, Play resumed, Stop returned to the placed 8.53 s and a second Stop to zero. Shift+Space paused. Space played from the placed position and stopped there. set_pass reported both times. |
| Loop on or off | set_loop | yes | Top bar edits the loop switch (checked on macOS 27). Agent handles set_loop. |
| Record the input, keep a pass and choose what to keep | set_recording, keep_played, set_keep_source | part | Keep, ⇧⌘C and the source list reached Takes on macOS 27. Record was not checked: no microphone. |
| Set the key of the piece | set_play_tools | part | One edit for the root or scale; a root and its undo were checked on macOS 27. |
| Set the tuning of the piece, and the note it is built on | set_play_tools, set_tuning | part | The list changes tuning and any associated scale together (checked on macOS 27). No tuning root picker. |
| Make the piece longer or shorter | set_length | part | Length in bars in Settings and Find. Linux tests check the edit. No seconds entry here. |
| Choose how long before the piece comes round to the same place: every pass, a time, or never | set_realign | yes | On macOS 27 set_realign reported 608 seconds for ten minutes on a 32-second piece. Off restored all four lanes to 32 seconds. |
| See which pass of the loop is playing; go on or back a pass, or to the first | set_pass | yes | More and set_pass count from one. On macOS 27 the live tool showed pass 7. With all ten strokes at 50% chance, the skipped IDs matched live-mix on passes 1, 6, 7, 8, 14 and 7 again. |
| Tap the tempo in | set_tempo | part | Settings averages up to five taps. Linux tests check the interval and the reset after two seconds. Not tapped on a Mac. |
| Set the tempo | set_tempo | yes | Settings and Find. On macOS 27, `tempo 96` took town.ambient from 32 to 40 seconds; Undo restored 32. Agent handles set_tempo. |

## Mixing

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Read the mixer and the output meter | get_mix | part | Stereo peaks, Master RMS and limiter reduction appeared while town.ambient played on macOS 27. Linux tests check the two-second reduction hold. No meter readings in the tool here. |
| Read what an effect's display shows while the sound plays: a compressor's gain reduction, where an LFO stands, what a tracker follows | listen, get_mix | part | Master limiter reduction only. Takes owns listen. No live knob positions or tracker readings here. |
| Level, pan, mute and solo a sound | set_sound_mix | part | In Mix, including sounds sharing a strip. Agent handles set_sound_mix. Merged channels not checked. |
| Mute and solo the keys and the mic | set_channel_mix | yes | In Mix. Agent handles set_channel_mix. |
| Reset the highest peak a strip holds, or every strip's | reset_peaks, get_mix | part | Press the peak, the meter or Reset peaks, or call reset_peaks. Agent handles get_mix. Peak readback not checked. |
| Merge two channels of the mix into one | merge_channels, get_mix | yes | On macOS 27 I chose Tape Echo over Chorus and undid the merge. A separate merge_channels kept AUDelay at 0.34 through merge and Undo. |
| Split a merged sound off its channel again | split_channel, get_mix | yes | The two-sound menu restored Hill wind to its own strip on macOS 27. After split_channel, Warm pad no longer shared Low drone's EQ or compressor. |
| Put the mix on a desk or take it off, turn how much of the desk there is and its hiss, and hold it against the desk before | set_desk, get_mix | yes | On macOS 27, Iron Desk kept 158% Amount and 20% Hiss through Compare with no desk and back. set_desk reported 127% and 17% and compared to no desk. |
| Take one channel off the desk of the mix, and put it back | set_desk, remove_effect, get_channel | yes | Press the desk name below the strip, or Put back for all. On macOS 27 Low drone D left and returned. Taking Mic off and back by tool changed the count from six to five to six. |
| Take solo off every strip | set_sound_mix, set_channel_mix | part | Clear in Mix. No tools yet. |
| Switch a strip's ambient EQ and compressor, and the master's limiter, on and off | set_strip_tools | yes | In Mix. On macOS 27 the tool enabled Low drone's EQ and compressor and bypassed the Master limiter. |
| Set the Master's reverb (its mix, decay, damping and pre-delay) and gain | set_control | part | Master gain in Mix and the chain. Reverb knobs only for a reverb in the inserts. Agent handles set_control. |
| Level and pan of the Keys, of all strokes together and of the Mic | set_control | part | Keys and Mic in Mix. No all-strokes controls here. Agent handles set_control. |

CPU info showed 676 MiB of resident process memory on macOS 27. This
excludes separate plug-in hosts. Agent owns get_performance.

## Instrument and effects

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Show the chain of another channel: a sound, the Keys, the Mic or the Master | show_channel | part | Chain of, tabs and strip arrows. Sound and Master have sideways page buttons. Keys scrolls beside Play. Mic shows the strip and chain beside Takes on macOS 27. |
| Open the effects of the sound a stroke or a sample plays | show_channel | part | Sound follows the selection or brush. Merged sounds share a chain. |
| Read a channel's instrument and effects | get_channel | part | Both looks use the catalog. Missing libraries and devices the engine could not load show why they are silent. On macOS 27 get_channel reported the Mic's Chorus settings, including its LFO. |
| Turn the instrument's knobs | set_instrument_params | yes | Keys shows the chain after Play. On macOS 27 I switched Sine to Drone and separately checked Sine gain at 0.61 through the tool. |
| Turn an effect's knobs, bypass it | update_effect | yes | Drag, Shift, typed values, choices and the lamp. On macOS 27 the tool bypassed Chorus and set depth to 27 in one edit. |
| Put an LFO on a knob of an effect, so the knob's value swings by itself | set_knob_lfo | part | Click the knob name. A right-click did not open the menu on macOS 27. Audible modulation not verified. |
| Set an LFO's shape, its rate and its depth | set_knob_lfo | yes | Seven shapes, rate and depth. On macOS 27 get_channel confirmed triangle at 0.25 Hz and 51% depth from the panel, and 0.83 Hz and 19% from the tool. |
| See which knobs an LFO moves, and how | get_channel | part | A red arc marks the range. No live position. |
| Take an LFO off a knob | remove_knob_lfo | yes | On macOS 27 Remove LFO cleared the Chorus Rate entry and the tool cleared Mix. |
| Put a knob, a fader or a dial back to its default | update_effect, set_instrument_params, set_channel_mix, set_control, set_dial | part | Double-click a knob, fader or pan dial. |
| Drag a point on an effect's display: an EQ band, a filter's cutoff, a compressor's threshold | update_effect | no | The catalog plates have knobs, not interactive graphs. |
| Reorder effects | move_effect | yes | Drag the name. On macOS 27 the tool moved Tape Echo ahead of Chorus. |
| Remove an effect | remove_effect | yes | The cross removes an insert. On macOS 27 the tool removed AUDelay and Undo brought it back. |
| Drag an effect into a chain, between two of its effects | add_effect | yes | On macOS 27 add_effect put Chorus on Mic at index 0 and Undo removed it. Dragging Hall Reverb from Effects between Plate Reverb and Chorus put it at index 1, with the Chorus LFO intact. |
| Swap an effect for another, in its place in the chain | replace_effect | yes | Swap cell or Q, then search. On macOS 27 the tool swapped AUDelay for Chorus and Undo restored the edited value of 0.21. |

On macOS 27, Settings → Plug-ins opened the host. In Keys, swapping Sine
for Dexed and adding AUReverb2 put both plates in the chain. Edit opened
each plug-in's own window. Dexed paged to the second of 16 sets of knobs.
The plates use normalized values. Use Edit for each plug-in's own units.
The first add_effect reply said AUDelay was not connected yet. A second later
get_channel reported its editor and all three exposed knobs.

On macOS 27, the compiled KKF sounds for town.ambient played on Space and
drove the Master meters. With a stand-in catalog, the Master chain paged to the last
effect and reported missing libraries. A copy with Tape Echo loaded from KKF
accepted a drag and undo, typed milliseconds, a change of heads by mouse and
keyboard, and a swap with Q. Chain of switched from Master to Warm pad Dm9.
In the Linux preview with the same catalog, the Keys
strip stayed fixed while a 955-point placeholder for Play and the devices
scrolled together. Blood 0.0.22 gives the wheel only to the innermost input
handler. Scroll over gaps or use the page buttons on Sound and Master.

Factory presets and instrument choices come from the catalog. Not included:
saved presets, Randomize, displays with
draggable points, photographed plates and adding a whole saved chain.
