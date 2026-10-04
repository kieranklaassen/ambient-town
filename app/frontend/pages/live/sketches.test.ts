import { describe, expect, it, vi } from 'vitest'

import {
  MAX_SKETCHES,
  SKETCH_LEVEL_POINTS,
  SKETCH_WORDS_MAX,
  Sketches,
  createSketchTrace,
  drawnSketch,
  levelAt,
  levelsCut,
  sketchKind,
  sketchLength,
  sketchOnField,
  sketchPlace,
  sketchShape,
  sketchStroke,
  traceSketch,
  type DrawnSketch,
  type SketchTrace,
} from './sketches'
import { MAX_STROKE_ROWS, ROOM_ROWS, ROW_PX, type AutomationPoint } from './timeline-model'

const FLAT: DrawnSketch = { startSec: 4, durationSec: 4, row: 2, rows: 2, levels: [] }

/** A trace of a pointer that passed through these places: seconds along the loop, px down the field. */
function traced(points: readonly (readonly [number, number])[], stepSec = 0.05): SketchTrace {
  const trace = createSketchTrace(stepSec)
  for (const [sec, y] of points) traceSketch(trace, sec, y)
  return trace
}

describe('Sketches', () => {
  it('holds a sketch with its question open, under the id its stroke will have', () => {
    const sketches = new Sketches()
    const heard = vi.fn()
    sketches.onChange(heard)
    const sketch = sketches.add(FLAT)
    expect(sketch).toMatchObject({ ...FLAT, words: '', state: 'asking', note: null, by: 'You' })
    expect(sketch?.id).toMatch(/\S/)
    expect(sketches.snapshot.open).toEqual([sketch])
    expect(sketches.find(sketch!.id)).toBe(sketch)
    expect(heard).toHaveBeenCalledTimes(1)
  })

  it('takes a sketch through its words, its making and back, and hands a new snapshot each time', () => {
    const sketches = new Sketches()
    const { id } = sketches.add(FLAT)!
    const before = sketches.snapshot

    expect(sketches.ask(id, '  a distant bell  ')).toBe(true)
    expect(sketches.find(id)).toMatchObject({ words: 'a distant bell', state: 'waiting', note: null })
    expect(sketches.snapshot).not.toBe(before)
    // It has its words: asking again changes nothing until it is back.
    expect(sketches.ask(id, 'something else')).toBe(false)
    expect(sketches.find(id)?.words).toBe('a distant bell')

    sketches.making(id, 'Thinking')
    expect(sketches.find(id)).toMatchObject({ state: 'making', note: 'Thinking' })
    const making = sketches.snapshot
    sketches.making(id, 'Thinking')
    // The same step said twice is no change, so nothing is drawn again for it.
    expect(sketches.snapshot).toBe(making)

    sketches.failed(id, 'The agent answered without making anything.')
    expect(sketches.find(id)).toMatchObject({
      state: 'failed',
      note: 'The agent answered without making anything.',
      words: 'a distant bell',
    })
    // Failed, it asks again.
    expect(sketches.ask(id, 'a nearer bell')).toBe(true)
    sketches.back(id)
    expect(sketches.find(id)).toMatchObject({ state: 'asking', note: null, words: 'a nearer bell' })
  })

  it('keeps the words within what a question takes', () => {
    const sketches = new Sketches()
    const { id } = sketches.add(FLAT, 'Claude Code', 'x'.repeat(SKETCH_WORDS_MAX + 40))!
    expect(sketches.find(id)?.words).toHaveLength(SKETCH_WORDS_MAX)
    expect(sketches.find(id)?.by).toBe('Claude Code')
  })

  it('takes sketches off the field and hands them back', () => {
    const sketches = new Sketches()
    const one = sketches.add(FLAT)!
    const two = sketches.add({ ...FLAT, startSec: 12 })!
    expect(sketches.take([one.id, 'not-a-sketch'])).toEqual([one])
    expect(sketches.snapshot.open).toEqual([two])
    const after = sketches.snapshot
    // Nothing named is on the field: nothing changed.
    expect(sketches.take([one.id])).toEqual([])
    expect(sketches.snapshot).toBe(after)
  })

  it('holds only so many from an agent at once, and never turns the person\'s own away', () => {
    const sketches = new Sketches()
    for (let index = 0; index < MAX_SKETCHES; index += 1) expect(sketches.add(FLAT, 'Claude Code')).not.toBeNull()
    expect(sketches.room).toBe(0)
    expect(sketches.add(FLAT, 'Claude Code')).toBeNull()
    expect(sketches.snapshot.open).toHaveLength(MAX_SKETCHES)
    // What the person draws stays where they drew it: it would vanish with no word of why.
    expect(sketches.add(FLAT)).toMatchObject({ by: 'You', state: 'asking' })
    expect(sketches.snapshot.open).toHaveLength(MAX_SKETCHES + 1)
    expect(sketches.room).toBe(0)
  })

  it('keeps a sketch on its beats when the tempo changes', () => {
    const sketches = new Sketches()
    // Bar 3 for two bars at 120 bpm: 4 s in, 4 s long.
    const { id } = sketches.add(FLAT)!
    sketches.tempoChanged(120, 60)
    expect(sketches.find(id)).toMatchObject({ startSec: 8, durationSec: 8 })
    sketches.tempoChanged(60, 120)
    expect(sketches.find(id)).toMatchObject({ startSec: 4, durationSec: 4 })
    const same = sketches.snapshot
    sketches.tempoChanged(120, 120)
    expect(sketches.snapshot).toBe(same)
  })
})

