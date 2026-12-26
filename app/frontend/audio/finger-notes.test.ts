import { describe, expect, it } from 'vitest'

import { FingerLines, cutFingers, fingerAt, fingersFrom, sameFingers, stretchedFingers } from './finger-notes'

describe('the lines of a finger', () => {
  it('are thinned to the points that say them, and stand still through a pause', () => {
    const lines = new FingerLines()
    expect(lines.get()).toBeUndefined()
    for (let index = 0; index <= 100; index += 1) lines.add('bend', index / 50, index / 100)
    lines.add('bend', 0, 3)
    const { bend } = lines.get()!
    expect(bend).toHaveLength(4)
    expect(fingerAt(bend, 0.5)).toBeCloseTo(1, 1)
    expect(fingerAt(bend, 2)).toBeCloseTo(2, 1)
    expect(bend!.slice(2)).toEqual([[2.995, 2], [3, 0]])
  })

  it('stay short however long a finger moves', () => {
    const lines = new FingerLines()
    for (let index = 0; index < 20_000; index += 1) lines.add('press', 0.5 + 0.4 * Math.sin(index / 400), index / 200)
    const { press } = lines.get()!
    expect(press!.length).toBeLessThan(600)
    expect(fingerAt(press, 50)).toBeCloseTo(0.5 + 0.4 * Math.sin(25), 1)
  })

  it('are cut with their note, with the value where each end falls', () => {
    const fingers = { bend: [[1, 0], [2, 2]], press: [[3, 1]] } as const
    expect(cutFingers(fingers, 1.5)).toEqual({ bend: [[0, 1], [0.5, 2]], press: [[1.5, 1]] })
    expect(cutFingers(fingers, 0, 1.5)).toEqual({ bend: [[1, 0], [1.5, 1]] })
    expect(cutFingers(fingers, 5)).toEqual({ bend: [[0, 2]], press: [[0, 1]] })
    expect(cutFingers(fingers, 0, 0.5)).toBeUndefined()
    expect(cutFingers(undefined, 0, 1)).toBeUndefined()
  })

  it('stretch with their note', () => {
    expect(stretchedFingers({ bend: [[1, 2]] }, 2)).toEqual({ bend: [[2, 2]] })
    expect(stretchedFingers(undefined, 2)).toBeUndefined()
  })

  it('are read back as far as they are lines, inside what an axis can be', () => {
    expect(fingersFrom({ bend: [[2, 99], [1, -1], ['x', 2], [3], [-1, 0]], press: [[0, 4]], tilt: [[0, 1]] })).toEqual({
      bend: [[1, -1], [2, 48]],
      press: [[0, 1]],
    })
    for (const nothing of [undefined, null, 3, 'bend', {}, { bend: [] }, { bend: 'up' }]) expect(fingersFrom(nothing)).toBeUndefined()
  })

  it('are the same whichever order their axes are in', () => {
    expect(sameFingers({ bend: [[0, 1]], press: [[0, 1]] }, { press: [[0, 1]], bend: [[0, 1]] })).toBe(true)
    expect(sameFingers({ bend: [[0, 1]] }, undefined)).toBe(false)
    expect(sameFingers(undefined, undefined)).toBe(true)
  })
})
