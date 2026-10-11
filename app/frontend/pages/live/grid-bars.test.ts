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

import { withFields } from '@/agent/tools/strokes'

import { markerPlaceFor } from './markers'
import { paintedSpan } from './paint-tools'
import { dropPlace } from './sample-drag'
import { clipEndSec, quantizeClip } from './timeline-clips'
import {
  LOOP_LENGTH_SEC,
  createSampleRegion,
  gridBarSec,
  gridFitsPiece,
  gridSec,
  lastLineSec,
  snapDownSec,
  snapDropSec,
  snapEndSec,
  snapInsideSec,
  snapLengthSec,
  snapSec,
  snapUpSec,
  stepAfterSec,
  steppedInsideSec,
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

  it('keeps the playhead to the lines the piece has, the last of them before its end', () => {
    setFieldBars(4)
    // Four bars of three are 6 s: the last line is the half note of the last bar, at 5.5 s.
    expect(lastLineSec()).toBe(5.5)
    expect(steppedInsideSec(4.5, 1)).toBe(5.5)
    expect(steppedInsideSec(5.5, 1)).toBe(5.5)
    expect(steppedInsideSec(0, -1)).toBe(0)
  })

  it('counts a length to a line, the next one at least', () => {
    // From the half note of the first bar: one beat on is the bar line.
    expect(snapLengthSec(1, 0.5)).toBe(0.5)
    expect(snapLengthSec(1, 0.1)).toBe(0.5)
    // From the start, four beats on is no line: the nearest are beat three and beat five, and a tie goes on.
    expect(snapLengthSec(0, 2)).toBe(2.5)
    expect(snapLengthSec(0, 1.8)).toBe(1.5)
    // From a start off the grid a hair before a line: on to the line after that, not a sliver.
    expect(snapLengthSec(0.999, 0.1)).toBeCloseTo(0.501, 9)
    expect(snapLengthSec(1.4583, 0.3)).toBeCloseTo(1.0417, 9)
  })

  it('lays an agent’s stroke on those lines too', () => {
    setFieldBars(4)
    const laid: SampleRegion = { ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 0 }), durationSec: 1, sourceDurationSec: 20 }
    // Beat two for a beat: to the bar line, not over it.
    expect(withFields(laid, { startSec: 1, durationSec: 0.5 }, true)).toMatchObject({ startSec: 1, durationSec: 0.5 })
    // Beat eleven, the last line of the piece, stays where it is asked for.
    expect(withFields(laid, { startSec: 5.5, durationSec: 2 }, true)).toMatchObject({ startSec: 5.5, durationSec: 0.5 })
    // Asked to leave the grid, it is where the call says.
    expect(withFields(laid, { startSec: 1.2, durationSec: 0.7 }, false)).toMatchObject({ startSec: 1.2, durationSec: 0.7 })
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

describe('a grid of several bars in a piece that is no whole number of them', () => {
  beforeEach(() => setFieldTime('bpm', DEFAULT_SIGNATURE))
  const laid = (startSec: number, durationSec: number): SampleRegion => ({
    ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec }),
    durationSec,
    sourceDurationSec: 2,
  })

  it('has its last line inside the piece, and the end of the piece for an end to land on', () => {
    // Twelve bars, 24 s, on a grid of eight bars: lines at 0 and 16 s.
    setFieldBars(12)
    setFieldGrid(grid('8 bars'))
    expect(gridSec()).toBe(16)
    expect(gridFitsPiece()).toBe(false)
    expect(lastLineSec()).toBe(16)
    expect(snapInsideSec(23)).toBe(16)
    expect(snapInsideSec(7)).toBe(0)
    expect(snapEndSec(23)).toBe(24)
    expect(snapEndSec(17)).toBe(16)
    // A piece that is whole steps is as it always was: a step before the end.
    setFieldGrid(grid('4 bars'))
    expect(gridFitsPiece()).toBe(true)
    expect(lastLineSec()).toBe(16)
    expect(snapInsideSec(23)).toBe(16)
    expect(snapEndSec(23)).toBe(24)
  })

  it('has the start for its one line where the step is wider than the piece', () => {
    setFieldBars(4)
    setFieldGrid(grid('8 bars'))
    expect(lastLineSec()).toBe(0)
    expect(snapInsideSec(5)).toBe(0)
    expect(snapEndSec(5)).toBe(8)
    expect(steppedInsideSec(0, 1)).toBe(0)
    expect(steppedInsideSec(3, -1)).toBe(0)
  })

  it('paints inside the piece: never before its start, never past its end', () => {
    setFieldBars(4)
    setFieldGrid(grid('8 bars'))
    expect(paintedSpan(3, 3)).toEqual({ startSec: 0, durationSec: 8 })
    setFieldBars(12)
    // Pressed in the last four bars: from the line at 16 s to the end.
    expect(paintedSpan(18, 18)).toEqual({ startSec: 16, durationSec: 8 })
    expect(paintedSpan(18, 3)).toEqual({ startSec: 0, durationSec: 24 })
    setFieldBars(3)
    setFieldGrid(grid('2 bars'))
    expect(paintedSpan(5, 5)).toEqual({ startSec: 4, durationSec: 2 })
  })

  it('quantizes a stroke that is on a line to where it is', () => {
    setFieldBars(12)
    setFieldGrid(grid('8 bars'))
    expect(quantizeClip(laid(16, 2), gridSec(), LOOP_LENGTH_SEC).startSec).toBe(16)
    setFieldBars(5)
    setFieldGrid(grid('4 bars'))
    const on = quantizeClip(laid(8, 2), gridSec(), LOOP_LENGTH_SEC)
    // From the line at 8 s to the end of the piece, which is all the room there is: it is as it was.
    expect(on).toMatchObject({ startSec: 8, durationSec: 2 })
    setFieldBars(3)
    setFieldGrid(grid('2 bars'))
    expect(quantizeClip(laid(4.2, 1), gridSec(), LOOP_LENGTH_SEC).startSec).toBe(4)
  })

  it('drops a sound on the last line inside the piece, not on one past its end', () => {
    // Seven bars, 14 s, on a grid of four bars: the nearest line to 13 s is at 16 s, which the piece has not.
    setFieldBars(7)
    setFieldGrid(grid('4 bars'))
    expect(snapSec(13)).toBe(16)
    expect(snapInsideSec(13)).toBe(8)
    expect(snapDropSec(13)).toBe(8)
    // A field 700 px wide, 50 px a second: let go at 13 s, and beyond the end.
    const lane = { left: 0, right: 700, top: 0, bottom: 480, width: 700 }
    expect(dropPlace({ clientX: 650, clientY: 100 }, lane, lane, 2, 20)?.startSec).toBe(8)
    expect(dropPlace({ clientX: 705, clientY: 100 }, lane, lane, 2, 20)?.startSec).toBe(8)
    // A piece of whole steps too: a sound let go near its end is on its last line, not wholly past the end.
    setFieldBars(8)
    expect(snapDropSec(15)).toBe(8)
    const whole = { left: 0, right: 800, top: 0, bottom: 480, width: 800 }
    expect(dropPlace({ clientX: 760, clientY: 100 }, whole, whole, 2, 20)?.startSec).toBe(8)
    expect(dropPlace({ clientX: 805, clientY: 100 }, whole, whole, 2, 20)?.startSec).toBe(8)
    setFieldGrid(grid('1 bar'))
    expect(dropPlace({ clientX: 780, clientY: 100 }, whole, whole, 2, 20)?.startSec).toBe(14)
    // With the snap off a drop is where it is let go, a step before the end at the most from beyond it.
    setFieldGrid({ step: '1 bar', triplet: false, snap: false })
    expect(dropPlace({ clientX: 333, clientY: 100 }, whole, whole, 2, 20)?.startSec).toBeCloseTo(6.66, 6)
    expect(dropPlace({ clientX: 805, clientY: 100 }, whole, whole, 2, 20)?.startSec).toBe(14)
    // And never before the start, where the step is wider than the piece.
    setFieldBars(4)
    setFieldGrid({ step: '8 bars', triplet: false, snap: false })
    const short = { left: 0, right: 400, top: 0, bottom: 480, width: 400 }
    expect(dropPlace({ clientX: 405, clientY: 100 }, short, short, 2, 20)?.startSec).toBe(0)
  })

  it('lays an agent’s stroke inside the piece', () => {
    setFieldBars(4)
    setFieldGrid(grid('8 bars'))
    expect(withFields(laid(0, 1), { startSec: 2, durationSec: 1 }, true)).toMatchObject({ startSec: 0, durationSec: 8 })
    // With the grid's snap off a call lands where it says, at the length it says.
    setFieldGrid({ step: '1 bar', triplet: false, snap: false })
    expect(withFields(laid(0, 1), { startSec: 2.3, durationSec: 0.4 }, true)).toMatchObject({ startSec: 2.3, durationSec: 0.4 })
  })

  it('sets a marker no further than a bar from the moment, however wide the grid', () => {
    setFieldBars(12)
    setFieldGrid(grid('8 bars'))
    expect(markerPlaceFor(22.6, true)).toBe(22)
    expect(markerPlaceFor(22.6, false)).toBe(22.6)
    // A grid finer than a bar is the grid's.
    setFieldGrid(grid('1/8'))
    expect(markerPlaceFor(22.6, true)).toBe(22.5)
  })
})

