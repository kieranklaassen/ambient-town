import { describe, expect, it } from 'vitest'

import {
  AMBIENT_LIVE_MIDI_MAP_FORMAT,
  MidiDecoder,
  triggerEvent,
  controlTargetKey,
  isMapped,
  mapTarget,
  mappingFor,
  parseMappingTable,
  resolveControlEvent,
  ScoreDocument,
  createScore,
  type ControlChange,
  type ControlEvent,
  type MappingTable,
} from '@kieranklaassen/live-mix'

import { memoryStorage } from '@/agent/testing'

import { createArrangementScore, masterReverbOf } from './arrangement-score'

import {
  KEY_MAP_STORAGE_KEY,
  LIVE_CONTROLS,
  MIDI_MAP_STORAGE_KEY,
  STRIP_LEVEL_MAX,
  clampLiveControl,
  defaultLiveControls,
  liveControl,
  liveControlFor,
  liveControlFromUnit,
  liveControlLabel,
  liveControlMode,
  liveControlOf,
  liveControlOps,
  liveControlOutput,
  liveControlTargetFor,
  liveControlsOf,
  reverbOf,
  reverbOps,
  createLiveControlSurface,
  followMapOfOtherTabs,
  liveMidiMapMigration,
  placedDeviceId,
  unitFromLiveControl,
  withLiveControlSemantics,
} from './live-controls'

const decoder = new MidiDecoder({ pair14Bit: false })
const midi = (...bytes: number[]): ControlEvent => decoder.decode(Uint8Array.from(bytes))[0]
const cc = (controller: number, value: number, channel = 1): ControlEvent =>
  midi(0xb0 | (channel - 1), controller, value)
const noteOn = (note: number, velocity = 100, channel = 1): ControlEvent =>
  midi(0x90 | (channel - 1), note, velocity)
const noteOff = (note: number, channel = 1): ControlEvent => midi(0x80 | (channel - 1), note, 0)

/** U27's `ControlChange` shape — `{ target id, action, unit }` — from the library's. */
function u27(changes: ControlChange[]): unknown[] {
  return changes.map((change) => {
    const id = liveControlFor(change.target)?.id
    switch (change.kind) {
      case 'set':
        return { target: id, action: 'set', unit: change.unit }
      case 'toggle':
        return { target: id, action: 'toggle' }
      case 'nudge':
      case 'trigger':
        return { target: id, action: change.kind }
      default: {
        const _exhaustive: never = change
        return _exhaustive
      }
    }
  })
}

