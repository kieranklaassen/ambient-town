# Markers, Key Map and MIDI Map

Three things the app has: markers on the
timeline, a Key Map mode that gives a key of the
computer keyboard to any control, and a MIDI Map mode that gives a knob,
fader or pad of a controller to any control. The markers are among the things
that can be mapped, so the digits 1 to 9, or eight pads, can each send the
playhead to a place.

## Markers

A marker is a place on the timeline to send the playhead to. Markers stand in
a lane of their own between the ruler and the field (`marker-lane.tsx`), each
a small flag with its number or its name, and a faint line down the field. A
name with no room before the next marker gives way to the number.

| To | Do |
|---|---|
| Set one where the playhead is | The flag with a plus at the left end of the lane, or **Shift+M**. While it plays the marker lands on the nearest step of the snap, since a press never lands on the moment that was meant; stopped, it lands exactly where the playhead stands |
| Set one anywhere | Double-click the open lane |
| Go to one | Click it. Playing, the timeline carries on from there at once |
| Play from one | Double-click it |
| Go to the one before the playhead, or the next | The two cells left of the playhead readout, or **,** and **.** Before the first marker, "previous" goes to the start; after the last, "next" stays put. While it plays, "previous" within three quarters of a second of a marker goes to the one before it, as the back button of a tape deck does |
| Move one | Drag it; it snaps as a stroke does (Alt, or Cmd on a Mac, lets go of the snap), or the left and right arrows with it selected |
| Name one | **Mod+R** with it selected; Enter keeps the name, Esc leaves it. Up to 24 characters |
| Remove one | **Delete** with it selected, or that flag (which then has a minus) while the stopped playhead stands on it |

**Markers are numbered by where they stand**, from the left from 1, not by
when they were set. Marker 3 is the third from the start. Set one before it
and it becomes marker 4; the key or pad mapped to "marker 3" then goes to the
new third one. That is what keeps 1 to 9 in order along the timeline however
the markers were put there.

Markers are part of the arrangement (`meta.markers` in the score document,
`{ list: [{ id, sec, name? }] }`; `markers.ts` is the pure model,
`Arrangement.setMarkers` the edit). So they are saved with the piece in the
browser and in a saved session, every change is an undo step, and a drag is
one step. A timeline holds up to 64.

A marker and a stroke are not selected at once: picking either lets go of
the other.

## Key Map and MIDI Map

Both are modes of the whole page.

1. Turn the mode on: **Key Map** or **MIDI Map** in the status bar (in a
   narrow window of a piece read by BPM, behind More of the top bar),
   **Mod+Shift+K** or **Mod+M**. Every control that can be mapped gets a dot at its corner, one that is
   mapped has an edge and its key, and the browser pane shows the list of mappings.
   With no controller connected the MIDI Map panel says so, why, and has the one
   button that mends it: **Connect MIDI**, or **Listen to all** where another
   input is the one listened to.
2. Click a control (or its row in the list). It is picked: the click does not
   work it. Shift and a click works a control as usual, to switch a tab or
   open a view without leaving the mode. On a touch screen a tap picks as a
   click does, and a drag that starts on a control still scrolls its pane.
3. Key Map: press the key it should have. MIDI Map: move the knob or fader,
   or hit the pad.
4. **Esc**, the same key again, or **Done** leaves the mode.

With a control picked, **Delete** takes its mapping away; the **×** on a row
does the same and **Clear all** empties the map. A control has one key and
one controller; one key or one controller may be given to several controls.

Out of the mode, a mapped key does what it was given and nothing else: it is
no longer a shortcut and no longer a note of the computer keyboard. A mapped
pad or note does not reach the instrument either (as before). Text typed in a
field is never taken, and mapped keys wait while a sheet or dialog is open.
Only bare keys can be mapped: with Shift, Ctrl, Alt or Cmd held a press is
always a shortcut. Esc, Enter, Tab, Delete and Backspace are never mapped.

