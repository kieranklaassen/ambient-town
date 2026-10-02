import { describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  DEFAULT_FOLLOW,
  DEFAULT_ZOOM,
  FOLLOW_STORAGE_KEY,
  ZOOM_MAX,
  ZOOM_MIN,
  ZOOM_STORAGE_KEY,
  clampZoom,
  followScroll,
  readStoredFollow,
  readStoredZoom,
  rulerStepSec,
  scrollForAnchor,
  stepZoom,
  storeFollow,
  storeZoom,
  wheelZoom,
  zoomAnchor,
  zoomLabel,
} from './timeline-view'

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

describe('zoom', () => {
  it('runs from the whole loop to a sixteenth of it', () => {
    expect([ZOOM_MIN, ZOOM_MAX, DEFAULT_ZOOM]).toEqual([1, 16, 1])
    expect(clampZoom(0.2)).toBe(1)
    expect(clampZoom(40)).toBe(16)
    expect(clampZoom(Number.NaN)).toBe(1)
    expect(clampZoom(2.71828)).toBe(2.718)
  })

  it('takes a zoom a hair past the whole loop as the whole loop', () => {
    expect(clampZoom(1.01)).toBe(1)
    expect(clampZoom(1.05)).toBe(1.05)
  })

  it('steps by doublings, onto the next one from in between', () => {
    expect(stepZoom(1, 1)).toBe(2)
    expect(stepZoom(2, 1)).toBe(4)
    expect(stepZoom(8, -1)).toBe(4)
    expect(stepZoom(3, 1)).toBe(4)
    expect(stepZoom(3, -1)).toBe(2)
    expect(stepZoom(16, 1)).toBe(16)
    expect(stepZoom(1, -1)).toBe(1)
  })

  it('zooms in when the wheel goes up and out when it goes down', () => {
    expect(wheelZoom(2, -100)).toBeGreaterThan(3)
    expect(wheelZoom(2, 100)).toBeLessThan(1.5)
    expect(wheelZoom(1, 100)).toBe(1)
    expect(wheelZoom(16, -100)).toBe(16)
    // A pinch comes as many small steps.
    expect(wheelZoom(2, -2)).toBeCloseTo(2.02, 2)
  })

  it('reads as a multiple', () => {
    expect(zoomLabel(1)).toBe('1×')
    expect(zoomLabel(16)).toBe('16×')
    expect(zoomLabel(2.75)).toBe('2.8×')
  })

  it('labels the ruler more finely the further in it is', () => {
    expect(rulerStepSec(20)).toBe(4)
    expect(rulerStepSec(40)).toBe(2)
    expect(rulerStepSec(80)).toBe(1)
  })
})

describe('following the playhead', () => {
  const view = { viewPx: 800, contentPx: 3200 }

  it('leaves the view alone while the playhead is in it', () => {
    expect(followScroll({ ...view, scrollLeft: 0, playheadPx: 0 })).toBeNull()
    expect(followScroll({ ...view, scrollLeft: 0, playheadPx: 799 })).toBeNull()
    expect(followScroll({ ...view, scrollLeft: 800, playheadPx: 1200 })).toBeNull()
  })

  it('turns the page when the playhead runs off the right, a little way in from the left', () => {
    expect(followScroll({ ...view, scrollLeft: 0, playheadPx: 800 })).toBe(720)
    expect(followScroll({ ...view, scrollLeft: 720, playheadPx: 1520 })).toBe(1440)
  })

  it('comes back when the loop comes round or the playhead is put behind the view', () => {
    expect(followScroll({ ...view, scrollLeft: 2400, playheadPx: 0 })).toBe(0)
    expect(followScroll({ ...view, scrollLeft: 2400, playheadPx: 1000 })).toBe(920)
  })

  it('stops at the end of the loop', () => {
    expect(followScroll({ ...view, scrollLeft: 0, playheadPx: 3100 })).toBe(2400)
  })

  it('has nothing to do when the whole loop is in view', () => {
    expect(followScroll({ viewPx: 800, contentPx: 800, scrollLeft: 0, playheadPx: 900 })).toBeNull()
    expect(followScroll({ viewPx: 0, contentPx: 0, scrollLeft: 0, playheadPx: 10 })).toBeNull()
  })
})

describe('zooming around a place', () => {
  it('keeps the playhead where it is when it is in view', () => {
    // 25 px a second, the playhead at 8 s is 200 px into an unscrolled pane.
    expect(zoomAnchor(8, 25, 0, 800)).toEqual({ sec: 8, viewPx: 200 })
    // Twice as far in, the same second sits at the same place in the pane.
    expect(scrollForAnchor({ sec: 8, viewPx: 200 }, 50, 800, 1600)).toBe(200)
  })

  it('keeps the middle of the pane when the playhead is out of view', () => {
    expect(zoomAnchor(30, 50, 0, 800)).toEqual({ sec: 8, viewPx: 400 })
  })

  it('does not scroll past either end of the loop', () => {
    expect(scrollForAnchor({ sec: 0, viewPx: 400 }, 50, 800, 1600)).toBe(0)
    expect(scrollForAnchor({ sec: 32, viewPx: 0 }, 50, 800, 1600)).toBe(800)
    expect(scrollForAnchor({ sec: 16, viewPx: 400 }, 25, 800, 800)).toBe(0)
  })
})

describe('the view, kept for the next visit', () => {
  it('starts on the whole loop, following', () => {
    const { storage } = memoryStorage()
    expect(readStoredZoom(storage)).toBe(1)
    expect(readStoredFollow(storage)).toBe(true)
    expect(DEFAULT_FOLLOW).toBe(true)
    expect(readStoredZoom(null)).toBe(1)
    expect(readStoredFollow(null)).toBe(true)
  })

  it('reads back what was stored', () => {
    const { storage, data } = memoryStorage()
    storeZoom(storage, 4)
    storeFollow(storage, false)
    expect(data.get(ZOOM_STORAGE_KEY)).toBe('4')
    expect(data.get(FOLLOW_STORAGE_KEY)).toBe('off')
    expect(readStoredZoom(storage)).toBe(4)
    expect(readStoredFollow(storage)).toBe(false)
    storeFollow(storage, true)
    expect(readStoredFollow(storage)).toBe(true)
  })

  it('falls back on anything it does not recognise', () => {
    const { storage } = memoryStorage({ [ZOOM_STORAGE_KEY]: 'huge', [FOLLOW_STORAGE_KEY]: 'maybe' })
    expect(readStoredZoom(storage)).toBe(1)
    expect(readStoredFollow(storage)).toBe(true)
    expect(readStoredZoom(memoryStorage({ [ZOOM_STORAGE_KEY]: '99' }).storage)).toBe(16)
  })

  it('carries on when storage is blocked', () => {
    expect(readStoredZoom(blockedStorage)).toBe(1)
    expect(readStoredFollow(blockedStorage)).toBe(true)
    expect(() => storeZoom(blockedStorage, 2)).not.toThrow()
    expect(() => storeFollow(blockedStorage, false)).not.toThrow()
  })
})
