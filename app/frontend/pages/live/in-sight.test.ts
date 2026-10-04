import { describe, expect, it } from 'vitest'

import { sightScroll } from './in-sight'

describe('where a list stands so a cell is in sight', () => {
  // The deck's scenes: rows of 60px in a list that shows 136px of them.
  const row = (n: number) => ({ start: (n - 1) * 60, size: 60 })

  it('stays where it is while the cell shows whole', () => {
    expect(sightScroll(row(1), { start: 0, size: 136 })).toBe(0)
    expect(sightScroll(row(2), { start: 0, size: 136 })).toBe(0)
    expect(sightScroll(row(4), { start: 110, size: 136 })).toBe(110)
  })

  it('moves as little as it takes for a cell that is cut or past the end', () => {
    // The third row ends at 180: the list stands at 44, with the row at its foot.
    expect(sightScroll(row(3), { start: 0, size: 136 })).toBe(44)
    expect(sightScroll(row(10), { start: 0, size: 136 })).toBe(464)
  })

  it('goes back to a cell before the part that shows, with the cell at its head', () => {
    expect(sightScroll(row(1), { start: 464, size: 136 })).toBe(0)
    expect(sightScroll(row(8), { start: 464, size: 136 })).toBe(420)
  })

  it('shows a cell larger than the list from its start', () => {
    expect(sightScroll({ start: 300, size: 220 }, { start: 0, size: 136 })).toBe(300)
    expect(sightScroll({ start: 300, size: 220 }, { start: 340, size: 136 })).toBe(300)
  })
})
