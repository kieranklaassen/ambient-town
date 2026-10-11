// The styles of the cover: ways to draw the same piece. Each takes the piece's
// bands (every stroke where it sits in time and in the room, in its sound's
// colour, as heavy as it is loud; `cover-art.ts` places them) and says what
// it makes of them as marks: dots, soft pools, lines and filled shapes, in
// fractions of the square's side. Brush is not here: it paints the bands as
// they are.
//
// Every style reads a band's shape along the loop from `cover-band.ts`, and
// keeps to the same two axes unless it says otherwise: across is the loop,
// down is the room. What a style leaves to chance it draws from the piece's
// seed and the variation, by name, so the same piece is the same picture.

import { COVER_SIZE } from './track-text'
import type { CoverBand, CoverMark } from './cover-art'
import { bandFullness, bandMiddle, bandSpan } from './cover-band'

/** The styles, in the order the panel shows them. The first is the one a piece starts in. */
export const COVER_STYLES = ['brush', 'grains', 'haze', 'rings', 'ridges', 'stream', 'dots', 'threads'] as const
export type CoverStyle = (typeof COVER_STYLES)[number]

/** What each style is called, and what it draws, as the info view says it. */
export const COVER_STYLE_WORDS: Record<CoverStyle, { label: string; info: string }> = {
  brush: {
    label: 'Brush',
    info: 'Each stroke is one mark of a wide, soft brush where it sits in time and in the room: fullest early, thinning out as the sound rings on.',
  },
  grains: {
    label: 'Grains',
    info: 'Each stroke is a cloud of grains: thick where the sound is fullest, scattered as it rings on, and finer the further back in the room it is.',
  },
  haze: {
    label: 'Haze',
    info: 'Each stroke is a pool of its colour with no edge, so sounds that play together run into one another.',
  },
  rings: {
    label: 'Rings',
    info: 'The loop is a circle: time goes round from the top, the front of the room is the rim and the back wall the middle. A sound that rings on past the end of the loop carries on over its start.',
  },
  ridges: {
    label: 'Ridges',
    info: 'Lines across the square, one for each depth of the room, each lifted where a sound plays at that depth.',
  },
  stream: {
    label: 'Stream',
    info: 'One band across the square with a layer for each sound: it swells where the piece is full, thins to a thread where it is quiet, and rises and sinks with how far back the sounds are.',
  },
  dots: {
    label: 'Dots',
    info: 'A screen of dots: each is as large as the piece is loud at its place, in the colour of the sound that is loudest there.',
  },
  threads: {
    label: 'Threads',
    info: 'Each stroke is a bundle of fine lines, tied where it starts and where it has rung out, with more lines the louder it is.',
  },
}

export function isCoverStyle(value: unknown): value is CoverStyle {
  return typeof value === 'string' && (COVER_STYLES as readonly string[]).includes(value)
}

/** Draws for one thing left to chance, named for what it decides. */
export type CoverDraws = (...parts: (string | number)[]) => () => number

/** What a style is handed beside the bands. */
export interface StyleLook {
  draws: CoverDraws
  /** The text colour, for the little a style draws that is no sound's: a guide, an empty dot. */
  ink: string
}

type StyleMarks = (bands: readonly CoverBand[], look: StyleLook) => CoverMark[]

/** The thinnest mark: a pixel of the full-size cover. */
const HAIR = 1 / COVER_SIZE

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value))
}

/** A draw from the bell curve around 0, most of them within 1 either way. */
function bell(random: () => number): number {
  return Math.sqrt(-2 * Math.log(1 - random())) * Math.cos(2 * Math.PI * random())
}

/**
 * The sounds of a piece as the cover can tell them apart: the bands of one
 * colour are one sound. `of` says which sound each band is of, by its place
 * in `colors`.
 */
