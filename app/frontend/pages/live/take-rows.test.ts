import { describe, expect, it } from 'vitest'

import { DEFAULT_FIELD_ROWS, TAKE_ROWS, phraseRow, takeRow } from './take-rows'

const stroke = (row: number, startSec: number, durationSec: number, rows = 2) => ({
  row,
  rows,
  startSec,
  durationSec,
})

describe('takeRow', () => {
  it('starts at the top of an empty field', () => {
    expect(takeRow([], 0, 32)).toBe(0)
  })

  it('stacks each layer under the last', () => {
    const first = stroke(0, 0, 32)
    const second = stroke(2, 0, 32)
    expect(takeRow([first], 0, 32)).toBe(2)
    expect(takeRow([first, second], 0, 8)).toBe(4)
  })

  it('shares a band with a stroke it does not meet in time', () => {
    expect(takeRow([stroke(0, 0, 8)], 8, 4)).toBe(0)
    expect(takeRow([stroke(0, 0, 8)], 7.5, 4)).toBe(2)
  })

  it('counts a stroke that covers only part of the band', () => {
    // A one-row stroke on row 1 is in the way of rows 0 and 1.
    expect(takeRow([stroke(1, 0, 32, 1)], 0, 4)).toBe(2)
    // A tall stroke from row 1 takes two bands.
    expect(takeRow([stroke(1, 0, 32, 3)], 0, 4)).toBe(4)
  })

  it('stays on the field', () => {
    const full = Array.from({ length: 3 }, (_, band) => stroke(band * 2, 0, 32))
    const row = takeRow(full, 0, 32, 6)
    expect(row + TAKE_ROWS).toBeLessThanOrEqual(6)
  })

  it('takes the band with the least in the way when the field is full', () => {
    const strokes = [stroke(0, 0, 32), stroke(2, 0, 4), stroke(4, 0, 32)]
    expect(takeRow(strokes, 0, 32, 6)).toBe(2)
  })

  it('measures a take to the end of the loop, not past it', () => {
    expect(takeRow([stroke(0, 30, 2)], 28, 10, 2)).toBe(0)
    expect(DEFAULT_FIELD_ROWS % TAKE_ROWS).toBe(0)
  })
})

describe('phraseRow', () => {
  const span = (startSec: number, durationSec: number) => ({ startSec, durationSec })

  it('is the row a take of one stroke would get', () => {
    const strokes = [stroke(0, 0, 8), stroke(2, 6, 4)]
    expect(phraseRow(strokes, [span(4, 4)])).toBe(takeRow(strokes, 4, 4))
    expect(phraseRow([], [span(0, 4)])).toBe(0)
  })

  it('keeps a phrase that ran past the end of the loop on one line, free for both its strokes', () => {
    // The top band is free at the end of the loop but not at its start.
    const strokes = [stroke(0, 0, 4)]
    expect(phraseRow(strokes, [span(30, 2), span(0, 1)])).toBe(2)
    expect(phraseRow(strokes, [span(30, 2)])).toBe(0)
  })

  it('shares a line with a stroke it only meets for a moment, when told how long a meeting is', () => {
    const strokes = [stroke(0, 0, 5)]
    // Two sections of one playing overlap by their crossfade.
    expect(phraseRow(strokes, [span(4.8, 4)])).toBe(2)
    expect(phraseRow(strokes, [span(4.8, 4)], DEFAULT_FIELD_ROWS, TAKE_ROWS, 0.25)).toBe(0)
    expect(phraseRow(strokes, [span(4.5, 4)], DEFAULT_FIELD_ROWS, TAKE_ROWS, 0.25)).toBe(2)
  })

  it('takes the band with the least in the way of all its strokes when the field is full', () => {
    const strokes = [stroke(0, 0, 32), stroke(2, 0, 1), stroke(4, 28, 4)]
    expect(phraseRow(strokes, [span(30, 2), span(0, 2)], 6)).toBe(2)
  })
})
