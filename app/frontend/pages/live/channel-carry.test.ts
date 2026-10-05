import { describe, expect, it } from 'vitest'

import { carryScroll, channelUnder } from './channel-carry'

describe('channelUnder', () => {
  const SPANS = [
    { sampleId: 7, left: 0, right: 80 },
    { sampleId: 9, left: 80, right: 160 },
    { sampleId: 11, left: 164, right: 244 },
  ]

  it('is the strip the pointer is over, each from its left edge up to its right', () => {
    expect([0, 79.9, 80, 159, 164, 243].map((x) => channelUnder(SPANS, 7, x))).toEqual([null, null, 9, 9, 11, 11])
  })

  it('is never the strip being carried, and none between strips or past them', () => {
    expect(channelUnder(SPANS, 9, 100)).toBeNull()
    expect(channelUnder(SPANS, 9, 40)).toBe(7)
    expect([-1, 160, 163.9, 244, 900].map((x) => channelUnder(SPANS, 7, x))).toEqual([null, null, null, null, null])
    expect(channelUnder([], 7, 10)).toBeNull()
  })
})

describe('carryScroll', () => {
  it('leaves the strips still while the pointer is clear of both ends', () => {
    expect([36, 200, 364].map((x) => carryScroll(x, 0, 400))).toEqual([0, 0, 0])
  })

  it('scrolls faster the nearer an end the pointer is, and no faster past it', () => {
    expect([35, 18, 0, -50].map((x) => carryScroll(x, 0, 400))).toEqual([-1, -7, -14, -14])
    expect([365, 382, 400, 450].map((x) => carryScroll(x, 0, 400))).toEqual([1, 7, 14, 14])
    // The view starts wherever it stands in the window.
    expect(carryScroll(110, 100, 500)).toBeLessThan(0)
    expect(carryScroll(136, 100, 500)).toBe(0)
  })

  it('splits a view narrower than two edges down the middle, and does nothing in one of no width', () => {
    expect([10, 20, 30].map((x) => Math.sign(carryScroll(x, 0, 40)))).toEqual([-1, 0, 1])
    expect(carryScroll(5, 10, 10)).toBe(0)
  })
})
