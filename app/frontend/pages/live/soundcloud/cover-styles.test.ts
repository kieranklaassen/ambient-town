import { describe, expect, it } from 'vitest'

import { LOOP_LENGTH_SEC, ROOM_ROWS } from '../timeline-model'
import { COVER_STYLES, COVER_STYLE_WORDS, coverScene, isCoverStyle, type CoverMark, type CoverStyle } from './cover-art'
import { GRAPHITE, look, piece, stroke } from './cover-testing'

const OTHERS = COVER_STYLES.filter((style) => style !== 'brush')
const COLOURS = [...GRAPHITE.brushes, GRAPHITE.ink]

type Kind<K extends CoverMark['kind']> = Extract<CoverMark, { kind: K }>

function marksOf(style: CoverStyle, of = piece(), variation = 0): CoverMark[] {
  return coverScene(of, look({ style, variation })).marks
}

function only<K extends CoverMark['kind']>(marks: readonly CoverMark[], kind: K): Kind<K>[] {
  return marks.filter((mark): mark is Kind<K> => mark.kind === kind)
}

/** The xs and the ys of a line's or a shape's points. */
function xs(points: readonly number[]): number[] {
  return points.filter((_, at) => at % 2 === 0)
}
function ys(points: readonly number[]): number[] {
  return points.filter((_, at) => at % 2 === 1)
}

const mean = (values: readonly number[]) => values.reduce((sum, value) => sum + value, 0) / values.length

/** One stroke alone on the field. */
const alone = (patch: Parameters<typeof stroke>[0] = {}) => piece({ strokes: [stroke(patch)] })

describe('the styles of the cover', () => {
  it('has eight, Brush first, each with a name and a line that says what it draws', () => {
    expect(COVER_STYLES).toHaveLength(8)
    expect(COVER_STYLES[0]).toBe('brush')
    for (const style of COVER_STYLES) {
      expect(COVER_STYLE_WORDS[style].label).toMatch(/^[A-Z][a-z]+$/)
      expect(COVER_STYLE_WORDS[style].info.length).toBeGreaterThan(40)
    }
    expect(new Set(COVER_STYLES.map((style) => COVER_STYLE_WORDS[style].label)).size).toBe(8)
    expect(isCoverStyle('rings')).toBe(true)
    expect(isCoverStyle('oils')).toBe(false)
    expect(isCoverStyle(3)).toBe(false)
  })

  it('draws Brush as bands and every other style as marks, never both', () => {
    expect(coverScene(piece(), look({ style: 'brush' })).marks).toEqual([])
    expect(coverScene(piece(), look({ style: 'brush' })).bands).toHaveLength(3)
    for (const style of OTHERS) {
      const scene = coverScene(piece(), look({ style }))
      expect(scene.bands, style).toEqual([])
      expect(scene.marks.length, style).toBeGreaterThan(0)
    }
  })

  it.each(OTHERS)('%s is the same picture for the same piece, and another for another variation or seed', (style) => {
    const marks = marksOf(style)
    expect(marksOf(style)).toEqual(marks)
    expect(marksOf(style, piece(), 1)).not.toEqual(marks)
    expect(marksOf(style, piece({ seed: 8 }))).not.toEqual(marks)
  })

  it.each(OTHERS)('%s draws in the colours of the sounds and the text colour, and in numbers a canvas can take', (style) => {
    for (const mark of marksOf(style)) {
      expect(COLOURS).toContain(mark.color)
      expect(mark.alpha).toBeGreaterThan(0)
      expect(mark.alpha).toBeLessThanOrEqual(1)
      const numbers = mark.kind === 'line' || mark.kind === 'shape' ? mark.points : [mark.x, mark.y, mark.r]
      expect(numbers.every(Number.isFinite)).toBe(true)
      if (mark.kind === 'dot' || mark.kind === 'pool') expect(mark.r).toBeGreaterThan(0)
      if (mark.kind === 'line') expect(mark.width).toBeGreaterThan(0)
      if (mark.kind === 'line' || mark.kind === 'shape') expect(mark.points.length % 2).toBe(0)
    }
  })

  it.each(OTHERS)('%s leaves a muted stroke off, as the export does', (style) => {
    const marks = marksOf(style, piece({ strokes: [stroke({ brush: 1 }), stroke({ brush: 2, muted: true, row: 16 })] }))
    expect(marks.some((mark) => mark.color === GRAPHITE.brushes[0])).toBe(true)
    expect(marks.some((mark) => mark.color === GRAPHITE.brushes[1])).toBe(false)
  })

  it.each(OTHERS)('%s draws the chords when there are no strokes', (style) => {
    const marks = marksOf(style, piece({ strokes: [], chords: ['Dm', 'G', 'Am', 'G'] }))
    expect(marks.filter((mark) => GRAPHITE.brushes.includes(mark.color)).length).toBeGreaterThan(0)
  })

  it.each(OTHERS)('%s puts no sound on a piece with nothing on it', (style) => {
    const marks = marksOf(style, piece({ strokes: [], chords: [] }))
    // Three styles have a frame of their own and keep it, in the text colour: the circles of the room, the lines
    // at rest, the screen at rest. The others draw nothing at all.
    expect(marks.length > 0, style).toBe(['rings', 'ridges', 'dots'].includes(style))
    for (const mark of marks) expect(mark.color).toBe(GRAPHITE.ink)
  })

  it.each(OTHERS)('%s draws a sound the theme has no colour for in the text colour', (style) => {
    // Brush 0 is no brush of the theme's.
    const marks = marksOf(style, piece({ strokes: [stroke({ brush: 0 }), stroke({ brush: 2, row: 15 })] }))
    expect(marks.length).toBeGreaterThan(0)
    for (const mark of marks) expect(COLOURS).toContain(mark.color)
  })

  it.each(OTHERS)('%s draws a piece whose levels cannot be counted without failing', (style) => {
    const uncounted = piece({ strokes: [stroke({ gainDb: Number.NaN }), stroke({ brush: 2, row: 15 })] })
    expect(() => marksOf(style, uncounted)).not.toThrow()
    for (const mark of marksOf(style, uncounted)) expect(typeof mark.color).toBe('string')
  })
})

