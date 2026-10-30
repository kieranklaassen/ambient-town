// What the field makes of the sound before it paints: the rows the spectrum is read in, each
// row's level as it follows the sound, and how much ink a level lays down. The painting
// itself is a canvas, and is looked at in a browser.

import { describe, expect, it } from 'vitest'

import { hearing, ink, listen, rowsOf, ROWS } from './field'
import { between } from './mix'

const BINS = 4096
const NYQUIST = 22_050
const EAR = { floorDb: -100, ceilingDb: -10 }
const rows = rowsOf(BINS, NYQUIST)

/** A spectrum that is silent but for these bins, each at a loudness from 0 to 255. */
function spectrum(loud: Record<number, number> = {}): Uint8Array {
  const made = new Uint8Array(BINS)
  for (const [bin, level] of Object.entries(loud)) made[Number(bin)] = level
  return made
}

/** Listens to the same spectrum for so many seconds, a frame at a time. */
function hold(heard: ReturnType<typeof hearing>, sound: Uint8Array, seconds: number) {
  for (let frame = 0; frame < seconds * 60; frame += 1) listen(sound, EAR, rows, heard, 1 / 60)
}

const hz = (bin: number) => (bin / BINS) * NYQUIST

describe('the rows', () => {
  it('are sixteen parts of the spectrum, each beginning where the one under it ends, from 40 hertz to 12,000', () => {
    expect(rows).toHaveLength(ROWS)
    rows.forEach(([from, to], row) => {
      expect(to).toBeGreaterThan(from)
      if (row > 0) expect(from).toBe(rows[row - 1][1])
    })
    expect(hz(rows[0][0])).toBeGreaterThan(30)
    expect(hz(rows[0][0])).toBeLessThanOrEqual(40)
    expect(hz(rows[ROWS - 1][1])).toBeGreaterThan(11_500)
    expect(hz(rows[ROWS - 1][1])).toBeLessThan(12_500)
  })

  it('are equal steps of pitch: each row spans the same interval', () => {
    const spans = rows.map(([from, to]) => to / from)
    // The lowest rows are a few bins each, so they are held to it less closely.
    for (const span of spans.slice(4)) expect(span).toBeCloseTo(spans[ROWS - 1], 1)
  })

  it('have a bin each at least where the spectrum is read coarsely', () => {
    const coarse = rowsOf(256, NYQUIST)
    expect(coarse).toHaveLength(ROWS)
    for (const [from, to] of coarse) expect(to).toBeGreaterThan(from)
  })
})

describe('listening', () => {
  it('hears nothing in silence', () => {
    const heard = hearing()
    hold(heard, spectrum(), 5)

    expect([...heard.levels]).toEqual(new Array(ROWS).fill(0))
  })

  it('brings the one row that sounds up to its full level, and no other', () => {
    const heard = hearing()
    const [from] = rows[6]
    hold(heard, spectrum({ [from]: 200 }), 5)

    expect(heard.levels[6]).toBeGreaterThan(0.99)
    expect([...heard.levels].filter((level) => level > 0)).toHaveLength(1)
  })

  it('follows the sound over about half a second and not in a frame', () => {
    const heard = hearing()
    const sound = spectrum({ [rows[6][0]]: 200 })

    listen(sound, EAR, rows, heard, 1 / 60)
    expect(heard.levels[6]).toBeGreaterThan(0)
    expect(heard.levels[6]).toBeLessThan(0.1)

    hold(heard, sound, 0.5)
    expect(heard.levels[6]).toBeGreaterThan(0.6)
    expect(heard.levels[6]).toBeLessThan(0.7)
  })

  it('places a row by how far it is under the loudest: one 18 decibels under is at half', () => {
    const heard = hearing()
    // The row over another is lifted two decibels more by the tilt, so its bin is 20 under to stand 18 under.
    const under = Math.round((20.06 / (EAR.ceilingDb - EAR.floorDb)) * 255)
    hold(heard, spectrum({ [rows[8][0]]: 200, [rows[9][0]]: 200 - under }), 5)

    expect(heard.levels[8]).toBeGreaterThan(0.99)
    expect(heard.levels[9]).toBeCloseTo(0.5, 1)
  })

  it('paints a quiet piece as fully as a loud one once it has played a while', () => {
    const heard = hearing()
    const [bin] = rows[5]
    hold(heard, spectrum({ [bin]: 220 }), 3)
    expect(heard.levels[5]).toBeGreaterThan(0.99)

    // The same row, 25 decibels quieter: thin at first, and full again when the measure has come down to it.
    const quiet = spectrum({ [bin]: 150 })
    hold(heard, quiet, 2)
    expect(heard.levels[5]).toBeLessThan(0.5)

    hold(heard, quiet, 30)
    expect(heard.levels[5]).toBeGreaterThan(0.99)
  })

  it('paints next to nothing for a sound near silence, however long it lasts', () => {
    const heard = hearing()
    hold(heard, spectrum({ [rows[5][0]]: 40 }), 120)

    expect(ink(heard.levels[5])).toBe(0)
  })

  it('lifts the high rows, so a high part as loud as a low one is painted thicker', () => {
    const low = hearing()
    const high = hearing()
    const both = spectrum({ [rows[2][0]]: 160, [rows[13][0]]: 160 })
    hold(low, both, 5)
    hold(high, both, 5)

    expect(low.levels[13]).toBeGreaterThan(low.levels[2])
    expect(high.levels[13]).toBeGreaterThan(0.99)
  })
})

describe('ink', () => {
  it('lays down nothing under the threshold, everything at the full level, and more the louder between them', () => {
    expect(ink(0)).toBe(0)
    expect(ink(0.3)).toBe(0)
    expect(ink(1)).toBe(1)
    expect(ink(2)).toBe(1)

    const levels = [0.35, 0.5, 0.65, 0.8, 0.95].map(ink)
    expect([...levels].sort((a, b) => a - b)).toEqual(levels)
    expect(levels[0]).toBeGreaterThan(0)
  })
})

describe('a fade', () => {
  it('ends where it was sent, from wherever it began', () => {
    expect(between(0, 1, 0)).toBe(0)
    expect(between(0, 1, 1)).toBe(1)
    expect(between(1, 0, 0)).toBe(1)
    expect(between(1, 0, 1)).toBeCloseTo(0, 10)
    expect(between(0.4, 0.4, 0.5)).toBeCloseTo(0.4, 10)
    expect(between(0.25, 0.75, 2)).toBe(0.75)
    expect(between(0.25, 0.75, -1)).toBe(0.25)
  })

  it('keeps two pieces that cross as loud together as either is alone, all the way through', () => {
    for (let part = 0; part <= 1; part += 0.05) {
      const up = between(0, 1, part)
      const down = between(1, 0, part)
      expect(up * up + down * down).toBeCloseTo(1, 10)
    }
  })
})
