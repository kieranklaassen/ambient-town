// The workstation's controllable parameters, described once as live-mix
// `ControlTarget`s with what the knobs need (label, group, range, default).
// Where each one stands is the arrangement's: the levels, pans and the
// monitor switch are their strips' own in the document, and the Reverb
// controls are the knobs of the master's plate, an effect of its chain
// (`MASTER_REVERB` in `arrangement-score.ts`). Turning one is an edit of the
// arrangement, saved with it and one undo step for the whole turn. A piece
// whose plate was taken off has nothing for them to turn, but for Mix:
// turned up, it puts the plate back, first on the master.
// The mapping layer — table, learn, resolution, persistence — is the library's
// `ControlSurface` (U36); this module maps U27's control ids onto targets so
// stored format-1 tables keep working, and builds the surface over the engine.
// Pure apart from the surface factory — no React, no Web Audio, no window.

import {
  CONTROLLER_AUTHOR,
  ControlSurface,
  DEFAULT_LEVEL_MAX,
  MASTER_OWNER,
  ambientLiveMidiMapMigration,
  arbitratedControlWriter,
  controlTargetKey,
  controlWriteToOperation,
  findStripHost,
  isActionTarget,
  isBooleanTarget,
  loadMappingTable,
  patchDeviceParams,
  resolveStripHost,
  saveMappingTable,
  type ControlSource,
  type ControlTarget,
  type ControlWrite,
  type ControlWriteHook,
  type Device,
  type MappingMode,
  type MappingRange,
  type MappingTable,
  type Operation,
  type Score,
  type ScoreDevice,
  type ScoreDocument,
  type StorageLike,
} from '@kieranklaassen/live-mix'
import { PLATE_REVERB_DESCRIPTOR, PLATE_REVERB_PARAMS, type PlateReverbParamName } from '@kieranklaassen/live-mix/dsp'

import {
  DEFAULT_MASTER_GAIN,
  MASTER_REVERB,
  PLATE_DEFAULTS,
  PLATE_FEEDBACK_MAX,
  REVERB_PARAMS,
  brushSampleId,
  brushTracksOf,
  brushTrimId,
  channelSampleId,
  masterReverb,
  masterReverbIdHeld,
  masterReverbOf,
  soundStripOwner,
  type ReverbParam,
  type ReverbValues,
} from './arrangement-score'
import type { LiveEngine } from './live-engine'

export { REVERB_PARAMS, type ReverbParam, type ReverbValues }

export type LiveControlId =
  | 'reverb.mix'
  | 'reverb.decay'
  | 'reverb.damping'
  | 'reverb.predelayMs'
  | 'master.gain'
  | 'synth.level'
  | 'synth.pan'
  | 'clips.level'
  | 'clips.pan'
  | 'input.level'
  | 'input.pan'
  | 'input.monitor'

export type LiveControlGroup = 'Reverb' | 'Master' | 'Synth' | 'Clips' | 'Live input'

export interface LiveControlSpec {
  id: LiveControlId
  label: string
  group: LiveControlGroup
  /** Where the control lands in the engine; what a mapping binds to. */
  target: ControlTarget
  /** The knob's range and default, in the control's own units. */
  min: number
  max: number
  default: number
  /**
   * The control's value at the target's normalised 0 and 1. Reversed when the
   * knob runs against the target: monitor on is mute off.
   */
  scale: MappingRange
}

/** Fader range shared by every strip level control (unity = 1). */
export const STRIP_LEVEL_MAX = DEFAULT_LEVEL_MAX
/** The plate's instance id on the surface, which is its id in the arrangement: `{ kind: 'device', device: 'reverb', param }`. */
export const REVERB_DEVICE_ID = MASTER_REVERB
/** Where U27 stored its table; the surface keeps the key and migrates format 1. */
export const MIDI_MAP_STORAGE_KEY = 'ambient-live:midi-map'
/** Where the keys of the computer keyboard that were given a control are kept. */
export const KEY_MAP_STORAGE_KEY = 'ambient-live:key-map'
/**
 * How a device the arrangement does not hold is named on the surface: by the
 * strip it sits on and its place in that strip's chain.
 */
