import { describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import { GRID_STEPS, barBeatsOf, gridBeatsOf, unitBeatsOf, type FieldGrid, type GridStep, type TimeSignature } from '@/audio/tempo'

import {
  DEFAULT_FOLLOW,
  DEFAULT_ZOOM,
  FOLLOW_STORAGE_KEY,
  GRID_LINE_PX,
  ZOOM_MAX,
  ZOOM_MIN,
  ZOOM_STORAGE_KEY,
  barRulerLabel,
  barRulerScale,
  beatMarks,
  beatMarksAround,
  centredScroll,
  clampZoom,
  followScroll,
  gridLineBeats,
  heldInPane,
  onBarLine,
  readStoredFollow,
  readStoredZoom,
  rulerLabelPx,
  rulerMarks,
  rulerMarksAround,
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

  it('marks the page in view and the one on either side, and near the end of the loop its start too', () => {
    // Four seconds, sixteen pages wide: a quarter of a second a page, a mark every twentieth.
    const scale = { stepSec: 0.05, minorSec: 0.01, decimals: 2 }
    const tenths = (from: number, count: number) => Array.from({ length: count }, (_, index) => Math.round((from + index * 0.05) * 1000) / 1000)
    expect(rulerMarksAround(scale, 4, 0, 0.25)).toEqual(tenths(0, 10))
    expect(rulerMarksAround(scale, 4, 6, 0.25)).toEqual(tenths(1.25, 15))
    // A page short of where the stretch reaches the end: the start is not made yet.
    expect(rulerMarksAround(scale, 4, 13, 0.25)).toEqual(tenths(3, 15))
    // On the last two pages the loop is about to come round: the first two pages are there to land on.
    expect(rulerMarksAround(scale, 4, 14, 0.25)).toEqual([...tenths(0, 10), ...tenths(3.25, 15)])
    expect(rulerMarksAround(scale, 4, 15, 0.25)).toEqual([...tenths(0, 10), ...tenths(3.5, 10)])
    // A piece three pages wide has all its marks from its last page, and none twice.
    const three = rulerMarksAround(scale, 0.75, 2, 0.25)
    expect(three).toEqual(tenths(0, 15))
    expect(new Set(three).size).toBe(three.length)
    // Two pages wide, or one: every mark, as before.
    expect(rulerMarksAround(scale, 0.5, 1, 0.25)).toEqual(tenths(0, 10))
    expect(rulerMarksAround(scale, 0.25, 0, 0.25)).toEqual(tenths(0, 5))
  })
})

