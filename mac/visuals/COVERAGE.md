# What `visuals` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Visuals

The section was checked in a Mac trial with Field's `axis` and a call to
`town.visuals.section` after `upper`. The app owner still has to connect
that call. Dragging snaps to beats unless Option is held. See [the picture
checks](STYLES.md#what-has-been-checked) for the renderer's limits.

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Open the Visuals tab of the browser: the picture of the piece, and what it is drawn with | show_visuals | part | No preview above the lists. |
| See the visuals of the piece: which there are, where each is drawn and what its knobs follow | get_visuals | part | The column shows the stretch or stroke, preset and known knobs. Only the errand gives the row. |
| Have the picture fill the window, and bring the page back | show_visuals | no |  |
| Open the picture in a window of its own, for a second screen or a call, and close it | show_visuals | no |  |
| Measure how far the picture is behind the sound, and see the two drawn against each other | show_visuals, get_visual_sync | no |  |
| Have the picture follow the performance, or draw it as its visuals alone make it | show_visuals, get_visuals | no |  |
| Show the Visuals section of the timeline, and put it away | show_visuals | part | The switch and errand remember the setting. Needs the app call above. |
| See the picture behind the strokes of the field, and how strong it is, and keep it there | show_visuals | part | Strength for all styles with Mirror. No switch or Stay. |
| Show the styles as tiles with their stills or as rows | list_visual_styles | part | Rows only. |
| See what the music does now, as the visuals follow it, what a knob is moved by and how much of a visual shows | get_visuals | part | Names the source but has no live meters. |
| Switch the Visuals tab between the visuals of the piece, the styles to draw with and the pedals | get_visuals, list_visual_styles | yes |  |
| Pick the palette the picture is shown in | set_visual_look | yes |  |
| Set how much film grain lies over the picture | set_visual_look | yes |  |
| Pick one of the visuals of the piece, so that its knobs show | show_visuals, get_visuals | yes |  |
| Turn a knob of a visual: Level, Size, Glow and Colour of a style, or the knobs a bend has | update_visual | part | Only Mirror is drawn among the bends. |
| Have a knob of a visual follow something in the music, or stay where it stands | update_visual, list_visual_styles | part | Reads cues and strokes, but not live keys or input. |
| Switch a visual between the two variations of its style, or give it another style | update_visual | part | Only the errand changes the style. |
| Draw a visual in a preset of its style, or as the style draws itself | update_visual, list_visual_presets | yes |  |
| Draw a visual in a new look made by chance | randomize_visual, update_visual | part | Varies Size, Glow and Colour, not the world. |
| Save how a visual is drawn as a preset of your own, and star it | save_visual_look, set_starred | yes |  |
| Draw a visual in a look you saved, or in one made in this visit | update_visual, list_visual_looks | yes |  |
| Delete a look you saved | delete_visual_look | yes |  |
| Link a visual to the selected stroke, so that it shows while that stroke sounds | update_visual | yes |  |
| Unlink a visual from its stroke | update_visual | yes |  |
| Have a visual drawn for the whole piece instead of a stretch of it | update_visual | yes |  |
| Remove a visual from the piece, or all of them | remove_visual | part | Only the errand can remove all. |
| Search the visual styles, and read what each one draws and follows | list_visual_styles | yes |  |
| Go through the presets of a style, search the presets of all of them, and add a style in one | list_visual_presets, add_visual | yes |  |
| See a new look of a style, or of any style at all, made by chance, before adding it | add_visual, randomize_visual | part | Keeps the last 24 in Just made. No preview or world generation. |
| Find what you starred and the looks you saved, and add one | list_visual_looks, get_picks, add_visual | part | Starred and Yours are in Styles. Only drawable kinds can be added. |
| Star a style, a bend, a preset of a style or a saved look, and take the star off | set_starred, get_picks | yes |  |
| Look at a style or a bend alone in the picture before adding it | list_visual_styles, add_visual | no |  |
| Add the picked style or bend to the piece, drawn for the whole of it | add_visual | part | All styles and Mirror can be added. Other bends cannot. |
| Drag a style onto the Visuals section, to draw it for a stretch of the piece | add_visual | no |  |
| Drag a style onto a stroke, to link a new visual to it | add_visual | no |  |
| Drag one of the visuals of the piece from the list onto the section or onto a stroke | update_visual | no |  |
| Move the block of a visual in the Visuals section, and drag its ends to make its stretch longer or shorter | update_visual | part | Needs the app call above. |
| Stretch the block of a visual over the whole piece | update_visual | part | Double-click. Needs the app call above. |
| Delete the selected block of a visual with the Delete key | remove_visual | part | Needs the app call above. |
| Nudge the selected block of a visual with the arrow keys | update_visual | part | Needs the app call above. |
| See which effects of the piece can lie on the picture, and which lie there | get_visuals, get_channel | part | Lists effects by channel and marks saved pedals. No plates are drawn. |
| Lay an effect on the picture as a pedal | lay_pedal | no |  |
| Pick a pedal, so that its place, size and turn show | lay_pedal, get_visuals | no |  |
| Move a pedal on the picture | lay_pedal | no |  |
| Make a pedal larger or smaller, and turn it | lay_pedal | no |  |
| Take a pedal off the picture, or all of them | lift_pedal | no |  |
