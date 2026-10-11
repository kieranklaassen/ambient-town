// A compressor or a cut saved before the library changed what their numbers
// mean is rewritten once so that it sounds as it did, wherever it is kept:
// in a piece, in a made sound, preset or chain, in a saved preset of one
// effect. What says it is written for the devices of today is left alone.

import { describe, expect, it } from 'vitest'

import {
  COMPRESSOR_DESCRIPTOR,
  FILTER_DESCRIPTOR,
  NODE_DEVICES,
  compressorNodeMakeupDb,
  cutQDb,
  filterTypeIndex,
  type Patch,
  type Score,
  type ScoreDevice,
} from '@kieranklaassen/live-mix'

import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { brushLaneId, brushTrimId, createArrangementScore } from './arrangement-score'
import {
  DEVICE_VERSIONS,
  DEVICE_VERSIONS_META,
  carriedCutQ,
  carryScoreOver,
  currentDeviceVersions,
  deviceVersionsOf,
  stampedPatch,
  withCurrentPatchSettings,
  withCurrentPresetSettings,
  withCurrentSettings,
} from './device-versions'

const compressor = (params: Record<string, number> = {}, preset?: string): ScoreDevice => ({
  id: 'compressor-1',
  deviceId: 'compressor',
  ...(preset === undefined ? {} : { preset }),
  params,
  bypass: false,
})

const filter = (params: Record<string, number> = {}, preset?: string): ScoreDevice => ({
  id: 'filter-1',
  deviceId: 'filter',
  ...(preset === undefined ? {} : { preset }),
  params,
  bypass: false,
})

/** A piece as a build from before saved it: no word on which versions it is written for. */
function earlierPiece(...inserts: ScoreDevice[]): Score {
  const fresh = createArrangementScore()
  const { [DEVICE_VERSIONS_META]: _, ...meta } = fresh.meta ?? {}
  return { ...fresh, meta, master: { ...fresh.master, inserts: [...inserts, ...fresh.master.inserts] } }
}

/** The first effect on the master of a piece once it is carried over. */
function carried(device: ScoreDevice): ScoreDevice {
  return withCurrentSettings(earlierPiece(device)).master.inserts[0]
}

describe('the versions carried over', () => {
  it('are the library\'s: every device that is past its first version is one whose numbers are carried', () => {
    // A device that goes to another version means something else by a number. This fails then, and what
    // is here has to say how a thing saved before is rewritten, or that nothing in it needs to be.
    const later = [...NODE_DEVICES, ...STOCK_WASM_DEVICES]
      .filter((descriptor) => descriptor.version !== 1)
      .map((descriptor) => [descriptor.id, descriptor.version])
    expect(Object.fromEntries(later)).toEqual(DEVICE_VERSIONS)
    expect(currentDeviceVersions()).toEqual({ compressor: 2, filter: 2 })
  })

  it('reads what a thing does not say off settings that are what they were at version 1', () => {
    // The Make-up the node added is worked out from the threshold, knee and ratio a compressor stands on,
    // and a cut's Q from the type and the Q it stands on: its own, else its preset's, else the device's.
    // A preset or a default retuned in the library would be read here as what the thing was saved on.
    const settings = (descriptor: { params: Record<string, { default: number }>; presets?: unknown }, names: string[]) => ({
      default: Object.fromEntries(names.map((name) => [name, descriptor.params[name].default])),
      ...Object.fromEntries(
        Object.entries(descriptor.presets as Record<string, Record<string, number>>).map(([preset, params]) => [
          preset,
          Object.fromEntries(names.filter((name) => name in params).map((name) => [name, params[name]])),
        ]),
      ),
    })
    expect(settings(COMPRESSOR_DESCRIPTOR, ['threshold', 'knee', 'ratio'])).toEqual({
      default: { threshold: -24, knee: 30, ratio: 12 },
      Gentle: { threshold: -18, knee: 12, ratio: 2 },
      Voice: { threshold: -20, knee: 6, ratio: 4 },
      Glue: { threshold: -12, knee: 10, ratio: 1.5 },
      Limit: { threshold: -6, knee: 0, ratio: 20 },
    })
    expect(settings(FILTER_DESCRIPTOR, ['type', 'q'])).toEqual({
      default: { type: filterTypeIndex('lowpass'), q: Math.SQRT1_2 },
      'Low-pass gentle': { type: filterTypeIndex('lowpass'), q: 0.5 },
      'High-pass rumble': { type: filterTypeIndex('highpass'), q: Math.SQRT1_2 },
      'Band-pass telephone': { type: filterTypeIndex('bandpass'), q: 2 },
      'Presence peak': { type: filterTypeIndex('peaking'), q: 1 },
    })
  })
})

