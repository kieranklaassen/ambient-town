// The cover of a piece, drawn from the piece: a square the colour of the
// field, with every stroke where it sits on it. Across is the loop from its
// start to its end, down is the room from the front to the back, so the cover
// is the field as the ear has it. Each stroke is one mark of a wide brush in
// its sound's colour: it comes in, is fullest early, and thins out past its
// end as the sound rings on; heavier the louder it plays, and softer and
// longer in its ring the further back it is. The title sits small in a corner.
//
// Scene first, pixels second. `coverScene` says what is in the picture as
// plain data, in fractions of the square's side, so it can be read and
// compared without a canvas. `paintCover` draws a scene on a 2D context at any
// size (small in the panel, 1400 pixels for the file) and `coverJpeg` makes
// the file. Everything left to chance (how soft, how far a band drifts off
// its row, the grain) is drawn from the piece's seed and a variation number,
// never from the clock: the same piece is the same cover, and Another is the
// next variation.

import { seededRandom } from '@kieranklaassen/live-mix'

import { PUSH_SCREEN_FONT } from '@/push/screen'
import { strokeGainDb } from '../timeline-clips'
import { LOOP_LENGTH_SEC, ROOM_ROWS } from '../timeline-model'
import { COVER_BYTE_LIMIT, COVER_SIZE, cut } from './track-text'

/** A stroke as the cover needs it: fields of the page's own stroke, and its sound's colour. */
export interface CoverStroke {
  startSec: number
  durationSec: number
  /** Its top row on the field, and how many rows tall it is. */
  row: number
  rows: number
  /** The stroke's own level in dB, on top of what its size gives. */
  gainDb: number
  muted: boolean
  /** Brush colour of its sound, 1 … 6. */
  brush: number
}

/** What the cover is drawn from. */
export interface CoverPiece {
  /** The strokes on the field, in stacking order: the last one is painted on top. */
  strokes: readonly CoverStroke[]
  /** The chords that play, by name and in order; they are drawn when there are no strokes. */
  chords: readonly string[]
  seed: number
}

/** The theme's colours, as CSS colours. */
export interface CoverPalette {
  /** The field's ground. */
  background: string
  /** The text colour. */
  ink: string
  /** The brush colours in order, `brush-1` first. */
  brushes: readonly string[]
}

/** What is not the piece's: the panel's title, which variation, and the theme. */
export interface CoverLook {
  title: string
  /** 0 is the piece's first cover; Another counts up. */
  variation: number
  palette: CoverPalette
}

/**
 * One stroke on the cover. `x`, `y`, `width` and `height` are the stroke's
 * own place: its time and its rows, as fractions of the square's side.
 */
export interface CoverBand {
  x: number
  y: number
  width: number
  height: number
  color: string
  /** How heavily it is painted, 0 to 1: its level against the loudest stroke of the piece. */
  weight: number
  /** How far its edges fade out. */
  soft: number
  /** How far it rings on past its end, thinning out. */
  tail: number
}

/** One mark of the grain: a fibre or a speck, in the text colour or knocked out to the ground. */
export interface CoverGrain {
  x: number
  y: number
  width: number
  height: number
  tone: 'ink' | 'ground'
  alpha: number
}

/** The picture as data. */
export interface CoverScene {
  background: string
  bands: CoverBand[]
  grain: CoverGrain[]
  title: { lines: string[]; color: string }
}

/** The height of one row of the room on the cover. */
const ROW = 1 / ROOM_ROWS
/** A band sits up to this many rows off its own row, so strokes on one row do not line up like a chart. */
const DRIFT_ROWS = 0.75
/**
 * How soft a variation is as a whole, from brush marks to mist: the share
 * of a band's own height its edges fade over at the front of the room. It
 * goes by the band's height because a stroke of the default brush is two
 * rows tall: blurred by more than that it thins out to nothing, and its
 * cover is all but bare.
 */
const SOFT_MIN = 0.11
const SOFT_MAX = 0.25
/** A band rings on for this many of its own heights in front, and this many at the back wall. */
const TAIL_FRONT = 1
const TAIL_BACK = 3.5
/** How long a variation rings as a whole: from clipped short to drawn out. */
const RING_MIN = 0.4
const RING_MAX = 1.8
/** A chord's band is this many rows tall, and they keep this far from the top and the bottom. */
const CHORD_ROWS = 4
const CHORD_MARGIN = 0.14

