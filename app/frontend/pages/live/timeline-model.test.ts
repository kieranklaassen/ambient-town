import { afterEach, describe, expect, it } from 'vitest'

import * as tempo from '@/audio/tempo'
import { DEFAULT_BARS, DEFAULT_BPM, DEFAULT_SIGNATURE, defaultGrid, setFieldBars, setFieldGrid, setFieldTempo, setFieldTime } from '@/audio/tempo'

import {
  DEFAULT_STROKE_ROWS,
  LOOP_LENGTH_SEC,
  MAX_STROKE_ROWS,
  MIN_ROW_PX,
  PLACEHOLDER_DURATION_SEC,
  ROOM_ROWS,
  ROW_PX,
  SNAP_SEC,
  STROKE_GAIN_MAX_DB,
  STROKE_GAIN_MIN_DB,
  advancePlayhead,
  clampRow,
  clampRows,
  clampStrokeGainDb,
  createSampleRegion,
  dragSnapSec,
  gridSec,
  rowPxFor,
  snapSec,
  timeToX,
  xToTime,
} from './timeline-model'

describe('xToTime / timeToX', () => {
  it('round-trips within tolerance on a fixed width', () => {
    const width = 800
    const loop = LOOP_LENGTH_SEC
    for (const x of [0, 200, 400, 799]) {
      const t = xToTime(x, width, loop)
      expect(timeToX(t, width, loop)).toBeCloseTo(x, 5)
    }
  })
})

describe('createSampleRegion', () => {
  it('waits at the placeholder length until the source is decoded', () => {
    const region = createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4 })
    expect(region.durationSec).toBe(PLACEHOLDER_DURATION_SEC)
    expect(region.sourceDurationSec).toBeNull()
    expect(region.offsetSec).toBe(0)
  })

  it('takes the decoded length when it is already known', () => {
    const region = createSampleRegion({
      sampleId: 1,
      name: 'pad',
      url: '/u',
      startSec: 4,
      sourceDurationSec: 7.5,
    })
    expect(region.durationSec).toBe(7.5)
  })

  it('never starts before the timeline origin', () => {
    expect(createSampleRegion({ sampleId: 1, name: 'p', url: '/u', startSec: -3 }).startSec).toBe(0)
  })

  it('starts as a plain stroke: top row, default brush, sounding, no automation', () => {
    const region = createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 4 })
    expect(region.row).toBe(0)
    expect(region.rows).toBe(DEFAULT_STROKE_ROWS)
    expect(region.rows).toBe(2)
    expect(region.gainDb).toBe(0)
    expect(region.muted).toBe(false)
    expect(region.automation).toEqual([])
    expect(region.fixedLength).toBe(false)
    expect(region.fadeInSec).toBe(0)
    expect(region.fadeOutSec).toBe(0)
  })

  it('takes the row, brush size and painted length it is given', () => {
    const region = createSampleRegion({
      sampleId: 1,
      name: 'pad',
      url: '/u',
      startSec: 4,
      durationSec: 1.5,
      sourceDurationSec: 7.5,
      row: 3,
      rows: 4,
      fixedLength: true,
    })
    expect(region.row).toBe(3)
    expect(region.rows).toBe(4)
    expect(region.fixedLength).toBe(true)
    // A painted length wins over the source length; the source is still recorded.
    expect(region.durationSec).toBe(1.5)
    expect(region.sourceDurationSec).toBe(7.5)
  })

  it('keeps the row and the brush size whole and in range', () => {
    const at = (row: number, rows: number) =>
      createSampleRegion({ sampleId: 1, name: 'p', url: '/u', startSec: 0, row, rows })
    expect(at(-2, 2).row).toBe(0)
    expect(at(3.6, 2).row).toBe(4)
    expect(at(0, 9).rows).toBe(MAX_STROKE_ROWS)
    expect(at(0, 0).rows).toBe(1)
  })

  it('keeps a stroke whole inside the room', () => {
    const at = (row: number, rows: number) =>
      createSampleRegion({ sampleId: 1, name: 'p', url: '/u', startSec: 0, row, rows })
    expect(at(99, 2).row).toBe(ROOM_ROWS - 2)
    expect(at(ROOM_ROWS - 1, 4).row).toBe(ROOM_ROWS - 4)
    expect(at(ROOM_ROWS - 1, 1).row).toBe(ROOM_ROWS - 1)
  })
})

