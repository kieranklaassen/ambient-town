import { describe, expect, it } from 'vitest'

import {
  WINDOW_MOMENTS_MAX,
  WINDOW_MOMENT_MAX_SEC,
  WINDOW_STAND_OUT_DEFAULT_DB,
  WindowListener,
  clampStandOut,
  joinMoments,
} from './window-listen'

const RATE = 48000
const CHUNK = 1024

/** A room: steady noise at `level`, with whatever `add` puts on top of it. */
function room(sec: number, level: number, add?: (out: Float32Array) => void, seed = 5): Float32Array {
  const out = new Float32Array(Math.round(sec * RATE))
  let state = seed
  for (let index = 0; index < out.length; index += 1) {
    state = (state * 16807) % 2147483647
    out[index] = level * (state / 1073741823.5 - 1)
  }
  add?.(out)
  return out
}

/** A call: a tone for `sec` from `atSec`. */
const call = (out: Float32Array, atSec: number, sec: number, level = 0.3) => {
  for (let index = 0; index < Math.round(sec * RATE); index += 1) out[Math.round(atSec * RATE) + index]! += level * Math.sin((2 * Math.PI * 880 * index) / RATE)
}

function listen(listener: WindowListener, ...channels: Float32Array[]): void {
  for (let from = 0; from < channels[0]!.length; from += CHUNK) listener.push(channels.map((channel) => channel.subarray(from, from + CHUNK)))
}