describe('live controls', () => {
  it('has unique ids and targets, sane ranges and in-range defaults', () => {
    const ids = LIVE_CONTROLS.map((spec) => spec.id)
    expect(new Set(ids).size).toBe(ids.length)
    const keys = LIVE_CONTROLS.map((spec) => controlTargetKey(spec.target))
    expect(new Set(keys).size).toBe(keys.length)
    for (const spec of LIVE_CONTROLS) {
      expect(spec.max, spec.id).toBeGreaterThan(spec.min)
      expect(spec.default, spec.id).toBeGreaterThanOrEqual(spec.min)
      expect(spec.default, spec.id).toBeLessThanOrEqual(spec.max)
      expect(liveControl(spec.id)).toBe(spec)
      expect(liveControlFor(spec.target)).toBe(spec)
      expect(liveControlTargetFor(spec.id)).toBe(spec.target)
    }
  })

  it('lands where U27 did: the plate, the master, the strips, the input gate', () => {
    expect(liveControlTargetFor('reverb.mix')).toEqual({
      kind: 'device',
      device: 'reverb',
      param: 'mix',
    })
    expect(liveControlTargetFor('master.gain')).toEqual({ kind: 'master', control: 'level' })
    expect(liveControlTargetFor('clips.pan')).toEqual({
      kind: 'strip',
      track: 'clips',
      control: 'pan',
    })
    expect(liveControlTargetFor('input.monitor')).toEqual({
      kind: 'strip',
      track: 'input',
      control: 'mute',
    })
    expect(liveControlTargetFor('reverb.size')).toBeNull()
    expect(liveControlFor({ kind: 'strip', track: 'input', control: 'solo' })).toBeUndefined()
  })

  it('defaults match the workstation start-up settings', () => {
    const values = defaultLiveControls()
    expect(values['reverb.mix']).toBe(0.35)
    expect(values['reverb.decay']).toBe(0.7)
    expect(values['reverb.predelayMs']).toBe(20)
    expect(values['master.gain']).toBe(0.8)
    expect(values['synth.level']).toBe(1)
    expect(values['input.monitor']).toBe(1)
    expect(liveControl('synth.level').max).toBe(STRIP_LEVEL_MAX)
    // Decay and damping stop short of an endless tail, as U27's knobs did.
    expect(liveControl('reverb.decay').max).toBe(0.99)
    expect(liveControl('reverb.damping').max).toBe(0.99)
  })

  it('clamps values into the range and falls back to the default for NaN', () => {
    const level = liveControl('input.level')
    expect(clampLiveControl(level, 9)).toBe(1.5)
    expect(clampLiveControl(level, -1)).toBe(0)
    expect(clampLiveControl(level, Number.NaN)).toBe(1)
  })

  it('converts between a control\u2019s value and its target\u2019s normalised position', () => {
    const pan = liveControl('synth.pan')
    expect(unitFromLiveControl(pan, -1)).toBe(0)
    expect(unitFromLiveControl(pan, 0)).toBe(0.5)
    expect(liveControlFromUnit(pan, 0.75)).toBe(0.5)
    const predelay = liveControl('reverb.predelayMs')
    expect(unitFromLiveControl(predelay, 50)).toBeCloseTo(0.2)
    expect(liveControlFromUnit(predelay, 0.2)).toBeCloseTo(50)
    expect(liveControlFromUnit(predelay, 2)).toBe(250)
    expect(liveControlFromUnit(predelay, Number.NaN)).toBe(0)
    const level = liveControl('clips.level')
    expect(unitFromLiveControl(level, 1.5)).toBe(1)
    expect(unitFromLiveControl(level, 3)).toBe(1)
    expect(liveControlFromUnit(level, 1)).toBe(1.5)
    // The decay knob covers 0..0.99 of a plate parameter that itself spans 0..1.
    const decay = liveControl('reverb.decay')
    expect(unitFromLiveControl(decay, 0.99)).toBe(0.99)
    expect(unitFromLiveControl(decay, 1)).toBe(0.99)
    expect(liveControlFromUnit(decay, 1)).toBe(0.99)
  })

  it('runs the monitor against the mute gate: on is unit 0, off is unit 1, snapping at the switch threshold', () => {
    const monitor = liveControl('input.monitor')
    expect(unitFromLiveControl(monitor, 1)).toBe(0)
    expect(unitFromLiveControl(monitor, 0)).toBe(1)
    expect(liveControlFromUnit(monitor, 0)).toBe(1)
    expect(liveControlFromUnit(monitor, 1)).toBe(0)
    expect(liveControlFromUnit(monitor, 0.49)).toBe(1)
    expect(liveControlFromUnit(monitor, 0.5)).toBe(0)
  })

  it('spans a mapping over the knob\u2019s range', () => {
    expect(liveControlOutput(liveControl('reverb.mix'))).toEqual({ min: 0, max: 1 })
    expect(liveControlOutput(liveControl('reverb.decay'))).toEqual({ min: 0, max: 0.99 })
    expect(liveControlOutput(liveControl('reverb.damping'))).toEqual({ min: 0, max: 0.99 })
    expect(liveControlOutput(liveControl('synth.pan'))).toEqual({ min: 0, max: 1 })
    expect(liveControlOutput(liveControl('master.gain'))).toEqual({ min: 0, max: 1 })
    expect(liveControlOutput(liveControl('input.monitor'))).toEqual({ min: 1, max: 0 })
  })
})

