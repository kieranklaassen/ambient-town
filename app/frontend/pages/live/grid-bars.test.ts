// A grid whose step does not go into the bar a whole number of times: a half
// note in three four, a quarter in seven eight, quarter triplets in three
// four. Its lines start over at each bar, so every bar line is a line, and
// everything that lands on the grid lands on those.

import { afterEach, beforeEach, describe, expect, it } from 'vitest'

import {
  DEFAULT_BARS,
  DEFAULT_BPM,
  DEFAULT_SIGNATURE,
  defaultGrid,
  setFieldBars,
  setFieldGrid,
  setFieldTempo,
  setFieldTime,
  type FieldGrid,
  type TimeSignature,
} from '@/audio/tempo'

import { paintedSpan } from './paint-tools'
import { clipEndSec, quantizeClip } from './timeline-clips'
import {
  LOOP_LENGTH_SEC,
  createSampleRegion,
  gridBarSec,
  gridSec,
  snapDownSec,
  snapSec,
  snapUpSec,
  stepAfterSec,
  steppedSec,
  type SampleRegion,
} from './timeline-model'
import { GRID_LINE_PX, beatMarksAround, gridLineBeats, gridMarks, gridStartsOver } from './timeline-view'

const THREE_FOUR: TimeSignature = { beats: 3, unit: 4 }
const SEVEN_EIGHT: TimeSignature = { beats: 7, unit: 8 }
const grid = (step: FieldGrid['step'], triplet = false): FieldGrid => ({ step, triplet, snap: true })