function soundsOf(bands: readonly CoverBand[]): { colors: string[]; of: number[] } {
  const colors: string[] = []
  const of = bands.map((band) => {
    const known = colors.indexOf(band.color)
    return known < 0 ? colors.push(band.color) - 1 : known
  })
  return { colors, of }
}

/** Where the greatest of some numbers is; the first place when none is greater than another. */
function greatest(values: readonly number[]): number {
  let most = 0
  values.forEach((value, at) => {
    if (value > values[most]) most = at
  })
  return most
}

/** How much of a band is heard at a depth of the room: all of it on its own rows, less the further off. */
function atDepth(band: CoverBand, depth: number, reach: number): number {
  const off = Math.max(0, Math.abs(depth - bandMiddle(band)) - band.height / 2)
  return Math.exp(-((off / reach) ** 2))
}

// Grains ---------------------------------------------------------------------------

/** How many grains a whole cover has, shared out by how much each band covers and how loud it is. */
const GRAINS = 12000
/** The fewest a band gets, so a short quiet stroke is still a cloud and not three specks. */
const GRAINS_LEAST = 60
/** A grain's radius, from the finest to the coarsest. */
const GRAIN_FINE = 0.0011
const GRAIN_COARSE = 0.0062
/** One grain in this many is the text colour's: a glint. */
const GLINTS = 16

const grains: StyleMarks = (bands, { draws, ink }) => {
  const sizes = bands.map((band) => {
    const { left, right } = bandSpan(band)
    return (right - left) * band.height * band.weight
  })
  const all = sizes.reduce((sum, size) => sum + size, 0)
  const marks: CoverMark[] = []
  bands.forEach((band, index) => {
    const random = draws('grains', index)
    const { left, right } = bandSpan(band)
    const middle = bandMiddle(band)
    const count = Math.max(GRAINS_LEAST, Math.round((GRAINS * sizes[index]) / all))
    for (let grain = 0; grain < count; grain += 1) {
      const x = left + (right - left) * random()
      const full = bandFullness(band, x)
      const spread = band.height * (0.14 + 0.26 * full) + band.soft * 0.4
      const y = middle + bell(random) * spread
      // The back of the room is finer, as dust further off is.
      const r = GRAIN_FINE + (GRAIN_COARSE - GRAIN_FINE) * random() ** 2 * (1 - 0.65 * clamp(middle, 0, 1))
      const alpha = Math.min(1, band.weight * (0.3 + 0.75 * full) * (0.55 + 0.6 * random()))
      const glint = random() < 1 / GLINTS
      // Thinned out where the band is thin: fewer where it only comes in or rings on.
      if (random() > 0.15 + 0.85 * full) continue
      // A glint is small and half as strong: on a light ground the text colour is dark, and a heavy dark grain is a blot.
      if (glint) marks.push({ kind: 'dot', x, y, r: GRAIN_FINE + (r - GRAIN_FINE) * 0.5, color: ink, alpha: alpha * 0.5 })
      else marks.push({ kind: 'dot', x, y, r, color: band.color, alpha })
    }
  })
  return marks
}

// Haze -----------------------------------------------------------------------------

/** A pool is at least this wide, so a thin stroke is still a glow. */
const HAZE_LEAST = 0.045
/** The most pools one band is drawn in. */
const HAZE_POOLS = 10
/**
 * The most a whole cover has. A pool is the slowest mark to paint, so a piece
 * of more strokes than share this out at ten each has fewer to a stroke, and
 * is painted no slower for every stroke added.
 */
const HAZE_BUDGET = 600

