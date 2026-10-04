import { describe, expect, it } from 'vitest'

import { PAINT_TOOLS } from './paint-tools'
import {
  PALM_AFTER_PEN_MS,
  PEN_FULL_PRESSURE,
  PEN_LEVEL_POINTS,
  PEN_LIGHTEST_LEVEL,
  PENCIL_STORAGE_KEY,
  PenWatch,
  SCRATCH_WINDOW_MS,
  createPressureTrace,
  followScratch,
  isEraserEnd,
  pointerKind,
  pointerTool,
  pressureLevel,
  pressureLevels,
  pressureVaries,
  readStoredPencil,
  scratchedSpan,
  startScratch,
  storePencil,
  tracePressure,
  watchPens,
} from './pen-input'

function storage(initial: Record<string, string> = {}) {
  const kept = new Map(Object.entries(initial))
  return {
    getItem: (key: string) => kept.get(key) ?? null,
    setItem: (key: string, value: string) => void kept.set(key, value),
    removeItem: (key: string) => void kept.delete(key),
  }
}

describe('what a pointer is', () => {
  it('is a pen or a touch when it says so, and a mouse otherwise', () => {
    expect(pointerKind({ pointerType: 'pen' })).toBe('pen')
    expect(pointerKind({ pointerType: 'touch' })).toBe('touch')
    expect(pointerKind({ pointerType: 'mouse' })).toBe('mouse')
    expect(pointerKind({ pointerType: '' })).toBe('mouse')
    expect(pointerKind({})).toBe('mouse')
  })

  it('knows the eraser end of a pen by its button, down or held', () => {
    expect(isEraserEnd({ pointerType: 'pen', button: 5, buttons: 32 })).toBe(true)
    // A move with the eraser held names no button of its own.
    expect(isEraserEnd({ pointerType: 'pen', button: -1, buttons: 32 })).toBe(true)
    expect(isEraserEnd({ pointerType: 'pen', button: 0, buttons: 1 })).toBe(false)
    // The barrel button is not the eraser, and a mouse with many buttons has none.
    expect(isEraserEnd({ pointerType: 'pen', button: 2, buttons: 2 })).toBe(false)
    expect(isEraserEnd({ pointerType: 'mouse', button: 5, buttons: 32 })).toBe(false)
  })
})

describe('the tool a pointer works with', () => {
  it('is the tool that is picked for everything while the pencil is off', () => {
    for (const { tool } of PAINT_TOOLS) {
      for (const kind of ['mouse', 'touch', 'pen'] as const) {
        expect(pointerTool(tool, kind, { pencil: false })).toBe(tool)
      }
    }
  })

  it('has the pen paint under Select and Paint, and keep Erase and Automate', () => {
    expect(pointerTool('select', 'pen', { pencil: true })).toBe('paint')
    expect(pointerTool('paint', 'pen', { pencil: true })).toBe('paint')
    expect(pointerTool('erase', 'pen', { pencil: true })).toBe('erase')
    expect(pointerTool('automate', 'pen', { pencil: true })).toBe('automate')
  })

  it('has a finger select whatever is picked, and leaves a mouse its tool', () => {
    for (const { tool } of PAINT_TOOLS) {
      expect(pointerTool(tool, 'touch', { pencil: true })).toBe('select')
      expect(pointerTool(tool, 'mouse', { pencil: true })).toBe(tool)
    }
  })

  it('erases with an eraser end, pencil or no pencil', () => {
    for (const { tool } of PAINT_TOOLS) {
      expect(pointerTool(tool, 'pen', { pencil: true, eraser: true })).toBe('erase')
      expect(pointerTool(tool, 'pen', { pencil: false, eraser: true })).toBe('erase')
    }
  })
})

describe('the pencil switch', () => {
  it('is on where the screen takes fingers until the person says otherwise', () => {
    expect(readStoredPencil(storage(), true)).toBe(true)
    expect(readStoredPencil(storage(), false)).toBe(false)
    expect(readStoredPencil(null, true)).toBe(true)
    expect(readStoredPencil(storage({ [PENCIL_STORAGE_KEY]: 'off' }), true)).toBe(false)
    expect(readStoredPencil(storage({ [PENCIL_STORAGE_KEY]: 'on' }), false)).toBe(true)
    expect(readStoredPencil(storage({ [PENCIL_STORAGE_KEY]: 'maybe' }), true)).toBe(true)
  })

  it('is kept, and a store that throws is no trouble', () => {
    const kept = storage()
    storePencil(kept, false)
    expect(readStoredPencil(kept, true)).toBe(false)
    storePencil(kept, true)
    expect(readStoredPencil(kept, false)).toBe(true)
    const broken = {
      getItem: () => {
        throw new Error('blocked')
      },
      setItem: () => {
        throw new Error('full')
      },
      removeItem: () => {},
    }
    expect(() => storePencil(broken, true)).not.toThrow()
    expect(readStoredPencil(broken, true)).toBe(true)
  })
})