describe('a compressor from before', () => {
  it('is given the make-up the node was adding, on the settings it comes with', () => {
    // -24 dB, a knee of 30 and 12:1 are the node's own: 3.66 dB.
    expect(carried(compressor())).toEqual(compressor({ makeupDb: 3.66 }))
  })

  it('adds what the node was adding under its own threshold, knee and ratio to its own Make-up', () => {
    const own = { threshold: -30, knee: 30, ratio: 12, attack: 0.01, release: 0.4, makeupDb: 6 }
    const added = compressorNodeMakeupDb(-30, 30, 12)
    expect(added).toBeCloseTo(6.554, 3)
    expect(carried(compressor(own))).toEqual(compressor({ ...own, makeupDb: 12.55 }))
  })

  it('is left on its preset where the preset is all it says: the library raised each to sound as it did', () => {
    for (const preset of Object.keys(COMPRESSOR_DESCRIPTOR.presets ?? {})) {
      const device = compressor({}, preset)
      expect(carried(device)).toBe(device)
    }
    // A setting of its own that the node's make-up is not made of leaves it there too.
    const slower = compressor({ release: 0.8 }, 'Glue')
    expect(carried(slower)).toBe(slower)
  })

  it('on a preset with a threshold of its own gets what the node added there, over the Make-up the preset had', () => {
    // Voice was 4 dB of Make-up at -20 dB, a knee of 6 and 4:1.
    const wanted = 4 + compressorNodeMakeupDb(-32, 6, 4)
    expect(carried(compressor({ threshold: -32 }, 'Voice')).params).toEqual({
      threshold: -32,
      makeupDb: Math.round(wanted * 100) / 100,
    })
    // And with a Make-up of its own, that one is what the node's is added to.
    expect(carried(compressor({ makeupDb: 0 }, 'Voice')).params).toEqual({ makeupDb: 7.85 })
  })

  it('counts a preset it names that the compressor does not have as none', () => {
    expect(carried(compressor({}, 'Squash')).params).toEqual({ makeupDb: 3.66 })
  })

  it('stops at the top of the knob, and says by how much it is quieter', () => {
    const hard = compressor({ threshold: -60, knee: 0, ratio: 20, makeupDb: 2 })
    const { score, short } = carryScoreOver(earlierPiece(hard))
    expect(score.master.inserts[0].params.makeupDb).toBe(24)
    // 2 dB and the 34.2 the node added make 36.2: 12.2 over the knob's 24.
    expect(short).toEqual([{ id: 'compressor-1', shortDb: 12.2 }])
    // One that fits says nothing.
    expect(carryScoreOver(earlierPiece(compressor())).short).toEqual([])
  })

  it('reads a setting kept outside its knob as the device played it: held inside', () => {
    const spec = COMPRESSOR_DESCRIPTOR.params
    // A Make-up under the knob played as none, with the node's 3.66 dB on top.
    expect(carried(compressor({ makeupDb: -5 })).params.makeupDb).toBe(3.66)
    // One over it played as 24 dB and the node's 3.66: that much is lost, and no more.
    expect(carryScoreOver(earlierPiece(compressor({ makeupDb: 30 }))).short).toEqual([{ id: 'compressor-1', shortDb: 3.66 }])
    // A threshold, a knee and a ratio past their ends are the ends.
    const far = compressor({ threshold: -150, knee: 50, ratio: 30 })
    const ends = compressor({ threshold: spec.threshold.min, knee: spec.knee.max, ratio: spec.ratio.max })
    expect(carryScoreOver(earlierPiece(far)).short).toEqual(carryScoreOver(earlierPiece(ends)).short)
    expect(carried(far).params.makeupDb).toBe(carried(ends).params.makeupDb)
    // And a point of a lane under the knob was no Make-up either.
    const piece = earlierPiece(compressor())
    piece.lanes = [
      {
        id: 'makeup',
        target: { kind: 'device', device: 'compressor-1', param: 'makeupDb' },
        breakpoints: [{ timeSec: 0, value: -5, curve: 'linear' }],
      },
    ]
    expect(withCurrentSettings(piece).lanes[0].breakpoints[0].value).toBe(3.66)
  })

  it('carries what every preset was before, to the hundredth the library keeps', () => {
    // Each preset of today is its Make-up of before and the node's under it: the table here is the library's.
    const before: Record<string, number> = { Gentle: 2, Voice: 4, Glue: 1, Limit: 0 }
    const presets = COMPRESSOR_DESCRIPTOR.presets as Record<string, Record<string, number>>
    expect(Object.keys(presets).sort()).toEqual(Object.keys(before).sort())
    for (const [name, preset] of Object.entries(presets)) {
      const added = compressorNodeMakeupDb(preset.threshold, preset.knee, preset.ratio)
      expect(preset.makeupDb).toBeCloseTo(before[name] + added, 2)
    }
  })
})

