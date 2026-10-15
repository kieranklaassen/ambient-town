import { describe, expect, it } from 'vitest'

import { roomInside, scrollToShow } from './row-in-view'

describe('scrollToShow', () => {
  it('leaves a list whose row is whole in its room', () => {
    expect(scrollToShow({ top: 100, bottom: 156 }, { top: 110, bottom: 132 })).toBe(0)
    expect(scrollToShow({ top: 100, bottom: 156 }, { top: 100, bottom: 156 })).toBe(0)
  })

  it('scrolls down as far as the end of a row under its room', () => {
    expect(scrollToShow({ top: 100, bottom: 156 }, { top: 150, bottom: 172 })).toBe(16)
    expect(scrollToShow({ top: 100, bottom: 156 }, { top: 300, bottom: 322 })).toBe(166)
  })

  it('scrolls up to the top of a row over its room', () => {
    expect(scrollToShow({ top: 100, bottom: 156 }, { top: 60, bottom: 82 })).toBe(-40)
    expect(scrollToShow({ top: 100, bottom: 156 }, { top: 90, bottom: 112 })).toBe(-10)
  })

  it('keeps the top of a row taller than its room', () => {
    expect(scrollToShow({ top: 100, bottom: 120 }, { top: 130, bottom: 160 })).toBe(30)
  })
})

describe('roomInside', () => {
  it('keeps clear of the ends a list fades', () => {
    expect(roomInside({ top: 100, bottom: 200 }, { top: 24, bottom: 24 }, 20)).toEqual({ top: 124, bottom: 176 })
    // A row brought to the end of the room alone would be whole and drawn under the fade; brought inside it, it is drawn whole.
    expect(scrollToShow({ top: 100, bottom: 200 }, { top: 180, bottom: 200 })).toBe(0)
    expect(scrollToShow(roomInside({ top: 100, bottom: 200 }, { top: 24, bottom: 24 }, 20), { top: 180, bottom: 200 })).toBe(24)
  })

  it('leaves the ends alone where the room would then be shorter than the row', () => {
    // A bar a few cells high: the list is three rows tall and its two fades would leave less than one row.
    expect(roomInside({ top: 100, bottom: 160 }, { top: 24, bottom: 24 }, 20)).toEqual({ top: 100, bottom: 160 })
    // A room of 67 leaves 19 of the 20 a row needs; one pixel more and the ends are kept clear again.
    expect(roomInside({ top: 100, bottom: 167 }, { top: 24, bottom: 24 }, 20)).toEqual({ top: 100, bottom: 167 })
    expect(roomInside({ top: 100, bottom: 168 }, { top: 24, bottom: 24 }, 20)).toEqual({ top: 124, bottom: 144 })
  })

  it('reads a list that fades neither end as the whole of its room', () => {
    expect(roomInside({ top: 100, bottom: 200 }, { top: 0, bottom: 0 }, 20)).toEqual({ top: 100, bottom: 200 })
  })
})