describe('a stored U27 table (format 1)', () => {
  // Exactly what U27's `serializeMidiMap` wrote under `ambient-live:midi-map`.
  const stored = JSON.stringify({
    format: AMBIENT_LIVE_MIDI_MAP_FORMAT,
    mappings: [
      { source: { kind: 'cc', channel: 1, controller: 74 }, target: 'reverb.mix' },
      { source: { kind: 'cc', channel: 1, controller: 74 }, target: 'reverb.decay' },
      { source: { kind: 'cc', channel: 1, controller: 20 }, target: 'input.monitor' },
      { source: { kind: 'note', channel: 10, note: 36 }, target: 'input.monitor' },
      { source: { kind: 'note', channel: 1, note: 37 }, target: 'synth.level' },
    ],
  })
  const table: MappingTable = withLiveControlSemantics(
    parseMappingTable(stored, { migrations: [liveMidiMapMigration] }),
  )

  it('is refused without the migration and converted with it, entry by entry', () => {
    expect(parseMappingTable(stored)).toEqual([])
    expect(
      table.map((mapping) => [liveControlFor(mapping.target)?.id, mapping.source, mapping.mode]),
    ).toEqual([
      ['reverb.mix', { kind: 'cc', channel: 1, controller: 74 }, 'set'],
      ['reverb.decay', { kind: 'cc', channel: 1, controller: 74 }, 'set'],
      // Two U27 entries for one target collapse to the later one, as a rebind did.
      ['input.monitor', { kind: 'note', channel: 10, note: 36 }, 'toggle'],
      ['synth.level', { kind: 'note', channel: 1, note: 37 }, 'set'],
    ])
    expect(table[1].output).toEqual({ min: 0, max: 0.99 })
    expect(table[2].output).toEqual({ min: 1, max: 0 })
  })

  it('drops the malformed entries U27 dropped, plus ids the workstation never had', () => {
    const mixed = {
      format: AMBIENT_LIVE_MIDI_MAP_FORMAT,
      mappings: [
        { source: { kind: 'cc', channel: 1, controller: 74 }, target: 'reverb.mix' },
        { source: { kind: 'cc', channel: 17, controller: 74 }, target: 'reverb.decay' },
        { source: { kind: 'cc', channel: 1, controller: 200 }, target: 'reverb.decay' },
        { source: { kind: 'pitch', channel: 1 }, target: 'reverb.decay' },
        { source: { kind: 'cc', channel: 1, controller: 1 }, target: 'reverb.size' },
        'garbage',
        { source: { kind: 'cc', channel: 1, controller: 2 }, target: 'reverb.mix' },
      ],
    }
    const parsed = parseMappingTable(mixed, { migrations: [liveMidiMapMigration] })
    expect(parsed).toHaveLength(1)
    expect(parsed[0]).toMatchObject({
      source: { kind: 'cc', channel: 1, controller: 2 },
      target: liveControl('reverb.mix').target,
    })
    expect(parseMappingTable('not json', { migrations: [liveMidiMapMigration] })).toEqual([])
  })

  it('resolves the way U27 did: CCs set, a pad toggles the monitor, velocity sets a level', () => {
    expect(u27(resolveControlEvent(table, cc(74, 127)))).toEqual([
      { target: 'reverb.mix', action: 'set', unit: 1 },
      { target: 'reverb.decay', action: 'set', unit: 0.99 },
    ])
    expect(u27(resolveControlEvent(table, cc(74, 64)))[0]).toEqual({
      target: 'reverb.mix',
      action: 'set',
      unit: 64 / 127,
    })
    expect(resolveControlEvent(table, cc(74, 0, 2))).toEqual([])
    expect(u27(resolveControlEvent(table, noteOn(36, 100, 10)))).toEqual([
      { target: 'input.monitor', action: 'toggle' },
    ])
    expect(resolveControlEvent(table, noteOff(36, 10))).toEqual([])
    expect(u27(resolveControlEvent(table, noteOn(37, 127)))).toEqual([
      { target: 'synth.level', action: 'set', unit: 1 },
    ])
    expect(resolveControlEvent(table, noteOff(37))).toEqual([])
  })

  it('turns a MIDI switch into monitor on (mute off) through the reversed span', () => {
    const switched = withLiveControlSemantics(
      parseMappingTable(
        {
          format: AMBIENT_LIVE_MIDI_MAP_FORMAT,
          mappings: [{ source: { kind: 'cc', channel: 1, controller: 20 }, target: 'input.monitor' }],
        },
        { migrations: [liveMidiMapMigration] },
      ),
    )
    const monitor = liveControl('input.monitor')
    const on = resolveControlEvent(switched, cc(20, 64))[0]
    const off = resolveControlEvent(switched, cc(20, 63))[0]
    expect(on.kind === 'set' && liveControlFromUnit(monitor, on.unit)).toBe(1)
    expect(off.kind === 'set' && liveControlFromUnit(monitor, off.unit)).toBe(0)
  })

  it('reports which events the map consumes, so a mapped pad never reaches the synth', () => {
    expect(isMapped(table, noteOn(36, 100, 10))).toBe(true)
    expect(isMapped(table, noteOff(37))).toBe(true)
    expect(isMapped(table, noteOn(36))).toBe(false)
    expect(isMapped(table, noteOn(60))).toBe(false)
    expect(isMapped(table, cc(1, 1))).toBe(false)
  })

  it('leaves a table alone once every workstation mapping carries its semantics', () => {
    expect(withLiveControlSemantics(table)).toBe(table)
    const foreign: MappingTable = [
      {
        ...table[0],
        target: { kind: 'strip', track: 'returns', control: 'level' },
        mode: 'toggle',
        output: { min: 0.2, max: 0.8 },
      },
    ]
    expect(withLiveControlSemantics(foreign)).toBe(foreign)
  })

  it('infers the mode from the source as U27 did, even when a re-learn kept the old one', () => {
    const monitor = liveControl('input.monitor')
    const level = liveControl('synth.level')
    expect(liveControlMode(monitor, { kind: 'note', channel: 1, note: 36 })).toBe('toggle')
    expect(liveControlMode(monitor, { kind: 'cc', channel: 1, controller: 20 })).toBe('set')
    expect(liveControlMode(level, { kind: 'note', channel: 1, note: 37 })).toBe('set')
    // The library keeps `toggle` when a pad binding is re-learned onto a CC; the app resets it.
    const relearned = mapTarget(table, {
      source: { kind: 'cc', channel: 1, controller: 20 },
      target: monitor.target,
      mode: 'toggle',
    })
    const normalized = withLiveControlSemantics(relearned)
    expect(mappingFor(normalized, monitor.target)).toMatchObject({
      mode: 'set',
      output: { min: 1, max: 0 },
    })
    const on = resolveControlEvent(normalized, cc(20, 64))[0]
    expect(on.kind === 'set' && liveControlFromUnit(monitor, on.unit)).toBe(1)
  })
})

