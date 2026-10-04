// How an export comes in, on its own: the curve, the bands of the field, when
// each comes in, and how the sounds are laid out so a band can be turned up
// by itself. `bounce.test.ts` has the render that plays what this lays out.

import { describe, expect, it } from 'vitest'

import { ParamLane, type Clip } from '@kieranklaassen/live-mix'

import type { BrushState } from './bounce'
import {
  BAND_ORDER,
  FADE_IN_LANE_STEPS,
  FADE_IN_MAX_SEC,
  FADE_IN_MIN_SEC,
  FADE_IN_SEC,
  FADE_IN_SILENT_DB,
  bandOf,
  clampFadeInSec,
  fadeInGain,
  fadeInLane,
  fadeInto,
  inLayers,
  isFadeIn,
  layerWindows,
  strokeIdOf,
} from './fade-in'

function clip(id: string, sampleId: number, startSec = 0, extra: Partial<Clip> = {}): Clip {
  return {
    id,
    sourceId: String(sampleId),
    startSec,
    offsetSec: 0,
    durationSec: 4,
    fadeInSec: 0,
    fadeOutSec: 0,
    fadeCurve: 'linear',
    gainDb: 0,
    ...extra,
  }
}

function brush(sampleId: number, clips: Clip[], extra: Partial<BrushState> = {}): BrushState {
  return {
    sampleId,
    buffer: null,
    clips,
    automation: [],
    strip: { inputGain: 1, level: 1, pan: 0, mute: false, solo: false },
    effects: [],
    ...extra,
  }
}

/** What a layout plays where: each track's sound id, its strokes and when it comes in. */
const laidOut = (brushes: readonly BrushState[]) =>
  brushes.map((each) => ({
    sampleId: each.sampleId,
    clips: each.clips.map((played) => played.id),
    ...(each.fadeIn ? { fadeIn: [each.fadeIn.fromSec, each.fadeIn.toSec] } : {}),
  }))

describe('the fade in', () => {
  it('leaves silence slowly, is half-way up in the middle, and arrives at full level slowly', () => {
    expect(fadeInGain(0)).toBe(0)
    expect(fadeInGain(0.5)).toBeCloseTo(0.5, 12)
    expect(fadeInGain(1)).toBe(1)
    expect(fadeInGain(-1)).toBe(0)
    expect(fadeInGain(2)).toBe(1)
    expect(fadeInGain(0.1)).toBeLessThan(0.03)
    expect(fadeInGain(0.9)).toBeGreaterThan(0.97)
    const steps = Array.from({ length: 101 }, (_, step) => fadeInGain(step / 100))
    expect(steps).toEqual([...steps].sort((a, b) => a - b))
  })

  it('takes whole seconds within its bounds', () => {
    expect(clampFadeInSec(30.4)).toBe(30)
    expect(clampFadeInSec(0)).toBe(FADE_IN_MIN_SEC)
    expect(clampFadeInSec(-5)).toBe(FADE_IN_MIN_SEC)
    expect(clampFadeInSec(1000)).toBe(FADE_IN_MAX_SEC)
    expect(clampFadeInSec(Number.NaN)).toBe(FADE_IN_SEC)
    expect(['off', 'whole', 'layers'].every(isFadeIn)).toBe(true)
    expect([undefined, null, 'on', 'layer', 1].some(isFadeIn)).toBe(false)
  })

  it('turns the start of the audio up from nothing where it lies', () => {
    const rate = 1000
    const audio = {
      channels: [new Float32Array(4 * rate).fill(0.5), new Float32Array(4 * rate).fill(-0.5)],
      sampleRate: rate,
    }
    const faded = fadeInto(audio, 2)
    // The same samples: a render of many passes is not held twice.
    expect(faded).toBe(audio)
    const [left, right] = faded.channels
    // The first frame is silence: the file has a beginning.
    expect(left[0]).toBe(0)
    expect(left[rate]).toBeCloseTo(0.25, 6)
    expect(right[rate]).toBeCloseTo(-0.25, 6)
    expect(left[2 * rate - 1]).toBeLessThan(0.5)
    expect(left[2 * rate - 1]).toBeGreaterThan(0.499)
    // Untouched from where the fade ends.
    expect(left[2 * rate]).toBe(0.5)
    // A fade longer than the audio takes all of it.
    const short = fadeInto({ channels: [new Float32Array(rate).fill(0.5)], sampleRate: rate }, 4)
    expect(short.channels[0][0]).toBe(0)
    expect(short.channels[0][rate / 2]).toBeCloseTo(0.25, 6)
  })
})

