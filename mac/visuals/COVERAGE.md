# What `visuals` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Visuals

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Open the Visuals tab of the browser: the picture of the piece, and what it is drawn with | show_visuals | part | The column draws when selected. Library has no tab button yet, and there is no preview above the lists. |
| See the visuals of the piece: which there are, where each is drawn and what its knobs follow | get_visuals | part | The column shows the stretch or stroke, preset and known knobs. Only the errand gives the row. |
| Have the picture fill the window, and bring the page back | show_visuals | no |  |
| Open the picture in a window of its own, for a second screen or a call, and close it | show_visuals | no |  |
| Measure how far the picture is behind the sound, and see the two drawn against each other | show_visuals, get_visual_sync | no |  |
| Have the picture follow the performance, or draw it as its visuals alone make it | show_visuals, get_visuals | no |  |
| Show the Visuals section of the timeline, and put it away | show_visuals | no |  |
| See the picture behind the strokes of the field, and how strong it is, and keep it there | show_visuals | part | Strength for Dusk and Dot screen with Mirror. No switch or Stay. |
| Show the styles as tiles with their stills or as rows | list_visual_styles | part | Rows only. |
| See what the music does now, as the visuals follow it, what a knob is moved by and how much of a visual shows | get_visuals | part | Names the source but has no live meters. |
| Switch the Visuals tab between the visuals of the piece, the styles to draw with and the pedals | get_visuals, list_visual_styles | part | The three lists are built. Library has no tab button yet. |
| Pick the palette the picture is shown in | set_visual_look | part | Reads the palette and asks for a change. The app refuses Edit. |
| Set how much film grain lies over the picture | set_visual_look | part | Reads the grain and asks for a change. The app refuses Edit. |
| Pick one of the visuals of the piece, so that its knobs show | show_visuals, get_visuals | part | Built in the column. Library has no tab button yet. |
| Turn a knob of a visual: Level, Size, Glow and Colour of a style, or the knobs a bend has | update_visual | part | The app refuses Edit. |
| Have a knob of a visual follow something in the music, or stay where it stands | update_visual, list_visual_styles | part | The app refuses Edit. No cue, key or input feed yet. |
| Switch a visual between the two variations of its style, or give it another style | update_visual | part | Only the errand changes the style. The app refuses Edit. |
| Draw a visual in a preset of its style, or as the style draws itself | update_visual, list_visual_presets | part | Can ask to set or clear the preset. The app refuses Edit and the shaders do not draw worlds. |
| Draw a visual in a new look made by chance | randomize_visual, update_visual | part | Varies Size, Glow and Colour, not the world. The app refuses Edit. |
| Save how a visual is drawn as a preset of your own, and star it | save_visual_look, set_starred | part | The look and star are saved locally. The app refuses the Edit that names the visual. |
| Draw a visual in a look you saved, or in one made in this visit | update_visual, list_visual_looks | part | Looks are copied by value. The app refuses Edit. No worlds yet. |
| Delete a look you saved | delete_visual_look | part | The errand and column remove the look and its star. Library has no tab button yet. |
| Link a visual to the selected stroke, so that it shows while that stroke sounds | update_visual | part | Reads existing links. The app refuses Edit. |
| Unlink a visual from its stroke | update_visual | part | The app refuses Edit. |
| Have a visual drawn for the whole piece instead of a stretch of it | update_visual | part | Reads both placements. The app refuses Edit. |
| Remove a visual from the piece, or all of them | remove_visual | part | Only the errand can remove all. The app refuses Edit. |
| Search the visual styles, and read what each one draws and follows | list_visual_styles | part | Search and groups are built. Library has no tab button yet. |
| Go through the presets of a style, search the presets of all of them, and add a style in one | list_visual_presets, add_visual | part | Lists and searches all presets. The app refuses Edit. No worlds yet. |
| See a new look of a style, or of any style at all, made by chance, before adding it | add_visual, randomize_visual | part | Keeps the last 24 in Just made. No preview or world generation. |
| Find what you starred and the looks you saved, and add one | list_visual_looks, get_picks, add_visual | part | Starred and Yours are in Styles. The app refuses Edit. |
| Star a style, a bend, a preset of a style or a saved look, and take the star off | set_starred, get_picks | part | The errand and column keep visual stars locally. Library has no tab button yet. |
| Look at a style or a bend alone in the picture before adding it | list_visual_styles, add_visual | no |  |
| Add the picked style or bend to the piece, drawn for the whole of it | add_visual | part | Only Dusk, Dot screen and Mirror can be added. The app refuses Edit. |
| Drag a style onto the Visuals section, to draw it for a stretch of the piece | add_visual | no |  |
| Drag a style onto a stroke, to link a new visual to it | add_visual | no |  |
| Drag one of the visuals of the piece from the list onto the section or onto a stroke | update_visual | no |  |
| Move the block of a visual in the Visuals section, and drag its ends to make its stretch longer or shorter | update_visual | no |  |
| Stretch the block of a visual over the whole piece | update_visual | no |  |
| Delete the selected block of a visual with the Delete key | remove_visual | no |  |
| Nudge the selected block of a visual with the arrow keys | update_visual | no |  |
| See which effects of the piece can lie on the picture, and which lie there | get_visuals, get_channel | part | Lists effects by channel and marks saved pedals. No plates are drawn. |
| Lay an effect on the picture as a pedal | lay_pedal | no |  |
| Pick a pedal, so that its place, size and turn show | lay_pedal, get_visuals | no |  |
| Move a pedal on the picture | lay_pedal | no |  |
| Make a pedal larger or smaller, and turn it | lay_pedal | no |  |
| Take a pedal off the picture, or all of them | lift_pedal | no |  |