const PLACED_DEVICE = /^@(.+)#(\d+)$/

/** The surface's id for a device on a strip that the arrangement does not hold (the input's effects). */
export function placedDeviceId(strip: string, index: number): string {
  return `@${strip}#${index}`
}

const plate = (
  id: LiveControlId,
  label: string,
  param: PlateReverbParamName,
  max?: number,
): LiveControlSpec => {
  const spec = PLATE_REVERB_PARAMS[param]
  return {
    id,
    label,
    group: 'Reverb',
    target: { kind: 'device', device: REVERB_DEVICE_ID, param },
    min: spec.min,
    max: max ?? spec.max,
    default: spec.default,
    scale: { min: spec.min, max: spec.max },
  }
}

const level = (id: LiveControlId, group: LiveControlGroup, track: string): LiveControlSpec => ({
  id,
  label: 'Level',
  group,
  target: { kind: 'strip', track, control: 'level' },
  min: 0,
  max: STRIP_LEVEL_MAX,
  default: 1,
  scale: { min: 0, max: STRIP_LEVEL_MAX },
})

const pan = (id: LiveControlId, group: LiveControlGroup, track: string): LiveControlSpec => ({
  id,
  label: 'Pan',
  group,
  target: { kind: 'strip', track, control: 'pan' },
  min: -1,
  max: 1,
  default: 0,
  scale: { min: -1, max: 1 },
})

export const LIVE_CONTROLS: readonly LiveControlSpec[] = [
  plate('reverb.mix', 'Mix', 'mix'),
  plate('reverb.decay', 'Decay', 'decay', PLATE_FEEDBACK_MAX),
  plate('reverb.damping', 'Damping', 'damping', PLATE_FEEDBACK_MAX),
  // "Predelay" (no hyphen) so the 9px caps label cannot break across lines.
  plate('reverb.predelayMs', 'Predelay', 'predelayMs'),
  {
    id: 'master.gain',
    label: 'Gain',
    group: 'Master',
    target: { kind: 'master', control: 'level' },
    min: 0,
    max: STRIP_LEVEL_MAX,
    default: DEFAULT_MASTER_GAIN,
    scale: { min: 0, max: STRIP_LEVEL_MAX },
  },
  level('synth.level', 'Synth', 'synth'),
  pan('synth.pan', 'Synth', 'synth'),
  level('clips.level', 'Clips', 'clips'),
  pan('clips.pan', 'Clips', 'clips'),
  level('input.level', 'Live input', 'input'),
  pan('input.pan', 'Live input', 'input'),
  {
    id: 'input.monitor',
    label: 'Hear myself',
    group: 'Live input',
    target: { kind: 'strip', track: 'input', control: 'mute' },
    min: 0,
    max: 1,
    default: 1,
    scale: { min: 1, max: 0 },
  },
]

const BY_ID: ReadonlyMap<LiveControlId, LiveControlSpec> = new Map(
  LIVE_CONTROLS.map((spec) => [spec.id, spec]),
)
const BY_TARGET: ReadonlyMap<string, LiveControlSpec> = new Map(
  LIVE_CONTROLS.map((spec) => [controlTargetKey(spec.target), spec]),
)

export function liveControl(id: LiveControlId): LiveControlSpec {
  return BY_ID.get(id)!
}

/** The control behind a target, if the workstation has one. */
export function liveControlFor(target: ControlTarget): LiveControlSpec | undefined {
  return BY_TARGET.get(controlTargetKey(target))
}

/** U27's string ids → targets, for the stored-table migration; unknown ids drop out. */
export function liveControlTargetFor(id: string): ControlTarget | null {
  return BY_ID.get(id as LiveControlId)?.target ?? null
}

/** Loads `{ format: 1 }` tables written by U27 as the library's format 2. */
export const liveMidiMapMigration = ambientLiveMidiMapMigration(liveControlTargetFor)

export type LiveControlValues = Readonly<Record<LiveControlId, number>>

export function defaultLiveControls(): LiveControlValues {
  const values = {} as Record<LiveControlId, number>
  for (const spec of LIVE_CONTROLS) values[spec.id] = spec.default
  return values
}

