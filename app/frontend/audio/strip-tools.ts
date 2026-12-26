// The mixer strip's own tools: an EQ and a compressor on every channel, and a
// limiter on the master, each one click on the strip. They are made for
// ambient sound (long, layered, sustained), which ordinary mix tools are not:
//
//   EQ     broad tone controls, and Clear: a slow ear that turns down whatever
//          rings on above the rest once layers and reverbs have built up.
//   Comp   a slow hand on the fader. It rides swells over seconds, is not
//          driven by sub rumble, and leaves a dying tail to die away.
//   Limit  a true-peak ceiling that turns a sustained swell down smoothly
//          first, so a drone leaning on it stays clean, and with Auto gain
//          turns a quiet mix up to that ceiling and holds it there.
//
// A tool is an ordinary device of the channel's chain, found there by its
// device id: its knobs are in the Chain view, it can be moved or removed like
// any effect, and on the keys, a sound or the master it is saved and undone
// with the arrangement. The strip only adds it, in the place and with the
// settings that fit the channel, and switches it on and off.
//
// The master's limiter is the one tool a piece starts with, on, with its Auto
// gain bringing the mix up to a ceiling at -0.3 dB (`arrangement-score.ts`):
// its cell is lit from the first sound, and a click there switches it off
// like any other. A piece saved before Auto gain keeps the limiter it has.

import {
  MASTER_OWNER,
  allDevices,
  createPatchDevice,
  findStripHost,
  patchDeviceParams,
  type Author,
  type Device,
  type Operation,
  type Score,
  type ScoreDevice,
  type SoundKind,
} from '@kieranklaassen/live-mix'

import { INPUT_TRACK, MASTER_LIMITER, SYNTH_TRACK, freshDeviceId, soundStripOwner } from './arrangement-score'
import { deskStripIndex } from './desk-strip'
import { isBassSound } from './factory-sounds'
import type { EffectChannel, EffectHost, LiveEngine } from './live-engine'

export type StripToolId = 'eq' | 'comp' | 'limit'

export interface StripTool {
  id: StripToolId
  /** The registry device behind it. */
  deviceId: string
  /** What the strip's cell says. */
  label: string
  name: string
  /** One line on what it does, for the cell's tooltip and the agent. */
  does: string
  /** What its reading is: how many dB it is taking off right now. */
  reading: string
  /** The channels whose strip has it; left out, every one. */
  channels?: readonly EffectChannel[]
}

/**
 * In signal order: a tool is added in front of the ones after it in this
 * list, and all of them after the channel's other effects, where what reverbs
 * and delays have built up can still be heard and turned down.
 */
export const STRIP_TOOLS: readonly StripTool[] = [
  {
    id: 'eq',
    deviceId: 'ambient-eq',
    label: 'EQ',
    name: 'Ambient EQ',
    does: 'Broad tone, and Clear turns down whatever rings on above the rest as layers stack',
    reading: 'Clear is cutting',
  },
  {
    id: 'comp',
    deviceId: 'ambient-comp',
    label: 'Comp',
    name: 'Ambient Compressor',
    does: 'Rides swells over seconds, ignores sub rumble, lets a tail die away',
    reading: 'Turning down',
  },
  {
    id: 'limit',
    deviceId: MASTER_LIMITER,
    label: 'Limit',
    name: 'Ambient Limiter',
    does: 'A true-peak ceiling that turns a sustained swell down smoothly, and with Auto gain turns a quiet mix up to it',
    reading: 'Turning down',
    channels: ['master'],
  },
]

/** The name of the meter each tool's device reports: dB taken off, 0 or below. */
export const STRIP_TOOL_METER = 'reduction'
/** The meter the limiter reports beside it: what its Auto gain adds now, dB, 0 or above. */
export const LIMITER_LIFT_METER = 'lift'

export function stripTool(id: StripToolId): StripTool {
  return STRIP_TOOLS.find((tool) => tool.id === id)!
}

/** The tools a channel's strip has, in signal order. */
export function stripToolsFor(channel: EffectChannel): readonly StripTool[] {
  return STRIP_TOOLS.filter((tool) => !tool.channels || tool.channels.includes(channel))
}

