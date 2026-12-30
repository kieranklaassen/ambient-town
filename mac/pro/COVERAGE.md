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
| Type or drag the number under a fader or knob, or turn it with the wheel | no | The number is text. Neither control handles the wheel. |
| Read peak and RMS on a strip, see a held peak and clear it and the clip lamp | part | The caller supplies readings and clears its own peak number on the same click. The meter draws no number. Tab stops at a meter, which it does not on the web. Blood draws its focus ring outside the bars. |
| Read the Output peak or the small level on a bottom bar tab | yes | The tab has one plain bar, no hold and no lamp. |
| Read the horizontal meter in the top bar | no | Only vertical meters are drawn. |
| Use a slider or an editable number field | no | |
| Choose from a dropdown | yes | The list is a Pro menu, not the browser's own select. A mark shows the value, and a pick closes the list. The usual value is quieter. |
| Choose one of a few values side by side | yes | Arrows wrap and skip values that are off. Home and End go to the ends. Only these keys ask the caller to move focus. A click, Enter or Space picks without asking for focus. Tab reaches each enabled value. |
| Change tabs | yes | The chosen tab has a line under it. A bar tab can show a count or word beside its name. The caller still draws any sign or meter. |
| Press one of a joined group | yes | The ground is 24 points high, 28 for tools, not the bare kit's 20. Buttons fill the space inside it. Each has its own info, press and off state. The chosen tool is filled with the accent. |
| Tick a box | yes | The box and its words make one button. |
| Use a chip | no | |
| Type in a field or search a list | no | |
| Open a menu under a button or at the pointer and walk its rows | yes | Control-click opens it at the pointer. The arrows wrap and skip headings, notes and controls that are off. A choice stays open. Pass `Town.turns` to `Menu.take` and draw `Menu.at(turns)` to dismiss on resize or loss of focus. |
| Open and shut parts of a menu | yes | A click, Enter or Space toggles a part. `Menu.folds` remembers the open parts between menus. Notes wrap at spaces. |
| Pick from a row of cells | yes | Actions, choices, signs and switches wrap onto more lines as needed. Each enabled cell is a stop. The mark follows its id when other rows change. A cell keeps the menu open unless `shuts` is set. |
| Drag an amount in a menu or step it down and up | no | The scale and figure in Randomize are missing. |
| Scroll a long menu | yes | The arrows, Home and End bring the whole marked row into view. The wheel and trackpad scroll by hand. Enter and Space do nothing if the marked row is out of view or cut off. |
| Open a panel | no | |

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

Jost has no flat, natural or sharp sign, and a Mac took them from a wide face.
The three Jost files now carry those of Noto Sans Symbols.

The dropdown, segmented choice, tabs, joined buttons and ticks were compared
at rest with the web in Graphite, Paper and Dusk in headless renders on Linux.
The open dropdown was checked in Graphite.

In a Mac window with a real pointer and keys, the dropdown opened, took the
arrows and Enter, and shut on an outside press. A tab, its count, a joined
button and the ticks took a click. The arrows moved the choice and wrapped.
Controls that were off took no click.

A click on a segment left the keyboard ring on it in that window. Blood's
scene tests on Linux check the fix and the two joined heights. These changes
have not been tried on a Mac. None of the five has been tried with a screen reader.
