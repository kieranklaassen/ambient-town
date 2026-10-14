// @vitest-environment jsdom
//
// The start of a piece in the arrangement and at the door: another start and
// a plain one as undo steps, a redraw that is none, and what the page opens
// on (a new piece on a start of its own, the kept one once it is somebody's).

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { parseScore, serializeScore, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import {
  KEY_META,
  MASTER_LIMITER,
  MASTER_REVERB,
  MASTER_REVERB_DEVICE,
  PLATE_DEFAULTS,
  REVERB_META,
} from '@/audio/arrangement-score'
import { reverbOf } from '@/audio/live-controls'
import { seedOf } from '@/audio/passes'
import {
  PLATE_SPACE,
  START_TOOLS,
  drawStart,
  isUntouchedStart,
  spaceParams,
  startDeviceOf,
  startOf,
  startSpace,
  startedScore,
  type PieceStart,
} from '@/audio/piece-start'
import { DEFAULT_SCALE_LOCK } from '@/audio/play-tools'
import { PLAIN_START, START_STORAGE_KEY, plainStartAsked, setStartChance, startChance } from '@/audio/start-chance'

import { Arrangement } from './arrangement'
import { ARRANGEMENT_BACKUP_KEY, ARRANGEMENT_STORAGE_KEY, storeArrangement } from './arrangement-storage'
import { SESSION_LINK_KEY, readSessionLink } from './saved-sessions'
import { createSampleRegion } from './timeline-model'
import { openingScore, useArrangement } from './use-arrangement'

afterEach(() => {
  cleanup()
  setStartChance(null)
  globalThis.localStorage.clear()
  delete (globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop
})

/** Numbers from 0 up to 1 that repeat for one seed. */
function chance(seed: number): () => number {
  let state = seed >>> 0
  return () => {
    state = (state + 0x6d2b79f5) >>> 0
    let t = state
    t = Math.imul(t ^ (t >>> 15), t | 1)
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61)
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296
  }
}

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  const storage: StorageLike = {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
  }
  return { storage, items }
}

const rain = () =>
  createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 4, sourceDurationSec: 6, id: 'a' })

const HALL: PieceStart = { space: 'hall', size: 0.8, key: { root: 4, scale: 'minor' }, seed: 4821 }

const masterIds = (arrangement: Arrangement) => arrangement.score.master.inserts.map((device) => device.deviceId)
const toolIds = START_TOOLS.map((tool) => tool.deviceId)