/** One loud stroke of the first sound, and two of the second on the same rows at the same time, each a little quieter than it. */
const twoAgainstOne = () =>
  piece({
    strokes: [
      stroke({ brush: 1, gainDb: -3, row: 9, rows: 4 }),
      stroke({ brush: 2, gainDb: -6, row: 9, rows: 4 }),
      stroke({ brush: 2, gainDb: -6, row: 9, rows: 4 }),
    ],
  })

describe('Grains', () => {
  it('makes a cloud of dots around the stroke: on its rows, from where it comes in to where it has rung out', () => {
    const one = stroke({ startSec: 8, durationSec: 8, row: 10, rows: 2 })
    const dots = only(marksOf('grains', piece({ strokes: [one] })), 'dot')
    expect(dots.length).toBeGreaterThan(200)
    const middle = (10 + 1) / ROOM_ROWS
    // The cloud lies on the stroke's rows, a little off them by how far the band drifted.
    expect(Math.abs(mean(dots.map((dot) => dot.y)) - middle)).toBeLessThan(1.5 / ROOM_ROWS)
    const start = 8 / LOOP_LENGTH_SEC
    expect(Math.min(...dots.map((dot) => dot.x))).toBeGreaterThan(start - 2 / ROOM_ROWS)
    // Most of it is early in the stroke, where the sound is fullest.
    expect(mean(dots.map((dot) => dot.x))).toBeGreaterThan(start)
    expect(mean(dots.map((dot) => dot.x))).toBeLessThan(start + 8 / LOOP_LENGTH_SEC)
  })

  it('gives a louder stroke more grains, and a quiet one still a cloud', () => {
    const marks = marksOf(
      'grains',
      piece({ strokes: [stroke({ brush: 1, gainDb: 0 }), stroke({ brush: 2, gainDb: -20, row: 16 })] }),
    )
    const loud = marks.filter((mark) => mark.color === GRAPHITE.brushes[0]).length
    const quiet = marks.filter((mark) => mark.color === GRAPHITE.brushes[1]).length
    expect(loud).toBeGreaterThan(quiet * 1.5)
    expect(quiet).toBeGreaterThan(20)
  })

  it('is finer at the back of the room than in front', () => {
    const size = (row: number) => mean(only(marksOf('grains', alone({ row })), 'dot').map((dot) => dot.r))
    expect(size(ROOM_ROWS - 2)).toBeLessThan(size(0) * 0.8)
  })
})