afterEach(() => {
  // The signature first: the bars are counted in bars of it.
  setFieldTime('time', DEFAULT_SIGNATURE)
  setFieldGrid(defaultGrid())
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('where a grid starts over', () => {
  it('is nowhere in four four, where every step goes into the bar', () => {
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    for (const step of [2, 1, 0.5, 0.25, 0.125, 1 / 3, 1 / 6, 2 / 3, 4, 8, 16]) expect(gridBarSec(step * 0.5)).toBe(0)
    for (const step of [2, 1, 0.5, 0.25, 1 / 3, 2 / 3, 4 / 3, 4, 8]) expect(gridStartsOver(step, 4)).toBe(false)
  })

  it('is nowhere for a piece read by time, which lands on beats', () => {
    expect(gridBarSec(gridSec())).toBe(0)
    expect(snapSec(1.3)).toBe(1.5)
    expect(steppedSec(1.5, 1)).toBe(2)
    expect(steppedSec(1.5, -1)).toBe(1)
  })

  it('is each bar for a step that does not go into it', () => {
    setFieldTime('bpm', THREE_FOUR)
    // A bar of three four at 120 is a second and a half.
    expect(gridBarSec(1)).toBe(1.5)
    expect(gridBarSec(0.5)).toBe(0)
    expect(gridBarSec(0.25)).toBe(0)
    // A step of bars is counted from the start.
    expect(gridBarSec(1.5)).toBe(0)
    expect(gridBarSec(3)).toBe(0)
    expect(gridStartsOver(2, 3)).toBe(true)
    expect(gridStartsOver(1, 3)).toBe(false)
    expect(gridStartsOver(2 / 3, 3)).toBe(true)
    expect(gridStartsOver(1, 3.5)).toBe(true)
    expect(gridStartsOver(0.5, 3.5)).toBe(false)
    expect(gridStartsOver(3, 3)).toBe(false)
    expect(gridStartsOver(6, 3)).toBe(false)
  })
})

describe('landing on a half note grid in three four', () => {
  // Lines at 0, 1, 1.5, 2.5, 3, 4 s: every bar line, and a half note into each bar.
  beforeEach(() => {
    setFieldTime('bpm', THREE_FOUR)
    setFieldGrid(grid('1/2'))
  })

  it('lands on the nearest line, and a bar line is one', () => {
    expect(gridSec()).toBe(1)
    expect(snapSec(0.4)).toBe(0)
    expect(snapSec(0.6)).toBe(1)
    expect(snapSec(1.2)).toBe(1)
    expect(snapSec(1.3)).toBe(1.5)
    expect(snapSec(1.5)).toBe(1.5)
    expect(snapSec(1.9)).toBe(1.5)
    expect(snapSec(2.1)).toBe(2.5)
    expect(snapSec(2.9)).toBe(3)
  })

  it('finds the line before and the line after', () => {
    expect(snapDownSec(1.4)).toBe(1)
    expect(snapUpSec(1.1)).toBe(1.5)
    expect(snapDownSec(1.5)).toBe(1.5)
    expect(snapUpSec(1.5)).toBe(1.5)
    expect(snapDownSec(2.4)).toBe(1.5)
    expect(snapUpSec(1.6)).toBe(2.5)
  })

  it('says how far the next line is: a step, or what is left of the bar', () => {
    expect(stepAfterSec(0)).toBe(1)
    expect(stepAfterSec(1)).toBe(0.5)
    expect(stepAfterSec(1.5)).toBe(1)
  })

  it('moves a step at a time over every line, a bar line among them', () => {
    const walk = (from: number, direction: 1 | -1, steps: number) => {
      const seen = [from]
      for (let index = 0; index < steps; index++) seen.push(steppedSec(seen[seen.length - 1], direction))
      return seen
    }
    expect(walk(0, 1, 5)).toEqual([0, 1, 1.5, 2.5, 3, 4])
    expect(walk(4, -1, 5)).toEqual([4, 3, 2.5, 1.5, 1, 0])
    // From between two lines, to the one ahead or the one it has passed.
    expect(steppedSec(1.2, 1)).toBe(1.5)
    expect(steppedSec(1.2, -1)).toBe(1)
  })

  it('leaves a time free with the snap off, and still moves by a step', () => {
    setFieldGrid({ step: '1/2', triplet: false, snap: false })
    expect(snapSec(1.3)).toBe(1.3)
    expect(steppedSec(1.3, 1)).toBeCloseTo(2.3, 10)
  })

  it('paints from the cell the press landed in, which before a bar line is the shorter one', () => {
    // Pressed in the last beat of the first bar: that cell is half a second.
    expect(paintedSpan(1.2, 1.3)).toEqual({ startSec: 1, durationSec: 0.5 })
    // Dragged on into the next bar: to the next line there.
    expect(paintedSpan(1.2, 1.7)).toEqual({ startSec: 1, durationSec: 1.5 })
    // Dragged back: from the line before the pointer to the end of the cell.
    expect(paintedSpan(1.7, 0.3)).toEqual({ startSec: 0, durationSec: 2.5 })
  })

  it('quantizes a stroke onto those lines', () => {
    const stroke: SampleRegion = {
      ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 1.4 }),
      durationSec: 1.3,
      sourceDurationSec: 20,
    }
    const on = quantizeClip(stroke, gridSec(), LOOP_LENGTH_SEC)
    expect(on.startSec).toBe(1.5)
    // The end, 2.7, is nearer the half note of the second bar than its end.
    expect(clipEndSec(on)).toBe(2.5)
    // One that would come to nothing is a cell long: from the half note to the bar line.
    const short = quantizeClip({ ...stroke, startSec: 1.1, durationSec: 0.1 }, gridSec(), LOOP_LENGTH_SEC)
    expect(short.startSec).toBe(1)
    expect(clipEndSec(short)).toBe(1.5)
    // The last line a stroke can start on is the half note of the last bar.
    const late = quantizeClip({ ...stroke, startSec: LOOP_LENGTH_SEC - 0.05, durationSec: 0.05 }, gridSec(), LOOP_LENGTH_SEC)
    expect(late.startSec).toBe(LOOP_LENGTH_SEC - 0.5)
    expect(clipEndSec(late)).toBe(LOOP_LENGTH_SEC)
  })
})

