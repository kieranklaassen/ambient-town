import { describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  DEFAULT_FOLLOW,
  DEFAULT_ZOOM,
  FOLLOW_GLIDE_MS,
  FOLLOW_STORAGE_KEY,
  ZOOM_MAX,
  ZOOM_MIN,
  ZOOM_STORAGE_KEY,
  centredScroll,
  clampZoom,
  followPlaying,
  followScroll,
  glideLeft,
  heldInPane,
  readStoredFollow,
  readStoredZoom,
  barLabel,
  rulerStepBeats,
  scrollForAnchor,
  stepZoom,
  storeFollow,
  storeZoom,
  PINCH_MIN_GAP_PX,
  pinchZoom,
  wheelZoom,
  zoomAnchor,
  zoomLabel,
  type Following,
  gridColumnBeats,
  zoomMax,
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

  it('zooms as far in as two fingers are further apart than they landed', () => {
    expect(pinchZoom(1, 200, 400)).toBe(2)
    expect(pinchZoom(4, 300, 150)).toBe(2)
    expect(pinchZoom(2, 200, 200)).toBe(2)
    // Within what the piece allows, and no further out than the whole loop.
    expect(pinchZoom(8, 100, 400)).toBe(16)
    expect(pinchZoom(8, 100, 400, 32)).toBe(32)
    expect(pinchZoom(1.5, 300, 100)).toBe(1)
    // Fingers that close on each other are measured no nearer than a fingertip apart.
    expect(pinchZoom(4, PINCH_MIN_GAP_PX * 2, 0)).toBe(2)
    expect(pinchZoom(2, 0, PINCH_MIN_GAP_PX * 2)).toBe(4)
  })

  it('reads as a multiple', () => {
    expect(zoomLabel(1)).toBe('1×')
    expect(zoomLabel(16)).toBe('16×')
    expect(zoomLabel(2.75)).toBe('2.8×')
  })

  it('labels the ruler more finely the further in it is: two bars, a bar, half a bar', () => {
    expect(rulerStepBeats(10)).toBe(8)
    expect(rulerStepBeats(20)).toBe(4)
    expect(rulerStepBeats(40)).toBe(2)
  })

  it('counts the ruler in bars from 1, as Ableton Live does', () => {
    expect([0, 4, 8, 60].map((beat) => barLabel(beat))).toEqual(['1', '2', '3', '16'])
    expect([2, 6, 61].map((beat) => barLabel(beat))).toEqual(['1.3', '2.3', '16.2'])
  })
})