describe('a filter from before', () => {
  const lowpass = filterTypeIndex('lowpass')
  const highpass = filterTypeIndex('highpass')

  it('gives a low-pass and a high-pass the ratio whose decibels their Q was', () => {
    expect(carried(filter({ type: lowpass, frequency: 4000, q: 0.5 })).params).toEqual({
      type: lowpass,
      frequency: 4000,
      q: 1.0593,
    })
    expect(carried(filter({ type: highpass, q: 6 })).params).toEqual({ type: highpass, q: 1.9953 })
    // As it comes it is a low-pass with a Q of 0.707, which the node read as 0.707 dB.
    expect(carried(filter()).params).toEqual({ q: 1.0848 })
  })

  it('writes the Q out for a cut that is on a preset: the preset now means another corner', () => {
    expect(carried(filter({}, 'Low-pass gentle'))).toEqual(filter({ q: 1.0593 }, 'Low-pass gentle'))
    expect(carried(filter({}, 'High-pass rumble'))).toEqual(filter({ q: 1.0848 }, 'High-pass rumble'))
  })

  it('leaves every other shape alone: its Q always was a plain number', () => {
    for (const type of ['bandpass', 'lowshelf', 'highshelf', 'peaking', 'notch', 'allpass'] as const) {
      const device = filter({ type: filterTypeIndex(type), q: 2, gain: 3 })
      expect(carried(device)).toBe(device)
    }
    const telephone = filter({}, 'Band-pass telephone')
    expect(carried(telephone)).toBe(telephone)
  })

  it('lands on the decibels the node was given, over the whole of the knob', () => {
    const { min, max } = FILTER_DESCRIPTOR.params.q
    for (const q of [min, 0.25, 0.5, Math.SQRT1_2, 1, 2, 6, 12, max]) {
      const now = carriedCutQ(q)
      expect(now).toBeGreaterThanOrEqual(min)
      expect(now).toBeLessThanOrEqual(max)
      expect(Math.abs(cutQDb(now) - q)).toBeLessThan(0.001)
    }
  })
})