export function clampLiveControl(spec: LiveControlSpec, value: number): number {
  if (!Number.isFinite(value)) return spec.default
  return Math.min(spec.max, Math.max(spec.min, value))
}

function clampUnit(value: number): number {
  if (!Number.isFinite(value)) return 0
  return Math.min(1, Math.max(0, value))
}

// Where the arrangement keeps them ------------------------------------------------

const REVERB_CONTROL: Readonly<Record<ReverbParam, LiveControlSpec>> = Object.fromEntries(
  LIVE_CONTROLS.flatMap((spec) =>
    spec.target.kind === 'device' ? [[spec.target.param as ReverbParam, spec] as const] : [],
  ),
) as Record<ReverbParam, LiveControlSpec>

/** The knobs a device of the document stands on: its preset's, with its own over them. */
function platedParams(device: ScoreDevice): Readonly<Record<string, number>> {
  try {
    return patchDeviceParams(PLATE_REVERB_DESCRIPTOR, device)
  } catch {
    // A preset this build's plate does not have: what the device itself names is all there is to read.
    return device.params
  }
}

/**
 * Where the master's plate has its knobs (`masterReverbOf`), as the Reverb
 * controls read them. A piece whose plate was taken off has no reverb of the
 * master's own: Mix reads 0, and the other knobs read where the plate comes
 * in when Mix brings it back.
 */
export function reverbOf(score: Score): ReverbValues {
  const device = masterReverbOf(score)
  if (!device) return { ...PLATE_DEFAULTS, mix: 0 }
  const set = platedParams(device)
  const values = {} as Record<ReverbParam, number>
  for (const param of REVERB_PARAMS) {
    const spec = REVERB_CONTROL[param]
    const value = set[param]
    values[param] = typeof value === 'number' ? clampLiveControl(spec, value) : spec.default
  }
  return values
}

/**
 * The edit that turns one knob of the master's plate, or none when it
 * already stands there. On a piece without the plate, Mix turned up puts the
 * plate back, first on the master and otherwise as a plain piece has it; no
 * other knob has anything to turn there. A plate that is switched off is
 * turned all the same and stays off.
 */
export function reverbOps(score: Score, param: ReverbParam, value: number): Operation[] {
  const next = clampLiveControl(REVERB_CONTROL[param], value)
  const device = masterReverbOf(score)
  if (!device) {
    // Its id on another device: there is no place for the plate to come back to.
    if (param !== 'mix' || next <= 0 || masterReverbIdHeld(score)) return []
    return [
      {
        type: 'device.add',
        owner: MASTER_OWNER,
        device: masterReverb(score, { ...PLATE_DEFAULTS, mix: next }),
        index: 0,
      },
    ]
  }
  if (reverbOf(score)[param] === next) return []
  return [{ type: 'device.setParam', device: device.id, param, value: next }]
}

/** Where the document puts a control. A strip it does not have yet (an older save, before audio) reads as the default. */
export function liveControlOf(score: Score, spec: LiveControlSpec): number {
  const { target } = spec
  switch (target.kind) {
    case 'device':
      return reverbOf(score)[target.param as ReverbParam]
    case 'master':
      return clampLiveControl(spec, score.master.level)
    case 'strip': {
      const strip = findStripHost(score, target.track)?.strip
      if (!strip) return spec.default
      if (target.control === 'mute') return strip.mute ? spec.scale.max : spec.scale.min
      if (target.control === 'level' || target.control === 'pan') {
        return clampLiveControl(spec, strip[target.control])
      }
      return spec.default
    }
    default:
      return spec.default
  }
}

/** Every control as the document has it. */
export function liveControlsOf(score: Score): LiveControlValues {
  const values = {} as Record<LiveControlId, number>
  for (const spec of LIVE_CONTROLS) values[spec.id] = liveControlOf(score, spec)
  return values
}

/**
 * The edit of the document that puts a control at `value`: nothing when it is
 * there already, or when the document has no such strip.
 */
