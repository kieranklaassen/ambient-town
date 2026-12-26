// Where a new piece starts.
//
// A new piece is not the same piece every time. It is given a space to sit
// in, drawn from the reverbs the app has and from a small one to a large one;
// the Master's EQ and compressor, on and set gently, in front of the limiter;
// a key; and a seed. None of it is more than a place to begin: every part is
// an ordinary setting of the piece, changed where it always was (the
// Master's chain, the Key cell, the Seed field), saved with the piece and
// undone like anything else.
//
// What was drawn is kept in the document's `meta.start`, so the field can say
// what the piece started on, a press can draw again or go back to a plain
// start, and a piece nobody has changed since it was drawn can be told from
// one that was worked on (`isUntouchedStart`): the first is drawn again the
// next time the app opens, the second is left as it is.
//
// The plate is the reverb a plain piece has: the first effect of the
// master's chain (`MASTER_REVERB` in `arrangement-score.ts`). A draw of the
// plate sets its knobs, and puts it back where the piece has none. A draw of
// any other reverb puts that one on the master's chain, in front of the EQ,
// and takes the plate off, so there is one reverb and not two.
//
// In the desktop app the draw can also land on a hosted plug-in reverb
// (`StartPlugin`): only ones the page has loaded once and found a Mix
// parameter on, so it never goes in fully wet. A piece that names one plays
// without it where the plug-in is missing, as any hosted effect does.
//
// Every space is held to what the factory chains are (`patch-meter.ts`,
// `piece-start.test.ts` renders them all): nothing here makes a new piece
// loud. Pure: no React, no AudioContext, no window.

import {
  MASTER_OWNER,
  ScoreDocument,
  patchDeviceParams,
  type JsonObject,
  type JsonValue,
  type Operation,
  type Patch,
  type Score,
  type ScoreDevice,
} from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import { nativeDeviceId } from '@kieranklaassen/live-mix/native'

import {
  KEY_META,
  LIMITER_AUTO_GAIN,
  MASTER_LIMITER,
  MASTER_LIMITER_PARAMS,
  MASTER_REVERB_DEVICE,
  PLATE_DEFAULTS,
  REVERB_META,
  REVERB_PARAMS,
  createArrangementScore,
  masterReverb,
  masterReverbIdHeld,
  masterReverbOf,
  mixUpgradeOps,
  takenDeviceIds,
  type ReverbValues,
} from './arrangement-score'
import { deskSumsAhead } from './desk-strip'
import { reverbOf } from './live-controls'
import { withCurrentSettings } from './device-versions'
import { withPanOfToday } from './one-channel'
import { SEED_MAX, SEED_MIN, clampSeed, seedOf } from './passes'
import { startChance } from './start-chance'
import { NOTE_NAMES, SCALES, scaleLockFrom, type ScaleId, type ScaleLock } from './play-tools'

/** The entry of the arrangement's `meta` that holds what the piece started on. */
export const START_META = 'start'

/** The id of the space that is the master's own plate. */
export const PLATE_SPACE = 'plate'
/** The id a start has for its space when that is a hosted plug-in. */
export const PLUGIN_SPACE = 'plugin'

type Params = Readonly<Record<string, number>>

/** A reverb a piece can start in, from its smallest setting to its largest. */
export interface StartSpace {
  id: string
  /** What the field calls it. */
  name: string
  /** The registry device, or null for the master's own plate. */
  deviceId: string | null
  /** How often it comes up beside the others. */
  weight: number
  /** Its settings at size 0 and at size 1; a size between is between them. */
  small: Params
  large: Params
  /** Settings that are a time or a frequency: they move by ratio, the way they are heard. */
  ratio?: readonly string[]
  /** Settings that are a choice: the nearer end's, never a value between. */
  steps?: readonly string[]
}

/**
 * The spaces, the plain ones first and coming up more often. Mix stays at or
 * under 0.42 everywhere: the reverb is on the whole mix, and what is painted
 * has to stay in front of it.
 */