describe('carryScoreOver', () => {
  it('says from then on which versions the piece is written for, and is not done again', () => {
    const once = withCurrentSettings(earlierPiece(compressor(), filter()))
    expect(deviceVersionsOf(once)).toEqual({ compressor: 2, filter: 2 })
    expect(withCurrentSettings(once)).toBe(once)
    // Saved and read back, as a file or an account keeps it.
    const read = JSON.parse(JSON.stringify(once)) as Score
    expect(withCurrentSettings(read)).toBe(read)
  })

  it('leaves a piece of today as it is, with a compressor at the settings it comes with', () => {
    const fresh = createArrangementScore()
    expect(deviceVersionsOf(fresh)).toEqual(currentDeviceVersions())
    const piece = { ...fresh, master: { ...fresh.master, inserts: [compressor(), filter(), ...fresh.master.inserts] } }
    expect(withCurrentSettings(piece)).toBe(piece)
  })

  it('keeps everything else the piece says beside it', () => {
    const piece = earlierPiece(compressor())
    piece.meta = { ...piece.meta, key: { root: 2, mode: 'dorian' }, later: { anything: [1, 2] } }
    const once = withCurrentSettings(piece)
    expect(once.meta).toEqual({ ...piece.meta, [DEVICE_VERSIONS_META]: { compressor: 2, filter: 2 } })
    expect(once.tracks).toEqual(piece.tracks)
    expect(once.master.inserts.slice(1)).toEqual(piece.master.inserts.slice(1))
  })

  it('carries only the device a piece is behind on, and keeps a version it names that is later', () => {
    const piece = earlierPiece(compressor(), filter())
    piece.meta = { ...piece.meta, [DEVICE_VERSIONS_META]: { compressor: 2, 'tape-echo': 3 } }
    const once = withCurrentSettings(piece)
    expect(once.master.inserts[0]).toBe(piece.master.inserts[0])
    expect(once.master.inserts[1].params).toEqual({ q: 1.0848 })
    expect(deviceVersionsOf(once)).toEqual({ compressor: 2, filter: 2, 'tape-echo': 3 })
    // A version that is not a whole number of one or more counts for nothing.
    piece.meta = { ...piece.meta, [DEVICE_VERSIONS_META]: { compressor: 'two', filter: 0 } }
    expect(withCurrentSettings(piece).master.inserts[0].params).toEqual({ makeupDb: 3.66 })
  })

  it('reaches a compressor and a cut wherever the piece has them', () => {
    const piece = earlierPiece()
    const on = (id: string): ScoreDevice[] => [
      { ...compressor(), id: `${id}-compressor` },
      { ...filter(), id: `${id}-filter` },
    ]
    piece.master.inserts = [...on('master'), ...piece.master.inserts]
    piece.tracks = piece.tracks.map((track) => ({ ...track, strip: { ...track.strip, inserts: on(track.id) } }))
    piece.groups = piece.groups.map((group) => ({ ...group, strip: { ...group.strip, inserts: on(group.id) } }))
    const once = withCurrentSettings(piece)
    const strips = [once.master.inserts, ...once.tracks.map((t) => t.strip.inserts), ...once.groups.map((g) => g.strip.inserts)]
    expect(strips).toHaveLength(1 + piece.tracks.length + piece.groups.length)
    for (const inserts of strips) {
      expect(inserts[0].params).toEqual({ makeupDb: 3.66 })
      expect(inserts[1].params).toEqual({ q: 1.0848 })
    }
    // Nothing is given another instance id, and no other device another setting.
    expect(once.master.inserts.at(-1)).toBe(piece.master.inserts.at(-1))
  })

  it('reaches the strip of a return and the device it sends to, and the device an instrument track plays', () => {
    const piece = earlierPiece()
    const [synth] = piece.tracks
    if (synth.kind !== 'instrument') throw new Error('the first track of a new piece plays an instrument')
    // Neither is an instrument or a send effect in the app; a piece is read whole all the same.
    piece.tracks = [{ ...synth, device: { ...filter({ q: 6 }), id: 'played' } }, ...piece.tracks.slice(1)]
    piece.returns = [
      {
        id: 'return-1',
        name: 'Room',
        strip: { ...synth.strip, inserts: [{ ...compressor(), id: 'return-compressor' }], sends: [] },
        device: { ...filter({ type: filterTypeIndex('highpass'), q: 2 }), id: 'return-device' },
      },
    ]
    const once = withCurrentSettings(piece)
    const [track] = once.tracks
    expect(track.kind === 'instrument' && track.device.params).toEqual({ q: 1.9953 })
    expect(once.returns[0].strip.inserts[0].params).toEqual({ makeupDb: 3.66 })
    expect(once.returns[0].device.params).toEqual({ type: filterTypeIndex('highpass'), q: 1.2589 })
  })

  it('moves a lane on the Q or the Make-up with it, and no other', () => {
    const piece = earlierPiece(compressor({ makeupDb: 3 }), filter({ q: 6 }), filter({ type: filterTypeIndex('peaking'), q: 6 }))
    piece.master.inserts[2] = { ...piece.master.inserts[2], id: 'filter-2' }
    const point = (timeSec: number, value: number) => ({ timeSec, value, curve: 'linear' as const })
    piece.lanes = [
      { id: 'q', target: { kind: 'device', device: 'filter-1', param: 'q' }, defaultValue: 0.5, breakpoints: [point(0, 0.5), point(4, 12)] },
      { id: 'cutoff', target: { kind: 'device', device: 'filter-1', param: 'frequency' }, breakpoints: [point(0, 200)] },
      { id: 'bell', target: { kind: 'device', device: 'filter-2', param: 'q' }, breakpoints: [point(0, 6)] },
      { id: 'makeup', target: { kind: 'device', device: 'compressor-1', param: 'makeupDb' }, breakpoints: [point(0, 0), point(2, 22)] },
      { id: brushLaneId(7), target: { kind: 'device', device: brushTrimId(7), param: 'gainDb' }, breakpoints: [point(0, -6)] },
    ]
    const once = withCurrentSettings(piece)
    const lane = (id: string) => once.lanes.find((entry) => entry.id === id)!
    expect(lane('q')).toEqual({ ...piece.lanes[0], defaultValue: 1.0593, breakpoints: [point(0, 1.0593), point(4, 3.9811)] })
    // 3.66 dB on every point, and no further than the knob goes.
    expect(lane('makeup').breakpoints).toEqual([point(0, 3.66), point(2, 24)])
    for (const id of ['cutoff', 'bell', brushLaneId(7)]) expect(lane(id)).toBe(piece.lanes.find((entry) => entry.id === id))
  })

  it('moves a lane on the Make-up of a compressor that is left on its preset', () => {
    // The device says nothing new, and the lane was still under the node's gain: 7.85 dB on Voice.
    const piece = earlierPiece(compressor({}, 'Voice'))
    const point = (timeSec: number, value: number) => ({ timeSec, value, curve: 'linear' as const })
    piece.lanes = [
      { id: 'makeup', target: { kind: 'device', device: 'compressor-1', param: 'makeupDb' }, breakpoints: [point(0, 4), point(2, 0)] },
    ]
    const once = withCurrentSettings(piece)
    expect(once.master.inserts[0]).toBe(piece.master.inserts[0])
    expect(once.lanes[0].breakpoints).toEqual([point(0, 11.85), point(2, 7.85)])
  })

  it('moves what a lane with no point holds its setting at: the bottom of the knob, where it names no value', () => {
    // 0 dB of Make-up under the node's gain, and a Q of 0.1 dB.
    const piece = earlierPiece(compressor({ makeupDb: 3 }), filter({ q: 6 }))
    piece.lanes = [
      { id: 'makeup', target: { kind: 'device', device: 'compressor-1', param: 'makeupDb' }, breakpoints: [] },
      { id: 'q', target: { kind: 'device', device: 'filter-1', param: 'q' }, breakpoints: [] },
      { id: 'held', target: { kind: 'device', device: 'filter-1', param: 'q' }, defaultValue: 6, breakpoints: [] },
    ]
    const once = withCurrentSettings(piece)
    expect(once.lanes.map((lane) => lane.defaultValue)).toEqual([3.66, 1.0116, 1.9953])
    expect(once.lanes.map((lane) => lane.breakpoints)).toEqual([[], [], []])
  })

  it('leaves a lane that names what every object answers to, on a device it carries', () => {
    // A stored lane can name anything as its setting; none of these is a knob.
    const piece = earlierPiece(compressor(), filter())
    const point = { timeSec: 0, value: 1, curve: 'linear' as const }
    piece.lanes = ['valueOf', 'toString', 'constructor', 'hasOwnProperty', '__proto__'].flatMap((param) =>
      ['compressor-1', 'filter-1'].map((device) => ({
        id: `${device}-${param}`,
        target: { kind: 'device' as const, device, param },
        breakpoints: [point],
      })),
    )
    const once = withCurrentSettings(piece)
    expect(once.lanes).toEqual(piece.lanes)
    once.lanes.forEach((lane, index) => expect(lane).toBe(piece.lanes[index]))
    expect(once.master.inserts[0].params).toEqual({ makeupDb: 3.66 })
  })
})

