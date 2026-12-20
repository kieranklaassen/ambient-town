---
title: Pro UI in the app, clear to read and still painted - Plan
date: 2026-12-20
type: feat
artifact_contract: ce-unified-plan/v1
product_contract_source: ce-plan-bootstrap
execution: code
---

# Pro UI in the app, clear to read and still painted - Plan

## Goal Capsule

- **Objective:** A person who opens Ambient Town reads every word and figure of it at once, finds the few things they need without searching a wall of small cells, and still sees a painting: the strokes, the grain, the colours of the sounds, the pedals and the visuals are the picture, and everything else is a calm frame around it.
- **Means:** The chrome and controls take Pro UI (`@kieranklaassen/live-mix/pro-ui`): its sizes, type and colour meanings everywhere, and its elements for a slider, a knob and a fader (KTD1, KTD2). The rest keeps the app's own light-DOM buttons, drawn to the same measures (KTD3).
- **Authority hierarchy:** Kieran's words in this thread ("can you apply pro ui to ambien tlive? ... keep the drawing and fun parts but make the ui more pro", "make thigns super clear an clean to read yet ARTsy", "commit only no pusing to main"), then their own sketch of the view (`pro-ui/demo/index.html`, `<main id="ambient">`, in the live-mix repository), then `AGENTS.md`, then this plan.
- **Stop conditions:** Stop if a saved piece opens differently, if a control loses its agent tool, its key or MIDI mapping or its info entry with no way to give it back, or if the page no longer plays while it is drawn.
- **Execution profile:** One branch, `claude/project-thread-gl9vwe`. Commits on the branch only. No pull request and nothing on `main`: the live site follows `main`, and a merge waits for Kieran's word.

## Product Contract

### Summary

The top bar and the tools become two calm bars 40 px high with one large time beside Play. The browser is a list that reads like a catalogue. The bottom bar opens with a row of tabs and holds a mixer whose strips have large faders, a scale and names. Settings, export and every other panel, menu and picker share one set of rows. Type is Jost at 11 px and up, figures are of one width in the same letters, one solid accent says what is chosen, and each other colour has one meaning. The field, its strokes, the plates of effects and instruments, the visuals and the perform deck stay as they are.

The measures and the states of the look are in `docs/pro-ui.md`, which every unit builds to.

### Problem Frame

On the start page 68 % of the texts are under 11 px and 39 % under 10 px, 116 of them in a monospace face. The top bar holds about forty cells of 20 px. Four large tiles and a column of sentences take 232 px of the mixer. The paper grain lies over all of it, words included. The app reads as small and busy, while the field in the middle is beautiful. Kieran has since made Pro UI, with a sketch of this very view, and asks for it to be applied.

### Key Decisions

- **The drawing and the fun parts stay.** `session-settled: user-directed`. Chosen over replacing the field by `pro-timeline` or the plates by `pro-device`: "keep the drawing and fun parts". Governs R12, R13.
- **Super clear to read, yet artsy.** `session-settled: user-directed`. Chosen over the present dense 9 to 11 px type. Governs R1 to R6, R14 to R16.
- **Commit only, nothing on main.** `session-settled: user-directed`. Chosen over the repository's usual merge when done. Governs the Execution profile.

### Requirements

Clear to read

- R1. No text of the chrome is smaller than 11 px. Names, buttons and what is read are 13 px, labels and figures 12 px, hints and units 11 px. The plates of effects and instruments and the perform deck keep their own sizes.
- R2. Figures are in the letters of the words, all digits of one width. No monospace figure is left in the chrome.
- R3. Headings are written as sentences are, not in spaced capitals. The title of a panel is larger and lighter than what stands under it.
- R4. Text, muted text and the accent reach a contrast of 4.5 on every ground they stand on, in all nine schemes, and the edge of a control reaches 3.
- R5. One solid fill of the accent says what is chosen among several, or is the one main thing to press. A switch that is on has the accent's soft ground and its ink. A tab says it by a line of the accent under it. A cell whose panel is open is lifted. Nothing else is filled with the accent: a strip that can be heard is not. The line of a slider and the arc of a knob are in it, since they say how far a thing is turned up.
- R6. One colour has one meaning everywhere: yellow is solo, orange is mute, red is record or something that destroys. The fills of the three are the page's own in all nine schemes, so each is told from the others and from the accent. Automation on the field keeps the scheme's own colour. A sound's own colour is the sound's.