const haze: StyleMarks = (bands, { draws }) => {
  const marks: CoverMark[] = []
  const most = clamp(Math.floor(HAZE_BUDGET / bands.length), 1, HAZE_POOLS)
  bands.forEach((band, index) => {
    const random = draws('haze', index)
    const { left, right } = bandSpan(band)
    const middle = bandMiddle(band)
    // Wider the further back, as the brush is softer there.
    const reach = HAZE_LEAST + band.height * (1.1 + 1.5 * clamp(middle, 0, 1)) + band.soft
    const pools = clamp(Math.ceil((right - left) / (reach * 0.6)), 1, most)
    for (let pool = 0; pool < pools; pool += 1) {
      const x = left + ((right - left) * (pool + 0.5)) / pools
      const full = bandFullness(band, x)
      marks.push({
        kind: 'pool',
        x,
        y: middle + (random() * 2 - 1) * band.height * 0.25,
        r: reach * (0.65 + 0.6 * full),
        color: band.color,
        alpha: band.weight * (0.14 + 0.5 * full),
      })
    }
  })
  return marks
}

// Rings ----------------------------------------------------------------------------

const RING_CENTRE = 0.5
/** The front of the room is this far from the middle, and the back wall this far. */
const RING_RIM = 0.44
const RING_HUB = 0.07
/** How many faint circles mark the room, the rim and the hub among them. */
const RING_GUIDES = 6
const RING_GUIDE_ALPHA = 0.07
/** How many straight pieces a whole turn is drawn in. */
const TURN_STEPS = 180
/** A band's echoes are this far apart, and there are at most this many on each side. */
const ECHO_GAP = 0.011
const ECHOES = 4

/** Where a time of the loop and a distance from the middle are on the square: the loop starts at the top and goes round clockwise. */
function onRing(time: number, radius: number): [number, number] {
  const angle = -Math.PI / 2 + 2 * Math.PI * time
  return [RING_CENTRE + Math.cos(angle) * radius, RING_CENTRE + Math.sin(angle) * radius]
}

/** An arc from one time of the loop to another, as the points of a line. */
function arc(from: number, to: number, radius: number): number[] {
  const steps = Math.max(2, Math.ceil(Math.abs(to - from) * TURN_STEPS))
  const points: number[] = []
  for (let step = 0; step <= steps; step += 1) points.push(...onRing(from + ((to - from) * step) / steps, radius))
  return points
}

const rings: StyleMarks = (bands, { ink }) => {
  const marks: CoverMark[] = []
  for (let guide = 0; guide < RING_GUIDES; guide += 1) {
    const radius = RING_HUB + ((RING_RIM - RING_HUB) * guide) / (RING_GUIDES - 1)
    marks.push({ kind: 'line', points: arc(0, 1, radius), width: HAIR * 1.2, color: ink, alpha: RING_GUIDE_ALPHA })
  }
  const room = RING_RIM - RING_HUB
  for (const band of bands) {
    const radius = RING_RIM - clamp(bandMiddle(band), 0, 1) * room
    const half = Math.max(HAIR * 2, (band.height * room) / 2)
    // The brush mark, bent round the loop. One that rings on past the end of the loop carries on over its start, once round at most.
    const { left, right: end } = bandSpan(band)
    const right = Math.min(end, left + 1)
    const steps = Math.max(8, Math.ceil((right - left) * TURN_STEPS))
    const outer: number[] = []
    const inner: number[] = []
    for (let step = 0; step <= steps; step += 1) {
      const time = left + ((right - left) * step) / steps
      const thick = half * bandFullness(band, time)
      outer.push(...onRing(time, radius + thick))
      // The inner edge is walked back, so the two make one outline.
      inner.unshift(...onRing(time, Math.max(0, radius - thick)))
    }
    marks.push({ kind: 'shape', points: [...outer, ...inner], color: band.color, alpha: band.weight * 0.92 })
    // It rings on as ripples do: fine arcs either side of it, fainter each, more of them the longer its tail.
    const echoes = clamp(Math.round(band.tail / band.height / 1.4), 1, ECHOES)
    for (let echo = 1; echo <= echoes; echo += 1) {
      for (const side of [1, -1]) {
        const at = radius + side * (half + echo * ECHO_GAP)
        if (at <= 0) continue
        marks.push({
          kind: 'line',
          points: arc(band.x, band.x + band.width, at),
          width: HAIR * 1.6,
          color: band.color,
          alpha: (band.weight * 0.5) / (echo + 0.5),
        })
      }
    }
  }
  return marks
}

