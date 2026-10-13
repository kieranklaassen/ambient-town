// Loop Selection in the arrangement: the loop brace put around a part of the
// piece (`loopAround`), taken off again (`loopWhole`), and read (`brace`).
// What the brace does to a time and to the piece the engine plays is in
// `audio/loop-brace.test.ts` and `played-piece.test.ts`.

import { afterEach, describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import { BRACE_META, BRACE_SHORTEST_SEC, playedLoop, setPlayedLoop } from '@/audio/loop-brace'
import { DEFAULT_BARS, DEFAULT_BPM, DEFAULT_SIGNATURE, LOOP_LENGTH_SEC, setFieldBars, setFieldTempo, setFieldTime } from '@/audio/tempo'

import { Arrangement } from './arrangement'
import { readStoredArrangement, storeArrangement } from './arrangement-storage'
import { createSampleRegion, type SampleRegion } from './timeline-model'

afterEach(() => {
  setPlayedLoop(null)
  // The field's tempo and length are the module's own: the next test starts from a new piece's.
  setFieldTime('time', DEFAULT_SIGNATURE)
  setFieldBars(DEFAULT_BARS)
  setFieldTempo(DEFAULT_BPM)
})

/** A stroke of a 10 s sound, 4 s long, unless told otherwise. */
function stroke(id: string, startSec: number, overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec, sourceDurationSec: 10 }),
    id,
    durationSec: 4,
    ...overrides,
  }
}

/** Rain before, across and inside the stretch from 8 to 12 s, and Bell well after it. */
function piece(options: { bracePlays?: boolean } = {}): Arrangement {
  const arrangement = new Arrangement(undefined, options)
  arrangement.commit(
    [stroke('a', 2), stroke('b', 6), stroke('c', 9, { durationSec: 1, offsetSec: 1.5 }), stroke('d', 20, { sampleId: 8, name: 'Bell', url: '/bell.wav' })],
    'Paint',
  )
  return arrangement
}

/** What a stroke is on the field: which it is, where it starts, how long it is and where it enters its sound. */
function field(arrangement: Arrangement) {
  return arrangement.strokes.map((each) => [each.id, each.sampleId, each.startSec, each.durationSec, each.offsetSec ?? 0, each.row])
}

function memoryStorage() {
  const items = new Map<string, string>()
  const storage: StorageLike = {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
  }
  return storage
}

const BRACE = { startSec: 8, endSec: 12 }

