import { describe, expect, it } from 'vitest'

import {
  DeviceRegistry,
  ScoreDocument,
  createScore,
  defaultStrip,
  devices as libraryDevices,
  findTrack,
  parseScore,
  patchDeviceParams,
  presetParams,
  resolvePreset,
  serializeScore,
  validateScore,
  type DeviceDescriptor,
  type JsonValue,
  type Operation,
  type Score,
} from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES, registerStockWasmDevices } from '@kieranklaassen/live-mix/dsp'

import {
  BUILT_IN_INSTRUMENT,
  CLIPS_GROUP,
  DEFAULT_MASTER_GAIN,
  EARLIER_MASTER_LIMITER_PARAMS,
  INPUT_TRACK,
  KEPT_META,
  LENGTH_META,
  LIMITER_AUTO_GAIN,
  LOOP_LENGTH_SEC,
  MASTER_LIMITER,
  MASTER_LIMITER_META,
  MASTER_LIMITER_PARAMS,
  MASTER_REVERB,
  MASTER_REVERB_DEVICE,
  MIX_META,
  PLATE_DEFAULTS,
  REVERB_META,
  SYNTH_TRACK,
  TIME_META,
  addedEffectIndex,
  barBeatsIn,
  barsOf,
  brushLaneId,
  brushSampleId,
  brushTrackName,
  brushTracksOf,
  brushTrimId,
  chainAddOps,
  chainOps,
  createArrangementScore,
  earlierReverbOf,
  freshDeviceId,
  instrumentOf,
  isArrangementScore,
  isRenderable,
  keptFor,
  keptParamsOf,
  keptRenameOps,
  lengthOps,
  masterChainPinned,
  masterLimiterOf,
  masterReverbOf,
  mixUpgradeOps,
  repairOps,
  restoreOps,
  soundMeta,
  soundOps,
  takenDeviceIds,
  tempoOf,
  tempoOps,
  timeOf,
  timeOps,
  upgradeOps,
  withFreeDeviceIds,
  type PieceTime,
} from './arrangement-score'
import { SINE_GAIN } from './key-gain'
import { DEFAULT_SIGNATURE, setFieldTime, type TimeBase, type TimeSignature } from './tempo'
import { standInForUnknown } from './unknown-devices'

/** An instrument as the engine's registry lists one; nothing here makes it. */
function instrument(id: string): DeviceDescriptor {
  return {
    id,
    name: id,
    kind: 'wasm',
    category: 'instrument',
    version: 1,
    params: { gain: { id: 0, name: 'Gain', min: 0, max: 2, default: 1, taper: 'linear', unit: '' } },
    create: () => Promise.reject(new Error('not made in this test')),
  }
}

const limiterDescriptor = STOCK_WASM_DEVICES.find((device) => device.id === MASTER_LIMITER)!
const plateDescriptor = STOCK_WASM_DEVICES.find((device) => device.id === MASTER_REVERB_DEVICE)!

// What the engine's registry holds: the library's devices, the master's plate and limiter among its WASM ones, and the app's sine core.
const devices = new DeviceRegistry([
  ...libraryDevices.list(),
  plateDescriptor,
  limiterDescriptor,
  instrument(BUILT_IN_INSTRUMENT),
])

/** The plate as a piece starts with it: first on the master, every knob where the device has it by default. */
const PLATE = {
  id: 'reverb',
  deviceId: 'plate-reverb',
  params: { mix: 0.35, decay: 0.7, damping: 0.3, predelayMs: 20 },
  bypass: false,
}

/** The limiter as a piece starts with it. */
const LIMITER = {
  id: 'ambient-limiter-1',
  deviceId: MASTER_LIMITER,
  params: { ceiling: -0.3, gain: 0, release: 1.5, ride: 1, autoGain: 12 },
  bypass: false,
}

/** The limiter as a piece from before it is given one: as it was then, without auto gain. */
const EARLIER_LIMITER = { ...LIMITER, params: { ceiling: -1, gain: 0, release: 1.5, ride: 1 } }

/** A piece as a build before the master's limiter saved it: nothing on its master, the plate neither, and no word on either. */
function savedBeforeTheLimiter(sampleId = 7) {
  const old = parseScore(serializeScore(withSound(sampleId).score))
  old.master.inserts = []
  delete old.meta
  return new ScoreDocument(old)
}

/**
 * A piece as a build from before the master's plate was an effect of its
 * chain saved it: no plate on the master, and the plate's knobs in
 * `meta.reverb`, or no entry at all for one from before they were kept.
 */
function savedBeforeThePlate(reverb?: JsonValue, sampleId = 7) {
  const old = parseScore(serializeScore(withSound(sampleId).score))
  old.master.inserts = old.master.inserts.filter((device) => device.id !== MASTER_REVERB)
  const { [REVERB_META]: _carried, ...meta } = old.meta ?? {}
  old.meta = reverb === undefined ? meta : { ...meta, [REVERB_META]: reverb }
  return new ScoreDocument(old)
}

function withSound(sampleId: number, name = 'Rain') {
  const document = new ScoreDocument(createArrangementScore())
  for (const op of soundOps(document.score, { sampleId, name, url: '/rain.wav', colour: 2 })) {
    document.apply(op)
  }
  return document
}