describe('drawnSketch', () => {
  const span = { startSec: 2, durationSec: 4 }

  it('makes a drag that keeps to one height a level sound, two rows around the pointer', () => {
    // Along row 5, wandering three px.
    const drawn = drawnSketch(traced([[2, 5.5 * ROW_PX], [4, 5.5 * ROW_PX + 3], [6, 5.5 * ROW_PX - 1]]), span)
    expect(drawn).toEqual({ ...span, row: 5, rows: 2, levels: [] })
  })

  it('makes a click a level sound too', () => {
    expect(drawnSketch(traced([[2, 3.5 * ROW_PX]]), span)).toEqual({ ...span, row: 3, rows: 2, levels: [] })
    // And one drawn with no trace at all sits at the top.
    expect(drawnSketch(createSketchTrace(0.05), span)).toEqual({ ...span, row: 0, rows: 2, levels: [] })
  })

  it('reads a line that rises as a swell: full at its highest point, the foot of the box silence', () => {
    // From the foot of row 7 up to the top of row 5: three rows.
    const drawn = drawnSketch(traced([[2, 8 * ROW_PX - 1], [4, 6.5 * ROW_PX], [6, 5 * ROW_PX]]), span)
    expect(drawn).toMatchObject({ ...span, row: 5, rows: 3 })
    expect(drawn.levels[0]).toEqual([0, 0.02])
    expect(drawn.levels[drawn.levels.length - 1]).toEqual([1, 1])
    expect(sketchShape(drawn.levels)).toBe('swells')
  })

  it('fits the box around the line: never under two rows, never over the tallest stroke', () => {
    // A line that moves 12 px: a line, in a box of the smallest size.
    const small = drawnSketch(traced([[2, 100], [6, 112]]), span)
    expect(small.rows).toBe(2)
    expect(small.levels.length).toBeGreaterThanOrEqual(2)
    // A line that falls ten rows: the box is the tallest a stroke gets, from the line's top.
    const tall = drawnSketch(traced([[2, 2 * ROW_PX], [6, 12 * ROW_PX]]), span)
    expect(tall).toMatchObject({ row: 2, rows: MAX_STROKE_ROWS })
    // What was drawn under the foot of the box is silence.
    expect(tall.levels[tall.levels.length - 1]).toEqual([1, 0])
    expect(tall.levels[0]).toEqual([0, 1])
  })

  it('keeps the box inside the room', () => {
    const low = drawnSketch(traced([[2, (ROOM_ROWS - 1) * ROW_PX], [6, ROOM_ROWS * ROW_PX - 1]]), span)
    expect(low.row + low.rows).toBeLessThanOrEqual(ROOM_ROWS)
  })

  it('runs the line from the start of the sketch to its end, whichever way it was drawn', () => {
    // Drawn right to left, and begun before the span was snapped to.
    const drawn = drawnSketch(traced([[6.3, 100], [4, 140], [1.8, 160]]), span)
    expect(drawn.levels[0][0]).toBe(0)
    expect(drawn.levels[drawn.levels.length - 1][0]).toBe(1)
    // Its left end is where the pointer ended up: low.
    expect(drawn.levels[0][1]).toBeLessThan(drawn.levels[drawn.levels.length - 1][1])
    expect(sketchShape(drawn.levels)).toBe('swells')
    // Where it began counts though it lies outside the span: the top of the box is that height.
    expect(drawn.row).toBe(Math.floor(100 / ROW_PX))
  })

  it('draws a place again when the pointer goes back over it', () => {
    // Across at one height, back to the middle and lower, and out to the end again.
    const trace = traced([[2, 100], [4, 100], [6, 100]])
    traceSketch(trace, 4, 160)
    traceSketch(trace, 6, 100)
    const drawn = drawnSketch(trace, span)
    expect(sketchShape(drawn.levels)).toBe('dips')
  })

  it('draws again all that a fast pointer passes over, not only the places it is seen at', () => {
    // Across at one height, step by step; then back in one move and across again in one move, lower.
    const trace = traced([[2, 100], [3, 100], [4, 100], [5, 100], [6, 100]])
    traceSketch(trace, 2, 160)
    traceSketch(trace, 6, 160)
    // Nothing of the first pass is left standing between the two: a level sound, where the pointer was last.
    expect(drawnSketch(trace, span)).toEqual({ ...span, row: 8, rows: 2, levels: [] })
  })

  it('ends where the pointer came back to, not where it had been further out', () => {
    // Out to 10 s and up to row 5, then back to 6 s and down again: the sketch ends at 6 s.
    const trace = traced([[2, 300], [4, 260], [6, 220], [8, 180], [10, 100]])
    traceSketch(trace, 8, 280)
    traceSketch(trace, 6, 300)
    const drawn = drawnSketch(trace, span)
    // The box is around the line that is in it, and the line ends as low as the pointer did.
    expect(drawn).toMatchObject({ ...span, row: 13, rows: 3 })
    expect(drawn.levels).toEqual([[0, 0.33], [0.5, 1], [1, 0.33]])
    // The same drawn the other way: out to the left past its start and back.
    const back = traced([[10, 300], [8, 260], [6, 220], [4, 180], [2, 100]])
    traceSketch(back, 4, 280)
    traceSketch(back, 6, 300)
    expect(drawnSketch(back, { startSec: 6, durationSec: 4 })).toMatchObject({ row: 13, rows: 3, levels: [[0, 0.33], [0.5, 1], [1, 0.33]] })
    // And the same in one move: a pointer seen at 10 s and next at 6 s leaves nothing of where it had been.
    const fast = traced([[2, 300], [4, 260], [6, 220], [8, 180], [10, 100]])
    traceSketch(fast, 6, 300)
    expect(drawnSketch(fast, span)).toMatchObject({ ...span, row: 13, rows: 3, levels: [[0, 0.33], [0.5, 1], [1, 0.33]] })
  })

  it('ends where the pointer came back to in one move, short of the snapped end', () => {
    // Out to 10 s and up to row 5, then seen next at 5 s and low: nothing between was seen on the way back.
    const trace = traced([[2, 300], [4, 260], [6, 220], [8, 180], [10, 100]])
    traceSketch(trace, 5, 300)
    // The far point is where the pointer had been: it is neither the top of the box nor the line's end.
    const drawn = drawnSketch(trace, span)
    expect(drawn).toMatchObject({ ...span, row: 13, rows: 3 })
    expect(drawn.levels).toEqual([[0, 0.33], [0.5, 1], [1, 0.33]])
    // And the other way: out to the left past its start, and back in one move.
    const back = traced([[10, 300], [8, 260], [6, 220], [4, 180], [2, 100]])
    traceSketch(back, 7, 300)
    expect(drawnSketch(back, { startSec: 6, durationSec: 4 })).toMatchObject({ row: 13, rows: 3, levels: [[0, 0.33], [0.5, 1], [1, 0.33]] })
  })

  it('keeps no more points than a level line should have', () => {
    const wobble: [number, number][] = []
    for (let step = 0; step <= 200; step += 1) wobble.push([2 + step * 0.02, 100 + 30 * Math.sin(step / 3)])
    const drawn = drawnSketch(traced(wobble, 0.02), span)
    expect(drawn.levels.length).toBeLessThanOrEqual(SKETCH_LEVEL_POINTS)
    expect(drawn.levels.length).toBeGreaterThan(4)
    // More turns than it may keep points: it is read more coarsely, and still wavers.
    expect(sketchShape(drawn.levels)).toBe('wavers')
    // In order, and inside what a level line holds.
    for (let index = 1; index < drawn.levels.length; index += 1) {
      expect(drawn.levels[index][0]).toBeGreaterThanOrEqual(drawn.levels[index - 1][0])
    }
    for (const [t, value] of drawn.levels) {
      expect(t).toBeGreaterThanOrEqual(0)
      expect(t).toBeLessThanOrEqual(1)
      expect(value).toBeGreaterThanOrEqual(0)
      expect(value).toBeLessThanOrEqual(1)
    }
  })

  it('follows the height of the rows, which follows the pane', () => {
    // The same drag on rows half as tall covers twice the rows.
    const drawn = drawnSketch(traced([[2, 40], [6, 79]]), span, 10)
    expect(drawn).toMatchObject({ row: 4, rows: 4 })
  })
})

