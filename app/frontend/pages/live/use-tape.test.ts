// @vitest-environment jsdom

import { act, renderHook } from '@testing-library/react'
import type { MouseEvent, PointerEvent } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { TAPE_MAX_DRIFT, TAPE_THROW_PX, tapeSpeedFor } from '@/audio/tape'
import type { TransportState } from './transport'
import { TAPE_FRAME_MS, TAPE_HOLD_MS, TAPE_SLOP_PX, useTape } from './use-tape'

beforeEach(() => {
  vi.useFakeTimers({
    toFake: ['setTimeout', 'clearTimeout', 'setInterval', 'clearInterval', 'performance', 'Date'],
  })
})

afterEach(() => {
  vi.useRealTimers()
})

const pointer = (clientX: number, more: Partial<PointerEvent<HTMLElement>> = {}) =>
  ({
    button: 0,
    pointerId: 1,
    clientX,
    currentTarget: { setPointerCapture: vi.fn() },
    ...more,
  }) as unknown as PointerEvent<HTMLElement>

const click = (detail = 1) => ({ detail }) as unknown as MouseEvent<HTMLElement>

function setup(initial: TransportState = 'playing') {
  const transportRef = { current: initial }
  const changeTransport = vi.fn((next: TransportState) => {
    transportRef.current = next
  })
  const state = { locked: false }
  /** Every speed the tape was set to, in order. */
  const speeds: number[] = []
  const setSpeed = vi.fn((speed: number) => {
    if (speed !== 1 && state.locked) return false
    speeds.push(speed)
    return true
  })
  const hook = renderHook(() =>
    useTape({ transportRef, changeTransport, setSpeed, locked: () => state.locked }),
  )
  const tape = () => hook.result.current.tape
  const wait = (ms: number) => act(() => void vi.advanceTimersByTime(ms))
  const down = (x = 100) => act(() => tape().onPointerDown(pointer(x)))
  const move = (x: number) => act(() => tape().onPointerMove(pointer(x)))
  const up = (x = 100) => act(() => tape().onPointerUp(pointer(x)))
  return { hook, tape, transportRef, changeTransport, setSpeed, speeds, state, wait, down, move, up }
}