describe('arrangement score', () => {
  it('starts as a valid score with the clips group and the loop', () => {
    const score = createArrangementScore()
    expect(validateScore(score)).toEqual([])
    expect(score.groups.map((group) => group.id)).toEqual([CLIPS_GROUP])
    expect(score.transport.loop).toEqual({ enabled: true, lengthSec: LOOP_LENGTH_SEC })
    expect(isArrangementScore(score)).toBe(true)
    expect(isArrangementScore(createScore())).toBe(false)
  })

  it('starts with the track the keys play: the sine core, straight into the master', () => {
    const score = createArrangementScore()
    expect(validateScore(score, { devices })).toEqual([])
    expect(score.tracks).toEqual([
      expect.objectContaining({
        kind: 'instrument',
        id: SYNTH_TRACK,
        destination: { kind: 'master' },
        // At its own level: three notes pressed all the way in stay under full scale.
        device: { id: 'sine-1', deviceId: BUILT_IN_INSTRUMENT, params: { gain: SINE_GAIN }, bypass: false },
      }),
      // The live input, beside it: a strip of its own and no effects yet.
      { kind: 'live', id: INPUT_TRACK, name: 'Live input', destination: { kind: 'master' }, strip: defaultStrip() },
    ])
    const synth = findTrack(score, SYNTH_TRACK)
    expect(instrumentOf(score)).toBe(synth?.kind === 'instrument' ? synth.device : undefined)
    expect(instrumentOf(createScore())).toBeNull()
    // The track is no sound's: the field and the mixer do not list it.
    expect(brushTracksOf(score)).toEqual([])
    expect(upgradeOps(score)).toEqual([])
  })

  it('starts with a limiter on the master that turns a quiet mix up to a ceiling at -0.3 dB', () => {
    const score = createArrangementScore()
    // Last, behind the plate.
    expect(score.master.inserts).toEqual([PLATE, LIMITER])
    expect(masterLimiterOf(score)).toEqual(LIMITER)
    // And which version of a device its numbers are written for: today's (`device-versions.ts`),
    // as the pan its levels are written for is (`one-channel.ts`).
    expect(score.meta).toEqual({
      [MASTER_LIMITER_META]: { given: true },
      [MIX_META]: { held: true },
      // The plate is on the chain: there is none for an earlier build's entry to carry.
      [REVERB_META]: { mix: 0 },
      deviceVersions: { compressor: 2, filter: 2 },
      oneChannel: { pan: 2 },
    })
    // What the Limit cell of the Master strip sets it to: the device's own "Full level".
    expect(MASTER_LIMITER_PARAMS).toEqual(
      patchDeviceParams(limiterDescriptor, { deviceId: MASTER_LIMITER, preset: 'Full level' }),
    )
    // Nothing is pushed into it by hand: what it turns up is its own to find.
    expect(MASTER_LIMITER_PARAMS.gain).toBe(0)
    expect(MASTER_LIMITER_PARAMS[LIMITER_AUTO_GAIN]).toBe(12)
    expect(upgradeOps(score)).toEqual([])
    expect(repairOps(score, devices)).toEqual([])
  })

  it('keeps the limiter as it was for a piece from before it: very soft, a ceiling at -1 dB, no auto gain', () => {
    expect(EARLIER_MASTER_LIMITER_PARAMS).toEqual(EARLIER_LIMITER.params)
    // The device's own "Master", which leaves Auto gain where it starts: off.
    expect(patchDeviceParams(limiterDescriptor, { deviceId: MASTER_LIMITER, preset: 'Master' })).toEqual({
      ...EARLIER_MASTER_LIMITER_PARAMS,
      [LIMITER_AUTO_GAIN]: 0,
    })
    // And a piece saved with that limiter is what it was: nothing is added to it when it is opened.
    const saved = new ScoreDocument(createArrangementScore())
    saved.apply({ type: 'device.replace', id: LIMITER.id, device: EARLIER_LIMITER })
    const opened = parseScore(serializeScore(saved.score))
    expect(upgradeOps(opened)).toEqual([])
    expect(repairOps(opened, devices)).toEqual([])
    expect(masterLimiterOf(opened)).toEqual(EARLIER_LIMITER)
  })

  it('gives a piece saved before the limiter one, after what its master has', () => {
    const document = savedBeforeTheLimiter()
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'echo', deviceId: 'utility', params: {}, bypass: false },
    })
    expect(masterLimiterOf(document.score)).toBeNull()
    for (const op of upgradeOps(document.score)) document.apply(op)
    // Such a piece played the plate the engine kept, which is carried onto the chain in front of all of it.
    expect(document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'echo', 'ambient-limiter-1'])
    expect(masterReverbOf(document.score)).toEqual(PLATE)
    // The soft one it would have been given before: the piece is not turned up when it is opened.
    expect(masterLimiterOf(document.score)).toEqual(EARLIER_LIMITER)
    expect(validateScore(document.score, { devices })).toEqual([])
    expect(upgradeOps(document.score)).toEqual([])
  })

  it('leaves a limiter a saved piece has as it is, switched off or turned', () => {
    const document = savedBeforeTheLimiter()
    const own = { ...LIMITER, id: 'ambient-limiter-4', params: { ...LIMITER.params, gain: 6 }, bypass: true }
    document.apply({ type: 'device.add', owner: 'master', device: own })
    for (const op of upgradeOps(document.score)) document.apply(op)
    expect(document.score.master.inserts).toEqual([PLATE, own])
    expect(upgradeOps(document.score)).toEqual([])
  })

  it('gives the limiter once: taken off the master, it stays off when the piece is opened again', () => {
    const document = new ScoreDocument(createArrangementScore())
    document.apply({ type: 'device.remove', id: LIMITER.id })
    const opened = parseScore(serializeScore(document.score))
    expect(opened.master.inserts).toEqual([PLATE])
    expect(upgradeOps(opened)).toEqual([])
    // So does one that was switched off.
    const off = new ScoreDocument(createArrangementScore())
    off.apply({ type: 'device.bypass', device: LIMITER.id, bypass: true })
    expect(upgradeOps(parseScore(serializeScore(off.score)))).toEqual([])
    expect(off.score.master.inserts).toEqual([PLATE, { ...LIMITER, bypass: true }])
  })

  it('adds an effect to the master in front of the limiter while that is last, and anywhere else at the end', () => {
    const document = withSound(7)
    // Behind the plate, which is first.
    expect(addedEffectIndex(document.score, 'master')).toBe(1)
    expect(addedEffectIndex(document.score, SYNTH_TRACK)).toBeUndefined()
    expect(addedEffectIndex(document.score, 'brush-7')).toBeUndefined()
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'echo', deviceId: 'utility', params: {}, bypass: false },
      index: addedEffectIndex(document.score, 'master'),
    })
    expect(document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'echo', LIMITER.id])
    expect(addedEffectIndex(document.score, 'master')).toBe(2)
    // Moved in front by hand, or taken off: an effect goes at the end like anywhere else.
    document.apply({ type: 'device.move', id: LIMITER.id, index: 0 })
    expect(addedEffectIndex(document.score, 'master')).toBeUndefined()
    document.apply({ type: 'device.remove', id: LIMITER.id })
    expect(addedEffectIndex(document.score, 'master')).toBeUndefined()
  })

  it('loads a chain on the master behind the plate and in front of the limiter, which stay as they are', () => {
    const document = withSound(7)
    document.apply({ type: 'device.bypass', device: LIMITER.id, bypass: true })
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'echo', deviceId: 'utility', params: {}, bypass: false },
      index: 1,
    })
    const chain = { effects: [{ deviceId: 'utility', params: { pan: 0.5 } }, { deviceId: 'utility' }] }
    // As the engine loads one: the plate is the piece's own room while it is first, and a chain is what comes after it.
    const pinned = masterChainPinned(document.score)
    expect(pinned).toBe(1)
    document.apply({ type: 'batch', ops: chainOps(document.score, 'master', chain, pinned), label: 'Load' })
    expect(document.score.master.inserts).toEqual([
      PLATE,
      { id: 'utility-1', deviceId: 'utility', params: { pan: 0.5 }, bypass: false },
      { id: 'utility-2', deviceId: 'utility', params: {}, bypass: false },
      { ...LIMITER, bypass: true },
    ])
    // One undo puts back what was there.
    document.undo()
    expect(document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'echo', LIMITER.id])
  })

  it('lets a chain with a limiter of its own take the place of the master\'s, and replaces any other chain whole', () => {
    const document = withSound(7)
    const chain = { effects: [{ deviceId: 'utility' }, { deviceId: MASTER_LIMITER, params: { ceiling: -2 } }] }
    document.apply({ type: 'batch', ops: chainOps(document.score, 'master', chain), label: 'Load' })
    expect(document.score.master.inserts).toEqual([
      { id: 'utility-1', deviceId: 'utility', params: {}, bypass: false },
      // How far the piece is turned up goes over to it: the chain did not say.
      { id: 'ambient-limiter-2', deviceId: MASTER_LIMITER, params: { ceiling: -2, autoGain: 12 }, bypass: false },
    ])
    // A sound's chain goes after its trim, and nothing of it stays.
    document.apply({
      type: 'device.add',
      owner: 'brush-7',
      device: { id: 'old', deviceId: 'utility', params: {}, bypass: false },
    })
    document.apply({
      type: 'batch',
      ops: chainOps(document.score, 'brush-7', { effects: [{ deviceId: 'utility' }] }, 1),
      label: 'Load',
    })
    expect(findTrack(document.score, 'brush-7')?.strip.inserts.map((device) => device.id)).toEqual([
      'brush-7-trim',
      'utility-2',
    ])
  })


  it('leaves a chain\'s own limiter the Auto gain the chain names, on it or in its preset', () => {
    const own = (effect: { deviceId: string; preset?: string; params?: Record<string, number> }, named?: Parameters<typeof chainOps>[4]) => {
      const document = withSound(7)
      document.apply({ type: 'batch', ops: chainOps(document.score, 'master', { effects: [effect] }, 0, named), label: 'Load' })
      return document.score.master.inserts[0]
    }
    expect(own({ deviceId: MASTER_LIMITER, params: { autoGain: 0 } }).params).toEqual({ autoGain: 0 })
    expect(own({ deviceId: MASTER_LIMITER, params: { autoGain: 6 } }).params).toEqual({ autoGain: 6 })
    // The engine knows what a preset names; without it only the device's own settings are read.
    const presets = (device: { preset?: string; params?: Record<string, number> }) => ({
      ...(device.preset === 'Full and dense' ? { gain: 3, autoGain: 12 } : {}),
      ...device.params,
    })
    expect(own({ deviceId: MASTER_LIMITER, preset: 'Full and dense' }, presets)).toEqual({
      id: 'ambient-limiter-2',
      deviceId: MASTER_LIMITER,
      preset: 'Full and dense',
      params: {},
      bypass: false,
    })
    expect(own({ deviceId: MASTER_LIMITER, preset: 'Master' }, presets).params).toEqual({ autoGain: 12 })
  })

  it('gives the last of a chain\'s limiters the piece\'s Auto gain, and none where the piece has none', () => {
    const chain = {
      effects: [{ deviceId: MASTER_LIMITER, params: { ceiling: -6 } }, { deviceId: 'utility' }, { deviceId: MASTER_LIMITER }],
    }
    const document = withSound(7)
    document.apply({ type: 'device.setParam', device: LIMITER.id, param: 'autoGain', value: 7 })
    document.apply({ type: 'batch', ops: chainOps(document.score, 'master', chain), label: 'Load' })
    expect(document.score.master.inserts.map((device) => device.params)).toEqual([{ ceiling: -6 }, {}, { autoGain: 7 }])

    // Auto gain off, a limiter switched off, a piece from before it: nothing is added to go over.
    const off = withSound(7)
    off.apply({ type: 'device.setParam', device: LIMITER.id, param: 'autoGain', value: 0 })
    off.apply({ type: 'batch', ops: chainOps(off.score, 'master', chain), label: 'Load' })
    expect(off.score.master.inserts.map((device) => device.params)).toEqual([{ ceiling: -6 }, {}, {}])
    const bypassed = withSound(7)
    bypassed.apply({ type: 'device.bypass', device: LIMITER.id, bypass: true })
    bypassed.apply({ type: 'batch', ops: chainOps(bypassed.score, 'master', chain), label: 'Load' })
    expect(bypassed.score.master.inserts.map((device) => device.params)).toEqual([{ ceiling: -6 }, {}, {}])
  })
  it('adds a chain after the effects a strip has, in its order, as one step that takes nothing off', () => {
    const document = withSound(7)
    document.apply({
      type: 'device.add',
      owner: 'brush-7',
      device: { id: 'utility-1', deviceId: 'utility', params: { pan: -1 }, bypass: false },
    })
    // Two of one effect are two devices, and neither takes an id that is there.
    const chain = { effects: [{ deviceId: 'utility', params: { pan: 0.5 } }, { deviceId: 'utility', bypass: true }] }
    const ops = chainAddOps(document.score, 'brush-7', chain)
    expect(ops.map((op) => op.type)).toEqual(['device.add', 'device.add'])
    document.apply({ type: 'batch', ops, label: 'Add' })
    expect(findTrack(document.score, 'brush-7')?.strip.inserts).toEqual([
      expect.objectContaining({ id: 'brush-7-trim' }),
      { id: 'utility-1', deviceId: 'utility', params: { pan: -1 }, bypass: false },
      { id: 'utility-2', deviceId: 'utility', params: { pan: 0.5 }, bypass: false },
      { id: 'utility-3', deviceId: 'utility', params: {}, bypass: true },
    ])
    // The master has none of it, and one undo takes the whole chain back.
    expect(document.score.master.inserts).toEqual([PLATE, LIMITER])
    document.undo()
    expect(findTrack(document.score, 'brush-7')?.strip.inserts.map((device) => device.id)).toEqual(['brush-7-trim', 'utility-1'])
    // The instrument's strip and the input's take one the same way; a strip the piece does not have is said.
    document.apply({ type: 'batch', ops: chainAddOps(document.score, SYNTH_TRACK, chain), label: 'Add' })
    expect(findTrack(document.score, SYNTH_TRACK)?.strip.inserts.map((device) => device.id)).toEqual(['utility-2', 'utility-3'])
    expect(() => chainAddOps(document.score, 'brush-99', chain)).toThrow('The piece has no "brush-99" to add effects to')
  })

  it('adds a chain to the master in front of the limiter, without the limiter the chain ends in', () => {
    const document = withSound(7)
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'echo', deviceId: 'utility', params: {}, bypass: false },
      index: 1,
    })
    const chain = {
      effects: [{ deviceId: 'utility', params: { pan: 0.5 } }, { deviceId: 'utility' }, { deviceId: MASTER_LIMITER, params: { ceiling: -2 } }],
    }
    document.apply({ type: 'batch', ops: chainAddOps(document.score, 'master', chain), label: 'Add' })
    expect(document.score.master.inserts).toEqual([
      PLATE,
      { id: 'echo', deviceId: 'utility', params: {}, bypass: false },
      { id: 'utility-1', deviceId: 'utility', params: { pan: 0.5 }, bypass: false },
      { id: 'utility-2', deviceId: 'utility', params: {}, bypass: false },
      // The piece's own, as it was: its ceiling and its Auto gain are not the chain's to set here.
      LIMITER,
    ])
    document.undo()
    expect(document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'echo', LIMITER.id])

    // A limiter alone leaves nothing to add there.
    expect(chainAddOps(document.score, 'master', { effects: [{ deviceId: MASTER_LIMITER }] })).toEqual([])
    // One that is not the chain's last effect is one of its effects, and goes with them.
    const inside = { effects: [{ deviceId: MASTER_LIMITER, params: { ceiling: -6 } }, { deviceId: 'utility' }] }
    document.apply({ type: 'batch', ops: chainAddOps(document.score, 'master', inside), label: 'Add' })
    expect(document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'echo', 'ambient-limiter-2', 'utility-1', LIMITER.id])
    // A limiter of another kind is one of the chain's effects wherever it stands, its last place too: only the master's kind is left out.
    document.undo()
    const squashed = { effects: [{ deviceId: 'utility' }, { deviceId: 'fet-limiter', params: { input: 0.5 } }] }
    document.apply({ type: 'batch', ops: chainAddOps(document.score, 'master', squashed), label: 'Add' })
    expect(document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'echo', 'utility-1', 'fet-limiter-1', LIMITER.id])
  })

  it('adds a whole chain, its limiter too, at the end of a master whose limiter is not last, and of any other strip', () => {
    const chain = { effects: [{ deviceId: 'utility' }, { deviceId: MASTER_LIMITER, params: { ceiling: -2 } }] }
    // Taken off the master: the chain's own is the only ceiling there is.
    const bare = withSound(7)
    bare.apply({ type: 'device.remove', id: LIMITER.id })
    bare.apply({ type: 'batch', ops: chainAddOps(bare.score, 'master', chain), label: 'Add' })
    expect(bare.score.master.inserts.map((device) => device.id)).toEqual(['reverb', 'utility-1', 'ambient-limiter-1'])
    // Moved in front of another effect by hand: what is added goes last, as one effect does.
    const moved = withSound(7)
    moved.apply({ type: 'device.add', owner: 'master', device: { id: 'echo', deviceId: 'utility', params: {}, bypass: false } })
    moved.apply({ type: 'batch', ops: chainAddOps(moved.score, 'master', chain), label: 'Add' })
    expect(moved.score.master.inserts.map((device) => device.id)).toEqual(['reverb', LIMITER.id, 'echo', 'utility-1', 'ambient-limiter-2'])
    // A sound's strip has no limiter of the piece's to keep last.
    const sound = withSound(7)
    sound.apply({ type: 'batch', ops: chainAddOps(sound.score, 'brush-7', chain), label: 'Add' })
    expect(findTrack(sound.score, 'brush-7')?.strip.inserts.map((device) => device.id)).toEqual([
      'brush-7-trim',
      'utility-1',
      'ambient-limiter-2',
    ])
  })

  it('starts on seed 1, and gives an arrangement saved before there was a seed the same one', () => {
    const score = createArrangementScore()
    expect(score.transport.seed).toBe(1)
    const old = parseScore(serializeScore(withSound(7).score))
    delete old.transport.seed
    const document = new ScoreDocument(old)
    expect(upgradeOps(document.score)).toEqual([{ type: 'transport.seed', seed: 1 }])
    for (const op of upgradeOps(document.score)) document.apply(op)
    expect(document.score.transport.seed).toBe(1)
    expect(validateScore(document.score, { devices })).toEqual([])
    expect(upgradeOps(document.score)).toEqual([])
    // A seed the piece has is left alone.
    document.apply({ type: 'transport.seed', seed: 77 })
    expect(upgradeOps(document.score)).toEqual([])
    expect(document.score.transport.seed).toBe(77)
  })

  it('gives an arrangement saved before the instrument was in it the same track, first', () => {
    const saved = withSound(7)
    const old = parseScore(serializeScore(saved.score))
    old.tracks = old.tracks.filter((track) => track.id !== SYNTH_TRACK && track.id !== INPUT_TRACK)
    const document = new ScoreDocument(old)
    expect(instrumentOf(document.score)).toBeNull()

    for (const op of upgradeOps(document.score)) document.apply(op)
    expect(document.score.tracks.map((track) => track.id)).toEqual([SYNTH_TRACK, INPUT_TRACK, 'brush-7'])
    expect(instrumentOf(document.score)).toEqual({
      id: 'sine-1',
      deviceId: BUILT_IN_INSTRUMENT,
      params: {},
      bypass: false,
    })
    expect(validateScore(document.score, { devices })).toEqual([])
    expect(upgradeOps(document.score)).toEqual([])
  })

  it('gives an arrangement saved before the live input was in it a track for it, after the keys', () => {
    const old = parseScore(serializeScore(withSound(7).score))
    old.tracks = old.tracks.filter((track) => track.id !== INPUT_TRACK)
    const document = new ScoreDocument(old)

    for (const op of upgradeOps(document.score)) document.apply(op)
    expect(document.score.tracks.map((track) => track.id)).toEqual([SYNTH_TRACK, INPUT_TRACK, 'brush-7'])
    expect(findTrack(document.score, INPUT_TRACK)).toEqual({
      kind: 'live',
      id: INPUT_TRACK,
      name: 'Live input',
      destination: { kind: 'master' },
      strip: defaultStrip(),
    })
    expect(validateScore(document.score, { devices })).toEqual([])
    expect(upgradeOps(document.score)).toEqual([])
  })

  it('starts with the Master fader where the app has always had it, and writes that into a piece saved before it was kept', () => {
    expect(createArrangementScore().master.level).toBe(DEFAULT_MASTER_GAIN)

    // Such a piece has the library's own level, which the app never played it at.
    const old = parseScore(serializeScore(withSound(7).score))
    old.master.level = 1
    delete old.meta![MIX_META]
    const document = new ScoreDocument(old)
    for (const op of upgradeOps(document.score)) document.apply(op)
    expect(document.score.master.level).toBe(DEFAULT_MASTER_GAIN)
    expect(document.score.meta?.[MIX_META]).toEqual({ held: true })
    expect(upgradeOps(document.score)).toEqual([])

    // Once: a fader pushed all the way up afterwards stays there when the piece is opened again.
    document.apply({ type: 'strip.set', owner: 'master', param: 'level', value: 1 })
    const reopened = new ScoreDocument(parseScore(serializeScore(document.score)))
    expect(upgradeOps(reopened.score)).toEqual([])
    expect(reopened.score.master.level).toBe(1)
  })

  it('finds an instance id no device in the arrangement has', () => {
    const document = withSound(7)
    expect(freshDeviceId(document.score, 'sine')).toBe('sine-2')
    expect(freshDeviceId(document.score, 'pad')).toBe('pad-1')
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'pad-1', deviceId: 'utility', params: {}, bypass: false },
    })
    expect(freshDeviceId(document.score, 'pad')).toBe('pad-2')
  })

  it('leaves the id a pedal on the picture names alone: a new effect does not come to lie where nobody laid it', () => {
    const document = withSound(7)
    document.apply({ type: 'device.add', owner: 'master', device: { id: 'utility-1', deviceId: 'utility', params: {}, bypass: false } })
    const pedal = { device: 'utility-1', x: 0.5, y: 0.5, size: 0.3, turn: 0 }
    document.apply({ type: 'score.setMeta', patch: { visuals: { pedals: [pedal] } } })
    // Its effect leaves the piece; the pedal stays, so that an undo brings both back.
    document.apply({ type: 'device.remove', id: 'utility-1' })

    expect(takenDeviceIds(document.score).has('utility-1')).toBe(true)
    expect(freshDeviceId(document.score, 'utility')).toBe('utility-2')

    // One of a chain that is added, and one of a chain that is loaded, where the engine names the devices.
    const added = chainAddOps(document.score, 'brush-7', { effects: [{ deviceId: 'utility' }, { deviceId: 'utility' }] })
    expect(added.map((op) => (op.type === 'device.add' ? op.device.id : op.type))).toEqual(['utility-2', 'utility-3'])
    const loaded = chainOps(document.score, 'brush-7', { effects: [{ deviceId: 'utility' }, { deviceId: 'utility' }] }, 1)
    expect(loaded.flatMap((op) => (op.type === 'device.add' ? [op.device.id] : []))).toEqual(['utility-2', 'utility-3'])

    // Once the pedal is taken off, the id is free again.
    document.apply({ type: 'score.setMeta', patch: { visuals: null } })
    expect(freshDeviceId(document.score, 'utility')).toBe('utility-1')
  })

  it('gives a device the engine named after one the piece still names the next free id of its kind', () => {
    const document = withSound(7)
    const pedal = { device: 'utility-1', x: 0.5, y: 0.5, size: 0.3, turn: 0 }
    document.apply({ type: 'score.setMeta', patch: { visuals: { pedals: [pedal] } } })
    const device = (id: string) => ({ id, deviceId: 'utility', params: {}, bypass: false })
    const ops: Operation[] = [
      { type: 'device.remove', id: 'sine-1' },
      { type: 'device.add', owner: 'master', device: device('utility-1') },
      { type: 'device.add', owner: 'master', device: device('utility-2') },
    ]

    const free = withFreeDeviceIds(document.score, ops)

    // Named anew in their order, past the id the pedal names.
    expect(free.map((op) => (op.type === 'device.add' ? op.device.id : op.type))).toEqual(['device.remove', 'utility-2', 'utility-3'])
    // Nothing to change: the same edits.
    expect(withFreeDeviceIds(document.score, ops.slice(2))).toEqual(ops.slice(2))
    // An instrument that stays the instance it is keeps its id.
    const stays: Operation = { type: 'device.replace', id: 'sine-1', device: { id: 'sine-1', deviceId: 'sine', params: {}, bypass: false } }
    expect(withFreeDeviceIds(document.score, [stays])).toEqual([stays])
  })

  it('names a sound’s parts after its sample, negative ids included', () => {
    expect(brushTrackName(7)).toBe('brush-7')
    expect(brushTrimId(7)).toBe('brush-7-trim')
    expect(brushLaneId(-3)).toBe('brush--3-level')
    expect(brushSampleId('brush-7')).toBe(7)
    expect(brushSampleId('brush--3')).toBe(-3)
    expect(brushSampleId('brush-7-trim')).toBeNull()
    expect(brushSampleId('synth')).toBeNull()
  })

  it('gives a sound a source, a track into the clips group with a trim, and a lane on the trim', () => {
    const { score } = withSound(7)
    expect(validateScore(score, { devices })).toEqual([])
    expect(score.sources).toEqual([{ id: '7', url: '/rain.wav', meta: { colour: 2, name: 'Rain' } }])
    expect(soundMeta(score.sources[0])).toEqual({ name: 'Rain', colour: 2, local: undefined })
    const [{ sampleId, track }] = brushTracksOf(score)
    expect(brushTracksOf(score)).toHaveLength(1)
    expect(sampleId).toBe(7)
    expect(track.destination).toEqual({ kind: 'group', id: CLIPS_GROUP })
    expect(track.lookaheadSec).toBe(0.2)
    expect(track.strip.inserts).toEqual([
      { id: 'brush-7-trim', deviceId: 'utility', params: {}, bypass: false },
    ])
    expect(score.lanes).toEqual([
      {
        id: 'brush-7-level',
        target: { kind: 'device', device: 'brush-7-trim', param: 'gainDb' },
        defaultValue: 0,
        breakpoints: [],
      },
    ])
    expect(soundOps(score, { sampleId: 7, name: 'Rain' })).toEqual([])
  })

  it('marks a local file and keeps no address for it', () => {
    const document = new ScoreDocument(createArrangementScore())
    for (const op of soundOps(document.score, { sampleId: -1, name: 'kick.wav', url: 'blob:x' })) {
      document.apply(op)
    }
    expect(document.score.sources).toEqual([{ id: '-1', meta: { local: true, name: 'kick.wav' } }])
  })

  it('keeps a file of the desktop app’s watched folder the same way: by name, with no address', () => {
    // The address is the shell's, good on this computer only; another machine finds the sound by its name.
    const document = new ScoreDocument(createArrangementScore())
    const watched = { sampleId: -2, name: 'Rain on the roof.m4a', url: `/watched-folder/${'b'.repeat(32)}?v=2000-4000` }
    for (const op of soundOps(document.score, watched)) document.apply(op)
    expect(document.score.sources).toEqual([{ id: '-2', meta: { local: true, name: 'Rain on the roof.m4a' } }])
  })

  it('moves a setting the device has no parameter for off the device and keeps it with the piece, and leaves a sound document alone', () => {
    const document = withSound(7)
    expect(repairOps(document.score, devices)).toEqual([])
    expect(isRenderable(document.score, devices)).toBe(true)

    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'trim', deviceId: 'utility', params: { pan: 0.5, later: 3, alsoLater: 1 }, bypass: false },
    })
    expect(isRenderable(document.score, devices)).toBe(false)
    for (const op of repairOps(document.score, devices)) document.apply(op)
    expect(isRenderable(document.score, devices)).toBe(true)
    expect(document.score.master.inserts).toEqual([
      PLATE,
      LIMITER,
      { id: 'trim', deviceId: 'utility', params: { pan: 0.5 }, bypass: false },
    ])
    // Off the device, and in what a save writes.
    expect(document.score.meta?.[KEPT_META]).toEqual({
      params: { trim: { deviceId: 'utility', params: { later: 3, alsoLater: 1 } } },
    })
    expect(keptParamsOf(parseScore(serializeScore(document.score)))).toEqual({
      trim: { deviceId: 'utility', params: { later: 3, alsoLater: 1 } },
    })
    // Asked again, and by a build that has no more than this one: nothing.
    expect(repairOps(document.score, devices)).toEqual([])
    expect(restoreOps(document.score, devices)).toEqual([])
  })

  it('gives a kept setting back to the device in a build that has the parameter, within its range', () => {
    const document = withSound(7)
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'trim', deviceId: 'utility', params: { pan: 0.5, later: 3, alsoLater: 1 }, bypass: false },
    })
    for (const op of repairOps(document.score, devices)) document.apply(op)

    // The later build: its utility has one of the two.
    const utility = devices.describe('utility')
    const later = new DeviceRegistry([
      ...devices.list().filter((device) => device.id !== 'utility'),
      { ...utility, params: { ...utility.params, later: { id: 900, name: 'Later', min: 0, max: 2, default: 1, taper: 'linear', unit: '' } } },
    ])
    for (const op of restoreOps(document.score, later)) document.apply(op)
    expect(document.score.master.inserts[2]).toEqual({
      id: 'trim',
      deviceId: 'utility',
      // A value from when the knob reached further stops where its range does now.
      params: { pan: 0.5, later: 2 },
      bypass: false,
    })
    expect(keptParamsOf(document.score)).toEqual({ trim: { deviceId: 'utility', params: { alsoLater: 1 } } })
    expect(isRenderable(document.score, later)).toBe(true)
    expect(restoreOps(document.score, later)).toEqual([])
  })

  /** A build whose utility has the knob `later`, up to `max`. */
  function withLaterKnob(max: number): DeviceRegistry {
    const utility = devices.describe('utility')
    return new DeviceRegistry([
      ...devices.list().filter((device) => device.id !== 'utility'),
      { ...utility, params: { ...utility.params, later: { id: 900, name: 'Later', min: 0, max, default: 1, taper: 'linear', unit: '' } } },
    ])
  }

  it('leaves a kept setting where the device was given a value since, and holds on to one whose device has left', () => {
    const document = withSound(7)
    const add = (id: string, deviceId: string) =>
      document.apply({ type: 'device.add', owner: 'master', device: { id, deviceId, params: { later: 3 }, bypass: false } })
    add('trim', 'utility')
    add('trim-2', 'utility')
    for (const op of repairOps(document.score, devices)) document.apply(op, { history: false })
    expect(Object.keys(keptParamsOf(document.score))).toEqual(['trim', 'trim-2'])

    const later = withLaterKnob(4)
    // Turned in a build that has the knob, with the kept value still beside it: the turn stands.
    document.apply({ type: 'device.setParam', device: 'trim', param: 'later', value: 0.25 })
    document.apply({ type: 'device.remove', id: 'trim-2' })
    for (const op of restoreOps(document.score, later)) document.apply(op, { history: false })
    expect(document.score.master.inserts[2].params).toEqual({ later: 0.25 })
    // The one whose device was taken off stays kept: the undo that brings the device back finds it.
    expect(keptParamsOf(document.score)).toEqual({ 'trim-2': { deviceId: 'utility', params: { later: 3 } } })
    document.undo()
    for (const op of restoreOps(document.score, later)) document.apply(op, { history: false })
    expect(document.score.master.inserts.find((device) => device.id === 'trim-2')?.params).toEqual({ later: 3 })
    expect(document.score.meta?.[KEPT_META]).toBeUndefined()
  })

  it('hands no new device the instance id that settings are kept under', () => {
    const document = withSound(7)
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'utility-1', deviceId: 'utility', params: { later: 3 }, bypass: false },
    })
    for (const op of repairOps(document.score, devices)) document.apply(op, { history: false })
    document.apply({ type: 'device.remove', id: 'utility-1' })
    // The id is free in the document, and is not handed out: what is kept under it was another device's.
    const id = freshDeviceId(document.score, 'utility')
    expect(id).toBe('utility-2')
    document.apply({ type: 'device.add', owner: 'master', device: { id, deviceId: 'utility', params: {}, bypass: false } })
    for (const op of restoreOps(document.score, withLaterKnob(4))) document.apply(op, { history: false })
    expect(document.score.master.inserts.find((device) => device.id === id)?.params).toEqual({})
  })

  it('holds a kept setting to the device it was taken off: the same kind, on the same preset', () => {
    const document = withSound(7)
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'trim', deviceId: 'utility', preset: 'Init', params: { later: 3 }, bypass: false },
    })
    const presets = new DeviceRegistry([
      ...devices.list().filter((device) => device.id !== 'utility'),
      { ...devices.describe('utility'), presets: { Init: {}, Other: {} } },
    ])
    for (const op of repairOps(document.score, presets)) document.apply(op, { history: false })
    const kept = keptParamsOf(document.score)
    expect(kept).toEqual({ trim: { deviceId: 'utility', preset: 'Init', params: { later: 3 } } })
    const trim = document.score.master.inserts[2]
    expect(keptFor(kept, trim)).toEqual(kept.trim)
    // Another preset loaded since: the setting was the other sound's, and waits for it.
    expect(keptFor(kept, { ...trim, preset: 'Other' })).toBeNull()
    expect(keptFor(kept, { ...trim, preset: undefined })).toBeNull()
    // Another kind of device under the id, or another device.
    expect(keptFor(kept, { ...trim, deviceId: 'tape-echo' })).toBeNull()
    expect(keptFor(kept, { ...trim, id: 'trim-2' })).toBeNull()
  })

  it('keeps a setting for a device a piece names by an id it had before, and finds it under the id of today', () => {
    const stock = new DeviceRegistry()
    registerStockWasmDevices(stock)
    stock.register(instrument(BUILT_IN_INSTRUMENT))
    const document = withSound(7)
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'verb', deviceId: 'dattorro', params: { later: 3 }, bypass: false },
    })
    for (const op of repairOps(document.score, stock)) document.apply(op, { history: false })
    const kept = keptParamsOf(document.score)
    expect(kept).toEqual({ verb: { deviceId: 'plate-reverb', params: { later: 3 } } })
    // As the piece comes in it still names the former id; the arrangement moves it on to the id of today.
    expect(keptFor(kept, document.score.master.inserts[2])).toEqual(kept.verb)
    expect(keptFor(kept, { ...document.score.master.inserts[2], deviceId: 'plate-reverb' })).toEqual(kept.verb)
  })

  it('leaves what another build wrote under the entry as it is, and moves kept settings with a device given a new id', () => {
    const document = withSound(7)
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'trim', deviceId: 'utility', params: { later: 3 }, bypass: false },
    })
    // A later build's own keeping: a key this build does not read, and an entry in a shape it does not read.
    document.apply({ type: 'score.setMeta', patch: { [KEPT_META]: { lanes: ['a'], params: { other: { shape: 2 } } } } })
    for (const op of repairOps(document.score, devices)) document.apply(op, { history: false })
    expect(document.score.meta?.[KEPT_META]).toEqual({
      lanes: ['a'],
      params: { other: { shape: 2 }, trim: { deviceId: 'utility', params: { later: 3 } } },
    })

    expect(keptRenameOps(document.score, new Map([['nothing-kept', 'x']]))).toEqual([])
    for (const op of keptRenameOps(document.score, new Map([['trim', 'utility-4']]))) document.apply(op)
    expect(document.score.meta?.[KEPT_META]).toEqual({
      lanes: ['a'],
      params: { other: { shape: 2 }, 'utility-4': { deviceId: 'utility', params: { later: 3 } } },
    })
    // Given back in a build that has the knob, the entry keeps what was not this build's to read.
    document.apply({ type: 'device.remove', id: 'trim' })
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'utility-4', deviceId: 'utility', params: {}, bypass: false },
    })
    for (const op of restoreOps(document.score, withLaterKnob(4))) document.apply(op, { history: false })
    expect(document.score.master.inserts.find((device) => device.id === 'utility-4')?.params).toEqual({ later: 3 })
    expect(document.score.meta?.[KEPT_META]).toEqual({ lanes: ['a'], params: { other: { shape: 2 } } })
  })

  it('takes nothing out of a piece for a device or a preset the registry lacks: those are stood in for, not mended', () => {
    const document = withSound(7)
    document.apply({
      type: 'device.add',
      owner: 'brush-7',
      device: { id: 'gone', deviceId: 'no-such-device', params: { amount: 1 }, bypass: false },
    })
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'trim', deviceId: 'utility', preset: 'No Such Preset', params: { pan: 0.5 }, bypass: false },
    })
    expect(repairOps(document.score, devices)).toEqual([])
    // Without a stand-in the piece is one this build cannot render, and is set aside whole.
    expect(isRenderable(document.score, devices)).toBe(false)

    const withStandIns = new DeviceRegistry(devices.list())
    standInForUnknown(document.score, withStandIns)
    expect(repairOps(document.score, withStandIns)).toEqual([])
    expect(isRenderable(document.score, withStandIns)).toBe(true)
  })

  it('leaves alone a device saved under the name its preset had before it was renamed', () => {
    const tapeEcho = STOCK_WASM_DEVICES.find((device) => device.id === 'tape-echo')!
    expect(tapeEcho.presets).not.toHaveProperty('Space echo')
    const withEcho = new DeviceRegistry([...devices.list(), tapeEcho])
    const document = withSound(7)
    const echo = { id: 'echo', deviceId: 'tape-echo', preset: 'Space echo', params: { mix: 0.2 }, bypass: false }
    document.apply({ type: 'device.add', owner: 'master', device: echo })
    expect(isRenderable(document.score, withEcho)).toBe(true)
    expect(repairOps(document.score, withEcho)).toEqual([])
    expect(document.score.master.inserts).toContainEqual(echo)
  })

  it('keeps a device saved on a preset that was since retuned on the settings it was saved with', () => {
    const tape = STOCK_WASM_DEVICES.find((device) => device.id === 'tape')!
    // The retune goes by a new name; the name the piece was saved with loads what it loaded then.
    expect(tape.presets).not.toHaveProperty('Studio master')
    expect(presetParams(tape, resolvePreset(tape, 'Studio master')).drive).toBe(0.4)
    expect(presetParams(tape, resolvePreset(tape, 'Mastering deck')).drive).toBe(0.55)
    const withTape = new DeviceRegistry([...devices.list(), tape])
    const document = withSound(7)
    const saved = { id: 'tape-1', deviceId: 'tape', preset: 'Studio master', params: {}, bypass: false }
    document.apply({ type: 'device.add', owner: 'master', device: saved })
    expect(isRenderable(document.score, withTape)).toBe(true)
    expect(repairOps(document.score, withTape)).toEqual([])
    expect(document.score.master.inserts).toContainEqual(saved)
  })

  it('keeps the limiter in a piece for a build that has none, as a stand-in, and plays the rest', () => {
    const without = new DeviceRegistry([...libraryDevices.list(), plateDescriptor, instrument(BUILT_IN_INSTRUMENT)])
    const document = withSound(7)
    expect(isRenderable(document.score, without)).toBe(false)
    standInForUnknown(document.score, without)
    expect(repairOps(document.score, without)).toEqual([])
    expect(document.score.master.inserts).toEqual([PLATE, LIMITER])
    expect(isRenderable(document.score, without)).toBe(true)
    expect(without.describe(MASTER_LIMITER)).toMatchObject({ unavailable: true, name: 'Ambient Limiter' })
  })

  it('keeps an instrument this build lacks under the keys, as a stand-in, with its settings and its effects', () => {
    const registry = new DeviceRegistry(devices.list())
    const document = withSound(7)
    const playing = instrumentOf(document.score)!
    const later = { id: 'later-1', deviceId: 'no-such-instrument', preset: 'Its own', params: { tone: 0.4 }, bypass: false }
    document.apply({ type: 'device.replace', id: playing.id, device: later })
    document.apply({
      type: 'device.add',
      owner: SYNTH_TRACK,
      device: { id: 'trim', deviceId: 'utility', params: { pan: 0.5 }, bypass: false },
    })
    expect(isRenderable(document.score, registry)).toBe(false)

    standInForUnknown(document.score, registry)
    expect(repairOps(document.score, registry)).toEqual([])
    expect(isRenderable(document.score, registry)).toBe(true)
    expect(instrumentOf(document.score)).toEqual(later)
    expect(findTrack(document.score, SYNTH_TRACK)?.strip.inserts.map((device) => device.id)).toEqual(['trim'])
    expect(registry.describe('no-such-instrument')).toMatchObject({
      name: 'No Such Instrument',
      category: 'instrument',
      unavailable: true,
    })
  })

  it('keeps every setting of a device whose parameters are only known once it is loaded', () => {
    // A hosted plug-in: its descriptor has no parameter table to check against.
    const registry = new DeviceRegistry()
    registry.register(devices.describe('utility'))
    registry.register(devices.describe(MASTER_REVERB_DEVICE))
    registry.register(devices.describe(MASTER_LIMITER))
    registry.register(devices.describe(BUILT_IN_INSTRUMENT))
    registry.register({
      id: 'native:VST3-Verb-1-2',
      name: 'Verb',
      kind: 'native',
      category: 'plugin',
      version: 1,
      params: {},
      dynamicParams: true,
      create: () => Promise.reject(new Error('not loaded in this test')),
    })
    const document = withSound(7)
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: {
        id: 'verb',
        deviceId: 'native:VST3-Verb-1-2',
        params: { p12: 0.3, p40: 1 },
        bypass: false,
      },
    })
    expect(repairOps(document.score, registry)).toEqual([])
    expect(isRenderable(document.score, registry)).toBe(true)
  })
})

