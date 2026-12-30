# What `pro` has to do

These are the controls shared by the parts of the app, not the things each
part does with them. The measures and states are in [Pro UI](../../docs/pro-ui.md).

| What a person does | Works | What is missing or differs from the web |
|---|---|---|
| Use any of the nine colour schemes | yes | `Look.of` gives the colours, measures and faces. `Look.over` puts them on another ground. |
| Press a button, a word in a bar or the main action | yes | The focus ring also shows while the mouse holds the button down. The main button is 28 points high, as in the measures. |
| Switch something on, switch a view, choose a tool or record | yes | `switch`, `view_switch`, `chosen` and `record` use the same ring as the other buttons. |
| Read what a control does by pointing at it or reaching it with Tab | part | A control that is off gives no info. Blood puts what the pointer can reach in the Tab order too. Tab must skip it. |
| Drag a fader or turn a knob by its middle or ring | part | The pointer keeps its usual shape. Blood sets it for a window, not for one control. Coming straight onto the ring, the track lights up on the next movement. |
| Set a number with the keys, turn it finely with Shift, double-click for the usual value or cancel a drag with Escape | yes | |
| Type or drag the number under a fader or knob, or turn it with the wheel | part | `editable_fader`, `editable_fader_with_meter` and `editable_knob` take a `Number` each. Their readouts are separate Tab stops. Only a focused control takes the wheel. The `Grip` calls still draw plain text. Delete after the app has taken back focus needs app routing. |
| Read peak and RMS on a strip, see a held peak and clear it and the clip lamp | part | The caller supplies readings and clears its own peak number on the same click. The meter draws no number. Tab stops at a meter, which it does not on the web. Blood draws its focus ring outside the bars. |
| Read the Output peak or the small level on a bottom bar tab | yes | The tab has one plain bar, no hold and no lamp. |
| Read the horizontal meter in the top bar | yes | `horizontal_meter` draws a peak, a held mark and an optional speaker. Tab stops here too. |
| Use a slider or an editable number field | part | A slider can put its words above the line, take a bipolar range and reset to its usual value. A Figure can use a different step for dragging. Both commit typed values on Return or blur, not as each digit arrives. They read units including pan and kHz, not arithmetic or clock times. |
| Choose from a dropdown | yes | The list is a Pro menu, not the browser's own select. A mark shows the value, and a pick closes the list. The usual value is quieter. |
| Choose one of a few values side by side | yes | Arrows wrap and skip values that are off. Home and End go to the ends. Only these keys ask the caller to move focus. A click, Enter or Space picks without asking for focus. Tab reaches each enabled value. |
| Change tabs | yes | The chosen tab has a line under it. A bar tab can show a count or word beside its name. The caller still draws any sign or meter. |
| Press one of a joined group | yes | The ground is 24 points high, 28 for tools, not the bare kit's 20. Buttons fill the space inside it. Each has its own info, press and off state. The chosen tool is filled with the accent. |
| Tick a box | yes | The box and its words make one button. |
| Narrow a list with a named chip | yes | The count and colour dot are optional. A chosen All can be raised instead of filled. The caller decides when there is room for counts. |
| Type in a field | yes | Blood edits one line. The caller keeps the selection and history in `ui.TextField`, marks invalid entries and binds Return, Escape or step keys. |
| Search a list or type in Find | yes | Escape or the cross clears a library search. Find sends Escape to the caller instead. The caller supplies the tally and the list, and omits the tally in a narrow flexible layout. Fixed widths below 160 hide it here. |
| Open a menu under a button or at the pointer and walk its rows | yes | Control-click opens it at the pointer. The arrows wrap and skip headings, notes and controls that are off. A choice stays open. Pass `Town.turns` to `Menu.take` and draw `Menu.at(turns)` to dismiss on resize or loss of focus. |
| Open and shut parts of a menu | yes | A click, Enter or Space toggles a part. `Menu.folds` remembers the open parts between menus. Notes wrap at spaces. |
| Pick from a row of cells | yes | Actions, choices, signs and switches wrap onto more lines as needed. Each enabled cell is a stop. The mark follows its id when other rows change. A cell keeps the menu open unless `shuts` is set. |
| Drag an amount in a menu or step it down and up | yes | A press jumps to 0, 50 or 100. A drag starts at 3 horizontal points. The scale and signs step by 5. Escape shuts the menu and keeps the last value. The pointer keeps its usual shape. |
| Scroll a long menu | yes | The arrows, Home and End bring the whole marked row into view. The wheel and trackpad scroll by hand. Enter and Space do nothing if the marked row is out of view or cut off. |
| Read a row in a panel or window | yes | The name and optional note share the control's info. Window rows line up their controls after a 132-point name and a 24-point gap. |
| Choose and use a list row | yes | Rows have one height. Up, Down, Home and End move the selection past rows that are off and bring it into view. Enter and Space use a row. The caller owns the items and their order. |
| Scroll a list or a column of controls | yes | The wheel can leave the selection behind. A long list has a Scroll list stop before the visible rows for scrolling with the keys. A plain column uses Blood's scroll area. There is no fade at the ends. |
| Open a panel or a sheet | yes | The title stays put while the body scrolls. Only a sheet blocks the page. Escape, × or a press outside closes it. The caller supplies the last enabled stop for Shift-Tab, returns focus and closes on a window turn. |
| See a short hint after pointing | yes | The caller ticks Blood's tooltip timer and supplies the words for the hovered control. The hint flips or shifts at an edge. It has no Tab stop of its own. |

## What has been checked, and where