describe('the start in the arrangement', () => {
  it('says the start a piece was made on, and none for a plain piece', () => {
    expect(new Arrangement().snapshot.start).toBeNull()
    const arrangement = new Arrangement(startedScore(HALL))
    expect(arrangement.snapshot.start).toEqual(HALL)
    expect(arrangement.snapshot.canUndo).toBe(false)
    expect(masterIds(arrangement)).toEqual([startSpace('hall').deviceId, ...toolIds, MASTER_LIMITER])
  })

  it('draws another start as one undo step: another space, key and seed, and undo brings the last back', () => {
    const arrangement = new Arrangement(startedScore(HALL))
    const before = arrangement.serialize()
    const drawn = arrangement.anotherStart({ random: chance(3) })
    expect(drawn.space).not.toBe('hall')
    expect(arrangement.snapshot.start).toEqual(drawn)
    expect(seedOf(arrangement.score)).toBe(drawn.seed)
    expect(arrangement.score.meta?.[KEY_META]).toEqual(drawn.key)
    // Still exactly a start: the old reverb is gone and nothing was left behind.
    expect(isUntouchedStart(arrangement.score)).toBe(true)

    arrangement.undo()
    expect(arrangement.serialize()).toBe(before)
    expect(arrangement.snapshot.canUndo).toBe(false)
    arrangement.redo()
    expect(arrangement.snapshot.start).toEqual(drawn)
  })

  it('never draws the space the piece is in, however often it is asked', () => {
    const arrangement = new Arrangement(startedScore(HALL))
    const random = chance(11)
    let last = 'hall'
    for (let round = 0; round < 40; round += 1) {
      const { space } = arrangement.anotherStart({ random })
      expect(space).not.toBe(last)
      last = space
      // Exactly the piece a new one on this start would be: nothing of the starts before it is left.
      expect(isUntouchedStart(arrangement.score)).toBe(true)
    }
    // One reverb of the start's at most, whatever came before it.
    const reverbs = masterIds(arrangement).filter((id) => !toolIds.includes(id) && id !== MASTER_LIMITER)
    expect(reverbs.length).toBeLessThanOrEqual(1)
  })

  it('changes only the space once there are strokes: the key and the seed are the piece’s by then', () => {
    const arrangement = new Arrangement(startedScore(HALL))
    arrangement.commit([rain()], 'Paint')
    const drawn = arrangement.anotherStart({ random: chance(5) })
    expect(drawn.space).not.toBe('hall')
    expect(drawn.key).toEqual(HALL.key)
    expect(drawn.seed).toBe(HALL.seed)
    expect(seedOf(arrangement.score)).toBe(HALL.seed)
    expect(arrangement.score.meta?.[KEY_META]).toEqual(HALL.key)
    expect(arrangement.strokes.map((stroke) => stroke.id)).toEqual(['a'])

    // Asked for all of it, the key and the seed are drawn again too.
    const all = arrangement.anotherStart({ random: chance(6), all: true })
    expect(seedOf(arrangement.score)).toBe(all.seed)
    expect(all.seed).not.toBe(HALL.seed)
  })

  it('lands on the space and the size it is asked for', () => {
    const arrangement = new Arrangement(startedScore(HALL))
    const drawn = arrangement.anotherStart({ random: chance(2), space: 'shimmer', size: 0.25 })
    expect(drawn.space).toBe('shimmer')
    expect(drawn.size).toBe(0.25)
    expect(startDeviceOf(arrangement.score)?.deviceId).toBe(startSpace('shimmer').deviceId)
    expect(arrangement.anotherStart({ random: chance(2), size: 7 }).size).toBe(1)
  })

  it('gives a plain piece a start when asked, and that is one undo step too', () => {
    const arrangement = new Arrangement()
    const drawn = arrangement.anotherStart({ random: chance(9) })
    expect(arrangement.snapshot.start).toEqual(drawn)
    arrangement.undo()
    expect(arrangement.snapshot.start).toBeNull()
    expect(masterIds(arrangement)).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
  })

  it('goes back to a plain start in one undo step, keeping the key and the seed', () => {
    const arrangement = new Arrangement(startedScore(HALL))
    const before = arrangement.serialize()
    arrangement.plainStart()
    expect(arrangement.snapshot.start).toBeNull()
    expect(startOf(arrangement.score)).toBeNull()
    // The plate is back, first on the master, in the place of the start's reverb.
    expect(masterIds(arrangement)).toEqual([MASTER_REVERB_DEVICE, ...toolIds, MASTER_LIMITER])
    expect(arrangement.score.master.inserts.map((device) => device.bypass)).toEqual([false, true, true, false])
    expect(reverbOf(arrangement.score).mix).toBeGreaterThan(0)
    expect(seedOf(arrangement.score)).toBe(HALL.seed)
    expect(arrangement.score.meta?.[KEY_META]).toEqual(HALL.key)

    // Nothing more to do: no second step.
    const plain = arrangement.serialize()
    arrangement.plainStart()
    expect(arrangement.serialize()).toBe(plain)
    arrangement.undo()
    expect(arrangement.serialize()).toBe(before)
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('has no step to take on a piece that never had a start', () => {
    const arrangement = new Arrangement()
    arrangement.plainStart()
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('redraws a piece nobody has touched without an undo step', () => {
    const arrangement = new Arrangement(startedScore(HALL))
    const changes: number[] = []
    arrangement.onChange(() => changes.push(1))
    const plate: PieceStart = { ...HALL, space: PLATE_SPACE, size: 0.3 }
    arrangement.redrawStart(plate)
    expect(arrangement.snapshot.start).toEqual(plate)
    expect(arrangement.snapshot.canUndo).toBe(false)
    expect(changes.length).toBeGreaterThan(0)
    expect(isUntouchedStart(arrangement.score)).toBe(true)
    expect(masterIds(arrangement)).toEqual([MASTER_REVERB_DEVICE, ...toolIds, MASTER_LIMITER])
  })
})

describe('what the page opens on', () => {
  it('is a new piece on a start of its own when the browser kept none, another one each time', () => {
    setStartChance(chance(21))
    const spaces = new Set<string>()
    const seeds = new Set<number>()
    for (let visit = 0; visit < 12; visit += 1) {
      const { score, drawn } = openingScore(memoryStorage().storage)
      expect(drawn).toBe(true)
      const start = startOf(score)
      expect(start).not.toBeNull()
      spaces.add(start?.space ?? '')
      seeds.add(start?.seed ?? 0)
    }
    expect(spaces.size).toBeGreaterThan(3)
    expect(seeds.size).toBeGreaterThan(8)
  })

  it('draws again over a kept piece that is still exactly its start: nobody’s work yet', () => {
    setStartChance(chance(22))
    const { storage } = memoryStorage()
    expect(storeArrangement(storage, new Arrangement(startedScore(HALL)).serialize())).toBe(true)
    const { score, drawn } = openingScore(storage)
    expect(drawn).toBe(true)
    expect(startOf(score)).not.toEqual(HALL)
  })

  it('keeps a piece somebody has touched, with its start', () => {
    setStartChance(chance(23))
    const { storage } = memoryStorage()
    const touched = new Arrangement(startedScore(HALL))
    touched.commit([rain()], 'Paint')
    storeArrangement(storage, touched.serialize())
    const { score, drawn } = openingScore(storage)
    expect(drawn).toBe(false)
    expect(startOf(score)).toEqual(HALL)
    expect(new Arrangement(score).strokes.map((stroke) => stroke.id)).toEqual(['a'])

    // A change of a setting alone makes it somebody's too.
    const turned = new Arrangement(startedScore(HALL))
    turned.setSeed(77)
    storeArrangement(storage, turned.serialize())
    expect(openingScore(storage).drawn).toBe(false)
  })

  /**
   * A start as a build from before the master's plate was an effect kept it
   * in the browser: no plate on the master, and in `meta.reverb` the Plate's
   * knobs for a start on the Plate, or for any other space the plate at its
   * defaults and all the way down.
   */
  function keptBefore(start: PieceStart): Score {
    const score = parseScore(serializeScore(startedScore(start)))
    score.master.inserts = score.master.inserts.filter((device) => device.id !== MASTER_REVERB)
    const space = startSpace(start.space)
    const knobs =
      space && space.deviceId === null
        ? { ...PLATE_DEFAULTS, ...spaceParams(space, start.size) }
        : { ...PLATE_DEFAULTS, mix: 0 }
    score.meta = { ...score.meta, [REVERB_META]: knobs }
    return score
  }

  it('draws again over an untouched start a build kept before the master’s plate was an effect, on the Plate too', () => {
    setStartChance(chance(29))
    for (const start of [HALL, { ...HALL, space: PLATE_SPACE, size: 0.3 }]) {
      const { storage } = memoryStorage()
      expect(storeArrangement(storage, serializeScore(keptBefore(start)))).toBe(true)
      const { score, drawn } = openingScore(storage)
      expect(drawn, start.space).toBe(true)
      expect(startOf(score), start.space).not.toEqual(start)
    }
  })

  it('keeps a start whose plate was turned in that build, and opens on it with the plate on the chain as it stood', () => {
    setStartChance(chance(30))
    const { storage } = memoryStorage()
    // The Reverb panel's Mix turned up beside the Hall: a setting, and somebody's.
    const turned = keptBefore(HALL)
    turned.meta = { ...turned.meta, [REVERB_META]: { ...PLATE_DEFAULTS, mix: 0.5 } }
    storeArrangement(storage, serializeScore(turned))
    const { score, drawn } = openingScore(storage)
    expect(drawn).toBe(false)
    expect(startOf(score)).toEqual(HALL)

    const arrangement = new Arrangement(score)
    expect(masterIds(arrangement)).toEqual([MASTER_REVERB_DEVICE, 'hall-reverb', ...toolIds, MASTER_LIMITER])
    expect(reverbOf(arrangement.score)).toEqual({ ...PLATE_DEFAULTS, mix: 0.5 })
    expect(arrangement.snapshot.start).toEqual(HALL)
    // Taking it in is nothing to undo, and it is no piece to draw over: a redraw is refused.
    expect(arrangement.snapshot.canUndo).toBe(false)
    expect(arrangement.redrawStart({ ...HALL, space: 'cavern' })).toBe(false)
  })

  it('keeps a piece that belongs to a saved session, untouched or not', () => {
    setStartChance(chance(24))
    const { storage } = memoryStorage({ [SESSION_LINK_KEY]: JSON.stringify({ id: 4, name: 'Dusk', edited: false }) })
    storeArrangement(storage, new Arrangement(startedScore(HALL)).serialize())
    const { score, drawn } = openingScore(storage)
    expect(drawn).toBe(false)
    expect(startOf(score)).toEqual(HALL)
  })

  it('lets go of the saved session when the piece that belonged to it cannot be read back', () => {
    setStartChance(chance(28))
    const link = JSON.stringify({ id: 4, file: '/music/Dusk.ambient', name: 'Dusk', edited: false })
    // Written by a build this one cannot read: a new piece opens in its place.
    const damaged = memoryStorage({ [SESSION_LINK_KEY]: link, [ARRANGEMENT_STORAGE_KEY]: '{"version":99,"score":{}}' })
    expect(openingScore(damaged.storage).drawn).toBe(true)
    // The new piece is no saved session's: Save must not write it over “Dusk”.
    expect(readSessionLink(damaged.storage)).toBeNull()
    expect(damaged.items.get(ARRANGEMENT_BACKUP_KEY)).toBe('{"version":99,"score":{}}')

    // No piece kept at all, and a link left behind.
    const gone = memoryStorage({ [SESSION_LINK_KEY]: link })
    expect(openingScore(gone.storage).drawn).toBe(true)
    expect(readSessionLink(gone.storage)).toBeNull()
  })

  it('keeps a plain piece as it is: it has no start to be untouched', () => {
    setStartChance(chance(25))
    const { storage } = memoryStorage()
    storeArrangement(storage, new Arrangement().serialize())
    const { score, drawn } = openingScore(storage)
    expect(drawn).toBe(false)
    expect(startOf(score)).toBeNull()
  })

  it('is the plain piece where chance was taken away', () => {
    const { score, drawn } = openingScore(memoryStorage().storage)
    expect(drawn).toBe(true)
    expect(startOf(score)).toBeNull()
    expect(score.master.inserts.map((device) => device.deviceId)).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    expect(seedOf(score)).toBe(1)
    expect(score.meta?.[KEY_META] ?? DEFAULT_SCALE_LOCK).toEqual(DEFAULT_SCALE_LOCK)
  })

  it('reaches the page through the hook, and is drawn again on each visit until somebody paints on it', () => {
    setStartChance(chance(26))
    const { storage, items } = memoryStorage()
    const first = renderHook(() => useArrangement(storage))
    const opened = first.result.current.start
    expect(opened).not.toBeNull()
    expect(first.result.current.drawnAtOpen).toBe(true)
    expect(first.result.current.canUndo).toBe(false)
    // Nothing of anyone's yet: there is nothing to keep.
    act(() => first.result.current.saveNow())
    expect(items.has(ARRANGEMENT_STORAGE_KEY)).toBe(false)
    first.unmount()

    const second = renderHook(() => useArrangement(storage))
    expect(second.result.current.drawnAtOpen).toBe(true)
    expect(second.result.current.start).not.toEqual(opened)
    // Another start is a change like any other and is saved; still nobody's
    // work, so the next visit draws over it.
    act(() => void second.result.current.arrangement.anotherStart({ random: chance(27) }))
    act(() => second.result.current.saveNow())
    expect(items.has(ARRANGEMENT_STORAGE_KEY)).toBe(true)
    expect(openingScore(storage).drawn).toBe(true)
    // Painted on, it is the piece that comes back.
    act(() => second.result.current.arrangement.commit([rain()], 'Paint'))
    act(() => second.result.current.saveNow())
    const kept = second.result.current.start
    second.unmount()

    const third = renderHook(() => useArrangement(storage))
    expect(third.result.current.drawnAtOpen).toBe(false)
    expect(third.result.current.start).toEqual(kept)
    expect(third.result.current.strokes.map((stroke) => stroke.id)).toEqual(['a'])
  })
})

describe('where chance is taken away', () => {
  it('draws from what it was handed, and from nothing under the test runner', () => {
    expect(startChance()).toBeNull()
    const random = chance(1)
    setStartChance(random)
    expect(startChance()).toBe(random)
    expect(plainStartAsked()).toBe(false)
  })

  it('is the plain piece for a page that asks for it in the browser’s storage', () => {
    setStartChance(chance(1))
    globalThis.localStorage.setItem(START_STORAGE_KEY, PLAIN_START)
    expect(plainStartAsked()).toBe(true)
    expect(startChance()).toBeNull()
    expect(startOf(openingScore(memoryStorage().storage).score)).toBeNull()
    globalThis.localStorage.setItem(START_STORAGE_KEY, 'something else')
    expect(startChance()).not.toBeNull()
  })

  it('is the plain piece in a desktop app launched to start plain', () => {
    setStartChance(chance(1))
    const surroundings = globalThis as { ambientLiveDesktop?: { start?: unknown } }
    surroundings.ambientLiveDesktop = { start: null }
    expect(startChance()).not.toBeNull()
    surroundings.ambientLiveDesktop = { start: PLAIN_START }
    expect(plainStartAsked()).toBe(true)
    expect(startChance()).toBeNull()
  })

  it('never draws a start the same as one drawn from other numbers', () => {
    // The check the tests above lean on: two seeds of the stand-in give two starts.
    expect(drawStart(chance(1))).not.toEqual(drawStart(chance(2)))
  })
})