describe('Haze', () => {
  it('is pools of the sound\'s colour along the stroke, wider at the back of the room', () => {
    const front = only(marksOf('haze', alone({ row: 0 })), 'pool')
    const back = only(marksOf('haze', alone({ row: ROOM_ROWS - 2 })), 'pool')
    expect(front.length).toBeGreaterThan(0)
    expect(front.every((pool) => pool.color === GRAPHITE.brushes[0])).toBe(true)
    expect(Math.max(...back.map((pool) => pool.r))).toBeGreaterThan(Math.max(...front.map((pool) => pool.r)))
    // In order along the loop.
    const along = front.map((pool) => pool.x)
    expect([...along].sort((a, b) => a - b)).toEqual(along)
  })

  it('is fuller where the sound is fullest than where it rings out', () => {
    const pools = only(marksOf('haze', alone({ durationSec: 16 })), 'pool')
    expect(pools.length).toBeGreaterThan(2)
    const strongest = pools.reduce((most, pool) => (pool.alpha > most.alpha ? pool : most))
    expect(strongest.alpha).toBeGreaterThan(pools[pools.length - 1].alpha)
  })

  it('has no more pools than can be painted in good time, however many strokes the piece has', () => {
    const long = (at: number) => stroke({ startSec: at % 8, durationSec: 22, row: at % 20, rows: 1, brush: 1 + (at % 6) })
    const some = marksOf('haze', piece({ strokes: Array.from({ length: 40 }, (_, at) => long(at)) }))
    const many = marksOf('haze', piece({ strokes: Array.from({ length: 400 }, (_, at) => long(at)) }))
    // Forty long strokes have all the pools they ask for; four hundred share what there is, one each at the least.
    expect(some.length).toBeGreaterThan(40 * 4)
    expect(some.length).toBeLessThanOrEqual(600)
    expect(many).toHaveLength(400)
    expect(marksOf('haze', piece({ strokes: Array.from({ length: 150 }, (_, at) => long(at)) })).length).toBeLessThanOrEqual(600)
  })
})