describe('loopAround', () => {
  it('has no brace on a new piece: its loop is the whole of it', () => {
    const arrangement = new Arrangement()
    expect(arrangement.brace).toBeNull()
    expect(arrangement.snapshot.brace).toBeNull()
    expect(arrangement.snapshot.loopEnabled).toBe(true)
    expect(arrangement.score.meta?.[BRACE_META]).toBeUndefined()
  })

  it('puts the brace around a stretch and switches the loop on, as one undo step', () => {
    const arrangement = piece()
    arrangement.setLoopEnabled(false)
    const steps = arrangement.undoSteps.length

    expect(arrangement.loopAround(8, 12)).toEqual(BRACE)
    expect(arrangement.brace).toEqual(BRACE)
    expect(arrangement.snapshot).toMatchObject({ brace: BRACE, loopEnabled: true, canUndo: true, canRedo: false })
    expect(arrangement.undoSteps).toHaveLength(steps + 1)

    // One undo takes both back: no brace, and the loop off as it was.
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.brace).toBeNull()
    expect(arrangement.snapshot.loopEnabled).toBe(false)
    expect(arrangement.undoSteps).toHaveLength(steps)
    expect(arrangement.score.meta?.[BRACE_META] ?? null).toBeNull()

    // And one redo brings both back.
    expect(arrangement.redoLabel).toBe('Loop selection')
    expect(arrangement.redo()).toBe(true)
    expect(arrangement.brace).toEqual(BRACE)
    expect(arrangement.snapshot.loopEnabled).toBe(true)
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
  })

  it('names the step for what it did', () => {
    const arrangement = piece()
    expect(arrangement.undoLabel).toBe('Paint')
    arrangement.loopAround(8, 12)
    expect(arrangement.snapshot.canUndo).toBe(true)
    expect(arrangement.undoLabel).toBe('Loop selection')
    // With the loop off as well, it is the same step by the same name.
    arrangement.setLoopEnabled(false)
    arrangement.loopAround(16, 20)
    expect(arrangement.undoLabel).toBe('Loop selection')
    // Around the whole piece the brace comes off, and the step says that.
    arrangement.loopAround(0, LOOP_LENGTH_SEC)
    expect(arrangement.undoLabel).toBe('Loop the whole piece')
  })

  it('moves a brace that is there to another stretch, and undo puts it back where it was', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    expect(arrangement.loopAround(20, 24)).toEqual({ startSec: 20, endSec: 24 })
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.brace).toEqual(BRACE)
    expect(arrangement.snapshot.loopEnabled).toBe(true)
  })

  it('is no step where the loop is on around that stretch already', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    const steps = arrangement.undoSteps.length
    expect(arrangement.loopAround(8, 12)).toEqual(BRACE)
    // Whichever end is named first, and float dust or none.
    arrangement.loopAround(12 - 1e-9, 8 + 1e-9)
    expect(arrangement.brace).toEqual(BRACE)
    expect(arrangement.undoSteps).toHaveLength(steps)
    // Nor is the whole piece one, on a piece that loops whole.
    arrangement.loopWhole()
    const whole = arrangement.undoSteps.length
    expect(arrangement.loopAround(0, LOOP_LENGTH_SEC)).toBeNull()
    expect(arrangement.undoSteps).toHaveLength(whole)
  })

  it('only switches the loop on where the brace is around the stretch and the loop is off', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    arrangement.setLoopEnabled(false)
    const steps = arrangement.undoSteps.length
    expect(arrangement.loopAround(8, 12)).toEqual(BRACE)
    expect(arrangement.snapshot.loopEnabled).toBe(true)
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    // The step is the switch alone: taken back, the brace is where it was.
    arrangement.undo()
    expect(arrangement.snapshot.loopEnabled).toBe(false)
    expect(arrangement.brace).toEqual(BRACE)
  })

  it('holds the stretch inside the piece, and makes it the shortest loop at the least', () => {
    const arrangement = piece()
    expect(arrangement.loopAround(28, 40)).toEqual({ startSec: 28, endSec: LOOP_LENGTH_SEC })
    expect(arrangement.loopAround(-4, 6)).toEqual({ startSec: 0, endSec: 6 })
    expect(arrangement.loopAround(8, 8.01)).toEqual({ startSec: 8, endSec: 8 + BRACE_SHORTEST_SEC })
    expect(arrangement.brace).toEqual({ startSec: 8, endSec: 8 + BRACE_SHORTEST_SEC })
  })

  it('changes nothing for a stretch that is none: a time that is no number, or one wholly outside the piece', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    const steps = arrangement.undoSteps.length
    for (const [from, to] of [[40, 50], [Number.NaN, 4], [4, Infinity], [LOOP_LENGTH_SEC, LOOP_LENGTH_SEC], [-6, -2], [-3, 0]]) {
      expect(arrangement.loopAround(from, to), `${from} to ${to}`).toEqual(BRACE)
    }
    expect(arrangement.brace).toEqual(BRACE)
    expect(arrangement.undoSteps).toHaveLength(steps)
    // And the brace it hands back is the piece's own, not the stretch asked for.
    expect(arrangement.loopAround(12 - 1e-9, 8 + 1e-9)).toEqual(BRACE)
  })

  it('takes the brace off for a stretch that comes to the whole piece, and returns null', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    const steps = arrangement.undoSteps.length
    expect(arrangement.loopAround(0, LOOP_LENGTH_SEC)).toBeNull()
    expect(arrangement.brace).toBeNull()
    expect(arrangement.snapshot.loopEnabled).toBe(true)
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    // Past both ends is the whole piece too.
    arrangement.undo()
    expect(arrangement.brace).toEqual(BRACE)
    expect(arrangement.loopAround(-1, LOOP_LENGTH_SEC + 5)).toBeNull()
    expect(arrangement.brace).toBeNull()
  })

  it('switches the loop on for the whole piece too, where it was off', () => {
    const arrangement = piece()
    arrangement.setLoopEnabled(false)
    const steps = arrangement.undoSteps.length
    expect(arrangement.loopAround(0, LOOP_LENGTH_SEC)).toBeNull()
    expect(arrangement.snapshot.loopEnabled).toBe(true)
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    arrangement.undo()
    expect(arrangement.snapshot.loopEnabled).toBe(false)
  })

  it('leaves every stroke as it was: nothing is taken off the field, cut or moved', () => {
    const arrangement = piece()
    const before = field(arrangement)
    expect(before.map(([id]) => id)).toEqual(['a', 'b', 'c', 'd'])
    const strokes = arrangement.strokes

    arrangement.loopAround(8, 12)
    expect(field(arrangement)).toEqual(before)
    // The very same strokes: the page has nothing to draw again.
    expect(arrangement.strokes).toBe(strokes)

    arrangement.loopAround(20, 21)
    expect(field(arrangement)).toEqual(before)
    arrangement.loopWhole()
    expect(field(arrangement)).toEqual(before)
    arrangement.undo()
    arrangement.undo()
    arrangement.undo()
    expect(arrangement.brace).toBeNull()
    expect(field(arrangement)).toEqual(before)
  })

  it('tells whoever listens, and hands the page the same brace until it changes', () => {
    const arrangement = piece()
    let told = 0
    const stop = arrangement.onChange(() => {
      told += 1
    })
    arrangement.loopAround(8, 12)
    expect(told).toBeGreaterThan(0)
    const { brace } = arrangement.snapshot
    // Another edit leaves the brace the object it was.
    arrangement.commit([...arrangement.strokes, stroke('e', 14)], 'Paint')
    expect(arrangement.snapshot.brace).toBe(brace)
    arrangement.loopAround(8, 14)
    expect(arrangement.snapshot.brace).not.toBe(brace)
    expect(arrangement.snapshot.brace).toEqual({ startSec: 8, endSec: 14 })
    stop()
  })
})