describe('following a playhead that stands still', () => {
  const view = { viewPx: 800, contentPx: 3200 }

  it('leaves the view alone while the playhead is in it', () => {
    expect(followScroll({ ...view, scrollLeft: 0, playheadPx: 0 })).toBeNull()
    expect(followScroll({ ...view, scrollLeft: 0, playheadPx: 799 })).toBeNull()
    expect(followScroll({ ...view, scrollLeft: 800, playheadPx: 1200 })).toBeNull()
  })

  it('goes to a playhead off the right and puts it in the middle, where playing holds it', () => {
    expect(followScroll({ ...view, scrollLeft: 0, playheadPx: 800 })).toBe(400)
    expect(followScroll({ ...view, scrollLeft: 400, playheadPx: 1520 })).toBe(1120)
    // Play from there moves nothing: the view is already where a playing one is held.
    expect(centredScroll({ ...view, playheadPx: 1520 })).toBe(1120)
  })

  it('comes back when the loop comes round or the playhead is put behind the view', () => {
    expect(followScroll({ ...view, scrollLeft: 2400, playheadPx: 0 })).toBe(0)
    expect(followScroll({ ...view, scrollLeft: 2400, playheadPx: 1000 })).toBe(600)
  })

  it('has nowhere to go for a playhead on the pixel past the pane at the end of the loop', () => {
    expect(followScroll({ ...view, scrollLeft: 2400, playheadPx: 3200 })).toBeNull()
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
  })

  it('moves the view by exactly what the playhead moved, frame after frame', () => {
    for (const playheadPx of [1002, 1003, 1005, 1007]) {
      expect(centredScroll({ ...view, playheadPx })).toBe(playheadPx - 400)
    }
  })

  it('leaves the view at the start of the loop until the playhead reaches the middle', () => {
    expect(centredScroll({ ...view, playheadPx: 120 })).toBe(0)
    expect(centredScroll({ ...view, playheadPx: 400 })).toBe(0)
    expect(centredScroll({ ...view, playheadPx: 402 })).toBe(2)
  })

  it('is at once where it belongs from anywhere, with nothing eased: Play, a click, the loop coming round', () => {
    // Where the view was is not asked: the answer is the same from 300 px, from 900 px and from the end of the loop.
    expect(centredScroll({ ...view, playheadPx: 1000 })).toBe(600)
    expect(centredScroll({ ...view, playheadPx: 3 })).toBe(0)
    expect(centredScroll({ ...view, playheadPx: 2000 })).toBe(1600)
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

describe('the ruler of a piece read by tempo', () => {
  const FOUR_FOUR: TimeSignature = { beats: 4, unit: 4 }
  const THREE_FOUR: TimeSignature = { beats: 3, unit: 4 }
  const SIX_EIGHT: TimeSignature = { beats: 6, unit: 8 }
  const SEVEN_EIGHT: TimeSignature = { beats: 7, unit: 8 }
  // The least room a label is given, in px, by what it names: "128", "128.4", "128.4.3".
  const LABEL_PX = { bar: 28, beat: 40, part: 52 }
  // From far in to far out.
  const WIDTHS = [400, 208, 120, 60, 40, 39, 20, 10, 7, 6.9, 5, 3.5, 3.4, 2, 1, 0.5, 0.2, 0.06]

  it('marks bars before the pane is measured', () => {
    expect(barRulerScale(0, FOUR_FOUR)).toEqual({ stepBeats: 4, minorBeats: 4, names: 'bar' })
    expect(barRulerScale(Number.NaN, THREE_FOUR)).toEqual({ stepBeats: 3, minorBeats: 3, names: 'bar' })
  })

  it('labels sixteenths, then counts, then bars, then bars in twos and fours as four four is drawn narrower', () => {
    // A sixteenth is 52 px wide: room for "128.4.3".
    expect(barRulerScale(208, FOUR_FOUR)).toEqual({ stepBeats: 0.25, minorBeats: 0.25, names: 'part' })
    // A px less and the labels are on the counts, with the sixteenths as the shorter marks.
    expect(barRulerScale(207, FOUR_FOUR)).toEqual({ stepBeats: 1, minorBeats: 0.25, names: 'beat' })
    expect(barRulerScale(40, FOUR_FOUR)).toEqual({ stepBeats: 1, minorBeats: 0.25, names: 'beat' })
    // Bars, with a shorter mark on every count.
    expect(barRulerScale(39, FOUR_FOUR)).toEqual({ stepBeats: 4, minorBeats: 1, names: 'bar' })
    expect(barRulerScale(7, FOUR_FOUR)).toEqual({ stepBeats: 4, minorBeats: 1, names: 'bar' })
    // Every other bar, with the bar between as the shorter mark; then every fourth, and so on.
    expect(barRulerScale(6.9, FOUR_FOUR)).toEqual({ stepBeats: 8, minorBeats: 4, names: 'bar' })
    expect(barRulerScale(3.5, FOUR_FOUR)).toEqual({ stepBeats: 8, minorBeats: 4, names: 'bar' })
    expect(barRulerScale(3.4, FOUR_FOUR)).toEqual({ stepBeats: 16, minorBeats: 8, names: 'bar' })
    expect(barRulerScale(1, FOUR_FOUR)).toEqual({ stepBeats: 32, minorBeats: 16, names: 'bar' })
    expect(barRulerScale(0.5, FOUR_FOUR)).toEqual({ stepBeats: 64, minorBeats: 32, names: 'bar' })
  })

  it('counts in bars of three for three four', () => {
    expect(barRulerScale(40, THREE_FOUR)).toEqual({ stepBeats: 1, minorBeats: 0.25, names: 'beat' })
    expect(barRulerScale(10, THREE_FOUR)).toEqual({ stepBeats: 3, minorBeats: 1, names: 'bar' })
    // A bar of three is 27 px here: a px short of a label's room.
    expect(barRulerScale(9, THREE_FOUR)).toEqual({ stepBeats: 6, minorBeats: 3, names: 'bar' })
  })

  it('counts in eighths for six eight: a count is half a quarter note', () => {
    expect(barRulerScale(416, SIX_EIGHT)).toEqual({ stepBeats: 0.125, minorBeats: 0.125, names: 'part' })
    expect(barRulerScale(80, SIX_EIGHT)).toEqual({ stepBeats: 0.5, minorBeats: 0.125, names: 'beat' })
    expect(barRulerScale(79, SIX_EIGHT)).toEqual({ stepBeats: 3, minorBeats: 0.5, names: 'bar' })
    expect(barRulerScale(20, SIX_EIGHT)).toEqual({ stepBeats: 3, minorBeats: 0.5, names: 'bar' })
    expect(barRulerScale(5, SIX_EIGHT)).toEqual({ stepBeats: 6, minorBeats: 3, names: 'bar' })
  })

  it('draws no shorter marks where they would be nearer than 5 px', () => {
    // An eighth is 4.75 px here: bars alone.
    expect(barRulerScale(9.5, SIX_EIGHT)).toEqual({ stepBeats: 3, minorBeats: 3, names: 'bar' })
    expect(barRulerScale(10, SIX_EIGHT)).toEqual({ stepBeats: 3, minorBeats: 0.5, names: 'bar' })
    expect(barRulerScale(8, SEVEN_EIGHT)).toEqual({ stepBeats: 3.5, minorBeats: 3.5, names: 'bar' })
    expect(barRulerScale(4, SEVEN_EIGHT)).toEqual({ stepBeats: 7, minorBeats: 3.5, names: 'bar' })
  })

  it('thins its labels out as it is drawn narrower, and never puts two nearer than a label is wide', () => {
    for (const signature of [FOUR_FOUR, THREE_FOUR, SIX_EIGHT, SEVEN_EIGHT, { beats: 12, unit: 8 }, { beats: 5, unit: 4 }]) {
      let before = 0
      for (const pxPerBeat of WIDTHS) {
        const scale = barRulerScale(pxPerBeat, signature)
        expect(scale.stepBeats * pxPerBeat).toBeGreaterThanOrEqual(LABEL_PX[scale.names])
        expect(scale.stepBeats).toBeGreaterThanOrEqual(before)
        before = scale.stepBeats
        // The shorter marks divide the room between two labels evenly, and have 5 px each where there are any.
        expect(Number.isInteger(scale.stepBeats / scale.minorBeats)).toBe(true)
        if (scale.minorBeats < scale.stepBeats) expect(scale.minorBeats * pxPerBeat).toBeGreaterThanOrEqual(5)
      }
    }
  })

  it('writes the bar alone where it labels bars', () => {
    const scale = barRulerScale(10, FOUR_FOUR)
    expect([0, 4, 16, 252].map((beat) => barRulerLabel(scale, beat, FOUR_FOUR))).toEqual(['1', '2', '5', '64'])
    // The same beats are other bars in three four.
    const waltz = barRulerScale(10, THREE_FOUR)
    expect([0, 3, 15, 45].map((beat) => barRulerLabel(waltz, beat, THREE_FOUR))).toEqual(['1', '2', '6', '16'])
  })

  it('writes the count after the bar within a bar, and the bar alone on its line', () => {
    const scale = barRulerScale(60, FOUR_FOUR)
    expect(scale.names).toBe('beat')
    expect([16, 17, 18, 19, 20].map((beat) => barRulerLabel(scale, beat, FOUR_FOUR))).toEqual(['5', '5.2', '5.3', '5.4', '6'])
    // Six eighths to the bar, two to the quarter note.
    const eighths = barRulerScale(100, SIX_EIGHT)
    expect(eighths.names).toBe('beat')
    expect([3, 3.5, 4, 4.5, 5, 5.5, 6].map((beat) => barRulerLabel(eighths, beat, SIX_EIGHT))).toEqual([
      '2',
      '2.2',
      '2.3',
      '2.4',
      '2.5',
      '2.6',
      '3',
    ])
  })

  it('writes the sixteenth last where it labels those, and leaves it out on a count', () => {
    const scale = barRulerScale(240, FOUR_FOUR)
    expect(scale.names).toBe('part')
    expect(beatMarks(scale.stepBeats, 2).map((beat) => barRulerLabel(scale, beat, FOUR_FOUR))).toEqual([
      '1',
      '1.1.2',
      '1.1.3',
      '1.1.4',
      '1.2',
      '1.2.2',
      '1.2.3',
      '1.2.4',
    ])
    expect(barRulerLabel(scale, 17.5, FOUR_FOUR)).toBe('5.2.3')
    // A sixteenth of an eighth in six eight is an eighth of a quarter note.
    const eighths = barRulerScale(480, SIX_EIGHT)
    expect(eighths).toMatchObject({ stepBeats: 0.125, names: 'part' })
    expect([3, 3.125, 3.25, 3.375, 3.5, 3.625].map((beat) => barRulerLabel(eighths, beat, SIX_EIGHT))).toEqual([
      '2',
      '2.1.2',
      '2.1.3',
      '2.1.4',
      '2.2',
      '2.2.2',
    ])
  })

  it('marks every step from the start of the piece to before its end', () => {
    expect(beatMarks(4, 16)).toEqual([0, 4, 8, 12])
    expect(beatMarks(1, 3)).toEqual([0, 1, 2])
    // The last bar of three in ten beats starts at nine.
    expect(beatMarks(3, 10)).toEqual([0, 3, 6, 9])
    expect(beatMarks(3.5, 14)).toEqual([0, 3.5, 7, 10.5])
    expect(beatMarks(0.25, 1)).toEqual([0, 0.25, 0.5, 0.75])
  })

  it('marks triplets with no dust on them: every third one is a whole beat', () => {
    expect(beatMarks(1 / 3, 2)).toEqual([0, 0.333333, 0.666667, 1, 1.333333, 1.666667])
    const marks = beatMarks(2 / 3, 64)
    expect(marks).toHaveLength(96)
    expect(marks.filter((_, index) => index % 3 === 0)).toEqual(Array.from({ length: 32 }, (_, index) => index * 2))
  })

  it('marks nothing with no step or no piece', () => {
    expect(beatMarks(0, 16)).toEqual([])
    expect(beatMarks(-1, 16)).toEqual([])
    expect(beatMarks(Number.NaN, 16)).toEqual([])
    expect(beatMarks(4, 0)).toEqual([])
  })

  it('marks only a stretch of a long piece when it is asked for one, from its start to before its end', () => {
    expect(beatMarks(4, 64, 10, 30)).toEqual([12, 16, 20, 24, 28])
    expect(beatMarks(4, 64, 8, 16)).toEqual([8, 12])
    expect(beatMarks(4, 64, 56, 200)).toEqual([56, 60])
    expect(beatMarks(4, 64, -20, 9)).toEqual([0, 4, 8])
    expect(beatMarks(4, 64, 64, 80)).toEqual([])
  })

  it('marks the page in view and the one on either side, and near the end of the piece its start too', () => {
    const everyBar = (from: number, to: number) => Array.from({ length: (to - from) / 4 }, (_, index) => from + index * 4)
    // Sixteen bars, four to the page.
    expect(beatMarksAround(4, 64, 0, 16)).toEqual(everyBar(0, 32))
    expect(beatMarksAround(4, 64, 1, 16)).toEqual(everyBar(0, 48))
    // The stretch runs to the end: the start of the piece is drawn after it, so it is marked too.
    expect(beatMarksAround(4, 64, 2, 16)).toEqual(everyBar(0, 64))
    // A longer piece: three pages of it, wherever they are.
    expect(beatMarksAround(4, 256, 5, 16)).toEqual(everyBar(64, 112))
    // On its last page, the two pages from its start as well.
    expect(beatMarksAround(4, 256, 15, 16)).toEqual([...everyBar(0, 32), ...everyBar(224, 256)])
  })

  it('knows a bar line from any other line', () => {
    expect([0, 4, 8, 252].every((beat) => onBarLine(beat, FOUR_FOUR))).toBe(true)
    expect([1, 2, 3, 3.75, 4.25, 6].some((beat) => onBarLine(beat, FOUR_FOUR))).toBe(false)
    // Beat 4 is a bar line in four four and the second count of a bar in three four.
    expect(onBarLine(4, THREE_FOUR)).toBe(false)
    expect([0, 3, 6, 45].every((beat) => onBarLine(beat, THREE_FOUR))).toBe(true)
    // A bar of seven eighths is three and a half quarter notes.
    expect([0, 3.5, 7, 10.5, 14].every((beat) => onBarLine(beat, SEVEN_EIGHT))).toBe(true)
    expect([3, 4, 7.5].some((beat) => onBarLine(beat, SEVEN_EIGHT))).toBe(false)
  })

  it('takes a beat with dust on it as on its bar line, and one a sixteenth off as not', () => {
    expect(onBarLine(3.9999999999, FOUR_FOUR)).toBe(true)
    expect(onBarLine(4.0000000001, FOUR_FOUR)).toBe(true)
    expect(onBarLine(3.75, FOUR_FOUR)).toBe(false)
    expect(onBarLine(3.999, FOUR_FOUR)).toBe(false)
  })

  it('finds the bar lines among the marks it draws', () => {
    expect(beatMarks(0.25, 9).filter((beat) => onBarLine(beat, FOUR_FOUR))).toEqual([0, 4, 8])
    expect(beatMarks(1, 9).filter((beat) => onBarLine(beat, THREE_FOUR))).toEqual([0, 3, 6])
    expect(beatMarks(0.5, 10.5).filter((beat) => onBarLine(beat, SEVEN_EIGHT))).toEqual([0, 3.5, 7])
    // Eighth triplets: a bar of four is twelve of them.
    expect(beatMarks(1 / 3, 9).filter((beat) => onBarLine(beat, FOUR_FOUR))).toEqual([0, 4, 8])
  })
})

describe('the lines of the grid', () => {
  const FOUR_FOUR: TimeSignature = { beats: 4, unit: 4 }
  const THREE_FOUR: TimeSignature = { beats: 3, unit: 4 }
  const SIX_EIGHT: TimeSignature = { beats: 6, unit: 8 }
  const grid = (step: GridStep, triplet = false): FieldGrid => ({ step, triplet, snap: true })

  it('are never drawn nearer each other than 8 px', () => {
    expect(GRID_LINE_PX).toBe(8)
  })

  it('are the grid’s own where they have room', () => {
    // A sixteenth at 32 px a beat is 8 px.
    expect(gridLineBeats(grid('1/16'), 32, FOUR_FOUR)).toBe(0.25)
    expect(gridLineBeats(grid('1/32'), 64, FOUR_FOUR)).toBe(0.125)
    expect(gridLineBeats(grid('1/4'), 8, FOUR_FOUR)).toBe(1)
    expect(gridLineBeats(grid('1/2'), 4, FOUR_FOUR)).toBe(2)
    expect(gridLineBeats(grid('1 bar'), 2, FOUR_FOUR)).toBe(4)
    expect(gridLineBeats(grid('1 bar'), 3, THREE_FOUR)).toBe(3)
    expect(gridLineBeats(grid('8 bars'), 0.25, FOUR_FOUR)).toBe(32)
    expect(gridLineBeats(grid('1/8', true), 30, FOUR_FOUR)).toBeCloseTo(1 / 3, 12)
  })

  it('are the grid’s own before the pane is measured', () => {
    expect(gridLineBeats(grid('1/16'), 0, FOUR_FOUR)).toBe(0.25)
    expect(gridLineBeats(grid('2 bars'), Number.NaN, THREE_FOUR)).toBe(6)
  })

  it('thin out onto halves of a count, counts, bars and then bars in twos and fours as a sixteenth grid is drawn narrower', () => {
    const lines = (pxPerBeat: number) => gridLineBeats(grid('1/16'), pxPerBeat, FOUR_FOUR)
    expect(lines(31)).toBe(0.5)
    expect(lines(16)).toBe(0.5)
    expect(lines(15)).toBe(1)
    expect(lines(8)).toBe(1)
    expect(lines(7)).toBe(4)
    expect(lines(2)).toBe(4)
    expect(lines(1.9)).toBe(8)
    expect(lines(1)).toBe(8)
    expect(lines(0.9)).toBe(16)
    expect(lines(0.5)).toBe(16)
    expect(lines(0.25)).toBe(32)
  })

  it('thin out from a grid of notes onto the next wider lines, never narrower ones', () => {
    expect(gridLineBeats(grid('1/32'), 63, FOUR_FOUR)).toBe(0.25)
    expect(gridLineBeats(grid('1/4'), 7, FOUR_FOUR)).toBe(4)
    expect(gridLineBeats(grid('1/2'), 3, FOUR_FOUR)).toBe(4)
    expect(gridLineBeats(grid('1/2'), 1, FOUR_FOUR)).toBe(8)
    // Eighth triplets with no room, far out: bars.
    expect(gridLineBeats(grid('1/8', true), 5, FOUR_FOUR)).toBe(4)
  })

  it('thin out from a grid of bars onto twice as many bars, and twice again', () => {
    expect(gridLineBeats(grid('1 bar'), 1.5, FOUR_FOUR)).toBe(8)
    expect(gridLineBeats(grid('1 bar'), 0.5, FOUR_FOUR)).toBe(16)
    expect(gridLineBeats(grid('2 bars'), 0.5, FOUR_FOUR)).toBe(16)
    expect(gridLineBeats(grid('8 bars'), 0.2, FOUR_FOUR)).toBe(64)
  })

  it('thin out onto the counts and the bars of the piece’s own signature', () => {
    // Three four: counts, then bars of three, then of six and of twelve.
    expect(gridLineBeats(grid('1/16'), 10, THREE_FOUR)).toBe(1)
    expect(gridLineBeats(grid('1/16'), 4, THREE_FOUR)).toBe(3)
    expect(gridLineBeats(grid('1/16'), 2, THREE_FOUR)).toBe(6)
    expect(gridLineBeats(grid('1/16'), 1, THREE_FOUR)).toBe(12)
    // Six eight: its counts are eighths, and after them come the bars.
    expect(gridLineBeats(grid('1/32'), 40, SIX_EIGHT)).toBe(0.25)
    expect(gridLineBeats(grid('1/16'), 20, SIX_EIGHT)).toBe(0.5)
    expect(gridLineBeats(grid('1/16'), 10, SIX_EIGHT)).toBe(3)
    expect(gridLineBeats(grid('1/16'), 2, SIX_EIGHT)).toBe(6)
  })

  it('have room at any zoom, for every grid in every signature, and are a kind of line the ruler knows', () => {
    const signatures: TimeSignature[] = [
      FOUR_FOUR,
      THREE_FOUR,
      SIX_EIGHT,
      { beats: 7, unit: 8 },
      { beats: 12, unit: 8 },
      { beats: 5, unit: 4 },
      { beats: 2, unit: 2 },
    ]
    for (const signature of signatures) {
      const bar = barBeatsOf(signature)
      const unit = unitBeatsOf(signature)
      for (const step of GRID_STEPS) {
        for (const triplet of [false, true]) {
          const own = gridBeatsOf(grid(step, triplet), bar)
          for (const pxPerBeat of [400, 97, 64, 33, 20, 9, 8, 7.9, 4, 2.5, 1, 0.4, 0.11, 0.03]) {
            const lines = gridLineBeats(grid(step, triplet), pxPerBeat, signature)
            expect(lines * pxPerBeat).toBeGreaterThanOrEqual(GRID_LINE_PX - 1e-9)
            // The grid's own lines wherever they have room, and wider ones only where they have none.
            if (own * pxPerBeat >= GRID_LINE_PX + 1e-9) expect(lines).toBe(own)
            else if (lines !== own) {
              expect(lines).toBeGreaterThan(own)
              // A quarter of a count, a half, a count, or a doubling of bars.
              const bars = lines / bar
              const known = [unit / 4, unit / 2, unit].includes(lines) || (Number.isInteger(Math.log2(bars)) && bars >= 1)
              expect(known).toBe(true)
            }
          }
        }
      }
    }
  })
})