describe('withCurrentPatchSettings', () => {
  const chain: Patch = {
    id: 'made-squeeze',
    name: 'Squeeze',
    category: 'made',
    description: 'A compressor into a cut',
    effects: [
      { deviceId: 'compressor', params: { threshold: -30, makeupDb: 6 } },
      { deviceId: 'filter', preset: 'Low-pass gentle' },
      { deviceId: 'tape-echo', params: { mix: 0.3 } },
    ],
  }

  it('rewrites a chain kept before, and has it say which versions it is written for', () => {
    const now = withCurrentPatchSettings(chain)
    expect(now.effects).toEqual([
      { deviceId: 'compressor', params: { threshold: -30, makeupDb: 12.55 } },
      { deviceId: 'filter', preset: 'Low-pass gentle', params: { q: 1.0593 } },
      chain.effects[2],
    ])
    expect(now.deviceVersions).toEqual({ compressor: 2, filter: 2 })
    expect(withCurrentPatchSettings(now)).toBe(now)
    expect({ ...now, effects: chain.effects, deviceVersions: undefined }).toEqual({ ...chain, deviceVersions: undefined })
  })

  it('leaves one made today as it is', () => {
    const made = stampedPatch(chain)
    expect(made.deviceVersions).toEqual(DEVICE_VERSIONS)
    expect(withCurrentPatchSettings(made)).toBe(made)
  })

  it('leaves a patch with neither device as it is: nothing in it is from before, and it says nothing', () => {
    const plain = { ...chain, effects: [chain.effects[2]] }
    expect(withCurrentPatchSettings(plain)).toBe(plain)
    expect(stampedPatch(plain)).toBe(plain)
  })

  it('reaches the instrument of a preset as well as its effects', () => {
    // No instrument is one of the two today; a patch is read whole all the same.
    const preset = { ...chain, instrument: { deviceId: 'filter', params: { q: 6 } }, effects: [] }
    expect(withCurrentPatchSettings(preset).instrument).toEqual({ deviceId: 'filter', params: { q: 1.9953 } })
  })

  it('keeps a version a later build wrote, and what else the patch says', () => {
    const later = { ...chain, deviceVersions: { compressor: 3 }, kept: 'by a later build' }
    const now = withCurrentPatchSettings(later)
    expect(now.effects[0]).toBe(chain.effects[0])
    expect(now.effects[1]).toEqual({ deviceId: 'filter', preset: 'Low-pass gentle', params: { q: 1.0593 } })
    expect(now.deviceVersions).toEqual({ compressor: 3, filter: 2 })
    expect(now.kept).toBe('by a later build')
    expect(stampedPatch(now)).toBe(now)
  })
})