### What can be mapped

| On the page | Is, to the surface | A knob or fader | A key or a pad |
|---|---|---|---|
| A marker in the lane; rows Marker 1 to 9 of the list | action `marker.jump.<n>` | a move past the middle jumps | jumps to marker n, counted from the left |
| Set, Previous marker, Next marker | actions `marker.set`, `marker.previous`, `marker.next` | the same | does what the cell does |
| Any button with a test id: play, stop, loop, record, tools, tabs, chord cells, Follow | action `ui:<test id>` | the same | a click on that button, while it is on the page |
| The Freeze cell of the Record panel | action `freeze.hold`, held | holds above the middle, lets go below it | holds while it is down, lets go as it comes up |
| Mixer faders and pans: each painted sound, Keys, Mic; the Master fader | `strip` level and pan, `master` level | sets it | goes between its two ends |
| Mixer mute and solo | `strip` mute and solo | on above the middle | flips it |
| The knobs of an effect on any chain, and of the instrument | `device` parameter, named by the device's id in the arrangement | sets it | goes between its two ends |
| The reverb's knobs | the plate's parameters (`reverb.*`) | sets it | goes between its two ends |

The markers can be mapped before any is set: the list offers Marker 1 to 9,
Set, Previous and Next at all times, and **1–9 to markers** at the foot of
the Key Map list gives the nine digits to the nine markers at one click. That
takes 1, 2, 3 and 4 from the tools (select, paint, erase, automate), which
keep their buttons; **Clear all**, or the × on a row, gives a key back.

**A pedal is a controller like any other.** A sustain pedal sends controller
64, at the top of its travel when it is down and at the bottom when it is
up; a pedal that sends its whole travel counts as one press, past the
middle. Given to a button it presses it as the foot goes down, and coming up
does nothing. Given to a switch (mute, solo, a switch of an effect) it is on
while the foot is down. Given to **Freeze** it holds the moment while the
foot is down and lets it go as it comes up, as the pointer does on the cell,
and from anywhere on the page: Freeze is a button that is held, not one that
is pressed, and a click on it would be over before it had held anything. A
pedal that was given to a control no longer sustains the keys, nor does the
middle or the left one keep (`docs/midi-mapping.md`). A pedal at one of the
two jacks of a Push is mapped the same way, while the Push is connected in
its own block: the map hears it as controller 64 or 69 (`docs/push.md`).

Not mappable: the knobs of a stroke in the paint toolbar (fades, level,
chance, depth, age), sliders in Settings, and anything without a test id.
A `ui:` mapping does nothing while its button is not on the page (a cell of
a view that is not showing), exactly as a click could not; the markers and
the mixer's and devices' values work from anywhere.

### How it is built

- **The library** (live-mix `ControlSurface`) gained a `key` source
  (`{ kind: 'key', code }`, the `KeyboardEvent.code`, so the same key on
  every layout) and an `action` target (`{ kind: 'action', id }`) that a host
  answers through `resolve.action(id)`. Learn, the table, persistence and
  resolution are the library's, shared by keys and MIDI.
- **Two surfaces** over one engine (`createLiveControlSurface` in
  `audio/live-controls.ts`): the MIDI one at `ambient-live:midi-map` as
  before, and one for keys at `ambient-live:key-map`. Both are kept in the
  browser, not in the arrangement: the map is the instrument's, not the
  piece's. The names the list shows for mapped controls are kept at
  `ambient-live:map-labels`.
- **`map-targets.ts`** says what an element is to the surface, from what it
  already is on the page: `data-map-target` names an action, the kit marks
  device knobs (`data-lm-param` inside `data-lm-device`, `data-lm-insert`,
  `data-lm-strip`), `mixer-strip-<id>-<part>` test ids are strip controls,
  and any other pressed element with a test id is `ui:<test id>`. A control
  becomes mappable by having a test id; nothing is written into it.
  `data-map-skip` keeps map mode's own controls out.