export const START_SPACES: readonly StartSpace[] = [
  {
    id: PLATE_SPACE,
    name: 'Plate',
    deviceId: null,
    weight: 3,
    small: { mix: 0.25, decay: 0.45, damping: 0.5, predelayMs: 10 },
    large: { mix: 0.4, decay: 0.9, damping: 0.2, predelayMs: 40 },
  },
  {
    id: 'hall',
    name: 'Hall',
    deviceId: 'hall-reverb',
    weight: 3,
    small: { preDelay: 30, lowDecay: 1.5, midDecay: 1.2, damping: 5000, mix: 0.25 },
    large: { preDelay: 80, lowDecay: 7, midDecay: 6, damping: 3500, mix: 0.42 },
    ratio: ['lowDecay', 'midDecay', 'damping'],
  },
  {
    id: 'wash',
    name: 'Wash',
    deviceId: 'ether-reverb',
    weight: 2,
    // A Freeverb: with its room at the top (size and decay together) its combs
    // ring up on single low notes, 9 dB over the plain start on a held pad in
    // an unlucky key. The largest setting stays under that, and is mixed in
    // less than the small one.
    small: { mix: 0.25, decay: 1.2, damping: 0.55, predelayMs: 10, size: 0.3 },
    large: { mix: 0.2, decay: 8, damping: 0.25, predelayMs: 40, size: 0.78 },
    ratio: ['decay'],
  },
  {
    id: 'tides',
    name: 'Tides',
    deviceId: 'fdn-reverb',
    weight: 2,
    small: { mix: 0.28, decay: 1.2, damping: 0.5, size: 0.7, breathDepth: 0 },
    large: { mix: 0.42, decay: 8, damping: 0.35, size: 1.4, breathDepth: 0.2 },
    ratio: ['decay'],
  },
  {
    id: 'expanse',
    name: 'Expanse',
    deviceId: 'expanse',
    weight: 2,
    small: { mix: 0.28, size: 0.2, decay: 2, density: 0.9, modDepth: 0.3, modRate: 0.6, lowCut: 100, highCut: 5000 },
    large: { mix: 0.4, size: 0.85, decay: 20, density: 0.9, modDepth: 0.5, modRate: 0.25, lowCut: 70, highCut: 6500 },
    ratio: ['decay', 'modRate', 'lowCut', 'highCut'],
  },
  {
    id: 'shimmer',
    name: 'Shimmer',
    deviceId: 'shimmer',
    weight: 1,
    small: { mix: 0.25, decay: 4, shimmer: 0.15, interval: 0, size: 0.4, tone: 6000, modulation: 0.3, predelay: 15 },
    large: { mix: 0.3, decay: 14, shimmer: 0.3, interval: 0, size: 0.85, tone: 4800, modulation: 0.3, predelay: 40 },
    ratio: ['decay', 'tone'],
    steps: ['interval'],
  },
  {
    id: 'bloom',
    name: 'Bloom',
    deviceId: 'bloom-reverb',
    weight: 1,
    small: { bloom: 0.2, direction: 0, season: 1, decay: 3, seed: 0, mix: 0.3, interval: 1, width: 0.5 },
    large: { bloom: 0.5, direction: 0, season: 1, decay: 12, seed: 0, mix: 0.42, interval: 1, width: 0.65 },
    ratio: ['decay'],
    steps: ['direction', 'season', 'seed', 'interval'],
  },
  {
    id: 'choir',
    name: 'Choir',
    deviceId: 'vowel-reverb',
    weight: 1,
    small: { vowel: 0.4, resonance: 0.45, voice: 0.4, motion: 0.3, decay: 3, size: 0.35, preDelay: 10, highCut: 10000, mix: 0.25 },
    large: { vowel: 0.4, resonance: 0.45, voice: 0.4, motion: 0.3, decay: 14, size: 0.95, preDelay: 40, highCut: 7000, mix: 0.4 },
    ratio: ['decay', 'highCut'],
  },
  {
    id: 'cavern',
    name: 'Cavern',
    deviceId: 'swarm-reverb',
    weight: 1,
    small: { length: 0.2, blur: 0.5, feedback: 0.45, highCut: 6500, mix: 0.25 },
    large: { length: 0.9, blur: 0.85, feedback: 0.8, highCut: 4000, mix: 0.38 },
    ratio: ['length', 'highCut'],
  },
  {
    id: 'spring',
    name: 'Spring',
    deviceId: 'spring-reverb',
    weight: 1,
    small: { mix: 0.2, decay: 1.6, tension: 0.5, springs: 1, tone: 3200, drip: 0.25, drive: 0.1 },
    large: { mix: 0.32, decay: 4.5, tension: 0.5, springs: 2, tone: 3200, drip: 0.25, drive: 0.1 },
    ratio: ['decay'],
    steps: ['springs'],
  },
]