describe('Rings', () => {
  /** The stroke's own mark: the one filled shape in its colour. */
  const mark = (patch: Parameters<typeof stroke>[0]) => only(marksOf('rings', alone(patch)), 'shape')[0]
  const fromCentre = (points: readonly number[]) =>
    xs(points).map((x, at) => Math.hypot(x - 0.5, ys(points)[at] - 0.5))

  it('starts the loop at the top and goes round clockwise', () => {
    // A stroke over the first quarter of the loop lies in the top right quarter of the circle.
    const quarter = mark({ startSec: 0, durationSec: LOOP_LENGTH_SEC / 8, row: 4, rows: 2 })
    expect(mean(xs(quarter.points))).toBeGreaterThan(0.5)
    expect(mean(ys(quarter.points))).toBeLessThan(0.5)
    // One at the half of the loop lies at the bottom.
    const half = mark({ startSec: LOOP_LENGTH_SEC * 0.45, durationSec: LOOP_LENGTH_SEC / 16, row: 4, rows: 2 })
    expect(mean(ys(half.points))).toBeGreaterThan(0.5)
  })

  it('puts the front of the room at the rim and the back wall in the middle', () => {
    const front = mean(fromCentre(mark({ row: 0 }).points))
    const back = mean(fromCentre(mark({ row: ROOM_ROWS - 2 }).points))
    expect(front).toBeGreaterThan(0.35)
    expect(back).toBeLessThan(0.15)
    expect(Math.max(...fromCentre(mark({ row: 0 }).points))).toBeLessThan(0.5)
  })

  it('lets a sound that rings on past the end of the loop carry on over its start, once round at most', () => {
    const late = mark({ startSec: LOOP_LENGTH_SEC * 0.9, durationSec: LOOP_LENGTH_SEC * 0.1, row: 20, rows: 3 })
    // Its tail is past the top again, on the right.
    expect(Math.max(...xs(late.points))).toBeGreaterThan(0.5)
    expect(Math.min(...xs(late.points))).toBeLessThan(0.5)
    expect(late.points.every(Number.isFinite)).toBe(true)
  })

  it('marks the room with faint circles and each stroke with ripples either side of it', () => {
    const lines = only(marksOf('rings', alone({ row: 10 })), 'line')
    const guides = lines.filter((line) => line.color === GRAPHITE.ink)
    const ripples = lines.filter((line) => line.color === GRAPHITE.brushes[0])
    expect(guides.length).toBeGreaterThanOrEqual(4)
    expect(Math.max(...guides.map((line) => line.alpha))).toBeLessThan(0.15)
    expect(ripples.length).toBeGreaterThanOrEqual(2)
    expect(ripples.length % 2).toBe(0)
  })
})

describe('Ridges', () => {
  it('lifts the lines at the stroke\'s depth, in its colour, and leaves the others flat', () => {
    const marks = marksOf('ridges', alone({ row: 11, rows: 2 }))
    const lines = only(marks, 'line')
    expect(lines.length).toBeGreaterThan(20)
    const lifted = lines.filter((line) => line.color === GRAPHITE.brushes[0])
    const flat = lines.filter((line) => line.color === GRAPHITE.ink)
    expect(lifted.length).toBeGreaterThan(0)
    expect(flat.length).toBeGreaterThan(lifted.length)
    for (const line of flat) expect(Math.max(...ys(line.points)) - Math.min(...ys(line.points))).toBeLessThan(0.01)
    // The line through the stroke's middle is lifted most: its top is well above where it rests at the edges.
    const height = (line: Kind<'line'>) => ys(line.points)[ys(line.points).length - 1] - Math.min(...ys(line.points))
    expect(Math.max(...lifted.map(height))).toBeGreaterThan(0.04)
    // The lifted ones are the ones near the middle of the square, where row 11 is.
    for (const line of lifted) expect(Math.abs(ys(line.points)[0] - 0.5)).toBeLessThan(0.2)
  })

  it('fills under a lifted line lightly, so the ridges behind it show through', () => {
    const shapes = only(marksOf('ridges', alone()), 'shape')
    expect(shapes.length).toBeGreaterThan(0)
    for (const shape of shapes) expect(shape.alpha).toBeLessThan(0.25)
  })

  it('gives a line the colour of the sound that lifts it most, all its strokes counted together', () => {
    const lifted = only(marksOf('ridges', twoAgainstOne()), 'line').filter((line) => line.color !== GRAPHITE.ink)
    expect(lifted.length).toBeGreaterThan(0)
    // Either stroke of the second sound is quieter than the first sound's one; the two together are louder.
    const second = lifted.filter((line) => line.color === GRAPHITE.brushes[1])
    expect(second.length).toBeGreaterThan(lifted.length / 2)
  })

  it('keeps every line on the square however much plays at one depth', () => {
    const crowd = piece({ strokes: Array.from({ length: 8 }, (_, at) => stroke({ row: 0, rows: 3, brush: at + 1, startSec: at })) })
    for (const line of only(marksOf('ridges', crowd), 'line')) {
      expect(Math.min(...ys(line.points))).toBeGreaterThan(0)
      expect(Math.max(...ys(line.points))).toBeLessThan(1)
    }
  })
})

