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
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import { nativeDeviceId, registerMissingNativeDevices } from '@kieranklaassen/live-mix/native'

import { compileFromDisk } from '@/agent/testing'

import {
  KEY_META,
  MASTER_LIMITER,
  MASTER_LIMITER_PARAMS,
  REVERB_META,
  createArrangementScore,
  masterLimiterOf,
} from './arrangement-score'
import { reverbOf } from './live-controls'
import { SINE_DESCRIPTOR } from './factory'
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
      const descriptor = devices.describe(space.deviceId ?? 'dattorro')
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
})

describe('a piece on a start', () => {
  it('has the reverb in front of the EQ, the compressor and the limiter, and the plate turned down', () => {
    const score = startedScore(start({ space: 'hall', size: 1 }))
    expect(chainOf(score)).toEqual(['zita-rev1', 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(score.master.inserts[0].params).toEqual(startSpace('hall')!.large)
    expect(reverbOf(score).mix).toBe(0)
    expect(score.master.inserts.every((device) => !device.bypass)).toBe(true)
    expect(masterLimiterOf(score)?.params).toEqual(MASTER_LIMITER_PARAMS)
    expect(score.meta?.[KEY_META]).toEqual({ root: 4, scale: 'minor' })
    expect(seedOf(score)).toBe(4821)
    expect(startOf(score)).toEqual(start({ space: 'hall', size: 1 }))
    expect(startDeviceOf(score)?.deviceId).toBe('zita-rev1')
    expect(validateScore(score, { devices: registry() })).toEqual([])
  })

  it('on the plate has nothing added but the tools, and the plate’s own knobs set', () => {
    const score = startedScore(start({ space: PLATE_SPACE, size: 0 }))
    expect(chainOf(score)).toEqual(['ambient-eq', 'ambient-comp', MASTER_LIMITER])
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

  it('on a hosted reverb has the plug-in with only its Mix set, by size, and the plate turned down', () => {
    const score = startedScore(start({ space: PLUGIN_SPACE, size: 0, plugin: VALHALLA }))
    expect(chainOf(score)).toEqual([nativeDeviceId(VALHALLA.id), 'ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(score.master.inserts[0].params).toEqual({ p48: PLUGIN_MIX.small })
    expect(startedScore(start({ space: PLUGIN_SPACE, size: 1, plugin: VALHALLA })).master.inserts[0].params).toEqual({
      p48: PLUGIN_MIX.large,
    })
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
    // And to the plate: the reverb goes and the plate comes up.
    const third = apply(second, startOps(second, start({ space: PLATE_SPACE, size: 1 })))
    expect(chainOf(third)).toEqual(['ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(reverbOf(third)).toEqual(startSpace(PLATE_SPACE)!.large)
    // And back: the plate is turned down again, as it always was besides, so
    // that the piece is the one a new piece on this start would be.
    const fourth = apply(third, startOps(third, start({ space: 'shimmer' })))
    expect(chainOf(fourth)[0]).toBe('shimmer')
    expect(reverbOf(fourth)).toEqual({ ...reverbOf(createArrangementScore()), mix: 0 })
    expect(isUntouchedStart(fourth)).toBe(true)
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
      { type: 'device.add', owner: MASTER_OWNER, device: { id: 'zita-rev1-9', deviceId: 'zita-rev1', params: {}, bypass: false }, index: 0 },
    ])
    const next = apply(score, startOps(score, start({ space: 'hall', size: 1 })))
    expect(next.master.inserts.map((device) => device.id)).toEqual([
      'zita-rev1-9',
      'zita-rev1-2',
      'ambient-eq-1',
      'ambient-comp-1',
      'ambient-limiter-1',
    ])
    expect(startDeviceOf(next)?.id).toBe('zita-rev1-2')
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

describe('a plain start', () => {
  it('puts the plate back, takes the start’s reverb off and switches the tools off, keeping key and seed', () => {
    const score = startedScore(start({ space: 'expanse' }))
    const plain = apply(score, plainOps(score))
    expect(chainOf(plain)).toEqual(['ambient-eq', 'ambient-comp', MASTER_LIMITER])
    expect(plain.master.inserts.map((device) => device.bypass)).toEqual([true, true, false])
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
    expect(chainOf(score)).toEqual([MASTER_LIMITER])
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

  it('is false once anything was changed, and for a piece with no start', () => {
    const score = startedScore(start())
    const [reverb, eq] = score.master.inserts
    const edits: Operation[][] = [
      [{ type: 'transport.seed', seed: 5 }],
      [{ type: 'score.setMeta', patch: { [KEY_META]: { root: 0, scale: 'major' } } }],
      [{ type: 'device.setParams', device: reverb.id, params: { mix: 0.3 } }],
      [{ type: 'device.bypass', device: eq.id, bypass: true }],
      [{ type: 'score.setMeta', patch: { [REVERB_META]: { mix: 0.2 } } }],
      [{ type: 'strip.set', owner: MASTER_OWNER, param: 'level', value: 0.5 }],
      [{ type: 'tempo.set', segments: [{ atSec: 0, bpm: 90 }] }],
      [{ type: 'device.add', owner: MASTER_OWNER, device: { id: 'tape-1', deviceId: 'tape', params: {}, bypass: false }, index: 0 }],
    ]
    for (const ops of edits) expect(isUntouchedStart(apply(score, ops)), ops[0].type).toBe(false)
    expect(isUntouchedStart(createArrangementScore())).toBe(false)
    expect(isUntouchedStart(apply(score, plainOps(score)))).toBe(false)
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
  /** What a new piece had on its master before it was given a start: the plate as it stands, and the limiter. */
  const PLAIN: Patch = {
    id: 'start-plain',
    name: 'Plain',
    category: 'start',
    description: 'A plain start.',
    effects: [
      { deviceId: 'dattorro', params: {} },
      { deviceId: MASTER_LIMITER, params: { ...MASTER_LIMITER_PARAMS } },
    ],
  }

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
