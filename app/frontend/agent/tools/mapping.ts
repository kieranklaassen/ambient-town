// Key Map and MIDI Map: which key of the computer keyboard and which knob,
// fader or pad of a controller is given to which control of the page.

import {
  MIDI_OMNI,
  controlTargetKey,
  describeSource,
  keyCodeLabel,
  parseControlSource,
  type ControlSource,
  type Mapping,
} from '@kieranklaassen/live-mix'

import {
  PERFORM_PLACES,
  mappableKeyCode,
  performMapTargets,
  type MapKind,
  type MapTarget,
} from '@/pages/live/map-targets'

import { boolean, choice, fail, integer, object, string, type AgentTool } from '../tool'
import type { AgentHost } from '../host'

function surfaceOf(host: AgentHost, kind: MapKind) {
  return kind === 'key' ? host.keySurface : host.surface
}

function describeMapping(host: AgentHost, mapping: Mapping) {
  return {
    control: controlTargetKey(mapping.target),
    name: host.mapLabel(mapping.target),
    ...(mapping.source.kind === 'key'
      ? { key: mapping.source.code, keyName: keyCodeLabel(mapping.source.code) }
      : { source: describeSource(mapping.source) }),
  }
}

/** Both maps, the mode, and what can be mapped on the page as it stands. */
export function describeMap(host: AgentHost, options: { controls?: boolean } = {}) {
  const { map } = host.state()
  const targets = host.mapTargets()
  // A scene or a cue past the places the page lists can be picked too, and has its name all the same.
  const picked =
    map.picked === null
      ? null
      : [...targets, ...performMapTargets(PERFORM_PLACES)].find((item) => controlTargetKey(item.target) === map.picked)
  return {
    mode: map.mode ?? 'off',
    picked: map.picked === null ? null : { control: map.picked, name: picked?.label ?? map.picked },
    ...(map.mode === 'midi' ? { waitingForController: map.waiting } : {}),
    keys: host.keySurface.table.map((mapping) => describeMapping(host, mapping)),
    midi: host.surface.table.map((mapping) => describeMapping(host, mapping)),
    ...(options.controls
      ? { controls: targets.map((item) => ({ control: controlTargetKey(item.target), name: item.label })) }
      : {}),
  }
}

/**
 * The control a tool was told by its id: one on the page now, a marker, a
 * control of the performance, or one that is mapped already (to a key, a
 * controller or the voice). The page lists
 * the first scenes and cues of a performance; a key or a pad can be given to
 * any place up to the last one there is an action for.
 */
export function findControl(host: AgentHost, control: string): MapTarget {
  const known =
    host.mapTargets().find((item) => controlTargetKey(item.target) === control) ??
    performMapTargets(PERFORM_PLACES).find((item) => controlTargetKey(item.target) === control)
  if (known) return known
  // A knob the voice moves (map_voice) is named as it was when it was given to it.
  const moved = host.state().sing.moves.find((move) => move.key === control)
  if (moved) return { target: moved.target, label: moved.label }
  for (const table of [host.keySurface.table, host.surface.table]) {
    const mapping = table.find((entry) => controlTargetKey(entry.target) === control)
    if (mapping) return { target: mapping.target, label: host.mapLabel(mapping.target) }
  }
  return fail(
    `No control "${control}" can be mapped now. get_map with controls: true lists the ones on the page (a control in a view that is not showing has to be shown first), the markers, and the scenes, cues, Reset and dials of the performance.`,
  )
}

/** A key as a tool may write it ("1", "q", "F5") as the map names it ("Digit1", "KeyQ", "F5"). */
export function keyCodeFrom(key: string): string {
  if (/^[0-9]$/.test(key)) return `Digit${key}`
  if (/^[a-zA-Z]$/.test(key)) return `Key${key.toUpperCase()}`
  return key
}

const KIND = choice('Which map: the computer keyboard or the MIDI controllers.', ['key', 'midi'])
const CONTROL = string(
  'The control, by the id get_map gives it: "action:marker.jump.3" (marker 3), "action:ui:transport-loop" (a button), "strip:synth:level", "device:<id>:<parameter>", "action:perform.scene.2" (the second scene of the performance), "action:perform.cue.1", "action:perform.reset", "macro:perform.energy" (a dial: energy, space or tone), "action:freeze.hold" (the Freeze cell, held).',
)