/** The EQ a painted sound starts from, by what kind of sound it is. */
const SOUND_EQ: Record<SoundKind, string> = {
  drone: 'Drone',
  texture: 'Texture',
  pad: 'Layer',
  melodic: 'Layer',
  oneshot: 'Open',
  beat: 'Open',
}

/**
 * The device preset a tool starts from on a channel. A sound's EQ goes by its
 * kind: a drone keeps its weight, a texture loses its rumble, anything else
 * sustained is cut as one layer among several. A sound written wholly in the
 * bass (`sampleId` says which sound it is) is no layer over a bass: the cut
 * that clears a layer, at 90 Hz, is over its fundamentals, so it keeps its
 * weight as a drone does.
 */
export function stripToolPreset(
  tool: StripToolId,
  channel: EffectChannel,
  kind: SoundKind | null = null,
  sampleId: number | null = null,
): string {
  switch (tool) {
    case 'eq': {
      if (channel === 'instrument') return 'Keys'
      if (channel === 'input') return 'Voice'
      if (channel === 'master') return 'Master'
      const preset = kind ? SOUND_EQ[kind] : 'Layer'
      return preset === 'Layer' && sampleId !== null && isBassSound(sampleId) ? 'Drone' : preset
    }
    case 'comp':
      if (channel === 'instrument') return 'Keys'
      if (channel === 'input') return 'Mic'
      if (channel === 'master') return 'Glue'
      return 'Level'
    case 'limit':
      // Auto gain on, a ceiling at -0.3 dB: what a new piece starts with.
      return 'Full level'
  }
}

/** A tool on a strip: not there, on, or there and switched off (its settings kept). */
export type StripToolState = 'none' | 'on' | 'off'

/**
 * Which of a chain's devices a tool's cell stands for: the first of its kind,
 * and for the limiter the last, the one the mix leaves through. That is the
 * limiter the piece's Auto gain and an export go by (`masterLimiterOf`).
 */
function toolAmong<Item>(devices: readonly Item[], tool: StripTool, kindOf: (device: Item) => string): Item | null {
  const ofKind = devices.filter((device) => kindOf(device) === tool.deviceId)
  return (tool.id === 'limit' ? ofKind[ofKind.length - 1] : ofKind[0]) ?? null
}

/** A tool's device among a channel's own effects as the graph has them, if it is there. */
export function stripToolDevice(devices: readonly Device[], tool: StripTool): Device | null {
  return toolAmong(devices, tool, (device) => device.id)
}

/** A tool's device among a channel's effects in the graph, if it is there. */
export function findStripTool(target: EffectHost, tool: StripTool): Device | null {
  return stripToolDevice(target.host.inserts.slice(target.pinned), tool)
}

/** A tool's device among a chain's effects in the arrangement, if it is there. */
function scoreStripTool(inserts: readonly ScoreDevice[], tool: StripTool): ScoreDevice | null {
  return toolAmong(inserts, tool, (device) => device.deviceId)
}

/** The id the arrangement's document knows a channel's chain by, or null when the chain is not in it. */
function scoreOwner(live: LiveEngine, channel: EffectChannel, sampleId: number | null): string | null {
  if (channel === 'master') return MASTER_OWNER
  if (channel === 'sound' && sampleId === null) return null
  const owner =
    channel === 'instrument'
      ? SYNTH_TRACK
      : channel === 'input'
        ? INPUT_TRACK
        : soundStripOwner(live.arbiter.score, sampleId!)
  return findStripHost(live.arbiter.score, owner) ? owner : null
}

function scoreInserts(score: Score, owner: string): readonly ScoreDevice[] {
  if (owner === MASTER_OWNER) return score.master.inserts
  return findStripHost(score, owner)?.strip.inserts ?? []
}

const stateOf = (device: { bypass: boolean } | null | undefined): StripToolState =>
  device ? (device.bypass ? 'off' : 'on') : 'none'

/**
 * Where a channel's tools stand: read from the arrangement, which the graph
 * follows a moment behind (from the graph for a chain the arrangement does
 * not hold).
 */
