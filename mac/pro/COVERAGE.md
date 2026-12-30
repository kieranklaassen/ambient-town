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
| Use a joined group, a tab, a segmented choice, a tick or a chip | no | |
| Type in a field or search a list | no | |
| Open a menu under a button or at the pointer and walk its rows | part | Control-click opens it at the pointer. The arrows wrap and skip rows that are off. A choice stays open. Folded parts and rows of cells are missing. |
| Scroll a long menu | yes | The arrows, Home and End bring the whole marked row into view. The wheel and trackpad scroll by hand. Enter and Space do nothing if the marked row is out of view or cut off. |
| Open a dropdown or panel | no | |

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
