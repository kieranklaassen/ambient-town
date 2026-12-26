# MIDI: keyboards, pass-through and mapping

## Playing from a keyboard

**Connect MIDI** asks the browser once. It stands in two places: in the MIDI
part of the sheet that **Set up inputs** opens, in the Play block of the Keys
tab (`midi-controls.tsx`), and in the MIDI Map panel while no controller is
connected (`map-panel.tsx`). From then on:

- **Every keyboard plays.** The picker starts on **All inputs**: whatever is
  plugged in is listened to, and one plugged in later is taken up when it
  appears. Picking one port listens to that one alone; **None** to nothing.
  Each keyboard's held keys are its own: two of them on one pitch do not end
  each other's note, and plugging one in or pulling it leaves what the others
  hold. A picked keyboard that is unplugged is taken up again when it is back.
- **How hard a key is hit is how loud it is** (`velocityToGain`). Every MIDI
  channel is heard. Keys go through the same router as the on-screen keys,
  so **latch** and **scale lock** apply to them.
- **The sustain pedal holds** (controller 64, down at 64 and up). While it is
  down a key that comes up keeps its note, a key struck again sounds again,
  and letting the pedal go ends what it held (`NoteRouter.pedal` in
  `audio/play-tools.ts`). It holds the on-screen keys and a Push's pads too.
  With several pedals (two keyboards, or a keyboard and a Push) the hold
  lasts until the last one comes up. A keyboard that is pulled with keys
  down ends those notes at once (`NoteRouter.cut`): nobody can lift them,
  so no pedal keeps them.
  A pedal mapped to a control (below) is that control instead: given to
  Freeze it holds the moment while it is down, given to any other button it
  presses it (`docs/markers-and-mapping.md`). The middle and the left pedal
  (controllers 66 and 67) are Keep until they are mapped.
- **It comes back by itself.** That MIDI was connected, and the input by
  name, are kept in `localStorage` (`ambient-live:midi`). On the next visit
  the block connects once audio runs, provided the browser hands MIDI over
  without asking again; while the keyboard picked last time is unplugged
  every input plays, and its name stays kept.
- **The wheels are for mapping, or for the notes.** The mod wheel, pitch bend,
  aftertouch and any knob or fader can drive a control through MIDI Map mode
  (below). A pitch bend that is mapped to nothing bends the notes that sound,
  by up to two semitones, and aftertouch presses them, where the instrument
  hears fingers. A controller that gives each finger a channel of its own is
  read finger by finger (`docs/fingers.md`).
- An Ableton Push connected in its own block (`docs/push.md`) leaves this
  list while it is.

Web MIDI is in Chrome, Edge, Firefox and the desktop app; Safari has none,
and the try-it page (a Claude artifact) is not allowed it.

## Pass-through and mapping

Notes keep playing the synth. Control changes — and notes you choose — drive
the workstation's controls through live-mix's `ControlSurface` (library unit
U36, requirement R15), which owns the mapping table, learn, resolution and
persistence. The app describes its controls as `ControlTarget`s and builds the
surface over its engine; the mapping code that U27 kept in the app
(`midi-map.ts`, `control-targets.ts`, `parseMidiEvent`) is gone.

## Flow

```
MIDIInput (every port, or the one picked in the MIDI panel)
  → MidiInput (live-mix): running status, 14-bit pairs, ControlEvents
      ├─ surface.connect(input)      learn armed? → bind, consume
      │                              mapped?      → resolve → binding.write (ramped)
      │                              → surface.onChange('applied') → the knobs follow
      └─ input.onMessage             notes: mapped or being learned → skipped
                                     otherwise → NoteRouter → InstrumentTrack.noteOn/off
                                     controller 64, unless mapped → NoteRouter.pedal
Knobs and faders → Live page changeControl → surface.set(target, unit)
```

Every write ramps as before: WASM parameters inside the device host, strip
and master moves through `setTargetAtTime` at 5 ms. There is one write path
for on-screen and hardware controls alike (`ControlSurface`), and one source
of truth for what the knobs show (`controls` on the Live page).

## Controls (`audio/live-controls.ts`)

`LIVE_CONTROLS` describes each control once: id, label, group, knob range,
default, the library `ControlTarget` it lands on, and `scale` — the control's
value at the target's normalised 0 and 1.

