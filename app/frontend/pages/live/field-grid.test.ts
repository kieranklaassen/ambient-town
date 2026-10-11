import { describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import { GRID_STEPS, defaultGrid, type FieldGrid } from '@/audio/tempo'

import { CLICK_STORAGE_KEY, GRID_STORAGE_KEY, gridFrom, readStoredClick, readStoredGrid, storeClick, storeGrid } from './field-grid'

function memoryStorage(initial: Record<string, string> = {}) {
  const data = new Map(Object.entries(initial))
  const storage: StorageLike = {
    getItem: (key) => data.get(key) ?? null,
    setItem: (key, value) => void data.set(key, value),
    removeItem: (key) => void data.delete(key),
  }
  return { storage, data }
}

/** Storage as a browser with site data blocked presents it: every call throws. */
const blockedStorage: StorageLike = {
  getItem: () => {
    throw new Error('SecurityError')
  },
  setItem: () => {
    throw new Error('QuotaExceededError')
  },
  removeItem: () => {
    throw new Error('SecurityError')
  },
}

const DEFAULT: FieldGrid = { step: '1/4', triplet: false, snap: true }

describe('a grid out of what was kept', () => {
  it('is the grid a piece starts with when nothing was kept', () => {
    expect(defaultGrid()).toEqual(DEFAULT)
    expect(gridFrom(undefined)).toEqual(DEFAULT)
    expect(gridFrom(null)).toEqual(DEFAULT)
    expect(gridFrom({})).toEqual(DEFAULT)
  })

  it('is the grid a piece starts with when what was kept is no grid at all', () => {
    expect(gridFrom('1/16')).toEqual(DEFAULT)
    expect(gridFrom(16)).toEqual(DEFAULT)
    expect(gridFrom(true)).toEqual(DEFAULT)
    expect(gridFrom(['1/16', true, false])).toEqual(DEFAULT)
  })

  it('takes every step a grid can have', () => {
    for (const step of GRID_STEPS) expect(gridFrom({ step }).step).toBe(step)
  })

  it('takes what is kept whole', () => {
    expect(gridFrom({ step: '1/16', triplet: true, snap: false })).toEqual({ step: '1/16', triplet: true, snap: false })
    expect(gridFrom({ step: '2 bars', triplet: false, snap: true })).toEqual({ step: '2 bars', triplet: false, snap: true })
  })

  it('keeps its own step for one a grid cannot have, and what else was kept', () => {
    expect(gridFrom({ step: '1/3', triplet: true, snap: false })).toEqual({ step: '1/4', triplet: true, snap: false })
    expect(gridFrom({ step: '1/64' }).step).toBe('1/4')
    expect(gridFrom({ step: '3 bars' }).step).toBe('1/4')
    expect(gridFrom({ step: '1/8T' }).step).toBe('1/4')
    expect(gridFrom({ step: 16 }).step).toBe('1/4')
    expect(gridFrom({ step: null }).step).toBe('1/4')
  })

  it('keeps its own triplets and snap for ones of the wrong type', () => {
    expect(gridFrom({ step: '1/8', triplet: 'yes', snap: 0 })).toEqual({ step: '1/8', triplet: false, snap: true })
    expect(gridFrom({ step: '1/8', triplet: 1, snap: 'off' })).toEqual({ step: '1/8', triplet: false, snap: true })
    expect(gridFrom({ step: '1/8', triplet: null, snap: null })).toEqual({ step: '1/8', triplet: false, snap: true })
  })

  it('leaves behind whatever else was kept beside it', () => {
    expect(gridFrom({ step: '1/8', triplet: true, snap: false, zoom: 4 })).toEqual({ step: '1/8', triplet: true, snap: false })
  })
})

describe('the grid, kept for the next visit', () => {
  it('starts as the grid a piece starts with: nowhere to keep it, or nothing kept there', () => {
    expect(readStoredGrid(null)).toEqual(DEFAULT)
    expect(readStoredGrid(memoryStorage().storage)).toEqual(DEFAULT)
    expect(readStoredGrid(memoryStorage({ [GRID_STORAGE_KEY]: '' }).storage)).toEqual(DEFAULT)
  })

  it('reads back what was stored', () => {
    const { storage, data } = memoryStorage()
    storeGrid(storage, { step: '1/8', triplet: true, snap: false })
    expect(data.get(GRID_STORAGE_KEY)).toBe('{"step":"1/8","triplet":true,"snap":false}')
    expect(readStoredGrid(storage)).toEqual({ step: '1/8', triplet: true, snap: false })
    // The next one stored takes its place.
    storeGrid(storage, { step: '4 bars', triplet: false, snap: true })
    expect(readStoredGrid(storage)).toEqual({ step: '4 bars', triplet: false, snap: true })
    expect(data.size).toBe(1)
  })

  it('reads back every step, with triplets and without, snap on and off', () => {
    const { storage } = memoryStorage()
    for (const step of GRID_STEPS) {
      for (const triplet of [false, true]) {
        for (const snap of [false, true]) {
          storeGrid(storage, { step, triplet, snap })
          expect(readStoredGrid(storage)).toEqual({ step, triplet, snap })
        }
      }
    }
  })

  it('falls back on anything it does not recognise', () => {
    const kept = (text: string) => readStoredGrid(memoryStorage({ [GRID_STORAGE_KEY]: text }).storage)
    expect(kept('not json {')).toEqual(DEFAULT)
    expect(kept('null')).toEqual(DEFAULT)
    expect(kept('"1/16"')).toEqual(DEFAULT)
    expect(kept('[1, 2, 3]')).toEqual(DEFAULT)
    expect(kept('{"step":"1/5","triplet":"no","snap":7}')).toEqual(DEFAULT)
    // What it does recognise of a grid that is wrong in places, it keeps.
    expect(kept('{"step":"1/5","triplet":true}')).toEqual({ step: '1/4', triplet: true, snap: true })
    expect(kept('{"step":"1/32","snap":"no"}')).toEqual({ step: '1/32', triplet: false, snap: true })
  })

  it('does nothing with nowhere to keep it', () => {
    expect(() => storeGrid(null, { step: '1/8', triplet: false, snap: true })).not.toThrow()
  })

  it('carries on when storage is blocked', () => {
    expect(readStoredGrid(blockedStorage)).toEqual(DEFAULT)
    expect(() => storeGrid(blockedStorage, { step: '1/8', triplet: true, snap: false })).not.toThrow()
  })
})

describe('the click, kept for the next visit', () => {
  it('is off until it is switched on, and is kept either way', () => {
    const { storage, data } = memoryStorage()
    expect(readStoredClick(storage)).toBe(false)
    storeClick(storage, true)
    expect(data.get(CLICK_STORAGE_KEY)).toBe('on')
    expect(readStoredClick(storage)).toBe(true)
    storeClick(storage, false)
    expect(data.get(CLICK_STORAGE_KEY)).toBe('off')
    expect(readStoredClick(storage)).toBe(false)
  })

  it('is off for anything else that was kept', () => {
    expect(readStoredClick(memoryStorage({ [CLICK_STORAGE_KEY]: 'true' }).storage)).toBe(false)
    expect(readStoredClick(memoryStorage({ [CLICK_STORAGE_KEY]: '' }).storage)).toBe(false)
  })

  it('carries on with nowhere to keep it, or with storage blocked', () => {
    expect(readStoredClick(null)).toBe(false)
    expect(() => storeClick(null, true)).not.toThrow()
    expect(readStoredClick(blockedStorage)).toBe(false)
    expect(() => storeClick(blockedStorage, true)).not.toThrow()
  })
})