describe('the lines drawn for such a grid', () => {
  it('start over at each bar: a line on every bar line, the last step of a bar the shorter', () => {
    // A half note in three four, two bars.
    expect(gridMarks(2, 3, 6)).toEqual([0, 2, 3, 5])
    // A quarter in seven eight, two bars of three and a half beats.
    expect(gridMarks(1, 3.5, 7)).toEqual([0, 1, 2, 3, 3.5, 4.5, 5.5, 6.5])
    // Quarter triplets in three four: four to the bar and half of one.
    expect(gridMarks(2 / 3, 3, 6)).toEqual([0, 0.666667, 1.333333, 2, 2.666667, 3, 3.666667, 4.333333, 5, 5.666667])
  })

  it('are counted from the start where the step goes into the bar, as before', () => {
    expect(gridMarks(1, 3, 6)).toEqual([0, 1, 2, 3, 4, 5])
    expect(gridMarks(0.5, 3.5, 3.5)).toEqual([0, 0.5, 1, 1.5, 2, 2.5, 3])
    expect(gridMarks(6, 3, 12)).toEqual([0, 6])
  })

  it('are only those of the stretch asked for, and none at the end of the piece', () => {
    expect(gridMarks(2, 3, 12, 3, 9)).toEqual([3, 5, 6, 8])
    expect(gridMarks(2, 3, 12, 4, 6)).toEqual([5])
    expect(gridMarks(2, 3, 6, 0, 100)).toEqual([0, 2, 3, 5])
    expect(gridMarks(2, 3, 0)).toEqual([])
  })

  it('are the same lines for the page of the pane and the pages beside it', () => {
    // Pages of four beats in a piece of four bars of three: the second page, and the one either side.
    expect(beatMarksAround(2, 12, 1, 4, 3)).toEqual([0, 2, 3, 5, 6, 8, 9, 11])
    expect(beatMarksAround(2, 24, 3, 4, 3)).toEqual([8, 9, 11, 12, 14, 15, 17, 18])
    // With no bar named they are counted from the start, as a ruler's are.
    expect(beatMarksAround(2, 12, 1, 4)).toEqual([0, 2, 4, 6, 8, 10])
  })

  it('thin out to bars from far off, never to a step whose lines are not the grid’s', () => {
    // 3 px a beat: a half note has no room (6 px), a bar has (9 px).
    expect(gridLineBeats(grid('1/2'), 3, THREE_FOUR)).toBe(3)
    // A quarter in seven eight at 6 px a beat: counts of an eighth have no room, whole beats are not its lines; the bar is.
    expect(gridLineBeats(grid('1/4'), 6, SEVEN_EIGHT)).toBe(3.5)
    // An eighth in seven eight at 12 px a beat: 6 px a line. A beat is whole eighths but does not go into the bar.
    expect(gridLineBeats(grid('1/8'), 12, SEVEN_EIGHT)).toBe(3.5)
  })

  it('thin a triplet grid out to counts, where its lines are, and not to halves of them', () => {
    // Eighth triplets at 20 px a beat: 6.7 px a line. Half a beat has room but no line of the grid.
    expect((1 / 3) * 20).toBeLessThan(GRID_LINE_PX)
    expect(gridLineBeats(grid('1/8', true), 20, DEFAULT_SIGNATURE)).toBe(1)
    // Sixteenth triplets at 30 px a beat: 5 px a line. Half a beat is three of them.
    expect(gridLineBeats(grid('1/16', true), 30, DEFAULT_SIGNATURE)).toBe(0.5)
    // Quarter triplets at 10 px a beat: a beat is not its line; the bar is six of them.
    expect(gridLineBeats(grid('1/4', true), 10, DEFAULT_SIGNATURE)).toBe(4)
  })

  it('thin a straight grid in four four as they did', () => {
    expect(gridLineBeats(grid('1/16'), 40, DEFAULT_SIGNATURE)).toBe(0.25)
    expect(gridLineBeats(grid('1/16'), 20, DEFAULT_SIGNATURE)).toBe(0.5)
    expect(gridLineBeats(grid('1/16'), 10, DEFAULT_SIGNATURE)).toBe(1)
    expect(gridLineBeats(grid('1/16'), 4, DEFAULT_SIGNATURE)).toBe(4)
    expect(gridLineBeats(grid('1/16'), 1, DEFAULT_SIGNATURE)).toBe(8)
    expect(gridLineBeats(grid('2 bars'), 0.5, DEFAULT_SIGNATURE)).toBe(16)
  })
})
