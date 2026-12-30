# What `field` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Enter focus mode, the field alone with a hand of five sounds under it, and leave it | set_layout | no |  |

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Have the timeline follow the playhead, or stay put | set_timeline_view | part | Button, shortcuts and tool. A hand scroll or stroke drag while playing holds the view until Follow or another Play. A quick stop and restart between samples can go unnoticed. No saved preference. Follow, hold and resume were seen on a Mac before the timer learned to stop, and not since. |
| Zoom the timeline in and out, and scroll along it | set_timeline_view | part | Keys, wheel, tool and zoom buttons in the row or under More. No pinch or saved view yet. Not checked on a Mac. |
| Loop on or off | set_loop | no |  |
| Loop a part of the piece: put the loop brace around a stroke, several strokes, or a selected part of one | set_loop_brace | part | Draws a saved brace and dims the strokes outside it, seen on a Mac. Its band is filled, where today's is a line. No setting or moving it. |
| Loop the whole piece again | set_loop_brace | no |  |
| Duplicate the loop: the piece twice as long, with every stroke painted again in its second half | set_length | no |  |
| Set a marker where the playhead is, or anywhere on the timeline | set_marker | no |  |
| Send the playhead to a marker, to the next one or the one before; play from a marker | go_to_marker | part | Reads saved markers. Click, comma, full stop and the tool ask for a seek. The tool can ask for Play but reports the requested position before transport answers. No double click or marker selection. The click, comma and full stop were tried on a Mac in a window with only the field; the tool was not. |
| Move, name and remove a marker | set_marker, remove_marker | no |  |
| Read the piece by time, in seconds, or by BPM, in bars and beats on a grid | set_time | part | Reads meta.time for the ruler, grid and bar count. No controls or set_time. Not checked on a Mac. |
| Set the time signature | set_time | no | Reads the saved signature only. Not checked on a Mac. |
| Set the grid of the field: how far apart its lines are, triplets, and whether what is placed lands on it | set_time | no | Draws and snaps to the browser's fresh grid (quarter notes). The grid preference is not in the piece. Not checked on a Mac. |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Read the field, and where each row sits in its depth | list_strokes | part | Uses the brush track for the sound and Town.shapes for the wave. Lists timing, selection and place, filtered by sound and time. The panel continues below row 24. Passes, ways and chords are missing. New sizing not checked on a Mac. |
| See whether a stroke plays the same every pass or its passes differ, how many different passes it has, and which one sounds now | list_strokes, list_sounds | no |  |
| Pick the tool: select, paint, erase, automate, sketch | set_paint_tool | part | Select and Paint by button, key or tool. Erase, Automate, Sketch and pen input are not built. |
| Have a pen paint whatever tool is picked while a finger selects, or have both use the tool | set_paint_tool | no |  |
| Pick the brush and its size | set_brush | part | Paint uses Town.brush from the library at the default two rows. No size control or set_brush yet. |
| Set how often a new stroke plays another chord | set_brush, add_strokes, list_strokes | no |  |
| Set how far a new stroke's pace varies | set_brush, add_strokes, list_strokes | no |  |
| Set how much a new stroke's pattern changes | set_brush, add_strokes, list_strokes | no |  |
| Set how far a new stroke's touch varies | set_brush, add_strokes, list_strokes | no |  |
| Open a stroke's menu | select_stroke, vary_strokes, update_strokes, remove_strokes, merge_strokes, split_strokes, set_stroke_chords, list_stroke_ways, set_stroke_way, list_stroke_passes, play_stroke_pass, set_stroke_stay, clean_sound, pull_instrument | no |  |
| Open the menu of a sample in the list | set_brush, show_channel, clean_sound, pull_instrument | no |  |
| Paint a stroke; drop a sound on the field | add_strokes | part | Click or drag to paint. The Linux bench applies the edits until piece can. No library drop, audition or add_strokes. |
| Lay a sound as one stroke across the whole piece | add_strokes | no |  |
| Answer the offer to extend the loop when a sound dropped on the field is longer than it: Extend the loop, or Keep the loop | answer_loop_offer, get_state | no |  |
| Select a stroke | select_stroke | part | Click or name a stroke. Escape or the open field clears it. The toolbar still shows the piece. |
| Select several strokes together | select_stroke | part | Shift-click adds or removes; the tool can add. Hand holds one brush track only. |
| Split a stroke in two at a place, or every stroke that lies there | split_strokes | no |  |
| Select a part of strokes: the time between two places, on the strokes it was dragged across | select_span | no |  |
| Copy, cut, paste, delete, duplicate, split, crop, mute or reverse a part of strokes | edit_span | no |  |
| Carry a part of strokes somewhere else, or a copy of it; nudge it a step | edit_span | no |  |
| Move, copy, cut, paste, duplicate or nudge several selected strokes together | update_strokes, duplicate_strokes, remove_strokes | part | Drag a selection on one track in time and depth. No copy, cut, paste, duplicate, nudge or tools yet. |
| Move, resize, repeat, trim a stroke; on or off the grid | update_strokes | part | Command frees a move; Option frees a trim or paint. Option on the body refuses a copy. The drag remembers modifier changes. X11 does not send changes during the drag. No brush resize, special endings, full repeat phase handling, custom grid or update_strokes. Command on a move and Option on a trim were tried on a Mac and land where today's do; a key pressed halfway through a drag was not. |
| Fade in and out; crossfade two strokes of a sound | update_strokes | no |  |
| Set a stroke's own level | update_strokes | no |  |
| Mute, reverse | update_strokes | no |  |
| Quantize a stroke, or every selected one: put its start and its end on the grid | update_strokes | no |  |
| Leave a stroke to chance: it sounds on some passes of the loop and sits the others out | update_strokes, add_strokes | no |  |
| Draw, move and clear level automation | update_strokes, add_strokes | no |  |
| Duplicate | duplicate_strokes | no |  |
| Drag a copy of a stroke somewhere else, and leave the stroke where it is | duplicate_strokes | no |  |
| Cut, copy and paste a stroke | duplicate_strokes, remove_strokes | no |  |
| Delete | remove_strokes | part | Delete and Backspace remove the selection in the Linux bench. No menu, toolbar action or remove_strokes yet. |
| Erase part of a stroke | erase_span | no |  |
| Clear the field | clear_strokes | no |  |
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