describe('reading a level line', () => {
  const swell: AutomationPoint[] = [[0, 0.2], [0.5, 1], [1, 0.4]]

  it('says the level at a place along it', () => {
    expect(levelAt([], 0.3)).toBe(1)
    expect(levelAt(swell, 0)).toBe(0.2)
    expect(levelAt(swell, 0.25)).toBeCloseTo(0.6)
    expect(levelAt(swell, 0.75)).toBeCloseTo(0.7)
    expect(levelAt(swell, 2)).toBe(0.4)
  })

  it('cuts a line to the part drawn over a shorter stroke', () => {
    expect(levelsCut(swell, 1)).toEqual(swell)
    expect(levelsCut([], 0.5)).toEqual([])
    expect(levelsCut(swell, 0.5)).toEqual([[0, 0.2], [1, 1]])
    expect(levelsCut(swell, 0.25)).toEqual([[0, 0.2], [1, 0.6]])
    expect(levelsCut(swell, 0)).toEqual([])
  })

  it('names the shape of a line in a word or two', () => {
    expect(sketchShape([])).toBe('steady')
    expect(sketchShape([[0, 0.9], [1, 1]])).toBe('steady')
    expect(sketchShape([[0, 0.1], [1, 1]])).toBe('swells')
    expect(sketchShape([[0, 1], [1, 0.1]])).toBe('fades')
    expect(sketchShape(swell)).toBe('swells and fades')
    expect(sketchShape([[0, 1], [0.5, 0.2], [1, 0.9]])).toBe('dips')
    expect(sketchShape([[0, 0.2], [0.25, 1], [0.5, 0.2], [0.75, 1], [1, 0.2]])).toBe('wavers')
  })
})