Fewer things at once

- R7. The top bar and the tool row are one row 40 px high at every width. What does not fit is behind one press on More at the row's end, in rank. In the top bar Play, Stop, Loop, Record, the time, Agent and Export never go. In the tool row the tools, the name of what is in hand with its Size and Level, Delete, and Keep all with Drop all never go. What the bar has to say (a sound that failed, Audio with its Retry) is never behind More: it hangs under the bar's right end.
- R8. The time stands once, large, beside Play, with the loop's length after it.
- R9. The four tiles of the bottom bar become tabs in one row: Mix, the sound, Keys, Mic, each with its level as a small upright bar in the channel's colour. The Master and the plug-ins have a tab of their own while they are open. The sentences of the Mix's side column go, since the info view says the same. The counts, Clear while something is soloed, and Reset stay in the tabs' row, and in a chain the list of the channels.
- R10. A row of the browser shows its glyph, its name and its length at rest, and a dot in the sound's colour while it is in the piece. Its play cell, its star while it is not starred and its other cells show under the pointer or the keyboard's place, and always under a finger.

Pro in the hand

- R11. A slider, a knob and a fader of the frame work as Pro UI's do: a drag with Shift for fine, a double click for the usual value, typing the number, arrows. A field with a number and a list to choose from keep how they work and take the look. One gesture is still one step of undo.

What stays

- R12. The field, strokes, handles, pencil, sketches, markers, depth, clips, passes, the visuals' pictures, the plates in both looks, chord cards, the hand and the perform deck keep what they do and how they are drawn. The words on the field grow to R1's sizes.
- R13. Everything still has its agent tool, its key, its key and MIDI mapping, its info entry and its test id. A saved piece opens as it did. Settings kept in a browser are still read.

Artsy

- R14. The paper grain and the light of the depth lie on the field alone. The bars and panes around it are flat, one tone, parted by space and single hairlines, with no bevels.
- R15. A sound's colour goes with it: its dot in the list, its stroke, its tab, the top of its strip and the picture of its wave in the preview are in it. The preview's wave is drawn as a stroke is, a round pill with the sound in it.
- R16. The wordmark stands beside a small painted stroke. In Settings each colour scheme is a small picture: strokes in that scheme's own colours on its own ground, with its name under it.

### Acceptance Examples

- AE1. In a window of 1440 by 900 with a stroke selected, the top bar and the tool row are one row each, no word is cut in the middle, and More at the end of each opens what did not fit.
- AE2. A drag on Depth from 100 to 40 and back up to 60 is one step: Undo gives 100.
- AE3. With the bottom bar on Mix, a press on S makes it yellow, a press on M makes it orange and dims the strip, and no strip is filled with the accent but the chosen one's name.
- AE4. In each of the nine schemes the words of the bars, the list and Settings reach R4's contrast.
- AE5. The keys of the tools, Space, the arrows on a selected stroke and undo work right after a press with the mouse on any control of the bars, and while a name or a number is typed they do not reach the piece.

### Scope Boundaries

- The landing page, sign in, the radio and the public pages are not touched.
- No change in the live-mix repository: `pro-ui/` there is a copy, and the kit's own sheet is not changed. What the app needs of the kit it overrides here.
- No light-weight choice of size per person (`--pro-scale`): the page is laid on 20 px cells. Worth its own work later.
- The perform deck keeps its look until Kieran says it goes with the rest.
- No deploy, no Mac build.

## Planning Contract

### Key Technical Decisions