describe('the layers of the field', () => {
  it('cuts what is painted in three by height: the top is the front, the bottom the back', () => {
    // From a stroke with its middle a row down to one 22 rows down.
    expect(bandOf(1, 1, 22)).toBe('front')
    expect(bandOf(7.9, 1, 22)).toBe('front')
    expect(bandOf(8, 1, 22)).toBe('middle')
    expect(bandOf(14.9, 1, 22)).toBe('middle')
    expect(bandOf(15, 1, 22)).toBe('back')
    expect(bandOf(22, 1, 22)).toBe('back')
    // The thirds are of what is painted, not of the room: three strokes on neighbouring rows are three bands.
    expect([3, 4, 5].map((height) => bandOf(height, 3, 5))).toEqual(['front', 'middle', 'back'])
    expect([3, 4].map((height) => bandOf(height, 3, 4))).toEqual(['front', 'back'])
    // Everything at one height is one band.
    expect(bandOf(6, 6, 6)).toBe('back')
  })

  it('brings the back in first, then the front, then the middle', () => {
    expect(BAND_ORDER).toEqual(['back', 'front', 'middle'])
  })

  it('gives each layer a fade as long as the others, each starting half-way through the one before', () => {
    expect(layerWindows(3, 24)).toEqual([
      { fromSec: 0, toSec: 12 },
      { fromSec: 6, toSec: 18 },
      { fromSec: 12, toSec: 24 },
    ])
    expect(layerWindows(2, 12)).toEqual([
      { fromSec: 0, toSec: 8 },
      { fromSec: 4, toSec: 12 },
    ])
    // One layer takes all of the time, and so does none at all (the instrument alone).
    expect(layerWindows(1, 30)).toEqual([{ fromSec: 0, toSec: 30 }])
    expect(layerWindows(0, 30)).toEqual([{ fromSec: 0, toSec: 30 }])
    // The last one ends on the time itself.
    expect(layerWindows(3, 10)[2].toSec).toBe(10)
  })

  it('writes a fade as a level lane: silence up to it, the curve across it, unity from its end', () => {
    const lane = fadeInLane({ fromSec: 6, toSec: 18 })
    expect(lane).toHaveLength(FADE_IN_LANE_STEPS + 1)
    expect(lane[0]).toEqual({ timeSec: 6, value: FADE_IN_SILENT_DB })
    expect(lane[lane.length - 1]).toEqual({ timeSec: 18, value: 0 })
    // Half-way through it is half-way up: -6 dB.
    expect(lane[FADE_IN_LANE_STEPS / 2]).toEqual({ timeSec: 12, value: expect.closeTo(-6.0206, 3) })
    const values = lane.map((point) => point.value)
    expect(values).toEqual([...values].sort((a, b) => a - b))
    expect(Math.min(...values)).toBe(FADE_IN_SILENT_DB)
    // Read as the engine reads it: silent before the fade, at unity after it.
    const read = new ParamLane({ breakpoints: lane, min: FADE_IN_SILENT_DB, max: 12 })
    expect(read.valueAt(0)).toBe(FADE_IN_SILENT_DB)
    expect(read.valueAt(100)).toBe(0)
    // A fade with no length is a track at unity.
    expect(fadeInLane({ fromSec: 3, toSec: 3 })).toEqual([{ timeSec: 3, value: 0 }])
  })

  it('knows the stroke a later pass of a clip is', () => {
    expect(strokeIdOf('region-1')).toBe('region-1')
    expect(strokeIdOf('region-1@2')).toBe('region-1')
    expect(strokeIdOf('region-1@17')).toBe('region-1')
    expect(strokeIdOf('a@b')).toBe('a@b')
  })
})

