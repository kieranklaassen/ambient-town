// A sound in one channel in a piece saved with its Depth at 0, before a pan
// took one channel as it takes two (live-mix #171): which sounds a piece
// listens for, and what happens when their audio arrives.

import { describe, expect, it } from 'vitest'

import {
  MAX_CLIP_GAIN_DB,
  UTILITY_DEVICE,
  apply as applyOperation,
  type Clip,
  type Operation,
  type Score,
} from '@kieranklaassen/live-mix'

import {
  BRUSH_PINNED_INSERTS,
  BRUSH_TRIM_DEVICE,
  DEPTH_META,
  ONE_CHANNEL_META,
  brushTrackName,
  createArrangementScore,
  soundOps,
} from './arrangement-score'
import { FACTORY_SAMPLES } from './factory-sounds'
import { ONE_CHANNEL_GAIN, carriedLevel, heardOps, unheardSounds, withPanOfToday } from './one-channel'

const applied = (score: Score, ops: readonly Operation[]) => ops.reduce(applyOperation, score)

function clip(id: string, sampleId: number, more: Partial<Clip> = {}): Clip {
  return {
    id,
    sourceId: String(sampleId),
    startSec: 0,
    offsetSec: 0,
    durationSec: 4,
    fadeInSec: 0,
    fadeOutSec: 0,
    fadeCurve: 'linear',
    gainDb: 0,
    ...more,
  }
}

/** A piece with sounds 7 (a stroke with no place), 8 (a stroke in the middle) and 9 (no stroke), as a build from before saved it. */
function earlier(depth?: number): Score {
  let score = createArrangementScore()
  for (const [sampleId, name] of [[7, 'Voice'], [8, 'Quiet'], [9, 'Unused']] as const) {
    score = applied(score, soundOps(score, { sampleId, name, url: `/${sampleId}.wav` }))
  }
  score = applied(score, [
    { type: 'clip.add', track: brushTrackName(7), clip: clip('a', 7) },
    { type: 'clip.add', track: brushTrackName(7), clip: clip('b', 7, { pan: 0, gainDb: -15 }) },
    { type: 'clip.add', track: brushTrackName(8), clip: clip('c', 8, { pan: 0, gainDb: -15 }) },
  ])
  const { [ONE_CHANNEL_META]: _said, ...meta } = score.meta ?? {}
  return { ...score, meta: depth === undefined ? meta : { ...meta, [DEPTH_META]: { amount: depth } } }
}

const level = (score: Score, sampleId: number) =>
  score.tracks.find((track) => track.id === brushTrackName(sampleId))?.strip.level

describe('what the carry stands on', () => {
  it('is the trim at the head of every sound: its pan is the first a stroke with no place meets', () => {
    // The engine's `utility` holds the pan that changed. Were a sound's track to start with another
    // device, or with none, what a sound in one channel meets first would be another matter.
    expect(BRUSH_TRIM_DEVICE).toBe(UTILITY_DEVICE.id)
    expect(BRUSH_PINNED_INSERTS).toBe(1)
    const score = earlier()
    for (const sampleId of [7, 8, 9]) {
      const track = score.tracks.find((candidate) => candidate.id === brushTrackName(sampleId))
      expect(track?.strip.inserts[0]).toEqual({ id: `brush-${sampleId}-trim`, deviceId: 'utility', params: {}, bypass: false })
    }
  })

  it('is 3.01 dB: what a pan takes off each side of one channel in the middle', () => {
    expect(20 * Math.log10(ONE_CHANNEL_GAIN)).toBeCloseTo(-3.0103, 4)
    expect(carriedLevel(1)).toBe(0.707107)
    expect(carriedLevel(0.2)).toBe(0.141421)
    expect(carriedLevel(0)).toBe(0)
  })
})

