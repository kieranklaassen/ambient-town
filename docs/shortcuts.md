# Keyboard shortcuts

The keys are Ableton Live's wherever Live has a key for something the app does. The map is one file, `app/frontend/pages/live/keymap.ts`: the key handler, the shortcut sheet (**Mod+/**), the info view and the keys the buttons' titles name all read from it. `shortcutLabel(action)` gives an action's keys as the platform prints them.

**Mod** is Cmd on a Mac and Ctrl elsewhere.

## Live's keys

| Key | In Live | Here |
|---|---|---|
| Space | Play from the start marker, stop | Play from where the playhead was put; stop and return to it |
| Shift+Space | Continue from the stop point | Continue, or pause where it is |
| Home (Fn+← on a Mac laptop) | Insert marker to the beginning | Playhead to the start |
| F9 | Record | Record the live input onto the field, and stop |
| Mod+Shift+C | Capture MIDI | Keep what was just played: every section drawn on the field becomes a stroke (`docs/keep.md`) |
| Mod+L | Loop selection | Loop on and off. The brace along the top of the ruler is the loop: lit while it is on, as long as the piece, and its end drags |
| ← → | Nudge the selection by the grid; with nothing selected, move the insert marker | Nudge the selected stroke or marker a beat; with none selected, the playhead |
| 0 | Activate or deactivate the selection | Mute or unmute the selected stroke |
| R | Reverse the selected audio clip | Play the selected stroke backwards, or forwards again |
| Mod+D | Duplicate | Duplicate the selected stroke. With no stroke selected, the whole loop, as Mod+Shift+D does |
| Mod+Shift+D | Duplicate Time | Duplicate the loop: the piece is twice as long, with everything painted again in the second half |
| Delete | Delete | Remove the selected stroke or marker |
| Mod+R | Rename | Name the selected marker, typed where it stands |
| Mod+Z, Mod+Shift+Z, Ctrl+Y | Undo, redo | The same |
| Mod+N | New Live Set | A new session, after asking. A browser tab keeps this key for a new window: use New in the top bar there |
| Mod+O | Open Live Set | The list of sessions saved to your account |
| Mod+S | Save the Set | Save the session to your account when signed in; the browser keeps it by itself either way |
| Mod+Shift+R | Export audio | Open the export panel; with it open, export |
| B | Draw Mode on and off | The paint tool, or back to select |
| A | Automation Mode on and off | The automate tool, or back to select |
| Mod+Shift+F (Alt+Shift+F too) | Follow | Follow |
| + and - | Zoom in and out | Zoom the timeline in and out |
| W | Fit the whole song in the window | Show the whole loop |
| Mod+Alt+M | Show and hide the mixer | The mixer in the bottom bar, or the chain again |
| Mod+Alt+B | Show and hide the browser | The same: the browser pane at the left of the field, or on a narrow screen the drawer over it |
| Mod+Alt+L | Show and hide the detail view | Fold the bottom bar down to one row, or open it again |
| Mod+F | Search in the browser | The cursor goes to the browser's filter |
| Mod+, | Preferences | The settings |
| ? | Show and hide the Info View | The same: the info view in the bottom left corner, which says what the control under the pointer does |
| F1 to F8 | Track activators of tracks 1 to 8 | Mute or unmute strips 1 to 8 of the mixer, in the order it draws them: each painted sound, then the keys, then the mic |
| S | Solo the selected tracks | Solo the selected sound |
| Mod+M | MIDI Map Mode | MIDI Map mode: click a control or a marker, then move a knob or fader or hit a pad |
| Mod+K | Key Map Mode | Key Map mode: click a control or a marker, then press the key it should have |
| M | Computer MIDI Keyboard on and off | The same |
| A S D F G H J K L, W E T Y U O P | Notes, while the computer keyboard is on | The same: A is C3 |
| Z and X | Octave down and up, while the computer keyboard is on | The same |
| Alt+drag (Cmd+drag on a Mac) | Drag without snapping | The same; Alt works on a Mac too |
| Esc | Close a dialog | Close the sheet or the settings, leave a map mode, or leave a field |

## The computer keyboard, and the letters

As in Live, the letters do one of two jobs, and **M** switches between them:

- **On** (the Computer keys cell in the Keys chain is lit): the home row and the row above play the instrument, and Z and X shift the octave.
- **Off**: those letters are shortcuts. That is where **A** (automate), **S** (solo) and **W** (whole loop) are, since each of them is a note while the keyboard is on.

**B**, **M** and **R** are no note keys, so they work either way. The switch is on when the app is first opened, because the keys have played the instrument since the app began; it is kept in the browser like the colour scheme. (Live opens with it off.)

## The app's own keys

Live has no key for these, and leaves the keys free:

| Key | What it does |
|---|---|
| 1 2 3 4 | Select, paint, erase, automate |
| ` (the key left of 1) | Keep what was just played, on one key |
| [ and ] | Move the chord that plays one step round the ring |
| Shift+1 to Shift+7 | Swap the chord that plays for chord 1 to 7 of the key |
| Mod+/ | The shortcut sheet |
| Shift+M | Set a marker where the playhead is, or remove the one it stands on. (Live has a Set button for its locators and no key.) |
| , and . | The playhead to the marker before it, and to the next one. (In Live these two are only reached by mapping them.) |

## Keys you map yourself

In Key Map mode (**Mod+K**, or **Key** in the top bar) any button, marker, or mixer or device knob can be given a key, as in Live: click the control, press the key. From then on that key does that and nothing else. It is no longer its shortcut and no longer a note, whether the computer keyboard is on or off, until the mapping is removed. **1–9 to markers** in the Key Map list gives the digits to markers 1 to 9 in one go, which takes 1 to 4 from the tools.

Only bare keys are mapped. A press with Shift, Ctrl, Alt or Cmd held is always a shortcut, and Esc, Enter, Tab and Delete stay the app's. See `docs/markers-and-mapping.md`.

## What changed from the app's earlier keys

| What | Was | Now |
|---|---|---|
| Loop | L | Mod+L. L is a note, as in Live. |
| Record | R | F9 |
| Reverse | 9 | R |
| Playhead to the start | Home or . | Home. The full stop is the next marker now. |
| The shortcut sheet | ? | Mod+/. ? shows and hides the info view, as in Live. |

## Live keys with nothing behind them yet

The app has no clipboard, no multiple selection and no split, so Mod+C, Mod+X, Mod+V, Mod+A and Mod+E do nothing. Mod+R names a marker and nothing else: strokes have no names. With the computer keyboard off, Z and X are free: Live zooms to the selection and back on them, which the app does not do. C and V (velocity) are free too: the computer keys play at one level.

## What has not been checked

- The list of Live's keys was written from memory of Live 12's shortcut list; the manual could not be reached from where this was built.
- Every key was pressed on the built app in headless Chromium on Linux (76 checks, by a script kept with the project's files rather than in the repository), where Mod is Ctrl. Nothing was pressed on a Mac.
- A browser keeps some keys for itself. Chromium hands Ctrl+L, Ctrl+M, Ctrl+, and Ctrl+Shift+R to the page first, which is what the check saw; Safari keeps Cmd+L for its address bar. In the desktop app the keys are all the app's: its menu holds none of them (Minimize and Reload are there without Cmd+M and Cmd+R, and a test reads the menu to keep it so). Ctrl+K and Ctrl+R reached the page in the same headless Chromium; a browser that keeps Ctrl+R for reloading will reload instead of naming a marker, and the Key cell in the top bar does what Ctrl+K does.
- F1 to F8 and F9 need Fn on a Mac laptop unless the function keys are set to be function keys.