describe('clampRow', () => {
  it('keeps the top row where the stroke still fits above the back wall', () => {
    expect(clampRow(0, 2)).toBe(0)
    expect(clampRow(-4, 2)).toBe(0)
    expect(clampRow(ROOM_ROWS, 1)).toBe(ROOM_ROWS - 1)
    expect(clampRow(ROOM_ROWS, 4)).toBe(ROOM_ROWS - 4)
    expect(clampRow(7.4, 2)).toBe(7)
    expect(clampRow(Number.NaN, 2)).toBe(0)
  })
})

describe('rowPxFor', () => {
  it('fits every row of the room into the pane, in whole pixels', () => {
    expect(rowPxFor(ROOM_ROWS * 20)).toBe(20)
    expect(rowPxFor(ROOM_ROWS * 20 + 23)).toBe(20)
    expect(rowPxFor(340)).toBe(14)
    expect(rowPxFor(900)).toBe(37)
    for (const height of [200, 333, 480, 777]) {
      expect(ROOM_ROWS * rowPxFor(height)).toBeLessThanOrEqual(height)
      expect(height - ROOM_ROWS * rowPxFor(height)).toBeLessThan(ROOM_ROWS)
    }
  })

  it('shows the whole room in the pane of a small screen, a pixel short or not', () => {
    // A phone upright with the bar open, one on its side with the bar folded, a low window on a desktop.
    for (const [height, row] of [[143, 6], [119, 5], [139, 5]]) {
      expect(rowPxFor(height)).toBe(row)
      expect(ROOM_ROWS * rowPxFor(height)).toBeLessThanOrEqual(height + 1)
    }
  })

  it('never draws a row too thin to take hold of, and has a height before the pane is measured', () => {
    expect(rowPxFor(40)).toBe(MIN_ROW_PX)
    expect(rowPxFor(0)).toBe(ROW_PX)
  })
})

describe('clampRows', () => {
  it('keeps a brush between one row and the tallest stroke', () => {
    expect(MAX_STROKE_ROWS).toBe(4)
    expect(clampRows(0)).toBe(1)
    expect(clampRows(-3)).toBe(1)
    expect(clampRows(1)).toBe(1)
    expect(clampRows(4)).toBe(4)
    expect(clampRows(9)).toBe(4)
  })

  it('rounds to whole rows', () => {
    expect(clampRows(2.4)).toBe(2)
    expect(clampRows(2.5)).toBe(3)
    expect(clampRows(3.7)).toBe(4)
  })
})

describe('snapSec', () => {
  it('rounds to the half-second grid by default', () => {
    expect(SNAP_SEC).toBe(0.5)
    expect(snapSec(1.2)).toBe(1)
    expect(snapSec(1.25)).toBe(1.5)
    expect(snapSec(1.74)).toBe(1.5)
    expect(snapSec(1.76)).toBe(2)
    expect(snapSec(7.5)).toBe(7.5)
  })

  it('takes another step', () => {
    expect(snapSec(1.2, 0.25)).toBe(1.25)
    expect(snapSec(1.2, 1)).toBe(1)
  })

  it('leaves the time free with a step of 0', () => {
    expect(snapSec(1.2345, 0)).toBe(1.2345)
    expect(snapSec(1.2345, -1)).toBe(1.2345)
  })
})

