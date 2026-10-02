import { describe, expect, it } from 'vitest'

import { lanePlayheads, lanePositionSec } from './lane-playheads'
import { LOOP_LENGTH_SEC } from './timeline-model'

const colours = new Map([
  [1, 3],
  [2, 5],
])

describe('lanePositionSec', () => {
  it('is how far into its own pass a lane is', () => {
    expect(lanePositionSec(36, 0)).toBe(0)
    expect(lanePositionSec(36, 35)).toBe(35)
    expect(lanePositionSec(36, 40)).toBe(4)
    expect(lanePositionSec(36, 36 * 5 + 1.5)).toBeCloseTo(1.5, 9)
  })
})

describe('lanePlayheads', () => {
  const sounds = [
    { sampleId: 1, strokes: 2, laneSec: LOOP_LENGTH_SEC },
    { sampleId: 2, strokes: 1, laneSec: 36 },
    { sampleId: 3, strokes: 1, laneSec: 40 },
    { sampleId: 4, strokes: 0, laneSec: 38 },
  ]

  it('draws one for each painted sound with a lane of its own, in its colour', () => {
    expect(lanePlayheads(sounds, colours, 50)).toEqual([
      { sampleId: 2, colour: 5, positionSec: 14 },
      { sampleId: 3, colour: 1, positionSec: 10 },
    ])
  })

  it('leaves out a lane that is in the blank tape after the field', () => {
    // 34 s in: the 36 s lane is past the field's 32 s, the 40 s lane too.
    expect(lanePlayheads(sounds, colours, 34)).toEqual([])
    expect(lanePlayheads(sounds, colours, 38).map((head) => head.sampleId)).toEqual([2])
  })

  it('draws none while every lane is the field', () => {
    expect(lanePlayheads([{ sampleId: 1, strokes: 4, laneSec: LOOP_LENGTH_SEC }], colours, 100)).toEqual([])
  })
})