describe('the master’s plate in the document', () => {
  it('is the first effect of a new piece’s master, every knob written out where the device has it by default', () => {
    const score = createArrangementScore()
    expect(masterReverbOf(score)).toBe(score.master.inserts[0])
    expect(masterReverbOf(score)).toEqual(PLATE)
    expect(PLATE_DEFAULTS).toEqual(PLATE.params)
    expect(PLATE_DEFAULTS).toEqual(patchDeviceParams(plateDescriptor, { deviceId: MASTER_REVERB_DEVICE }))
    // It is on the chain: nothing is left for a piece of this build to carry over.
    expect(score.meta?.[REVERB_META]).toEqual({ mix: 0 })
    expect(mixUpgradeOps(score)).toEqual([])
    // A score that is no arrangement has none.
    expect(masterReverbOf(createScore())).toBeNull()
  })

  it('carries the plate of a piece saved before its knobs were kept onto the chain: first on the master, at its defaults', () => {
    const document = savedBeforeThePlate()
    expect(document.score.master.inserts).toEqual([LIMITER])
    expect(document.score.meta).not.toHaveProperty(REVERB_META)
    expect(masterReverbOf(document.score)).toBeNull()
    // Such a piece played the plate the engine kept, at its defaults.
    expect(earlierReverbOf(document.score)).toEqual(PLATE_DEFAULTS)
    const ops = mixUpgradeOps(document.score)
    expect(ops).toEqual([
      { type: 'device.add', owner: 'master', device: PLATE, index: 0 },
      { type: 'score.setMeta', patch: { reverb: { mix: 0 } } },
    ])
    // The engine brings a piece up to date with the same edits.
    expect(upgradeOps(document.score)).toEqual(ops)
    for (const op of ops) document.apply(op)
    expect(document.score.master.inserts).toEqual([PLATE, LIMITER])
    expect(document.score.meta?.[REVERB_META]).toEqual({ mix: 0 })
    expect(masterReverbOf(document.score)).toEqual(PLATE)
    // It is the piece this build makes.
    expect(document.score).toEqual(withSound(7).score)
    expect(validateScore(document.score, { devices })).toEqual([])
  })

  it('carries the plate on the knobs the piece kept, Decay and Damping held short of an endless tail, and leaves the entry its other words', () => {
    const document = savedBeforeThePlate({ mix: 0.6, decay: 1, damping: 0.995, predelayMs: 60 })
    expect(earlierReverbOf(document.score)).toEqual({ mix: 0.6, decay: 0.99, damping: 0.99, predelayMs: 60 })
    for (const op of mixUpgradeOps(document.score)) document.apply(op)
    expect(document.score.master.inserts).toEqual([
      { ...PLATE, params: { mix: 0.6, decay: 0.99, damping: 0.99, predelayMs: 60 } },
      LIMITER,
    ])
    // Its mix at 0 says there is nothing left to carry, and has an earlier build's own plate all the way down.
    expect(document.score.meta?.[REVERB_META]).toEqual({ mix: 0, decay: 1, damping: 0.995, predelayMs: 60 })
    expect(validateScore(document.score, { devices })).toEqual([])

    // A knob the entry does not name was at the plate's default.
    const turned = savedBeforeThePlate({ mix: 0.5 })
    for (const op of mixUpgradeOps(turned.score)) turned.apply(op)
    expect(masterReverbOf(turned.score)).toEqual({ ...PLATE, params: { ...PLATE.params, mix: 0.5 } })
    expect(turned.score.meta?.[REVERB_META]).toEqual({ mix: 0 })
  })

  it('reads an entry it cannot make sense of as the plate at its defaults, and a knob past its range as the end of it', () => {
    const odd = savedBeforeThePlate({ mix: 'wet', decay: 3, damping: null, predelayMs: 900 })
    expect(earlierReverbOf(odd.score)).toEqual({ mix: 0.35, decay: 0.99, damping: 0.3, predelayMs: 250 })
    for (const op of mixUpgradeOps(odd.score)) odd.apply(op)
    expect(masterReverbOf(odd.score)).toEqual({
      ...PLATE,
      params: { mix: 0.35, decay: 0.99, damping: 0.3, predelayMs: 250 },
    })
    expect(odd.score.meta?.[REVERB_META]).toEqual({ mix: 0, decay: 3, damping: null, predelayMs: 900 })

    const list = savedBeforeThePlate([0.5])
    expect(earlierReverbOf(list.score)).toEqual(PLATE_DEFAULTS)
    for (const op of mixUpgradeOps(list.score)) list.apply(op)
    expect(list.score.master.inserts).toEqual([PLATE, LIMITER])
    expect(list.score.meta?.[REVERB_META]).toEqual({ mix: 0 })
  })

  it('carries nothing for a plate that was turned all the way down, and leaves the entry as it is', () => {
    const entry = { mix: 0, decay: 0.9, damping: 0.3, predelayMs: 20 }
    const document = savedBeforeThePlate(entry)
    expect(mixUpgradeOps(document.score)).toEqual([])
    expect(upgradeOps(document.score)).toEqual([])
    expect(document.score.master.inserts).toEqual([LIMITER])
    expect(document.score.meta?.[REVERB_META]).toEqual(entry)
    expect(masterReverbOf(document.score)).toBeNull()
    // A mix under the knob's range was all the way down too.
    expect(mixUpgradeOps(savedBeforeThePlate({ mix: -1 }).score)).toEqual([])
  })

  it('carries the plate once: opened again there is nothing to carry, and a plate taken off by hand stays off', () => {
    const document = savedBeforeThePlate({ mix: 0.6, decay: 0.8 })
    for (const op of upgradeOps(document.score)) document.apply(op)
    expect(document.score.master.inserts.map((device) => device.id)).toEqual(['reverb', LIMITER.id])
    expect(mixUpgradeOps(document.score)).toEqual([])
    expect(upgradeOps(document.score)).toEqual([])
    const opened = new ScoreDocument(parseScore(serializeScore(document.score)))
    expect(mixUpgradeOps(opened.score)).toEqual([])
    expect(upgradeOps(opened.score)).toEqual([])

    opened.apply({ type: 'device.remove', id: MASTER_REVERB })
    expect(mixUpgradeOps(opened.score)).toEqual([])
    expect(upgradeOps(opened.score)).toEqual([])
    const again = parseScore(serializeScore(opened.score))
    expect(mixUpgradeOps(again)).toEqual([])
    expect(upgradeOps(again)).toEqual([])
    expect(again.master.inserts).toEqual([LIMITER])
  })

  it('carries nothing for a piece that has its plate on the chain and no entry: only this build puts it there', () => {
    const score = parseScore(serializeScore(withSound(7).score))
    const { [REVERB_META]: _said, ...meta } = score.meta ?? {}
    score.meta = meta
    expect(masterReverbOf(score)).toEqual(PLATE)
    expect(mixUpgradeOps(score)).toEqual([])
    expect(upgradeOps(score)).toEqual([])
  })

  it('carries a second plate where a build from before turned its own up beside the carried one: both were heard there', () => {
    const document = savedBeforeThePlate({ mix: 0.6 })
    for (const op of mixUpgradeOps(document.score)) document.apply(op)
    // That build opens the piece, shows its own plate at 0 beside the carried one, and its Mix is turned up there.
    document.apply({ type: 'score.setMeta', patch: { [REVERB_META]: { mix: 0.25 } } })
    for (const op of mixUpgradeOps(document.score)) document.apply(op)
    expect(document.score.master.inserts).toEqual([
      { ...PLATE, id: 'plate-reverb-1', params: { ...PLATE.params, mix: 0.25 } },
      { ...PLATE, params: { ...PLATE.params, mix: 0.6 } },
      LIMITER,
    ])
    expect(document.score.meta?.[REVERB_META]).toEqual({ mix: 0 })
    // The master's own is still the one this build carried.
    expect(masterReverbOf(document.score)).toBe(document.score.master.inserts[1])
    expect(mixUpgradeOps(document.score)).toEqual([])
  })

  it('puts the carried plate in front of what the master has: its effects and its limiter keep their order behind it', () => {
    const document = savedBeforeThePlate({ mix: 0.4 })
    const trim = { id: 'trim', deviceId: 'utility', params: { pan: 0.5 }, bypass: true }
    const echo = { id: 'echo', deviceId: 'utility', params: {}, bypass: false }
    document.apply({ type: 'device.add', owner: 'master', device: trim, index: 0 })
    document.apply({ type: 'device.add', owner: 'master', device: echo, index: 1 })
    for (const op of upgradeOps(document.score)) document.apply(op)
    expect(document.score.master.inserts).toEqual([
      { ...PLATE, params: { ...PLATE.params, mix: 0.4 } },
      trim,
      echo,
      LIMITER,
    ])
    expect(masterChainPinned(document.score)).toBe(1)
  })

  it('gives the carried plate an id of its own where another device goes by the plate’s: the master has no plate of its own then', () => {
    const document = savedBeforeThePlate({ mix: 0.4 })
    const other = { id: MASTER_REVERB, deviceId: 'utility', params: {}, bypass: false }
    document.apply({ type: 'device.add', owner: 'master', device: other, index: 0 })
    expect(masterReverbOf(document.score)).toBeNull()
    const carried = { ...PLATE, id: 'plate-reverb-1', params: { ...PLATE.params, mix: 0.4 } }
    expect(mixUpgradeOps(document.score)).toEqual([
      { type: 'device.add', owner: 'master', device: carried, index: 0 },
      { type: 'score.setMeta', patch: { reverb: { mix: 0 } } },
    ])
    for (const op of mixUpgradeOps(document.score)) document.apply(op)
    // It sounds as it did, in front of everything, and is an effect like any other.
    expect(document.score.master.inserts).toEqual([carried, other, LIMITER])
    expect(masterReverbOf(document.score)).toBeNull()
    expect(masterChainPinned(document.score)).toBe(0)
    expect(mixUpgradeOps(document.score)).toEqual([])
    expect(validateScore(document.score, { devices })).toEqual([])
  })

  it('finds the plate wherever it stands, on or off, and has a chain leave it only while it is the first thing on the master', () => {
    const document = withSound(7)
    expect(masterChainPinned(document.score)).toBe(1)
    // Switched off it is still the plate, and still first.
    document.apply({ type: 'device.bypass', device: MASTER_REVERB, bypass: true })
    expect(masterReverbOf(document.score)).toEqual({ ...PLATE, bypass: true })
    expect(masterChainPinned(document.score)).toBe(1)
    // With an effect in front of it, it is one of the effects a chain replaces.
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'echo', deviceId: 'utility', params: {}, bypass: false },
      index: 0,
    })
    expect(masterReverbOf(document.score)).toBe(document.score.master.inserts[1])
    expect(masterChainPinned(document.score)).toBe(0)
    document.apply({ type: 'device.move', id: MASTER_REVERB, index: 0 })
    expect(masterChainPinned(document.score)).toBe(1)
    // Taken off, there is none, and a plate under another id in its place is no plate of the master's own.
    document.apply({ type: 'device.remove', id: MASTER_REVERB })
    expect(masterReverbOf(document.score)).toBeNull()
    expect(masterChainPinned(document.score)).toBe(0)
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'plate-reverb-1', deviceId: MASTER_REVERB_DEVICE, params: {}, bypass: false },
      index: 0,
    })
    expect(masterReverbOf(document.score)).toBeNull()
    expect(masterChainPinned(document.score)).toBe(0)
  })

  it('leaves the plate first and the limiter last when a chain is loaded behind it, and lets a chain replace a plate moved from the head', () => {
    const document = withSound(7)
    const chain = { effects: [{ deviceId: 'utility' }, { deviceId: MASTER_LIMITER, params: { ceiling: -2 } }] }
    document.apply({
      type: 'batch',
      ops: chainOps(document.score, 'master', chain, masterChainPinned(document.score)),
      label: 'Load',
    })
    // The chain's own limiter takes the place of the piece's, behind the chain; the plate is not the chain's.
    const limiter = { id: 'ambient-limiter-2', deviceId: MASTER_LIMITER, params: { ceiling: -2, autoGain: 12 }, bypass: false }
    expect(document.score.master.inserts).toEqual([
      PLATE,
      { id: 'utility-1', deviceId: 'utility', params: {}, bypass: false },
      limiter,
    ])

    // A chain without a limiter goes between the two.
    const plain = { effects: [{ deviceId: 'utility', params: { pan: 0.5 } }] }
    document.apply({
      type: 'batch',
      ops: chainOps(document.score, 'master', plain, masterChainPinned(document.score)),
      label: 'Load',
    })
    const panned = { id: 'utility-2', deviceId: 'utility', params: { pan: 0.5 }, bypass: false }
    expect(document.score.master.inserts).toEqual([PLATE, panned, limiter])

    // Moved behind another effect, the plate comes off with the rest.
    document.apply({ type: 'device.move', id: MASTER_REVERB, index: 1 })
    expect(document.score.master.inserts).toEqual([panned, PLATE, limiter])
    document.apply({
      type: 'batch',
      ops: chainOps(document.score, 'master', plain, masterChainPinned(document.score)),
      label: 'Load',
    })
    expect(document.score.master.inserts).toEqual([{ ...panned, id: 'utility-1' }, limiter])
    expect(masterReverbOf(document.score)).toBeNull()
  })
})

