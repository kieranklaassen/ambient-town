# What `field` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

Agent owns the stroke list and arrangement tools, tempo, length, loop on/off, depth, age and seed. Library picks the brush and forwards `set_brush` to Field for size and tool. Field handles selection, spans, view, paint tool, time, markers, loop brace and erasing.

On the Mac satellite, 47 field tests passed. In the release build, Shift-Space paused at 4.064 s with a placed start at 3 s. A marker kept 4.064 s. Going to 7 s stayed paused, and going back with Play resumed. Paused again at 8.95 s, Scatter played from the placed 4.064 s. A click on the brace sought 8 s and a click outside it sought 4 s. The Mac checks used saved files and Agent replies, not listening. Edits took one undo step unless noted.

Checked through Agent on a Mac: `list_strokes`, `set_time`, `erase_span`, `set_paint_tool`, `set_marker`, `go_to_marker`, `remove_marker`, `set_loop_brace`, `set_brush`, `select_span`, `edit_span`, `answer_loop_offer`, `list_sketches`, `fill_sketch` and reading `set_timeline_view`. Not checked on a Mac: Automate's fade grips and label placement after a crossfade.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Enter focus mode, the field alone with a hand of five sounds under it, and leave it | set_layout | part | Only Hand reserves 60 points. Play keeps the hand brush; Perform sends a stroke press to Play as toggle_sound and leaves blank space alone. Mac Field tests cover all three. App owns switching bars and Play owns the resulting sound. |
| Read the start, draw another or go back to plain | set_start | part | Agent routes to Field. A Mac trial read the start, drew a Hall at 0.5 and went back to plain. Built-in spaces only. No empty-field note yet. |

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Have the timeline follow the playhead, or stay put | set_timeline_view | part | Button, shortcuts and tool. A hand scroll or stroke drag while playing holds the view until Follow or another Play. A quick stop and restart between samples can go unnoticed. No saved preference. Follow, hold and resume were seen on a Mac before the timer learned to stop, and not since. |
| Zoom the timeline in and out, and scroll along it | set_timeline_view | part | At 2× and 4× the same Mac drag painted 5–7 and 5.5–6.5 s around the 6 s playhead. No pinch or saved view yet. |
| Loop on or off | set_loop | part | Command-L without a selection. Loop checked on a Mac. Field settles the lanes. |
| Loop a part of the piece: put the loop brace around a stroke, several strokes, or a selected part of one | set_loop_brace | part | Loop around selected strokes checked on a Mac. The band seeks, not drags. With looping on, ruler and field clicks and markers outside the brace seek its start. Command-L around a span: Not checked on a Mac. |
| Loop the whole piece again | set_loop_brace | yes | Double-click on the partial brace checked on a Mac. |
| Set the length of the piece | set_length | part | On a Mac, typing 24 s left 9 strokes and undo brought back 10. Dragging the piece end to 18 s left 7. No auto-scroll at the edge. Stepping and typing bars: Not checked on a Mac. |
| Duplicate the loop: the piece twice as long, with every stroke painted again in its second half | set_length | yes | Doubling and undo checked on a Mac. |
| Set a marker where the playhead is, or anywhere on the timeline | set_marker | yes | Markers checked on a Mac. Flag, Shift-M, double-click on the lane or tool. |
| Send the playhead to a marker, to the next one or the one before; play from a marker | go_to_marker | part | Click, comma, full stop and double-click to play checked on a Mac. The tool reports the requested position before transport answers. |
| Move, name and remove a marker | set_marker, remove_marker | part | Markers and naming including Space and Backspace checked on a Mac. Select, drag or nudge, Command-R to name, Delete or the flag to remove. Marker selection stays in the field. Text commits on Return or another field press, not on window blur. |
| Read the piece by time, in seconds, or by BPM, in bars and beats on a grid | set_time | part | Ruler, grid, bar count and tool. Field asks App to change the click and reads Town.click. Mac tests switched it on with 3/4 and off in seconds. The joined app at 216938d4 refused enabling it and the tool correctly reported false afterward. Audio not checked. Settings and status bar belong outside Field. |
| Set the time signature | set_time | part | Tool only. On a Mac 3/4 gave 22 bars, 33 s and 10 strokes. |
| Set the grid of the field: how far apart its lines are, triplets, and whether what is placed lands on it | set_time | part | Command-1, 3 and 4 changed grid, triplets and landing on a Mac. Grid stays in field State and is not saved. |
| Set Depth, Age and Seed | set_depth, set_age, set_seed | part | Depth at 48%, Age 4, Seed typed as 25 and die giving 4063 checked on a Mac. No number scrubbing. Applying Age on playback is up to the player. Seed stepping: Not checked on a Mac. |
| Pick the vibe of the piece and how much of it there is | set_vibe | part | On a Mac, Cassette dragged to 21% and reset to 70%. Clean ignored the slider. Undo brought Cassette back. Through Agent, Tape kept its name at 38% and reported heard: false without Patina. Room and medium playback depend on Engine and were not checked here. |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Read the field, and where each row sits in its depth | list_strokes | part | Uses the brush track for the sound and Town.shapes for the wave. Visible strokes stack by paint.z then id, as for a press. Lists timing, selection and place, filtered by sound and time. The panel continues below row 24. No chord tags. Stacking and sizing: Not checked on a Mac. |
| See whether a stroke plays the same every pass or its passes differ, how many different passes it has, and which one sounds now | list_strokes, list_sounds | part | On a Mac the turns 0, 1, 0, −1 lit marks 1, 2, 1, 3 on Low drone D. The wave follows the current source when available. Counts distinct audio ids, not equivalent notes. No next-wave outline. |
| Pick the tool: select, paint, erase, automate, sketch | set_paint_tool | part | All five by button, key or tool. No pen input. Sketch by button or tool: Not checked on a Mac. |
| Have a pen paint whatever tool is picked while a finger selects, or have both use the tool | set_paint_tool | no | Blood 0.0.22 sends no pointer source in ui.InputEvent. The tool refuses pencil settings. |
| Pick the brush and its size | set_brush | part | Size 1–4 in the row or forwarded by Library. A sound picks Paint. Refuses an unknown sound if the new brush is not yet on the desk or in the piece. No vary. On a Mac, set_brush picked Hill wind at 3 and 2 rows. Row buttons: Not checked on a Mac. |
| Set how often a new stroke plays another chord | set_brush, add_strokes, list_strokes | no |  |
| Set how far a new stroke's pace varies | set_brush, add_strokes, list_strokes | no |  |
| Set how much a new stroke's pattern changes | set_brush, add_strokes, list_strokes | no |  |
| Set how far a new stroke's touch varies | set_brush, add_strokes, list_strokes | no |  |
| Open a stroke's menu | select_stroke, vary_strokes, update_strokes, remove_strokes, merge_strokes, split_strokes, set_stroke_chords, list_stroke_ways, set_stroke_way, list_stroke_passes, play_stroke_pass, set_stroke_stay, clean_sound, pull_instrument | part | On a Mac, Control-click, Mute and undo worked. Hill wind enabled Chords, Way, Randomize, Passes and Vary again. Two Factory strokes enabled only Vary among those five, a merged take only Passes. Play’s Mac recording shows Low drone D opening Way, Rising with four passes per place, then Passes and Stay on the second. Audio was not checked. Clean and Pull are dimmed. |
| Merge selected strokes into one take | merge_strokes | part | On a Mac Command-J merged 2–6 and 10–14 s into one selected take at 2–14 s. Undo restored 10 strokes but Agent still reported the old selection. Muted strokes stay. With a part selected Command-J splits first, then asks Takes to merge the inside pieces. Two undo steps in that case; not checked on a Mac. |
| Open the menu of a sample in the list | set_brush, show_channel, clean_sound, pull_instrument | no |  |
| Paint a stroke; drop a sound on the field | add_strokes | part | In the real Mac app, painting Low drone A from 16.04 to 28.04 s filled 16–28.5 s in row 2, with its own wave. One undo removed the stroke and its source. Nobody listened to it. A local Mac trial with Library 1e363f42 and the app forwarding a dropped Carry as Field.Carried landed at 8 s, 16 s long in row 2, selected. One undo removed it. No floating preview outside the field or brush audition. |
| Lay a sound as one stroke across the whole piece | add_strokes | part | A Mac test laid Low drone D for 32 s in rows 0, 2 and 21 and refused the fourth without an edit. Library reported that Return stopped preview and laid Low drone A across the field on a Mac. Short fills and lifts not checked. |
| Answer the offer to extend the loop when a sound dropped on the field is longer than it: Extend the loop, or Keep the loop | answer_loop_offer, get_state | part | A drop or brush click lays the whole sound. A drag gives it an explicit length and does not ask. On a Mac, Low drone D at 2 s in an 8 s piece and Extend gave 18 s with the 16 s stroke on row 2, 3 rows tall. answer_loop_offer false kept 6 s with no extra undo. Enter, Escape, the shade and Agent's internal get_loop_offer and offer_loop: Not checked on a Mac. |
| Select a stroke | select_stroke | part | Click or name a stroke. Escape or the open field clears it. Chords is in the menu for a single Factory stroke. Clean is disabled. |
| Select several strokes together | select_stroke | yes | Shift-click adds or removes across sounds; the tool can add. Hill wind and Warm pad together showed None picked in Sound on a Mac. |
| Split a stroke in two at a place, or every stroke that lies there | split_strokes | part | Command-E at 8 s on the Mac gave 4/4 and 8/6 with offset 4. Menu and tool: Not checked on a Mac. |
| Select a part of strokes: the time between two places, on the strokes it was dragged across | select_span | part | On a Mac an open-field drag picked 6–8 s on Hill wind. Shift-Right extended it to 8.5 s before Command-E. Shift-drag, Shift-click and dropping a stale part: Not checked on a Mac. |
| Copy, cut, paste, delete, duplicate, split, crop, mute or reverse a part of strokes | edit_span | part | On a Mac, duplicate, split, mute, reverse, delete and cut/paste worked. select_span and edit_span reversing 6–8 s gave offset 12 and 12 strokes; undo restored 10. Clipboard local. A cut that needs a still-loading sound refuses. Tool results omit some stroke details. Crop, Copy and menu: Not checked on a Mac. |
| Carry a part of strokes somewhere else, or a copy of it; nudge it a step | edit_span | part | On a Mac, Right nudged, a drag carried the part +2 s and +1 row, Option copied, undo restored 10 strokes. Tool: Not checked on a Mac. |
| Move, copy, cut, paste, duplicate or nudge several selected strokes together | update_strokes, duplicate_strokes, remove_strokes | part | Clipboard local to the field. On a Mac, Right moved 14 to 14.5 s, Left back to 14. Hill wind and Warm pad moved by 2 s and 2 rows to 6 s row 6 and 2 s row 13. The pad at 0 blocked a left drag. Duplicate gave 18 and 14 s. Each edit took one undo. |
| Move, resize, repeat, trim a stroke; on or off the grid | update_strokes | part | Command frees a move; Option frees a trim or paint. Move and trim checked on a Mac. X11 does not send modifier changes during the drag. Size in the row and custom grids: Not checked on a Mac. |
| Fade in and out; crossfade two strokes of a sound | update_strokes | part | On a Mac 60 points gave 2.18 s in and 27 gave 0.98 s out. Typing gave 3 s in and 2 s out. Undo not tried. No separate crossfade control. |
| Set a stroke's own level | update_strokes | part | On a Mac the grip cleared Merged 1, 12 points down gave −6 dB and undo worked. Typing −3 gave −3 dB. The grip uses estimated label width and the name shortens to fit. |
| Mute, reverse | update_strokes | part | Both keys and menu Mute checked in a saved piece on a Mac. Menu Reverse, row buttons, tool, mirrored wave and muted styling: Not checked on a Mac. |
| Quantize a stroke, or every selected one: put its start and its end on the grid | update_strokes | part | Command-U on a one-bar grid moved a stroke from 4.3 to 4.0 s on a Mac. |
| Leave a stroke to chance: it sounds on some passes of the loop and sits the others out | update_strokes, add_strokes | part | Low drone D at 1 in 2 dimmed only on pass 1 of four on a Mac, matching set_pass. No menu. |
| Draw, move and clear level automation | update_strokes, add_strokes | part | On a Mac, key 4, two points added, second moved, first removed with Option-click and removal undone. A stroke keeps its line outside Automate. Clear auto: Not checked on a Mac. |
| Duplicate | duplicate_strokes | part | Command-D gave start 14 s and length 10 s on the Mac. No menu. Row button and tool: Not checked on a Mac. |
| Drag a copy of a stroke somewhere else, and leave the stroke where it is | duplicate_strokes | part | Option-drag on a Mac left Hill wind at 4 s with a selected copy at 6 s. One undo. A modifier change switches between move and copy where the host sends it. |
| Cut, copy and paste a stroke | duplicate_strokes, remove_strokes | part | Cut, paste at 2 s and undo back to the start checked on the Mac. Clipboard stays in the field. No menu. Copy key and tools: Not checked on a Mac. |
| Delete | remove_strokes | part | Delete checked on a Mac. The app forwards Delete and Backspace. Menu: Not checked on a Mac. |
| Erase part of a stroke | erase_span | part | Key 3. On a Mac, by hand and by tool, 6–8 s on row 4 left 4/2 and 8/6 with offset 4. A click removed the pad. One undo each. Tool reports cuts and splits without all stroke properties. |
| Clear the field | clear_strokes | part | Tool only. Not checked on a Mac. |
| Sketch a sound that does not exist yet: draw where it should be and how loud along the way | sketch_sound | part | Key 5 or Command-drag with Paint or on open space with Select. A click gives four beats. Sketches are neither saved nor undo steps. On a Mac, drag and typing “quiet rain”, a click and sketch_sound worked. The sketch showed above Warm pad. Command-drag not checked. |
| See the sketches on the field: what was drawn, what was said of each and how far its sound is | list_sketches | part | On a Mac the sketch read back as 3.5–11 s, row 9, 4 rows tall, swells and fades, 4 points. No generation: sketches stay asking. The field knows only “Agent”, not its name. |
| Fill a sketch with an existing sound | fill_sketch | part | A measured sound in the piece, Factory pool or on the brush. On a Mac, Hill wind kept the four points; undo took 11 strokes back to 10. No factory variants or recipe endings. Short one-shots and clipping on length changes not checked. |
| Let a sketch go | drop_sketches | part | Close, Escape or drop by id or all. Dropping all checked on a Mac. |
| See the hand: the five sounds focus mode draws with, one of each kind | get_hand | part | On a Mac the five names matched get_hand. Library supplies playable Factory sounds at startup. No made sounds or saved hand. |
| Pick a sound of the hand as the brush, or Any, which takes each in turn | set_hand | part | On a Mac set_hand picked the pad. Any advances only after a successful paint. Card clicks ask Library for a preview; not checked together. |
| Skip the sound Any has come to | set_hand | yes | On a Mac a second press skipped the phrase. A 4–8 s stroke used the texture, and the hit came next. |
| Hold a sound of the hand, so Deal leaves it where it is | set_hand | yes | On a Mac set_hand held Lamp-lit pad D through a deal that changed the other four. Control-click or Hold in the strip. |
| Deal the hand: five other sounds at random, one of each kind | deal_hand | part | Cycles through shuffled pools. The launch piece seed sets the order. No saved position. |
| Scatter the hand onto the field, and throw it again another way | scatter_hand | part | On a Mac throws 1 and 3 with again replaced one another. One undo restored 10 strokes. No pass predictions or spatial descriptions in the reply. |
| Make a new sound in the place of the one in hand | generate_sound, set_hand | part | set_hand can put an existing sound in a slot. No generator connected. |
| Drag a sound of the hand onto the field | get_hand, add_strokes | yes | On a Mac Air drone G landed at 8 s, row 1, for 16 s. One undo removed it. |
| Leave a sketch without words in focus mode, so the hand fills it | get_hand, fill_sketch | part | On a Mac a blank click sketch and Return laid the hand's Lamp-lit pad D at 4–6 s. Needs a sound in the matching slot. |
| Keep or drop proposed strokes | propose_strokes, list_proposals, resolve_proposals | part | On a Mac one Paint drag kept two, undo restored 10 strokes. Erase dropped one. Keep all and Drop all worked. Select asks Library to preview the source; not checked together. No hover highlight or separate count past the end. |

## Takes

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| See what is being played on the field, notes and sound, and press a section to keep it | keep_played | part | Draws Town.takes.ghosts and asks Takes to keep one by time and channel. Checked with bench data, not a live buffer. No landing state or grouping across the loop. The press was tried on a Mac. |