describe('a render laid out to come in by layer', () => {
  const heights = new Map([
    ['top', 1],
    ['mid', 11],
    ['low', 22],
    ['top2', 2],
    ['low2', 21],
  ])

  it('gives three sounds at three heights each its fade, on its own track', () => {
    const laid = inLayers(
      [brush(7, [clip('top', 7)]), brush(8, [clip('mid', 8)]), brush(9, [clip('low', 9)])],
      heights,
      24,
    )
    expect(laid.layers).toEqual([
      { band: 'back', window: { fromSec: 0, toSec: 12 } },
      { band: 'front', window: { fromSec: 6, toSec: 18 } },
      { band: 'middle', window: { fromSec: 12, toSec: 24 } },
    ])
    expect(laid.first).toEqual({ fromSec: 0, toSec: 12 })
    expect(laidOut(laid.brushes)).toEqual([
      { sampleId: 7, clips: ['top'], fadeIn: [6, 18] },
      { sampleId: 8, clips: ['mid'], fadeIn: [12, 24] },
      { sampleId: 9, clips: ['low'], fadeIn: [0, 12] },
    ])
  })

  it('lays one sound painted at two heights on two tracks, the same sound on each', () => {
    const buffer = {} as AudioBuffer
    const effects = [{ id: 'delay', params: { time: 0.3 } }]
    const automation = [{ timeSec: 1, value: -6 }]
    const laid = inLayers(
      [brush(7, [clip('top', 7, 0), clip('low', 7, 2)], { buffer, effects, automation, laneSec: 20 })],
      heights,
      12,
    )
    expect(laid.layers.map((layer) => layer.band)).toEqual(['back', 'front'])
    expect(laidOut(laid.brushes)).toEqual([
      // The first band to come in keeps the sound's own track.
      { sampleId: 7, clips: ['low'], fadeIn: [0, 8] },
      { sampleId: 8, clips: ['top'], fadeIn: [4, 12] },
    ])
    const [, moved] = laid.brushes
    // The same sound, effects, level lane and mixer row; its strokes play the track's own copy of the sound.
    expect(moved.buffer).toBe(buffer)
    expect(moved.effects).toEqual(effects)
    expect(moved.automation).toEqual(automation)
    expect(moved.strip).toEqual(laid.brushes[0].strip)
    expect(moved.clips[0]).toEqual({ ...clip('top', 7, 0), sourceId: '8' })
    // What was handed in is left as it was.
    expect(laid.brushes[0].clips[0].sourceId).toBe('7')
  })

  it('leaves a stroke that starts once its layer is in where it was, at full level', () => {
    // Later passes of the strokes: the back's second pass starts after the back is in.
    const laid = inLayers(
      [brush(7, [clip('low', 7, 0), clip('low@2', 7, 32)]), brush(9, [clip('top', 9, 0), clip('top@2', 9, 32)])],
      heights,
      24,
    )
    expect(laidOut(laid.brushes)).toEqual([
      { sampleId: 7, clips: ['low', 'low@2'], fadeIn: [0, 16] },
      { sampleId: 9, clips: ['top', 'top@2'], fadeIn: [8, 24] },
    ])
    // A build longer than a pass takes the second pass's strokes with it: they are their stroke's layer.
    const long = inLayers(
      [brush(7, [clip('low', 7, 0), clip('low@2', 7, 32)]), brush(9, [clip('top', 9, 0), clip('top@2', 9, 32)])],
      heights,
      60,
    )
    expect(long.layers.map((layer) => layer.window)).toEqual([
      { fromSec: 0, toSec: 40 },
      { fromSec: 20, toSec: 60 },
    ])
    expect(laidOut(long.brushes)).toEqual([
      { sampleId: 7, clips: ['low', 'low@2'], fadeIn: [0, 40] },
      { sampleId: 9, clips: ['top', 'top@2'], fadeIn: [20, 60] },
    ])
  })

  it('moves a layer off a track where its fade would turn down a stroke that is already in', () => {
    // The sound comes in with the front (4 to 12 s); its stroke at the back starts at 9 s, when the back is in.
    const laid = inLayers(
      [brush(7, [clip('top', 7, 0), clip('low', 7, 9)]), brush(9, [clip('low2', 9, 0)])],
      heights,
      12,
    )
    expect(laidOut(laid.brushes)).toEqual([
      { sampleId: 7, clips: ['low'] },
      { sampleId: 10, clips: ['top'], fadeIn: [4, 12] },
      { sampleId: 9, clips: ['low2'], fadeIn: [0, 8] },
    ])
  })

  it('names the tracks it adds by sound ids nothing has', () => {
    const laid = inLayers(
      [brush(7, [clip('top', 7), clip('mid', 7), clip('low', 7)]), brush(-3, [clip('top2', -3), clip('low2', -3)])],
      heights,
      24,
      // The sound a sample instrument plays.
      [40],
    )
    expect(laidOut(laid.brushes)).toEqual([
      { sampleId: 7, clips: ['low'], fadeIn: [0, 12] },
      { sampleId: 41, clips: ['top'], fadeIn: [6, 18] },
      { sampleId: 42, clips: ['mid'], fadeIn: [12, 24] },
      { sampleId: -3, clips: ['low2'], fadeIn: [0, 12] },
      { sampleId: 43, clips: ['top2'], fadeIn: [6, 18] },
    ])
  })

  it('counts a layer only when one of its strokes starts before the time is up', () => {
    // The middle stroke starts after the build: two layers come in, and it plays as it is.
    const laid = inLayers(
      [brush(7, [clip('top', 7, 0)]), brush(8, [clip('mid', 8, 30)]), brush(9, [clip('low', 9, 0)])],
      heights,
      24,
    )
    expect(laid.layers.map((layer) => layer.band)).toEqual(['back', 'front'])
    expect(laidOut(laid.brushes)).toEqual([
      { sampleId: 7, clips: ['top'], fadeIn: [8, 24] },
      { sampleId: 8, clips: ['mid'] },
      { sampleId: 9, clips: ['low'], fadeIn: [0, 16] },
    ])
    // The same brush comes back when nothing of it fades.
    expect(laid.brushes[1].clips[0].sourceId).toBe('8')
  })

  it('leaves muted strokes out of it', () => {
    const laid = inLayers(
      [brush(7, [clip('top', 7, 0), clip('low', 7, 0, { muted: true })]), brush(9, [clip('mid', 9, 0)])],
      heights,
      12,
    )
    // The muted stroke at the bottom is not the back: what sounds is two heights.
    expect(laid.layers.map((layer) => layer.band)).toEqual(['back', 'front'])
    expect(laidOut(laid.brushes)).toEqual([
      { sampleId: 7, clips: ['top', 'low'], fadeIn: [4, 12] },
      { sampleId: 9, clips: ['mid'], fadeIn: [0, 8] },
    ])
  })

  it('is one layer when the heights are not known, or all the same', () => {
    const laid = inLayers([brush(7, [clip('a', 7), clip('b', 7, 3)]), brush(9, [clip('c', 9)])], new Map(), 20)
    expect(laid.layers).toEqual([{ band: 'back', window: { fromSec: 0, toSec: 20 } }])
    expect(laidOut(laid.brushes)).toEqual([
      { sampleId: 7, clips: ['a', 'b'], fadeIn: [0, 20] },
      { sampleId: 9, clips: ['c'], fadeIn: [0, 20] },
    ])
    const level = inLayers(
      [brush(7, [clip('top', 7)]), brush(9, [clip('top2', 9)])],
      new Map([
        ['top', 5],
        ['top2', 5],
      ]),
      20,
    )
    expect(level.layers).toHaveLength(1)
  })

  it('has a first fade even with nothing painted, for the instrument', () => {
    const laid = inLayers([], heights, 30)
    expect(laid.brushes).toEqual([])
    expect(laid.layers).toEqual([])
    expect(laid.first).toEqual({ fromSec: 0, toSec: 30 })
  })
})