/** A new piece with `entry` as its time entry, as a saved one would carry it. */
function withTime(entry: JsonValue): Score {
  const score = createArrangementScore()
  score.meta = { ...score.meta, [TIME_META]: entry }
  return score
}

/** The score after `ops`, applied the way a document applies them. */
function applied(score: Score, ops: Operation[]): Score {
  const document = new ScoreDocument(score)
  for (const op of ops) document.apply(op)
  return document.score
}

/** A piece of `bars` bars in `signature` at `bpm`, made by the operations the page makes it with. */
function pieceIn(signature: TimeSignature, bars: number, bpm = 120, by: TimeBase = 'bpm'): Score {
  let score = createArrangementScore()
  score = applied(score, tempoOps(score, bpm))
  score = applied(score, timeOps(score, { by, signature }))
  return applied(score, lengthOps(score, bars))
}

const FOUR_FOUR: PieceTime = { by: 'time', signature: { beats: 4, unit: 4 } }

describe('how a piece is read, and its signature, in the document', () => {
  it('is by time and in four four where the piece does not say', () => {
    const score = createArrangementScore()
    expect(score.meta).not.toHaveProperty(TIME_META)
    expect(timeOf(score)).toEqual({ by: 'time', signature: { beats: 4, unit: 4 } })
    expect(timeOf(score).signature).toBe(DEFAULT_SIGNATURE)
    expect(barBeatsIn(score)).toBe(4)
    // A score with no entries at all reads the same.
    expect(timeOf(createScore())).toEqual(FOUR_FOUR)
  })

  it('reads a piece told to go by tempo, in four four where it names no signature', () => {
    expect(timeOf(withTime({ by: 'bpm' }))).toEqual({ by: 'bpm', signature: { beats: 4, unit: 4 } })
    expect(barBeatsIn(withTime({ by: 'bpm' }))).toBe(4)
  })

  it('reads a signature, by time where the entry does not say how', () => {
    expect(timeOf(withTime({ beats: 3, unit: 4 }))).toEqual({ by: 'time', signature: { beats: 3, unit: 4 } })
    expect(barBeatsIn(withTime({ beats: 3, unit: 4 }))).toBe(3)
  })

  it('reads both together', () => {
    expect(timeOf(withTime({ by: 'bpm', beats: 6, unit: 8 }))).toEqual({ by: 'bpm', signature: { beats: 6, unit: 8 } })
    expect(barBeatsIn(withTime({ by: 'bpm', beats: 6, unit: 8 }))).toBe(3)
    expect(barBeatsIn(withTime({ by: 'bpm', beats: 7, unit: 8 }))).toBe(3.5)
  })

  it('takes four for whichever half of a signature is left out', () => {
    expect(timeOf(withTime({ beats: 3 })).signature).toEqual({ beats: 3, unit: 4 })
    expect(timeOf(withTime({ unit: 8 })).signature).toEqual({ beats: 4, unit: 8 })
  })

  it('reads an entry it cannot make sense of as time and four four', () => {
    expect(timeOf(withTime('bpm'))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime(['bpm', 3, 4]))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime(null))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime(7))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime({}))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime({ by: 'bars' }))).toEqual(FOUR_FOUR)
  })

  it('reads a signature the field cannot be in as four four, and still by tempo where the entry says so', () => {
    expect(timeOf(withTime({ beats: 0, unit: 4 }))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime({ beats: 3, unit: 3 }))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime({ beats: '3', unit: 4 }))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime({ beats: 3.5, unit: 4 }))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime({ beats: 40, unit: 4 }))).toEqual(FOUR_FOUR)
    expect(timeOf(withTime({ by: 'bpm', beats: 0, unit: 4 }))).toEqual({ by: 'bpm', signature: { beats: 4, unit: 4 } })
    expect(timeOf(withTime({ by: 'bpm', unit: 3 }))).toEqual({ by: 'bpm', signature: { beats: 4, unit: 4 } })
    expect(barBeatsIn(withTime({ by: 'bpm', beats: 0, unit: 4 }))).toBe(4)
  })

  it('writes nothing when the piece is already read that way', () => {
    expect(timeOps(createArrangementScore(), FOUR_FOUR)).toEqual([])
    const waltz: PieceTime = { by: 'bpm', signature: { beats: 3, unit: 4 } }
    expect(timeOps(withTime({ by: 'bpm', beats: 3, unit: 4 }), waltz)).toEqual([])
    // An entry that only reads as the default is as good as none.
    expect(timeOps(withTime({ by: 'time', beats: 4, unit: 4 }), FOUR_FOUR)).toEqual([])
  })

  it('leaves out how it is read for a piece read by time, and the signature for one in four four', () => {
    const score = createArrangementScore()
    expect(timeOps(score, { by: 'bpm', signature: { beats: 4, unit: 4 } })).toEqual([
      { type: 'score.setMeta', patch: { time: { by: 'bpm' } } },
    ])
    expect(timeOps(score, { by: 'time', signature: { beats: 3, unit: 4 } })).toEqual([
      { type: 'score.setMeta', patch: { time: { beats: 3, unit: 4 } } },
    ])
    expect(timeOps(score, { by: 'bpm', signature: { beats: 6, unit: 8 } })).toEqual([
      { type: 'score.setMeta', patch: { time: { by: 'bpm', beats: 6, unit: 8 } } },
    ])
  })

  it('writes the whole entry again when only half of it changes', () => {
    const score = withTime({ by: 'bpm', beats: 3, unit: 4 })
    expect(timeOps(score, { by: 'time', signature: { beats: 3, unit: 4 } })).toEqual([
      { type: 'score.setMeta', patch: { time: { beats: 3, unit: 4 } } },
    ])
    expect(timeOps(score, { by: 'bpm', signature: { beats: 4, unit: 4 } })).toEqual([
      { type: 'score.setMeta', patch: { time: { by: 'bpm' } } },
    ])
  })

  it('takes the entry away when the piece goes back to time and four four: it is saved as it was before there was a choice', () => {
    const plain = createArrangementScore()
    const before = serializeScore(plain)
    const byTempo = applied(plain, timeOps(plain, { by: 'bpm', signature: { beats: 7, unit: 8 } }))
    expect(byTempo.meta?.[TIME_META]).toEqual({ by: 'bpm', beats: 7, unit: 8 })
    expect(serializeScore(byTempo)).not.toBe(before)

    const ops = timeOps(byTempo, FOUR_FOUR)
    expect(ops).toEqual([{ type: 'score.setMeta', patch: { time: null } }])
    const back = applied(byTempo, ops)
    expect(back.meta).not.toHaveProperty(TIME_META)
    expect(timeOf(back)).toEqual(FOUR_FOUR)
    expect(serializeScore(back)).toBe(before)
  })
})