// Ridges ---------------------------------------------------------------------------

/** How many lines there are, and where the first and the last sit. */
const RIDGE_LINES = 26
const RIDGE_TOP = 0.17
const RIDGE_BOTTOM = 0.86
const RIDGE_LEFT = 0.07
const RIDGE_RIGHT = 0.93
const RIDGE_STEPS = 110
/** The most a line is lifted, and how soon it gets there as more plays at its depth. */
const RIDGE_LIFT = 0.15
const RIDGE_KNEE = 0.7
/** A stroke lifts the lines this far off its own rows too. */
const RIDGE_REACH = 0.03
/** A line nothing lifts is the text colour's, this faint. */
const RIDGE_REST_ALPHA = 0.2
/** A lifted line is filled under, this lightly, so the ridges behind it show through. */
const RIDGE_FILL_ALPHA = 0.13

const ridges: StyleMarks = (bands, { ink }) => {
  const sounds = soundsOf(bands)
  const marks: CoverMark[] = []
  for (let line = 0; line < RIDGE_LINES; line += 1) {
    const depth = (line + 0.5) / RIDGE_LINES
    const base = RIDGE_TOP + ((RIDGE_BOTTOM - RIDGE_TOP) * line) / (RIDGE_LINES - 1)
    // A stroke lifts the line through its middle most and the lines either side of it less, as a hill does.
    const near = bands.map((band) => band.weight * Math.exp(-(((depth - bandMiddle(band)) / (band.height * 0.5 + RIDGE_REACH)) ** 2)))
    const points: number[] = []
    const heard = sounds.colors.map(() => 0)
    let highest = 0
    for (let step = 0; step <= RIDGE_STEPS; step += 1) {
      const time = step / RIDGE_STEPS
      let sum = 0
      bands.forEach((band, index) => {
        // Too far off to lift it. A band with no weight that can be counted lifts nothing either.
        if (!(near[index] >= 0.003)) return
        const part = near[index] * bandFullness(band, time)
        heard[sounds.of[index]] += part
        sum += part
      })
      highest = Math.max(highest, sum)
      // It rises quickly and levels off, so two sounds at one depth do not climb off the square.
      const lift = (RIDGE_LIFT * sum) / (RIDGE_KNEE + sum)
      points.push(RIDGE_LEFT + (RIDGE_RIGHT - RIDGE_LEFT) * time, base - lift)
    }
    if (highest < 0.03) {
      marks.push({ kind: 'line', points, width: HAIR * 1.4, color: ink, alpha: RIDGE_REST_ALPHA })
      continue
    }
    // The line takes the colour of the sound that lifts it most, all its strokes at this depth counted together.
    const color = sounds.colors[greatest(heard)]
    marks.push({
      kind: 'shape',
      points: [...points, RIDGE_RIGHT, base, RIDGE_LEFT, base],
      color,
      alpha: RIDGE_FILL_ALPHA,
    })
    marks.push({ kind: 'line', points, width: HAIR * 2.2, color, alpha: 0.35 + 0.6 * Math.min(1, highest) })
  }
  return marks
}

// Stream ---------------------------------------------------------------------------

const STREAM_STEPS = 140
/** The stream at its fullest is this much of the square, top to bottom. */
const STREAM_FULL = 0.62
/** A layer never thins to nothing: this is its thread. */
const STREAM_THREAD = 0.0028
/** How far the stream rises and sinks with the depth of what plays. */
const STREAM_SWAY = 0.5
/** The stream keeps this far from the top and the bottom of the square. */
const STREAM_MARGIN = 0.04
/** A layer is paint, not a chart: its edge is blurred this much of the side, and it is this far from solid. */
const STREAM_SOFT = 0.012
const STREAM_ALPHA = 0.8
/** How far past each side of the square a layer runs. */
const STREAM_PAST = 0.2