export function startSpace(id: string): StartSpace | null {
  return START_SPACES.find((space) => space.id === id) ?? null
}

/** A size kept from 0 to 1, to two decimals: what is saved is what is shown. */
export function clampSize(size: number): number {
  if (!Number.isFinite(size)) return 0.5
  return Math.round(Math.min(1, Math.max(0, size)) * 100) / 100
}

/** What a size is called. */
export function sizeWord(size: number): 'small' | 'medium' | 'large' {
  return size < 1 / 3 ? 'small' : size < 2 / 3 ? 'medium' : 'large'
}

const round = (value: number): number => Number(value.toPrecision(4))

/** A space's settings at a size. */
export function spaceParams(space: StartSpace, size: number): Record<string, number> {
  const at = clampSize(size)
  const params: Record<string, number> = {}
  for (const [name, small] of Object.entries(space.small)) {
    const large = space.large[name] ?? small
    if (space.steps?.includes(name)) params[name] = at < 0.5 ? small : large
    else if (space.ratio?.includes(name) && small > 0 && large > 0) {
      params[name] = round(small * (large / small) ** at)
    } else params[name] = round(small + (large - small) * at)
  }
  return params
}

/**
 * A hosted plug-in reverb the draw may land on: one the page has loaded and
 * found a Mix parameter on. Without that parameter a plug-in is never drawn,
 * because nothing else says how wet it would go on.
 */
export interface StartPlugin {
  /** The host's id for the plug-in. */
  id: string
  name: string
  /** The key of its Mix parameter in the device's table. */
  mixParam: string
}

/** How much of a hosted reverb is mixed in, at size 0 and at size 1, of the plug-in's own 0..1. */
export const PLUGIN_MIX = { small: 0.2, large: 0.36 }
/** How often the draw lands on a hosted reverb where there is one. */
export const PLUGIN_CHANCE = 0.25

/** What a piece started on. */
export interface PieceStart {
  /** The id of a `START_SPACES` entry, or `PLUGIN_SPACE`. */
  space: string
  /** 0 is the space at its smallest, 1 at its largest. */
  size: number
  key: ScaleLock
  seed: number
  /** The plug-in, when the space is a hosted one. */
  plugin?: StartPlugin
}

/** The keys a draw picks among: the seven-note modes more often than the five-note scales. */
const START_SCALES: readonly { scale: ScaleId; weight: number }[] = [
  { scale: 'major', weight: 3 },
  { scale: 'minor', weight: 3 },
  { scale: 'dorian', weight: 2 },
  { scale: 'lydian', weight: 2 },
  { scale: 'mixolydian', weight: 1 },
  { scale: 'major-pentatonic', weight: 1 },
  { scale: 'minor-pentatonic', weight: 1 },
]

function pick<T extends { weight: number }>(from: readonly T[], random: () => number): T {
  const total = from.reduce((sum, entry) => sum + entry.weight, 0)
  let at = random() * total
  for (const entry of from) {
    at -= entry.weight
    if (at < 0) return entry
  }
  return from[from.length - 1]
}

export interface DrawOptions {
  /** The hosted reverbs that are here to be drawn. */
  plugins?: readonly StartPlugin[]
  /** A space to land on, by id: the draw picks only its size. */
  space?: string
  /** The start before this one: the draw lands on another space than its, so a press is always heard. */
  after?: PieceStart | null
}

/**
 * Another start. `random` gives numbers from 0 up to 1, as `Math.random`
 * does: this draw is not from the piece's seed, because it is what picks it.
 */
