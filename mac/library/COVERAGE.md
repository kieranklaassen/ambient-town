# What `library` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Switch the browser between samples, presets and chains, and between its tabs | set_layout | part | The five main tabs switch. Samples lists Factory, Made, Local and Takes. The window does not ask set_layout. |
| Turn Play on click on and off: whether a click on a browser row also plays it | set_layout | part | On by default, shared across tabs until close. No set_layout here. |
| Set the preview volume: how loud a browser row is heard | set_layout | part | Shared across tabs until close. Changes on release. No set_layout here. |

## Sounds

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Browse factory, made, library and local sounds, with kind, tempo and length | list_sounds, get_sound | part | Factory, the open piece's Made sounds and Takes, and files picked under Local. Local length is known after decoding. get_sound includes saved recipes and played notes. No account library, analysis on request or stroke-way and chord flags. |
| Tell what pitch a sample is tuned to, how bright it is and whether it is in the key of the piece | get_sound | no |  |
| Narrow the factory sounds to one pack, to the factory bank or to every pack, and read what a pack is | list_packs, list_sounds | yes |  |
| Search the samples, and narrow them to one kind | list_sounds | part | Search Factory, Made, Local and Takes. Kind chips on Factory and Made. |
| Show only the samples in the piece, the ones picked lately, or the starred | list_sounds, get_picks | part | Factory, Made, Local and Takes. No get_picks or saved history. |
| Star a sample, and take the star off | set_starred | part | Factory, Made, Local and Takes in the window only. No saved stars. |
| Walk the list with the keys: the row above or below becomes the brush, Space plays or stops it | set_brush, audition_sound, stop_audition | part | Factory, Made, Local and Takes. Space in the list. Return asks Field to lay the picked sound across the piece. Field owns brush size. No vary in set_brush yet. |
| Play and stop a sound | audition_sound, stop_audition | part | Factory, saved takes, Local files and saved Made patches with notes or effects over a factory sound, take or another made sound. Local uses AudioToolbox for mono and stereo, up to ten minutes and 256 MiB decoded. Linux tests cover the worker and limits, not Mac decoding or playback. No sample instruments, note makers, individual bends, sidechains or changes to generated sounds. Explicit stop also asks Play to stop its tuning voice. |
| Play a sound of the hand once as a cue | play_cue | part | Library prepares an unpainted Factory or Made sound on request and sends Give then Cue. Main and Engine own playback. |
| Put the play anywhere in a sound that is heard, or start it from there: skip and scrub through a long sample | audition_sound, stop_audition, get_state | part | Seek on release during playback or start at fromSec through audition_sound. No waveform, keyboard seeking or get_state here. |
| Upload a sound to the library | save_sound_to_library | no |  |
| Delete a library sound | delete_library_sound | no |  |
| See the same library on the website and in the desktop app, and whether a sound can be added to it here | list_sounds, get_state | no |  |
| Add a folder or files from disk, and let the browser read a remembered folder again |  | part | Only the person picks files and folders. The piece keeps relative names and the folder label, not paths. Pick again after restarting to relink. No remembered permissions. |
| See the folders listed under Local as a tree, and read a folder again | list_local_folders, list_sounds | part | Foldable groups by top folder, with relative names beneath them. Pick again to add or refresh files. No nested tree, removal of disappeared files or list_local_folders. |
| See the colour tags given to a local file on the Mac, and show only the files of one colour | list_sounds | no |  |
| Remove a folder from the Local list, forgetting it | remove_local_folder | no |  |
| Remove every local folder that was added, at once | clear_local_sounds | no |  |
| Pick a folder for the app to keep watching, such as the one voice memos are recorded into |  | no |  |
| See which folder is watched for new recordings and voice memos, read it again, or stop watching it | set_watched_folder | no |  |