describe('keys and presses on the surface', () => {
  const key = (code: string, on = true): ControlEvent => triggerEvent({ kind: 'key', code }, on)

  it('reads a key on a knob or a switch as a press that flips it', () => {
    const level = liveControl('synth.level')
    const table = withLiveControlSemantics(
      mapTarget([], { source: { kind: 'key', code: 'KeyQ' }, target: level.target, mode: 'set' }),
    )
    expect(mappingFor(table, level.target)).toMatchObject({ mode: 'toggle', output: liveControlOutput(level) })
    const mute = { kind: 'strip', track: 'brush-7', control: 'mute' } as const
    const muted = withLiveControlSemantics(
      mapTarget([], { source: { kind: 'key', code: 'KeyM' }, target: mute, mode: 'set' }),
    )
    expect(mappingFor(muted, mute)?.mode).toBe('toggle')
  })

  it('reads a pad on a switch of any strip as a press, and leaves a knob\u2019s pad as it was learned', () => {
    const solo = { kind: 'strip', track: 'brush-7', control: 'solo' } as const
    const pad = { kind: 'note', channel: 1, note: 40 } as const
    expect(mappingFor(withLiveControlSemantics(mapTarget([], { source: pad, target: solo, mode: 'set' })), solo)?.mode).toBe(
      'toggle',
    )
    const pan = { kind: 'strip', track: 'brush-7', control: 'pan' } as const
    const learned = mapTarget([], { source: pad, target: pan, mode: 'set' })
    expect(withLiveControlSemantics(learned)).toBe(learned)
  })

  it('leaves an action as it is: a press does it', () => {
    const jump = { kind: 'action', id: 'marker.jump.1' } as const
    const table = mapTarget([], { source: { kind: 'key', code: 'Digit1' }, target: jump })
    expect(withLiveControlSemantics(table)).toBe(table)
  })

  it('asks the page what an action is at every press, and does nothing for one it does not know', () => {
    const done: string[] = []
    let known = true
    const surface = createLiveControlSurface(() => null, {
      action: (id) => (known ? () => void done.push(id) : undefined),
    })
    surface.map({ source: { kind: 'key', code: 'Digit2' }, target: { kind: 'action', id: 'marker.jump.2' } })
    surface.handle(key('Digit2'))
    surface.handle(key('Digit2', false))
    expect(done).toEqual(['marker.jump.2'])
    known = false
    surface.handle(key('Digit2'))
    expect(done).toEqual(['marker.jump.2'])
    // It is still the mapping's key: the page does not also take it for a shortcut.
    expect(isMapped(surface.table, key('Digit2'))).toBe(true)
  })

  it('keeps the keys and the controllers as two tables under two names', () => {
    const storage = memoryStorage()
    const keys = createLiveControlSurface(() => null, { storage, key: KEY_MAP_STORAGE_KEY })
    const midi = createLiveControlSurface(() => null, { storage })
    const jump = { kind: 'action', id: 'marker.jump.1' } as const
    keys.map({ source: { kind: 'key', code: 'Digit1' }, target: jump })
    midi.map({ source: { kind: 'note', channel: 1, note: 36 }, target: jump })
    expect(storage.getItem(KEY_MAP_STORAGE_KEY)).toContain('Digit1')
    expect(storage.getItem(MIDI_MAP_STORAGE_KEY)).not.toContain('Digit1')
    // The next visit finds both.
    const again = createLiveControlSurface(() => null, { storage, key: KEY_MAP_STORAGE_KEY })
    expect(again.table).toEqual(keys.table)
    expect(createLiveControlSurface(() => null, { storage }).table).toEqual(midi.table)
  })

  it('names a device the arrangement does not hold by its strip and its place', () => {
    expect(placedDeviceId('input', 2)).toBe('@input#2')
  })
})