export function drawStart(random: () => number = Math.random, options: DrawOptions = {}): PieceStart {
  const plugins = options.plugins ?? []
  const size = clampSize(random())
  const key: ScaleLock = {
    root: Math.min(11, Math.floor(random() * 12)),
    scale: pick(START_SCALES, random).scale,
  }
  const seed = SEED_MIN + Math.min(SEED_MAX - SEED_MIN, Math.floor(random() * (SEED_MAX - SEED_MIN + 1)))
  const asked = options.space === undefined ? null : startSpace(options.space)
  if (asked) return { space: asked.id, size, key, seed }
  const before = options.after ?? null
  // Drawn whether or not it is used, so the numbers after it do not depend on what is installed.
  const hosted = random() < PLUGIN_CHANCE
  const apart = plugins.filter((plugin) => plugin.id !== before?.plugin?.id)
  // Asked for by name, a hosted reverb is landed on like any named space: the one the piece
  // has, where there is no other.
  const others = options.space === PLUGIN_SPACE && apart.length === 0 ? plugins : apart
  if ((hosted || options.space === PLUGIN_SPACE) && others.length > 0) {
    const plugin = others[Math.min(others.length - 1, Math.floor(random() * others.length))]
    return { space: PLUGIN_SPACE, size, key, seed, plugin: { ...plugin } }
  }
  const spaces = START_SPACES.filter((space) => space.id !== before?.space)
  return { space: pick(spaces, random).id, size, key, seed }
}

// In the document ---------------------------------------------------------------------

function isObject(json: JsonValue | undefined): json is JsonObject {
  return typeof json === 'object' && json !== null && !Array.isArray(json)
}

function pluginFrom(json: JsonValue | undefined): StartPlugin | null {
  if (!isObject(json)) return null
  const { id, name, mixParam } = json
  if (typeof id !== 'string' || typeof name !== 'string' || typeof mixParam !== 'string') return null
  return { id, name, mixParam }
}

/** A start read from its `meta` entry; null for anything that is not one. */
export function readStart(entry: JsonValue | undefined): PieceStart | null {
  if (!isObject(entry) || typeof entry.space !== 'string') return null
  const plugin = pluginFrom(entry.plugin)
  if (entry.space === PLUGIN_SPACE ? !plugin : !startSpace(entry.space)) return null
  return {
    space: entry.space,
    size: clampSize(typeof entry.size === 'number' ? entry.size : 0.5),
    key: scaleLockFrom(entry.key),
    seed: clampSeed(typeof entry.seed === 'number' ? entry.seed : SEED_MIN),
    ...(entry.space === PLUGIN_SPACE && plugin ? { plugin } : {}),
  }
}

/** What the piece started on, or null for one that was not given a start or was put back to a plain one. */
export function startOf(score: Score): PieceStart | null {
  return readStart(score.meta?.[START_META])
}

function startJson(start: PieceStart, device: string | null): JsonObject {
  return {
    space: start.space,
    size: clampSize(start.size),
    key: { root: start.key.root, scale: start.key.scale },
    seed: start.seed,
    ...(start.plugin ? { plugin: { ...start.plugin } } : {}),
    // The reverb the draw put on the master's chain: what the next draw takes off again.
    ...(device ? { device } : {}),
  }
}

/** The reverb a start put on the master's chain, while it is still there. */
export function startDeviceOf(score: Score): ScoreDevice | null {
  const entry = score.meta?.[START_META]
  if (!isObject(entry) || typeof entry.device !== 'string') return null
  return score.master.inserts.find((device) => device.id === entry.device) ?? null
}

/**
 * The edits that leave the master with its plate on these knobs: turned
 * where the piece has one (and switched on), put first in the chain where it
 * has none (behind the sum of a desk). Nothing for a plate that stands so already, and nothing where
 * another device has the plate's id: a plate under any other id would not be
 * the master's own, and the next start would add one more.
 */
function plateOps(score: Score, knobs: ReverbValues): Operation[] {
  const plate = masterReverbOf(score)
  if (!plate) {
    if (masterReverbIdHeld(score)) return []
    return [{ type: 'device.add', owner: MASTER_OWNER, device: masterReverb(score, knobs), index: deskSumsAhead(score) }]
  }
  const ops: Operation[] = []
  const stands = reverbOf(score)
  if (REVERB_PARAMS.some((param) => stands[param] !== knobs[param])) {
    ops.push({ type: 'device.setParams', device: plate.id, params: { ...knobs } })
  }
  if (plate.bypass) ops.push({ type: 'device.bypass', device: plate.id, bypass: false })
  return ops
}

/** The Master's tools a start switches on, in signal order, and the device preset each is set to. */
export const START_TOOLS: readonly { deviceId: string; preset: string }[] = [
  { deviceId: 'ambient-eq', preset: 'Master' },
  { deviceId: 'ambient-comp', preset: 'Glue' },
]