describe('loopWhole', () => {
  it('is false on a piece that loops whole, and makes no undo step', () => {
    const arrangement = piece()
    const steps = arrangement.undoSteps.length
    const score = arrangement.score
    expect(arrangement.loopWhole()).toBe(false)
    expect(arrangement.undoSteps).toHaveLength(steps)
    expect(arrangement.undoLabel).toBe('Paint')
    // Nothing at all was written.
    expect(arrangement.score).toBe(score)

    const fresh = new Arrangement()
    expect(fresh.loopWhole()).toBe(false)
    expect(fresh.snapshot.canUndo).toBe(false)
  })

  it('takes the brace off as one undo step, and undo puts it back', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    const steps = arrangement.undoSteps.length
    expect(arrangement.loopWhole()).toBe(true)
    expect(arrangement.brace).toBeNull()
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(arrangement.undoLabel).toBe('Loop the whole piece')
    // Done again there is nothing to take off.
    expect(arrangement.loopWhole()).toBe(false)
    expect(arrangement.undoSteps).toHaveLength(steps + 1)

    arrangement.undo()
    expect(arrangement.brace).toEqual(BRACE)
    expect(arrangement.undoLabel).toBe('Loop selection')
  })

  it('leaves the loop\'s switch as it is', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    arrangement.setLoopEnabled(false)
    expect(arrangement.loopWhole()).toBe(true)
    expect(arrangement.brace).toBeNull()
    expect(arrangement.snapshot.loopEnabled).toBe(false)
  })
})

