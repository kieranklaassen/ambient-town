// Where a new piece starts: the draw, what it writes into the document, what
// another draw and a plain start change and leave alone, and how each space
// measures against what the factory chains are held to. The renders run the
// real committed modules, read from disk.

import { afterEach, describe, expect, it } from 'vitest'

import {
  DeviceRegistry,
  MASTER_OWNER,
  ScoreDocument,
  parseScore,
  serializeScore,
  validateScore,
  type Operation,
  type Patch,
  type Score,
} from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES, renderPatch, type PlanarAudio } from '@kieranklaassen/live-mix/dsp'
import { nativeDeviceId, registerMissingNativeDevices } from '@kieranklaassen/live-mix/native'

import { compileFromDisk } from '@/agent/testing'

import {
  DEPTH_META,
  KEY_META,
  LIMITER_AUTO_GAIN,
  MASTER_LIMITER,
  MASTER_LIMITER_PARAMS,
  MASTER_REVERB,
  MASTER_REVERB_DEVICE,
  ONE_CHANNEL_META,
  PLATE_DEFAULTS,
  REVERB_META,
  createArrangementScore,
  masterLimiterOf,
  masterReverbOf,
  mixUpgradeOps,
} from './arrangement-score'
import { DEVICE_VERSIONS_META } from './device-versions'
import { reverbOf, reverbOps } from './live-controls'
import { SINE_DESCRIPTOR, describeFactoryDevice } from './factory'
import { SEED_MAX, SEED_MIN, seedOf } from './passes'
import { DRY_CHAIN, chainEffect, chainProblems, readTrial, renderTrial, trialReleaseSec } from './patch-meter'
import {
  PLATE_SPACE,
  PLUGIN_MIX,
  PLUGIN_SPACE,
  START_META,
  START_SPACES,
  START_TOOLS,
  clampSize,
  createStartedScore,
  describeStart,
  drawStart,
  hostedStart,
  isUntouchedStart,
  newPieceScore,
  plainOps,
  sizeWord,
  spaceParams,
  startChain,
  startDeviceOf,
  startOf,
  startOps,
  startSpace,
  startToolParams,
  startedScore,
  type PieceStart,
  type StartPlugin,
} from './piece-start'
import { SCALES } from './play-tools'
import { setStartChance } from './start-chance'