describe('Stream', () => {
  it('has a layer for each sound, the one in front on top', () => {
    const shapes = only(
      marksOf(
        'stream',
        piece({
          strokes: [
            stroke({ brush: 2, row: 18 }),
            stroke({ brush: 1, row: 2 }),
            // A second stroke of the first sound makes no layer of its own.
            stroke({ brush: 2, row: 16, startSec: 20 }),
          ],
        }),
      ),
      'shape',
    )
    expect(shapes.map((shape) => shape.color)).toEqual([GRAPHITE.brushes[0], GRAPHITE.brushes[1]])
    expect(mean(ys(shapes[0].points))).toBeLessThan(mean(ys(shapes[1].points)))
  })

  it('runs from edge to edge, swells where the piece plays and thins to a thread where it does not', () => {
    const [shape] = only(marksOf('stream', alone({ startSec: 8, durationSec: 8 })), 'shape')
    // It runs on past both sides, as thick as it is at the side, so its soft edge is never seen there.
    expect(Math.min(...xs(shape.points))).toBeLessThan(-0.1)
    expect(Math.max(...xs(shape.points))).toBeGreaterThan(1.1)
    expect(shape.points[1]).toBe(shape.points[3])
    // The outline is its upper edge left to right, then its lower edge back: the same x twice, top and bottom.
    const half = shape.points.length / 4
    const thick = (at: number) => ys(shape.points)[2 * half - 1 - at] - ys(shape.points)[at]
    const widths = Array.from({ length: half }, (_, at) => thick(at))
    expect(Math.max(...widths)).toBeGreaterThan(0.5)
    expect(Math.max(...widths)).toBeLessThan(0.7)
    // At the far end of the loop, long after the stroke, it is a thread.
    expect(widths[half - 1]).toBeLessThan(0.01)
    expect(widths[half - 1]).toBeGreaterThan(0)
    for (const y of ys(shape.points)) expect(y).toBeGreaterThan(0)
  })

  it('stays on the square, a little from its top and its bottom, wherever in the room the piece plays', () => {
    for (const row of [0, ROOM_ROWS - 3]) {
      const full = piece({ strokes: [1, 2, 3].map((brush) => stroke({ brush, row, rows: 3, startSec: 2 * brush, durationSec: 20 })) })
      for (const shape of only(marksOf('stream', full), 'shape')) {
        expect(Math.min(...ys(shape.points)), `row ${row}`).toBeGreaterThan(0.03)
        expect(Math.max(...ys(shape.points)), `row ${row}`).toBeLessThan(0.97)
      }
    }
    // The chords alone lie along the bottom of the room.
    for (const shape of only(marksOf('stream', piece({ strokes: [], chords: ['Dm', 'G', 'Am', 'G'] })), 'shape')) {
      expect(Math.max(...ys(shape.points))).toBeLessThan(0.97)
    }
  })

  it('is paint and not a chart: each layer is soft at its edge and short of solid', () => {
    for (const shape of only(marksOf('stream'), 'shape')) {
      expect(shape.soft).toBeGreaterThan(0.005)
      expect(shape.soft).toBeLessThan(0.03)
      expect(shape.alpha).toBeLessThan(0.9)
      expect(shape.alpha).toBeGreaterThan(0.6)
    }
    // The other styles' shapes keep their edge.
    for (const style of ['rings', 'ridges'] as const) {
      for (const shape of only(marksOf(style), 'shape')) expect(shape.soft).toBeUndefined()
    }
  })

  it('rises toward the front of the room and sinks toward the back', () => {
    const middle = (row: number) => mean(ys(only(marksOf('stream', alone({ row })), 'shape')[0].points))
    expect(middle(0)).toBeLessThan(middle(ROOM_ROWS - 2))
  })
})