describe('the brace, kept with the piece', () => {
  it('stays where it is with the loop switched off, and is there when it is on again', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    arrangement.setLoopEnabled(false)
    expect(arrangement.brace).toEqual(BRACE)
    expect(arrangement.snapshot).toMatchObject({ brace: BRACE, loopEnabled: false })
    expect(arrangement.score.meta?.[BRACE_META]).toEqual({ from: 16, to: 24 })
    arrangement.setLoopEnabled(true)
    expect(arrangement.brace).toEqual(BRACE)
  })

  it('is kept in beats: a tempo change leaves it on the same beats, at other seconds', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    // Beats 16 to 24 at 120.
    expect(arrangement.score.meta?.[BRACE_META]).toEqual({ from: 16, to: 24 })

    arrangement.setTempo(60)
    expect(arrangement.score.meta?.[BRACE_META]).toEqual({ from: 16, to: 24 })
    expect(arrangement.brace).toEqual({ startSec: 16, endSec: 24 })
    arrangement.setTempo(240)
    expect(arrangement.brace).toEqual({ startSec: 4, endSec: 6 })
    expect(arrangement.score.meta?.[BRACE_META]).toEqual({ from: 16, to: 24 })

    // A tempo taken back is the brace's seconds taken back with it.
    arrangement.undo()
    arrangement.undo()
    expect(arrangement.bpm).toBe(120)
    expect(arrangement.brace).toEqual(BRACE)
  })

  it('stays on a place between two beats through a tempo change', () => {
    const arrangement = piece()
    expect(arrangement.loopAround(8.1, 12.35)).toEqual({ startSec: 8.1, endSec: 12.35 })
    arrangement.setTempo(90)
    const brace = arrangement.brace!
    expect(brace.startSec).toBeCloseTo((8.1 * 120) / 90, 9)
    expect(brace.endSec).toBeCloseTo((12.35 * 120) / 90, 9)
    arrangement.setTempo(120)
    expect(arrangement.brace!.startSec).toBeCloseTo(8.1, 9)
    expect(arrangement.brace!.endSec).toBeCloseTo(12.35, 9)
  })

  it('is set in the seconds of the tempo the piece is at', () => {
    const arrangement = piece()
    arrangement.setTempo(60)
    expect(arrangement.loopAround(16, 24)).toEqual({ startSec: 16, endSec: 24 })
    expect(arrangement.score.meta?.[BRACE_META]).toEqual({ from: 16, to: 24 })
    // The whole piece is 64 s here: 0 to 32 is half of it, and a brace.
    expect(arrangement.loopAround(0, 32)).toEqual({ startSec: 0, endSec: 32 })
    expect(arrangement.loopAround(0, 64)).toBeNull()
  })

  it('goes through a save and back: the piece that opens has the brace, the loop\'s switch and every stroke', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    const storage = memoryStorage()
    expect(storeArrangement(storage, arrangement.serialize())).toBe(true)
    const opened = new Arrangement(readStoredArrangement(storage) ?? undefined)
    expect(opened.brace).toEqual(BRACE)
    expect(opened.snapshot.loopEnabled).toBe(true)
    expect(opened.score.meta?.[BRACE_META]).toEqual({ from: 16, to: 24 })
    // The save is the piece, whole: not the part the brace is around.
    expect(field(opened)).toEqual(field(arrangement))
    expect(opened.score.transport.loop.lengthSec).toBe(LOOP_LENGTH_SEC)
    // Opening it is no edit.
    expect(opened.snapshot.canUndo).toBe(false)

    // With the loop off the brace is saved all the same, and waits.
    arrangement.setLoopEnabled(false)
    expect(storeArrangement(storage, arrangement.serialize())).toBe(true)
    const waiting = new Arrangement(readStoredArrangement(storage) ?? undefined)
    expect(waiting.brace).toEqual(BRACE)
    expect(waiting.snapshot.loopEnabled).toBe(false)

    // And none is saved once the loop is the whole piece again.
    arrangement.loopWhole()
    expect(storeArrangement(storage, arrangement.serialize())).toBe(true)
    expect(new Arrangement(readStoredArrangement(storage) ?? undefined).brace).toBeNull()
  })

  it('goes through a save at another tempo on its beats', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    arrangement.setTempo(60)
    const storage = memoryStorage()
    storeArrangement(storage, arrangement.serialize())
    const opened = new Arrangement(readStoredArrangement(storage) ?? undefined)
    expect(opened.bpm).toBe(60)
    expect(opened.brace).toEqual({ startSec: 16, endSec: 24 })
  })

  it('comes with a piece put in place of this one, and goes with one that has none', () => {
    const arrangement = piece()
    arrangement.loopAround(8, 12)
    const braced = arrangement.score
    const other = new Arrangement()
    other.replace(braced)
    expect(other.brace).toEqual(BRACE)
    other.replace()
    expect(other.brace).toBeNull()
  })

  it('is read as far as a piece made shorter goes, as none where the piece ends before it, and whole again in a piece made longer', () => {
    const arrangement = piece()
    arrangement.loopAround(20, 28)
    expect(arrangement.score.meta?.[BRACE_META]).toEqual({ from: 40, to: 56 })

    // Twelve bars are 24 s: the brace is cut at the new end.
    arrangement.setBars(12)
    expect(arrangement.brace).toEqual({ startSec: 20, endSec: 24 })
    // Ten bars end where the brace starts, and eight before it: there is nothing of it left to come round on.
    arrangement.setBars(10)
    expect(arrangement.brace).toBeNull()
    arrangement.setBars(8)
    expect(arrangement.brace).toBeNull()
    // The entry is kept all the while, so a longer piece has its brace again.
    expect(arrangement.score.meta?.[BRACE_META]).toEqual({ from: 40, to: 56 })
    arrangement.setBars(16)
    expect(arrangement.brace).toEqual({ startSec: 20, endSec: 28 })
    arrangement.setBars(32)
    expect(arrangement.brace).toEqual({ startSec: 20, endSec: 28 })
  })

  it('is the whole piece, and so none, where a shorter piece ends inside a brace that starts at 0', () => {
    const arrangement = piece()
    arrangement.loopAround(0, 20)
    arrangement.setBars(8)
    expect(arrangement.brace).toBeNull()
    arrangement.setBars(16)
    expect(arrangement.brace).toEqual({ startSec: 0, endSec: 20 })
  })
})