- KTD1. **The pin moves to live-mix `88aa87a9`.** The present pin (`1c26b8ef`) has no Pro UI. Nothing in the kit's React parts changed between the two; the engine's headless side, some devices' code and one device's data did. The move is a change of its own commit, so it can be taken back alone, and renders kept in a browser are thrown away by it as with every pin (`vite.live-mix-ref.ts`). It is held for the owner's rehearsal before it reaches the live site.
- KTD2. **Pro UI's elements carry three controls, through small React wrappers in `app/frontend/pro/`: the slider, the knob and the fader.** Depth and the Vibe's amount in the tools, the preview's volume, a strip's pan and its fader. The wrappers own what is easy to get wrong: `controlled` so that React owns the value, one gesture as one undo step, the keyboard given back to the page when the pointer lets go, test id, info entry and mapping on the host. Only the part `numbers` is loaded, with the live page alone. A field with a number, a list, the search, the time and the meters stay the page's and the kit's own and take the look: they carry more of the page (hints, keys, the engine's frames) than an element would give back, and each element costs weight. `docs/pro-ui.md` says which and why.
- KTD3. **Buttons, tabs, segments and rows stay in the light DOM and are drawn to Pro UI's measures from the same tokens.** `pro-tabs`, `pro-segment`, `pro-list`, `pro-strip`, `pro-transport` and `pro-bar` hide their parts in a shadow root, where one control's test id, info entry and mapping cannot reach (notes in the Appendix); `pro-bar` also takes the arrows after a mouse press (AE5). A button has nothing to gain from an element. So both kinds must be the same to the eye: height 24, radius 3, edge, fill, type.
- KTD4. **The tokens have one source.** `--pro-*` are worked out from the scheme's `--lm-*` on the shell, with the shares measured for R4 in all nine schemes. The app's own classes read `--pro-*`. No scheme is written down twice, and a test computes the contrasts from the kit's sheet.
- KTD5. **The 20 px cell stays, and a bar is two of them.** `HEADER_ROWS` is 2, the tool row, the browser's tabs and the bottom bar's tabs are 40 px, the status bar one cell. On a small screen (narrow or short) the menu bar stays one 20 px cell high as now, except under a finger where today's sizes hold. The browser's default width goes from 12 to 14 cells, for type of 13 px. The bottom bar's tabs stand over its view on every screen, and the bar is those two rows taller than the view: a view keeps its rows. By itself the bar is at most two fifths of the window, so it is eighteen rows at 900 px as before, and twenty from 1000 px. The field's least goes from six rows to seven, since its tools take two.
- KTD6. **More is a fold of the row itself (`pro/bar-row.tsx`).** Each cell that may go carries a rank. The row measures what fits, writes the ranks that have to go on itself, and a sheet hides them. More lets the same cells down on a second line over what is under the bar. Each control is drawn once. Rejected: a second copy of the controls in a menu, which doubles test ids and mappings.
- KTD7. **New rules live in `app/frontend/pro/look/`, one sheet for each surface, loaded with the live page after `application.css`.** A rule they take the place of is deleted from `application.css`, not left beside it, except where the perform deck, the hand, a plate or the field still reads it. A surface's unit deletes only rules whose every selector is its own; the shared ones are U8's. Several tests read that file as text from a mark to its end, so nothing is appended to it.
- KTD8. **What asks "is this a control?" learns the elements once.** `isTypingTarget`, `takesArrowKeys` and `sliderOf` (`keymap.ts`), `PRESSED` (`map-targets.ts`), the `closest('button')` guards, `undescribedControls` (`test/info-coverage.ts`) and the drag for numbers read the composed path or know the tags. Without this the failures are silent: Ctrl+Z in a field would undo the piece, a control could no longer be mapped, and a missing info entry would pass.
- KTD9. **A strip is re-laid, not replaced.** Top to bottom as in the sketch: the sound's colour, its glyph with its number (F1 to F8 use it), pan, fader with its scale and meter, the level, M and S, EQ and Comp with the way into the chain as a third cell, and the name across the foot, 13 px and nothing beside it. M is filled when the sound is off, so its label and state say Mute where today a numbered switch says On. A muted strip dims its colour, its fader and its meter.

### High-Level Technical Design

```mermaid
flowchart TB
  kit["kit scheme: --lm-* (nine)"] --> map["pro/tokens.css: --pro-* on the shell"]
  map --> elements["pro-* elements, through app/frontend/pro wrappers"]
  map --> look["pro/look/*.css: buttons, tabs, segments, rows"]
  elements --> surfaces["top bar, tools, browser, mixer, chains, panels, menus"]
  look --> surfaces
  field["the field: strokes, grain, depth light"] -. "own drawing, stays" .- surfaces
```

The look in two tables, its measures and its states, is `docs/pro-ui.md`. It is the contract between the units.

### Assumptions

- The sketch in Pro UI's demo is what Kieran has in mind for this view, as it is titled after the app.
- Jost stays the app's face: it was chosen for the app, and Pro UI takes the app's font by a token.
- Moving the mapping cells and the CPU figure from the top bar to the status bar is welcome, since the top bar must lose cells to be one row.

### Sequencing

U1 first, alone. U2 to U7 after it, side by side, each in a worktree of its own with its own sheet, merged one after another. U8 last.

Who owns what, so two units do not write one file: U1 has `workstation-layout.ts`, `use-workstation-panes.ts` and the fold. U2 has `index.tsx`. U6 has `header-panel.tsx`, `session-controls.tsx` and `time-controls.tsx`, and draws the top bar's cells of those files to U2's sheet. U3 has the Follow and Zoom cells in `transport.tsx`. U5 has the Add place in `effect-picker.tsx`, U7 the rest of it. U4 has `browser-list.tsx`. U7 has the notes (`*-note.tsx`). U8 has `coverage.ts`, `station-routes.ts` and `docs/agent-native.md`: the others say in their report which rows change.

### Risks & Dependencies

| Risk | Answer |
| --- | --- |
| Thousands of component tests query by test id, text and role | Test ids and texts stay; a helper reads and drives a host as a hand would; an assertion changes only where the behaviour is meant to |
| Meters and the time cost a frame | Meters are fed as now, outside React; the time keeps one contained text node; measured before and after while a piece plays |
| Seven surfaces built at once drift apart | The table above, one base sheet from U1, and one eye over all of it in U8 |
| The desktop tests drive a real page by test id | They are read and changed with the surface; what could not run here is said |

## Implementation Units

| Unit | Title | Files | Depends on |
| --- | --- | --- | --- |
| U1 | The base | `package.json`, `app/frontend/pro/`, `keymap.ts`, `map-targets.ts`, `test/setup.ts`, `application.css` | none |
| U2 | Shell, top bar and status bar | `workstation-layout.ts`, `transport.tsx`, `session-controls.tsx`, `status-bar.tsx`, `index.tsx` | U1 |
| U3 | Tools, rulers and the words on the field | `paint-toolbar.tsx`, `length-field.tsx`, `seed-control.tsx`, `timeline.tsx` | U1 |
| U4 | Browser and info | `sample-browser.tsx`, `patch-browser.tsx`, `visual-browser.tsx`, `browser-list.tsx`, `info-pane.tsx` | U1 |
| U5 | Bottom bar's tabs and the mixer | `bar-places.tsx`, `mixer.tsx`, `master-controls.tsx`, `device-strip.tsx` | U1 |
| U6 | Panels | `settings-menu.tsx`, `export-panel.tsx`, `session-controls.tsx`, `publish/`, `header-panel.tsx` | U1 |
| U7 | Menus, pickers, Find, the agent, notes | `context-menu.tsx`, `picker.tsx`, `command-palette.tsx`, `agent-window.tsx` | U1 |
| U8 | One eye over all, small screens, docs | all sheets, `docs/pro-ui.md`, `docs/images/` | U2 to U7 |

### U1. The base

- **Goal:** The pin, the elements, the tokens, the type and the shared classes: the page already reads as Pro UI before any surface is re-laid.
- **Requirements:** R1 to R6, R13, R14.
- **Files:** `package.json`, `package-lock.json`; new `app/frontend/pro/` (`index.ts`, `elements.ts`, one file for each wrapper, `tokens.css`, `look/base.css`); `app/frontend/pages/live/index.tsx` (the shell's attributes); `keymap.ts`, `map-targets.ts`, `knob-lfo-menu.tsx`, `number-drag.ts`; `app/frontend/test/setup.ts`, `test/info-coverage.ts`, new `test/pro-hand.ts`, `test/pro-tokens.test.ts`, `test/pro-controls.test.tsx`; `app/frontend/entrypoints/application.css`; new `docs/pro-ui.md`.
- **Approach:** The tokens from the notes' measured map. The shell gets `data-pro-scheme` from the scheme's lightness, `data-pro-keys="shown"` and `data-pro-size="mouse"` with the app's own finger sizes kept. The kit's `--lm-font-size`, `--lm-label-size` and mono tokens are raised on the shell and given back inside `.lm-plate` and the perform deck. Shared classes (`al-cell`, `al-cell--on`, `al-tab`, `al-field`, `al-heading`, `al-list`, the kit's `lm-button`, `BarGroup`, `Dropdown`) are redrawn from `--pro-*`; the gap gradients and bevels of the bars are deleted. The grain moves under the panes and over the field alone. `tips(false)`: the app's info view and titles say what a control is.
- **Test Scenarios:** contrast of text, muted, accent, danger, solo, mute and edge on ground, panel, raised and sunken in all nine schemes; no `font-size` under 11 px in the sheets of `pro/look`; a slider's drag tells begin, changes and end once each; the keyboard is back with the page after a drag; a wrapper with no info entry fails `undescribedControls`; a control's host can be picked for a key mapping; the wrappers draw with no value lost when React keeps the old one.
- **Verification:** the type check, the new tests and the tests of the touched files pass, and the start page in graphite and paper shows the type and flat bars.

### U2. Shell, top bar and status bar

- **Goal:** One calm row at the top, with the large time, and a status bar that takes what is seldom pressed.
- **Requirements:** R7, R8, R13, R16; AE1, AE5.
- **Files:** `workstation-layout.ts`, `use-workstation-panes.ts`, `header-panel.tsx`, `shell-cells.tsx`, `transport.tsx`, `session-controls.tsx` (its cells), `key-control.tsx`, `time-controls.tsx`, `history-controls.tsx`, `performance-meter.tsx`, `midi-map-cell.tsx`, `status-bar.tsx`, `hinted-status-bar.tsx`, `index.tsx`, `app/frontend/agent/coverage.ts`, `app/frontend/pro/look/top.css`; their tests, `docs/agent-native.md` (generated part), `docs/link.md`, `docs/bpm-mode.md`.
- **Approach:** Left to right: the browser's cell, the painted mark and the wordmark, File (New, Open and Save beside it where the page has a server and the room), the session's name and Saved; Play, Stop, Loop and Record joined, with Record a ring until it records, and Keep with its source; the time; the key's three lists joined; the meter; Agent, quiet; Station where there is more than one; Sign in where nobody is; Export, filled. Into More first to last: markers, Long listen, Pass, Link, tuning, the words on Loop and Record, Keep's source, the meter, Station, Sign in, the key's lists. What the bar says of a failure hangs under its right end as one line. Computer keys, Key map, MIDI map and CPU move to the status bar, and stay in the top bar where there is none. `ROOM_TAKES` and `useTransportRoom` go: the fold does their work.
- **Test Scenarios:** the ranks go in order and come back in order; what went opens from More, and a press elsewhere or Escape shuts it; what never goes is there at 1000 px; a failure is said at every width; the mapped keys still find the header's buttons in focus mode; the time is written with one text node per frame.
- **Verification:** at 1280, 1440, 1600 and 1920 px the header measures 40 px and nothing in its row is cut; the desktop tests' ids are all still there.

### U3. Tools, rulers and the words on the field

- **Goal:** Tools a hand finds without reading, the settings of what is in hand beside them, and strokes whose names are read at arm's length.
- **Requirements:** R1, R2, R5, R7, R11, R12; AE1, AE2, AE5.
- **Files:** `paint-toolbar.tsx`, `length-field.tsx`, `seed-control.tsx`, `depth-ruler.tsx`, `marker-lane.tsx`, `timeline.tsx` (tool row, ruler, stroke labels only), `realign-field.tsx`, `stroke-handles.tsx`, `sketch-stroke.tsx`, `visual-lane.tsx` (heights that must match), `app/frontend/pro/look/tools.css`; their tests.
- **Approach:** The tools joined, each with its word and, where there is room, its key in muted type. The piece's settings as in the sketch: Length and Seed as fields, Depth and the Vibe's amount as sliders, Age as a segment, the Vibe and Repeats as lists. Into More first to last with a stroke in hand: the tools' key letters, zoom, Clear auto, Clean, Chords, Reverse, Follow, Duplicate, Mute, the fades. With nothing in hand: the letters, zoom, Double and New seed, Repeats, Seed, Age, Follow. A stroke's: its colour, glyph and name, Size as a segment, fades and level as fields, then what is done to it as quiet buttons, Delete at the row's end, apart. Ruler and depth figures 11 px in the words' letters, stroke names 12 px on a round chip.
- **Test Scenarios:** each state of the row (no stroke, a stroke, several, each tool, Piece held open) shows the same controls as before; one drag on Depth is one undo step; a held tool for the pencil still works; the names on short strokes give way as they did.
- **Verification:** one 40 px row at a field of 1000, 1160 and 1320 px, with More where needed.

### U4. Browser and info

- **Goal:** A catalogue: five words at the top, one place to search, and a list that is mostly names.
- **Requirements:** R1, R3, R5, R10, R11, R13, R15.
- **Files:** `sample-browser.tsx`, `factory-browser.tsx`, `patch-browser.tsx`, `effect-browser.tsx`, `visual-browser.tsx` and its parts, `browser-list.tsx`, `staged-rows.tsx`, `sound-rows.tsx`, `sound-pack-bar.tsx`, `make-row.tsx`, `preview-scrub.tsx`, `preview-volume-fader.tsx`, `your-instruments.tsx`, `drawer-foot.ts`, `info-pane.tsx`, `workstation-layout.ts` (default width, low and folded heads), `app/frontend/pro/look/browser.css`; their tests.
- **Approach:** Tabs of 40 px in 13 px type with the line of the accent. Under them search with Play on click as one small toggle in its row; where from, with Make a new sound as a plus at its end; the pack and the scopes in one row; the kinds as round chips in the kind's colour on one line, the rest behind More, and on two lines in a pane of 53 rows and up. Rows of one shared height of 24 px. The glyph in the kind's colour, a dot in the sound's own colour while it is in the piece. The chosen row filled with the accent, its glyph and dots in the ink of the fill. What R10 hides is hidden by a rule under `.al-browser`, so a picker that uses the same rows keeps its play cells. The info view grows up to 16 rows where its text needs more than ten, and does not scroll. The preview's wave as a painted pill in the sound's colour. The info view with a title of 13 px in weight 500 and text of 13 px.
- **Test Scenarios:** rows still drag to the field and take the keyboard as before; a hidden play cell is reached by the keyboard's place and by a finger; the folded head and the drawer keep their rules; the visuals' tab keeps its row still when the Follow dot comes.
- **Verification:** at 1000 px high the list shows no fewer than 16 names with the info view open and 22 with it shut, and all five tabs and the drawer on a phone are looked at.

### U5. Bottom bar's tabs and the mixer

- **Goal:** Tabs in place of the tiles, and strips one reads like a desk.
- **Requirements:** R5, R6, R9, R11, R13, R15; AE3.
- **Files:** `bar-places.tsx`, `device-strip.tsx`, `mixer.tsx`, `master-controls.tsx`, `channel-panels.tsx`, `peak-holds.tsx`, `strip-tool-cells.tsx`, `randomize.tsx`, `randomize-way.tsx`, `chords-panel.tsx`, `notes-block.tsx`, `play-tools-bar.tsx`, `signal-flow.tsx`, `randomize-block.tsx`, `midi-controls.tsx`, `keyboard.tsx`, `live-input-controls.tsx`, `second-input-controls.tsx`, `record-panel.tsx` and its parts, `instrument-rack.tsx` (its frame only), `workstation-layout.ts` (the bar's rows), `app/frontend/pro/look/bar.css`; their tests, `app/frontend/agent/coverage.ts`.
- **Approach:** KTD9 for the strips, with Pro UI's knob and fader in them and the kit's meter, fed as today outside React. The tabs' row holds the four places with their level as a small upright bar after the name, the list of the channels in a chain, the counts, Clear while something is soloed, Reset, the plug-ins' door and the fold. `DeviceStrip` is handed the view's rows (`layout.deviceRows - layout.barTabsRows`), so plates stand upright as now. The blocks of a chain (Randomize, Play, Chords, Notes, Live input) are redrawn as frames with a title and rows of the table; their plates and pictures stay. Add effect and Add chain keep their dashed edge, in 13 px.
- **Test Scenarios:** M and S as in AE3, F1 to F8, drag of a name onto another, double click into the chain, fader with Keys' stop, arrows in steps of 0.1 dB, meters and peak holds while it plays, folded and narrow bars, the container steps of a strip in a low bar.
- **Verification:** at 1600 by 1000 with eight sounds, the Keys, the Mic and the Master the mixer shows nine strips or more, each with its fader's scale and its name whole or cut with dots.

### U6. Panels

- **Goal:** Settings, Export, File, Save, Share, Publish and the rest are pages of one book.
- **Requirements:** R1, R3, R5, R11, R13, R16.
- **Files:** `header-panel.tsx`, `session-panel-parts.tsx`, new `panel-parts.tsx`, `settings-menu.tsx`, `audio-settings.tsx`, `time-controls.tsx` (its settings), `export-panel.tsx`, `session-controls.tsx` (its panels), `share-panel.tsx`, `publish/`, `soundcloud/`, `kept-exports/`, `scheme-switch.tsx`, `invitation-rows.tsx`, `account-*-field.tsx`, `every-sign-in.tsx`, `plugins-panel.tsx`, `push-panel.tsx`, `map-panel.tsx`, `clean-window.tsx`, `pull-window.tsx`, `loop-offer-window.tsx`, `instrument-editor.tsx`, `open-window.tsx`, `station-cell.tsx`, `saved-by-other-panel.tsx`, `shared-rows.tsx`, `plate-look.tsx`, `upload-destination.tsx`, `app/frontend/pro/look/panels.css`; their tests.
- **Approach:** First the parts with today's looks (`PanelHeading`, `PanelRow`, `PanelChoice`, `PanelSwitch`, `PanelAction`, `PanelStatus`), then their new look, so most rows change in one place. Settings is wider, with its places at the left and a title over each. The scheme switch draws R16's pictures. Export's main answer is the one filled button.
- **Test Scenarios:** the arrow walk over Settings' rows and Escape; a held Return does not run through a panel; the choices still say which is on to a screen reader; each scheme's picture has its name and its info entry.
- **Verification:** every panel opened at 1600 and at 1024 px stays inside the window and scrolls inside itself.

### U7. Menus, pickers, Find, the agent, notes

- **Goal:** What opens over the page has the same rows, and is read at a glance.
- **Requirements:** R1 to R3, R5, R13.
- **Files:** `context-menu.tsx`, `stroke-menu.tsx`, `knob-lfo-menu.tsx`, `picker.tsx`, `effect-picker.tsx`, `instrument-picker.tsx`, `chain-picker.tsx`, `sound-pick.tsx`, `effect-presets.tsx`, `effect-preset-save.tsx`, `station-offer.tsx`, `command-palette.tsx`, `agent-window.tsx`, `agent-line.tsx`, `shortcut-overlay.tsx`, the `*-note.tsx` files, `app/frontend/pro/look/over.css`; their tests.
- **Approach:** Menu rows of 24 px in 13 px, keys at the right in muted 12 px, groups parted by space. The pickers' lists as the browser's. Find larger: a field of 40 px and rows of 28 px. The agent's words at 13 px with a line of 20 px and room around them, what it did as quiet rows.
- **Test Scenarios:** the opening finger's lift does not press a menu row; arrows, letters and Escape in menus and pickers as before; Find's rows for places still open; a menu is never taller than the window.
- **Verification:** each opened in graphite and paper and looked at.

### U8. One eye over all, small screens, docs

- **Goal:** One look, in nine schemes, on a phone, on its side, in focus mode and beside the perform deck, and written down.
- **Requirements:** all; AE1 to AE5.
- **Files:** the sheets of `pro/look`, `docs/pro-ui.md`, `docs/small-screens.md`, `docs/agent-native.md`, `docs/images/instrument.jpg`, `README.md` where a sentence no longer holds.
- **Approach:** Pictures of every state before and after, side by side, each looked at with the table and the sketch in hand. What is off is mended in the sheet that owns it.
- **Test Scenarios:** the scan of rendered texts (none of the chrome under 11 px, none monospace, none cut without dots) over every state at three widths; the whole suite.
- **Verification:** the Verification Contract.

## Verification Contract

- `npm run check` (types), then `npm test` whole, by its exit code.
- `npm run standalone` builds, and the built page opens with no error in the console.
- `bin/rubocop` and `bin/rails test` only where a Ruby file changed.
- `desktop/test/*.test.mjs`: the plain Node files, and the launch file where Electron's binary can be fetched; what was skipped is said.
- A browser run over every state (start, a piece, each tool, each tab of the browser and the bar, every panel and menu) at 1280, 1440, 1600 px and on a phone, with the scan of U8.
- The time a frame takes while a piece of eight strokes plays, before and after: no more than a tenth longer.
- The page's weight before and after, written in `docs/pro-ui.md`.

## Definition of Done

- R1 to R16 hold in the browser run, or a doc and the report name the place where one does not and why.
- Every check of the Verification Contract passed, or its failure is on `main` too and is named.
- Rules, classes and components nothing uses any more are gone from the diff and from `application.css`.
- `docs/pro-ui.md` says what the look is, which controls are elements and which are not and why, what was checked and what was not (Safari, a real Mac window, a finger).
- The work is committed on the branch, nothing is on `main`, and before and after pictures are shown.

## Appendix

What was measured before planning, on 20 December 2026, in headless Chromium and in jsdom:

- With 40 px bars and every cell kept, the top bar needs 1773 px and the piece's settings 1556 px. The top bar wraps under 1448 px today.
- Pro UI imports in jsdom only with stand-ins for `adoptedStyleSheets`, `ElementInternals`, the observers and popovers.
- React sets properties and not attributes on the elements; Pro UI looks for the attribute in four places (words beside icons in a bar, group names, `kind="cell"`, a small time).
- `pro-transport`, `pro-tabs`, `pro-segment`, `pro-strip` and `pro-list` each keep several of the app's controls in one shadow root. `pro-list` also has no wrapped rows or sticky heads when it draws only what is in view.
- `pro-bar` takes left, right and Home after a mouse press. Written text inside it costs about 600 ms over 240 frames where the app's own ticking figure costs 22.
- Jost has figures of one width. It lacks ∞, ♭, ♯, arrows and ⌘ ⌥ ⇧, which come from the system's face as they do today.
- Pack records used, from the Every team's pack `kieran-pro-ui`: controls of the library before drawing one by hand, sizes once at the root held by a test, figures in the words' letters, one large time beside Play, words beside the main tools with their keys, one solid fill, one meaning for each colour (pack: kieran-pro-ui).