describe('the pen watch', () => {
  it('has seen a pen once one touches or hovers, and tells whoever listens once', () => {
    const watch = new PenWatch()
    let told = 0
    watch.subscribe(() => (told += 1))
    watch.note({ type: 'pointerdown', pointerType: 'touch', pointerId: 1 }, 0)
    watch.note({ type: 'pointermove', pointerType: 'mouse', pointerId: 2 }, 0)
    expect(watch.seen).toBe(false)
    // A pen hovering over the screen is a pen all the same.
    watch.note({ type: 'pointermove', pointerType: 'pen', pointerId: 3 }, 10)
    expect(watch.seen).toBe(true)
    expect(watch.isDown).toBe(false)
    watch.note({ type: 'pointerdown', pointerType: 'pen', pointerId: 3 }, 20)
    expect(told).toBe(1)
  })

  it('counts the pen as at work while it is down and for a moment after', () => {
    const watch = new PenWatch()
    expect(watch.atWork(0)).toBe(false)
    watch.note({ type: 'pointerdown', pointerType: 'pen', pointerId: 3 }, 1000)
    expect(watch.isDown).toBe(true)
    expect(watch.atWork(60_000)).toBe(true)
    watch.note({ type: 'pointerup', pointerType: 'pen', pointerId: 3 }, 2000)
    expect(watch.isDown).toBe(false)
    expect(watch.atWork(2000 + PALM_AFTER_PEN_MS - 1)).toBe(true)
    expect(watch.atWork(2000 + PALM_AFTER_PEN_MS)).toBe(false)
    // Hovering over the screen is not work: the other hand is free meanwhile.
    watch.note({ type: 'pointermove', pointerType: 'pen', pointerId: 3 }, 5000)
    expect(watch.atWork(5100)).toBe(false)
    // Moving on the screen is.
    watch.note({ type: 'pointerdown', pointerType: 'pen', pointerId: 3 }, 5200)
    watch.note({ type: 'pointermove', pointerType: 'pen', pointerId: 3 }, 5900)
    watch.note({ type: 'pointerup', pointerType: 'pen', pointerId: 3 }, 5900)
    expect(watch.atWork(5900 + PALM_AFTER_PEN_MS - 1)).toBe(true)
    // A pen the system took back is off the screen too.
    watch.note({ type: 'pointerdown', pointerType: 'pen', pointerId: 3 }, 6000)
    watch.note({ type: 'pointercancel', pointerType: 'pen', pointerId: 3 }, 6001)
    expect(watch.isDown).toBe(false)
  })

  it('counts each time the pen comes down, once', () => {
    const watch = new PenWatch()
    watch.note({ type: 'pointerdown', pointerType: 'pen', pointerId: 3 }, 0)
    // Heard twice, by the page and by the field: still one press.
    watch.note({ type: 'pointerdown', pointerType: 'pen', pointerId: 3 }, 0)
    expect(watch.presses).toBe(1)
    watch.note({ type: 'pointerup', pointerType: 'pen', pointerId: 3 }, 5)
    watch.note({ type: 'pointerdown', pointerType: 'pen', pointerId: 3 }, 9)
    expect(watch.presses).toBe(2)
    watch.reset()
    expect(watch.seen).toBe(false)
    expect(watch.presses).toBe(0)
  })

  it('is listened for by nobody once every watcher has stopped, in whichever order they stop', () => {
    const on = new Set<unknown>()
    const target = {
      addEventListener: (_type: string, listener: unknown) => void on.add(listener),
      removeEventListener: (_type: string, listener: unknown) => void on.delete(listener),
    } as unknown as Window
    const first = watchPens(target)
    const second = watchPens(target)
    expect(on.size).toBe(1)
    // The one that started first stops first.
    first()
    expect(on.size).toBe(1)
    second()
    expect(on.size).toBe(0)
  })
})