describe('sketchOnField', () => {
  const drawn: DrawnSketch = { startSec: 4, durationSec: 8, row: 2, rows: 3, levels: [[0, 0], [1, 1]] }

  it('is the sketch itself while the piece reaches its end', () => {
    expect(sketchOnField(drawn, 32)).toBe(drawn)
    expect(sketchOnField(drawn, 12)).toBe(drawn)
  })

  it('cuts it at the end of a shorter piece, with the line drawn up to there', () => {
    expect(sketchOnField(drawn, 8)).toEqual({ ...drawn, durationSec: 4, levels: [[0, 0], [1, 0.5]] })
    // One with no line is cut all the same.
    expect(sketchOnField(FLAT, 6)).toEqual({ ...FLAT, durationSec: 2 })
  })

  it('is not on the field when it starts at the end or past it', () => {
    expect(sketchOnField(drawn, 4)).toBeNull()
    expect(sketchOnField(drawn, 2)).toBeNull()
  })

  it('loses nothing: the sketch is as it was drawn for a piece that is long again', () => {
    sketchOnField(drawn, 8)
    expect(drawn).toEqual({ startSec: 4, durationSec: 8, row: 2, rows: 3, levels: [[0, 0], [1, 1]] })
  })
})

describe('reading a sketch back', () => {
  it('says a length in bars and beats at the tempo of the piece', () => {
    expect(sketchLength(4, 120)).toBe('2 bars')
    expect(sketchLength(2, 120)).toBe('1 bar')
    expect(sketchLength(3, 120)).toBe('1 bar 2 beats')
    expect(sketchLength(0.5, 120)).toBe('1 beat')
    expect(sketchLength(1.5, 120)).toBe('3 beats')
    expect(sketchLength(0.25, 120)).toBe('half a beat')
    // The same seconds are half as many beats at half the tempo.
    expect(sketchLength(4, 60)).toBe('1 bar')
  })

  it('says a place as the ruler counts it', () => {
    expect(sketchPlace(0, 120)).toBe('bar 1')
    expect(sketchPlace(4, 120)).toBe('bar 3')
    expect(sketchPlace(4.5, 120)).toBe('bar 3 beat 2')
    expect(sketchPlace(4, 60)).toBe('bar 2')
  })
})

