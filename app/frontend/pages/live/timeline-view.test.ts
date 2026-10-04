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
  rulerLabelPx,
  rulerMarks,
  rulerScale,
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

  it('labels the ruler at round times, more finely the further in it is', () => {
    // 32 seconds in a 1000 px pane: a label every two seconds, a shorter mark on each second between.
    expect(rulerScale(1000 / 32)).toEqual({ stepSec: 2, minorSec: 1, decimals: 0 })
    expect(rulerScale(2000 / 32)).toEqual({ stepSec: 1, minorSec: 0.5, decimals: 0 })
    expect(rulerScale(500 / 32)).toEqual({ stepSec: 5, minorSec: 1, decimals: 0 })
    expect(rulerScale(250 / 32)).toEqual({ stepSec: 10, minorSec: 5, decimals: 0 })
    // Four times in a second is 125 px wide, and the labels are still whole seconds, with a mark on the half.
    expect(rulerScale(4000 / 32)).toEqual({ stepSec: 1, minorSec: 0.5, decimals: 0 })
    // Eight times in a second is 250 px wide: halves, written with one decimal.
    expect(rulerScale(8000 / 32)).toEqual({ stepSec: 0.5, minorSec: 0.1, decimals: 1 })
    expect(rulerScale(16000 / 32)).toEqual({ stepSec: 0.2, minorSec: 0.1, decimals: 1 })
    // One bar at the fastest tempo, sixteen times in: hundredths.
    expect(rulerScale(16000)).toEqual({ stepSec: 0.01, minorSec: 0.005, decimals: 2 })
    expect([0, 1, 2].map(rulerLabelPx)).toEqual([44, 96, 96])
  })

  it('steps down a ladder of round times and never puts two labels nearer than a label is wide', () => {
    const steps = new Set<number>()
    for (let pxPerSec = 0.05; pxPerSec < 50000; pxPerSec *= 1.07) {
      const scale = rulerScale(pxPerSec)
      steps.add(scale.stepSec)
      expect(scale.stepSec * pxPerSec).toBeGreaterThanOrEqual(rulerLabelPx(scale.decimals))
      // The shorter marks divide the step evenly and are far enough apart to be told apart.
      expect(Number.isInteger(Math.round((scale.stepSec / scale.minorSec) * 1e6) / 1e6)).toBe(true)
      expect(scale.minorSec * pxPerSec).toBeGreaterThanOrEqual(8)
    }
    expect([...steps].sort((a, b) => a - b)).toEqual([
      0.01, 0.02, 0.05, 0.1, 0.2, 0.5, 1, 2, 5, 10, 15, 30, 60, 120, 300, 600, 1200,
    ])
    // Before the pane is measured: seconds, two apart.
    expect(rulerScale(0)).toEqual({ stepSec: 2, minorSec: 1, decimals: 0 })
  })

  it('marks round times whatever the tempo, up to the end of the piece and not on it', () => {
    const scale = rulerScale(1000 / 32)
    expect(rulerMarks(scale, 32)).toEqual([0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28, 30])
    // Twenty bars at 98 bpm are 48.98 s, a bar 2.449 s: the marks are still on round seconds.
    const odd = rulerScale(1000 / 48.98)
    expect(odd.stepSec).toBe(5)
    expect(rulerMarks(odd, 48.98)).toEqual([0, 5, 10, 15, 20, 25, 30, 35, 40, 45])
    // Tenths add up without dust.
    expect(rulerMarks({ stepSec: 0.1, minorSec: 0.05, decimals: 1 }, 0.75)).toEqual([0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7])
    expect(rulerMarks(scale, 0)).toEqual([])
  })

  it('marks only a stretch of a long piece when it is asked for one', () => {
    const scale = { stepSec: 5, minorSec: 1, decimals: 0 }
    expect(rulerMarks(scale, 1536, 100, 121)).toEqual([100, 105, 110, 115, 120])
    expect(rulerMarks(scale, 1536, -50, 11)).toEqual([0, 5, 10])
    expect(rulerMarks(scale, 1536, 1520, 5000)).toEqual([1520, 1525, 1530, 1535])
    expect(rulerMarks(scale, 1536, 2000, 3000)).toEqual([])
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

  it('keeps the ruler\'s labels apart however long the piece in the pane is', () => {
    // 256 bars at the slowest tempo are 25:36 in a 1000 px pane: a label a minute, not hundreds on top of each other.
    const longest = rulerScale(1000 / 1536)
    expect(longest.stepSec).toBe(120)
    expect(rulerMarks(longest, 1536)).toHaveLength(13)
    // The same piece in a phone's pane goes past the ladder, in doublings.
    expect(rulerScale(60 / 1536).stepSec).toBe(1200)
    // One bar at 120 bpm, two seconds, seen whole.
    expect(rulerScale(1000 / 2)).toEqual({ stepSec: 0.2, minorSec: 0.1, decimals: 1 })
    expect(rulerMarks(rulerScale(1000 / 2), 2)).toHaveLength(10)
  })
})