describe('withCurrentPresetSettings', () => {
  it('rewrites a saved preset of the compressor or of a cut, and puts it at the version of today', () => {
    const squeeze = {
      name: 'Squeeze',
      deviceId: 'compressor',
      deviceVersion: 1,
      params: { threshold: -30, knee: 30, ratio: 12, attack: 0.003, release: 0.25, makeupDb: 6 },
    }
    expect(withCurrentPresetSettings(squeeze)).toEqual({
      ...squeeze,
      deviceVersion: 2,
      params: { ...squeeze.params, makeupDb: 12.55 },
    })
    const dark = { name: 'Dark', deviceId: 'filter', deviceVersion: 1, params: { type: 0, frequency: 900, q: 3, gain: 0 } }
    expect(withCurrentPresetSettings(dark)).toEqual({ ...dark, deviceVersion: 2, params: { ...dark.params, q: 1.4125 } })
    // A band keeps its Q, and is at the version of today all the same.
    const band = { ...dark, params: { ...dark.params, type: 2 } }
    expect(withCurrentPresetSettings(band)).toEqual({ ...band, deviceVersion: 2 })
  })

  it('leaves one saved at the version of today, and a preset of any other effect', () => {
    const now = { name: 'Squeeze', deviceId: 'compressor', deviceVersion: 2, params: { makeupDb: 6 } }
    expect(withCurrentPresetSettings(now)).toBe(now)
    const echo = { name: 'Mine', deviceId: 'tape-echo', deviceVersion: 1, params: { mix: 0.3 } }
    expect(withCurrentPresetSettings(echo)).toBe(echo)
  })
})
