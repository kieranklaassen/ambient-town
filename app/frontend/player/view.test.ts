// What the player draws when its frame has room: the marks worked out from
// the piece, and what is painted of them, on a surface that keeps what it
// was told. 120 BPM in four: a bar is 2 s, and a field of 4 bars is 8 s.

import { describe, expect, it } from 'vitest'

import { soundTrack } from '@/pages/live/perform'
import { ROOM_ROWS } from '@/pages/live/timeline-model'

import {
  OUT_ALPHA,
  PLAYER_PALETTE,
  fieldMarks,
  fieldSeconds,
  paintField,
  type DrawnPiece,
  type FieldFrame,
  type FieldMark,
  type FieldPalette,
} from './view'

type Stroke = DrawnPiece['strokes'][number]

function stroke(overrides: Partial<Stroke> = {}): Stroke {
  return { sampleId: 7, startSec: 2, durationSec: 4, row: 6, rows: 3, muted: false, ...overrides }
}

function piece(strokes: readonly Stroke[], overrides: Partial<DrawnPiece> = {}): DrawnPiece {
  return {
    strokes,
    sounds: [
      { sampleId: 7, colour: 2 },
      { sampleId: 8, colour: null },
    ],
    bars: 4,
    bpm: 120,
    ...overrides,
  }
}

/** One thing a surface was told to draw: what, in which colour and how strongly, and where. */
interface Drawn {
  what: 'clear' | 'rect' | 'round'
  fill: string
  alpha: number
  at: number[]
}

/** A surface that keeps what it was told, in order. */
function surface() {
  const drawn: Drawn[] = []
  let path: number[] | null = null
  const made = {
    fillStyle: '' as string | CanvasGradient | CanvasPattern,
    globalAlpha: 0.5,
    clearRect: (...at: number[]) => void drawn.push({ what: 'clear', fill: '', alpha: made.globalAlpha, at }),
    fillRect: (...at: number[]) =>
      void drawn.push({ what: 'rect', fill: String(made.fillStyle), alpha: made.globalAlpha, at }),
    beginPath: () => {
      path = null
    },
    roundRect: (x: number, y: number, w: number, h: number, radius?: unknown) => {
      path = [x, y, w, h, Number(radius)]
    },
    fill: () => {
      if (path) drawn.push({ what: 'round', fill: String(made.fillStyle), alpha: made.globalAlpha, at: path })
    },
  }
  return { surface: made, drawn }
}

const PALETTE: FieldPalette = {
  ground: 'ground',
  line: 'line',
  playhead: 'playhead',
  strokes: ['one', 'two', 'three', 'four', 'five', 'six', 'plain'],
}

function frame(overrides: Partial<FieldFrame> = {}): FieldFrame {
  return { width: 200, height: 100, playhead: null, out: new Set(), bars: 4, ...overrides }
}

function mark(overrides: Partial<FieldMark> = {}): FieldMark {
  return { x: 0.25, y: 0.5, w: 0.5, h: 0.25, colour: 2, track: soundTrack(7), ...overrides }
}

describe('how long the field is', () => {
  it('is its bars at its tempo, in seconds', () => {
    expect(fieldSeconds({ bars: 4, bpm: 120 })).toBe(8)
    expect(fieldSeconds({ bars: 8, bpm: 60 })).toBe(32)
  })
})

describe('the marks of a piece', () => {
  it('are its strokes, each where it is in the field from 0 to 1, with its sound’s colour and track', () => {
    expect(fieldMarks(piece([stroke(), stroke({ sampleId: 8, startSec: 0, durationSec: 8, row: 0, rows: 24 })]))).toEqual([
      { x: 0.25, y: 6 / ROOM_ROWS, w: 0.5, h: 3 / ROOM_ROWS, colour: 2, track: soundTrack(7) },
      { x: 0, y: 0, w: 1, h: 1, colour: null, track: soundTrack(8) },
    ])
  })

  it('leave out a stroke that is muted, one with no length, and one that starts at the field’s end or after', () => {
    const strokes = [
      stroke({ muted: true }),
      stroke({ durationSec: 0 }),
      stroke({ startSec: 8 }),
      stroke({ startSec: 12 }),
      stroke({ sampleId: 8 }),
    ]
    expect(fieldMarks(piece(strokes)).map((made) => made.track)).toEqual([soundTrack(8)])
  })

  it('cut a stroke that runs past the field’s end there', () => {
    const [past] = fieldMarks(piece([stroke({ startSec: 6, durationSec: 4 })]))
    expect([past.x, past.w]).toEqual([0.75, 0.25])
  })

  it('cut a stroke that begins before the field at its start, and keep only what is inside', () => {
    const [before, across] = fieldMarks(
      piece([stroke({ startSec: -2, durationSec: 4 }), stroke({ sampleId: 8, startSec: -2, durationSec: 12 })]),
    )
    expect([before.x, before.w]).toEqual([0, 0.25])
    // One that begins before it and ends after it fills it.
    expect([across.x, across.w]).toEqual([0, 1])
  })

  it('leave out a stroke that is wholly outside the field', () => {
    const strokes = [
      stroke({ startSec: -6, durationSec: 4 }),
      stroke({ startSec: -4, durationSec: 4 }),
      stroke({ startSec: 9, durationSec: 4 }),
      stroke({ sampleId: 8, startSec: -4, durationSec: 5 }),
    ]
    expect(fieldMarks(piece(strokes)).map((made) => [made.track, made.x, made.w])).toEqual([[soundTrack(8), 0, 0.125]])
  })

  it('are a row high at least, and no lower than the room goes', () => {
    const [thin, low] = fieldMarks(piece([stroke({ rows: 0 }), stroke({ row: 22, rows: 6 })]))
    expect(thin.h).toBe(1 / ROOM_ROWS)
    expect(low.y).toBe(22 / ROOM_ROWS)
    expect(low.y + low.h).toBeCloseTo(1)
  })

  it('have no colour for a sound the piece does not list', () => {
    expect(fieldMarks(piece([stroke({ sampleId: 9 })]))[0]).toMatchObject({ colour: null, track: soundTrack(9) })
  })

  it('are none in a field with no length', () => {
    expect(fieldMarks(piece([stroke()], { bars: 0 }))).toEqual([])
    expect(fieldMarks(piece([stroke()], { bpm: Number.NaN }))).toEqual([])
  })
})