/** A window, as far as storage events go: `tell` is another tab writing a key. */
function otherTabs() {
  const heard = new Set<(event: { key: string | null }) => void>()
  return {
    addEventListener: (_type: 'storage', listener: (event: { key: string | null }) => void) => void heard.add(listener),
    removeEventListener: (_type: 'storage', listener: (event: { key: string | null }) => void) =>
      void heard.delete(listener),
    tell: (key: string | null) => heard.forEach((listener) => listener({ key })),
    listening: () => heard.size,
  }
}

describe('the table between two tabs', () => {
  const mix = liveControl('reverb.mix').target
  const decay = liveControl('reverb.decay').target
  const knob = (controller: number) => ({ kind: 'cc', channel: 1, controller }) as const
  const stored = (storage: ReturnType<typeof memoryStorage>, key = MIDI_MAP_STORAGE_KEY) =>
    parseMappingTable(storage.getItem(key)).map((mapping) => controlTargetKey(mapping.target))

  it('takes up what the other tab mapped as it happens, so its next mapping does not write over it', () => {
    const storage = memoryStorage()
    const here = createLiveControlSurface(() => null, { storage })
    const there = createLiveControlSurface(() => null, { storage })
    const events = otherTabs()
    followMapOfOtherTabs(here, events, { storage })

    there.map({ source: knob(21), target: mix })
    const written = storage.getItem(MIDI_MAP_STORAGE_KEY)
    events.tell(MIDI_MAP_STORAGE_KEY)
    // Taken up, it is in storage to the letter as the other tab wrote it: the browser tells of no change, and the two do not go on answering each other.
    expect(storage.getItem(MIDI_MAP_STORAGE_KEY)).toBe(written)
    here.map({ source: knob(22), target: decay })
    expect(stored(storage)).toEqual([controlTargetKey(mix), controlTargetKey(decay)])
    expect(here.table.map((mapping) => controlTargetKey(mapping.target))).toEqual(stored(storage))
    // What came from there has the workstation's span here too: decay stops short of 1.
    there.map({ source: knob(23), target: decay })
    events.tell(MIDI_MAP_STORAGE_KEY)
    expect(mappingFor(here.table, decay)).toEqual(mappingFor(there.table, decay))

    // A mapping taken away there is gone here, and so is all of it when the other tab cleared the table.
    there.unmap(mix)
    events.tell(MIDI_MAP_STORAGE_KEY)
    expect(here.table.map((mapping) => controlTargetKey(mapping.target))).toEqual([controlTargetKey(decay)])
    there.clear()
    events.tell(MIDI_MAP_STORAGE_KEY)
    expect(here.table).toEqual([])
    expect(storage.getItem(MIDI_MAP_STORAGE_KEY)).toBeNull()
  })

  it('hears only of its own key, and of everything being cleared', () => {
    const storage = memoryStorage()
    const keys = createLiveControlSurface(() => null, { storage, key: KEY_MAP_STORAGE_KEY })
    const events = otherTabs()
    const stop = followMapOfOtherTabs(keys, events, { storage, key: KEY_MAP_STORAGE_KEY })
    keys.map({ source: { kind: 'key', code: 'Digit1' }, target: mix })
    let changes = 0
    keys.onChange(() => (changes += 1))

    // The controllers' table is another surface's.
    events.tell(MIDI_MAP_STORAGE_KEY)
    events.tell('ambient-live.made')
    expect(changes).toBe(0)
    expect(keys.table).toHaveLength(1)

    storage.removeItem(KEY_MAP_STORAGE_KEY)
    events.tell(null)
    expect(keys.table).toEqual([])

    stop()
    expect(events.listening()).toBe(0)
  })
})