/** Numbers from 0 up to 1 that repeat for one seed. */
function chance(seed: number): () => number {
  let state = seed >>> 0
  return () => {
    state = (state + 0x6d2b79f5) >>> 0
    let t = state
    t = Math.imul(t ^ (t >>> 15), t | 1)
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

const VALHALLA: StartPlugin = { id: 'VST3-ValhallaVintageVerb-1a2b-3c4d', name: 'ValhallaVintageVerb', mixParam: 'p48' }

const start = (over: Partial<PieceStart> = {}): PieceStart => ({
  space: 'hall',
  size: 0.5,
  key: { root: 4, scale: 'minor' },
  seed: 4821,
  ...over,
})

function registry(score?: Score): DeviceRegistry {
  const devices = new DeviceRegistry([SINE_DESCRIPTOR, ...STOCK_WASM_DEVICES])
  if (score) registerMissingNativeDevices(score, devices)
  return devices
}

const chainOf = (score: Score) => score.master.inserts.map((device) => device.deviceId)

/** The master's plate as a plain piece has it. */
const PLATE = { id: MASTER_REVERB, deviceId: MASTER_REVERB_DEVICE, params: { ...PLATE_DEFAULTS }, bypass: false }

function apply(score: Score, ops: Operation[]): Score {
  const document = new ScoreDocument(score)
  if (ops.length > 0) document.apply({ type: 'batch', ops, label: 'Test' }, { history: false })
  return document.score
}

afterEach(() => setStartChance(null))

describe('the spaces', () => {
  it('names a device the app has, with every setting inside that device’s own range at any size', () => {
    const devices = registry()
    for (const space of START_SPACES) {
      const descriptor = devices.describe(space.deviceId ?? 'plate-reverb')
      expect(Object.keys(space.large).sort(), space.id).toEqual(Object.keys(space.small).sort())
      for (const size of [0, 0.25, 0.5, 0.75, 1]) {
        for (const [name, value] of Object.entries(spaceParams(space, size))) {
          const spec = descriptor.params[name]
          expect(spec, `${space.id}.${name}`).toBeDefined()
          expect(value, `${space.id}.${name} at ${size}`).toBeGreaterThanOrEqual(spec.min)
          expect(value, `${space.id}.${name} at ${size}`).toBeLessThanOrEqual(spec.max)
          if (spec.choices) expect(Number.isInteger(value), `${space.id}.${name} at ${size}`).toBe(true)
        }
      }
    }
  })

  it('is its small setting at 0 and its large one at 1, and grows between', () => {
    const hall = startSpace('hall')!
    expect(spaceParams(hall, 0)).toEqual(hall.small)
    expect(spaceParams(hall, 1)).toEqual(hall.large)
    const middle = spaceParams(hall, 0.5)
    expect(middle.midDecay).toBeGreaterThan(hall.small.midDecay)
    expect(middle.midDecay).toBeLessThan(hall.large.midDecay)
    // A time moves by ratio: halfway is the geometric mean, under the arithmetic one.
    expect(middle.midDecay).toBeCloseTo(Math.sqrt(hall.small.midDecay * hall.large.midDecay), 2)
    expect(middle.mix).toBeCloseTo((hall.small.mix + hall.large.mix) / 2, 3)
  })

  it('never mixes a reverb in over 0.42: what is painted stays in front of it', () => {
    for (const space of START_SPACES) {
      expect(space.small.mix, space.id).toBeGreaterThan(0)
      expect(space.large.mix, space.id).toBeLessThanOrEqual(0.42)
    }
    expect(PLUGIN_MIX.large).toBeLessThanOrEqual(0.42)
  })

  it('calls a size small, medium or large', () => {
    expect([0, 0.2, 0.34, 0.6, 0.67, 1].map(sizeWord)).toEqual(['small', 'small', 'medium', 'medium', 'large', 'large'])
    expect(clampSize(1.7)).toBe(1)
    expect(clampSize(-1)).toBe(0)
    expect(clampSize(0.123456)).toBe(0.12)
    expect(clampSize(Number.NaN)).toBe(0.5)
  })
})

describe('drawStart', () => {
  it('draws the same start from the same numbers, and others from other numbers', () => {
    expect(drawStart(chance(7))).toEqual(drawStart(chance(7)))
    const drawn = Array.from({ length: 200 }, (_, index) => drawStart(chance(index + 1)))
    expect(new Set(drawn.map((entry) => entry.space)).size).toBe(START_SPACES.length)
    expect(new Set(drawn.map((entry) => entry.key.root)).size).toBe(12)
    expect(new Set(drawn.map((entry) => entry.seed)).size).toBeGreaterThan(190)
    expect(new Set(drawn.map((entry) => sizeWord(entry.size)))).toEqual(new Set(['small', 'medium', 'large']))
    for (const entry of drawn) {
      expect(startSpace(entry.space)).not.toBeNull()
      expect(entry.plugin).toBeUndefined()
      expect(entry.size).toBeGreaterThanOrEqual(0)
      expect(entry.size).toBeLessThanOrEqual(1)
      expect(entry.seed).toBeGreaterThanOrEqual(SEED_MIN)
      expect(entry.seed).toBeLessThanOrEqual(SEED_MAX)
      expect(Number.isInteger(entry.seed)).toBe(true)
      expect(SCALES.some((scale) => scale.id === entry.key.scale)).toBe(true)
    }
  })

  it('keeps to the keys a piece is easy to begin in', () => {
    const scales = new Set(Array.from({ length: 300 }, (_, index) => drawStart(chance(index + 1)).key.scale))
    expect(scales).toEqual(
      new Set(['major', 'minor', 'dorian', 'lydian', 'mixolydian', 'major-pentatonic', 'minor-pentatonic']),
    )
  })

  it('never lands on the space the piece already has', () => {
    for (let index = 1; index <= 100; index += 1) {
      const before = drawStart(chance(index))
      expect(drawStart(chance(index), { after: before }).space).not.toBe(before.space)
    }
  })

  it('lands on the space it is asked for and picks only its size, key and seed', () => {
    const drawn = Array.from({ length: 20 }, (_, index) => drawStart(chance(index + 1), { space: 'cavern' }))
    expect(new Set(drawn.map((entry) => entry.space))).toEqual(new Set(['cavern']))
    expect(new Set(drawn.map((entry) => entry.size)).size).toBeGreaterThan(10)
  })

  it('lands on a hosted reverb about one time in four, and only where there is one', () => {
    const drawn = Array.from({ length: 400 }, (_, index) => drawStart(chance(index + 1), { plugins: [VALHALLA] }))
    const hosted = drawn.filter((entry) => entry.space === PLUGIN_SPACE)
    expect(hosted.length).toBeGreaterThan(70)
    expect(hosted.length).toBeLessThan(130)
    for (const entry of hosted) expect(entry.plugin).toEqual(VALHALLA)
    // The rest of the draw is what it would have been without the plug-in installed.
    for (let index = 1; index <= 50; index += 1) {
      const without = drawStart(chance(index))
      const withPlugin = drawStart(chance(index), { plugins: [VALHALLA] })
      expect({ ...withPlugin, space: '', plugin: undefined }).toMatchObject({
        size: without.size,
        key: without.key,
        seed: without.seed,
      })
      if (withPlugin.space !== PLUGIN_SPACE) expect(withPlugin.space).toBe(without.space)
    }
    expect(drawStart(chance(3), { plugins: [VALHALLA], space: PLUGIN_SPACE }).plugin).toEqual(VALHALLA)
    // Asked for with none there, it is one of the app's own.
    expect(drawStart(chance(3), { space: PLUGIN_SPACE }).plugin).toBeUndefined()
  })

  it('stays on the one hosted reverb there is when that is asked for and the piece has it, as a named space does', () => {
    const before = drawStart(chance(3), { plugins: [VALHALLA], space: PLUGIN_SPACE })
    // Another size asked of the reverb the piece is on (`set_start` with space and size).
    for (let index = 1; index <= 20; index += 1) {
      const again = drawStart(chance(index), { plugins: [VALHALLA], space: PLUGIN_SPACE, after: before })
      expect(again).toMatchObject({ space: PLUGIN_SPACE, plugin: VALHALLA })
    }
    // One of the app's own asked for by name is landed on again too.
    const hall = drawStart(chance(3), { space: 'hall' })
    expect(drawStart(chance(4), { space: 'hall', after: hall }).space).toBe('hall')
    // With no space named, Another still leaves the reverb the piece has.
    for (let index = 1; index <= 20; index += 1) {
      expect(drawStart(chance(index), { plugins: [VALHALLA], after: before }).plugin).toBeUndefined()
    }
  })
})

describe('a piece on a start', () => {
  it('has the reverb in front of the EQ, the compressor and the limiter, and the plate taken off', () => {
    const score = startedScore(start({ space: 'hall', size: 1 }))
    expect(chainOf(score)).toEqual(['hall-reverb', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(score.master.inserts[0].params).toEqual(startSpace('hall')!.large)
    expect(masterReverbOf(score)).toBeNull()
    expect(reverbOf(score).mix).toBe(0)
    expect(score.master.inserts.every((device) => !device.bypass)).toBe(true)
    expect(masterLimiterOf(score)?.params).toEqual(MASTER_LIMITER_PARAMS)
    expect(score.meta?.[KEY_META]).toEqual({ root: 4, scale: 'minor' })
    expect(seedOf(score)).toBe(4821)
    expect(startOf(score)).toEqual(start({ space: 'hall', size: 1 }))
    expect(startDeviceOf(score)?.deviceId).toBe('hall-reverb')
    expect(validateScore(score, { devices: registry() })).toEqual([])
  })

  it('on the plate has nothing added but the tools, and the plate’s own knobs set', () => {
    const score = startedScore(start({ space: PLATE_SPACE, size: 0 }))
    expect(chainOf(score)).toEqual([MASTER_REVERB_DEVICE, 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(score.master.inserts[0]).toEqual({ ...PLATE, params: startSpace(PLATE_SPACE)!.small })
    expect(masterReverbOf(score)).toBe(score.master.inserts[0])
    expect(reverbOf(score)).toEqual(startSpace(PLATE_SPACE)!.small)
    expect(startDeviceOf(score)).toBeNull()
    expect(startOf(score)?.space).toBe(PLATE_SPACE)
  })

  it('has the EQ and the compressor at the gentle settings the Master’s cells start on, written out', () => {
    const score = startedScore(start())
    const [, eq, comp] = score.master.inserts
    expect(eq.params).toEqual(startToolParams('ambient-eq', 'Master'))
    expect(eq.params).toMatchObject({ lowCut: 25, low: 0, body: 0, presence: 0, air: 0, clear: 0.3 })
    expect(comp.params).toEqual(startToolParams('ambient-comp', 'Glue'))
    expect(comp.params).toMatchObject({ threshold: -18, ratio: 1.5, makeup: 0, mix: 1 })
    expect(eq.preset).toBeUndefined()
    expect(START_TOOLS.map((tool) => tool.deviceId)).toEqual(['ambient-eq', 'ambient-comp'])
  })

  it('is a document the app reads back as it was written, for every space at every size', () => {
    for (const space of START_SPACES) {
      for (const size of [0, 0.37, 1]) {
        const score = startedScore(start({ space: space.id, size }))
        expect(validateScore(score, { devices: registry() }), space.id).toEqual([])
        expect(parseScore(serializeScore(score))).toEqual(score)
        expect(masterLimiterOf(score), space.id).toBe(score.master.inserts[score.master.inserts.length - 1])
      }
    }
  })

  it('on a hosted reverb has the plug-in with only its Mix set, by size, and the plate taken off', () => {
    const score = startedScore(start({ space: PLUGIN_SPACE, size: 0, plugin: VALHALLA }))
    expect(chainOf(score)).toEqual([nativeDeviceId(VALHALLA.id), 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(score.master.inserts[0].params).toEqual({ p48: PLUGIN_MIX.small })
    expect(startedScore(start({ space: PLUGIN_SPACE, size: 1, plugin: VALHALLA })).master.inserts[0].params).toEqual({
      p48: PLUGIN_MIX.large,
    })
    expect(masterReverbOf(score)).toBeNull()
    expect(reverbOf(score).mix).toBe(0)
    expect(startOf(score)?.plugin).toEqual(VALHALLA)
    // Where the plug-in is missing a stand-in holds its place and the piece still plays.
    expect(validateScore(score, { devices: registry(score) })).toEqual([])
  })

  it('reads nothing as a start, and a start with a space it does not know as none', () => {
    expect(startOf(createArrangementScore())).toBeNull()
    const odd = apply(createArrangementScore(), [
      { type: 'score.setMeta', patch: { [START_META]: { space: 'cupboard', size: 0.5 } } },
    ])
    expect(startOf(odd)).toBeNull()
    const hostless = apply(createArrangementScore(), [
      { type: 'score.setMeta', patch: { [START_META]: { space: PLUGIN_SPACE, size: 0.5 } } },
    ])
    expect(startOf(hostless)).toBeNull()
  })

  it('says where it starts in one line', () => {
    expect(describeStart(start({ size: 0.9 }))).toBe('E minor, a large Hall, seed 4821')
    expect(describeStart(start({ space: PLATE_SPACE, size: 0.1, key: { root: 10, scale: 'lydian' }, seed: 7 }))).toBe(
      'B♭ lydian, a small Plate, seed 7',
    )
    expect(describeStart(start({ space: PLUGIN_SPACE, size: 0.5, plugin: VALHALLA }))).toBe(
      'E minor, ValhallaVintageVerb, mixed in at 28%, seed 4821',
    )
  })
})

describe('another start', () => {
  it('takes the last start’s reverb off and puts the new one where it stood', () => {
    const first = startedScore(start({ space: 'hall' }))
    const second = apply(first, startOps(first, start({ space: 'cavern', seed: 12, key: { root: 0, scale: 'dorian' } })))
    expect(chainOf(second)).toEqual(['swarm-reverb', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(seedOf(second)).toBe(12)
    expect(second.meta?.[KEY_META]).toEqual({ root: 0, scale: 'dorian' })
    expect(startOf(second)?.space).toBe('cavern')
    // And to the plate: the reverb goes and the plate comes back, first on the master.
    const third = apply(second, startOps(second, start({ space: PLATE_SPACE, size: 1 })))
    expect(chainOf(third)).toEqual([MASTER_REVERB_DEVICE, 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(reverbOf(third)).toEqual(startSpace(PLATE_SPACE)!.large)
    // And back: the plate comes off again, so that the piece is the one a
    // new piece on this start would be.
    const fourth = apply(third, startOps(third, start({ space: 'shimmer' })))
    expect(chainOf(fourth)).toEqual(['shimmer', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(reverbOf(fourth)).toEqual({ ...reverbOf(createArrangementScore()), mix: 0 })
    expect(isUntouchedStart(fourth)).toBe(true)
  })

  it('does not give a start’s reverb the id a pedal on the picture still names', () => {
    const first = startedScore(start({ space: 'cavern' }))
    const reverb = first.master.inserts.find((device) => device.deviceId === 'swarm-reverb')!
    // The pedal lies on the cavern; the piece goes to the plate, which takes the cavern off, and the pedal stays.
    const laid = apply(first, [{ type: 'score.setMeta', patch: { visuals: { pedals: [{ device: reverb.id, x: 0.5, y: 0.5, size: 0.3 }] } } }])
    const plate = apply(laid, startOps(laid, start({ space: PLATE_SPACE })))
    expect(chainOf(plate)).not.toContain('swarm-reverb')

    // Back to the cavern: a new reverb, under an id of its own.
    const again = apply(plate, startOps(plate, start({ space: 'cavern' })))
    const now = again.master.inserts.find((device) => device.deviceId === 'swarm-reverb')!
    expect(now.id).not.toBe(reverb.id)
  })

  it('leaves alone the effects somebody put on the master, and a tool that was switched off', () => {
    let score = startedScore(start({ space: 'hall' }))
    const [, eq] = score.master.inserts
    score = apply(score, [
      { type: 'device.add', owner: MASTER_OWNER, device: { id: 'tape-1', deviceId: 'tape', params: {}, bypass: false }, index: 0 },
      { type: 'device.bypass', device: eq.id, bypass: true },
      { type: 'device.setParams', device: eq.id, params: { air: 2 } },
    ])
    const next = apply(score, startOps(score, start({ space: 'wash' })))
    expect(chainOf(next)).toEqual(['tape', 'ether-reverb', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    const kept = next.master.inserts.find((device) => device.deviceId === 'ambient-eq')!
    expect(kept.bypass).toBe(true)
    expect(kept.params.air).toBe(2)
  })

  it('goes in front of the limiter on a piece with no tools, and does not bring back a limiter that was taken off', () => {
    const plain = createArrangementScore()
    const withLimiter = apply(plain, startOps(plain, start({ space: 'tides' })))
    expect(chainOf(withLimiter)).toEqual(['fdn-reverb', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    const bare = apply(plain, [{ type: 'device.remove', id: masterLimiterOf(plain)!.id }])
    expect(chainOf(apply(bare, startOps(bare, start({ space: 'tides' }))))).toEqual([
      'fdn-reverb',
      'ambient-eq',
      'ambient-comp',
    ])
  })

  it('does not take off a reverb of the same kind that somebody added themselves', () => {
    let score = startedScore(start({ space: 'hall' }))
    score = apply(score, [
      { type: 'device.add', owner: MASTER_OWNER, device: { id: 'hall-reverb-9', deviceId: 'hall-reverb', params: {}, bypass: false }, index: 0 },
    ])
    const next = apply(score, startOps(score, start({ space: 'hall', size: 1 })))
    expect(next.master.inserts.map((device) => device.id)).toEqual([
      'hall-reverb-9',
      'hall-reverb-2',
      'ambient-eq-1',
      'ambient-comp-1',
      'ambient-limiter-1',
    ])
    expect(startDeviceOf(next)?.id).toBe('hall-reverb-2')
  })

  it('changes only the space when asked to, and says the key and seed the piece has', () => {
    const first = startedScore(start({ space: 'hall' }))
    const next = apply(
      first,
      startOps(first, start({ space: 'bloom', seed: 99, key: { root: 1, scale: 'major' } }), { spaceOnly: true }),
    )
    expect(chainOf(next)[0]).toBe('bloom-reverb')
    expect(seedOf(next)).toBe(4821)
    expect(next.meta?.[KEY_META]).toEqual({ root: 4, scale: 'minor' })
    expect(startOf(next)).toMatchObject({ space: 'bloom', seed: 4821, key: { root: 4, scale: 'minor' } })
  })
})

describe('the master’s plate on a start', () => {
  const types = (ops: Operation[]) => ops.map((op) => op.type)

  it('sets the plate’s knobs for a start on the Plate, and switches on a plate that was off', () => {
    const plain = createArrangementScore()
    const knobs = spaceParams(startSpace(PLATE_SPACE)!, 0.37)
    const ops = startOps(plain, start({ space: PLATE_SPACE, size: 0.37 }))
    expect(ops[0]).toEqual({ type: 'device.setParams', device: 'reverb', params: knobs })
    // Then the tools, the key, the seed and the start itself: nothing of the plate's comes off or is added.
    expect(types(ops)).toEqual([
      'device.setParams',
      'device.add',
      'device.add',
      'score.setMeta',
      'transport.seed',
      'score.setMeta',
    ])

    const off = apply(plain, [{ type: 'device.bypass', device: 'reverb', bypass: true }])
    const switched = startOps(off, start({ space: PLATE_SPACE, size: 0.37 }))
    expect(switched.slice(0, 2)).toEqual([
      { type: 'device.setParams', device: 'reverb', params: knobs },
      { type: 'device.bypass', device: 'reverb', bypass: false },
    ])
    const started = apply(off, switched)
    expect(started.master.inserts[0]).toEqual({ ...PLATE, params: knobs })
    expect(started).toEqual(startedScore(start({ space: PLATE_SPACE, size: 0.37 })))

    // On those knobs and switched on, a plate has nothing written to it.
    const again = startOps(started, start({ space: PLATE_SPACE, size: 0.37, seed: 5 }))
    expect(types(again)).toEqual(['score.setMeta', 'transport.seed', 'score.setMeta'])
  })

  it('puts the plate first on the master for a start on the Plate where the piece has none', () => {
    const bare = apply(createArrangementScore(), [
      { type: 'device.remove', id: 'reverb' },
      { type: 'device.add', owner: MASTER_OWNER, device: { id: 'tape-1', deviceId: 'tape', params: {}, bypass: false }, index: 0 },
    ])
    expect(chainOf(bare)).toEqual(['tape', MASTER_LIMITER])
    const ops = startOps(bare, start({ space: PLATE_SPACE, size: 1 }))
    expect(ops[0]).toEqual({
      type: 'device.add',
      owner: MASTER_OWNER,
      device: { ...PLATE, params: startSpace(PLATE_SPACE)!.large },
      index: 0,
    })
    const started = apply(bare, ops)
    // The tools still go in front of the limiter, behind what the master had.
    expect(chainOf(started)).toEqual([MASTER_REVERB_DEVICE, 'tape', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(masterReverbOf(started)).toBe(started.master.inserts[0])
    expect(startDeviceOf(started)).toBeNull()
  })

  it('takes the plate off for a start on another space, and puts that reverb in front of the tools', () => {
    const plain = createArrangementScore()
    const ops = startOps(plain, start({ space: 'hall', size: 1 }))
    expect(ops.slice(0, 2)).toEqual([
      { type: 'device.remove', id: 'reverb' },
      {
        type: 'device.add',
        owner: MASTER_OWNER,
        device: { id: 'hall-reverb-1', deviceId: 'hall-reverb', params: startSpace('hall')!.large, bypass: false },
        index: 0,
      },
    ])

    // From a start on the Plate, with an effect of somebody's own in front of the plate: the plate
    // comes off wherever it stands, and the reverb goes in front of the tools.
    let score = startedScore(start({ space: PLATE_SPACE }))
    score = apply(score, [
      { type: 'device.add', owner: MASTER_OWNER, device: { id: 'tape-1', deviceId: 'tape', params: {}, bypass: false }, index: 0 },
    ])
    expect(chainOf(score)).toEqual(['tape', MASTER_REVERB_DEVICE, 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    const next = apply(score, startOps(score, start({ space: 'wash' })))
    expect(chainOf(next)).toEqual(['tape', 'ether-reverb', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(masterReverbOf(next)).toBeNull()
    expect(startDeviceOf(next)?.deviceId).toBe('ether-reverb')
  })

  it('takes the start’s reverb off and puts the plate first when a start goes from another space back to the Plate', () => {
    let score = startedScore(start({ space: 'hall' }))
    score = apply(score, [
      { type: 'device.add', owner: MASTER_OWNER, device: { id: 'tape-1', deviceId: 'tape', params: {}, bypass: false }, index: 0 },
    ])
    expect(chainOf(score)).toEqual(['tape', 'hall-reverb', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    const ops = startOps(score, start({ space: PLATE_SPACE, size: 0 }))
    expect(ops.slice(0, 2)).toEqual([
      { type: 'device.remove', id: 'hall-reverb-1' },
      { type: 'device.add', owner: MASTER_OWNER, device: { ...PLATE, params: startSpace(PLATE_SPACE)!.small }, index: 0 },
    ])
    const back = apply(score, ops)
    expect(chainOf(back)).toEqual([MASTER_REVERB_DEVICE, 'tape', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(startDeviceOf(back)).toBeNull()
  })

  it('puts the plate back at its defaults for a plain start: turned back, switched on, or added where the piece has none', () => {
    // After a start on the Plate, its knobs go back.
    const plated = startedScore(start({ space: PLATE_SPACE, size: 1 }))
    expect(plainOps(plated)[0]).toEqual({ type: 'device.setParams', device: 'reverb', params: PLATE_DEFAULTS })
    expect(apply(plated, plainOps(plated)).master.inserts[0]).toEqual(PLATE)
    // Switched off since, it comes on as well.
    const off = apply(plated, [{ type: 'device.bypass', device: 'reverb', bypass: true }])
    expect(plainOps(off).slice(0, 2)).toEqual([
      { type: 'device.setParams', device: 'reverb', params: PLATE_DEFAULTS },
      { type: 'device.bypass', device: 'reverb', bypass: false },
    ])
    // After a start on another space the plate is put back, first, in the place of that space's reverb.
    const hall = startedScore(start({ space: 'hall' }))
    expect(plainOps(hall).slice(0, 2)).toEqual([
      { type: 'device.remove', id: 'hall-reverb-1' },
      { type: 'device.add', owner: MASTER_OWNER, device: PLATE, index: 0 },
    ])
    expect(apply(hall, plainOps(hall)).master.inserts[0]).toEqual(PLATE)
  })

  it('never writes the entry an earlier build kept the plate’s knobs in', () => {
    const writes = (ops: Operation[]) =>
      ops.filter((op) => op.type === 'score.setMeta' && Object.keys(op.patch).includes(REVERB_META))
    const plain = createArrangementScore()
    for (const space of START_SPACES.map((entry) => entry.id)) {
      const first = startOps(plain, start({ space, size: 0.37 }))
      expect(writes(first), space).toEqual([])
      const started = apply(plain, first)
      // What a new piece says there, that its plate is on the chain, stands through all of it.
      expect(started.meta?.[REVERB_META], space).toEqual({ mix: 0 })
      for (const next of [PLATE_SPACE, 'hall', 'cavern']) {
        expect(writes(startOps(started, start({ space: next, size: 1 }))), `${space} to ${next}`).toEqual([])
      }
      expect(writes(plainOps(started)), space).toEqual([])
      expect(apply(started, plainOps(started)).meta?.[REVERB_META], space).toEqual({ mix: 0 })
    }
    const hosted = startOps(plain, start({ space: PLUGIN_SPACE, plugin: VALHALLA }))
    expect(writes(hosted)).toEqual([])
  })

  it('gives the plate its own id back where only settings kept for it are under that id, start after start', () => {
    // The plate of a build that knows one more knob of it: this build keeps that knob beside the piece, under the plate's id.
    const kept = { params: { reverb: { deviceId: MASTER_REVERB_DEVICE, params: { bloom: 0.4 } } } }
    let score = apply(createArrangementScore(), [{ type: 'score.setMeta', patch: { kept } }])
    for (const space of [PLATE_SPACE, 'hall', PLATE_SPACE, PLATE_SPACE, 'cavern']) {
      score = apply(score, startOps(score, start({ space, size: 0.5 })))
      const plates = score.master.inserts.filter((insert) => insert.deviceId === MASTER_REVERB_DEVICE)
      // One plate on the Plate and none on another space: it is the master's own each time, so a start finds it to take off.
      expect(plates.map((insert) => insert.id), space).toEqual(space === PLATE_SPACE ? ['reverb'] : [])
    }
    score = apply(score, plainOps(score))
    expect(chainOf(score).filter((id) => id === MASTER_REVERB_DEVICE)).toEqual([MASTER_REVERB_DEVICE])
    expect(masterReverbOf(score)).toBe(score.master.inserts[0])
    // What was kept for it is still there for the build that can read it.
    expect(score.meta?.kept).toEqual(kept)
  })

  it('adds no plate where another device goes by the plate’s id, however often a start is drawn', () => {
    const held = apply(createArrangementScore(), [
      { type: 'device.replace', id: 'reverb', device: { id: 'reverb', deviceId: 'utility', params: {}, bypass: false } },
    ])
    expect(masterReverbOf(held)).toBeNull()
    let score = held
    for (const space of [PLATE_SPACE, PLATE_SPACE, 'hall']) score = apply(score, startOps(score, start({ space, size: 0.5 })))
    score = apply(score, plainOps(score))
    expect(chainOf(score).filter((id) => id === MASTER_REVERB_DEVICE)).toEqual([])
    expect(score.master.inserts[0]).toEqual(held.master.inserts[0])
  })
})

describe('a plain start', () => {
  it('puts the plate back, takes the start’s reverb off and switches the tools off, keeping key and seed', () => {
    const score = startedScore(start({ space: 'expanse' }))
    const plain = apply(score, plainOps(score))
    expect(chainOf(plain)).toEqual([MASTER_REVERB_DEVICE, 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(plain.master.inserts.map((device) => device.bypass)).toEqual([false, true, true, false])
    expect(plain.master.inserts[0]).toEqual(PLATE)
    expect(reverbOf(plain)).toEqual(reverbOf(createArrangementScore()))
    expect(startOf(plain)).toBeNull()
    expect(seedOf(plain)).toBe(4821)
    expect(plain.meta?.[KEY_META]).toEqual({ root: 4, scale: 'minor' })
    // Asked again, there is nothing left to do.
    expect(plainOps(plain)).toEqual([])
  })

  it('has nothing to do on a piece that never had a start', () => {
    const score = createArrangementScore()
    expect(plainOps(score)).toEqual([])
    expect(chainOf(score)).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
  })

  it('is given all of a start when one is drawn for it again: the tools it switched off come back on', () => {
    const score = startedScore(start({ space: 'expanse' }))
    const plain = apply(score, plainOps(score))
    const again = apply(plain, startOps(plain, start({ space: 'cavern', size: 0.2 })))
    expect(chainOf(again)).toEqual(['swarm-reverb', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(again.master.inserts.map((device) => device.bypass)).toEqual([false, false, false, false])
    // The piece a new one on that start would be.
    expect(isUntouchedStart(again)).toBe(true)
  })

  it('switches on the tools of a piece that never had a start, at the settings they stand on', () => {
    let score = createArrangementScore()
    score = apply(score, [
      {
        type: 'device.add',
        owner: MASTER_OWNER,
        device: { id: 'eq-own', deviceId: 'ambient-eq', params: { air: 3 }, bypass: true },
        index: 1,
      },
    ])
    const started = apply(score, startOps(score, start({ space: PLATE_SPACE })))
    expect(chainOf(started)).toEqual([MASTER_REVERB_DEVICE, 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    const eq = started.master.inserts[1]
    expect(eq.bypass).toBe(false)
    expect(eq.params.air).toBe(3)
  })
})

describe('isUntouchedStart', () => {
  it('is true for a piece exactly as its start made it, saved and read back, whatever it is named', () => {
    for (const space of [...START_SPACES.map((entry) => entry.id)]) {
      const score = startedScore(start({ space, size: 0.37 }))
      expect(isUntouchedStart(score), space).toBe(true)
      expect(isUntouchedStart(parseScore(serializeScore(score))), space).toBe(true)
      expect(isUntouchedStart({ ...score, name: 'Evening' }), space).toBe(true)
    }
    expect(isUntouchedStart(startedScore(start({ space: PLUGIN_SPACE, plugin: VALHALLA })))).toBe(true)
  })

  it('is true for a start of a build from before the Sine was given a level, and false once its Gain was turned', () => {
    const kept = parseScore(serializeScore(startedScore(start())))
    const synth = kept.tracks.find((track) => track.kind === 'instrument')!
    if (synth.kind !== 'instrument') throw new Error('no instrument')
    synth.device.params = {}
    expect(isUntouchedStart(kept)).toBe(true)
    synth.device.params = { gain: 1.2 }
    expect(isUntouchedStart(kept)).toBe(false)
  })

  it('is false once anything was changed, and for a piece with no start', () => {
    const score = startedScore(start())
    const [reverb, eq] = score.master.inserts
    const edits: Operation[][] = [
      [{ type: 'transport.seed', seed: 5 }],
      [{ type: 'score.setMeta', patch: { [KEY_META]: { root: 0, scale: 'major' } } }],
      [{ type: 'device.setParams', device: reverb.id, params: { mix: 0.3 } }],
      [{ type: 'device.bypass', device: eq.id, bypass: true }],
      // The Reverb's Mix turned up, which brings the plate back in front of the start's reverb.
      reverbOps(score, 'mix', 0.2),
      // The same turn as a build from before the plate was an effect wrote it.
      [{ type: 'score.setMeta', patch: { [REVERB_META]: { mix: 0.2 } } }],
      [{ type: 'strip.set', owner: MASTER_OWNER, param: 'level', value: 0.5 }],
      [{ type: 'tempo.set', segments: [{ atSec: 0, bpm: 90 }] }],
      [{ type: 'device.add', owner: MASTER_OWNER, device: { id: 'tape-1', deviceId: 'tape', params: {}, bypass: false }, index: 0 }],
    ]
    for (const ops of edits) expect(isUntouchedStart(apply(score, ops)), ops[0].type).toBe(false)
    expect(isUntouchedStart(createArrangementScore())).toBe(false)
    expect(isUntouchedStart(apply(score, plainOps(score)))).toBe(false)
    // On the Plate: a knob of the plate turned, the plate switched off, the plate taken away.
    const plate = startedScore(start({ space: PLATE_SPACE }))
    expect(isUntouchedStart(apply(plate, reverbOps(plate, 'decay', 0.2)))).toBe(false)
    expect(isUntouchedStart(apply(plate, [{ type: 'device.bypass', device: MASTER_REVERB, bypass: true }]))).toBe(false)
    expect(isUntouchedStart(apply(plate, [{ type: 'device.remove', id: MASTER_REVERB }]))).toBe(false)
  })

  /**
   * An untouched start as a build from before the master's plate was an
   * effect kept it: no plate on the master, and in `meta.reverb` the Plate's
   * knobs for a start on the Plate, or for any other space the plate at its
   * defaults and all the way down, beside that space's reverb.
   */
  function keptBefore(started: PieceStart): Score {
    const score = parseScore(serializeScore(startedScore(started)))
    score.master.inserts = score.master.inserts.filter((device) => device.id !== MASTER_REVERB)
    const space = startSpace(started.space)
    const knobs =
      space && space.deviceId === null
        ? { ...PLATE_DEFAULTS, ...spaceParams(space, started.size) }
        : { ...PLATE_DEFAULTS, mix: 0 }
    score.meta = { ...score.meta, [REVERB_META]: knobs }
    return score
  }

  it('is true for a start a build kept before the master’s plate was an effect of its chain', () => {
    for (const space of START_SPACES.map((entry) => entry.id)) {
      const kept = keptBefore(start({ space, size: 0.37 }))
      // Taken in by the page, the plate is on the chain where a new piece on that start has it.
      const carried = apply(kept, mixUpgradeOps(kept))
      expect(carried.master.inserts, space).toEqual(startedScore(start({ space, size: 0.37 })).master.inserts)
      expect(isUntouchedStart(carried), space).toBe(true)
      expect(isUntouchedStart(parseScore(serializeScore(carried))), space).toBe(true)
      // And as the browser kept it, which is how the page asks before it opens on it.
      expect(isUntouchedStart(kept), space).toBe(true)
    }
    const hosted = keptBefore(start({ space: PLUGIN_SPACE, plugin: VALHALLA }))
    expect(mixUpgradeOps(hosted)).toEqual([])
    expect(isUntouchedStart(hosted)).toBe(true)
  })

  it('is false for a start whose plate was turned in a build from before the plate was an effect', () => {
    // On another space, the Reverb panel's Mix turned up: that build played its plate beside the start's reverb.
    const hall = keptBefore(start({ space: 'hall' }))
    const turnedUp = apply(hall, [{ type: 'score.setMeta', patch: { [REVERB_META]: { ...PLATE_DEFAULTS, mix: 0.2 } } }])
    expect(isUntouchedStart(turnedUp)).toBe(false)
    expect(isUntouchedStart(apply(turnedUp, mixUpgradeOps(turnedUp)))).toBe(false)
    // On the Plate, a knob of it turned, or its Mix turned all the way down.
    const plate = keptBefore(start({ space: PLATE_SPACE, size: 0.37 }))
    const knobs = spaceParams(startSpace(PLATE_SPACE)!, 0.37)
    const turns: Record<string, number>[] = [{ decay: 0.2 }, { mix: 0 }]
    for (const turn of turns) {
      const turned = apply(plate, [{ type: 'score.setMeta', patch: { [REVERB_META]: { ...knobs, ...turn } } }])
      expect(isUntouchedStart(turned), JSON.stringify(turn)).toBe(false)
      expect(isUntouchedStart(apply(turned, mixUpgradeOps(turned))), JSON.stringify(turn)).toBe(false)
    }
    // A knob turned there while the Mix was all the way down was never in the sound, and is no setting of this build.
    const unheard = apply(hall, [{ type: 'score.setMeta', patch: { [REVERB_META]: { ...PLATE_DEFAULTS, mix: 0, decay: 0.2 } } }])
    expect(isUntouchedStart(unheard)).toBe(true)
  })

  it('is true for a start a build kept before a piece said which versions of its devices it is written for', () => {
    const score = startedScore(start({ space: 'hall' }))
    const { [DEVICE_VERSIONS_META]: _versions, ...meta } = score.meta ?? {}
    const earlier = parseScore(serializeScore({ ...score, meta }))
    expect(earlier.meta?.[DEVICE_VERSIONS_META]).toBeUndefined()
    expect(isUntouchedStart(earlier)).toBe(true)
    // One with a knob turned is still somebody's work.
    const [reverb] = earlier.master.inserts
    expect(isUntouchedStart(apply(earlier, [{ type: 'device.setParams', device: reverb.id, params: { mix: 0.3 } }]))).toBe(false)
  })

  it('is true for a start a build kept before a piece said which pan its levels are written for', () => {
    const score = startedScore(start({ space: 'hall' }))
    const { [ONE_CHANNEL_META]: _said, ...meta } = score.meta ?? {}
    const earlier = parseScore(serializeScore({ ...score, meta }))
    expect(earlier.meta?.[ONE_CHANNEL_META]).toBeUndefined()
    expect(isUntouchedStart(earlier)).toBe(true)
    // With the Depth turned to 0 it is somebody's work, and the entry is no part of that.
    expect(isUntouchedStart(apply(earlier, [{ type: 'score.setMeta', patch: { [DEPTH_META]: { amount: 0 } } }]))).toBe(false)
  })

  it('does not count what a hosted reverb holds besides its knobs, read in when the app closes', () => {
    const score = startedScore(start({ space: PLUGIN_SPACE, plugin: VALHALLA }))
    const closed = apply(score, [{ type: 'device.setState', device: score.master.inserts[0].id, state: 'AAAA' }])
    expect(closed.master.inserts[0].state).toBe('AAAA')
    expect(isUntouchedStart(closed)).toBe(true)
  })
})

describe('hostedStart', () => {
  it('swaps the space for a hosted reverb and keeps the rest of the draw', () => {
    const drawn = start({ space: 'hall', size: 0.8 })
    expect(hostedStart(drawn, [VALHALLA], chance(1))).toEqual({ ...drawn, space: PLUGIN_SPACE, plugin: VALHALLA })
    expect(hostedStart(drawn, [])).toBeNull()
  })
})

describe('a new piece', () => {
  it('is the plain piece where chance was taken away, as under the test runner', () => {
    expect(newPieceScore()).toEqual(createArrangementScore())
  })

  it('is on a start of its own where there is chance, another each time', () => {
    setStartChance(chance(11))
    const first = newPieceScore()
    const second = newPieceScore()
    expect(startOf(first)).not.toBeNull()
    expect(startOf(second)).not.toBeNull()
    expect(startOf(first)).not.toEqual(startOf(second))
    expect(isUntouchedStart(first)).toBe(true)
    expect(createStartedScore(chance(5))).toEqual(createStartedScore(chance(5)))
  })
})

describe('what a start does to the sound', () => {
  const context = { sampleRate: 48_000, compile: compileFromDisk }
  /** What a new piece had on its master before it was given a start: the plate as it stands, and the limiter, its auto gain left off as `startChain` leaves it. */
  const PLAIN: Patch = {
    id: 'start-plain',
    name: 'Plain',
    category: 'start',
    description: 'A plain start.',
    effects: [
      { deviceId: 'plate-reverb', params: {} },
      { deviceId: MASTER_LIMITER, params: { ...MASTER_LIMITER_PARAMS, [LIMITER_AUTO_GAIN]: 0 } },
    ],
  }

  /** Ten seconds of a held chord with a slow start and end: what a painted pad or drone feeds the master. */
  function heldPad(sampleRate: number, seconds: number): PlanarAudio {
    const frames = Math.round(seconds * sampleRate)
    const notes = [110, 164.81, 220, 277.18, 329.63]
    const side = (detune: number) => {
      const out = new Float32Array(frames)
      for (const [k, hz] of notes.entries()) {
        for (let harmonic = 1; harmonic <= 4; harmonic += 1) {
          const step = (2 * Math.PI * hz * harmonic * (1 + detune * (k + 1) * 0.0007)) / sampleRate
          const level = 0.05 / harmonic
          for (let i = 0; i < frames; i += 1) out[i] += level * Math.sin(step * i + k + harmonic)
        }
      }
      for (let i = 0; i < sampleRate; i += 1) {
        out[i] *= i / sampleRate
        out[frames - 1 - i] *= i / sampleRate
      }
      return out
    }
    return { sampleRate, channels: [side(1), side(-1)] }
  }

  /** The level of a stretch of a render, dB. */
  function levelDb(audio: PlanarAudio, fromSec: number, toSec: number): number {
    let sum = 0
    let count = 0
    for (const channel of audio.channels) {
      const end = Math.min(channel.length, Math.round(toSec * audio.sampleRate))
      for (let i = Math.round(fromSec * audio.sampleRate); i < end; i += 1) {
        sum += channel[i] * channel[i]
        count += 1
      }
    }
    return 10 * Math.log10(sum / count)
  }

  it(
    'leaves a held pad about as loud as it went in, in every space at every size',
    async () => {
      // A phrase of short notes does not show what a long reverb does to a
      // sound that is held: there the reverb fills up. Painted pads and drones
      // are held, so this is the level a piece is heard at.
      const HOLD = 10
      const input = heldPad(context.sampleRate, HOLD)
      const options = { ...context, describe: describeFactoryDevice, durationSec: HOLD + 2, input }
      const held = (audio: PlanarAudio) => levelDb(audio, HOLD - 5, HOLD - 1)
      const dry = held(await renderPatch(DRY_CHAIN, options))
      const plain = held(await renderPatch(PLAIN, options))
      // The plain start is the plate at its own mix: a little under what went in.
      expect(plain - dry).toBeGreaterThan(-3)
      expect(plain - dry).toBeLessThan(0)
      for (const space of START_SPACES) {
        for (const size of [0, 0.25, 0.5, 0.75, 1]) {
          const label = `${space.id} at ${size}`
          const level = held(await renderPatch(startChain(space, size), options))
          expect(level - dry, label).toBeLessThan(1.5)
          expect(level - dry, label).toBeGreaterThan(-3.5)
          expect(level - plain, label).toBeLessThan(3.5)
        }
      }
    },
    180_000,
  )

  it(
    'keeps every space, small to large, inside what the factory chains are held to and near the plain start',
    async () => {
      const release = trialReleaseSec(DRY_CHAIN)
      const dry = await renderTrial(DRY_CHAIN, context)
      const dryReading = readTrial(dry, release)
      const plain = readTrial(await renderTrial(PLAIN, context), release)
      for (const space of START_SPACES) {
        for (const size of [0, 0.5, 1]) {
          const label = `${space.id} at ${size}`
          const wet = await renderTrial(startChain(space, size), context)
          const reading = readTrial(wet, release)
          const effect = chainEffect(wet, dry, reading, dryReading)
          expect(chainProblems(reading, effect), label).toEqual([])
          // Well inside the 9 dB a factory chain may move the level: the bank's own chains stay within 4.
          expect(Math.abs(effect.levelChangeDb), label).toBeLessThan(4)
          // No start is much louder than the piece was before starts: the plain one is the measure.
          expect(reading.loudestDb - plain.loudestDb, label).toBeLessThan(3.5)
          expect(reading.peakDb, label).toBeLessThan(-6)
        }
      }
    },
    120_000,
  )
})