describe('a piece read by time, which is as it was before there was a grid', () => {
  beforeEach(() => setFieldTime('time', DEFAULT_SIGNATURE))
  afterEach(() => setFieldTempo(120))

  it('has the end of the piece for a place to drop a sound on the field, and the last beat from beyond it', () => {
    const lane = { left: 0, right: 640, top: 0, bottom: 480, width: 640 }
    expect(snapDropSec(31.8)).toBe(32)
    expect(dropPlace({ clientX: 638, clientY: 100 }, lane, lane, 2, 20)?.startSec).toBe(32)
    expect(dropPlace({ clientX: 645, clientY: 100 }, lane, lane, 2, 20)?.startSec).toBe(31.5)
  })

  it('quantizes a stroke a hair off the beat onto it, as it did; on a grid such a stroke is on its line', () => {
    const off: SampleRegion = { ...createSampleRegion({ sampleId: 1, name: 'pad', url: '/u', startSec: 1 + 1e-12 }), durationSec: 1, sourceDurationSec: 20 }
    const on = quantizeClip(off, gridSec(), LOOP_LENGTH_SEC)
    expect(on).not.toBe(off)
    expect(on).toMatchObject({ startSec: 1, durationSec: 1, fixedLength: true })
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    expect(quantizeClip(off, gridSec(), LOOP_LENGTH_SEC)).toBe(off)
  })

  it('floors and ceils a time as the plain sum does, at a tempo whose beat is no round number', () => {
    // 90 to the minute: a beat is two thirds of a second, and seven beats come to a hair under 4.6667.
    setFieldTempo(90)
    const hair = (140 / 1280) * LOOP_LENGTH_SEC
    // In floats that is the last bit short of seven beats: the plain sum floors it to six.
    expect(Math.floor(hair / gridSec())).toBe(6)
    expect(snapDownSec(hair)).toBe(Math.floor(hair / gridSec()) * gridSec())
    expect(snapDownSec(hair)).toBe(4)
    expect(snapUpSec(hair)).toBe(Math.ceil(hair / gridSec()) * gridSec())
    // Read by BPM a time that near a line is on it.
    setFieldTime('bpm', DEFAULT_SIGNATURE)
    expect(snapDownSec(hair)).toBeCloseTo(4.6667, 3)
  })
})

