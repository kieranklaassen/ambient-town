import { describe, expect, it } from 'vitest'

import {
  DEPTH_FAR_HZ,
  DEPTH_LEVEL_DB,
  DEPTH_PAN,
  DEPTH_ROWS,
  DEPTH_SPACE_DB,
  PAN_WEAVE_ROWS,
  clampDepthAmount,
  placeAt,
  strokeCentreRow,
  strokePlace,
} from './paint-depth'

/** The room a stroke sounds in, against a stroke in front: its own level plus what it sends. */
function roomDb(place: { levelDb: number; spaceDb: number | null }): number {
  return place.spaceDb === null ? -Infinity : place.levelDb + place.spaceDb
}

describe('strokePlace', () => {
  it('leaves a default stroke on the top row as it is: in front, in the middle, dry', () => {
    expect(strokePlace({ row: 0, rows: 2 })).toEqual({
      depth: 0,
      levelDb: 0,
      pan: 0,
      lowpassHz: null,
      spaceDb: null,
    })
    // A thinner stroke on the top row sits above that middle, and is no nearer than in front.
    expect(strokePlace({ row: 0, rows: 1 }).depth).toBe(0)
  })

  it('reads a stroke by its middle', () => {
    expect(strokeCentreRow({ row: 6, rows: 2 })).toBe(7)
    expect(strokeCentreRow({ row: 5, rows: 4 })).toBe(7)
    expect(strokePlace({ row: 5, rows: 4 })).toEqual(strokePlace({ row: 6, rows: 2 }))
  })

  it('puts a stroke at the back 12 dB down, dull, and in more room than itself', () => {
    const back = strokePlace({ row: DEPTH_ROWS, rows: 2 })
    expect(back.depth).toBe(1)
    expect(back.levelDb).toBe(DEPTH_LEVEL_DB)
    expect(back.lowpassHz).toBe(DEPTH_FAR_HZ)
    // The room is 6 dB under a stroke in front, so 6 dB over this one.
    expect(roomDb(back)).toBeCloseTo(DEPTH_SPACE_DB, 6)
    expect(back.spaceDb).toBe(DEPTH_SPACE_DB - DEPTH_LEVEL_DB)
    // Nothing sits further back than the back.
    expect(strokePlace({ row: DEPTH_ROWS + 20, rows: 2 }).depth).toBe(1)
    expect(strokePlace({ row: DEPTH_ROWS + 20, rows: 2 }).levelDb).toBe(DEPTH_LEVEL_DB)
  })

  it('moves a stroke back a little with every row down the field', () => {
    let previous = strokePlace({ row: 0, rows: 2 })
    for (let row = 1; row <= DEPTH_ROWS; row += 1) {
      const place = strokePlace({ row, rows: 2 })
      expect(place.depth).toBeGreaterThan(previous.depth)
      expect(place.levelDb).toBeLessThan(previous.levelDb)
      expect(place.lowpassHz ?? Infinity).toBeLessThan(previous.lowpassHz ?? Infinity)
      expect(roomDb(place)).toBeGreaterThan(roomDb(previous))
      previous = place
    }
  })

  it('keeps a stroke halfway back mostly itself', () => {
    const half = strokePlace({ row: DEPTH_ROWS / 2, rows: 2 })
    expect(half.levelDb).toBe(-6)
    // The room there is about 9 dB under the stroke, where at the back it is 6 dB over.
    expect(half.spaceDb).toBeCloseTo(-9.03, 2)
  })

  it('weaves the strokes from side to side down the field, wider the further back', () => {
    const quarter = PAN_WEAVE_ROWS / 4
    const pan = (row: number) => strokePlace({ row, rows: 2 }).pan
    // Right, middle, left, middle, and round again.
    expect(pan(quarter)).toBeGreaterThan(0)
    expect(pan(2 * quarter)).toBe(0)
    expect(pan(3 * quarter)).toBeLessThan(0)
    expect(pan(4 * quarter)).toBe(0)
    expect(pan(5 * quarter)).toBeGreaterThan(pan(quarter))
    expect(Math.abs(pan(7 * quarter))).toBeGreaterThan(Math.abs(pan(3 * quarter)))
    for (let row = 0; row <= DEPTH_ROWS + 8; row += 1) {
      expect(Math.abs(pan(row))).toBeLessThanOrEqual(DEPTH_PAN)
      expect(Object.is(pan(row), -0)).toBe(false)
    }
    // The widest it gets, on the last turn of the weave before the back.
    expect(Math.abs(pan(DEPTH_ROWS - quarter))).toBeCloseTo(
      DEPTH_PAN * Math.sqrt(1 - quarter / DEPTH_ROWS),
      3,
    )
  })

  it('scales the whole effect by the amount, down to a flat field', () => {
    const stroke = { row: DEPTH_ROWS, rows: 2 }
    expect(strokePlace(stroke, 0)).toEqual(strokePlace({ row: 0, rows: 2 }))
    const half = strokePlace(stroke, 0.5)
    expect(half.depth).toBe(0.5)
    expect(half.levelDb).toBe(-6)
    expect(half.lowpassHz).toBe(placeAt(DEPTH_ROWS / 2 + 1).lowpassHz)
    expect(half.spaceDb).toBe(placeAt(DEPTH_ROWS / 2 + 1).spaceDb)
    // Past its ends the amount is the nearest end.
    expect(strokePlace(stroke, 3)).toEqual(strokePlace(stroke, 1))
    expect(strokePlace(stroke, -1)).toEqual(strokePlace(stroke, 0))
  })

  it('sends nothing into the room from just behind the front', () => {
    // One row down the room would be 47 dB under the stroke: there, and counted.
    expect(strokePlace({ row: 1, rows: 2 }).spaceDb).toBeCloseTo(-46.9, 1)
    // A tenth of a row down it is under the engine's floor, so it is left off.
    expect(placeAt(1.1).spaceDb).toBeNull()
    expect(placeAt(1.1).lowpassHz).not.toBeNull()
  })
})

describe('clampDepthAmount', () => {
  it('keeps the amount between none and all of it', () => {
    expect(clampDepthAmount(0.4)).toBe(0.4)
    expect(clampDepthAmount(-2)).toBe(0)
    expect(clampDepthAmount(2)).toBe(1)
    expect(clampDepthAmount(Number.NaN)).toBe(1)
  })
})
