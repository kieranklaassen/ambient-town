import { describe, expect, it } from 'vitest'

import {
  AGE_FADE_DB_PER_ROW,
  AGE_ROWS,
  DEFAULT_AGE_ROWS,
  PassCounter,
  ageStroke,
  ageStrokes,
  ageStrokesBy,
  clampAgeRows,
  isAgeRows,
  passesLeft,
  wallRow,
  type PassTransport,
} from './stroke-age'
import {
  ROOM_ROWS,
  STROKE_GAIN_MIN_DB,
  createSampleRegion,
  type SampleRegion,
} from './timeline-model'

function stroke(overrides: Partial<SampleRegion> = {}): SampleRegion {
  return {
    ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 8 }),
    id: 'a',
    ...overrides,
  }
}

describe('the age setting', () => {
  it('keeps strokes until it is turned up', () => {
    expect(DEFAULT_AGE_ROWS).toBe(0)
    expect(AGE_ROWS[0]).toBe(0)
  })

  it('takes the nearest step for a number, and none for what is not one', () => {
    expect(clampAgeRows(0)).toBe(0)
    expect(clampAgeRows(-3)).toBe(0)
    expect(clampAgeRows(Number.NaN)).toBe(0)
    expect(clampAgeRows(1)).toBe(1)
    expect(clampAgeRows(2.4)).toBe(2)
    expect(clampAgeRows(3.4)).toBe(4)
    expect(clampAgeRows(99)).toBe(4)
    expect(isAgeRows(2)).toBe(true)
    expect(isAgeRows(3)).toBe(false)
  })
})

describe('ageStroke', () => {
  it('leaves a stroke alone while the piece keeps its strokes', () => {
    const painted = stroke({ row: 3 })
    expect(ageStroke(painted, 0)).toBe(painted)
  })

  it('sinks a stroke a step back through the room, and changes nothing else about it', () => {
    const painted = stroke({ row: 3, gainDb: -4, fadeInSec: 1, reversed: true })
    expect(ageStroke(painted, 1)).toEqual({ ...painted, row: 4 })
    expect(ageStroke(painted, 4)).toEqual({ ...painted, row: 7 })
  })

  it('rests a stroke on the back wall, whole, and fades it there', () => {
    const wall = wallRow(stroke())
    expect(wall).toBe(ROOM_ROWS - 2)
    const resting = stroke({ row: wall })
    expect(ageStroke(resting, 1)).toEqual({ ...resting, gainDb: -AGE_FADE_DB_PER_ROW })
    expect(ageStroke(resting, 4)).toEqual({ ...resting, gainDb: -4 * AGE_FADE_DB_PER_ROW })
    // A taller stroke reaches the wall sooner.
    expect(wallRow(stroke({ rows: 4 }))).toBe(ROOM_ROWS - 4)
  })

  it('fades for the part of a step the wall keeps it from sinking', () => {
    const near = stroke({ row: wallRow(stroke()) - 1 })
    expect(ageStroke(near, 4)).toEqual({
      ...near,
      row: wallRow(near),
      gainDb: -3 * AGE_FADE_DB_PER_ROW,
    })
  })

  it('is gone once it would fade under the bottom of a stroke’s level', () => {
    const faint = stroke({ row: wallRow(stroke()), gainDb: STROKE_GAIN_MIN_DB + 2 })
    expect(ageStroke(faint, 1)).toBeNull()
    const last = stroke({ row: wallRow(stroke()), gainDb: STROKE_GAIN_MIN_DB + AGE_FADE_DB_PER_ROW })
    expect(ageStroke(last, 1)?.gainDb).toBe(STROKE_GAIN_MIN_DB)
    expect(ageStroke(ageStroke(last, 1)!, 1)).toBeNull()
  })

  it('takes a stroke from the front of the room to nothing in a number of passes that can be counted', () => {
    const front = stroke({ row: 0 })
    // 22 rows to the wall, then 36 dB at 3 dB a row, and the pass that takes it away.
    expect(passesLeft(front, 1)).toBe(22 + 12 + 1)
    expect(passesLeft(front, 2)).toBe(11 + 6 + 1)
    // Five whole steps, one cut short by the wall, and what is left at 12 dB a pass.
    expect(passesLeft(front, 4)).toBe(5 + 1 + 2 + 1)
    expect(passesLeft(front, 0)).toBe(Infinity)
  })
})