- **`use-mapping.ts`** is the mode: which is on, what is picked, and
  `takeKey`, which every key press goes through before it is a shortcut or a
  note (`use-live-shortcuts.ts` listens in the capture phase and stops the
  press when it was the mapping's).
- **`map-overlay.tsx`** draws the marks and keeps presses from the controls
  under them; **`map-panel.tsx`** is the list.
- **`map-holds.ts`** is for the buttons that are held. The surface fires an
  action on a press and says nothing of the release, so `followHeldActions`
  listens beside both surfaces: it notes which source went down on a held
  action, and lets the action go when the last of them comes up (a note-off,
  a key up, a pedal back under the middle), when a source is taken off the
  action while it is down, and for the keys when the window stops hearing
  them. A key coming up reaches its surface through `liftKey`
  (`use-mapping.ts`). The page says which actions are held and what each
  does (`heldActionRef` in `pages/live/index.tsx`): Freeze is the one so far.
- **A third surface** is the voice's (`audio/voice-map.ts`,
  `use-voice-map.ts`, kept at `ambient-live:voice-map`): the vowel a voice
  shapes and how loud it is are two sources, each the position of a fader,
  that Sing feeds while it listens (`docs/sing.md`). It has no mode of its
  own: Pick a knob in Sing lays the same marks over the page, on the knobs
  and faders only (`MapOverlay` with `only`), and the knob that is clicked
  is the source's. A table of it is held to "the position sets the knob"
  (`withVoiceSemantics`, the `semantics` of `createLiveControlSurface`), and
  the span of a mapping is the range the knob is moved over. A button has
  no position and a switch only two: neither is for the voice. What this
  surface writes is no step for undo (`history: false`): a voice never
  rests, and its moves would fill the history.
- **Writes** to a control the arrangement holds (a painted sound's strip, an
  effect's knob) go through the engine's arbiter, as the same move on screen
  does; the workstation's fixed controls go straight to the engine as before.
- **The page** answers actions in `mapActionRef` (`pages/live/index.tsx`):
  the marker actions by name, and `ui:` ids by clicking the element.

### For an agent

`set_marker`, `remove_marker`, `go_to_marker`; `get_map` (with
`controls: true` it lists every control on the page that can be mapped),
`map_control`, `unmap_control`, `set_map_mode`. An agent maps outright and
needs no mode. For the voice's knobs, `map_voice` and `unmap_voice`, with
the controls named as `get_map` names them. `get_state` lists the markers under `transport.markers`.

## What has been checked, and what has not

Everything above was clicked and pressed on the built app in headless
Chromium on Linux (94 checks, by a script kept with the project's files
rather than in the repository): setting, moving, naming and removing
markers, jumping while it plays, a reload, both map modes, a key and a
controller on a marker, a button, a mixer fader, a mute and an effect's knob,
the info view's text for the new controls, and Key Map under a finger (a
tap that picks, a drag that scrolls the Mix).

- No real MIDI controller has been mapped: the check plays a stand-in MIDI
  input, and unit tests feed messages to the surface. The same goes for the
  pedal: controller 64 from a stand-in, never a real one under a foot. A
  Push's pedals given to a control were tried in unit tests only, on the
  stand-in device.
- A pedal wired the other way round (at the top of its travel when it is up)
  would read as held until it is pressed; keyboards set that right
  themselves when they are switched on with the pedal plugged in. A foot
  controller that sends program changes cannot be mapped: the surface takes
  control changes, notes, pitch bend and aftertouch.
- No finger has touched it: the touch screen is Chromium's own, with no
  iPad and no Safari.
- Nothing was pressed on a Mac: Mod is Ctrl in the checks. Cmd+Shift+K and Cmd+R
  are free in the desktop app's menu; a browser may keep Cmd+R for reload.
- Jumping between markers while it plays was checked by where the playhead
  is, not by ear.