describe('a piece read by time that keeps another signature underneath', () => {
  it('lands on beats counted from its start, as it shows no bars', () => {
    setFieldTime('time', SEVEN_EIGHT)
    expect(gridBarSec(gridSec())).toBe(0)
    // Beat four, at 2 s: in bars of seven eight a quarter grid would have a line at 1.75 s.
    expect(snapSec(1.8)).toBe(2)
    expect(steppedSec(1.5, 1)).toBe(2)
    setFieldTime('bpm', SEVEN_EIGHT)
    expect(snapSec(1.8)).toBe(1.75)
  })

  it('drops a sound inside the piece, which is then no whole number of beats', () => {
    // Five bars of seven eight are 8.75 s: the last beat inside is at 8.5 s, and the one after is past the end.
    setFieldTime('time', SEVEN_EIGHT)
    setFieldBars(5)
    expect(LOOP_LENGTH_SEC).toBe(8.75)
    expect(snapDropSec(8.75)).toBe(8.5)
    const lane = { left: 0, right: 875, top: 0, bottom: 480, width: 875 }
    expect(dropPlace({ clientX: 875, clientY: 100 }, lane, lane, 2, 20)?.startSec).toBe(8.5)
    expect(dropPlace({ clientX: 880, clientY: 100 }, lane, lane, 2, 20)?.startSec).toBe(8.5)
  })
})
