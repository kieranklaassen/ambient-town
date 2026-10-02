import { describe, expect, it } from 'vitest'

import { gainTag, passHits } from './timeline-clip'
import { strokeGainDb } from './timeline-clips'
import { DEFAULT_STROKE_ROWS } from './timeline-model'

describe('passHits', () => {
  it('places each onset of the pass as a fraction of it', () => {
    // A 4 s pass drawn 400 px wide.
    expect(passHits([0, 1, 2, 3], 0, 4, 400)).toEqual([0, 0.25, 0.5, 0.75])
  })

  it('counts from where the stroke enters the source', () => {
    // Entering at 1 s: the onset at 0.5 s is before the pass, the one at 5 s after it.
    expect(passHits([0.5, 1, 3, 5], 1, 4, 400)).toEqual([0, 0.5])
    expect(passHits([0.5, 1, 3, 5], 0, 6, 600)).toEqual([0.5 / 6, 1 / 6, 0.5, 5 / 6])
  })

  it('leaves out an onset on the very end of the pass', () => {
    expect(passHits([2, 4], 0, 4, 400)).toEqual([0.5])
  })

  it('drops hits closer than 4 px to the last one it kept', () => {
    // 10 px a second: 0.2 s is 2 px on, 0.5 s is 5 px, 0.8 s only 3 px past that.
    expect(passHits([0, 0.2, 0.5, 0.8, 1], 0, 4, 40)).toEqual([0, 0.125, 0.25])
    // The same onsets with room to show them all.
    expect(passHits([0, 0.2, 0.5, 0.8, 1], 0, 4, 400)).toHaveLength(5)
  })

  it('thins a roll to what the width can show', () => {
    const roll = Array.from({ length: 100 }, (_, index) => index * 0.01)
    const hits = passHits(roll, 0, 1, 40)
    expect(hits).toHaveLength(10)
    expect(hits[0]).toBe(0)
    for (let i = 1; i < hits.length; i++) {
      expect((hits[i] - hits[i - 1]) * 40).toBeGreaterThanOrEqual(4 - 1e-9)
    }
  })

  it('is empty without onsets or with none inside the pass', () => {
    expect(passHits([], 0, 4, 400)).toEqual([])
    expect(passHits([0.5, 9], 1, 4, 400)).toEqual([])
  })
})

describe('gainTag', () => {
  it('says nothing for the default brush, which plays the sample at its own level', () => {
    expect(gainTag(DEFAULT_STROKE_ROWS)).toBeNull()
    expect(gainTag(2)).toBeNull()
  })

  it('shows the level of the other brush sizes in whole dB, signed', () => {
    expect(gainTag(1)).toBe('-6 dB')
    expect(gainTag(3)).toBe('+4 dB')
    expect(gainTag(4)).toBe('+6 dB')
  })

  it('adds the stroke\u2019s own level to its brush size, to the tenth of a dB', () => {
    expect(gainTag(2, -6)).toBe('-6 dB')
    expect(gainTag(2, -7.5)).toBe('-7.5 dB')
    expect(gainTag(2, 3)).toBe('+3 dB')
    expect(gainTag(1, -6)).toBe('-12 dB')
    expect(gainTag(4, -36)).toBe('-30 dB')
    // A level that takes back what the brush size gives leaves nothing to say.
    expect(gainTag(4, -6)).toBeNull()
    expect(gainTag(2, 0)).toBeNull()
  })

  it('agrees with the gain the stroke plays at', () => {
    for (const rows of [1, 3, 4]) {
      expect(Number.parseInt(gainTag(rows)!, 10)).toBe(Math.round(strokeGainDb(rows)))
    }
  })
})