describe('useTape', () => {
  it('is a button for a short press: nothing is pushed and the click goes through', () => {
    const { tape, down, up, wait, changeTransport, setSpeed } = setup('playing')
    down()
    wait(TAPE_HOLD_MS - 20)
    up()
    expect(tape().held).toBe(false)
    expect(tape().answered(click())).toBe(false)
    expect(changeTransport).not.toHaveBeenCalled()
    wait(1000)
    expect(setSpeed).not.toHaveBeenCalled()
    expect(tape().speed).toBe(1)
  })

  it('plays as it is put down: a press on a stopped timeline starts it, and its click does nothing more', () => {
    const { tape, down, up, wait, changeTransport } = setup('stopped')
    down()
    expect(changeTransport).toHaveBeenCalledExactlyOnceWith('playing')
    wait(40)
    up()
    expect(tape().answered(click())).toBe(true)
    // The next click is its own press.
    expect(tape().answered(click())).toBe(false)
  })

  it('takes a click that comes long after for a press of its own', () => {
    const { tape, down, up, wait } = setup('stopped')
    down()
    up()
    wait(1000)
    expect(tape().answered(click())).toBe(false)
  })

  it('never takes a click from the keyboard for a press', () => {
    const { tape, down, up } = setup('stopped')
    down()
    up()
    expect(tape().answered(click(0))).toBe(false)
  })

  it('becomes a hand on the tape when it is kept down', () => {
    const { tape, down, wait, setSpeed } = setup()
    down()
    expect(tape().held).toBe(false)
    wait(TAPE_HOLD_MS)
    expect(tape().held).toBe(true)
    // Held still, it pushes nothing.
    wait(500)
    expect(setSpeed).not.toHaveBeenCalled()
    expect(tape().speed).toBe(1)
  })

  it('becomes one sooner when it is moved to the side', () => {
    const { tape, down, move } = setup()
    down(100)
    move(100 + TAPE_SLOP_PX - 1)
    expect(tape().held).toBe(false)
    move(100 + TAPE_SLOP_PX)
    expect(tape().held).toBe(true)
  })

  it('pushes the tape faster to the right, gliding to where the hand has it', () => {
    const { tape, down, move, wait, speeds } = setup()
    down(100)
    wait(TAPE_HOLD_MS)
    move(100 + TAPE_THROW_PX / 2)
    const wanted = tapeSpeedFor(TAPE_THROW_PX / 2)
    wait(32)
    // On its way: faster than it was, not there yet.
    expect(speeds.at(-1)).toBeGreaterThan(1)
    expect(speeds.at(-1)).toBeLessThan(wanted)
    wait(1500)
    expect(speeds.at(-1)).toBe(wanted)
    // Each step went the same way: a reel does not hunt.
    expect(speeds).toEqual([...speeds].sort((a, b) => a - b))
    expect(tape().speed).toBeCloseTo(wanted, 3)
    expect(tape().held).toBe(true)
  })

  it('pulls it slower to the left, and no further than a hand can', () => {
    const { tape, down, move, wait, speeds } = setup()
    down(400)
    move(400 - TAPE_THROW_PX * 3)
    wait(1500)
    expect(speeds.at(-1)).toBeCloseTo(1 - TAPE_MAX_DRIFT, 12)
    expect(Math.min(...speeds)).toBeGreaterThanOrEqual(1 - TAPE_MAX_DRIFT - 1e-12)
    expect(tape().speed).toBe(0.94)
  })

  it('comes back up to speed when the hand lets go, and then rests', () => {
    const { tape, down, move, up, wait, speeds, setSpeed, changeTransport } = setup()
    down(100)
    move(160)
    wait(1000)
    up(160)
    expect(tape().held).toBe(false)
    // Its click is spent: letting go does not pause what was playing.
    expect(tape().answered(click())).toBe(true)
    expect(changeTransport).not.toHaveBeenCalled()
    // Still off speed just after: it is let go, not snapped back.
    wait(32)
    expect(speeds.at(-1)).toBeGreaterThan(1)
    expect(tape().speed).toBeGreaterThan(1)
    wait(3000)
    expect(speeds.at(-1)).toBe(1)
    expect(tape().speed).toBe(1)
    // At rest nothing more is set.
    const calls = setSpeed.mock.calls.length
    wait(2000)
    expect(setSpeed).toHaveBeenCalledTimes(calls)
  })

  it('follows the hand back and forth without letting go', () => {
    const { down, move, wait, speeds } = setup()
    down(300)
    move(360)
    wait(1000)
    move(240)
    wait(1000)
    expect(speeds.at(-1)).toBe(tapeSpeedFor(-60))
    move(300)
    wait(1000)
    expect(speeds.at(-1)).toBe(1)
  })

  it('only follows the pointer that pressed', () => {
    const { tape, down, wait, speeds } = setup()
    down(100)
    wait(TAPE_HOLD_MS)
    act(() => tape().onPointerMove(pointer(260, { pointerId: 2 })))
    act(() => tape().onPointerUp(pointer(260, { pointerId: 2 })))
    wait(500)
    expect(speeds).toEqual([])
    expect(tape().held).toBe(true)
  })

  it('leaves the other buttons of a mouse alone', () => {
    const { tape, wait, changeTransport } = setup('stopped')
    act(() => tape().onPointerDown(pointer(100, { button: 2 })))
    wait(TAPE_HOLD_MS * 2)
    expect(tape().held).toBe(false)
    expect(changeTransport).not.toHaveBeenCalled()
  })

  it('has nothing to push while the tape has to stay at its own speed', () => {
    const { tape, down, move, wait, speeds, state } = setup()
    state.locked = true
    down(100)
    move(200)
    wait(1000)
    expect(tape().held).toBe(true)
    expect(tape().locked).toBe(true)
    expect(tape().speed).toBe(1)
    expect(speeds.every((speed) => speed === 1)).toBe(true)
    // Free again under the same hand: it pushes from there.
    state.locked = false
    wait(1000)
    expect(tape().locked).toBe(false)
    expect(tape().speed).toBeGreaterThan(1)
  })

  it('goes straight back to its own speed when that starts under a hand', () => {
    const { tape, down, move, up, wait, speeds, state } = setup()
    down(100)
    move(200)
    wait(1000)
    expect(tape().speed).toBeGreaterThan(1)
    // A recording begins: the engine has put the tape back, and refuses the hand.
    state.locked = true
    expect(tape().locked).toBe(false)
    move(210)
    wait(100)
    expect(tape().speed).toBe(1)
    expect(tape().locked).toBe(true)
    expect(speeds.at(-1)).toBe(1)
    up(210)
    expect(tape().locked).toBe(false)
  })

  it('finds out under a hand that has stopped moving: a speed that had settled is put back too', () => {
    const { tape, down, move, wait, speeds, state } = setup()
    down(100)
    move(100 + TAPE_THROW_PX)
    wait(1500)
    expect(tape().speed).toBe(1.06)
    const settled = speeds.length
    wait(500)
    expect(speeds).toHaveLength(settled)
    // A recording begins, and the hand stays where it is.
    state.locked = true
    wait(TAPE_FRAME_MS)
    expect(tape().speed).toBe(1)
    expect(tape().locked).toBe(true)
    expect(speeds.at(-1)).toBe(1)
    // For as long as it lasts nothing more is asked of the tape.
    const asked = speeds.length
    wait(2000)
    expect(speeds).toHaveLength(asked)
    expect(tape().speed).toBe(1)
    // Over, with the hand still there: it pushes again.
    state.locked = false
    wait(1500)
    expect(tape().locked).toBe(false)
    expect(tape().speed).toBe(1.06)
  })

  it('lets go of a speed that was held with no pointer when the tape has to stay put', () => {
    const { hook, tape, wait, speeds, state } = setup()
    act(() => void hook.result.current.hold(0.97))
    wait(2000)
    expect(tape().speed).toBe(0.97)
    state.locked = true
    wait(TAPE_FRAME_MS)
    expect(tape().speed).toBe(1)
    // Nobody's hand is on it, so the bar has nothing to say about one.
    expect(tape().locked).toBe(false)
    expect(speeds.at(-1)).toBe(1)
    // And it does not come back by itself afterwards.
    state.locked = false
    wait(3000)
    expect(tape().speed).toBe(1)
    expect(speeds.at(-1)).toBe(1)
  })

  it('holds a speed with no pointer until it is told 1', () => {
    const { hook, tape, wait, speeds } = setup()
    let held = false
    act(() => {
      held = hook.result.current.hold(1.03)
    })
    expect(held).toBe(true)
    wait(2000)
    expect(speeds.at(-1)).toBe(1.03)
    expect(tape().speed).toBe(1.03)
    expect(tape().held).toBe(false)
    // It stays.
    wait(5000)
    expect(tape().speed).toBe(1.03)
    act(() => void hook.result.current.hold(1))
    wait(3000)
    expect(speeds.at(-1)).toBe(1)
    expect(tape().speed).toBe(1)
  })

  it('holds no more than a hand can, and nothing while the tape has to stay put', () => {
    const { hook, tape, wait, speeds, state } = setup()
    act(() => void hook.result.current.hold(2))
    wait(2000)
    expect(speeds.at(-1)).toBe(1 + TAPE_MAX_DRIFT)
    state.locked = true
    let held = true
    act(() => {
      held = hook.result.current.hold(0.97)
    })
    expect(held).toBe(false)
    // Back to its own speed is always allowed.
    act(() => {
      held = hook.result.current.hold(1)
    })
    expect(held).toBe(true)
    state.locked = false
    wait(3000)
    expect(tape().speed).toBe(1)
  })

  it('lets a person take over a speed that was held: their hand lets go to the speed of the tape', () => {
    const { hook, tape, down, move, up, wait } = setup()
    act(() => void hook.result.current.hold(0.96))
    wait(2000)
    expect(tape().speed).toBe(0.96)
    down(100)
    move(130)
    wait(1000)
    expect(tape().speed).toBeGreaterThan(1)
    up(130)
    wait(3000)
    expect(tape().speed).toBe(1)
  })

  it('puts the tape back when the page goes with a hand still on it', () => {
    const { hook, down, move, wait, speeds } = setup()
    down(100)
    move(200)
    wait(1000)
    expect(speeds.at(-1)).not.toBe(1)
    hook.unmount()
    expect(speeds.at(-1)).toBe(1)
    const calls = speeds.length
    vi.advanceTimersByTime(1000)
    expect(speeds).toHaveLength(calls)
  })
})
