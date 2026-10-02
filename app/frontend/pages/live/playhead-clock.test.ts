import { describe, expect, it } from 'vitest'

import { drawPlayhead, type DrawnPlayhead } from './playhead-clock'

describe('the drawn playhead', () => {
  it('starts where the transport is', () => {
    expect(drawPlayhead(4.2, 1000, null)).toEqual({ positionSec: 4.2, atMs: 1000 })
  })

  it('moves evenly while the transport is read in uneven blocks', () => {
    // A 60 Hz frame clock over an audio clock that moves 10 ms at a time.
    let drawn: DrawnPlayhead | null = null
    const steps: number[] = []
    for (let frame = 0; frame < 240; frame += 1) {
      const nowMs = (frame * 1000) / 60
      const transportSec = 8 + Math.floor(nowMs / 10) / 100
      const next = drawPlayhead(transportSec, nowMs, drawn)
      if (drawn && frame > 60) steps.push(next.positionSec - drawn.positionSec)
      drawn = next
    }
    // Read straight, the steps are 10 ms or 20 ms. Drawn, each is within a millisecond of a frame.
    for (const step of steps) expect(Math.abs(step - 1 / 60)).toBeLessThan(0.001)
  })

  it('stays with the transport over time', () => {
    let drawn: DrawnPlayhead | null = null
    for (let frame = 0; frame <= 600; frame += 1) {
      const nowMs = (frame * 1000) / 60
      drawn = drawPlayhead(Math.floor(nowMs / 10) / 100, nowMs, drawn)
    }
    // Ten seconds on, it is within a block of the transport's own time.
    expect(Math.abs((drawn as DrawnPlayhead).positionSec - 10)).toBeLessThan(0.01)
  })

  it('never runs backwards between frames', () => {
    let drawn = drawPlayhead(1, 0, null)
    for (let frame = 1; frame < 120; frame += 1) {
      const nowMs = (frame * 1000) / 60
      // A transport that reads up to 40 ms behind the frame clock, unevenly.
      const next = drawPlayhead(1 + nowMs / 1000 - (frame % 5) * 0.01, nowMs, drawn)
      expect(next.positionSec).toBeGreaterThan(drawn.positionSec)
      drawn = next
    }
  })

  it('runs on at the speed of the tape, so a timeline pushed or pulled is drawn as evenly', () => {
    for (const rate of [1.06, 0.94]) {
      let drawn: DrawnPlayhead | null = null
      const steps: number[] = []
      for (let frame = 0; frame < 240; frame += 1) {
        const nowMs = (frame * 1000) / 60
        const transportSec = 8 + (Math.floor(nowMs / 10) / 100) * rate
        const next = drawPlayhead(transportSec, nowMs, drawn, rate)
        if (drawn && frame > 60) steps.push(next.positionSec - drawn.positionSec)
        drawn = next
      }
      for (const step of steps) expect(Math.abs(step - rate / 60)).toBeLessThan(0.001)
      // And with it, not a step behind: within a block of where the transport is.
      const end = 8 + (239 / 60) * rate
      expect(Math.abs((drawn as DrawnPlayhead).positionSec - end)).toBeLessThan(0.011)
    }
  })

  it('goes at once to a transport that has jumped: a seek, the loop coming round', () => {
    const before = { positionSec: 31.99, atMs: 5000 }
    expect(drawPlayhead(0.006, 5016, before)).toEqual({ positionSec: 0.006, atMs: 5016 })
    expect(drawPlayhead(12, 5016, before)).toEqual({ positionSec: 12, atMs: 5016 })
  })

  it('picks the transport up again after frames stopped coming, as in a hidden tab', () => {
    const before = { positionSec: 3, atMs: 1000 }
    const next = drawPlayhead(8.004, 6000, before)
    expect(next.positionSec).toBeCloseTo(8.0004, 6)
  })
})
