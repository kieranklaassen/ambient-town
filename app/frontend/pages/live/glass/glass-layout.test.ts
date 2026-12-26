import { describe, expect, it } from 'vitest'

import { DEFAULT_SCALE_LOCK } from '@/audio/play-tools'

import { KEY_MIN_PX, glassNoteName, glassSheet } from './glass-layout'
import type { GlassLayout } from './glass-prefs'

const D_MAJOR = { ...DEFAULT_SCALE_LOCK, root: 2, scale: 'major' as const }
const piece = { scale: D_MAJOR, locked: false, kit: false }
const prefs = (layout: GlassLayout, rows: number | null = null, octave = 0) => ({ layout, rows, octave })

const SCREENS = [
  { width: 1180, height: 376 },
  { width: 820, height: 479 },
  { width: 312, height: 310 },
  { width: 900, height: 150 },
  { width: 1440, height: 700 },
]

describe('the keys on a glass', () => {
  it('are never smaller than a fingertip needs, whatever the layout, the size and the rows asked for', () => {
    for (const size of SCREENS) {
      for (const layout of ['scale', 'semitones', 'ribbon'] as const) {
        for (const rows of [null, 1, 3, 6]) {
          const sheet = glassSheet(size, prefs(layout, rows), piece)
          expect(size.width / sheet.columns).toBeGreaterThanOrEqual(KEY_MIN_PX)
          expect(size.height / sheet.rows).toBeGreaterThanOrEqual(KEY_MIN_PX)
          expect(sheet.all).toHaveLength(sheet.rows * sheet.columns)
        }
      }
    }
  })

  it('are fewer where the glass is smaller, down to one', () => {
    expect(glassSheet({ width: 1180, height: 376 }, prefs('scale'), piece).columns).toBeGreaterThan(glassSheet({ width: 312, height: 310 }, prefs('scale'), piece).columns)
    expect(glassSheet({ width: 30, height: 30 }, prefs('scale', 6), piece)).toMatchObject({ rows: 1, columns: 1 })
  })

  it('of the scale hold the notes of the piece\'s scale and no other, begin on its root, and name each', () => {
    const { all } = glassSheet(SCREENS[0], prefs('scale'), piece)
    expect(all[0]).toMatchObject({ root: true })
    expect(all.every(({ outside, name }) => !outside && name !== null)).toBe(true)
    expect(new Set(all.map(({ note }) => note % 12))).toEqual(new Set([2, 4, 6, 7, 9, 11, 1]))
  })

  it('of every note go up by semitones, with those outside the scale drawn back and left without a name', () => {
    const { all, columns } = glassSheet(SCREENS[0], prefs('semitones'), piece)
    for (let column = 1; column < columns; column += 1) expect(all[column].note - all[column - 1].note).toBe(1)
    expect(all.find(({ note }) => note % 12 === 3)).toMatchObject({ outside: true, name: null })
  })

  it('of the ribbon are one row, however many are asked for', () => {
    expect(glassSheet(SCREENS[0], prefs('ribbon', 5), piece)).toMatchObject({ rows: 1, rowsMost: 1 })
  })

  it('lie around the middle of what an instrument plays, on a large glass and on a phone\'s', () => {
    for (const size of SCREENS) {
      const { all } = glassSheet(size, prefs('scale'), piece)
      const middle = (all[0].note + all[all.length - 1].note) / 2
      expect(middle).toBeGreaterThan(50)
      expect(middle).toBeLessThanOrEqual(74)
    }
  })

  it('lie an octave lower for a bass, and still on the root', () => {
    for (const size of SCREENS) {
      const plain = glassSheet(size, prefs('scale'), piece).all
      const low = glassSheet(size, prefs('scale'), { ...piece, low: true }).all
      expect(plain[0].note - low[0].note).toBe(12)
      expect(low[0].root).toBe(true)
      expect(low[0].note).toBeGreaterThanOrEqual(19)
    }
  })

  it('move by octaves, and one past what there is to play is none', () => {
    const at = (octave: number) => glassSheet(SCREENS[0], prefs('scale', null, octave), piece).all
    expect(at(1)[0].note - at(0)[0].note).toBe(12)
    const large = glassSheet({ width: 2600, height: 700 }, prefs('scale', 6, 3), piece).all
    expect(large.some(({ none, name }) => none && name === null)).toBe(true)
  })

  it('of every note play the scale\'s own notes where the scale lock is on', () => {
    const sheet = glassSheet(SCREENS[0], prefs('semitones'), { ...piece, locked: true })
    const outside = sheet.all.find((key) => key.outside)!
    expect(new Set([2, 4, 6, 7, 9, 11, 1]).has(sheet.keys.noteAt(outside.row, outside.column) % 12)).toBe(true)
  })

  it('of a kit are its drums from the lowest, each by its name, with no scale', () => {
    const { all } = glassSheet(SCREENS[0], prefs('scale'), { ...piece, kit: true })
    expect(all[0]).toMatchObject({ note: 36, name: 'C2', root: false, outside: false })
    expect(all[1].note).toBe(37)
  })

  it('have middle C at C4', () => {
    expect(glassNoteName(60)).toBe('C4')
    expect(glassNoteName(57)).toBe('A3')
  })
})