/** A run of numbers with each one eased toward its neighbours, `passes` times over. */
function eased(values: number[], passes: number): number[] {
  let run = values
  for (let pass = 0; pass < passes; pass += 1) {
    run = run.map((value, at) => (run[Math.max(0, at - 1)] + 2 * value + run[Math.min(run.length - 1, at + 1)]) / 4)
  }
  return run
}

const stream: StyleMarks = (bands) => {
  if (bands.length === 0) return []
  // A layer for each sound: the bands of one colour are one sound.
  const sounds = new Map<string, CoverBand[]>()
  for (const band of bands) sounds.set(band.color, [...(sounds.get(band.color) ?? []), band])
  const depthOf = (of: CoverBand[]) =>
    of.reduce((sum, band) => sum + bandMiddle(band) * band.weight, 0) / of.reduce((sum, band) => sum + band.weight, 0)
  // The sound furthest in front is on top, as it is on the field.
  const layers = [...sounds.entries()].sort((a, b) => depthOf(a[1]) - depthOf(b[1]))

  const times = Array.from({ length: STREAM_STEPS + 1 }, (_, step) => step / STREAM_STEPS)
  const fulls = layers.map(([, of]) =>
    eased(
      times.map((time) => of.reduce((sum, band) => sum + band.weight * bandFullness(band, time), 0)),
      2,
    ),
  )
  const totals = times.map((_, at) => fulls.reduce((sum, full) => sum + full[at], 0))
  const fullest = Math.max(...totals)
  if (fullest <= 0) return []
  const scale = STREAM_FULL / fullest

  // The middle of the stream follows how far back what plays is; through a silence it stays where it was.
  let last = 0.5
  const depths = times.map((time) => {
    let heard = 0
    let sum = 0
    for (const band of bands) {
      const part = band.weight * bandFullness(band, time)
      heard += part
      sum += part * bandMiddle(band)
    }
    if (heard > 0) last = sum / heard
    return last
  })
  const middles = eased(depths, 24).map((depth) => 0.5 + (clamp(depth, 0, 1) - 0.5) * STREAM_SWAY)

  const edges = times.map((_, at) => {
    const thick = fulls.map((full) => STREAM_THREAD + full[at] * scale)
    const half = thick.reduce((sum, value) => sum + value, 0) / 2
    // Where it is full it is held on the square: a piece at the back wall swells upward, not off the bottom.
    let edge = clamp(middles[at], half + STREAM_MARGIN, 1 - half - STREAM_MARGIN) - half
    return [edge, ...thick.map((value) => (edge += value))]
  })
  const end = times.length - 1
  return layers.map(([color], layer): CoverMark => {
    // Each layer runs on past both sides of the square as it is at the side, so its soft edge is only above and below.
    const upper = [-STREAM_PAST, edges[0][layer]]
    const lower = [-STREAM_PAST, edges[0][layer + 1]]
    times.forEach((time, at) => {
      upper.push(time, edges[at][layer])
      lower.unshift(time, edges[at][layer + 1])
    })
    upper.push(1 + STREAM_PAST, edges[end][layer])
    lower.unshift(1 + STREAM_PAST, edges[end][layer + 1])
    return { kind: 'shape', points: [...upper, ...lower], color, alpha: STREAM_ALPHA, soft: STREAM_SOFT }
  })
}

// Dots -----------------------------------------------------------------------------

/** How many dots across the screen is, from the coarsest to the finest a variation draws. */
const DOTS_FEWEST = 22
const DOTS_MOST = 32
/** The screen is turned by one of these, as a printer's is. */
const DOTS_TURNS = [0, Math.PI / 12, Math.PI / 6, Math.PI / 4]
/** The dots keep this far from the edge. */
const DOTS_MARGIN = 0.06
/** A dot at its largest nearly touches its neighbours. */
const DOT_FULL = 0.47
/** Where next to nothing plays the screen still shows: a dot this small, in the text colour, this faint. */
const DOT_REST = 0.055
const DOT_REST_ALPHA = 0.16