describe('Dots', () => {
  it('is a screen of dots inside a margin, large where the piece is loud and at rest where it is silent', () => {
    const dots = only(marksOf('dots', alone({ startSec: 8, durationSec: 8, row: 10, rows: 4 })), 'dot')
    expect(dots.length).toBeGreaterThan(300)
    for (const dot of dots) {
      expect(dot.x).toBeGreaterThan(0.05)
      expect(dot.x).toBeLessThan(0.95)
      expect(dot.y).toBeGreaterThan(0.05)
      expect(dot.y).toBeLessThan(0.95)
    }
    const sounding = dots.filter((dot) => dot.color === GRAPHITE.brushes[0])
    const resting = dots.filter((dot) => dot.color === GRAPHITE.ink)
    expect(sounding.length).toBeGreaterThan(10)
    expect(resting.length).toBeGreaterThan(sounding.length)
    expect(Math.min(...sounding.map((dot) => dot.r))).toBeGreaterThan(resting[0].r)
    // The largest are on the stroke's rows.
    const largest = sounding.reduce((most, dot) => (dot.r > most.r ? dot : most))
    expect(Math.abs(largest.y - 12 / ROOM_ROWS)).toBeLessThan(4 / ROOM_ROWS)
    // No dot overlaps its neighbour: none is wider than the screen's pitch.
    const pitch = Math.min(
      ...dots.slice(1).map((dot) => Math.hypot(dot.x - dots[0].x, dot.y - dots[0].y)).filter((far) => far > 0),
    )
    expect(largest.r * 2).toBeLessThan(pitch)
  })

  it('takes the colour of the sound that is loudest at each place', () => {
    const dots = only(
      marksOf(
        'dots',
        piece({
          strokes: [
            stroke({ brush: 1, startSec: 0, durationSec: 8, row: 2, rows: 3 }),
            stroke({ brush: 2, startSec: 16, durationSec: 8, row: 18, rows: 3 }),
          ],
        }),
      ),
      'dot',
    )
    const first = dots.filter((dot) => dot.color === GRAPHITE.brushes[0])
    const second = dots.filter((dot) => dot.color === GRAPHITE.brushes[1])
    expect(mean(first.map((dot) => dot.y))).toBeLessThan(0.35)
    expect(mean(second.map((dot) => dot.y))).toBeGreaterThan(0.65)
    expect(mean(first.map((dot) => dot.x))).toBeLessThan(mean(second.map((dot) => dot.x)))
  })
})

describe('Dots, where two strokes of one sound play together', () => {
  it('counts them together: the dots are that sound\'s, though another has the loudest single stroke', () => {
    const sounding = only(marksOf('dots', twoAgainstOne()), 'dot').filter((dot) => dot.color !== GRAPHITE.ink)
    expect(sounding.length).toBeGreaterThan(10)
    const second = sounding.filter((dot) => dot.color === GRAPHITE.brushes[1])
    expect(second.length).toBeGreaterThan(sounding.length / 2)
  })
})

describe('Threads', () => {
  it('draws a bundle of fine lines for a stroke, more of them the louder it is', () => {
    const count = (gainDb: number) =>
      only(
        marksOf('threads', piece({ strokes: [stroke({ brush: 2, gainDb }), stroke({ brush: 1, row: 16, gainDb: 0 })] })),
        'line',
      ).filter((line) => line.color === GRAPHITE.brushes[1]).length
    expect(count(0)).toBeGreaterThan(count(-20))
    expect(count(-20)).toBeGreaterThanOrEqual(3)
  })

  it('ties the bundle where the stroke comes in and where it has rung out, and opens it between', () => {
    const lines = only(marksOf('threads', alone({ row: 10, rows: 4 })), 'line')
    const starts = lines.map((line) => line.points[1])
    const ends = lines.map((line) => line.points[line.points.length - 1])
    // Every line starts at one point and ends at one point.
    expect(Math.max(...starts) - Math.min(...starts)).toBeCloseTo(0)
    expect(Math.max(...ends) - Math.min(...ends)).toBeCloseTo(0)
    // Between them the lines are apart.
    const middles = lines.map((line) => line.points[Math.floor(line.points.length / 4) * 2 + 1])
    expect(Math.max(...middles) - Math.min(...middles)).toBeGreaterThan(0.02)
    for (const line of lines) expect(line.width).toBeLessThan(0.004)
  })
})