describe('WindowListener', () => {
  it('keeps nothing of a steady room, however long', () => {
    const listener = new WindowListener(RATE)
    listen(listener, room(30, 0.01))
    expect(listener.moments).toEqual([])
    expect(listener.hearing).toBe(false)
    expect(listener.heardSec).toBeCloseTo(30, 1)
    expect(listener.steadyDb).toBeGreaterThan(-50)
    expect(listener.steadyDb).toBeLessThan(-40)
  })

  it('keeps what stood out, from just before it to just after, with when and by how much', () => {
    const listener = new WindowListener(RATE)
    listen(listener, room(12, 0.01, (out) => call(out, 5, 0.6)))
    expect(listener.moments).toHaveLength(1)
    const [moment] = listener.moments
    // It begins a little before the call and ends a little after it.
    expect(moment!.fromFrame / RATE).toBeGreaterThan(4.6)
    expect(moment!.fromFrame / RATE).toBeLessThan(5)
    expect(moment!.durationSec).toBeGreaterThan(0.8)
    expect(moment!.durationSec).toBeLessThan(1.4)
    expect(moment!.byDb).toBeGreaterThan(20)
    expect(moment!.audio.channels[0]!.length).toBe(Math.round(moment!.durationSec * RATE))
    // The call is in it.
    const at = Math.round((5.3 - moment!.fromFrame / RATE) * RATE)
    let peak = 0
    for (let index = at - 2000; index < at + 2000; index += 1) peak = Math.max(peak, Math.abs(moment!.audio.channels[0]![index]!))
    expect(peak).toBeGreaterThan(0.25)
    expect(listener.takeChanged()).toBe(true)
    expect(listener.takeChanged()).toBe(false)
  })

  it('keeps each of several, and joins two that come close together', () => {
    const listener = new WindowListener(RATE)
    listen(listener, room(30, 0.01, (out) => {
      call(out, 4, 0.3)
      call(out, 4.6, 0.3)
      call(out, 12, 0.5)
      call(out, 20, 0.2)
    }))
    expect(listener.moments.map((moment) => Math.round(moment.fromFrame / RATE))).toEqual([4, 12, 20])
    expect(listener.moments[0]!.durationSec).toBeGreaterThan(1.2)
  })

  it('lets a sound that stays become the room, and cuts a moment at its longest', () => {
    const listener = new WindowListener(RATE)
    const loud = room(60, 0.01)
    for (let index = 10 * RATE; index < loud.length; index += 1) loud[index]! *= 12
    listen(listener, loud)
    // The room grew louder at ten seconds and stayed: it stood out at first, then it was the room.
    expect(listener.moments.length).toBeGreaterThan(0)
    expect(listener.moments.length).toBeLessThan(6)
    expect(listener.moments.every((moment) => moment.durationSec <= WINDOW_MOMENT_MAX_SEC + 0.001)).toBe(true)
    expect(listener.moments.every((moment) => moment.fromFrame / RATE < 45)).toBe(true)
    expect(listener.hearing).toBe(false)
  })

  it('keeps no moment while it is settling on the room, and none in silence', () => {
    const start = new WindowListener(RATE)
    listen(start, room(4, 0.2))
    expect(start.moments).toEqual([])
    const silent = new WindowListener(RATE)
    listen(silent, new Float32Array(10 * RATE))
    expect(silent.moments).toEqual([])
  })

  it('finds less with Stand out higher', () => {
    const quiet = (listener: WindowListener) => {
      listen(listener, room(10, 0.01, (out) => call(out, 5, 0.5, 0.05)))
      return listener.moments.length
    }
    expect(quiet(new WindowListener(RATE, 8))).toBe(1)
    expect(quiet(new WindowListener(RATE, 24))).toBe(0)
    expect(clampStandOut(3)).toBe(6)
    expect(clampStandOut(99)).toBe(30)
    expect(clampStandOut('x')).toBe(WINDOW_STAND_OUT_DEFAULT_DB)
  })

  it('never holds more than it may: past the cap the one that stood out least goes', () => {
    const listener = new WindowListener(RATE)
    const count = WINDOW_MOMENTS_MAX + 6
    const sound = room(count * 2 + 4, 0.01, (out) => {
      // Louder as they go, but for the last, which is the faintest of all.
      for (let index = 0; index < count; index += 1) call(out, 3 + index * 2, 0.2, index === count - 1 ? 0.06 : 0.1 + index * 0.01)
    })
    listen(listener, sound)
    expect(listener.moments).toHaveLength(WINDOW_MOMENTS_MAX)
    expect(listener.heldSec).toBeLessThanOrEqual(WINDOW_MOMENTS_MAX * WINDOW_MOMENT_MAX_SEC)
    // The faintest are the ones that went: the last, and the earliest.
    expect(listener.moments.some((moment) => Math.round(moment.fromFrame / RATE) === 3)).toBe(false)
    expect(listener.moments.at(-1)!.fromFrame / RATE).toBeLessThan(3 + (count - 1) * 2 - 1)
  })

  it('drops one, clears all, and keeps a moment that was still being made when it ended', () => {
    const listener = new WindowListener(RATE)
    listen(listener, room(8, 0.01, (out) => call(out, 3, 0.4)), room(8, 0.01, (out) => call(out, 3, 0.4), 9))
    expect(listener.moments[0]!.audio.channels).toHaveLength(2)
    const id = listener.moments[0]!.id
    expect(listener.drop(999)).toBe(false)
    expect(listener.drop(id)).toBe(true)
    expect(listener.moments).toEqual([])
    listen(listener, room(3, 0.01, (out) => call(out, 2.4, 0.6)), room(3, 0.01))
    expect(listener.hearing).toBe(true)
    listener.end()
    expect(listener.moments).toHaveLength(1)
    listener.clear()
    expect(listener.moments).toEqual([])
  })
})

describe('joinMoments', () => {
  it('lays the moments one after another with a gap between, and is null for none', () => {
    const moment = (id: number, frames: number, value: number) => ({ id, fromFrame: 0, durationSec: frames / RATE, byDb: 12, audio: { sampleRate: RATE, channels: [new Float32Array(frames).fill(value)] } })
    expect(joinMoments([])).toBeNull()
    const joined = joinMoments([moment(1, 1000, 0.5), moment(2, 500, 0.25)], 0.01)!
    expect(joined.channels[0]!.length).toBe(1000 + 480 + 500)
    expect(joined.channels[0]![999]).toBe(0.5)
    expect(joined.channels[0]![1200]).toBe(0)
    expect(joined.channels[0]![1480]).toBe(0.25)
  })
})