export function liveControlOps(score: Score, id: LiveControlId, value: number): Operation[] {
  const spec = liveControl(id)
  // A switch has two places, and a value between them is the nearer one: asked
  // for as it came, it never equals where the switch is, and an edit that
  // changes nothing would be written and kept as a step to undo.
  const next = isBooleanTarget(spec.target)
    ? liveControlFromUnit(spec, unitFromLiveControl(spec, value))
    : clampLiveControl(spec, value)
  if (liveControlOf(score, spec) === next) return []
  const { target } = spec
  switch (target.kind) {
    case 'device':
      return reverbOps(score, target.param as ReverbParam, next)
    case 'master':
      return [{ type: 'strip.set', owner: MASTER_OWNER, param: 'level', value: next }]
    case 'strip': {
      if (!findStripHost(score, target.track)) return []
      if (target.control === 'mute') {
        // The monitor switch is the strip's mute turned round.
        return [{ type: 'strip.mute', owner: target.track, mute: unitFromLiveControl(spec, next) >= 0.5 }]
      }
      if (target.control === 'level' || target.control === 'pan') {
        return [{ type: 'strip.set', owner: target.track, param: target.control, value: next }]
      }
      return []
    }
    default:
      return []
  }
}

/** The name the history keeps for a turn of a control. */
export function liveControlLabel(id: LiveControlId): string {
  const spec = liveControl(id)
  return `${spec.group} ${spec.label.toLowerCase()}`
}

/** The control's value → the target's normalised position (what `surface.set` takes). */
export function unitFromLiveControl(spec: LiveControlSpec, value: number): number {
  const clamped = clampLiveControl(spec, value)
  return clampUnit((clamped - spec.scale.min) / (spec.scale.max - spec.scale.min))
}

/** The target's normalised position → the control's value; on/off targets snap at 0.5 as the strip does. */
export function liveControlFromUnit(spec: LiveControlSpec, unit: number): number {
  let u = clampUnit(unit)
  if (isBooleanTarget(spec.target)) u = u >= 0.5 ? 1 : 0
  return clampLiveControl(spec, spec.scale.min + u * (spec.scale.max - spec.scale.min))
}

/** The span of the target a controller covers — the knob's range, as a mapping's `output`. */
export function liveControlOutput(spec: LiveControlSpec): MappingRange {
  return { min: unitFromLiveControl(spec, spec.min), max: unitFromLiveControl(spec, spec.max) }
}

/** U27's rule: a pad toggles an on/off control and sets anything else from velocity; a CC sets. */
export function liveControlMode(spec: LiveControlSpec, source: ControlSource): MappingMode {
  return source.kind === 'note' && isBooleanTarget(spec.target) ? 'toggle' : 'set'
}

/** A press has two positions: a pad or a key onto a switch flips it, and a key onto a knob goes between its ends. */
function pressMode(target: ControlTarget, source: ControlSource): MappingMode | null {
  if (isActionTarget(target)) return null
  if (source.kind === 'key') return 'toggle'
  return source.kind === 'note' && isBooleanTarget(target) ? 'toggle' : null
}

/**
 * Give every mapping onto a workstation control the workstation's semantics:
 * the knob's range as its span (decay stops at 0.99, monitor on is mute off)
 * and the mode its source implies. The library keeps a mapping's options
 * across a re-learn; U27 inferred them from the new source every time, so a
 * pad re-learned onto a CC switch sets again. Returns the same table when
 * nothing changed.
 */
export function withLiveControlSemantics(table: MappingTable): MappingTable {
  let changed = false
  const next = table.map((mapping) => {
    const spec = liveControlFor(mapping.target)
    if (!spec) {
      // Any other control of the page: only how a press reads is the workstation's to say.
      const pressed = pressMode(mapping.target, mapping.source)
      if (pressed === null || mapping.mode === pressed) return mapping
      changed = true
      return { ...mapping, mode: pressed }
    }
    const output = liveControlOutput(spec)
    const mode = mapping.source.kind === 'key' ? 'toggle' : liveControlMode(spec, mapping.source)
    if (
      mapping.mode === mode &&
      mapping.output.min === output.min &&
      mapping.output.max === output.max
    ) {
      return mapping
    }
    changed = true
    return { ...mapping, mode, output }
  })
  return changed ? next : table
}

