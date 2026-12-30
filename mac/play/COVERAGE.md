# What `play` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Vary a stroke again: another variant of its sound | vary_strokes | part | Factory sounds only. Play checks notes and available variants before the edit, not whether the renderer has every plug-in. |
| Give a stroke several chords to take in turn | set_stroke_chords, list_strokes | part | The Chords sheet and errand edit factory strokes. No render preflight. |
| Hold a stroke on another chord of the key | set_stroke_chords | yes | The sheet names the chords in the piece’s key. All seven steps for each of 325 base sounds matched the reference on Linux, including sounds with no chord. |
| Set how many passes a stroke stays on each of its chords | set_stroke_chords | yes | The errand accepts 1 to 64. The sheet offers powers of two. |
| Draw chords nobody chose for a stroke | set_stroke_chords | yes | Factory choices, chord draws and variants checked against 1,000 seeded examples on Linux. |
| Take the chords off a stroke | set_stroke_chords | yes |  |
| See the ways a stroke can be played | list_stroke_ways | part | All 20 rules on factory notes. Generated sounds are not read yet. |
| See every way of playing there is, drawn, and why a stroke cannot be given some of them | list_stroke_ways, select_stroke, set_layout | part | Randomize gives reasons and pass counts in a sheet. No drawings yet. |
| Play a stroke a way | set_stroke_way, list_strokes | part | Set Rising on Low drone D from Field on the Mac. The local sound set lacks Hall Reverb, so playback was not checked. |
| Give a stroke another way nobody chose | set_stroke_way | part | Factory notes only. |
| Set how far a stroke's way goes | set_stroke_way | part | The sheet has quarter steps. The errand sets single percentages. |
| Set the order a stroke's different passes come in | set_stroke_way | yes |  |
| Set how many passes each place of a stroke's way lasts | set_stroke_way | yes |  |
| Take the way off a stroke | set_stroke_way | yes |  |
| See what a stroke plays on the passes it is coming to | list_stroke_passes | yes | On Mac, Low drone D showed Dm, Em and G for four passes each. Without a recipe, the list describes the steps. |
| Hear what a stroke plays on one pass | play_stroke_pass | part | Hands Library the pass URL and offset. The local sound set lacks Hall Reverb. |
| Keep a stroke on one pass: Stay | set_stroke_stay, list_strokes | yes | Checked on the Mac with four passes at each place. |
| Let a stroke that stays move again | set_stroke_stay | yes |  |

## Playing

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Play notes | note_on, note_off, play_notes | yes | MIDI, Push, sung notes, agent notes and phrases share the router and maker with the keyboards and chords. Port removal releases its notes and pedal. On Linux, two stations and the agent held the same key independently. Play sent kit keys, finger moves, scenes and cues to Cloud without local notes. This checked Desk messages, not the network. |
| Bend, press and slide a note with the finger that holds it | bend_note, play_notes | part | Held notes and independent phrase voices send tuned pitch, press and slide. Tested two MPE fingers on one key, pedal and unplug with MIDI messages on Linux, not hardware. A maker's notes have no finger. |
| Show the glass in the Keys chain, or the small keyboard; choose how its keys lie, its octave and its rows; have fingers settle, and press by moving up a key | set_glass | part | All 384 reference layouts matched on Linux. Play handles independent fingers, but the window supplies only a mouse pointer, without pressure or contact size. Preferences stay on the machine. |
| Make the glass taller or lower in focus mode | set_glass | part | `draw_glass` provides a height handle and a double-click reset. Main chooses the bar and gives it room. The Focus mixer draws the regular Keys tab. |
| Latch; scale lock, key and scale | set_play_tools | yes |  |
| Set the key of the piece | set_play_tools | yes |  |
| Set the tuning of the piece, and the note it is built on | set_play_tools, set_tuning | yes | The Keys tuning browser and errands set a tuning, its scale where applicable and a separate root or the key. |
| Give the instrument on Keys, or one painted sound, a tuning of its own; have it follow the piece again | set_tuning, list_tunings | part | Choose the target in the Keys tuning browser. Edits preserve other holders. Made sounds use their recipes; factory sources without instrument details are assumed pitched unless marked otherwise. |
| Look through the tunings: search them, narrow them to one kind, and see how far each key lies from Equal | list_tunings | yes | The browser and errand describe all 24 tunings, their kinds, keys and cents from Equal. |
| Hear a chord or a scale in a tuning before it is taken, on the instrument or on a plain tone | audition_tuning, stop_audition | part | Both use a separate KKF instrument through `Engine.lay`. Plain uses Sine, including for factory sounds without a patch. Checked the master meter with transport stopped on Mac. Library forwards Stop to Play in its branch. |
| Turn the computer keyboard on and off: its letters play notes, or are shortcuts | set_play_tools, set_computer_keys | yes | Starts on. N, the status button, the Keys tab toggle and both errands release held keys on switch-off. Checked N and the saved switch after a Mac restart of the app. |
| Read the chord loop and what each place could take | get_chords | yes |  |
| Start and stop the chords; feel, rhythm, length, octave; colour on one chord or all | set_chords | part | The panel and errand play and edit the loop. The player uses elapsed monotonic time, not the timer delay. Tape speed stays at 1 until `Town` supplies it. `Town` does not say whether audio is ready. |
| Swap one chord for another of the key; step it round the ring | swap_chord | yes |  |
| Hold the loop on one chord; let the chords drift | set_chords | yes | Hold, aiming swaps, seeded drift and edit rounds work. The window updates `Town.pass` across field wraps. |
| Roll four new chords, or another for one place | generate_chords | yes |  |
| See the note makers, and what each one's controls, presets and voices are | list_note_makers | yes | Notes lists all eight. Writes runs the rule on a line or a held chord in the piece's key. |
| Put a note maker in front of the instrument, set its controls and presets, give its voices instruments, and switch it off | set_note_maker | part | Kits, bypassed makers and unknown makers let notes through. `Engine.lay` installs separate voice tracks. Missing instruments and those in `Town.silent` fall back to Keys. Not every instrument is available yet. |