/** A tool's settings written out, so a saved piece keeps them whatever the preset becomes. */
export function startToolParams(deviceId: string, preset: string): Record<string, number> {
  const descriptor = STOCK_WASM_DEVICES.find((device) => device.id === deviceId)
  return descriptor ? patchDeviceParams(descriptor, { deviceId, preset }) : {}
}

/** The device a start's space is on the master's chain, or null when the space is the plate. */
function spaceDevice(start: PieceStart): Pick<ScoreDevice, 'deviceId' | 'params'> | null {
  if (start.plugin) {
    const { small, large } = PLUGIN_MIX
    const mix = round(small + (large - small) * clampSize(start.size))
    return { deviceId: nativeDeviceId(start.plugin.id), params: { [start.plugin.mixParam]: mix } }
  }
  const space = startSpace(start.space)
  if (!space || space.deviceId === null) return null
  return { deviceId: space.deviceId, params: spaceParams(space, start.size) }
}

export interface StartOpsOptions {
  /** Leave the key and the seed as they are: a piece with strokes on it changes its space only. */
  spaceOnly?: boolean
}

/** An instance id nothing in `score` has or still names (`takenDeviceIds`), nor any device these edits have already made. */
function freshId(score: Score, deviceId: string, taken: Set<string>): string {
  const used = new Set([...takenDeviceIds(score), ...taken])
  let n = 1
  while (used.has(`${deviceId}-${n}`)) n += 1
  taken.add(`${deviceId}-${n}`)
  return `${deviceId}-${n}`
}

/**
 * The edits that put a piece on a start: its space in place of the one the
 * last start gave it, the Master's EQ and compressor where it has none, the
 * key and the seed. Effects somebody put on the master themselves are left
 * alone, and so is a tool that is there already, on or off.
 */
export function startOps(score: Score, start: PieceStart, options: StartOpsOptions = {}): Operation[] {
  const ops: Operation[] = []
  const inserts = score.master.inserts
  const old = startDeviceOf(score)
  const device = spaceDevice(start)
  // Another reverb than the plate is the piece's one reverb: the plate comes off.
  const plate = device ? masterReverbOf(score) : null
  // The chain as it will stand, by registry id, to find where things go.
  const staying = inserts.filter((insert) => insert !== old && insert !== plate)
  const chain = staying.map((insert) => insert.deviceId)
  const taken = new Set<string>()
  if (old) ops.push({ type: 'device.remove', id: old.id })
  if (plate && plate !== old) ops.push({ type: 'device.remove', id: plate.id })

  const tools = START_TOOLS.map((tool) => tool.deviceId)
  const firstTool = () => {
    const at = chain.findIndex((deviceId) => tools.includes(deviceId) || deviceId === MASTER_LIMITER)
    return at >= 0 ? at : chain.length
  }

  let added: string | null = null
  if (device) {
    // Where the last one stood, or else in front of the Master's tools: what a reverb builds up can still be turned down.
    const index = old ? staying.filter((insert) => inserts.indexOf(insert) < inserts.indexOf(old)).length : firstTool()
    added = freshId(score, device.deviceId, taken)
    chain.splice(index, 0, device.deviceId)
    ops.push({
      type: 'device.add',
      owner: MASTER_OWNER,
      device: { id: added, deviceId: device.deviceId, params: { ...device.params }, bypass: false },
      index,
    })
  } else {
    const space = startSpace(start.space)
    const knobs = { ...PLATE_DEFAULTS, ...(space ? spaceParams(space, start.size) : {}) }
    const plated = plateOps(score, knobs)
    // A plate put back is first in the chain, behind the sum of a desk the mix is on.
    if (plated.some((op) => op.type === 'device.add')) chain.splice(deskSumsAhead(score), 0, MASTER_REVERB_DEVICE)
    ops.push(...plated)
  }

  // A piece with no start yet (a plain one, or one put back to plain) is
  // given all of a start, its tools switched on. On a piece that has one the
  // tools are the person's by now: one they switched off stays off.
  const first = startOf(score) === null
  for (const [order, tool] of START_TOOLS.entries()) {
    if (chain.includes(tool.deviceId)) {
      const there = inserts.find((device) => device.deviceId === tool.deviceId)
      if (first && there?.bypass) ops.push({ type: 'device.bypass', device: there.id, bypass: false })
      continue
    }
    // In front of the tools after it, and of the limiter.
    const later = [...tools.slice(order + 1), MASTER_LIMITER]
    const before = chain.findIndex((deviceId) => later.includes(deviceId))
    const index = before >= 0 ? before : chain.length
    chain.splice(index, 0, tool.deviceId)
    ops.push({
      type: 'device.add',
      owner: MASTER_OWNER,
      device: {
        id: freshId(score, tool.deviceId, taken),
        deviceId: tool.deviceId,
        params: startToolParams(tool.deviceId, tool.preset),
        bypass: false,
      },
      index,
    })
  }

  const kept: PieceStart = options.spaceOnly
    ? { ...start, key: scaleLockFrom(score.meta?.[KEY_META]), seed: clampSeed(seedOf(score)) }
    : start
  if (!options.spaceOnly) {
    ops.push({ type: 'score.setMeta', patch: { [KEY_META]: { root: start.key.root, scale: start.key.scale } } })
    if (seedOf(score) !== start.seed) ops.push({ type: 'transport.seed', seed: start.seed })
  }
  ops.push({ type: 'score.setMeta', patch: { [START_META]: startJson(kept, added) } })
  return ops
}