export interface LiveControlSurfaceOptions {
  /** Where the table lives between sessions (`localStorage`); null keeps it for the session. */
  storage?: StorageLike | null
  key?: string
  /** What the page does for an action id (a marker to jump to, a button to press); read at every press. */
  action?: (id: string) => (() => void) | undefined
  /**
   * What every table of this surface is made to be before it is held and
   * saved: the workstation's own reading of a key or a controller unless
   * said otherwise (the voice's map has its own, `voice-map.ts`).
   */
  semantics?: (table: MappingTable) => MappingTable
  /**
   * False when what this surface writes is no step for undo to take and
   * leaves redo alone: a source that never rests (a voice says where it is
   * forty times a second) would fill the history and push every edit made by
   * hand out of it. The value is still an edit of the arrangement: saved with
   * it and shown by the knob. Default true.
   */
  history?: boolean
}

/** The device behind a surface id: one the arrangement holds (the master's plate among them), or one named by its place on a strip. */
function deviceFor(engine: LiveEngine | null, id: string): Device | undefined {
  if (!engine) return undefined
  const placed = PLACED_DEVICE.exec(id)
  if (placed) {
    const [, strip, index] = placed
    // A place on the master is a place among its effects, as its chain is drawn.
    const master = engine.masterEffects
    const inserts = master.name === strip ? master.inserts : resolveStripHost(engine.engine, strip)?.strip.inserts
    return inserts?.[Number(index)]
  }
  try {
    return engine.renderer.device(id)
  } catch {
    // The master's plate, taken off: its controls answer all the same, so that Mix turned up brings it back.
    if (id === REVERB_DEVICE_ID) return absentPlate(engine.arbiter.score)
    // The arrangement has no such device (any more): the mapping waits for it.
    return undefined
  }
}

/**
 * What answers for the master's plate while the graph has none: its knobs
 * where `reverbOf` reads them (Mix at 0 in a piece without it), and nothing
 * to write to. A turn of one is the arrangement's to make (`reverbOps` in
 * `arrangementWriter`), and the surface asks for a device before it hands a
 * turn over. That goes for a plate the piece has and the graph is still
 * making too: a knob swept up from nothing brings the plate back with its
 * first step, and the rest of the sweep is not to be lost while it is made.
 * Nothing where the plate has no place to come back to.
 */
function absentPlate(score: Score): Device | undefined {
  if (!masterReverbOf(score) && masterReverbIdHeld(score)) return undefined
  const absent: Pick<Device, 'params' | 'getParam' | 'setParam'> = {
    params: PLATE_REVERB_PARAMS,
    getParam: (param) => reverbOf(score)[param as ReverbParam],
    setParam: () => {},
  }
  return absent as Device
}

/**
 * What a controller writes is an edit of the arrangement, as the same move on
 * screen is: saved with it, shown by the knob and undone in one step. That
 * goes for a painted sound's strip and an effect's knob, and for the
 * workstation's own controls too: its levels are strips of the document, and
 * its Reverb controls the knobs of the master's plate, an effect of its chain.
 */
function arrangementWriter(live: () => LiveEngine | null, history = true): ControlWriteHook {
  const writers = new WeakMap<LiveEngine, ControlWriteHook>()
  const unkept = history ? {} : { history: false }
  return (write) => {
    const engine = live()
    if (!engine) return false
    const spec = liveControlFor(write.target)
    // Another effect going by the plate's id is written as any effect is: its knob of that name is its own.
    const plated = masterReverbOf(engine.arbiter.score) !== null || !masterReverbIdHeld(engine.arbiter.score)
    if (spec && spec.target.kind === 'device' && plated) {
      // The workstation's own range (Decay stops short of an endless tail), and Mix brings back a plate that was taken off.
      const param = spec.target.param as ReverbParam
      const ops = reverbOps(engine.arbiter.score, param, write.value)
      if (ops.length > 0) {
        engine.arbiter.apply(ops[0], {
          author: CONTROLLER_AUTHOR,
          gesture: write.gesture,
          label: liveControlLabel(spec.id),
          ...unkept,
        })
      }
      return true
    }
    const { target } = write
    const mapped: ControlWrite =
      target.kind === 'strip' ? { ...write, target: { ...target, track: mappedStrip(engine, target.track) } } : write
    if (!history) {
      const op = controlWriteToOperation(engine.arbiter.score, mapped)
      if (!op) return false
      engine.arbiter.apply(op, { author: CONTROLLER_AUTHOR, ...unkept })
      return true
    }
    let writer = writers.get(engine)
    if (!writer) {
      writer = arbitratedControlWriter(engine.arbiter)
      writers.set(engine, writer)
    }
    return writer(mapped)
  }
}