describe('ageStrokes', () => {
  const strokes = [
    stroke({ id: 'front', row: 0 }),
    stroke({ id: 'new', row: 2 }),
    stroke({ id: 'faint', row: wallRow(stroke()), gainDb: STROKE_GAIN_MIN_DB }),
  ]

  it('ages every stroke that was left alone and names the ones that went', () => {
    const aged = ageStrokes(strokes, 2)
    expect(aged.strokes.map((item) => [item.id, item.row])).toEqual([
      ['front', 2],
      ['new', 4],
    ])
    expect(aged.gone).toEqual(['faint'])
  })

  it('lets a stroke that was touched sit the pass out', () => {
    const aged = ageStrokes(strokes, 2, new Set(['new', 'faint']))
    expect(aged.strokes.find((item) => item.id === 'new')).toBe(strokes[1])
    expect(aged.strokes.find((item) => item.id === 'faint')).toBe(strokes[2])
    expect(aged.gone).toEqual([])
  })

  it('catches up on passes that went by unseen, the touched ones one pass behind', () => {
    const aged = ageStrokes(strokes, 2, new Set(['new']), 3)
    expect(aged.strokes.map((item) => [item.id, item.row])).toEqual([
      ['front', 6],
      ['new', 6],
    ])
  })

  it('ages each stroke by its own number of passes', () => {
    const aged = ageStrokesBy(strokes, 2, (item) => (item.id === 'front' ? 3 : 0))
    expect(aged.strokes.map((item) => [item.id, item.row])).toEqual([
      ['front', 6],
      ['new', 2],
      ['faint', wallRow(stroke())],
    ])
    expect(aged.gone).toEqual([])
  })

  it('keeps everything when the piece does', () => {
    expect(ageStrokes(strokes, 0)).toEqual({ strokes, gone: [] })
  })
})

describe('PassCounter', () => {
  function transport() {
    const state = {
      state: 'playing',
      loop: { enabled: true },
      anchor: {} as object | null,
      iteration: 0,
      finished: false,
    }
    const read: PassTransport = {
      get state() {
        return state.state
      },
      get loop() {
        return state.loop
      },
      get anchor() {
        return state.anchor
      },
      position: () => ({ iteration: state.iteration, finished: state.finished }),
    }
    return { state, read }
  }

  it('counts each time the loop comes round while it plays on', () => {
    const { state, read } = transport()
    const counter = new PassCounter()
    expect(counter.read(read)).toBe(0)
    expect(counter.read(read)).toBe(0)
    state.iteration = 1
    expect(counter.read(read)).toBe(1)
    expect(counter.read(read)).toBe(0)
    // A page that slept through three passes hears of all three.
    state.iteration = 4
    expect(counter.read(read)).toBe(3)
  })

  it('does not take a move of the playhead for the loop coming round', () => {
    const { state, read } = transport()
    const counter = new PassCounter()
    counter.read(read)
    // A seek pins the timeline anew, under the next pass number.
    state.anchor = {}
    state.iteration = 1
    expect(counter.read(read)).toBe(0)
    state.iteration = 2
    expect(counter.read(read)).toBe(1)
  })

  it('counts a pass under a hand on the tape, which pins the timeline anew where it is', () => {
    const { state, read } = transport()
    const counter = new PassCounter()
    counter.read(read, 0)
    // A change of speed pins the transport again, on the pass it is in: the
    // run pass is the same one, so the wrap that follows is a pass of age.
    state.anchor = {}
    state.iteration = 1
    expect(counter.read(read, 0)).toBe(1)
    // A move of the playhead is a run of its own, under the next pass number.
    state.anchor = {}
    state.iteration = 2
    expect(counter.read(read, 2)).toBe(0)
    state.iteration = 3
    expect(counter.read(read, 2)).toBe(1)
  })

  it('counts nothing while stopped, and starts again from where play resumes', () => {
    const { state, read } = transport()
    const counter = new PassCounter()
    counter.read(read)
    state.state = 'paused'
    state.anchor = null
    state.iteration = 3
    expect(counter.read(read)).toBe(0)
    state.state = 'playing'
    state.anchor = {}
    state.iteration = 5
    expect(counter.read(read)).toBe(0)
    state.iteration = 6
    expect(counter.read(read)).toBe(1)
  })

  it('counts nothing with the loop off', () => {
    const { state, read } = transport()
    const counter = new PassCounter()
    state.loop = { enabled: false }
    counter.read(read)
    state.iteration = 1
    expect(counter.read(read)).toBe(0)
  })
})