## Making sounds, presets and chains

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Make a sound from instruments, notes and effects, or from another sound | create_sound, list_devices, get_device | no |  |
| Change a made sound | update_sound | no |  |
| Make a new sound, generated in the key of the piece: a drone, a pad, a texture, a one-shot (a hit) or a melodic sound (a phrase), on any chord of the key or one chosen | generate_sound | no |  |
| Put another generated sound in the place of one | generate_sound | no |  |
| Delete a made sound | delete_sound | no |  |
| Browse presets and chains | list_patches, get_patch | part | The factory bank and packs, not ones a person made. |
| Narrow the presets to one pack, to the factory presets or to every pack, and read what a pack is | list_packs, list_patches | yes |  |
| Narrow the chains to one pack, to the factory chains or to every pack, and read what a pack is | list_packs, list_patches | yes |  |
| Search the presets and the chains, and narrow them to one kind | list_patches | part | The factory bank and packs only. |
| Show the sounds of the loaded instrument, put the chains that suit a channel first, or show the ones loaded lately or starred | list_patches, get_state, get_picks | part | In the window. Recent and starred last until close. No get_picks. |
| Star a preset or a chain, and take the star off | set_starred | part | In the window until close, not through set_starred. |
| Walk the list with the keys: pick the row above or below, play or stop it, load it | audition_patch, stop_audition, load_preset, load_chain | part | Arrows pick, Space previews in the list and Enter loads. Factory only. |
| Hear a preset or chain before loading it | audition_patch, stop_audition, measure_patch | part | Factory patches the Mac can render. No note makers, individual note bends or measure_patch. Chains use dry electric piano or a Factory brush on Sound. |
| Load a preset onto the instrument | load_preset | part | Factory presets change Keys and its effects in one edit. No made presets. Missing devices stay in the piece but cannot play. |
| Load a chain onto a channel | load_chain | part | Factory chains replace the channel's effects. No made chains. |
| Save an instrument preset or an effect chain | save_preset, save_chain | no | The + beside the Presets search is left out. |
| Delete a made preset or chain | delete_patch | no |  |

## Instrument and effects

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Choose the instrument | set_instrument | part | The errand changes the instrument without replacing its effects. list_devices, get_device and set_instrument include available native plug-ins from the current scan. No instrument picker here. |
| Pick one of the instrument's own presets; step to the next one and the one before | set_instrument_params | no |  |
| Load another instrument on one of its presets in one go | set_instrument, set_instrument_params | no |  |
| Hear an instrument's preset before loading it | audition_instrument_preset, stop_audition | no |  |
| Add an effect (reverb, delay, filter, EQ, compressor and the rest) to a sound, the Keys, the Mic or the Master | add_effect | part | In Effects. Panels owns add_effect. No plug-ins here. |
| Add a whole chain to a sound, the Keys, the Mic or the Master, after the effects it has | add_chain | part | The errand appends a factory chain. The Chains tab replaces rather than appends. |
| Go between the effects and the chains in the list at the end of a chain; search the chains and narrow them | list_patches, get_patch, get_picks | no |  |
| Hear a chain from the list at the end of a chain before adding it | audition_patch, stop_audition | no |  |
| Open a picker, search it and narrow it with its chips | list_devices, get_device, get_channel | no |  |
| Star an effect, an instrument or a preset; see what is starred and what was picked lately | set_starred, get_picks | part | Effects and presets in the window until close. No instrument stars or errands. |
| Pick one of an effect's own presets; step to the next one and the one before | update_effect | no |  |
| Hear an effect's preset before loading it or adding the effect | audition_effect_preset, stop_audition | part | In Effects, not through audition_effect_preset. |
| Browse every effect with its own presets, and add one to a channel | list_devices, get_device, add_effect, set_layout | part | Built-in devices and their presets only. Drag sends CarryEffect; Main and Panels receive drops. No saved presets or plug-ins. Panels owns add_effect and set_layout. |
| Save an effect as it is set as a preset of your own | save_effect_preset | no |  |
| Load a preset you saved: on an effect that is loaded, as a new effect, or in a swap | get_device, update_effect, add_effect, replace_effect, audition_effect_preset | no |  |
| Delete a preset you saved | delete_effect_preset | no |  |