describe('following a playhead that stands still', () => {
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

describe('following while it plays', () => {
  // 3200 px of loop in an 800 px pane: 100 px a second, the middle 400 px in.
  const view = { viewPx: 800, contentPx: 3200 }
  const pxPerSec = 100
  const held = (scrollLeft: number): Following => ({ scrollLeft, centred: true, glide: null })

  it('holds the playhead in the middle of the view', () => {
    expect(centredScroll({ ...view, playheadPx: 1000 })).toBe(600)
    expect(centredScroll({ ...view, playheadPx: 1000.4 })).toBe(600)
    expect(centredScroll({ viewPx: 801, contentPx: 3200, playheadPx: 1000 })).toBe(600)
  })

  it('stops at either end of the loop, where the playhead runs on to the edge', () => {
    expect(centredScroll({ ...view, playheadPx: 0 })).toBe(0)
    expect(centredScroll({ ...view, playheadPx: 399 })).toBe(0)
    expect(centredScroll({ ...view, playheadPx: 2900 })).toBe(2400)
    expect(centredScroll({ ...view, playheadPx: 3200 })).toBe(2400)
  })

  it('has nothing to do when the whole loop is in view', () => {
    expect(centredScroll({ viewPx: 800, contentPx: 800, playheadPx: 500 })).toBeNull()
    expect(followPlaying({ viewPx: 800, contentPx: 800, scrollLeft: 0, playheadPx: 500 }, 25, 0, null)).toBeNull()
  })

  it('moves the view by exactly what the playhead moved, frame after frame', () => {
    let following = held(600)
    for (const playheadPx of [1002, 1003, 1005, 1007]) {
      const next = followPlaying({ ...view, scrollLeft: following.scrollLeft, playheadPx }, pxPerSec, 0, following)
      expect(next).toEqual(held(playheadPx - 400))
      following = next as Following
    }
  })

  it('leaves the view at the start of the loop until the playhead reaches the middle', () => {
    expect(followPlaying({ ...view, scrollLeft: 0, playheadPx: 120 }, pxPerSec, 0, null)).toEqual(held(0))
    expect(followPlaying({ ...view, scrollLeft: 0, playheadPx: 400 }, pxPerSec, 0, held(0))).toEqual(held(0))
    expect(followPlaying({ ...view, scrollLeft: 0, playheadPx: 402 }, pxPerSec, 0, held(0))).toEqual(held(2))
  })

  it('goes at once to a playhead that is out of view: the loop coming round, a jump', () => {
    expect(followPlaying({ ...view, scrollLeft: 2400, playheadPx: 3 }, pxPerSec, 0, held(2400))).toEqual(held(0))
    expect(followPlaying({ ...view, scrollLeft: 0, playheadPx: 2000 }, pxPerSec, 0, held(0))).toEqual(held(1600))
  })

  it('glides a playhead elsewhere in view to the middle, starting and ending gently', () => {
    // Picked up with the playhead 300 px right of the middle.
    const start = followPlaying({ ...view, scrollLeft: 300, playheadPx: 1000 }, pxPerSec, 1000, null)
    expect(start).toEqual({ scrollLeft: 300, centred: false, glide: { gapPx: 300, atMs: 1000 } })
    // Halfway through, half the gap is closed, on top of what the playhead played on.
    const half = followPlaying({ ...view, scrollLeft: 300, playheadPx: 1015 }, pxPerSec, 1150, start)
    expect(half).toEqual({ scrollLeft: 465, centred: false, glide: { gapPx: 300, atMs: 1000 } })
    const end = followPlaying({ ...view, scrollLeft: 465, playheadPx: 1030 }, pxPerSec, 1000 + FOLLOW_GLIDE_MS, half)
    expect(end).toEqual(held(630))
  })

  it('glides the other way for a playhead left of the middle', () => {
    const start = followPlaying({ ...view, scrollLeft: 900, playheadPx: 1000 }, pxPerSec, 0, null)
    expect(start?.glide).toEqual({ gapPx: -300, atMs: 0 })
    const half = followPlaying({ ...view, scrollLeft: 900, playheadPx: 1000 }, pxPerSec, FOLLOW_GLIDE_MS / 2, start)
    expect(half?.scrollLeft).toBe(750)
  })

  it('glides after a click a little way from the middle, however lately it was holding', () => {
    const next = followPlaying({ ...view, scrollLeft: 600, playheadPx: 1100 }, pxPerSec, 50, held(600))
    expect(next).toEqual({ scrollLeft: 600, centred: false, glide: { gapPx: 100, atMs: 50 } })
    const back = followPlaying({ ...view, scrollLeft: 600, playheadPx: 950 }, pxPerSec, 50, held(600))
    expect(back?.glide).toEqual({ gapPx: -50, atMs: 50 })
  })

  it('starts afresh when something else moved the view, a zoom or a pane resized', () => {
    const gliding: Following = { scrollLeft: 465, centred: false, glide: { gapPx: 300, atMs: 1000 } }
    const next = followPlaying({ ...view, scrollLeft: 700, playheadPx: 1000 }, pxPerSec, 1150, gliding)
    expect(next).toEqual({ scrollLeft: 700, centred: false, glide: { gapPx: -100, atMs: 1150 } })
  })

  it('closes a gap along an ease that is flat at both ends', () => {
    expect(glideLeft(200, 0)).toBe(200)
    expect(glideLeft(200, FOLLOW_GLIDE_MS / 2)).toBe(100)
    expect(glideLeft(200, FOLLOW_GLIDE_MS)).toBe(0)
    expect(glideLeft(200, FOLLOW_GLIDE_MS * 3)).toBe(0)
    expect(glideLeft(200, FOLLOW_GLIDE_MS * 0.05)).toBeGreaterThan(198)
    expect(glideLeft(200, FOLLOW_GLIDE_MS * 0.95)).toBeLessThan(2)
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

describe('the end of the brace, let go', () => {
  it('stays where it was held in the pane', () => {
    expect(heldInPane(412, 800)).toBe(412)
    expect(heldInPane(800, 800)).toBe(800)
  })

  it('comes to the edge of the pane when it was let go on a bar line past it', () => {
    expect(heldInPane(827, 800)).toBe(800)
  })

  it('keeps its post in the pane when it was let go past the left edge', () => {
    expect(heldInPane(-40, 800)).toBe(10)
    expect(heldInPane(3, 800)).toBe(10)
  })

  it('has somewhere to be in a pane with no width yet', () => {
    expect(heldInPane(40, 0)).toBe(0)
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

describe('a piece longer or shorter than sixteen bars', () => {
  it('zooms in to a sixteenth of the piece, and in a longer one as far as a bar', () => {
    expect(zoomMax(16)).toBe(16)
    expect(zoomMax(4)).toBe(16)
    expect(zoomMax(64)).toBe(64)
    expect(zoomMax(256)).toBe(256)
    expect(clampZoom(40, zoomMax(64))).toBe(40)
    expect(clampZoom(400, zoomMax(64))).toBe(64)
    expect(clampZoom(40, zoomMax(16))).toBe(16)
    // Left out, the piece is the field as long as it is now: sixteen bars here.
    expect(clampZoom(40)).toBe(16)
  })

  it('keeps the ruler\'s labels apart however many bars are in the pane', () => {
    // 256 bars in a 1000 px pane are about 1 px a beat: a label every 16 bars, not 128 of them on top of each other.
    const pxPerBeat = 1000 / (256 * 4)
    const step = rulerStepBeats(pxPerBeat)
    expect(step).toBe(64)
    expect(step * pxPerBeat).toBeGreaterThanOrEqual(36)
    expect(rulerStepBeats(1000 / (64 * 4))).toBe(16)
    // Sixteen bars seen whole are labelled as they were.
    expect(rulerStepBeats(1000 / 64)).toBe(8)
    expect(rulerStepBeats(0)).toBe(8)
  })

  it('keeps the grid\'s lines apart too: two beats a column until they would run together', () => {
    expect(gridColumnBeats(1000 / 64)).toBe(2)
    expect(gridColumnBeats(4)).toBe(2)
    expect(gridColumnBeats(3.9)).toBe(4)
    expect(gridColumnBeats(1000 / (256 * 4))).toBe(16)
    expect(gridColumnBeats(0)).toBe(2)
  })
})
