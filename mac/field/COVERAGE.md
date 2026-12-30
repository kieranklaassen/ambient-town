# What `field` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

The new stroke tools below work at the field's `Do` entry, not yet from the app's agent. `mac/agent/routes.blood` still lists add, update, duplicate, split, remove and clear in `WAITING` and sends `set_brush` to Library. Not checked on a Mac.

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
| Loop a part of the piece: put the loop brace around a stroke, several strokes, or a selected part of one | set_loop_brace | part | Draws the top line and ends of a saved brace and dims strokes outside it. No setting or moving it. Not checked on a Mac. |
| Loop the whole piece again | set_loop_brace | no |  |
| Duplicate the loop: the piece twice as long, with every stroke painted again in its second half | set_length | no |  |
| Set a marker where the playhead is, or anywhere on the timeline | set_marker | no | The flag switches between add and remove at a marker. Both edits await Piece. Not checked on a Mac. |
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
| Pick the brush and its size | set_brush | part | Size 1–4 in the row and by tool. The tool knows sources in the score or on the brush, not the whole library. No vary. Not checked on a Mac. |
| Set how often a new stroke plays another chord | set_brush, add_strokes, list_strokes | no |  |
| Set how far a new stroke's pace varies | set_brush, add_strokes, list_strokes | no |  |
| Set how much a new stroke's pattern changes | set_brush, add_strokes, list_strokes | no |  |
| Set how far a new stroke's touch varies | set_brush, add_strokes, list_strokes | no |  |
| Open a stroke's menu | select_stroke, vary_strokes, update_strokes, remove_strokes, merge_strokes, split_strokes, set_stroke_chords, list_stroke_ways, set_stroke_way, list_stroke_passes, play_stroke_pass, set_stroke_stay, clean_sound, pull_instrument | no |  |
| Open the menu of a sample in the list | set_brush, show_channel, clean_sound, pull_instrument | no |  |
| Paint a stroke; drop a sound on the field | add_strokes | part | Click, drag and add_strokes use Piece. No library drop, audition, loop offer, variants, offset, phase or automation arguments. Not checked on a Mac. |
| Lay a sound as one stroke across the whole piece | add_strokes | no |  |
| Answer the offer to extend the loop when a sound dropped on the field is longer than it: Extend the loop, or Keep the loop | answer_loop_offer, get_state | no |  |
| Select a stroke | select_stroke | part | Click or name a stroke. Escape or the open field clears it. The row now shows the stroke and More; level, fades, chords and Clean are disabled. Not checked on a Mac. |
| Select several strokes together | select_stroke | part | Shift-click adds or removes; the tool can add. Hand holds one brush track only. |
| Split a stroke in two at a place, or every stroke that lies there | split_strokes | part | Command-E at the playhead or split_strokes at a time. No menu. Not checked on a Mac. |
| Select a part of strokes: the time between two places, on the strokes it was dragged across | select_span | no |  |
| Copy, cut, paste, delete, duplicate, split, crop, mute or reverse a part of strokes | edit_span | no |  |
| Carry a part of strokes somewhere else, or a copy of it; nudge it a step | edit_span | no |  |
| Move, copy, cut, paste, duplicate or nudge several selected strokes together | update_strokes, duplicate_strokes, remove_strokes | part | Drag, keys and tools. One track per selection, clipboard local to the field. Not checked on a Mac. |
| Move, resize, repeat, trim a stroke; on or off the grid | update_strokes | part | Piece handles moves and trims. Command frees a move; Option frees a trim or paint. X11 does not send modifier changes during the drag. Size in the row. No custom grid, offset or phase arguments. Not checked on a Mac. |
| Fade in and out; crossfade two strokes of a sound | update_strokes | part | Tool only, no crossfade control. Not checked on a Mac. |
| Set a stroke's own level | update_strokes | part | Tool only. Not checked on a Mac. |
| Mute, reverse | update_strokes | part | Row, keys and tool; no menu. Not checked on a Mac. |
| Quantize a stroke, or every selected one: put its start and its end on the grid | update_strokes | part | Command-U in BPM mode. No custom grid. Not checked on a Mac. |
| Leave a stroke to chance: it sounds on some passes of the loop and sits the others out | update_strokes, add_strokes | part | Tools only. Not checked on a Mac. |
| Draw, move and clear level automation | update_strokes, add_strokes | no |  |
| Duplicate | duplicate_strokes | part | Command-D, row and tool; no menu. Not checked on a Mac. |
| Drag a copy of a stroke somewhere else, and leave the stroke where it is | duplicate_strokes | no |  |
| Cut, copy and paste a stroke | duplicate_strokes, remove_strokes | part | Command-X, C and V within the field. No menu. Not checked on a Mac. |
| Delete | remove_strokes | part | Delete, Backspace, row and tool; no menu. Not checked on a Mac. |
| Erase part of a stroke | erase_span | no |  |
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
