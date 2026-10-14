# Keyboard shortcuts

The keys are Ableton Live's wherever Live has a key for something the app does, bar two: **Mod+K** is the app's own, and Live's Key Map key moved to **Mod+Shift+K** because of it; and a bare **M** is the mixer, so Live's M, the computer keyboard's switch, is on **N**, the key beside it. The map is one file, `app/frontend/pages/live/keymap.ts`: the key handler, the shortcut sheet (**Mod+/**), the info view and the keys the buttons' titles name all read from it. `shortcutLabel(action)` gives an action's keys as the platform prints them.

**Mod** is Cmd on a Mac and Ctrl elsewhere.

## Live's keys

| Key | In Live | Here |
|---|---|---|
| Space | Play from the start marker, stop | Play from where the playhead was put; stop and return to it |
| Shift+Space | Continue from the stop point | Continue, or pause where it is |
| Home (Fn+← on a Mac laptop) | Insert marker to the beginning | Playhead to the start of the piece. Stopped, it goes there and stays stopped, and the next Space plays from the start; playing, the piece carries on from the start without a stop. Stop pressed again while stopped does the same. In a browser list that has the keys, Home is the list's: its first row (see ↑ ↓ below) |
| F9 | Record | Record the live input onto the field, and stop |
| Mod+Shift+C | Capture MIDI | Keep what was just played: every section drawn on the field becomes a stroke (`docs/keep.md`) |
| Mod+L | Loop selection | With a stroke, several strokes, or a part of one selected, the loop brace goes around it and the loop is on: the timeline comes round on that stretch alone, and the rest of the piece stays where it is, unheard meanwhile. Pressed again on the same selection, or with nothing selected, it switches the loop off and on. The grey brace along the top of the ruler is the whole piece, and its end drags; the lit one inside it is the part the loop comes round on, and a double-click on it loops the whole piece again (`docs/loop-selection.md`) |
| ← → | Nudge the selection by the grid; with nothing selected, move the insert marker | Nudge the selected stroke or marker one step of the snap; with several strokes selected all of them together, and with a part selected the part (`docs/select-part.md`); with none selected, the playhead. Held, it walks on, step by step. In the browser's Effects list, while it has the keys, the two are the list's, as in Live's browser: → opens the picked effect's presets under it, ← folds them away or goes from a preset back to its effect, and a press with nothing to open or fold does nothing. The other three lists have no use for them, so there they still nudge |
| 0 | Activate or deactivate the selection | Mute or unmute the selected stroke, on the top row or the number pad; with several selected, all of them, going by the one picked last; with a part selected, the part alone. With no stroke selected it does nothing. In a field that takes figures (Length, the seed, a search) a 0 is typed, and a 0 given to a control in Key Map mode does that and not this |
| R | Reverse the selected audio clip | Play the selected stroke backwards, or forwards again; with several selected, each of them; with a part selected, the part alone |
| Mod+U | Quantize | Put the selected stroke on the grid as it stands, its start and its end, in a piece read by BPM; with several selected, each of them. With no stroke selected, or in a piece read by time, the key is the browser's |
| Drag across clips | Select time | With the Select tool, a drag that starts on the open field selects a **part**: the part of every stroke its box crosses, between its two sides. Shift and a drag along a stroke selects a part of that one. A plain drag on a stroke still moves it: a stroke has no title bar to keep for that. Over whole strokes the box selects them. What works on a stroke then works on the part alone (`docs/select-part.md`) |
| Shift+← and Shift+→ | Stretch the selection of time | With a part selected: its end goes one step of the snap, shorter or longer. Held, it walks on. Shift and a click moves its nearer end to the pointer. With no part selected the keys do nothing |
| Mod+C | Copy | Copy the selected stroke; with several selected all of them, and with a part selected the part |
| Mod+X | Cut | Cut the selected stroke: it is copied and comes off the field. With several selected all of them; with a part selected the part, which leaves a gap in its strokes |
| Mod+V | Paste at the insert marker | Paste what was copied at the playhead, on the rows it came from: several strokes as far from each other as they were, and a part in place of what its sound had there. Stopped, the playhead goes to the end of what was pasted, so the next paste lands after it |
| Mod+D | Duplicate | Duplicate the selected stroke; several selected strokes together, after the last of them; a selected part again right after itself, and pressed again it goes on. With no stroke selected, the whole loop, as Mod+Shift+D does |
| Mod+Shift+J | Crop Clip | With a part selected: Crop. The part stays and the rest of its strokes goes. With no part selected the key is the browser's. The key is Live's as remembered, not looked up |
| Mod+Shift+D | Duplicate Time | Duplicate the loop: the piece is twice as long, with everything painted again in the second half |
| Shift+click | Add to the selection, or take out of it | With the Select tool: the stroke joins the strokes selected, or leaves them, and nothing is taken hold of. Mute (**0**), Reverse (**R**), Delete, Split (**Mod+E**) and Merge, and Quantize (**Mod+U**) in a piece read by BPM, are then about every stroke selected, each as one step of undo, and so are Copy, Cut, Paste, Duplicate, the arrow keys and a drag on one of them (`docs/select-part.md`). A press without Shift is one stroke again, and Shift on the open field leaves the selection as it is. With a part selected, Shift and a click moves the part's nearer end instead. A finger has no Shift: on a touch screen the agent's `select_stroke` with `add` is the way (`docs/stroke-merge.md`) |
| Mod+A | Select All | Select every stroke on the field. With text selected on the page, or in a field that takes typing, the key is the browser's |
| Mod+E | Split | Cut at the playhead: the selected strokes it lies on, or with none selected every stroke it lies on. With a part selected, at the two ends of the part. The pieces lie end to end and each plays the part of the sound it had, and where a stroke was selected the part after the cut is. A click on the ruler puts the playhead somewhere without letting go of the selection. A right-click on a stroke has **Split here**, which cuts under the pointer. With text selected on the page the key is the browser's (`docs/split.md`) |
| Mod+J | Consolidate | Merge the selected strokes into one: they are rendered to one piece of audio, kept as a take, and one stroke of it stands where they were, sounding as they did. With a part selected across two strokes or more, the part: the strokes are cut at its ends first. A right-click on one of them has **Merge** too. With no stroke selected the key is the browser's (`docs/stroke-merge.md`) |
| Delete | Delete | Remove the selected stroke or marker; with several strokes selected, all of them in one step of undo; with a part selected, the part, which leaves a gap |
| Delete, on a knob or fader | Return the selected control to its default | With the keys on a knob, a fader or a dial (after a click or a drag on it, or Tab), Delete or Backspace puts it back to its default, as a double-click on it does, in one step of undo. A switch among an effect's knobs (Off and On, or one of two) goes back the same way, but a click switches it and a double-click switches it twice, so Tab is what puts the keys on it without switching it. The selected stroke or marker stays: from a control, Delete is the control's |
| Mod+R | Rename | Name the selected marker, typed where it stands |
| Mod+Z, Mod+Shift+Z, Ctrl+Y | Undo, redo | The same, and held they step on through the history. What they reach is listed under "What undo takes back". On a touch screen two fingers tapped together on the field undo and three redo (`docs/pencil.md`) |
| Mod+N | New Live Set | A new session, after asking. A browser tab keeps this key for a new window: use File in the top bar there |
| Mod+O | Open Live Set | Open a session: a file to pick in the desktop app, the list of sessions saved to your account in the Rails app |
| Mod+S | Save Live Set | Save the session: over its file in the desktop app (asking where the first time), to your account when signed in. The app keeps the session by itself either way |
| Mod+Shift+S | Save Live Set As | Save the session to a file you pick; it is on that file from then on |
| Mod+Shift+R | Export audio | Open the export panel on its Export page; with that page open, export |
| B | Draw Mode on and off | The paint tool, or back to select |
| A | Automation Mode on and off | The automate tool, or back to select |
| Mod+Shift+F (Alt+Shift+F too) | Follow | Follow |
| + and - | Zoom in and out | Zoom the timeline in and out |
| W | Fit the whole song in the window | Show the whole loop |
| Mod+1 and Mod+2 | Narrow and widen the grid | In a piece read by BPM: the grid a step narrower (down to 1/32) or wider (up to 8 bars). In a piece read by time there is no grid, and the keys are the browser's |
| Mod+3 | Triplet grid | In a piece read by BPM: the grid in triplets, on or off |
| Mod+4 | Snap to grid | In a piece read by BPM: whether what is painted, dropped, moved or trimmed lands on the grid |
| Mod+Alt+M | Show and hide the mixer | The mixer along the bottom, as a bare **M** does (see the app's own keys) |
| Mod+Alt+B | Show and hide the browser | The same: the browser pane at the left of the field, or on a narrow screen the drawer over it |
| Mod+Alt+L | Show and hide the detail view | Fold the bottom bar down to one row, or open it again |
| Mod+F | Search in the browser | The cursor goes to the browser's filter |
| Enter | Load the selected item from the browser | In a browser list that has the keys: a preset goes onto Keys, a chain onto its channel, and a sample is laid as one stroke across the whole piece, from the start to the end, on the first free rows (nothing when none are free) |
| Shift+Enter | Preview the selected item in the browser | In a browser list that has the keys: hear the picked row, or stop it, whether Play on click is on or off. Space does the same there. On a cell inside a row (a star, a play cell) the key stays the cell's |
| Enter, held | A key held down repeats | One Return, however long it is held: in a browser list a sample is laid once; on a cell of the chain in the bottom bar (Add effect, Add chain, an effect's swap, save and preset cells, its move cells, its lamp) the cell is pressed once; and in a list open above the bar a row is added or loaded once, with Shift too. Return leaned on over a cell opens its list and picks nothing in it, and Q held opens the swap list with its search empty. Tab that lands on a control the bar's edge cuts scrolls the bar until the control stands whole in it |
| ↑ ↓, Page Up, Page Down, Home, End | Move through the browser's list: a row, a page, to its first item and its last | In a browser list that has the keys: ↑ and ↓ pick the row above or below, Page Up and Page Down the row a page away (as many rows as the list shows, less one), Home the first row and End the last. The row landed on is picked as a click picks it: heard while Play on click is on, and in Samples it becomes the brush. A list of thousands draws its rows as they are reached, and End draws what waited first |
| ↑ ↓, Page Up, Page Down | Move through a list: a row, a page | In a list open above the bottom bar (the instruments, an effect's presets, Add effect, Add chain and the swap list): ↑ and ↓ move the cursor a row, Page Up and Page Down a page (as many rows as the list shows, less one), stopping at the first row and the last, wherever in the panel the focus is. Home and End stay the search field's own, for the caret |
| Mod+, | Preferences | The settings |
| ? | Show and hide the Info View | The same: the info view in the bottom left corner, which says what the control under the pointer does |
| F1 to F8 | Track activators of tracks 1 to 8 | Mute or unmute strips 1 to 8 of the mixer, in the order it draws them: each painted sound, then the keys, then the mic |
| S | Solo the selected tracks | Solo the selected sound |
| Q | Hot-Swap Mode on and off | Swap an effect of the chain in the bottom bar: the list of effects opens aimed at the effect under the pointer (else the one the focus is in, else the last of the chain, in front of a master's limiter), and the effect picked there takes its place, as it starts or on a preset picked for it. With the bar folded or on the Mix, Q brings the chain up first and is then about its last effect. One undo brings the old one back; Esc, or Q's cell again, leaves it. The swap cell among an effect's tools does the same |
| Mod+M | MIDI Map Mode | MIDI Map mode: click a control or a marker, then move a knob or fader or hit a pad |
| Mod+Shift+K (Mod+K in Live) | Key Map Mode | Key Map mode: click a control or a marker, then press the key it should have. Live has it on Mod+K, which is Find here (see the app's own keys) |
| N (M in Live) | Computer MIDI Keyboard on and off | The same, one key to the left: M is the mixer here |
| A S D F G H J K L, W E T Y U O P | Notes, while the computer keyboard is on | The same: A is C3 |
| Z and X | Octave down and up, while the computer keyboard is on | The same |
| Alt+drag (Cmd+drag on a Mac) | Drag without snapping | The same for a stroke dragged by its body, a trim and the eraser. On a Mac, Alt also lets go of the grid for a trim, a painted stroke and the eraser; on a stroke dragged by its body Alt is the copy, below. With the Paint tool, and with Select on the open field, Cmd+drag on a Mac is the sketch (under the app's own keys): there Alt is the key that leaves the grid |
| Ctrl+drag (Alt+drag on a Mac) | Drag a copy of a clip | Drag a copy of a stroke: the stroke stays where it stood and the copy lands on the snap, or off it with the key above held as well. The key is read as the drag goes and once more on letting go, as in Live, so letting go of it before the mouse button makes the drag a move |
| Double-click a clip | Show the clip in the detail view | Show the effects of the stroke's sound in the bottom bar, which opens if it was folded. On a fade knob or the level grip a double-click still resets that. With the paint tool it lays nothing; a sample row of the browser and the name of a mixer strip do the same |
| Esc | Close a dialog | Close the sheet or the settings, leave a map mode, or leave a field |

## The computer keyboard, and the letters

As in Live, the letters do one of two jobs, and **N** switches between them (Live's key for it is M, which is the mixer here):

- **On** (the keyboard cell in the top bar, left of **Key**, is lit): the home row and the row above play the instrument, and Z and X shift the octave.
- **Off**: those letters are shortcuts. That is where **A** (automate), **S** (solo) and **W** (whole loop) are, since each of them is a note while the keyboard is on.

**B**, **M**, **N**, **Q** and **R** are no note keys, so they work either way. So does **Shift+F**, full screen and focus mode: a bare **F** is a note while the keyboard is on (F3) and the same key as Shift+F while it is off. The switch is on when the app is first opened, because the keys have played the instrument since the app began; it is kept in the browser like the colour scheme. (Live opens with it off.)

## The app's own keys

Live has no key for these, and leaves the keys free, bar Mod+K and M:

| Key | What it does |
|---|---|
| M | The mixer along the bottom, on one key. It opens the bottom bar on the mix from wherever the bar was; M again puts the bar back as it was before: on its chain, on the perform deck, or folded. A mixer that was there all along is folded away. In focus mode the mixer comes up under the field, over the whole width, and M again (or Esc, or its fold cell) puts it away and the field is alone again. Mod+Alt+M, Live's own key for its mixer, does the same. This is the second key taken from Live, where M is the computer keyboard's switch: that is on N here |
| 1 2 3 4 5 | Select, paint, erase, automate, sketch |
| Mod+drag on the field | With the Paint tool, or with Select on the open field: sketch a sound to be made, from where it starts to where it ends, up for loud and down for soft; then say what it is (docs/sketch.md). Cmd on a Mac, Ctrl elsewhere. A Mod+click sketches one bar. The Sketch tool does the same with no key held |
| ` (the key left of 1) | Keep what was just played, on one key |
| V | Again: the selected stroke takes another variant of its sound, the sound played once more with other notes where it has them, at the amounts Vary is at. With no stroke selected it is the strokes just laid: the one the brush painted last, or all a throw of the hand laid. Each press is the next variant and one undo step, and a line that passes says what the stroke plays now. Only factory sounds vary; a made sound, a file or a take plays as it is, and the line says so. V is no note key, so it works with the computer keyboard on or off. The Again cells beside Vary and on the selected stroke's row do the same (`docs/preloading.md`, "Variants of a factory sound") |
| Shift+F (F too, with the computer keyboard off) | Full screen, and the window again. Pressed twice quickly: focus mode, the field alone with a hand of five sounds under it, and twice again out of it (docs/focus.md). Where the page cannot have the screen (inside another page), one press is focus mode. Live's F shows fade handles, which the app has no key for |
| Esc, in focus mode | Puts the mixer away if M brought it up; otherwise leaves focus mode, once nothing else is open |
| Shift+P | Perform in the bottom bar: scenes, the sounds that are in, three dials and cues (docs/perform.md). Again, and the bar shows what it showed before: the mix or a chain. In focus mode it swaps the hand for the perform bar and back. A bare P is a note while the computer keyboard is on, so the key is shifted either way |
| [ and ] | Move the chord that plays one step round the ring |
| Shift+1 to Shift+7 | Swap the chord that plays for chord 1 to 7 of the key |
| Mod+/ | The shortcut sheet |
| Mod+K | Find: a list of everything the app does opens over the field. A few letters narrow it, the arrow keys move the lit row, Enter does it, and Esc or Mod+K again closes the list. A row that cannot be done with one press says where in the app it is done. This is the one key taken from Live, where Mod+K is Key Map Mode: Key Map is on Mod+Shift+K here |
| Enter on Ask the agent, in Find; Mod+Enter from any row | Hands what is typed to the agent. With anything typed the list has a row **Ask the agent**: the first, and lit, when no command has that name (rows that only say where a thing is done follow it), and the last when one has. The list closes and the agent's window stays as it is: the status bar says the step the agent is on, with Stop, and then what it did, with Undo (docs/agent-native.md, "Asking from Find"). Where the agent has no model the row says why instead |
| A sound's name in the mixer, dragged onto another's; **Merge A into B** in Find | Merges two channels of the mix: the first goes into the second, and its strokes play through that strip from then on, at that strip's level and pan and not at its own. With a finger the name is held a moment first, Esc lets go of it. Where only one of the two has effects that chain is kept; where both have, a small panel asks which, each row naming the effects of its chain, with the channel that stays as the row Return takes. The other chain is taken off, and undo brings it back. The strokes are not changed: each sound keeps its own timing and its strokes their level curves. The merged strip says **2 sounds**: that line lists them, each with **Split** to give it a strip of its own again at the channel's level, pan, mute and solo, without its effects, and Find has **Split A off B**. Live has no key for this, and neither has the app: the pointer, Find and the agent (`merge_channels`, `split_channel`) do it |
| Right-click on a knob of an effect (Ctrl+click on a Mac; the menu key with the keys on the knob) | A menu with the knob's LFO: **Add LFO**, or its settings and **Remove LFO** when it has one. In the settings, Left and Right step through the shapes and Esc closes them. On any other knob the menu is one note: that it takes no LFO (docs/lfos.md) |
| Shift+M | Set a marker where the playhead is, or remove the one it stands on. (Live has a Set button for its locators and no key.) |
| , and . | The playhead to the marker before it, and to the next one. (In Live these two are only reached by mapping them.) |

## Keys you map yourself

In Key Map mode (**Mod+Shift+K**, or **Key** in the top bar) any button, marker, or mixer or device knob can be given a key, as in Live: click the control, press the key. From then on that key does that and nothing else. It is no longer its shortcut and no longer a note, whether the computer keyboard is on or off, until the mapping is removed. **1–9 to markers** in the Key Map list gives the digits to markers 1 to 9 in one go, which takes 1 to 5 from the tools.

Only bare keys are mapped. A press with Shift, Ctrl, Alt or Cmd held is always a shortcut, and Esc, Enter, Tab and Delete stay the app's. See `docs/markers-and-mapping.md`.

## What changed from the app's earlier keys

| What | Was | Now |
|---|---|---|
| Loop | L | Mod+L. L is a note, as in Live. |
| Record | R | F9 |
| Reverse | 9 | R |
| Playhead to the start | Home or . | Home. The full stop is the next marker now. For a day a bare 0 did it and mute was on Shift+0; 0 mutes again, as in Live. |
| The shortcut sheet | ? | Mod+/. ? shows and hides the info view, as in Live. |
| Key Map mode | Mod+K | Mod+Shift+K. Mod+K opens Find, the list of everything the app does. |
| The mixer | Mod+Alt+M, and it switched with the chain | M, and Mod+Alt+M still. It shows the mixer and puts the bar back as it was. |
| Computer keyboard on and off | M | N |

## What undo takes back

Undo and redo are one history of the piece, shared with the agent. A press takes back one edit, whoever made it:

- **Strokes**: painted, moved, resized, trimmed, faded, muted, reversed, left to chance, their level and their automation; duplicated, cut, pasted, split, merged, deleted, erased; the field cleared; a proposal kept; what was played kept.
- **The piece**: its length and Duplicate, the loop switch, the seed, depth, age, the vibe and its amount, repeats, the key and the chords, markers set, moved, named and removed. And its tempo, set in Find or by the agent: undo puts the tempo, the length of the loop in seconds and every stroke and marker back where they were, and the loops that keep time are rendered at it again. Each tempo set in Find or by the agent is a step of its own; a controller's encoder turned, or a tempo tapped, is one step for the whole turn. In a Link session the session's tempo goes back with it.
- **The mix**: level, pan, mute, solo and the EQ, Comp and Limit cells of every strip (each painted sound, Keys, the Mic, all painted sound together, the Master), and the master reverb's mix, decay, damping and predelay. A fader or a knob turned is one step for the whole turn, however far it went. Two channels merged into one, with the chain that was kept and the one that was taken off, are one step, and so is a sound split off again.
- **Instrument and effects**: the instrument chosen, its knobs and its preset; on every channel, the Mic's too, an effect added, turned, bypassed, moved or removed, a chain loaded, and an LFO put on a knob, changed or taken off (a drag of its rate or its depth is one step).

Not on the history, so undo leaves them where they are:

- **A tempo that comes from an Ableton Link session.** It is everyone's in the session, so it is not yours to take back: undo steps over it and puts what it brings back on its beat at the tempo there is now (`docs/link.md`). A tempo you set yourself is a step, above.
- **Switches of the instrument you play**: scale lock on or off, latch, and the computer keyboard. They are how the keys are played, not part of the piece.
- **Key and MIDI mappings**, which input device is picked and its format, the colour scheme, the zoom, Follow, the panes: they belong to the browser, not the piece.
- **What cannot be brought back**: a new session, a session opened over this one, and a sound, a take, a made preset or a saved session deleted. Each of those asks first.
- **Age.** A stroke that sank or faded away as the loop came round is not an edit: undo does not bring it back, though setting the age is a step.

Inside a field of text (Length, the seed, a marker's name, a search) Mod+Z is the field's own and takes back what was typed there. Return or Esc leaves a number field, and the next Mod+Z is the piece's again: type a seed, press Return, and Mod+Z takes the seed back. Everywhere else, a list included, it is the piece's.

The app can be shown inside another page. There a press on the paint field used to leave the keyboard with the page around it, so no key reached the app until something else in it was clicked. The app now takes the keyboard at every press.

## On a station in control mode

On a remote (`docs/stations.md`) a key does what it does anywhere, on the station it belongs to. Space, Home, the pass and the tape, the note keys, Undo and Redo are done on the main station. The keys that edit the piece or change this station's own view (the tools, zoom, selection, delete, duplicate, focus mode, the mixer and browser switches) work here. A key for something that is the main station's alone, such as **Mod+S**, **Mod+N**, **Mod+O**, record and Keep, does nothing and says so in a line that passes. Which is which is one table, `KEYS` in `app/frontend/agent/station-routes.ts` (read through `keymapRoute`), and a test fails for a keymap action with no row.

## Live keys with nothing behind them yet

Cut, copy and paste are about one stroke; the clipboard is the app's own and is forgotten when the page is closed. Mod+R names a marker and nothing else: strokes have no names. With the computer keyboard off, Z and X are free: Live zooms to the selection and back on them, which the app does not do. C (velocity) is free too, and V, Live's other velocity key, is Again here: the computer keys play at one level. A piece read by time has one step to land on, a beat, and no grid drawn, so Live's keys for the grid (Mod+1 to Mod+4) are left to the browser there; in a piece read by BPM they are the grid's (`docs/bpm-mode.md`). Mod+5, Live's switch between a fixed and an adaptive grid, has nothing to set: the grid is fixed, and only drawn thinner from far off.

## What has not been checked

- The list of Live's keys was written from memory of Live 12's shortcut list; the manual could not be reached from where this was built.
- Every key of the map was pressed on the built app in headless Chromium on Linux (120 checks, by a script kept with the project's files rather than in the repository), where Mod is Ctrl. Nothing was pressed on a Mac, in Safari or in the desktop app.
- A browser keeps some keys for itself. Chromium hands Ctrl+L, Ctrl+M, Ctrl+, and Ctrl+Shift+R to the page first, which is what the check saw; Safari keeps Cmd+L for its address bar. In the desktop app the keys are all the app's: its menu holds none of them (Minimize and Reload are there without Cmd+M and Cmd+R, and a test reads the menu to keep it so). Ctrl+K, Ctrl+Shift+K and Ctrl+R reached the page in the same headless Chromium; a browser that keeps Ctrl+R for reloading will reload instead of naming a marker, and the Key cell in the top bar does what Ctrl+Shift+K does. A browser that keeps Ctrl+K or Cmd+K for its own search will not hand it over.
- Undo was checked the same way: after 85 kinds of change a script pressed Ctrl+Z and Ctrl+Shift+Z and read the piece back, and further checks pressed the keys held down, from a list and a field, on a copied stroke, after a fader was dragged with the mouse, on a piece saved by the build before, and with the app inside another page's frame, with a mouse and with a finger. All of it in headless Chromium on Linux: not in Safari, not on an iPad with a keyboard, and not on the page that hosts the try-it build.
- F1 to F8 and F9 need Fn on a Mac laptop unless the function keys are set to be function keys.
- Shift+F was pressed in headless Chromium, which gives a script the whole screen as it gives it to a key. Not pressed in Safari, nor in the desktop app, whose View menu has the window's own full screen on Ctrl+Cmd+F.