The fader, the knob and the meter have been tried in a Mac window with a real
pointer and keys. There a click put out the meter's lamp and its held line,
and forty meters moving at once, in a release build, took about 13 % of one
core. The meter's readings were made up: it has not been tried with live audio
or a screen reader.
At rest the fader and the knob were compared with the web's by eye in all nine
schemes, and the open menu in Graphite, Paper and Dusk. The meter was looked at
in Graphite, Paper and Dusk. Its focus ring was seen in a Mac window.

In a Mac window with a real pointer and keys, the menu opened from its button
and by Control-click at the pointer. The arrows skipped Merge and wrapped.
End, Enter on a choice, Escape, hover, a pick and undo worked. A press outside
closed the menu without firing the button underneath. The next press fired it.
Switching to another app closed the menu too.

There too, a menu with thirty more rows kept the marked row in view after End,
Home, both wraps and the arrows, and the wheel scrolled it. Enter did nothing
while the marked row was out of view, and a click after scrolling pressed the
row under the pointer. The menu has not been tried in the app itself, nor with
a screen reader.

On Linux, scene tests cover folding, walking and picking cells, wrapping cells
and notes, and closing on a change of `Town.turns`. The stroke menu was looked
at in Graphite, Paper and Dusk in headless renders. The Way note took the same
three lines as on the web in a separate Graphite render.

In a Mac window with a real pointer and keys, clicks and keys opened and shut
parts, and the menu remembered them after Escape. Adding turns kept the ring
on +. After a click on a chord the arrows went on from it, and a clicked
heading showed no second mark. With three parts open in a low window, End,
Home, the arrows and the wheel scrolled the menu. It shut when another app
came to the front and when the window was resized, and stayed shut. This was
the page of controls: the parts and cells have not been tried in the app
itself, nor with a screen reader.

On Linux, scene tests cover the amount stops, dragging past both ends, the
wheel over the scale, and one end on release, Escape or a window turn. The
four amounts in Randomize were compared with the web in headless renders in
all nine schemes. On the Mac page, a click and keys set Chords, dragging
Speed past the end stopped at 100 and disabled +, and Escape kept Pattern
at 20 on reopening. The page has no piece or undo history.

Jost has no flat, natural or sharp sign, and a Mac took them from a wide face.
The three Jost files now carry those of Noto Sans Symbols.

The dropdown, segmented choice, tabs, joined buttons and ticks were compared
at rest with the web in Graphite, Paper and Dusk in headless renders on Linux.
The open dropdown was checked in Graphite.

In a Mac window with a real pointer and keys, the dropdown opened, took the
arrows and Enter, and shut on an outside press. A tab, its count, a joined
button and the ticks took a click. The arrows moved the choice and wrapped.
Controls that were off took no click.

After the fix, clicking a segment in the Mac window left no ring. The joined
groups drew at 24 and 28 points. None of the five has been tried with a screen reader.

On Linux, scene tests cover typing after a click, replacing selected text,
Return, clearing a search and returning focus, Escape in Find, Tab past off
controls and Space on a chip. Headless renders in Graphite, Paper and Dusk
were compared with the web. The search and chips use the library's measures,
not the bare kit's in the captures. The running web library also has the
rounded chips and taller search. In a Mac window, selecting and replacing
text, typing immediately after clicking clear, Escape in search and Find,
choosing a coloured chip and correcting an invalid Seed worked. The page
uses sample counts. App shortcuts, composition and a screen reader are untested.

On Linux, scene tests cover list navigation and scrolling, a sheet in a
160-point window, Tab and Shift-Tab around its ends, the blocked page,
returning focus, and a delayed hint at the top edge. The gallery keeps the
last action and info below four pages of examples. The headless renders
use a 620-point window. Settings is a sample of the window and its rows,
not the app's settings.

In the Mac gallery, Tab wrapped from Follow to the cross and Shift-Tab
returned to Follow. Space changed a setting. Escape and a press outside
returned focus to Settings. The list skipped Soft keys, End reached Ocean,
and Down wrapped to Low drone. Return reported the right row each time.
The list and the column beside it scrolled independently. The scroll stop
took the arrows. Blood draws its ring outside the list, so a parent that
clips at the same edge can cut off a side of the ring. The Settings hint
appeared above its button in all nine schemes.

On Linux, scene tests cover opening and leaving a number by mouse and keys,
grouping arrows and wheel turns, dragging a level in half dB and jumping,
dragging and resetting a slider. Headless renders of the four Depth sliders
were compared with the web in all nine schemes, with focus on the first line.

In the Mac gallery, the wheel took a focused slider from 40 to 43 and left
an unfocused one alone. Double-click restored 100. Escape put a drag back
at 64. Typing 2k, R32 and -7.5 set the knob, pan and fader. A click away
kept R20 on a bipolar slider. The inside slider moved from 40 to 20 on a
drag over its number. The gallery has no undo history, agent or MIDI input.

On Linux, the horizontal meter was compared with the web at −80, −9, −2
and +1 dBFS in all nine schemes. The fill starts at −60 and changes colour
above −6. In the Mac gallery, pointing at the speaker or the bar showed
Output level. A selected tab and a checked box used the text colour for
their focus rings. Blood used blue for selected text in a number field
instead of the scheme's accent.

## Run the gallery

From `mac/` with Blood 0.0.22 and its packages installed:

```sh
blood build town.pro.page.main -o /tmp/pro-gallery
PRO_FONTS="$PWD/pro/fonts" PRO_SCHEME=graphite /tmp/pro-gallery
```
