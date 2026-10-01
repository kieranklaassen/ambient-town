import { describe, expect, it } from 'vitest'

import {
  firstTakeFrame,
  frameAt,
  passEndFrame,
  passOf,
  performedSec,
  takeLayers,
  type TakeClock,
} from './take-session'

const RATE = 48000
const LOOP = 32

/** Playing from the top of a 32 s loop since audio-clock second 10. */
const clock: TakeClock = { contextTime: 10, positionSec: 0, loop: { enabled: true, lengthSec: LOOP } }

describe('where a captured frame belongs', () => {
  it('is where the transport was a round trip before the frame arrived', () => {
    // Captured at clock 15.02 with 20 ms of round trip: played at clock 15, timeline 5.
    expect(performedSec(15.02 * RATE, RATE, clock, 0.02)).toBeCloseTo(5, 9)
    expect(frameAt(5, RATE, clock, 0.02)).toBe(Math.round(15.02 * RATE))
  })

  it('counts on from a pin in the middle of the timeline', () => {
    const pinned: TakeClock = { ...clock, contextTime: 100, positionSec: 12.5 }
    expect(performedSec(103 * RATE, RATE, pinned, 0)).toBeCloseTo(15.5, 9)
    expect(frameAt(15.5, RATE, pinned, 0)).toBe(103 * RATE)
  })

  it('drops what was played before the transport ran', () => {
    // Record started the transport: the first 20 ms captured were played before it.
    expect(firstTakeFrame(10 * RATE, RATE, clock, 0.02)).toBe(Math.round(10.02 * RATE))
    // Recording into a transport already running keeps everything.
    expect(firstTakeFrame(20 * RATE, RATE, clock, 0.02)).toBe(20 * RATE)
  })
})

describe('passes of the loop', () => {
  it('end on the frame the next one begins on', () => {
    expect(passEndFrame(0, RATE, clock, 0)).toBe((10 + LOOP) * RATE)
    expect(passEndFrame(1, RATE, clock, 0.02)).toBe(Math.round((10 + 2 * LOOP + 0.02) * RATE))
  })

  it('never end while the loop is off', () => {
    const off: TakeClock = { ...clock, loop: { enabled: false, lengthSec: LOOP } }
    expect(passEndFrame(0, RATE, off, 0)).toBe(Infinity)
    expect(passOf(1e9, RATE, off, 0)).toBe(0)
  })

  it('put a boundary frame in the pass it starts, whichever way the boundary rounds', () => {
    for (const latency of [0, 0.0200001, 0.0199999, 0.0123456]) {
      for (const pass of [1, 2, 5]) {
        const boundary = frameAt(pass * LOOP, RATE, clock, latency)
        expect(passOf(boundary, RATE, clock, latency)).toBe(pass)
        expect(passOf(boundary - 1, RATE, clock, latency)).toBe(pass - 1)
      }
    }
  })
})

describe('takeLayers', () => {
  it('makes one layer of a recording inside one pass, at the place it was played', () => {
    const from = frameAt(4, RATE, clock, 0.02)
    const to = frameAt(9.5, RATE, clock, 0.02)
    const layers = takeLayers(from, to, RATE, clock, 0.02)
    expect(layers).toHaveLength(1)
    expect(layers[0]).toMatchObject({ pass: 0, fromFrame: from, toFrame: to, wrapped: false })
    expect(layers[0].startSec).toBeCloseTo(4, 4)
    expect(layers[0].durationSec).toBeCloseTo(5.5, 4)
  })

  it('cuts a recording where the loop comes round, sample to sample', () => {
    const from = frameAt(30, RATE, clock, 0.02)
    const to = frameAt(2 * LOOP + 3, RATE, clock, 0.02)
    const layers = takeLayers(from, to, RATE, clock, 0.02)
    expect(layers.map((layer) => layer.pass)).toEqual([0, 1, 2])
    expect(layers.map((layer) => layer.wrapped)).toEqual([true, true, false])
    // No frame is lost or used twice.
    expect(layers[0].fromFrame).toBe(from)
    expect(layers[1].fromFrame).toBe(layers[0].toFrame)
    expect(layers[2].fromFrame).toBe(layers[1].toFrame)
    expect(layers[2].toFrame).toBe(to)
    expect(layers[0].startSec).toBeCloseTo(30, 4)
    expect(layers[0].durationSec).toBeCloseTo(2, 4)
    // Later layers start exactly at the top and fill the loop.
    expect(layers[1].startSec).toBe(0)
    expect(layers[1].durationSec).toBeCloseTo(LOOP, 4)
    expect(layers[2].startSec).toBe(0)
    expect(layers[2].durationSec).toBeCloseTo(3, 4)
  })

  it('stays inside the loop for every layer', () => {
    const from = frameAt(0.3333, RATE, clock, 0.0137)
    const to = frameAt(3 * LOOP + 0.77, RATE, clock, 0.0137)
    for (const layer of takeLayers(from, to, RATE, clock, 0.0137)) {
      expect(layer.startSec).toBeGreaterThanOrEqual(0)
      expect(layer.startSec + layer.durationSec).toBeLessThanOrEqual(LOOP + 1 / RATE)
      expect(layer.toFrame).toBeGreaterThan(layer.fromFrame)
    }
  })

  it('makes one layer with the loop off, ending where the timeline does', () => {
    const off: TakeClock = { ...clock, loop: { enabled: false, lengthSec: LOOP } }
    const from = frameAt(28, RATE, off, 0)
    const layers = takeLayers(from, from + 10 * RATE, RATE, off, 0)
    expect(layers).toHaveLength(1)
    expect(layers[0].startSec).toBeCloseTo(28, 4)
    expect(layers[0].durationSec).toBeCloseTo(4, 4)
  })

  it('makes nothing of an empty stretch', () => {
    expect(takeLayers(500, 500, RATE, clock, 0)).toEqual([])
    expect(takeLayers(600, 500, RATE, clock, 0)).toEqual([])
  })
})