describe('the length of a piece in another signature, in the document', () => {
  it('makes a new document sixteen bars of four, whatever the field is read in as it is made', () => {
    setFieldTime('bpm', { beats: 3, unit: 4 })
    try {
      const score = createArrangementScore()
      expect(score.transport.loop.lengthSec).toBe(32)
      expect(barsOf(score)).toBe(16)
      expect(timeOf(score)).toEqual({ by: 'time', signature: { beats: 4, unit: 4 } })
    } finally {
      setFieldTime('time', DEFAULT_SIGNATURE)
    }
  })

  /**
   * The loop as a build from before a piece had a signature works it out: the
   * length entry's figure as whole bars of four beats, sixteen where there is
   * none, at the document's tempo.
   */
  function olderLoopSec(score: Score): number {
    const entry = score.meta?.[LENGTH_META]
    const written =
      typeof entry === 'object' && entry !== null && !Array.isArray(entry) && typeof entry.bars === 'number'
        ? entry.bars
        : 16
    const bars = Math.min(256, Math.max(1, Math.round(written)))
    return (bars * 4 * 60) / tempoOf(score)
  }

  /** The loop as this build works it out: the piece's own bars, each as long as its signature says. */
  function loopSec(score: Score): number {
    return (barsOf(score) * barBeatsIn(score) * 60) / tempoOf(score)
  }

  it('writes a piece in four four exactly as it was written before there were signatures', () => {
    const score = createArrangementScore()
    // Sixteen bars are what a piece is: nothing to write, and no length entry made.
    expect(lengthOps(score, 16)).toEqual([])
    expect(score.meta).not.toHaveProperty(LENGTH_META)
    expect(barsOf(score)).toBe(16)

    expect(lengthOps(score, 32)).toEqual([
      { type: 'score.setMeta', patch: { length: { bars: 32 } } },
      { type: 'transport.loop', lengthSec: 64 },
    ])
    const longer = applied(score, lengthOps(score, 32))
    expect(barsOf(longer)).toBe(32)
    expect(lengthOps(longer, 32)).toEqual([])
    expect(lengthOps(longer, 16)).toEqual([
      { type: 'score.setMeta', patch: { length: { bars: 16 } } },
      { type: 'transport.loop', lengthSec: 32 },
    ])
    expect(lengthOps(score, 1000)).toEqual([
      { type: 'score.setMeta', patch: { length: { bars: 256 } } },
      { type: 'transport.loop', lengthSec: 512 },
    ])
  })

  it('writes the same for a piece in four four that is read by tempo', () => {
    const score = withTime({ by: 'bpm' })
    expect(lengthOps(score, 16)).toEqual([])
    expect(lengthOps(score, 24)).toEqual([
      { type: 'score.setMeta', patch: { length: { bars: 24 } } },
      { type: 'transport.loop', lengthSec: 48 },
    ])
  })

  it('writes sixteen bars of three four as twelve bars of four, and reads them back as sixteen', () => {
    const waltz = withTime({ beats: 3, unit: 4 })
    expect(lengthOps(waltz, 16)).toEqual([
      { type: 'score.setMeta', patch: { length: { bars: 12 } } },
      { type: 'transport.loop', lengthSec: 24 },
    ])
    const sixteen = applied(waltz, lengthOps(waltz, 16))
    expect(sixteen.meta?.[LENGTH_META]).toEqual({ bars: 12 })
    expect(barsOf(sixteen)).toBe(16)
    expect(sixteen.transport.loop.lengthSec).toBe(24)
    // Nothing more to write once it says so.
    expect(lengthOps(sixteen, 16)).toEqual([])
  })

  it('writes five bars of three four as three and three quarter bars of four', () => {
    const waltz = withTime({ beats: 3, unit: 4 })
    expect(lengthOps(waltz, 5)).toEqual([
      { type: 'score.setMeta', patch: { length: { bars: 3.75 } } },
      { type: 'transport.loop', lengthSec: 7.5 },
    ])
    const five = applied(waltz, lengthOps(waltz, 5))
    expect(barsOf(five)).toBe(5)
    expect(lengthOps(five, 5)).toEqual([])
  })

  it('writes bars of seven eight and of twelve eight the same way', () => {
    const seven = pieceIn({ beats: 7, unit: 8 }, 16)
    expect(seven.meta?.[LENGTH_META]).toEqual({ bars: 14 })
    expect(barsOf(seven)).toBe(16)
    expect(seven.transport.loop.lengthSec).toBe(28)
    const five = pieceIn({ beats: 7, unit: 8 }, 5)
    expect(five.meta?.[LENGTH_META]).toEqual({ bars: 4.375 })
    expect(barsOf(five)).toBe(5)
    const twelve = pieceIn({ beats: 12, unit: 8 }, 8)
    expect(twelve.meta?.[LENGTH_META]).toEqual({ bars: 12 })
    expect(barsOf(twelve)).toBe(8)
    expect(twelve.transport.loop.lengthSec).toBe(24)
  })

  it('holds a length to the most bars the signature allows', () => {
    const waltz = withTime({ beats: 3, unit: 4 })
    // 341 bars of three are 1023 beats: 255.75 bars of four, 511.5 s at 120.
    expect(lengthOps(waltz, 1000)).toEqual([
      { type: 'score.setMeta', patch: { length: { bars: 255.75 } } },
      { type: 'transport.loop', lengthSec: 511.5 },
    ])
    expect(barsOf(applied(waltz, lengthOps(waltz, 1000)))).toBe(341)
    expect(barsOf(applied(waltz, lengthOps(waltz, 0)))).toBe(1)
  })

  it('counts in the bars of a signature the piece is about to take, where it is handed them', () => {
    const score = createArrangementScore()
    // Still in four four: sixteen bars of three are asked for in the same change as the signature.
    const ops = [...timeOps(score, { by: 'bpm', signature: { beats: 3, unit: 4 } }), ...lengthOps(score, 16, 3)]
    expect(ops).toEqual([
      { type: 'score.setMeta', patch: { time: { by: 'bpm', beats: 3, unit: 4 } } },
      { type: 'score.setMeta', patch: { length: { bars: 12 } } },
      { type: 'transport.loop', lengthSec: 24 },
    ])
    const waltz = applied(score, ops)
    expect(barsOf(waltz)).toBe(16)
    // What its sixteen bars of three would be in bars of four, and of six.
    expect(barsOf(waltz, 4)).toBe(12)
    expect(barsOf(waltz, 6)).toBe(8)
  })

  it('reads a piece with no length entry as the sixteen bars of four it always was, in the nearest bars of its own', () => {
    // 64 beats are 21 bars of three and a beat over.
    expect(barsOf(withTime({ beats: 3, unit: 4 }))).toBe(21)
    expect(barsOf(withTime({ beats: 6, unit: 4 }))).toBe(11)
    expect(barsOf(withTime({ by: 'bpm' }))).toBe(16)
    expect(barsOf(withTime({ beats: 2, unit: 4 }))).toBe(32)
  })

  it('writes a figure that only rounds to the piece’s bars as what the piece now is', () => {
    // A build from before signatures made a waltz 16 bars of four long: 21 bars of three and a beat.
    let score = withTime({ beats: 3, unit: 4 })
    score = applied(score, [{ type: 'score.setMeta', patch: { [LENGTH_META]: { bars: 16 } } }])
    expect(barsOf(score)).toBe(21)
    expect(lengthOps(score, 21)).toEqual([
      { type: 'score.setMeta', patch: { length: { bars: 15.75 } } },
      { type: 'transport.loop', lengthSec: 31.5 },
    ])
  })

  it('comes to the same seconds for a build from before signatures, where the piece is whole bars of four long', () => {
    // Eight bars of twelve eight are 48 beats: twelve bars of four.
    const twelveEight = pieceIn({ beats: 12, unit: 8 }, 8)
    expect(olderLoopSec(twelveEight)).toBe(24)
    expect(loopSec(twelveEight)).toBe(24)
    expect(twelveEight.transport.loop.lengthSec).toBe(24)

    // Sixteen bars of three four are 48 beats too.
    const threeFour = pieceIn({ beats: 3, unit: 4 }, 16)
    expect(olderLoopSec(threeFour)).toBe(24)
    expect(loopSec(threeFour)).toBe(24)
    expect(threeFour.transport.loop.lengthSec).toBe(24)

    // Eight bars of six eight are 24 beats: six bars of four.
    const sixEight = pieceIn({ beats: 6, unit: 8 }, 8)
    expect(olderLoopSec(sixEight)).toBe(12)
    expect(loopSec(sixEight)).toBe(12)
    expect(sixEight.transport.loop.lengthSec).toBe(12)

    // At another tempo, and read by time: 24 bars of three four at 90 are 72 beats, 48 s.
    const slower = pieceIn({ beats: 3, unit: 4 }, 24, 90, 'time')
    expect(slower.meta?.[LENGTH_META]).toEqual({ bars: 18 })
    expect(olderLoopSec(slower)).toBe(48)
    expect(loopSec(slower)).toBe(48)
    expect(slower.transport.loop.lengthSec).toBe(48)
  })

  it('comes to the nearest whole bars of four for that build where the piece is not', () => {
    // Five bars of three four are 15 beats, 7.5 s; the older build reads 3.75 as four bars, 8 s.
    const five = pieceIn({ beats: 3, unit: 4 }, 5)
    expect(loopSec(five)).toBe(7.5)
    expect(five.transport.loop.lengthSec).toBe(7.5)
    expect(olderLoopSec(five)).toBe(8)
  })

  it('keeps its bars when the tempo changes: the loop is that many bars of the signature at the new tempo', () => {
    const waltz = pieceIn({ beats: 3, unit: 4 }, 16)
    expect(tempoOps(waltz, 60)).toEqual([
      { type: 'tempo.set', segments: [{ atSec: 0, bpm: 60 }] },
      { type: 'transport.loop', lengthSec: 48 },
    ])
    const slower = applied(waltz, tempoOps(waltz, 60))
    expect(barsOf(slower)).toBe(16)
    expect(slower.meta?.[LENGTH_META]).toEqual({ bars: 12 })
    expect(olderLoopSec(slower)).toBe(48)
  })
})
