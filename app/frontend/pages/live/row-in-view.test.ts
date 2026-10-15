import { describe, expect, it } from 'vitest'

import { scrollToShow } from './row-in-view'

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