describe('the loop that plays', () => {
  it('stays the whole piece for an arrangement whose brace does not play', () => {
    const arrangement = piece()
    expect(arrangement.bracePlays).toBe(false)
    arrangement.loopAround(8, 12)
    expect(arrangement.brace).toEqual(BRACE)
    expect(playedLoop()).toBeNull()
    arrangement.setLoopEnabled(false)
    arrangement.setLoopEnabled(true)
    arrangement.undo()
    arrangement.redo()
    expect(playedLoop()).toBeNull()
  })

  it('is the brace of an arrangement whose brace plays, while its loop is on', () => {
    const arrangement = piece({ bracePlays: true })
    expect(playedLoop()).toBeNull()
    arrangement.loopAround(8, 12)
    expect(playedLoop()).toEqual(BRACE)
    // Off, the timeline plays through from end to end.
    arrangement.setLoopEnabled(false)
    expect(playedLoop()).toBeNull()
    arrangement.setLoopEnabled(true)
    expect(playedLoop()).toEqual(BRACE)
    // In the seconds of the tempo.
    arrangement.setTempo(60)
    expect(playedLoop()).toEqual({ startSec: 16, endSec: 24 })
    arrangement.undo()
    arrangement.loopWhole()
    expect(playedLoop()).toBeNull()
    // An undo that brings a brace back brings the loop that plays back with it.
    arrangement.undo()
    expect(playedLoop()).toEqual(BRACE)
  })

  it('is said by a piece as it opens, and taken back by one that plays whole', () => {
    const arrangement = piece({ bracePlays: true })
    arrangement.loopAround(8, 12)
    const braced = arrangement.score
    setPlayedLoop(null)
    // A page that opens a piece saved with a brace plays under it at once.
    const opened = new Arrangement(braced, { bracePlays: true })
    expect(opened.brace).toEqual(BRACE)
    expect(playedLoop()).toEqual(BRACE)
    // An arrangement made after it that is heard whole says so, as it says its tempo and its length: nothing of
    // the last one's brace is left.
    const whole = new Arrangement(braced)
    expect(whole.brace).toEqual(BRACE)
    expect(playedLoop()).toBeNull()
  })
})