export function stripToolStates(
  live: LiveEngine,
  channel: EffectChannel,
  sampleId: number | null = null,
): Partial<Record<StripToolId, StripToolState>> {
  const owner = scoreOwner(live, channel, sampleId)
  const inserts = owner === null ? null : scoreInserts(live.arbiter.score, owner)
  const target = inserts ? null : live.effectHost(channel, sampleId)
  return Object.fromEntries(
    stripToolsFor(channel).map((tool) => [
      tool.id,
      inserts
        ? stateOf(scoreStripTool(inserts, tool))
        : stateOf(target && findStripTool(target, tool)),
    ]),
  )
}

export interface SetStripTools {
  channel: EffectChannel
  /** For the Sound channel: the sound whose strokes it is on. It needs a track first. */
  sampleId?: number | null
  /** The tools to switch, each on (true) or bypassed (false); a tool left out stays as it is. */
  tools: Partial<Record<StripToolId, boolean>>
  /** What kind of sound a painted sound is, for the settings its EQ starts from. */
  kind?: SoundKind | null
  /** Whose edit it is on the undo history; the person's when left out. */
  author?: Author
}

export interface SetStripTool extends Omit<SetStripTools, 'tools'> {
  tool: StripToolId
  on: boolean
}

/**
 * `changed` and `unchanged` say whether anything had to move. `held`: the
 * person has that chain in hand, so the arrangement did not take the edit.
 * `unavailable`: the channel has no such tool, the sound no track, or the
 * device is not one this engine can make. Either way nothing was changed.
 */
export type SetStripToolOutcome = 'changed' | 'unchanged' | 'held' | 'unavailable'

/** Tools being made for a chain that is not in the document: a second click must not make a second. */
const making = new WeakMap<object, Set<StripToolId>>()

/** The device ids of the tools after this one in signal order. */
function laterTools(channel: EffectChannel, tool: StripTool): readonly string[] {
  const tools = stripToolsFor(channel)
  return tools.slice(tools.indexOf(tool) + 1).map((next) => next.deviceId)
}

/** A strip tool that was written into the arrangement and whose device could not be made: said, with the undo that takes it out. */
export class StripToolUnmade extends Error {
  constructor(tool: string) {
    super(`${tool} could not be loaded here, so it makes no sound. Undo takes it out of the piece.`)
    this.name = 'StripToolUnmade'
  }
}

/**
 * Switches a strip's tools on or off, all of them or none. On adds a tool
 * when the channel has none yet, set up for the channel; off keeps it and its
 * settings, bypassed. The whole call is one edit of the arrangement (saved,
 * one undo step); a chain the arrangement does not hold is changed on the
 * graph, once every device it needs has been made. Throws `StripToolUnmade`
 * when a tool is written into the arrangement and its device could not be made.
 */