const FIBRES = 520
const SPECKS = 1400
/** The thinnest mark: a pixel of the full-size cover. */
const HAIR = 1 / COVER_SIZE

/** The title is cut to two lines of this many characters. */
const TITLE_LINES = 2
const TITLE_LINE_CHARS = 46

function clamp(value: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, value))
}

/**
 * How heavily a level is painted, before the piece's loudest is taken as
 * full: every 20 dB less is half, and the quietest is still there.
 */
function levelWeight(levelDb: number): number {
  return 2 ** (levelDb / 20)
}

/**
 * The bands with the loudest painted in full and the others against it, so
 * a piece of quiet strokes is not a faint cover.
 */
function againstTheLoudest(bands: CoverBand[]): CoverBand[] {
  const loudest = Math.max(...bands.map((band) => band.weight))
  return bands.map((band) => ({ ...band, weight: band.weight / loudest }))
}

/**
 * A band on its place. The top of the field is the front of the room, so
 * the further down it is, the softer it is and the longer it rings; chance
 * moves both a little, so no two bands are alike.
 */
function bandAt(
  place: Pick<CoverBand, 'x' | 'y' | 'width' | 'height'>,
  color: string,
  weight: number,
  soft: number,
  ring: number,
  random: () => number,
): CoverBand {
  const back = place.y + place.height / 2
  return {
    ...place,
    color,
    weight,
    soft: place.height * soft * (1 + back) * (0.8 + 0.4 * random()),
    tail: place.height * (TAIL_FRONT + (TAIL_BACK - TAIL_FRONT) * back) * ring * (0.8 + 0.4 * random()),
  }
}

/** The title on at most two lines, broken between words, with an ellipsis where it was cut. */
function titleLines(title: string): string[] {
  const lines: string[] = []
  for (const word of title.split(/\s+/).filter(Boolean)) {
    const last = lines[lines.length - 1]
    if (last !== undefined && `${last} ${word}`.length <= TITLE_LINE_CHARS) lines[lines.length - 1] = `${last} ${word}`
    else lines.push(word)
  }
  const kept = lines.slice(0, TITLE_LINES)
  // What did not fit goes on the end of the last line, which is then cut.
  if (lines.length > TITLE_LINES) kept[TITLE_LINES - 1] += ` ${lines[TITLE_LINES]}`
  return kept.map((line) => cut(line, TITLE_LINE_CHARS))
}

/**
 * The grain over the whole square. Fibres are hairlines along the loop, as
 * on tape; specks are dust. Most are knocked out to the ground, so they show
 * where a band is and leave the bare ground alone.
 */
function grainOf(random: () => number): CoverGrain[] {
  const grain: CoverGrain[] = []
  for (let index = 0; index < FIBRES; index += 1) {
    const width = 0.03 + 0.3 * random() ** 2
    const ground = random() < 0.7
    grain.push({
      // A fibre may start off the left edge, so the edge has as many as the middle.
      x: random() * (1 + width) - width,
      y: random(),
      width,
      height: HAIR,
      tone: ground ? 'ground' : 'ink',
      alpha: ground ? 0.1 + 0.25 * random() : 0.03 + 0.05 * random(),
    })
  }
  for (let index = 0; index < SPECKS; index += 1) {
    const size = HAIR * (1 + 2 * random())
    const ground = random() < 0.6
    grain.push({
      x: random(),
      y: random(),
      width: size,
      height: size,
      tone: ground ? 'ground' : 'ink',
      alpha: ground ? 0.15 + 0.35 * random() : 0.05 + 0.15 * random(),
    })
  }
  return grain
}

/** The scene with another title set on it; the rest is the same scene. */
export function withTitle(scene: CoverScene, title: string): CoverScene {
  return { ...scene, title: { ...scene.title, lines: titleLines(title) } }
}