describe('sketchKind', () => {
  const long: DrawnSketch = { startSec: 0, durationSec: 16, row: 0, rows: 2, levels: [] }
  const short: DrawnSketch = { ...long, durationSec: 0.5 }

  it('takes the kind the words name', () => {
    expect(sketchKind('a distant bell', long, 120)).toBe('oneshot')
    expect(sketchKind('Rain on a roof', short, 120)).toBe('texture')
    expect(sketchKind('a slow melody', long, 120)).toBe('melodic')
    expect(sketchKind('low drone', short, 120)).toBe('drone')
    expect(sketchKind('warm strings', short, 120)).toBe('pad')
    // A word inside another names nothing: "notebook" is no note.
    expect(sketchKind('notebook', long, 120)).toBe('drone')
  })

  it('takes a kind named in the plural, where no word names one as it stands', () => {
    expect(sketchKind('distant bells', long, 120)).toBe('oneshot')
    expect(sketchKind('Two drones', short, 120)).toBe('drone')
    expect(sketchKind('pads', short, 120)).toBe('pad')
    // A word that names a kind as it stands has the say: wind chimes are weather, and "notes" is a phrase.
    expect(sketchKind('wind chimes', long, 120)).toBe('texture')
    expect(sketchKind('a few notes', long, 120)).toBe('melodic')
    // A word that only ends in s is no plural: "glass" names nothing, and the shape decides.
    expect(sketchKind('glass', long, 120)).toBe('drone')
  })

  it('takes no part of a word for a word, in any script', () => {
    // "pingüino" is no ping and "détone" no tone: the shape decides.
    expect(sketchKind('pingüino', long, 120)).toBe('drone')
    expect(sketchKind('détone', short, 120)).toBe('oneshot')
    expect(sketchKind('de\u0301tone', short, 120)).toBe('oneshot')
    // Words of another language that name nothing here, numbers and marks: the shape decides, and nothing throws.
    expect(sketchKind('雨の音 808 !!! ¿?', long, 120)).toBe('drone')
  })

  it('goes by the shape where the words name none', () => {
    expect(sketchKind('', short, 120)).toBe('oneshot')
    expect(sketchKind('something blue', long, 120)).toBe('drone')
    expect(sketchKind('', { ...long, durationSec: 4, levels: [[0, 0.1], [1, 1]] }, 120)).toBe('pad')
    expect(sketchKind('', { ...long, levels: [[0, 0.2], [0.25, 1], [0.5, 0.2], [0.75, 1], [1, 0.2]] }, 120)).toBe('melodic')
  })
})

describe('sketchStroke', () => {
  const sketches = new Sketches()
  const sketch = sketches.add({ startSec: 4, durationSec: 4, row: 3, rows: 3, levels: [[0, 0.2], [0.5, 1], [1, 0.4]] })!
  const sound = { id: 7, name: 'Far bell', url: '/sounds/7.wav' }

  it('is the stroke of the sound where the sketch was drawn, with the line as its level', () => {
    const stroke = sketchStroke(sketch, { ...sound, durationSec: 4 })
    expect(stroke).toMatchObject({
      id: sketch.id,
      sampleId: 7,
      name: 'Far bell',
      url: '/sounds/7.wav',
      startSec: 4,
      durationSec: 4,
      sourceDurationSec: 4,
      row: 3,
      rows: 3,
      fixedLength: true,
      automation: [[0, 0.2], [0.5, 1], [1, 0.4]],
    })
  })

  it('runs as long as the sketch when the sound comes round or is longer', () => {
    expect(sketchStroke(sketch, { ...sound, durationSec: 2 }).durationSec).toBe(4)
    expect(sketchStroke(sketch, { ...sound, durationSec: 9, ends: true }).durationSec).toBe(4)
    expect(sketchStroke(sketch, sound).durationSec).toBe(4)
  })

  it('ends with a sound that ends before the sketch does, and keeps the line drawn over it', () => {
    const stroke = sketchStroke(sketch, { ...sound, durationSec: 2, ends: true })
    expect(stroke).toMatchObject({ startSec: 4, durationSec: 2, automation: [[0, 0.2], [1, 1]] })
  })
})