export async function setStripTools(
  live: LiveEngine,
  { channel, sampleId = null, tools: wanted, kind = null, author }: SetStripTools,
): Promise<SetStripToolOutcome> {
  // In signal order, so each tool finds the ones before it already in place.
  const asked = STRIP_TOOLS.filter((tool) => wanted[tool.id] !== undefined)
  const available = stripToolsFor(channel)
  if (asked.some((tool) => !available.includes(tool))) return 'unavailable'
  if (asked.some((tool) => !live.engine.devices.get(tool.deviceId))) return 'unavailable'
  const params = (tool: StripTool) =>
    patchDeviceParams(live.engine.devices.get(tool.deviceId)!, {
      deviceId: tool.deviceId,
      preset: stripToolPreset(tool.id, channel, kind, sampleId),
    })

  const owner = scoreOwner(live, channel, sampleId)
  if (owner !== null) {
    const inserts = scoreInserts(live.arbiter.score, owner)
    // The chain as it will stand after the edits before this one.
    const chain = inserts.map((device) => device.deviceId)
    const endsInDesk = deskStripIndex(live.arbiter.score, owner) !== undefined
    const ops: Operation[] = []
    const labels: string[] = []
    // The tools this call adds, each under the id the arrangement will know it by.
    const added: { id: string; tool: StripTool }[] = []
    for (const tool of asked) {
      const on = wanted[tool.id]!
      const there = scoreStripTool(inserts, tool)
      if (there ? there.bypass === !on : !on) continue
      labels.push(`${tool.name} ${on ? 'on' : 'off'}`)
      if (there) {
        ops.push({ type: 'device.bypass', device: there.id, bypass: !on })
        continue
      }
      const later = laterTools(channel, tool)
      const behind = chain.findIndex((deviceId) => later.includes(deviceId))
      // In front of the strip of a desk the mix is on, which ends the channel's chain.
      const before = behind >= 0 || !endsInDesk ? behind : chain.length - 1
      chain.splice(before >= 0 ? before : chain.length, 0, tool.deviceId)
      const id = freshDeviceId(live.arbiter.score, tool.deviceId)
      added.push({ id, tool })
      ops.push({
        type: 'device.add',
        owner,
        // The settings are written out, so a saved arrangement keeps them whatever the preset becomes.
        device: {
          id,
          deviceId: tool.deviceId,
          params: params(tool),
          bypass: false,
        },
        ...(before >= 0 ? { index: before } : {}),
      })
    }
    if (ops.length === 0) return 'unchanged'
    const label = labels.join(', ')
    const { outcome, ticket } = live.arbiter.apply(
      ops.length === 1 ? ops[0] : { type: 'batch', ops, label },
      { ...(author !== undefined ? { author } : {}), label },
    )
    // The next edit is its own undo step; with nothing written, the drag that kept it out goes on as one.
    if (outcome === 'applied') live.arbiter.endGesture()
    if (outcome !== 'applied') {
      // A deferred write would land when the person lets go, after the caller was told it was not made.
      if (ticket !== undefined) live.arbiter.cancel(ticket)
      return 'held'
    }
    await live.whenRendered()
    // The engine only logs a device it could not make. One written here that is still in the
    // arrangement and not in the graph is said, as `addEffect` says it: the piece holds a tool
    // that makes no sound, and a second press would find it there and change nothing.
    const unmade = added.find(
      ({ id }) => allDevices(live.arbiter.score).some((location) => location.device.id === id) && !live.deviceInGraph(id),
    )
    if (unmade) throw new StripToolUnmade(unmade.tool.name)
    return 'changed'
  }

  if (channel === 'sound' || channel === 'master') return 'unavailable'
  const target = live.effectHost(channel)
  if (!target) return 'unavailable'
  const inFlight = making.get(target.host) ?? new Set<StripToolId>()
  making.set(target.host, inFlight)
  // Make every device the call needs before the chain is touched: a device
  // that cannot be made then leaves the chain as it was.
  const toMake = asked.filter(
    (tool) => wanted[tool.id] && !findStripTool(target, tool) && !inFlight.has(tool.id),
  )
  for (const tool of toMake) inFlight.add(tool.id)
  let made: Device[]
  try {
    made = await Promise.all(
      toMake.map((tool) =>
        createPatchDevice(live.engine.devices, live.context, { deviceId: tool.deviceId, params: params(tool) }),
      ),
    )
  } finally {
    for (const tool of toMake) inFlight.delete(tool.id)
  }
  let changed = false
  for (const tool of asked) {
    const on = wanted[tool.id]!
    const there = findStripTool(target, tool)
    if (there) {
      if (there.bypass === on) {
        there.bypass = !on
        changed = true
      }
      continue
    }
    const device = made[toMake.indexOf(tool)]
    if (!device) continue
    // In front of the tools after it: those come off and go back on behind it.
    const later = laterTools(channel, tool)
    const own = target.host.inserts.slice(target.pinned)
    const first = own.findIndex((found) => later.includes(found.id))
    const tail = first >= 0 ? own.slice(first) : []
    for (const moved of tail) target.host.removeInsert(moved)
    target.host.addInsert(device)
    for (const moved of tail) target.host.addInsert(moved)
    changed = true
  }
  return changed ? 'changed' : 'unchanged'
}

/** Switches one tool: what a click on its cell does. */
export function setStripTool(
  live: LiveEngine,
  { tool, on, ...rest }: SetStripTool,
): Promise<SetStripToolOutcome> {
  return setStripTools(live, { ...rest, tools: { [tool]: on } })
}