describe('where the arrangement keeps the controls', () => {
  it('reads a new piece as the workstation starts: every control on its default', () => {
    const score = createArrangementScore()
    expect(liveControlsOf(score)).toEqual(defaultLiveControls())
    expect(reverbOf(score)).toEqual({ mix: 0.35, decay: 0.7, damping: 0.3, predelayMs: 20 })
  })

  it('writes a level, a pan and the Master to their strips, and reads them back', () => {
    const document = new ScoreDocument(createArrangementScore())
    expect(liveControlOps(document.score, 'synth.level', 0.5)).toEqual([
      { type: 'strip.set', owner: 'synth', param: 'level', value: 0.5 },
    ])
    expect(liveControlOps(document.score, 'clips.pan', -0.25)).toEqual([
      { type: 'strip.set', owner: 'clips', param: 'pan', value: -0.25 },
    ])
    expect(liveControlOps(document.score, 'master.gain', 1.2)).toEqual([
      { type: 'strip.set', owner: 'master', param: 'level', value: 1.2 },
    ])
    for (const id of ['synth.level', 'clips.pan', 'master.gain', 'input.pan'] as const) {
      const [op] = liveControlOps(document.score, id, id === 'input.pan' ? 1 : 0.5)
      document.apply(op)
    }
    expect(liveControlsOf(document.score)).toEqual({
      ...defaultLiveControls(),
      'synth.level': 0.5,
      'clips.pan': 0.5,
      'master.gain': 0.5,
      'input.pan': 1,
    })
  })

  it('writes the monitor switch as the input strip’s mute, turned round', () => {
    const document = new ScoreDocument(createArrangementScore())
    expect(liveControlOps(document.score, 'input.monitor', 0)).toEqual([
      { type: 'strip.mute', owner: 'input', mute: true },
    ])
    document.apply({ type: 'strip.mute', owner: 'input', mute: true })
    expect(liveControlOf(document.score, liveControl('input.monitor'))).toBe(0)
    // A switch: anything nearer on than off is on.
    expect(liveControlOps(document.score, 'input.monitor', 0.75)).toEqual([
      { type: 'strip.mute', owner: 'input', mute: false },
    ])
  })

  it('writes nothing for a value between the monitor’s two places that is nearer the one it is at', () => {
    const document = new ScoreDocument(createArrangementScore())
    // On, and asked to be nearer on than off: there already.
    expect(liveControlOps(document.score, 'input.monitor', 0.7)).toEqual([])
    expect(liveControlOps(document.score, 'input.monitor', 0.51)).toEqual([])
    // The middle is off, as the strip's own switch reads it.
    expect(liveControlOps(document.score, 'input.monitor', 0.5)).toEqual([
      { type: 'strip.mute', owner: 'input', mute: true },
    ])
    document.apply({ type: 'strip.mute', owner: 'input', mute: true })
    // Off, and asked to be nearer off than on: there already, so no step for undo to take.
    for (const value of [0.5, 0.3, 0.01]) {
      expect(liveControlOps(document.score, 'input.monitor', value), String(value)).toEqual([])
    }
    expect(liveControlOps(document.score, 'input.monitor', 0.51)).toEqual([
      { type: 'strip.mute', owner: 'input', mute: false },
    ])
  })

  it('keeps the reverb’s knobs on the master’s plate, an effect of its chain: a turn of one leaves the others where they are', () => {
    const document = new ScoreDocument(createArrangementScore())
    const [mix] = reverbOps(document.score, 'mix', 0.6)
    expect(mix).toEqual({ type: 'device.setParam', device: 'reverb', param: 'mix', value: 0.6 })
    document.apply(mix)
    const [decay] = liveControlOps(document.score, 'reverb.decay', 0.9)
    expect(decay).toEqual({ type: 'device.setParam', device: 'reverb', param: 'decay', value: 0.9 })
    document.apply(decay)
    expect(reverbOf(document.score)).toEqual({ mix: 0.6, decay: 0.9, damping: 0.3, predelayMs: 20 })
    expect(masterReverbOf(document.score)).toEqual({
      id: 'reverb',
      deviceId: 'plate-reverb',
      params: { mix: 0.6, decay: 0.9, damping: 0.3, predelayMs: 20 },
      bypass: false,
    })
    // Nothing of it goes to the entry an earlier build kept the knobs in.
    expect(document.score.meta?.reverb).toEqual({ mix: 0 })
    // A turn is an edit like any other: undone, the knob is back where it was.
    document.undo()
    expect(reverbOf(document.score)).toEqual({ mix: 0.6, decay: 0.7, damping: 0.3, predelayMs: 20 })
  })

  it('writes nothing for a value a control already has, and keeps a value inside its range', () => {
    const score = createArrangementScore()
    for (const spec of LIVE_CONTROLS) expect(liveControlOps(score, spec.id, spec.default)).toEqual([])
    expect(reverbOps(score, 'decay', 0.7)).toEqual([])
    expect(reverbOps(score, 'decay', 4)).toEqual([
      { type: 'device.setParam', device: 'reverb', param: 'decay', value: 0.99 },
    ])
    expect(liveControlOps(score, 'synth.pan', -9)).toEqual([
      { type: 'strip.set', owner: 'synth', param: 'pan', value: -1 },
    ])
  })

  it('reads a knob the plate does not name as its default, and one past the control’s range as the end of it', () => {
    const score = createArrangementScore()
    // The plate's own Decay reaches 1, an endless tail; the workstation's control stops short of it.
    score.master.inserts[0] = { ...score.master.inserts[0], params: { mix: 0.5, decay: 1 } }
    expect(reverbOf(score)).toEqual({ mix: 0.5, decay: 0.99, damping: 0.3, predelayMs: 20 })
    // What an earlier build's entry says is not read: the plate on the chain is the reverb.
    score.meta = { ...score.meta, reverb: { mix: 0.9, decay: 0.2, damping: 0.8, predelayMs: 100 } }
    expect(reverbOf(score)).toEqual({ mix: 0.5, decay: 0.99, damping: 0.3, predelayMs: 20 })
  })

  it('reads a plate on a preset as the preset’s knobs, with its own over them', () => {
    const document = new ScoreDocument(createArrangementScore())
    document.apply({
      type: 'device.replace',
      id: 'reverb',
      device: { id: 'reverb', deviceId: 'plate-reverb', preset: 'Long plate', params: { mix: 0.5 }, bypass: false },
    })
    expect(reverbOf(document.score)).toEqual({ mix: 0.5, decay: 0.9, damping: 0.2, predelayMs: 40 })
    expect(liveControlsOf(document.score)).toMatchObject({ 'reverb.mix': 0.5, 'reverb.decay': 0.9 })
    // Where the preset has a knob already, a turn to it writes nothing; any other is written on the device, over the preset.
    expect(reverbOps(document.score, 'decay', 0.9)).toEqual([])
    const [damping] = reverbOps(document.score, 'damping', 0.6)
    expect(damping).toEqual({ type: 'device.setParam', device: 'reverb', param: 'damping', value: 0.6 })
    document.apply(damping)
    expect(reverbOf(document.score)).toEqual({ mix: 0.5, decay: 0.9, damping: 0.6, predelayMs: 40 })
    expect(masterReverbOf(document.score)).toMatchObject({ preset: 'Long plate', params: { mix: 0.5, damping: 0.6 } })

    // A preset this build's plate does not have: what the device itself names, and the defaults for the rest.
    document.apply({
      type: 'device.replace',
      id: 'reverb',
      device: { id: 'reverb', deviceId: 'plate-reverb', preset: 'No Such Plate', params: { decay: 0.4 }, bypass: false },
    })
    expect(reverbOf(document.score)).toEqual({ mix: 0.35, decay: 0.4, damping: 0.3, predelayMs: 20 })
  })

  it('turns a plate that is switched off all the same, and leaves it off', () => {
    const document = new ScoreDocument(createArrangementScore())
    document.apply({ type: 'device.bypass', device: 'reverb', bypass: true })
    expect(reverbOf(document.score)).toEqual({ mix: 0.35, decay: 0.7, damping: 0.3, predelayMs: 20 })
    const ops = liveControlOps(document.score, 'reverb.mix', 0.8)
    expect(ops).toEqual([{ type: 'device.setParam', device: 'reverb', param: 'mix', value: 0.8 }])
    for (const op of ops) document.apply(op)
    expect(masterReverbOf(document.score)).toEqual({
      id: 'reverb',
      deviceId: 'plate-reverb',
      params: { mix: 0.8, decay: 0.7, damping: 0.3, predelayMs: 20 },
      bypass: true,
    })
  })

  it('reads a piece whose plate was taken off as no reverb: Mix at 0, the other knobs where the plate comes back', () => {
    const document = new ScoreDocument(createArrangementScore())
    document.apply({ type: 'device.remove', id: 'reverb' })
    expect(reverbOf(document.score)).toEqual({ mix: 0, decay: 0.7, damping: 0.3, predelayMs: 20 })
    expect(liveControlsOf(document.score)).toEqual({ ...defaultLiveControls(), 'reverb.mix': 0 })
    // Mix at 0 is where it is, and no other knob has a plate to turn.
    expect(reverbOps(document.score, 'mix', 0)).toEqual([])
    expect(reverbOps(document.score, 'mix', -1)).toEqual([])
    expect(reverbOps(document.score, 'decay', 0.9)).toEqual([])
    expect(reverbOps(document.score, 'damping', 0.6)).toEqual([])
    expect(reverbOps(document.score, 'predelayMs', 80)).toEqual([])
    for (const id of ['reverb.decay', 'reverb.damping', 'reverb.predelayMs'] as const) {
      expect(liveControlOps(document.score, id, 0.5), id).toEqual([])
    }
  })

  it('puts the plate back when Mix is turned up on a piece without it: first on the master, the other knobs at their defaults', () => {
    const document = new ScoreDocument(createArrangementScore())
    document.apply({ type: 'device.remove', id: 'reverb' })
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'echo', deviceId: 'utility', params: {}, bypass: false },
      index: 0,
    })
    const ops = liveControlOps(document.score, 'reverb.mix', 0.5)
    expect(ops).toEqual([
      {
        type: 'device.add',
        owner: 'master',
        device: {
          id: 'reverb',
          deviceId: 'plate-reverb',
          params: { mix: 0.5, decay: 0.7, damping: 0.3, predelayMs: 20 },
          bypass: false,
        },
        index: 0,
      },
    ])
    expect(reverbOps(document.score, 'mix', 0.5)).toEqual(ops)
    for (const op of ops) document.apply(op)
    expect(document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'echo', 'ambient-limiter-1'])
    expect(reverbOf(document.score)).toEqual({ mix: 0.5, decay: 0.7, damping: 0.3, predelayMs: 20 })
    // It is the master's plate again: the next turn is a turn of its knob.
    expect(reverbOps(document.score, 'mix', 0.2)).toEqual([
      { type: 'device.setParam', device: 'reverb', param: 'mix', value: 0.2 },
    ])
    // One undo takes it off again.
    document.undo()
    expect(masterReverbOf(document.score)).toBeNull()
  })

  it('adds no plate where another device goes by the plate’s id: there is no place for it to come back to', () => {
    const document = new ScoreDocument(createArrangementScore())
    document.apply({
      type: 'device.replace',
      id: 'reverb',
      device: { id: 'reverb', deviceId: 'utility', params: {}, bypass: false },
    })
    expect(masterReverbOf(document.score)).toBeNull()
    expect(reverbOf(document.score)).toEqual({ mix: 0, decay: 0.7, damping: 0.3, predelayMs: 20 })
    expect(reverbOps(document.score, 'mix', 0.5)).toEqual([])
    expect(liveControlOps(document.score, 'reverb.mix', 1)).toEqual([])
    // Nor are that device's own settings turned.
    expect(reverbOps(document.score, 'decay', 0.9)).toEqual([])
  })

  it('puts the plate back under its own id where only settings kept for it are under that id', () => {
    const document = new ScoreDocument(createArrangementScore())
    // A knob this build's plate does not have, kept beside the piece under the plate's id; then the plate is taken off.
    const kept = { params: { reverb: { deviceId: 'plate-reverb', params: { bloom: 0.4 } } } }
    document.apply({ type: 'score.setMeta', patch: { kept } })
    document.apply({ type: 'device.remove', id: 'reverb' })
    const ops = reverbOps(document.score, 'mix', 0.5)
    expect(ops).toEqual([
      {
        type: 'device.add',
        owner: 'master',
        device: { id: 'reverb', deviceId: 'plate-reverb', params: { mix: 0.5, decay: 0.7, damping: 0.3, predelayMs: 20 }, bypass: false },
        index: 0,
      },
    ])
    for (const op of ops) document.apply(op)
    expect(masterReverbOf(document.score)).toBe(document.score.master.inserts[0])
    expect(document.score.meta?.kept).toEqual(kept)
  })

  it('reads a strip the document does not have as the default, and writes nothing to it', () => {
    const bare = createScore({ id: 'bare', name: 'Bare' })
    expect(liveControlOf(bare, liveControl('input.level'))).toBe(1)
    expect(liveControlOf(bare, liveControl('input.monitor'))).toBe(1)
    expect(liveControlOps(bare, 'input.level', 0.5)).toEqual([])
    expect(liveControlOps(bare, 'input.monitor', 0)).toEqual([])
  })

  it('names a turn for the history by its group and its knob', () => {
    expect(liveControlLabel('reverb.mix')).toBe('Reverb mix')
    expect(liveControlLabel('input.monitor')).toBe('Live input hear myself')
    expect(liveControlLabel('master.gain')).toBe('Master gain')
  })
})