/**
 * The edits that put a piece back on a plain start: the plate as a plain
 * piece has it, the reverb a start put on the chain gone, and the Master's
 * EQ and compressor switched off (kept, with their settings). The key and
 * the seed stay: they are the piece's by now.
 */
export function plainOps(score: Score): Operation[] {
  const ops: Operation[] = []
  const old = startDeviceOf(score)
  if (old) ops.push({ type: 'device.remove', id: old.id })
  ops.push(...plateOps(score, PLATE_DEFAULTS))
  for (const tool of START_TOOLS) {
    for (const device of score.master.inserts) {
      if (device.deviceId === tool.deviceId && !device.bypass) {
        ops.push({ type: 'device.bypass', device: device.id, bypass: true })
      }
    }
  }
  if (score.meta?.[START_META] !== undefined) {
    ops.push({ type: 'score.setMeta', patch: { [START_META]: null } })
  }
  return ops
}

/** A new piece on `start`: what `createArrangementScore` makes, with the start's edits applied. */
export function startedScore(start: PieceStart): Score {
  const document = new ScoreDocument(createArrangementScore())
  document.apply({ type: 'batch', ops: startOps(document.score, start), label: 'Start' }, { history: false })
  return document.score
}

/** A new piece on a start drawn now. */
export function createStartedScore(random: () => number = Math.random, options: DrawOptions = {}): Score {
  return startedScore(drawStart(random, options))
}

/**
 * The score a new piece opens on: on a start drawn now, or the plain piece
 * where chance has been taken away (`start-chance.ts`).
 */
export function newPieceScore(options: DrawOptions = {}): Score {
  const random = startChance()
  return random ? createStartedScore(random, options) : createArrangementScore()
}

function sameJson(a: unknown, b: unknown): boolean {
  if (a === b) return true
  if (typeof a !== 'object' || typeof b !== 'object' || a === null || b === null) return false
  if (Array.isArray(a) !== Array.isArray(b)) return false
  const left = Object.entries(a).filter(([, value]) => value !== undefined)
  const right = Object.entries(b).filter(([, value]) => value !== undefined)
  if (left.length !== right.length) return false
  return left.every(([key, value]) => key in b && sameJson(value, (b as Record<string, unknown>)[key]))
}

/**
 * A piece with what the page gives it as it takes it in (`mixUpgradeOps`):
 * the plate a build from before it was an effect kept in `meta.reverb`, on
 * the master's chain.
 */
function takenIn(score: Score): Score {
  const ops = mixUpgradeOps(score)
  if (ops.length === 0) return score
  const document = new ScoreDocument(score)
  document.apply({ type: 'batch', ops, label: 'Mix' }, { history: false })
  return document.score
}

/**
 * True for a piece that is exactly what its start made it: nothing painted,
 * no knob turned, no setting changed since. Such a piece is nobody's work
 * yet, so opening the app again may draw another in its place.
 */