describe('a piece as it comes in', () => {
  it('says which pan it is written for when it is new, and is left as it is', () => {
    const score = createArrangementScore()
    expect(score.meta?.[ONE_CHANNEL_META]).toEqual({ pan: 2 })
    expect(withPanOfToday(score)).toBe(score)
    expect(unheardSounds(score)).toEqual([])
  })

  it('from before, with its Depth above 0 or never set, only says so: every stroke has a place', () => {
    for (const depth of [undefined, 1, 0.5, 0.01]) {
      const carried = withPanOfToday(earlier(depth))
      expect(carried.meta?.[ONE_CHANNEL_META]).toEqual({ pan: 2 })
      expect(unheardSounds(carried)).toEqual([])
    }
  })

  it('from before, with its Depth at 0, listens for the sounds that have a stroke with no place', () => {
    const piece = earlier(0)
    const carried = withPanOfToday(piece)
    // 8 has only a stroke turned past the trim's range, which names the middle; 9 has none.
    expect(carried.meta?.[ONE_CHANNEL_META]).toEqual({ pan: 2, unheard: ['brush-7'] })
    expect(unheardSounds(carried)).toEqual([7])
    // Nothing else of it is touched, and it is not looked over again.
    expect({ ...carried, meta: piece.meta }).toEqual(piece)
    expect(withPanOfToday(carried)).toBe(carried)
  })

  it('does not listen for a factory sound: it is rendered in two channels, and its strokes may all play variants', () => {
    const factory = FACTORY_SAMPLES[0].id
    let piece = earlier(0)
    piece = applied(piece, soundOps(piece, { sampleId: factory, name: 'Factory', url: FACTORY_SAMPLES[0].url }))
    piece = applied(piece, [{ type: 'clip.add', track: brushTrackName(factory), clip: clip('f', factory) }])
    expect(unheardSounds(withPanOfToday(piece))).toEqual([7])
  })

  it('reads a Depth as the field does: under 0 is 0, and one that is no number is the whole depth', () => {
    expect(unheardSounds(withPanOfToday(earlier(-1)))).toEqual([7])
    for (const amount of [Number.NaN, Number.NEGATIVE_INFINITY, '0', null]) {
      const piece = earlier()
      const odd = { ...piece, meta: { ...piece.meta, [DEPTH_META]: { amount } } } as unknown as Score
      expect(unheardSounds(withPanOfToday(odd))).toEqual([])
    }
  })

  it('takes an entry that says nothing of the pan for none', () => {
    const piece = earlier(0)
    for (const said of [true, 2, 'pan', [2], { pan: '2' }, { pan: 1 }, { unheard: ['brush-7'] }]) {
      const odd = { ...piece, meta: { ...piece.meta, [ONE_CHANNEL_META]: said } } as unknown as Score
      expect(withPanOfToday(odd).meta?.[ONE_CHANNEL_META]).toEqual({ pan: 2, unheard: ['brush-7'] })
    }
  })

  it('holds the line a stroke is past the trim at, where it names the middle', () => {
    // `regions-to-clips.ts` gives a stroke past this the middle as its place at Depth 0: it never was under.
    expect(MAX_CLIP_GAIN_DB).toBe(12)
  })
})

describe('a sound whose audio arrives', () => {
  const listening = () => withPanOfToday(earlier(0))

  it('in one channel has its fader turned down by 3.01 dB, once', () => {
    const score = listening()
    const heard = applied(score, heardOps(score, 7, 1))
    expect(level(heard, 7)).toBe(0.707107)
    expect(heard.meta?.[ONE_CHANNEL_META]).toEqual({ pan: 2 })
    expect(heardOps(heard, 7, 1)).toEqual([])
  })

  it('in one channel keeps the fader where a person put it, 3.01 dB down from there', () => {
    let score = listening()
    score = applied(score, [{ type: 'strip.set', owner: brushTrackName(7), param: 'level', value: 0.5 }])
    expect(level(applied(score, heardOps(score, 7, 1)), 7)).toBe(0.353553)
  })

  it('in two channels, or more, is only struck off', () => {
    for (const channels of [2, 6]) {
      const score = listening()
      const heard = applied(score, heardOps(score, 7, channels))
      expect(level(heard, 7)).toBe(1)
      expect(heard.meta?.[ONE_CHANNEL_META]).toEqual({ pan: 2 })
    }
  })

  it('is left on the list while its channels are not known', () => {
    const score = listening()
    for (const channels of [0, -1, Number.NaN]) expect(heardOps(score, 7, channels)).toEqual([])
  })

  it('is nothing to a sound the piece does not listen for, or to a piece of today', () => {
    expect(heardOps(listening(), 8, 1)).toEqual([])
    expect(heardOps(listening(), 99, 1)).toEqual([])
    const today = createArrangementScore()
    const withSound = applied(today, soundOps(today, { sampleId: 7, name: 'Voice', url: '/7.wav' }))
    expect(heardOps(withSound, 7, 1)).toEqual([])
  })

  it('is struck off when its track has gone meanwhile', () => {
    let score = listening()
    score = applied(score, [{ type: 'track.remove', id: brushTrackName(7) }])
    const ops = heardOps(score, 7, 1)
    expect(ops).toEqual([{ type: 'score.setMeta', patch: { [ONE_CHANNEL_META]: { pan: 2 } } }])
  })

  it('leaves the others on the list', () => {
    let score = listening()
    score = applied(score, [{ type: 'clip.add', track: brushTrackName(9), clip: clip('d', 9) }])
    const { [ONE_CHANNEL_META]: _said, ...meta } = score.meta ?? {}
    const both = withPanOfToday({ ...score, meta })
    expect(unheardSounds(both)).toEqual([7, 9])
    const heard = applied(both, heardOps(both, 7, 2))
    expect(unheardSounds(heard)).toEqual([9])
    expect(level(applied(heard, heardOps(heard, 9, 1)), 9)).toBe(0.707107)
  })

  it('reads a list that holds what is no sound for the sounds in it', () => {
    const score = listening()
    const odd = { ...score, meta: { ...score.meta, [ONE_CHANNEL_META]: { pan: 2, unheard: ['brush-7', 'brush-7', 'brush-x', '8', 7, 1.5, null] } } } as unknown as Score
    expect(unheardSounds(odd)).toEqual([7])
  })
})
