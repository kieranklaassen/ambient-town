// The field on the pads as geometry: which stretch of the piece and which
// rows of the room a pad stands for, and which strokes are under it.

import { describe, expect, it } from 'vitest'

import { ROOM_ROWS, createSampleRegion } from '@/pages/live/timeline-model'

import {
  FIELD_COLUMNS,
  FIELD_PAD_ROWS,
  FIELD_ROWS_PER_PAD,
  fieldCell,
  fieldColumnAt,
  fieldPadRow,
  spanInColumn,
  strokeStep,
  strokesAtPlayhead,
  strokesInOrder,
  strokesUnder,
} from './field'

const LOOP = 32

function stroke(id: string, startSec: number, durationSec: number, row = 0, rows = 2) {
  return createSampleRegion({ id, sampleId: 1, name: id, url: `/${id}.wav`, startSec, durationSec, row, rows })
}

describe('a pad of the field', () => {
  it('stands for an eighth of the piece and three rows of the room, the front of the room at the top', () => {
    expect(FIELD_ROWS_PER_PAD * FIELD_PAD_ROWS).toBe(ROOM_ROWS)
    // The top left pad: the start of the piece, the front of the room.
    expect(fieldCell(7, 0, LOOP)).toEqual({ startSec: 0, endSec: 4, row: 0, rows: 3 })
    // The bottom right pad: the end of the piece, the back of the room.
    expect(fieldCell(0, 7, LOOP)).toEqual({ startSec: 28, endSec: 32, row: 21, rows: 3 })
    // A piece twice as long has pads twice as long.
    expect(fieldCell(7, 1, 64)).toMatchObject({ startSec: 8, endSec: 16 })
  })

  it('covers the whole field between them, with no pad over another', () => {
    const rows = new Set<number>()
    for (let padRow = 0; padRow < FIELD_PAD_ROWS; padRow += 1) {
      const cell = fieldCell(padRow, 0, LOOP)
      for (let row = cell.row; row < cell.row + cell.rows; row += 1) {
        expect(rows.has(row)).toBe(false)
        rows.add(row)
        expect(fieldPadRow(row)).toBe(padRow)
      }
    }
    expect(rows.size).toBe(ROOM_ROWS)
    for (let column = 0; column < FIELD_COLUMNS - 1; column += 1) {
      expect(fieldCell(0, column, LOOP).endSec).toBe(fieldCell(0, column + 1, LOOP).startSec)
    }
  })

  it('says which column the playhead is in, and stays on the last one at the very end', () => {
    expect(fieldColumnAt(0, LOOP)).toBe(0)
    expect(fieldColumnAt(3.99, LOOP)).toBe(0)
    expect(fieldColumnAt(4, LOOP)).toBe(1)
    expect(fieldColumnAt(31.9, LOOP)).toBe(7)
    expect(fieldColumnAt(32, LOOP)).toBe(7)
    expect(fieldColumnAt(5, 0)).toBe(0)
  })
})

describe('the strokes under a pad', () => {
  it('are the ones that reach into its time and its rows, the fullest first', () => {
    const wide = stroke('wide', 0, 12, 0, 2)
    const short = stroke('short', 4, 1, 1, 2)
    const far = stroke('far', 4, 4, 12, 2)
    const strokes = [short, wide, far]
    // The second pad of the top row: both of the front strokes are under it, the wide one more.
    expect(strokesUnder(strokes, fieldCell(7, 1, LOOP)).map((entry) => entry.id)).toEqual(['wide', 'short'])
    // The fifth pad row down holds rows 12 to 14: only the far stroke.
    expect(strokesUnder(strokes, fieldCell(3, 1, LOOP)).map((entry) => entry.id)).toEqual(['far'])
    expect(strokesUnder(strokes, fieldCell(7, 5, LOOP))).toEqual([])
  })

  it('leave out a stroke that only touches the edge of the pad', () => {
    const before = stroke('before', 0, 4, 0, 2)
    const above = stroke('above', 4, 4, 0, 3)
    expect(strokesUnder([before], fieldCell(7, 1, LOOP))).toEqual([])
    expect(strokesUnder([above], fieldCell(6, 1, LOOP))).toEqual([])
    expect(spanInColumn(0, 4, fieldCell(7, 1, LOOP))).toBe(false)
    expect(spanInColumn(0, 4.5, fieldCell(7, 1, LOOP))).toBe(true)
  })
})

describe('walking the strokes', () => {
  const a = stroke('a', 0, 2, 4)
  const b = stroke('b', 0, 2, 0)
  const c = stroke('c', 8, 4, 0)
  const d = stroke('d', 20, 4, 0)
  const strokes = [d, a, c, b]

  it('goes from the left, and from the front where two start together', () => {
    expect(strokesInOrder(strokes).map((entry) => entry.id)).toEqual(['b', 'a', 'c', 'd'])
  })

  it('steps on from the selected one, round the ends', () => {
    expect(strokeStep(strokes, 'b', 1, 0)?.id).toBe('a')
    expect(strokeStep(strokes, 'd', 1, 0)?.id).toBe('b')
    expect(strokeStep(strokes, 'b', -1, 0)?.id).toBe('d')
  })

  it('starts from the playhead when none is selected', () => {
    expect(strokeStep(strokes, null, 1, 9)?.id).toBe('c')
    expect(strokeStep(strokes, null, 1, 13)?.id).toBe('d')
    expect(strokeStep(strokes, null, 1, 30)?.id).toBe('b')
    expect(strokeStep(strokes, null, -1, 9)?.id).toBe('c')
    expect(strokeStep(strokes, null, -1, 30)?.id).toBe('d')
    expect(strokeStep([], null, 1, 0)).toBeNull()
  })

  it('finds what sounds where the playhead is, from the front of the room', () => {
    expect(strokesAtPlayhead(strokes, 1).map((entry) => entry.id)).toEqual(['b', 'a'])
    expect(strokesAtPlayhead(strokes, 0).map((entry) => entry.id)).toEqual(['b', 'a'])
    // A stroke has ended at its end: the playhead on it is past it.
    expect(strokesAtPlayhead(strokes, 2)).toEqual([])
    expect(strokesAtPlayhead(strokes, 8).map((entry) => entry.id)).toEqual(['c'])
  })
})
