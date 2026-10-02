// The mixer strip's own tools: an EQ and a compressor on every channel, and a
// limiter on the master, each one click on the strip. They are made for
// ambient sound (long, layered, sustained), which ordinary mix tools are not:
//
//   EQ     broad tone controls, and Clear: a slow ear that turns down whatever
//          rings on above the rest once layers and reverbs have built up.
//   Comp   a slow hand on the fader. It rides swells over seconds, is not
//          driven by sub rumble, and leaves a dying tail to die away.
//   Limit  a true-peak ceiling that turns a sustained swell down smoothly
//          first, so a drone leaning on it stays clean.
//
// A tool is an ordinary device of the channel's chain, found there by its
// device id: its knobs are in the Chain view, it can be moved or removed like
// any effect, and on a sound or the master it is saved and undone with the
// arrangement. The strip only adds it, in the place and with the settings
// that fit the channel, and switches it on and off.

import {
  MASTER_OWNER,
  allDevices,
  createPatchDevice,
  findStripHost,
  patchDeviceParams,
  type Author,
  type Device,
  type Score,
  type ScoreDevice,
  type SoundKind,
} from '@kieranklaassen/live-mix'

import { brushTrackName, type EffectChannel, type EffectHost, type LiveEngine } from './live-engine'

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
    deviceId: 'ambient-limiter',
    label: 'Limit',
    name: 'Ambient Limiter',
    does: 'A true-peak ceiling that turns a sustained swell down smoothly, so drones stay clean',
    reading: 'Turning down',
    channels: ['master'],
  },
]

/** The name of the meter each tool's device reports: dB taken off, 0 or below. */
export const STRIP_TOOL_METER = 'reduction'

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
 * sustained is cut as one layer among several.
 */
export function stripToolPreset(
  tool: StripToolId,
  channel: EffectChannel,
  kind: SoundKind | null = null,
): string {
  switch (tool) {
    case 'eq':
      if (channel === 'instrument') return 'Keys'
      if (channel === 'input') return 'Voice'
      if (channel === 'master') return 'Master'
      return kind ? SOUND_EQ[kind] : 'Layer'
    case 'comp':
      if (channel === 'instrument') return 'Keys'
      if (channel === 'input') return 'Mic'
      if (channel === 'master') return 'Glue'
      return 'Level'
    case 'limit':
      return 'Master'
  }
}

/** A tool on a strip: not there, on, or there and switched off (its settings kept). */
export type StripToolState = 'none' | 'on' | 'off'

/** A tool's device among a channel's effects in the graph, if it is there. */
export function findStripTool(target: EffectHost, tool: StripTool): Device | null {
  return target.host.inserts.slice(target.pinned).find((device) => device.id === tool.deviceId) ?? null
}

/** The id the arrangement's document knows a channel's chain by, or null when the chain is not in it. */
function scoreOwner(live: LiveEngine, channel: EffectChannel, sampleId: number | null): string | null {
  if (channel === 'master') return MASTER_OWNER
  if (channel !== 'sound' || sampleId === null) return null
  const owner = brushTrackName(sampleId)
  return findStripHost(live.arbiter.score, owner) ? owner : null
}

function scoreInserts(score: Score, owner: string): readonly ScoreDevice[] {
  if (owner === MASTER_OWNER) return score.master.inserts
  return findStripHost(score, owner)?.strip.inserts ?? []
}

const stateOf = (device: { bypass: boolean } | null | undefined): StripToolState =>
  device ? (device.bypass ? 'off' : 'on') : 'none'

/**
 * Where a channel's tools stand. A sound's and the master's are read from the
 * arrangement, which the graph follows a moment behind; the keys' and the
 * mic's from the graph.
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
        ? stateOf(inserts.find((device) => device.deviceId === tool.deviceId))
        : stateOf(target && findStripTool(target, tool)),
    ]),
  )
}

export interface SetStripTool {
  channel: EffectChannel
  /** For the Sound channel: the sound whose strokes it is on. It needs a track first. */
  sampleId?: number | null
  tool: StripToolId
  on: boolean
  /** What kind of sound a painted sound is, for the settings its EQ starts from. */
  kind?: SoundKind | null
  /** Whose edit it is on the undo history; the person's when left out. */
  author?: Author
}

/**
 * `changed` and `unchanged` say whether anything had to move. `held`: the
 * person has that device in hand, so the arrangement did not take the edit.
 * `unavailable`: the channel has no such tool, the sound no track, or the
 * device is not one this engine can make.
 */
