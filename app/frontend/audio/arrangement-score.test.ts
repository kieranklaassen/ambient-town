import { describe, expect, it } from 'vitest'

import {
  DeviceRegistry,
  ScoreDocument,
  createScore,
  devices as libraryDevices,
  findTrack,
  parseScore,
  serializeScore,
  validateScore,
  type DeviceDescriptor,
} from '@kieranklaassen/live-mix'

import {
  BUILT_IN_INSTRUMENT,
  CLIPS_GROUP,
  LOOP_LENGTH_SEC,
  SYNTH_TRACK,
  brushLaneId,
  brushSampleId,
  brushTrackName,
  brushTracksOf,
  brushTrimId,
  createArrangementScore,
  freshDeviceId,
  instrumentOf,
  isArrangementScore,
  isRenderable,
  repairOps,
  soundMeta,
  soundOps,
  upgradeOps,
} from './arrangement-score'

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

// What the engine's registry holds: the library's devices and the app's sine core.
const devices = new DeviceRegistry([...libraryDevices.list(), instrument(BUILT_IN_INSTRUMENT)])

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
        device: { id: 'sine-1', deviceId: BUILT_IN_INSTRUMENT, params: {}, bypass: false },
      }),
    ])
    expect(instrumentOf(score)).toBe(findTrack(score, SYNTH_TRACK)?.device)
    expect(instrumentOf(createScore())).toBeNull()
    // The track is no sound's: the field and the mixer do not list it.
    expect(brushTracksOf(score)).toEqual([])
    expect(upgradeOps(score)).toEqual([])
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
    old.tracks = old.tracks.filter((track) => track.id !== SYNTH_TRACK)
    const document = new ScoreDocument(old)
    expect(instrumentOf(document.score)).toBeNull()

    for (const op of upgradeOps(document.score)) document.apply(op)
    expect(document.score.tracks.map((track) => track.id)).toEqual([SYNTH_TRACK, 'brush-7'])
    expect(instrumentOf(document.score)).toEqual({
      id: 'sine-1',
      deviceId: BUILT_IN_INSTRUMENT,
      params: {},
      bypass: false,
    })
    expect(validateScore(document.score, { devices })).toEqual([])
    expect(upgradeOps(document.score)).toEqual([])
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

  it('repairs what the registry no longer has, and leaves a sound document alone', () => {
    const document = withSound(7)
    expect(repairOps(document.score, devices)).toEqual([])
    expect(isRenderable(document.score, devices)).toBe(true)

    document.apply({
      type: 'device.add',
      owner: 'brush-7',
      device: { id: 'gone', deviceId: 'no-such-device', params: {}, bypass: false },
    })
    document.apply({
      type: 'device.add',
      owner: 'master',
      device: { id: 'trim', deviceId: 'utility', preset: 'No Such Preset', params: { pan: 0.5, old: 1 }, bypass: false },
    })
    expect(isRenderable(document.score, devices)).toBe(false)
    for (const op of repairOps(document.score, devices)) document.apply(op)
    expect(isRenderable(document.score, devices)).toBe(true)
    expect(findTrack(document.score, 'brush-7')?.strip.inserts.map((device) => device.id)).toEqual([
      'brush-7-trim',
    ])
    expect(document.score.master.inserts).toEqual([
      { id: 'trim', deviceId: 'utility', params: { pan: 0.5 }, bypass: false },
    ])
  })

  it('puts the sine core back under the keys when the instrument is one this build lacks', () => {
    const document = withSound(7)
    const playing = instrumentOf(document.score)!
    document.apply({
      type: 'device.replace',
      id: playing.id,
      device: { id: 'gone-1', deviceId: 'no-such-instrument', params: { tone: 0.4 }, bypass: false },
    })
    document.apply({
      type: 'device.add',
      owner: SYNTH_TRACK,
      device: { id: 'trim', deviceId: 'utility', params: { pan: 0.5 }, bypass: false },
    })
    expect(isRenderable(document.score, devices)).toBe(false)

    for (const op of repairOps(document.score, devices)) document.apply(op)
    expect(isRenderable(document.score, devices)).toBe(true)
    expect(instrumentOf(document.score)).toMatchObject({ deviceId: BUILT_IN_INSTRUMENT, params: {} })
    // The track's own effects are another matter: they stay.
    expect(findTrack(document.score, SYNTH_TRACK)?.strip.inserts.map((device) => device.id)).toEqual([
      'trim',
    ])
    expect(repairOps(document.score, devices)).toEqual([])
  })

  it('keeps every setting of a device whose parameters are only known once it is loaded', () => {
    // A hosted plug-in: its descriptor has no parameter table to check against.
    const registry = new DeviceRegistry()
    registry.register(devices.describe('utility'))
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