/** The cover of `piece` as a scene. The same piece and look give the same scene. */
export function coverScene(piece: CoverPiece, look: CoverLook): CoverScene {
  const { palette, variation } = look
  // Each thing left to chance has its own draws, named for what they decide:
  // a stroke added to the piece leaves the others and the grain as they were.
  const draws = (...parts: (string | number)[]) => seededRandom(piece.seed, 'cover', variation, ...parts)
  const colour = (brush: number) => palette.brushes[(brush - 1) % palette.brushes.length]
  const soft = SOFT_MIN + (SOFT_MAX - SOFT_MIN) * draws('soft')()
  const ring = RING_MIN + (RING_MAX - RING_MIN) * draws('ring')()

  // A muted stroke is left out of the export, so it is left off its cover.
  const sounding = piece.strokes.filter((stroke) => !stroke.muted)
  const bands: CoverBand[] = []
  sounding.forEach((stroke, index) => {
    const x = clamp(stroke.startSec / LOOP_LENGTH_SEC, 0, 1)
    const width = clamp((stroke.startSec + stroke.durationSec) / LOOP_LENGTH_SEC, 0, 1) - x
    if (width <= 0) return
    const random = draws('band', index)
    const height = stroke.rows * ROW
    const drift = (random() * 2 - 1) * DRIFT_ROWS * ROW
    const y = clamp(stroke.row * ROW + drift, 0, 1 - height)
    const weight = levelWeight(strokeGainDb(stroke.rows) + stroke.gainDb)
    bands.push(bandAt({ x, y, width, height }, colour(stroke.brush), weight, soft, ring, random))
  })

  // A piece of chords alone: each chord is a band across its share of the
  // loop. A chord has no row, so its name draws one, and the same chord
  // again is the same colour at the same height.
  if (sounding.length === 0) {
    const names = [...new Set(piece.chords)]
    const width = 1 / piece.chords.length
    const height = CHORD_ROWS * ROW
    piece.chords.forEach((name, index) => {
      const y = CHORD_MARGIN + draws('chord', name)() * (1 - 2 * CHORD_MARGIN - height)
      const place = { x: index * width, y, width, height }
      bands.push(bandAt(place, colour(names.indexOf(name) + 1), levelWeight(0), soft, ring, draws('band', index)))
    })
  }

  return {
    background: palette.background,
    bands: againstTheLoudest(bands),
    grain: grainOf(draws('grain')),
    title: { lines: titleLines(look.title), color: palette.ink },
  }
}

// The painter ----------------------------------------------------------------------

/** The slice of `CanvasRenderingContext2D` the painting uses. */
export type CoverContext = Pick<
  CanvasRenderingContext2D,
  | 'fillStyle'
  | 'globalAlpha'
  | 'shadowColor'
  | 'shadowBlur'
  | 'shadowOffsetX'
  | 'font'
  | 'textAlign'
  | 'textBaseline'
  | 'fillRect'
  | 'beginPath'
  | 'moveTo'
  | 'lineTo'
  | 'closePath'
  | 'fill'
  | 'fillText'
>

/** A band comes in over this much of its height before its stroke starts. */
const BAND_LEAD = 0.5
/** It is fullest this far along its stroke. */
const BAND_FULLEST = 0.38
/** How its outline swells to there and thins out after: under 1 is blunt, over 1 is drawn out. */
const BAND_RISE = 0.7
const BAND_FALL = 1.5
/** How many straight pieces each of the two is drawn in; the blur rounds them off. */
const RISE_STEPS = 12
const FALL_STEPS = 24

/** The title's size, its distance from the left and the bottom, and its lines apart, as fractions of the side. */
const TITLE_SIZE = 0.028
const TITLE_MARGIN = 0.07
const TITLE_LEADING = 0.04
const TITLE_ALPHA = 0.9

/**
 * The upper edge of a band's outline from left to right, in pixels: where
 * along it, and half its height there. It is a brush mark hung on the
 * stroke's place: a point before the stroke starts, as tall as the stroke
 * early in it, and a point again where its tail ends.
 */