describe('the step what is placed lands on', () => {
  afterEach(() => {
    // The signature first: the bars are counted in bars of it.
    setFieldTime('time', DEFAULT_SIGNATURE)
    setFieldGrid(defaultGrid())
    setFieldTempo(DEFAULT_BPM)
    setFieldBars(DEFAULT_BARS)
  })

  it('is a beat while the piece is read by time, whatever its grid says', () => {
    expect(gridSec()).toBe(0.5)
    expect(snapSec(1.3)).toBe(1.5)
    setFieldGrid({ step: '1/16', triplet: false, snap: false })
    expect(gridSec()).toBe(0.5)
    expect(snapSec(1.3)).toBe(1.5)
    setFieldTempo(60)
    expect(gridSec()).toBe(1)
    expect(snapSec(1.3)).toBe(1)
  })

  it('is the grid’s step while a piece read by tempo has its snap on', () => {
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    setFieldGrid({ step: '1/16', triplet: false, snap: true })
    expect(gridSec()).toBe(0.125)
    expect(gridSec()).toBe(tempo.SNAP_SEC)
    expect(snapSec(1.3)).toBe(1.25)
    expect(snapSec(1.32)).toBe(1.375)
    // Quarter note triplets: three to the second at 120.
    setFieldGrid({ step: '1/4', triplet: true, snap: true })
    expect(snapSec(1.3)).toBeCloseTo(4 / 3, 9)
    // A bar of three four is 1.5 s.
    setFieldTime('bpm', { beats: 3, unit: 4 })
    setFieldGrid({ step: '1 bar', triplet: false, snap: true })
    expect(gridSec()).toBe(1.5)
    expect(snapSec(2.2)).toBe(1.5)
    expect(snapSec(2.3)).toBe(3)
  })

  it('is none while a piece read by tempo has its snap off: a time is left where it is', () => {
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    setFieldGrid({ step: '1/16', triplet: false, snap: false })
    expect(gridSec()).toBe(0)
    expect(snapSec(1.3)).toBe(1.3)
    // The step is still there for whoever moves by one, or names it.
    expect(tempo.SNAP_SEC).toBe(0.125)
    expect(SNAP_SEC).toBe(0.125)
    expect(snapSec(1.3, tempo.SNAP_SEC)).toBe(1.25)
    // Switched back on, times land again.
    setFieldGrid({ step: '1/16', triplet: false, snap: true })
    expect(snapSec(1.3)).toBe(1.25)
  })

  it('is let go of for a drag with Alt or Cmd held', () => {
    expect(dragSnapSec({ altKey: true })).toBe(0)
    expect(dragSnapSec({ altKey: false, metaKey: true })).toBe(0)
    expect(dragSnapSec({ altKey: false })).toBe(0.5)
    expect(dragSnapSec({ altKey: false, metaKey: false })).toBe(0.5)
  })

  it('is the grid’s for a drag of a piece read by tempo, and none with its snap off', () => {
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    setFieldGrid({ step: '1/8', triplet: false, snap: true })
    expect(dragSnapSec({ altKey: false })).toBe(0.25)
    expect(dragSnapSec({ altKey: true })).toBe(0)
    setFieldGrid({ step: '1/8', triplet: false, snap: false })
    expect(dragSnapSec({ altKey: false })).toBe(0)
    expect(dragSnapSec({ altKey: true })).toBe(0)
  })
})

describe('advancePlayhead', () => {
  it('wraps within the loop length', () => {
    expect(advancePlayhead(LOOP_LENGTH_SEC - 0.25, 0.5)).toBeCloseTo(0.25, 5)
  })
})

describe('clampStrokeGainDb', () => {
  it('keeps a stroke\u2019s level between the ends of its range', () => {
    expect(clampStrokeGainDb(-6)).toBe(-6)
    expect(clampStrokeGainDb(-100)).toBe(STROKE_GAIN_MIN_DB)
    expect(clampStrokeGainDb(100)).toBe(STROKE_GAIN_MAX_DB)
  })

  it('rounds to a tenth of a dB and never to a negative zero', () => {
    expect(clampStrokeGainDb(-5.96)).toBe(-6)
    expect(clampStrokeGainDb(1.234)).toBe(1.2)
    expect(Object.is(clampStrokeGainDb(-0.04), 0)).toBe(true)
  })

  it('reads anything that is not a number as no change of level', () => {
    expect(clampStrokeGainDb(Number.NaN)).toBe(0)
    expect(clampStrokeGainDb(Number.POSITIVE_INFINITY)).toBe(0)
  })
})