## Performing

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Show the perform deck in the bottom bar, and go back to the mix | set_layout | yes | Panels opens Perform. Mix asks `Turn(.Mix)`. |
| In focus mode, swap the hand for the glass or the perform bar, and back | set_layout | part | Main chooses the bar. Play draws Glass or the 80-point Perform bar, and `set_glass` reports the chosen bar even with Mix open. |
| See the scenes, the sounds that are in, the dials, the cues and where the performance stands | get_perform | part | The deck and errand show the set and the live moves. Town does not say whether audio is ready (`live`). The list scrolls by hand, not automatically to the playing scene. |
| Go to a scene on the next line, and call off one that waits | go_to_scene | part | Play starts a stopped piece, follows `at` and `pass` and sends the morph in `Lay`. The clock assumes one tempo and four beats per bar. |
| Bring a sound in, or take a sound out, without touching its fader | set_sound_in | yes | Field's `toggle_sound` reverses the queued destination. Engine applies `Perform.levels` to the painted tracks and Keys. |
| Turn Energy, Space and Tone | set_dial | part | Engine receives all three. The installed effects determine what can sound. |
| Play a cue on the next beat | play_cue | part | Main receives `Cue`. Checked repeated requests on Mac, not audio timing. |
| Play a sound of the hand once, as a cue, while performing in focus mode | play_cue, get_hand | part | The strip plays the five slots supplied by Field, including unpainted sounds. The `play_cue` errand by sound ID accepts only a sound in the score or the current brush. |
| Make the sample in hand a cue; take a cue away | add_cue, remove_cue | yes | A new brush source and its cue go into one edit. |
| Keep what is sounding as a scene | capture_scene | yes | Only the set goes in `meta.perform`, never the live moves. |
| Change a scene: its name, its morph, which sounds it brings in, the dials it sets and what follows it; update it from now, duplicate it, move it | edit_scene | yes |  |
| Delete a scene | remove_scene | yes |  |
| Set what a move waits for, how long a scene takes to come in, and whether the set plays itself by its follow rules | set_perform_options | yes |  |
| Give the piece back as it was composed | reset_performance | yes | Play clears pending moves and lays the return over half a second. |
| Give a key or a pad to a scene, a cue or Reset, and a controller's knob to a dial | map_control, get_map, unmap_control | yes | Sixteen places each for scenes and cues. Dials are live. |

## Input, MIDI and export

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Turn Key Map or MIDI Map mode on and off, and pick a control in it | set_map_mode | part | Pick in the map list rather than on the other parts of the window. Checked learning A for Loop and pressing it on Mac. |
| Give a button, a marker, or a mixer or device knob a key of the computer keyboard or a controller; take it off; clear all | get_map, map_control, unmap_control | part | Local assignments cover transport, Keys switches, 16 markers, Perform, held Freeze, scored strips and catalog knobs. Takes handles Freeze and its latch. No arbitrary window buttons. |
| Map a controller to the Master, its reverb, the Keys, the strokes or the Mic: learn, take off, clear all | get_midi_map, map_midi_control, unmap_midi_control | part | The fixed ids need the corresponding strip or reverb in the score. MIDI learning tested with packets on Linux, not hardware. |
| Connect and disconnect an Ableton Push 2 or 3, and its screen | set_push, get_push | part | Reserves one matching MIDI pair and reconnects after unplug. No USB screen transport. Tested with simulated ports on Linux, no hardware. |
| Set what the Push pads and display are: notes, chords, the paint field or the performance; the page; the layout, the octave, accent, the beat light; how bright its lights are | set_push | part | Set up inputs offers four pad modes, layout, octave, accent and beat. The errand also sets page and brightness. All 138,240 pad positions matched today's code. No custom light colours or USB screen. |
| Perform the piece from the Push: scenes and cues on the pads and the buttons beside them, the dials and the sounds on the encoders and the touch strip | set_push, go_to_scene, set_sound_in, set_dial, play_cue, capture_scene, edit_scene, remove_scene, add_cue, remove_cue, set_perform_options, reset_performance | part | MIDI packets drive the deck. No hardware check, touch-based undo grouping or full jog control. |
| See what the Push display shows, and what each of its buttons does right now | get_push | part | Reports eleven pages, buttons and encoder assignments. Browse, Device, Mix, Setup and Export have fewer actions. No screen mirror. |
