# What `field` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

Agent owns the stroke list and arrangement tools, tempo, length, loop on/off, depth, age and seed. This checkout still lists `set_depth`, `set_age` and `set_seed` as unbuilt in Agent. Library owns `set_brush`. Field handles selection, view, paint tool, time, markers, loop brace and erasing. Agent tools: Not checked on a Mac.

The previous 23 field tests and 4 panels tests passed on a Mac, and town.main built there. In the merged app a click on the brace sought 8 s and a click outside it sought 4 s. A flag set after a ruler click stayed at 4.036 s. Grid changes, Seed, label placement after a crossfade and this round's handles, numeric fields, automation, menu and start tool: Not checked on a Mac.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Enter focus mode, the field alone with a hand of five sounds under it, and leave it | set_layout | no |  |
| Read the start, draw another or go back to plain | set_start | part | Field answers directly. Agent still needs to route it. Built-in spaces only: Field has no list of loaded reverbs. No empty-field note yet. Not checked on a Mac. |

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Have the timeline follow the playhead, or stay put | set_timeline_view | part | Button, shortcuts and tool. A hand scroll or stroke drag while playing holds the view until Follow or another Play. A quick stop and restart between samples can go unnoticed. No saved preference. Follow, hold and resume were seen on a Mac before the timer learned to stop, and not since. |
| Zoom the timeline in and out, and scroll along it | set_timeline_view | part | Keys, wheel, tool and zoom buttons in the row or under More. No pinch or saved view yet. Not checked on a Mac. |
| Loop on or off | set_loop | part | Command-L without a selection. Loop checked on a Mac. Field settles the lanes. Agent's set_loop in this checkout writes SetLoop alone. |
| Loop a part of the piece: put the loop brace around a stroke, several strokes, or a selected part of one | set_loop_brace | part | Loop around the selection checked on a Mac. The band seeks, not drags. With looping on, ruler and field clicks and markers outside the brace seek its start. No span selection. |
| Loop the whole piece again | set_loop_brace | yes | Double-click on the partial brace checked on a Mac. |
| Set the length of the piece | set_length | part | On a Mac, typing 24 s left 9 strokes and dragging the piece end to 18 s left 7. No auto-scroll at the edge. Stepping and typing bars: Not checked on a Mac. |
| Duplicate the loop: the piece twice as long, with every stroke painted again in its second half | set_length | yes | Doubling and undo checked on a Mac. |
| Set a marker where the playhead is, or anywhere on the timeline | set_marker | yes | Markers checked on a Mac. Flag, Shift-M, double-click on the lane or tool. |
| Send the playhead to a marker, to the next one or the one before; play from a marker | go_to_marker | part | Click, comma, full stop and double-click to play checked on a Mac. The tool reports the requested position before transport answers. |
| Move, name and remove a marker | set_marker, remove_marker | part | Markers and naming including Space and Backspace checked on a Mac. Select, drag or nudge, Command-R to name, Delete or the flag to remove. Marker selection stays in the field. Text commits on Return or another field press, not on window blur. |
| Read the piece by time, in seconds, or by BPM, in bars and beats on a grid | set_time | part | Ruler, grid, bar count and tool. The Settings and status bar controls belong outside the field. No metronome. Not checked on a Mac. |
| Set the time signature | set_time | part | Tool only. Not checked on a Mac. |
| Set the grid of the field: how far apart its lines are, triplets, and whether what is placed lands on it | set_time | part | Command-1 through 4 and tool. Grid stays in field State and is not saved. Not checked on a Mac. |
| Set Depth, Age and Seed | set_depth, set_age, set_seed | part | Depth at 48% and Age 4 checked on a Mac, each one undo step. No number scrubbing. Applying Age on playback is up to the player. Seed entry, stepping and die: Not checked on a Mac. |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Read the field, and where each row sits in its depth | list_strokes | part | Uses the brush track for the sound and Town.shapes for the wave. Visible strokes stack by paint.z then id, as for a press. Lists timing, selection and place, filtered by sound and time. The panel continues below row 24. Passes, ways and chords are missing. Stacking and sizing: Not checked on a Mac. |
| See whether a stroke plays the same every pass or its passes differ, how many different passes it has, and which one sounds now | list_strokes, list_sounds | no |  |
| Pick the tool: select, paint, erase, automate, sketch | set_paint_tool | part | Select, Paint, Erase and Automate by button, key or tool. No Sketch or pen input. |
| Have a pen paint whatever tool is picked while a finger selects, or have both use the tool | set_paint_tool | no |  |
| Pick the brush and its size | set_brush | part | Size 1–4 in the row. No vary. Not checked on a Mac. |
| Set how often a new stroke plays another chord | set_brush, add_strokes, list_strokes | no |  |
| Set how far a new stroke's pace varies | set_brush, add_strokes, list_strokes | no |  |
| Set how much a new stroke's pattern changes | set_brush, add_strokes, list_strokes | no |  |
| Set how far a new stroke's touch varies | set_brush, add_strokes, list_strokes | no |  |
| Open a stroke's menu | select_stroke, vary_strokes, update_strokes, remove_strokes, merge_strokes, split_strokes, set_stroke_chords, list_stroke_ways, set_stroke_way, list_stroke_passes, play_stroke_pass, set_stroke_stay, clean_sound, pull_instrument | part | Control-click or Menu in the row. Reverse, mute, split, loop, delete and BPM quantize work. No merge in Piece. Vary, chords, way, randomize, passes, clean and pull are dimmed. Menu fits inside the field. Not checked on a Mac. |
| Open the menu of a sample in the list | set_brush, show_channel, clean_sound, pull_instrument | no |  |
| Paint a stroke; drop a sound on the field | add_strokes | part | In the real Mac app, painting Low drone A from 16.04 to 28.04 s filled 16–28.5 s in row 2, with its own wave. One undo removed the stroke and its source. Nobody listened to it. A local Mac trial with Library 1e363f42 and the app forwarding a dropped Carry as Field.Carried landed at 8 s, 16 s long in row 2, selected. One undo removed it. No floating preview outside the field, brush audition or loop offer. |
| Lay a sound as one stroke across the whole piece | add_strokes | no |  |
| Answer the offer to extend the loop when a sound dropped on the field is longer than it: Extend the loop, or Keep the loop | answer_loop_offer, get_state | no |  |
| Select a stroke | select_stroke | part | Click or name a stroke. Escape or the open field clears it. Chords and Clean are disabled. |
| Select several strokes together | select_stroke | yes | Shift-click adds or removes across sounds; the tool can add. Hill wind and Warm pad together showed None picked in Sound on a Mac. |
| Split a stroke in two at a place, or every stroke that lies there | split_strokes | part | Command-E at 8 s on the Mac gave 4/4 and 8/6 with offset 4. Menu and tool: Not checked on a Mac. |
| Select a part of strokes: the time between two places, on the strokes it was dragged across | select_span | no |  |
| Copy, cut, paste, delete, duplicate, split, crop, mute or reverse a part of strokes | edit_span | no |  |
| Carry a part of strokes somewhere else, or a copy of it; nudge it a step | edit_span | no |  |
| Move, copy, cut, paste, duplicate or nudge several selected strokes together | update_strokes, duplicate_strokes, remove_strokes | part | Clipboard local to the field. On a Mac, Right moved 14 to 14.5 s, Left back to 14. Hill wind and Warm pad moved by 2 s and 2 rows to 6 s row 6 and 2 s row 13. The pad at 0 blocked a left drag. Duplicate gave 18 and 14 s. Each edit took one undo. |
| Move, resize, repeat, trim a stroke; on or off the grid | update_strokes | part | Command frees a move; Option frees a trim or paint. Move and trim checked on a Mac. X11 does not send modifier changes during the drag. Size in the row and custom grids: Not checked on a Mac. |
| Fade in and out; crossfade two strokes of a sound | update_strokes | part | Drag the top grips or type seconds in the row. No separate crossfade control. Not checked on a Mac. |
| Set a stroke's own level | update_strokes | part | Drag the grip on the line or type dB in the row. The grip position uses estimated label width. Not checked on a Mac. |
| Mute, reverse | update_strokes | part | Both keys checked in a saved piece on a Mac. Menu, row buttons, tool, mirrored wave and muted styling: Not checked on a Mac. |
| Quantize a stroke, or every selected one: put its start and its end on the grid | update_strokes | part | Command-U in BPM mode. Not checked on a Mac. |
| Leave a stroke to chance: it sounds on some passes of the loop and sits the others out | update_strokes, add_strokes | part | Tools and a label on the stroke, no menu. Not checked on a Mac. |
| Draw, move and clear level automation | update_strokes, add_strokes | part | Key 4. Click, drag, Option-click to remove, Clear auto in the row. A stroke keeps its line outside Automate. Not checked on a Mac. |
| Duplicate | duplicate_strokes | part | Command-D gave start 14 s and length 10 s on the Mac. No menu. Row button and tool: Not checked on a Mac. |
| Drag a copy of a stroke somewhere else, and leave the stroke where it is | duplicate_strokes | part | Option-drag on a Mac left Hill wind at 4 s with a selected copy at 6 s. One undo. A modifier change switches between move and copy where the host sends it. |
| Cut, copy and paste a stroke | duplicate_strokes, remove_strokes | part | Cut, paste at 2 s and undo back to the start checked on the Mac. Clipboard stays in the field. No menu. Copy key and tools: Not checked on a Mac. |
| Delete | remove_strokes | part | Delete checked on a Mac. The app forwards Delete and Backspace. Menu: Not checked on a Mac. |
| Erase part of a stroke | erase_span | part | Key 3. On a Mac, 6–8 s on row 4 left 4/2 and 8/6 with offset 4. A click removed the pad. One undo each. Tool reports cuts and splits without all stroke properties. Tool: Not checked on a Mac. |
| Clear the field | clear_strokes | part | Tool only. Not checked on a Mac. |
| Sketch a sound that does not exist yet: draw where it should be and how loud along the way | sketch_sound | no |  |
| See the sketches on the field: what was drawn, what was said of each and how far its sound is | list_sketches | no |  |
| Let a sketch go | drop_sketches | no |  |
| See the hand: the five sounds focus mode draws with, one of each kind | get_hand | no |  |
| Pick a sound of the hand as the brush, or Any, which takes each in turn | set_hand | no |  |
| Skip the sound Any has come to | set_hand | no |  |
| Hold a sound of the hand, so Deal leaves it where it is | set_hand | no |  |
| Deal the hand: five other sounds at random, one of each kind | deal_hand | no |  |
| Scatter the hand onto the field, and throw it again another way | scatter_hand | no |  |
| Make a new sound in the place of the one in hand | generate_sound, set_hand | no |  |
| Drag a sound of the hand onto the field | get_hand, add_strokes | no |  |
| Leave a sketch without words in focus mode, so the hand fills it | get_hand, fill_sketch | no |  |

## Takes

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| See what is being played on the field, notes and sound, and press a section to keep it | keep_played | part | Draws Town.takes.ghosts and asks Takes to keep one by time and channel. Checked with bench data, not a live buffer. No landing state or grouping across the loop. The press was tried on a Mac. |