describe('painting the field', () => {
  it('clears the canvas, lays the ground and draws a line at every bar but the first', () => {
    const { surface: canvas, drawn } = surface()
    paintField(canvas, [], frame(), PALETTE)
    expect(drawn).toEqual([
      { what: 'clear', fill: '', alpha: 1, at: [0, 0, 200, 100] },
      { what: 'rect', fill: 'ground', alpha: 1, at: [0, 0, 200, 100] },
      { what: 'rect', fill: 'line', alpha: 1, at: [50, 0, 1, 100] },
      { what: 'rect', fill: 'line', alpha: 1, at: [100, 0, 1, 100] },
      { what: 'rect', fill: 'line', alpha: 1, at: [150, 0, 1, 100] },
    ])
    expect(canvas.globalAlpha).toBe(1)
  })

  it('draws each mark as a rounded box in its sound’s colour, a little short of its room', () => {
    const { surface: canvas, drawn } = surface()
    paintField(canvas, [mark()], frame({ bars: 1 }), PALETTE)
    expect(drawn.filter((entry) => entry.what === 'round')).toEqual([
      { what: 'round', fill: 'two', alpha: 0.9, at: [50, 50, 99, 24, 3] },
    ])
  })

  it('draws a sound that is out faint, and the rest as they are', () => {
    const { surface: canvas, drawn } = surface()
    const marks = [mark(), mark({ track: soundTrack(8), colour: 1 })]
    paintField(canvas, marks, frame({ out: new Set([soundTrack(8)]) }), PALETTE)
    expect(drawn.filter((entry) => entry.what === 'round').map((entry) => [entry.fill, entry.alpha])).toEqual([
      ['two', 0.9],
      ['one', OUT_ALPHA],
    ])
    // What is drawn after them is drawn in full again.
    expect(canvas.globalAlpha).toBe(1)
  })

  it('goes round the six colours, and has one for a sound with none', () => {
    const { surface: canvas, drawn } = surface()
    const marks = [1, 6, 7, 12, null].map((colour) => mark({ colour }))
    paintField(canvas, marks, frame(), PALETTE)
    expect(drawn.filter((entry) => entry.what === 'round').map((entry) => entry.fill)).toEqual([
      'one',
      'six',
      'one',
      'six',
      'plain',
    ])
  })

  it('keeps a mark too small to see two dots wide and high, with corners to fit', () => {
    const { surface: canvas, drawn } = surface()
    paintField(canvas, [mark({ w: 0.001, h: 0.001 })], frame(), PALETTE)
    expect(drawn.find((entry) => entry.what === 'round')?.at).toEqual([50, 50, 2, 2, 1])
  })

  it('draws a mark square in a browser that has no rounded rectangle', () => {
    const { surface: canvas, drawn } = surface()
    Reflect.deleteProperty(canvas, 'roundRect')
    paintField(canvas, [mark({ w: 0.001, h: 0.001 })], frame({ bars: 1 }), PALETTE)
    expect(drawn.some((entry) => entry.what === 'round')).toBe(false)
    expect(drawn.at(-1)).toMatchObject({ what: 'rect', fill: 'two', alpha: 0.9, at: [50, 50, 2, 2] })
  })

  it('draws the playhead last while the piece plays, from the first dot to the last', () => {
    const { surface: canvas, drawn } = surface()
    paintField(canvas, [mark()], frame({ playhead: 0.5 }), PALETTE)
    expect(drawn.at(-1)).toEqual({ what: 'rect', fill: 'playhead', alpha: 1, at: [100, 0, 1, 100] })
    paintField(canvas, [], frame({ playhead: 1 }), PALETTE)
    expect(drawn.at(-1)?.at).toEqual([199, 0, 1, 100])
    paintField(canvas, [], frame({ playhead: 0 }), PALETTE)
    expect(drawn.at(-1)?.at).toEqual([0, 0, 1, 100])
  })

  it('draws no playhead while the piece stands still', () => {
    const { surface: canvas, drawn } = surface()
    paintField(canvas, [mark()], frame(), PALETTE)
    expect(drawn.some((entry) => entry.fill === 'playhead')).toBe(false)
  })

  it('paints in the player’s own colours unless given others', () => {
    const { surface: canvas, drawn } = surface()
    paintField(canvas, [mark({ colour: null })], frame({ playhead: 0.5 }))
    expect(PLAYER_PALETTE.strokes).toHaveLength(7)
    expect(drawn[1].fill).toBe(PLAYER_PALETTE.ground)
    expect(drawn.find((entry) => entry.what === 'round')?.fill).toBe(PLAYER_PALETTE.strokes[6])
    expect(drawn.at(-1)?.fill).toBe(PLAYER_PALETTE.playhead)
  })
})