export function isUntouchedStart(score: Score): boolean {
  const start = startOf(score)
  if (!start) return false
  const fresh = startedScore(start)
  // A start kept by a build from before a device changed what its numbers mean, or from before a pan
  // took one channel as it takes two, does not say so yet: not an edit either. Nor is the plate of one
  // kept by a build from before it was an effect, which is in `meta.reverb` still: this is asked of a
  // piece as the browser kept it, ahead of the page taking it in, so the plate is carried over here as
  // it is there, and a knob of it turned in that build is the edit it was.
  const current = takenIn(withPanOfToday(withCurrentSettings(score)))
  // What a hosted reverb holds besides its knobs is read into the piece when the app closes: not an edit.
  const device = startDeviceOf(current)
  const inserts = current.master.inserts.map((insert) => {
    if (insert !== device || insert.state === undefined) return insert
    const { state: _state, ...rest } = insert
    return rest
  })
  // Where a build from before the plate was an effect kept its knobs: left in the piece for
  // that build to read (`carriedReverbOps`), and no setting of this one.
  const meta = { ...current.meta, [REVERB_META]: fresh.meta?.[REVERB_META] }
  // The Sine of a start kept by a build from before it was given a level of its own says none.
  const tracks = current.tracks.map((track, index) => {
    const now = fresh.tracks[index]
    if (track.kind !== 'instrument' || now?.kind !== 'instrument') return track
    if (track.device.deviceId !== now.device.deviceId || Object.keys(track.device.params).length > 0) return track
    return { ...track, device: { ...track.device, params: now.device.params } }
  })
  // The name is not the piece: a session can be named before anything is on it.
  return sameJson({ ...current, name: fresh.name, meta, tracks, master: { ...current.master, inserts } }, fresh)
}

/**
 * A start with a hosted reverb in place of its space, everything else as it
 * was: what a piece drawn before the host had said which plug-ins are here
 * can be moved to, while nobody has touched it.
 */
export function hostedStart(
  start: PieceStart,
  plugins: readonly StartPlugin[],
  random: () => number = Math.random,
): PieceStart | null {
  if (plugins.length === 0) return null
  const plugin = plugins[Math.min(plugins.length - 1, Math.floor(random() * plugins.length))]
  return { ...start, space: PLUGIN_SPACE, plugin: { ...plugin } }
}

// In words ----------------------------------------------------------------------------

export function keyName(key: ScaleLock): string {
  const scale = SCALES.find((entry) => entry.id === key.scale)
  return `${NOTE_NAMES[key.root]} ${(scale?.label ?? 'Major').toLowerCase()}`
}

/** What a start's space is called: "a large Hall", "ValhallaVintageVerb, mixed in at 30%". */
export function spaceName(start: PieceStart): string {
  if (start.plugin) {
    const device = spaceDevice(start)
    const mix = device ? device.params[start.plugin.mixParam] : 0
    return `${start.plugin.name}, mixed in at ${Math.round(mix * 100)}%`
  }
  const space = startSpace(start.space)
  return `a ${sizeWord(start.size)} ${space?.name ?? 'Plate'}`
}

/** One line on what a piece started on: "E minor, a large Hall, seed 4821". */
export function describeStart(start: PieceStart): string {
  return `${keyName(start.key)}, ${spaceName(start)}, seed ${start.seed}`
}

/**
 * A start's chain as a patch, for measuring it: the reverb, the Master's
 * tools and the limiter, as a new piece has them, but for the limiter's Auto
 * gain, which is left off. What is measured is how far a space and the tools
 * move the level, and the auto gain would make all of it up.
 */
export function startChain(space: StartSpace, size: number): Patch {
  const params = spaceParams(space, size)
  return {
    id: `start-${space.id}`,
    name: space.name,
    category: 'start',
    description: 'What a new piece has on its master.',
    effects: [
      { deviceId: space.deviceId ?? MASTER_REVERB_DEVICE, params },
      ...START_TOOLS.map((tool) => ({ deviceId: tool.deviceId, params: startToolParams(tool.deviceId, tool.preset) })),
      { deviceId: MASTER_LIMITER, params: { ...MASTER_LIMITER_PARAMS, [LIMITER_AUTO_GAIN]: 0 } },
    ],
  }
}