export const mappingTools: AgentTool[] = [
  {
    name: 'get_map',
    title: 'Read the key and MIDI maps',
    description:
      'Which key of the computer keyboard and which controller knob, fader or pad is given to which control, and whether Key Map or MIDI Map mode is on. With controls: true it also lists everything that can be mapped now: every button and mappable knob on the page as it stands (a control in a view that is not showing is not listed), the markers, which can be mapped before they are set, the controls of the performance (get_perform), which work whatever the bottom bar shows: a scene and a cue by their place in the row, Reset, and the Energy, Space and Tone dials, and Freeze, held (action:freeze.hold), which works whatever the Record panel shows. A mapped key is no longer its shortcut or its note.',
    area: 'input',
    input: object({ controls: boolean('Also list every control that can be mapped now.') }),
    readOnly: true,
    run: (args: { controls?: boolean }, host) => describeMap(host, args),
  },
  {
    name: 'set_map_mode',
    title: 'Key or MIDI Map mode',
    description:
      'Turns Key Map mode (Mod+Shift+K, the Key cell) or MIDI Map mode (Mod+M, the MIDI cell) on, or both off, as in Ableton Live. In a mode every mappable control is boxed, a click picks a control instead of working it, and the next key the person presses (Key Map) or the next thing they move on their controller (MIDI Map) is given to it. With pick, a control is picked for them, so they only have to press or move. The mode is for a person learning from their own hands: an agent that knows the key or the message maps it outright with map_control and needs no mode.',
    area: 'input',
    input: object(
      {
        mode: choice('The mode to be in.', ['key', 'midi', 'off']),
        pick: string('With a mode on: the control to pick, by its id from get_map.'),
      },
      ['mode'],
    ),
    run: async (args: { mode: 'key' | 'midi' | 'off'; pick?: string }, host) => {
      if (args.mode === 'off' && args.pick !== undefined) fail('pick needs a mode to be on.')
      const picked = args.pick === undefined ? null : findControl(host, args.pick)
      host.setMapMode(args.mode === 'off' ? null : args.mode)
      await host.settle()
      if (picked) {
        host.pickMapTarget(picked)
        await host.settle()
      }
      return describeMap(host)
    },
  },
  {
    name: 'map_control',
    title: 'Map a key or controller',
    description:
      'Gives a control a key of the computer keyboard (key: "1", "q", or a KeyboardEvent code such as "Digit1", "KeyQ", "F5", "Space") or a MIDI message (kind cc with a controller number, or note with a note number; channel 1 to 16, or 0 for any): what picking the control in a map mode and pressing the key or moving the controller does. The control is named by its id from get_map. A control has one key and one controller; a key or a controller may be given to several controls. On a button or a marker a press does what a click does; on a switch (mute, solo) it flips it; on a knob or fader a controller sets it, and a key or a pad goes between its two ends. Freeze ("action:freeze.hold") is held, not pressed: it holds the moment for as long as the key, the pad or the pedal is down (a sustain pedal is kind cc, number 64, which then no longer sustains the keys), or with its Latch on from one press to the next. For performing, a key or a pad is given to a scene or a cue by its place in the row ("action:perform.scene.2" goes to whichever scene is second, up to place 16), or to Reset ("action:perform.reset"), and a knob of a controller to a dial ("macro:perform.energy", "macro:perform.space", "macro:perform.tone"). A mapped key stops being a shortcut and a note: mapping "1" takes it from the select tool. Keys with Ctrl, Cmd, Alt or Shift held are never mapped.',
    area: 'input',
    input: object(
      {
        control: CONTROL,
        key: string('The key to give it.'),
        kind: choice('Instead of a key: the kind of MIDI message.', ['cc', 'note', 'pitchbend', 'aftertouch']),
        number: integer('The controller number (cc) or note number (note), 0 to 127.', { minimum: 0, maximum: 127 }),
        channel: integer('MIDI channel 1 to 16, or 0 for any (default 0).', { minimum: 0, maximum: 16 }),
      },
      ['control'],
    ),
    run: async (
      args: { control: string; key?: string; kind?: string; number?: number; channel?: number },
      host,
    ) => {
      if ((args.key === undefined) === (args.kind === undefined)) {
        fail('Give key (a key of the computer keyboard) or kind (a MIDI message), one of the two.')
      }
      const target = findControl(host, args.control)
      let source: ControlSource
      let kind: MapKind
      if (args.key !== undefined) {
        const code = mappableKeyCode({
          code: keyCodeFrom(args.key),
          metaKey: false,
          ctrlKey: false,
          altKey: false,
          shiftKey: false,
        })
        if (code === null) {
          fail(`"${args.key}" is not a key that can be mapped: give a letter, a digit, or a key code such as F5, Space or ArrowUp. Escape, Enter, Tab, Delete and the modifier keys stay the app's.`)
        }
        source = { kind: 'key', code }
        kind = 'key'
      } else {
        const parsed = parseControlSource({
          kind: args.kind,
          channel: args.channel ?? MIDI_OMNI,
          controller: args.number,
          note: args.number,
        })
        if (!parsed) fail(`A ${args.kind} mapping needs a number from 0 to 127.`)
        source = parsed
        kind = 'midi'
      }
      host.mapControl(kind, source, target)
      await host.settle()
      return describeMap(host)
    },
  },
  {
    name: 'unmap_control',
    title: 'Remove a mapping',
    description:
      'Removes a mapping: the key (map "key") or the controller (map "midi") of one control (the × on its row in the list, or Delete with it picked), or with no control every mapping of that map ("Clear all"). The key is then its shortcut and its note again.',
    area: 'input',
    input: object({ map: KIND, control: CONTROL }, ['map']),
    run: async (args: { map: MapKind; control?: string }, host) => {
      if (args.control === undefined) {
        host.clearMap(args.map)
      } else {
        const mapping = surfaceOf(host, args.map).table.find(
          (entry) => controlTargetKey(entry.target) === args.control,
        )
        if (!mapping) fail(`"${args.control}" has no ${args.map === 'key' ? 'key' : 'controller'} to take off.`)
        host.unmapControl(args.map, mapping.target)
      }
      await host.settle()
      return describeMap(host)
    },
  },
]