export type SetStripToolOutcome = 'changed' | 'unchanged' | 'held' | 'unavailable'

/** Tools being made for a chain that is not in the document: a second click must not make a second. */
const making = new WeakMap<object, Set<StripToolId>>()

function freshDeviceId(score: Score, deviceId: string): string {
  const taken = new Set(allDevices(score).map((location) => location.device.id))
  let n = 1
  while (taken.has(`${deviceId}-${n}`)) n += 1
  return `${deviceId}-${n}`
}

/** The tools after this one in signal order. */
function laterTools(channel: EffectChannel, tool: StripTool): readonly StripTool[] {
  const tools = stripToolsFor(channel)
  return tools.slice(tools.indexOf(tool) + 1)
}

/**
 * Switches a strip's tool on or off. On adds it when the channel has none
 * yet, set up for the channel; off keeps it and its settings, bypassed. On a
 * sound or the master that is one edit of the arrangement (saved, one undo
 * step); the keys' and the mic's chains are changed on the graph.
 */
export async function setStripTool(
  live: LiveEngine,
  { channel, sampleId = null, tool: toolId, on, kind = null, author }: SetStripTool,
): Promise<SetStripToolOutcome> {
  const tool = stripTool(toolId)
  if (!stripToolsFor(channel).includes(tool)) return 'unavailable'
  const descriptor = live.engine.devices.get(tool.deviceId)
  if (!descriptor) return 'unavailable'
  const params = () =>
    patchDeviceParams(descriptor, {
      deviceId: tool.deviceId,
      preset: stripToolPreset(toolId, channel, kind),
    })

  const owner = scoreOwner(live, channel, sampleId)
  if (owner !== null) {
    const inserts = scoreInserts(live.arbiter.score, owner)
    const there = inserts.find((device) => device.deviceId === tool.deviceId)
    if (there ? there.bypass === !on : !on) return 'unchanged'
    const label = `${tool.name} ${on ? 'on' : 'off'}`
    const later = laterTools(channel, tool).map((next) => next.deviceId)
    const before = inserts.findIndex((device) => later.includes(device.deviceId))
    const { outcome, ticket } = live.arbiter.apply(
      there
        ? { type: 'device.bypass', device: there.id, bypass: !on }
        : {
            type: 'device.add',
            owner,
            // The settings are written out, so a saved arrangement keeps them whatever the preset becomes.
            device: {
              id: freshDeviceId(live.arbiter.score, tool.deviceId),
              deviceId: tool.deviceId,
              params: params(),
              bypass: false,
            },
            ...(before >= 0 ? { index: before } : {}),
          },
      { ...(author !== undefined ? { author } : {}), label },
    )
    // The next edit is its own undo step.
    live.arbiter.endGesture()
    if (outcome !== 'applied') {
      // A deferred write would land when the person lets go, after the caller was told it was not made.
      if (ticket !== undefined) live.arbiter.cancel(ticket)
      return 'held'
    }
    await live.whenRendered()
    return 'changed'
  }

  if (channel === 'sound' || channel === 'master') return 'unavailable'
  const target = live.effectHost(channel)
  if (!target) return 'unavailable'
  const there = findStripTool(target, tool)
  if (there) {
    if (there.bypass === !on) return 'unchanged'
    there.bypass = !on
    return 'changed'
  }
  if (!on) return 'unchanged'
  const inFlight = making.get(target.host) ?? new Set<StripToolId>()
  making.set(target.host, inFlight)
  if (inFlight.has(toolId)) return 'unchanged'
  inFlight.add(toolId)
  try {
    const device = await createPatchDevice(live.engine.devices, live.context, {
      deviceId: tool.deviceId,
      params: params(),
    })
    // In front of the tools after it: those come off and go back on behind it.
    const behind = laterTools(channel, tool)
      .map((next) => findStripTool(target, next))
      .filter((found): found is Device => found !== null)
    const tail = target.host.inserts.slice(
      behind.length > 0 ? Math.min(...behind.map((found) => target.host.inserts.indexOf(found))) : Infinity,
    )
    for (const moved of tail) target.host.removeInsert(moved)
    target.host.addInsert(device)
    for (const moved of tail) target.host.addInsert(moved)
    return 'changed'
  } finally {
    inFlight.delete(toolId)
  }
}