| Id | Target | Knob range | Notes |
|---|---|---|---|
| `reverb.mix` `reverb.decay` `reverb.damping` `reverb.predelayMs` | `{ device: 'reverb', param }` | plate spec (decay, damping capped at 0.99) | the Master's plate, an effect of its chain with the id `reverb`: the same target a mapping made on its box has. In a piece whose plate was taken off, Mix turned up puts it back first in the chain and the other three do nothing |
| `master.gain` | `{ master: 'level' }` | 0–1.5 | |
| `synth.level` `clips.level` `input.level` | `{ strip, control: 'level' }` | 0–1.5 | `STRIP_LEVEL_MAX` = the surface's `levelMax` |
| `synth.pan` `clips.pan` `input.pan` | `{ strip, control: 'pan' }` | −1–1 | |
| `input.monitor` | `{ strip: 'input', control: 'mute' }` | on/off | scale reversed: monitor on is mute off |

A mapping onto a control always carries the control's span as its `output`
(`liveControlOutput`): a CC at 127 lands on the knob's maximum (decay 0.99,
not the plate's 1.0) and a MIDI switch at ≥ 64 turns monitoring on. Its mode
follows its source as in U27 (`liveControlMode`: a pad toggles the monitor and
sets anything else from velocity; a CC sets) — the library would keep the old
mode across a re-learn. The surface enforces both on every table change
(`withLiveControlSemantics`), so learned and migrated bindings alike get it.

`createLiveControlSurface(() => engine, { storage })` builds the surface.
Targets resolve against whatever engine the callback returns at dispatch time,
so the surface exists — and holds the stored table — before audio starts;
nothing answers until then. Persistence is the library's `loadMappingTable` /
`saveMappingTable` (what `surface.persist` composes) placed around the
semantics pass, so what is saved is always the normalised table and a loaded
table is normalised in memory without being written back.

Adding a control: add a spec to `LIVE_CONTROLS` (and its id to
`LiveControlId`). The knobs, the map panel and the stored-table migration
read the same list.

## Semantics (U27's, now the library's)

- A CC sets its targets to `value / 127` of the knob range; on the monitor a
  MIDI switch (value ≥ 64) turns it on.
- A note-on on a continuous target sets `velocity / 127`; on the monitor it
  toggles. Note-off does nothing (a pad hit sets a value and leaves it).
- Channels are matched (1–16). One source may drive several targets; a target
  has one source.
- A mapped note never reaches the synth. A note that is already sounding
  always releases on note-off, even if it was mapped mid-hold.
- Learn: arm a target (**Learn**), move a control or hit a pad; the first CC or
  note-on binds and is consumed. A note-off while armed keeps waiting.

What the library adds without app work: 14-bit CCs, pitch bend and
aftertouch as sources, relative encoders, soft takeover, curves, OSC inputs
(`OscInput`), and lane override once automation lanes exist. See live-mix's
`docs/control-surface.md`.

## Persistence

Key `ambient-live:midi-map`, unchanged. Tables written by U27
(`{ format: 1, mappings: [{ source, target: '<id>' }] }`) load through
`ambientLiveMidiMapMigration(liveControlTargetFor)` with U27 semantics per
entry and are rewritten in the library's format 2 on the first edit. The key
is removed when the table is empty. Malformed entries, unknown ids and foreign
formats are dropped entry by entry, never thrown.

## UI: MIDI Map mode

The MIDI block's table of its own (a row and a **Learn** button per control)
is gone. Mapping is a mode of the whole page: **MIDI Map**
in the status bar (behind **More** of the top bar in a window under 960 px of
a piece read by BPM), **Mod+M**, or **Map** in the MIDI block turn it on, every control
that can be mapped has a dot at its corner, a click picks one, and the next knob, fader or
pad moved on the controller is given to it. The same mode with the computer
keyboard as the source is **Key Map** (**Mod+Shift+K**). Both, what is mappable and
how a control names itself to the surface are in
`docs/markers-and-mapping.md`.

The controls in the table above are still mappable by id, for the stored
tables and the agent tools `get_midi_map`, `map_midi_control` and
`unmap_midi_control`. On the page they are the knobs of the plate on the
Master and the master, keys and mic strips of the mixer. A mapping made in the mode onto any
other control (a painted sound's strip, an effect's knob, a button, a marker)
is in the same table under its own target, and `withLiveControlSemantics`
only settles how a press reads for it: a key or a pad on a switch flips it.

Test ids: `midi-map` (the cell in the MIDI block), `midi-map-toggle` and
`key-map-toggle` (status bar, or the top bar where the status bar has no room
for them), `map-panel`, `map-overlay`.
