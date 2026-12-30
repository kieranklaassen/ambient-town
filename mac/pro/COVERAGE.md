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
| Read peak and RMS on a strip, see a held peak and clear it and the clip lamp | part | The caller supplies readings and clears its own peak number on the same click. The meter draws no number. Tab stops at a meter, which it does not on the web, and no ring shows it there yet. |
| Read the Output peak or the small level on a bottom bar tab | yes | The tab has one plain bar, no hold and no lamp. |
| Read the horizontal meter in the top bar | no | Only vertical meters are drawn. |
| Use a slider or an editable number field | no | |
| Use a joined group, a tab, a segmented choice, a tick or a chip | no | |
| Type in a field or search a list | no | |
| Open a dropdown, menu or panel, or use a row in one | no | |

## What has been checked, and where

The fader, the knob and the meter have been tried in a Mac window with a real
pointer and keys. There a click put out the meter's lamp and its held line,
and forty meters moving at once, in a release build, took about 13 % of one
core. The meter's readings were made up: it has not been tried with live audio
or a screen reader.
The page was compared with the web's controls in Graphite and Paper. The other
seven schemes have not been compared for the fader, the knob and the meter.