function bandEdge(band: CoverBand, size: number): { x: number; half: number }[] {
  const full = (band.height * size) / 2
  const left = band.x * size - BAND_LEAD * band.height * size
  const fullest = (band.x + band.width * BAND_FULLEST) * size
  const right = (band.x + band.width + band.tail) * size
  const edge: { x: number; half: number }[] = []
  for (let step = 0; step <= RISE_STEPS; step += 1) {
    const along = step / RISE_STEPS
    edge.push({ x: left + (fullest - left) * along, half: full * Math.sin((Math.PI / 2) * along) ** BAND_RISE })
  }
  for (let step = 1; step <= FALL_STEPS; step += 1) {
    const along = step / FALL_STEPS
    edge.push({ x: fullest + (right - fullest) * along, half: full * Math.cos((Math.PI / 2) * along) ** BAND_FALL })
  }
  return edge
}

/**
 * Draws a scene over a whole canvas `size` pixels square. The context must be
 * as the canvas made it, with no scale or other transform on it: a shadow's
 * offset is in the canvas's own pixels whatever the transform.
 */
export function paintCover(context: CoverContext, scene: CoverScene, size: number = COVER_SIZE): void {
  context.globalAlpha = 1
  context.shadowColor = 'transparent'
  context.fillStyle = scene.background
  context.fillRect(0, 0, size, size)

  // A band is painted as the shadow of its outline, and the outline itself
  // is off the canvas, two squares to the left: the shadow is the outline
  // blurred, so one fill gives a band that is soft all round, with nothing
  // sharp in it.
  const away = size * 2
  context.shadowOffsetX = away
  for (const band of scene.bands) {
    const edge = bandEdge(band, size)
    const middle = (band.y + band.height / 2) * size
    context.globalAlpha = band.weight
    context.fillStyle = band.color
    context.shadowColor = band.color
    // The blur is twice the standard deviation the canvas blurs by.
    context.shadowBlur = band.soft * size * 2
    context.beginPath()
    context.moveTo(edge[0].x - away, middle)
    for (const point of edge) context.lineTo(point.x - away, middle - point.half)
    for (const point of [...edge].reverse()) context.lineTo(point.x - away, middle + point.half)
    context.closePath()
    context.fill()
  }
  context.shadowColor = 'transparent'
  context.shadowBlur = 0
  context.shadowOffsetX = 0

  for (const mark of scene.grain) {
    context.globalAlpha = mark.alpha
    context.fillStyle = mark.tone === 'ink' ? scene.title.color : scene.background
    context.fillRect(mark.x * size, mark.y * size, mark.width * size, mark.height * size)
  }

  const { lines, color } = scene.title
  context.globalAlpha = TITLE_ALPHA
  context.fillStyle = color
  context.font = `${(TITLE_SIZE * size).toFixed(1)}px ${PUSH_SCREEN_FONT}`
  context.textAlign = 'left'
  context.textBaseline = 'alphabetic'
  lines.forEach((line, index) => {
    const y = (1 - TITLE_MARGIN - (lines.length - 1 - index) * TITLE_LEADING) * size
    // The width is a limit: a line of wide letters is drawn narrower, not off the edge.
    context.fillText(line, TITLE_MARGIN * size, y, (1 - 2 * TITLE_MARGIN) * size)
  })
  context.globalAlpha = 1
}

// The file -------------------------------------------------------------------------

/** The slice of a canvas element the file is made from. */
export type CoverCanvas = Pick<HTMLCanvasElement, 'toBlob'>

/** The qualities tried in turn: the first is as good as a JPEG needs, the last is small whatever is in the picture. */
const JPEG_QUALITIES = [0.92, 0.85, 0.75, 0.6, 0.45, 0.3]

function jpegAt(canvas: CoverCanvas, quality: number): Promise<Blob> {
  return new Promise((resolve, reject) => {
    canvas.toBlob(
      (blob) => (blob ? resolve(blob) : reject(new Error('The cover could not be made into an image.'))),
      'image/jpeg',
      quality,
    )
  })
}

/** The canvas as a JPEG under the size the server takes: the best quality that fits. */
export async function coverJpeg(canvas: CoverCanvas): Promise<Blob> {
  let blob = await jpegAt(canvas, JPEG_QUALITIES[0])
  for (const quality of JPEG_QUALITIES.slice(1)) {
    if (blob.size < COVER_BYTE_LIMIT) break
    blob = await jpegAt(canvas, quality)
  }
  return blob
}