/**
 * The strip a mapping to `track` moves. A painted sound's is the strip of the
 * channel it plays through: its own track's, or the one it shares once its
 * channel is merged with another (`pages/live/channel-merge.ts`). A mapping
 * names the sound's track either way, so it follows the sound through a
 * merge and back out of one.
 */
function mappedStrip(engine: LiveEngine, track: string): string {
  const sampleId = brushSampleId(track)
  return sampleId === null ? track : soundStripOwner(engine.arbiter.score, sampleId)
}

/**
 * The surface every controller writes through. It resolves targets against
 * whatever engine `live()` returns at dispatch time, so it can exist — and
 * hold the stored table — before audio starts; nothing answers until then.
 *
 * Persistence is `loadMappingTable` now and `saveMappingTable` on every edit
 * (what `surface.persist` does), interleaved with the semantics pass: the
 * loaded table is normalised in memory without being written back, so a U27
 * format-1 key is rewritten as format 2 on the first edit, and a save always
 * carries the normalised table.
 */
export function createLiveControlSurface(
  live: () => LiveEngine | null,
  { storage = null, key = MIDI_MAP_STORAGE_KEY, action, semantics = withLiveControlSemantics, history = true }: LiveControlSurfaceOptions = {},
): ControlSurface {
  const migrations = [liveMidiMapMigration]
  const surface = new ControlSurface({
    resolve: {
      strip: (track) => {
        const engine = live()
        return engine ? resolveStripHost(engine.engine, mappedStrip(engine, track))?.strip : undefined
      },
      master: () => live()?.engine.master,
      device: (id) => deviceFor(live(), id),
      ...(action ? { action } : {}),
    },
    write: arrangementWriter(live, history),
    now: () => live()?.currentTime ?? 0,
    migrations,
  })
  const loaded = loadMappingTable(storage, { key, migrations })
  if (loaded.length > 0) surface.replace(semantics(loaded))
  surface.onChange((change) => {
    if (change.type !== 'table') return
    const normalized = semantics(change.table)
    if (normalized !== change.table) {
      // Re-emits with the normalised table; that emission is the one saved.
      surface.replace(normalized)
      return
    }
    saveMappingTable(storage, change.table, { key })
  })
  return surface
}

// Effects that change strip ---------------------------------------------------------

/** The effects of every painted sound's channel: on its own track after the trim, or on the bus of a merged channel. */
function soundEffects(score: Score): ScoreDevice[] {
  return [
    ...brushTracksOf(score).flatMap(({ sampleId, track }) =>
      track.strip.inserts.filter((device) => device.id !== brushTrimId(sampleId)),
    ),
    ...score.groups.filter((group) => channelSampleId(group.id) !== null).flatMap((group) => group.strip.inserts),
  ]
}

/** What tells one effect from another besides its id: its kind, whether it is on, its preset and its knobs. */
function settingsOf({ deviceId, bypass, preset, params }: ScoreDevice): string {
  const knobs = Object.entries(params).sort(([a], [b]) => (a < b ? -1 : a > b ? 1 : 0))
  return JSON.stringify([deviceId, bypass, preset ?? null, knobs])
}

/**
 * The effects of painted sounds that changed strip in one edit, by the id
 * each had: the ids it may have now, likeliest first. Merging two channels
 * of the mix, or splitting one, takes a chain off one strip and puts it on
 * another, and there each effect is a device with an id of its own
 * (`pages/live/channel-merge.ts`); undoing either does the same the other
 * way round. An effect that left the arrangement in the same edit as one of
 * its kind with its settings arrived is that effect, moved.
 *
 * As many arrived as left: each is the one in its place. Fewer arrived (two
 * channels with the same echo merged, and one echo kept): nothing in the
 * arrangement says which of them it was, and nothing can be heard of it
 * either, so each that left may be any that arrived.
 */
