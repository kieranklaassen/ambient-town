import { describe, expect, it } from 'vitest'

import { brushTrackName } from '@/audio/arrangement-score'

import {
  LAYER_FADES_DB,
  LAYER_SILENT_LEVEL,
  fadedLevel,
  isLayerFade,
  layerFadeOps,
} from './layer-fade'

const db = (level: number) => 20 * Math.log10(level)

describe('fadedLevel', () => {
  it('lowers a fader by that many decibels, from wherever it stands', () => {
    expect(db(fadedLevel(1, 3))).toBeCloseTo(-3, 9)
    expect(db(fadedLevel(0.5, 6))).toBeCloseTo(db(0.5) - 6, 9)
  })

  it('adds up over passes and ends in silence', () => {
    let level = 1
    for (let pass = 0; pass < 4; pass += 1) level = fadedLevel(level, 3)
    expect(db(level)).toBeCloseTo(-12, 9)
    for (let pass = 0; pass < 40; pass += 1) level = fadedLevel(level, 3)
    expect(level).toBe(0)
    expect(fadedLevel(LAYER_SILENT_LEVEL * 1.01, 1.5)).toBe(0)
  })

  it('leaves the level alone when the fade is off', () => {
    expect(fadedLevel(0.8, 0)).toBe(0.8)
  })
})

describe('layerFadeOps', () => {
  const levels = (known: Record<number, number>) => ({
    soundLevel: (sampleId: number) => known[sampleId] ?? null,
  })

  it('moves the fader of every layer named, and of nothing else', () => {
    const ops = layerFadeOps(levels({ 7: 1, 8: 0.5, 9: 1 }), [7, 8], 6)
    expect(ops).toEqual([
      { type: 'strip.set', owner: brushTrackName(7), param: 'level', value: fadedLevel(1, 6) },
      { type: 'strip.set', owner: brushTrackName(8), param: 'level', value: fadedLevel(0.5, 6) },
    ])
  })

  it('skips a layer whose track is gone or already silent', () => {
    expect(layerFadeOps(levels({ 7: 0 }), [7, 8], 3)).toEqual([])
  })

  it('does nothing when the fade is off', () => {
    expect(layerFadeOps(levels({ 7: 1 }), [7], 0)).toEqual([])
  })
})

describe('isLayerFade', () => {
  it('knows the steps on offer', () => {
    for (const step of LAYER_FADES_DB) expect(isLayerFade(step)).toBe(true)
    expect(isLayerFade(2)).toBe(false)
    expect(isLayerFade('3')).toBe(false)
  })
})