describe('a stroke that plays a variant of its sound, in a render that comes in by layer', () => {
  it('keeps the variant\u2019s audio on the track its layer is moved to, where the others take the track\u2019s own', () => {
    const variant = 1_000_000_000_000_123
    const audio = {} as AudioBuffer
    // One sound at two heights: its lower strokes are moved to a track of their own.
    const laid = inLayers(
      [
        brush(7, [clip('top', 7), clip('low', 7), clip('low-varied', 7, 0, { sourceId: String(variant) })], {
          variants: [{ sampleId: variant, buffer: audio }],
        }),
      ],
      new Map([
        ['top', 0],
        ['low', 10],
        ['low-varied', 10],
      ]),
      FADE_IN_SEC,
    )
    const moved = laid.brushes.find((each) => each.sampleId !== 7)
    expect(moved).toBeDefined()
    const bySource = Object.fromEntries((moved?.clips ?? []).map((played) => [played.id, played.sourceId]))
    const stayed = laid.brushes.find((each) => each.sampleId === 7)?.clips ?? []
    const all = { ...bySource, ...Object.fromEntries(stayed.map((played) => [played.id, played.sourceId])) }
    // Whichever track each landed on, the varied stroke names its variant and the others their track.
    expect(all['low-varied']).toBe(String(variant))
    for (const each of laid.brushes) {
      for (const played of each.clips) {
        if (played.id !== 'low-varied') expect(played.sourceId).toBe(String(each.sampleId))
      }
      // Every track of the sound still has the variant's audio to hand.
      expect(each.variants).toEqual([{ sampleId: variant, buffer: audio }])
    }
  })
})
