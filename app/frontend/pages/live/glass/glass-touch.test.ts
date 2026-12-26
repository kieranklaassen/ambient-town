import { describe, expect, it, vi } from 'vitest'

import type { FingerEvent, GlassPointer } from '@kieranklaassen/live-mix'

import { DEFAULT_SCALE_LOCK } from '@/audio/play-tools'

import { glassSheet } from './glass-layout'
import { GlassTouch, feels } from './glass-touch'

const SIZE = { width: 1000, height: 400 }

function glass({ byMoving = false, settle = false } = {}) {
  const sheet = glassSheet(SIZE, { layout: 'semitones', octave: 0, rows: 2 }, { scale: DEFAULT_SCALE_LOCK, locked: false, kit: false })
  const onFelt = vi.fn()
  return { sheet, onFelt, touch: new GlassTouch({ keys: sheet.keys, ...SIZE, settle, byMoving: () => byMoving, onFelt }) }
}
const at = (id: number, x: number, y: number, timeMs = 0, more: Partial<GlassPointer> = {}): GlassPointer => ({ id, x, y, timeMs, kind: 'touch', width: 1, height: 1, ...more })
const last = (events: readonly FingerEvent[], axis: string) => {
  const found = events.filter((event) => event.type === 'move' && event.axis === axis)
  return found.length === 0 ? null : (found[found.length - 1] as { value: number }).value
}

describe('fingers on the glass', () => {
  it('strike the key they land on, each its own', () => {
    const { touch, sheet } = glass()
    const wide = SIZE.width / sheet.columns
    const [one] = touch.down(at(1, wide * 0.5, 390))
    const [two] = touch.down(at(2, wide * 4.5, 390))
    expect(one).toMatchObject({ type: 'down', note: sheet.all[0].note })
    expect(two).toMatchObject({ type: 'down', note: sheet.all[4].note })
    expect(touch.held).toHaveLength(2)
  })

  it('bend their own note as far as they go, and no other', () => {
    const { touch, sheet } = glass()
    const wide = SIZE.width / sheet.columns
    touch.down(at(1, wide * 0.5, 390))
    const down = touch.down(at(2, wide * 4.5, 390))[0]
    const moved = touch.move(at(2, wide * 6.5, 390, 60))
    expect(last(moved, 'bend')).toBeCloseTo(2, 1)
    expect(new Set(moved.map((event) => event.finger))).toEqual(new Set([down.finger]))
  })

  it('press by moving up where the screen feels nothing: more the further up, less on the way back, none below', () => {
    const { touch } = glass({ byMoving: true })
    touch.down(at(1, 100, 300))
    expect(last(touch.move(at(1, 100, 297, 10)), 'press')).toBeNull()
    const half = last(touch.move(at(1, 100, 230, 20)), 'press')!
    expect(half).toBeGreaterThan(0.3)
    expect(half).toBeLessThan(0.7)
    expect(touch.held[0].press).toBe(half)
    expect(last(touch.move(at(1, 100, 120, 30)), 'press')).toBe(1)
    expect(last(touch.move(at(1, 100, 330, 40)), 'press')).toBe(0)
  })

  it('slide as they go up, with the press', () => {
    const { touch } = glass({ byMoving: true })
    touch.down(at(1, 100, 300))
    const moved = touch.move(at(1, 100, 240, 20))
    expect(last(moved, 'slide')!).toBeGreaterThan(0.5)
    expect(last(moved, 'press')!).toBeGreaterThan(0)
  })

  it('press by how they lie where the screen says so, and it is told once', () => {
    const { touch, onFelt } = glass()
    touch.down(at(1, 100, 300, 0, { width: 20, height: 20 }))
    touch.move(at(1, 100, 300, 70, { width: 20, height: 20 }))
    touch.move(at(1, 100, 300, 90, { width: 34, height: 34 }))
    expect(last(touch.tick(140), 'press')!).toBeGreaterThan(0.3)
    touch.down(at(2, 300, 300, 30, { width: 20, height: 20 }))
    expect(onFelt).toHaveBeenCalledOnce()
  })

  it('leave a pen its own pressure, whatever is chosen for fingers', () => {
    const { touch } = glass({ byMoving: true })
    touch.down(at(1, 100, 300, 0, { kind: 'pen', pressure: 0.2 }))
    const moved = touch.move(at(1, 100, 300, 20, { kind: 'pen', pressure: 0.9 }))
    expect(last(moved, 'press')!).toBeGreaterThan(0.5)
  })

  it('are all let go of at once', () => {
    const { touch } = glass()
    for (let id = 0; id < 10; id += 1) touch.down(at(id, 50 + id * 90, 300))
    expect(touch.size).toBe(10)
    expect(touch.release().filter(({ type }) => type === 'up')).toHaveLength(10)
    expect(touch.size).toBe(0)
  })

  it('are felt by a size over one or a pressure that is not the one every screen gives', () => {
    expect(feels(at(1, 0, 0))).toBe(false)
    expect(feels(at(1, 0, 0, 0, { pressure: 0.5 }))).toBe(false)
    expect(feels(at(1, 0, 0, 0, { pressure: 0.31 }))).toBe(true)
    expect(feels(at(1, 0, 0, 0, { width: 18 }))).toBe(true)
    expect(feels(at(1, 0, 0, 0, { kind: 'mouse', pressure: 0.31 }))).toBe(false)
  })
})