const dots: StyleMarks = (bands, { draws, ink }) => {
  const random = draws('dots')
  const pitch = 1 / (DOTS_FEWEST + Math.floor(random() * (DOTS_MOST - DOTS_FEWEST + 1)))
  const turn = DOTS_TURNS[Math.floor(random() * DOTS_TURNS.length)]
  const cos = Math.cos(turn)
  const sin = Math.sin(turn)
  // Enough rows and columns to cover the square whichever way the screen is turned.
  const reach = Math.ceil(0.75 / pitch)
  const sounds = soundsOf(bands)
  const heard = sounds.colors.map(() => 0)
  const marks: CoverMark[] = []
  for (let row = -reach; row <= reach; row += 1) {
    for (let column = -reach; column <= reach; column += 1) {
      const x = 0.5 + (column * cos - row * sin) * pitch
      const y = 0.5 + (column * sin + row * cos) * pitch
      if (x < DOTS_MARGIN || x > 1 - DOTS_MARGIN || y < DOTS_MARGIN || y > 1 - DOTS_MARGIN) continue
      // What is heard here of each sound, all its strokes counted together: the dot is the loudest sound's.
      heard.fill(0)
      let sum = 0
      bands.forEach((band, index) => {
        const part = band.weight * bandFullness(band, x) * atDepth(band, y, band.soft + pitch * 0.5)
        if (!(part > 0)) return
        heard[sounds.of[index]] += part
        sum += part
      })
      const color = sum > 0 ? sounds.colors[greatest(heard)] : ink
      // A dot's area is the loudness, so its radius is the root of it.
      const r = pitch * DOT_FULL * Math.sqrt(Math.min(1, sum))
      if (r < pitch * DOT_REST * 1.5) marks.push({ kind: 'dot', x, y, r: pitch * DOT_REST, color: ink, alpha: DOT_REST_ALPHA })
      else marks.push({ kind: 'dot', x, y, r, color, alpha: 0.92 })
    }
  }
  return marks
}

// Threads --------------------------------------------------------------------------

/** A band has this many lines at its quietest, and this many more at its loudest. */
const THREADS_LEAST = 3
const THREADS_MORE = 10
const THREAD_STEPS = 48

const threads: StyleMarks = (bands, { draws }) => {
  const marks: CoverMark[] = []
  bands.forEach((band, index) => {
    const random = draws('threads', index)
    const { left, right } = bandSpan(band)
    const middle = bandMiddle(band)
    const count = THREADS_LEAST + Math.round(band.weight * THREADS_MORE)
    for (let thread = 0; thread < count; thread += 1) {
      // Where in the bundle it runs, and how it wavers along the way.
      const off = clamp(bell(random) * 0.5, -1.2, 1.2) * (band.height / 2)
      const sway = band.height * (0.08 + 0.3 * random())
      const length = 0.09 + 0.3 * random()
      const phase = 2 * Math.PI * random()
      const points: number[] = []
      for (let step = 0; step <= THREAD_STEPS; step += 1) {
        const x = left + ((right - left) * step) / THREAD_STEPS
        // Tied at both ends: the bundle is as open as the band is full.
        const open = bandFullness(band, x) ** 0.6
        points.push(x, middle + (off + sway * Math.sin((2 * Math.PI * x) / length + phase)) * open)
      }
      marks.push({
        kind: 'line',
        points,
        width: HAIR * (1.2 + 2.6 * random()),
        color: band.color,
        alpha: band.weight * (0.35 + 0.55 * random()),
      })
    }
  })
  return marks
}

/** What each style but Brush makes of the bands. */
export const STYLE_MARKS: Record<Exclude<CoverStyle, 'brush'>, StyleMarks> = {
  grains,
  haze,
  rings,
  ridges,
  stream,
  dots,
  threads,
}