export function movedDevices(previous: Score, score: Score): Map<string, readonly string[]> {
  const moved = new Map<string, readonly string[]>()
  const before = soundEffects(previous)
  const after = soundEffects(score)
  if (before.length === 0 || after.length === 0) return moved
  const here = new Set(after.map((device) => device.id))
  const was = new Set(before.map((device) => device.id))
  const arrived = new Map<string, string[]>()
  for (const device of after) {
    if (was.has(device.id)) continue
    const settings = settingsOf(device)
    arrived.set(settings, [...(arrived.get(settings) ?? []), device.id])
  }
  if (arrived.size === 0) return moved
  const left = new Map<string, string[]>()
  for (const device of before) {
    if (here.has(device.id)) continue
    const settings = settingsOf(device)
    left.set(settings, [...(left.get(settings) ?? []), device.id])
  }
  for (const [settings, ids] of left) {
    const now = arrived.get(settings)
    if (!now) continue
    ids.forEach((id, index) => moved.set(id, ids.length === now.length ? [now[index]] : now))
  }
  return moved
}

/**
 * Keeps what a key or a controller is mapped to on an effect that changes
 * strip (`movedDevices`): the mapping names the effect by its id, which a
 * merge or a split of its channel changes, and left alone it would go dead
 * there and wake on whatever effect was given the old id later. A table has
 * one mapping to a knob, so of two that would land on one knob the first
 * does; and a mapping that followed an effect one way goes back the way it
 * came on an undo, where two effects alike come back and either could be it.
 * Opening another piece moves nothing. Returns what stops it.
 */
export function followMovedDevices(document: ScoreDocument, surfaces: readonly ControlSurface[]): () => void {
  // By the id a mapping was moved to, the id it was moved from.
  const cameFrom = new Map<string, string>()
  return document.onChange(({ kind, previous, score }) => {
    if (kind === 'load') return
    const moved = movedDevices(previous, score)
    if (moved.size === 0) return
    for (const surface of surfaces) {
      const { table } = surface
      const named = table.some(({ target }) => target.kind === 'device' && moved.has(target.device))
      if (!named) continue
      const taken = new Set(table.map(({ target }) => controlTargetKey(target)))
      surface.replace(
        table.map((mapping) => {
          const { target } = mapping
          if (target.kind !== 'device') return mapping
          const back = cameFrom.get(target.device)
          const free = [...(moved.get(target.device) ?? [])]
            .sort((a, b) => Number(b === back) - Number(a === back))
            .map((device) => ({ ...target, device }))
            .find((candidate) => !taken.has(controlTargetKey(candidate)))
          if (!free) return mapping
          taken.add(controlTargetKey(free))
          cameFrom.set(free.device, target.device)
          return { ...mapping, target: free }
        }),
      )
    }
  })
}

/** What tells of a write to storage from another tab: the window. */
interface StorageEvents {
  addEventListener(type: 'storage', listener: (event: { key: string | null }) => void): void
  removeEventListener(type: 'storage', listener: (event: { key: string | null }) => void): void
}

/**
 * Keeps a surface's table in step with the other tabs of the app: each
 * writes the whole of its table, so a tab that did not hear of what another
 * mapped would write over it with its next mapping. A storage event comes
 * only from another tab, with the key that was written, or none when
 * everything was cleared. `storage` and `key` are the ones the surface was
 * made with. Returns what stops it.
 */
export function followMapOfOtherTabs(
  surface: ControlSurface,
  events: StorageEvents,
  {
    storage = null,
    key = MIDI_MAP_STORAGE_KEY,
    semantics = withLiveControlSemantics,
  }: Pick<LiveControlSurfaceOptions, 'storage' | 'key' | 'semantics'> = {},
): () => void {
  const heard = (event: { key: string | null }) => {
    // A table that is kept nowhere has no other tab to follow.
    if (!storage || (event.key !== key && event.key !== null)) return
    const loaded = loadMappingTable(storage, { key, migrations: [liveMidiMapMigration] })
    surface.replace(semantics(loaded))
  }
  events.addEventListener('storage', heard)
  return () => events.removeEventListener('storage', heard)
}
