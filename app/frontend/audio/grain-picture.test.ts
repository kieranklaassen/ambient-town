import { describe, expect, it } from 'vitest'

import { GRAIN_WAVE_COLUMNS, grainMarkPaths, grainMarks, grainWave, grainWavePath, sprayReach, type GrainCloud } from './grain-picture'

const cloud = (change: Partial<GrainCloud> = {}): GrainCloud => ({
  spot: 0.5,
  sizeSec: 0.2,
  density: 4,
  spray: 0,
  durationSec: 10,
  speed: 1,
  ...change,
})

describe('the wave of the open sound', () => {
  it('is the highest sample of each column, either side and in either channel', () => {
    const left = new Float32Array(400)
    const right = new Float32Array(400)
    left[10] = -0.5
    right[390] = 0.9
    const wave = grainWave([left, right], 4)
    expect(Array.from(wave).map((value) => Math.round(value * 10) / 10)).toEqual([0.5, 0, 0, 0.9])
  })

  it('is flat for a sound with nothing in it, and as wide as the drawing by default', () => {
    expect(grainWave([]).length).toBe(GRAIN_WAVE_COLUMNS)
    expect(Array.from(grainWave([new Float32Array(0)], 3))).toEqual([0, 0, 0])
  })

  it('draws one mirrored line a column, never thinner than a hair', () => {
    expect(grainWavePath(Float32Array.from([0, 1]))).toBe('M25.00 49.5V50.5M75.00 4.0V96.0')
  })
})

describe('the grains that sound', () => {
  it('are as many as Density once the cloud has run a grain long', () => {
    expect(grainMarks(1, cloud()).length).toBe(4)
    expect(grainMarks(1, cloud({ density: 12 })).length).toBe(12)
  })

  it('begin with one and grow', () => {
    expect(grainMarks(0, cloud()).length).toBe(1)
    expect(grainMarks(0.11, cloud()).length).toBe(3)
  })

  it('stand on the spot with no spray, reading on through the sound as they age', () => {
    for (const mark of grainMarks(1, cloud())) {
      expect(mark.at).toBeGreaterThanOrEqual(0.5)
      // A grain reads its own length of the sound: 0.2 s of 10 s.
      expect(mark.at).toBeLessThanOrEqual(0.52)
    }
  })

  it('read twice as far an octave up', () => {
    const far = (speed: number) => Math.max(...grainMarks(1.049, cloud({ speed })).map((mark) => mark.at)) - 0.5
    expect(far(2)).toBeCloseTo(far(1) * 2, 6)
  })

  it('scatter within the reach of Spray and no further', () => {
    const wide = cloud({ spray: 0.6, sizeSec: 0.01, density: 16 })
    const reach = sprayReach(0.6)
    expect(reach).toBeCloseTo(0.18, 6)
    const seen: number[] = []
    for (let sec = 0; sec < 2; sec += 0.013) seen.push(...grainMarks(sec, wide).map((mark) => mark.at))
    expect(Math.min(...seen)).toBeGreaterThanOrEqual(0.5 - reach)
    expect(Math.max(...seen)).toBeLessThanOrEqual(0.5 + reach + 0.001)
    // And they do scatter: most of the reach is used.
    expect(Math.max(...seen) - Math.min(...seen)).toBeGreaterThan(reach)
  })

  it('are the same grains every time for the same moment', () => {
    expect(grainMarks(0.77, cloud({ spray: 0.5 }))).toEqual(grainMarks(0.77, cloud({ spray: 0.5 })))
  })

  it('fade in and out as a bell', () => {
    const levels = grainMarks(1, cloud()).map((mark) => mark.level)
    expect(Math.max(...levels)).toBeLessThanOrEqual(1)
    expect(Math.min(...levels)).toBeGreaterThanOrEqual(0)
  })

  it('are none for a cloud that cannot sound', () => {
    expect(grainMarks(1, cloud({ sizeSec: 0 }))).toEqual([])
    expect(grainMarks(1, cloud({ durationSec: 0 }))).toEqual([])
    expect(grainMarks(-1, cloud())).toEqual([])
  })

  it('are drawn in three strengths', () => {
    const [faint, mid, full] = grainMarkPaths([
      { at: 0.1, level: 0.1 },
      { at: 0.5, level: 0.5 },
      { at: 0.9, level: 1 },
    ])
    expect(faint).toBe('M10.00 36.4V63.6')
    expect(mid).toBe('M50.00 22.0V78.0')
    expect(full).toBe('M90.00 4.0V96.0')
  })
})