describe('pressure as level', () => {
  it('draws light as quiet and full pressure as the full level, rising all the way', () => {
    expect(pressureLevel(0)).toBe(PEN_LIGHTEST_LEVEL)
    expect(pressureLevel(PEN_FULL_PRESSURE)).toBe(1)
    expect(pressureLevel(1)).toBe(1)
    let last = 0
    for (let pressure = 0; pressure <= 1; pressure += 0.05) {
      const level = pressureLevel(pressure)
      expect(level).toBeGreaterThanOrEqual(last)
      expect(level).toBeLessThanOrEqual(1)
      last = level
    }
    // Half of full pressure is already most of the way: the first of it does the most.
    expect(pressureLevel(PEN_FULL_PRESSURE / 2)).toBeGreaterThan((1 + PEN_LIGHTEST_LEVEL) / 2)
  })

  it('leaves a stroke flat when the pen pressed the same throughout', () => {
    const trace = createPressureTrace(0.1)
    // A pen that reports no pressure says 0.5 for as long as it is down.
    for (let sec = 0; sec <= 4; sec += 0.1) tracePressure(trace, sec, 0.5)
    expect(pressureVaries(trace)).toBe(false)
    expect(pressureLevels(trace, 0, 4)).toEqual([])
    // A wobble too small to mean anything is the same.
    tracePressure(trace, 2, 0.53)
    expect(pressureLevels(trace, 0, 4)).toEqual([])
  })

  it('draws a swell in as few points as say it', () => {
    const trace = createPressureTrace(0.1)
    // Pressed harder and harder to the middle, then let up again.
    for (let step = 0; step <= 40; step += 1) {
      const sec = step * 0.1
      tracePressure(trace, sec, 0.05 + 0.4 * (1 - Math.abs(sec - 2) / 2))
    }
    const levels = pressureLevels(trace, 0, 4)
    expect(levels.length).toBeGreaterThanOrEqual(3)
    expect(levels.length).toBeLessThanOrEqual(PEN_LEVEL_POINTS)
    expect(levels[0][0]).toBe(0)
    expect(levels[levels.length - 1][0]).toBe(1)
    // In order along the stroke, and loudest in the middle.
    for (let index = 1; index < levels.length; index += 1) {
      expect(levels[index][0]).toBeGreaterThan(levels[index - 1][0])
    }
    const loudest = levels.reduce((best, point) => (point[1] > best[1] ? point : best))
    expect(loudest[0]).toBeCloseTo(0.5, 1)
    expect(loudest[1]).toBeGreaterThan(levels[0][1] + 0.2)
  })

  it('keeps only what lies on the stroke, and the last pressure where the pen went back', () => {
    const trace = createPressureTrace(0.5)
    tracePressure(trace, 0, 0.1)
    tracePressure(trace, 1, 0.1)
    tracePressure(trace, 2, 0.5)
    tracePressure(trace, 9, 0.5)
    // Back over the start, harder this time.
    tracePressure(trace, 0, 0.5)
    const levels = pressureLevels(trace, 0, 2)
    expect(levels).toEqual([
      [0, 1],
      [0.5, pressureLevel(0.1)],
      [1, 1],
    ])
  })

  it('never keeps more points than a stroke may have, however the pen shook', () => {
    const trace = createPressureTrace(0.01)
    for (let step = 0; step <= 800; step += 1) {
      tracePressure(trace, step * 0.01, step % 2 === 0 ? 0.05 : 0.5)
    }
    const levels = pressureLevels(trace, 0, 8)
    expect(levels.length).toBeGreaterThan(1)
    expect(levels.length).toBeLessThanOrEqual(PEN_LEVEL_POINTS)
  })
})

describe('scratching out', () => {
  /** Runs a pen through places, one every `everyMs`, and says after which of them it became a scratch. */
  function run(xs: readonly number[], everyMs: number): number {
    const scratch = startScratch(xs[0], xs[0] / 25, 100)
    for (let index = 1; index < xs.length; index += 1) {
      if (followScratch(scratch, xs[index], xs[index] / 25, 100, index * everyMs)) return index
    }
    return -1
  }

  it('is not a stroke painted one way, however far or fast', () => {
    expect(run([100, 120, 160, 220, 300, 420, 600], 16)).toBe(-1)
    expect(run([600, 420, 300, 220, 160, 120, 100], 16)).toBe(-1)
  })

  it('is not a stroke taken back a little, once or twice', () => {
    expect(run([100, 200, 300, 280, 270], 16)).toBe(-1)
    expect(run([100, 200, 300, 270, 320, 340], 16)).toBe(-1)
  })

  it('is not a pen that shakes on the spot', () => {
    expect(run([100, 106, 97, 107, 96, 106, 97, 107, 96, 106], 16)).toBe(-1)
  })

  it('is a pen gone back and forth three times within half a second', () => {
    //                  →    ←         →         ← (the third turn)
    expect(run([100, 140, 125, 100, 115, 140, 128], 40)).toBe(6)
  })

  it('is not the same back and forth done slowly, as one who is choosing a length', () => {
    expect(run([100, 140, 125, 100, 115, 140, 128], SCRATCH_WINDOW_MS)).toBe(-1)
    // Three turns in a little over half a second is still someone choosing.
    expect(run([100, 300, 260, 280, 250], 300)).toBe(-1)
  })

  it('takes the rows it covered and the time it covered, out to the grid on both sides', () => {
    const scratch = startScratch(100, 4.2, 65)
    followScratch(scratch, 160, 6.6, 95, 10)
    followScratch(scratch, 90, 3.8, 130, 20)
    // Rows 20 px tall: 65 px is row 3, 130 px is row 6.
    expect(scratchedSpan(scratch, 20, 24, 0.5, 32)).toEqual({ fromSec: 3.5, toSec: 7, row: 3, rows: 4 })
    // Off the grid it takes just what it rubbed.
    expect(scratchedSpan(scratch, 20, 24, 0, 32)).toEqual({ fromSec: 3.8, toSec: 6.6, row: 3, rows: 4 })
  })

  it('stays inside the field', () => {
    const scratch = startScratch(0, 0.1, -5)
    followScratch(scratch, 900, 31.9, 9999, 10)
    expect(scratchedSpan(scratch, 20, 24, 0.5, 32)).toEqual({ fromSec: 0, toSec: 32, row: 0, rows: 24 })
  })
})
