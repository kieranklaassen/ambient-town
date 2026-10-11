// The cover of a piece, drawn from the piece: a square the colour of the
// field, with every stroke where it sits on it. Across is the loop from its
// start to its end, down is the room from the front to the back, so the cover
// is the field as the ear has it. Each stroke is a band: it comes in, is
// fullest early, and thins out past its end as the sound rings on; heavier
// the louder it plays, and softer and longer in its ring the further back it
// is. The title sits small in a corner.
//
// Three things about the picture are chosen beside the piece. The style is
// how the bands are drawn: Brush paints each as one mark of a wide brush, and
// the others make marks of their own from them (`cover-styles.ts`). The
// ground is what is behind them and the texture what lies over them
// (`cover-ground.ts`). A cover with none of the three named is Brush on the
// plain field under tape, as every cover was before there was a choice.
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
import { BAND_FALL, BAND_LEAD, BAND_RISE, bandSpan } from './cover-band'
import { withAlpha } from './cover-colour'
import { FADE_TURN, FADE_WAYS, groundOf, textureOf, type CoverGround, type CoverTexture } from './cover-ground'
import { STYLE_MARKS, type CoverStyle } from './cover-styles'
import { COVER_BYTE_LIMIT, COVER_SIZE, cut } from './track-text'

export { COVER_GROUNDS, COVER_GROUND_WORDS, COVER_TEXTURES, COVER_TEXTURE_WORDS, isCoverGround, isCoverTexture } from './cover-ground'
export type { CoverGround, CoverTexture } from './cover-ground'
export { COVER_STYLES, COVER_STYLE_WORDS, isCoverStyle } from './cover-styles'
export type { CoverStyle } from './cover-styles'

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

/** What is not the piece's: the panel's title, which variation, the theme, and the three choices. */
export interface CoverLook {
  title: string
  /** 0 is the piece's first cover; Another counts up. */
  variation: number
  palette: CoverPalette
  /** How the bands are drawn. Brush when it is left out. */
  style?: CoverStyle
  /** What is behind them. The plain field when it is left out. */
  ground?: CoverGround
  /** What lies over the picture. Tape when it is left out. */
  texture?: CoverTexture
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

/** A pool of colour with no edge: all of it at its middle, thinning to nothing at `r`. */
export interface CoverPool {
  x: number
  y: number
  r: number
  color: string
  alpha: number
}

/**
 * One mark of a style other than Brush. A line and a shape hold their points
 * as x and y in turn; a line has round ends and joins, and a shape is filled.
 * A shape with `soft` has no hard edge: it is blurred by that much of the
 * side, as a band of Brush is.
 */
export type CoverMark =
  | { kind: 'dot'; x: number; y: number; r: number; color: string; alpha: number }
  | ({ kind: 'pool' } & CoverPool)
  | { kind: 'line'; points: number[]; width: number; color: string; alpha: number }
  | { kind: 'shape'; points: number[]; color: string; alpha: number; soft?: number }

/**
 * Colour laid over the flat ground: a fade across the whole square, at an
 * angle (0 runs left to right, and it turns clockwise), or a pool.
 */
export type CoverWash =
  | { kind: 'fade'; angle: number; stops: { at: number; color: string }[] }
  | ({ kind: 'pool' } & CoverPool)

/** One mark of the grain: a fibre or a speck, in the text colour or knocked out to the ground. */
export interface CoverGrain {
  x: number
  y: number
  width: number
  height: number
  tone: 'ink' | 'ground'
  alpha: number
}

/**
 * Noise over the whole square, in light and dark and no colour: `amount` is
 * how strong (1 is film's grain), `cell` the side of one grain of it, and
 * `seed` which noise it is. `light` and `dark` are how much of that strength
 * its light grains and its dark ones have, 0 to 1: on a dark ground the light
 * grains are held back and on a light ground the dark ones, so the grain is
 * seen and the ground keeps its depth.
 */
export interface CoverNoise {
  seed: number
  amount: number
  cell: number
  light: number
  dark: number
}

/**
 * The picture as data, in the order it is painted: the flat ground, the
 * washes over it, the bands (Brush's) or the marks (every other style's), the
 * grain and the noise, and the title.
 */
export interface CoverScene {
  background: string
  washes: CoverWash[]
  bands: CoverBand[]
  marks: CoverMark[]
  grain: CoverGrain[]
  noise: CoverNoise | null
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

  const placed = againstTheLoudest(bands)
  const style = look.style ?? 'brush'
  // A style and a ground tell the sounds apart by their colours and mix them: a sound the theme has no colour for is the text colour's there. Brush is handed the bands as they are.
  const sounds = placed.map((band) => (typeof band.color === 'string' ? band : { ...band, color: palette.ink }))
  // Which way a fade runs is the piece's, and Another turns it on from there.
  const turn = Math.floor(seededRandom(piece.seed, 'cover', 'turn')() * FADE_WAYS) + FADE_TURN * variation
  const ground = groundOf(look.ground ?? 'plain', palette, sounds, draws('ground'), turn)
  return {
    ...ground,
    bands: style === 'brush' ? placed : [],
    marks: style === 'brush' ? [] : STYLE_MARKS[style](sounds, { draws, ink: palette.ink }),
    ...textureOf(look.texture ?? 'tape', ground.background, ground.washes.length > 0, draws('grain'), draws('noise')),
    title: { lines: titleLines(look.title), color: palette.ink },
  }
}

// The painter ----------------------------------------------------------------------

/** The slice of `CanvasRenderingContext2D` the painting uses. */
export type CoverContext = Pick<
  CanvasRenderingContext2D,
  | 'fillStyle'
  | 'strokeStyle'
  | 'globalAlpha'
  | 'shadowColor'
  | 'shadowBlur'
  | 'shadowOffsetX'
  | 'lineWidth'
  | 'lineCap'
  | 'lineJoin'
  | 'font'
  | 'textAlign'
  | 'textBaseline'
  | 'fillRect'
  | 'beginPath'
  | 'moveTo'
  | 'lineTo'
  | 'arc'
  | 'closePath'
  | 'fill'
  | 'stroke'
  | 'fillText'
  | 'createLinearGradient'
  | 'createRadialGradient'
  | 'createPattern'
  | 'drawImage'
>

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
  const span = bandSpan(band)
  // The left end is said as it always was (the place, less the lead, each in pixels), so Brush is painted to the last bit as before.
  const left = band.x * size - BAND_LEAD * band.height * size
  const fullest = span.fullest * size
  const right = span.right * size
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
 * How a pool thins out from its middle to its rim: as a bell does, said in a
 * few stops. The last is nothing at all, so a pool has no edge to see.
 */
const POOL_STOPS = [0, 0.14, 0.28, 0.42, 0.56, 0.7, 0.85, 1].map((at) => {
  const rim = Math.exp(-4.2)
  return { at, alpha: (Math.exp(-4.2 * at * at) - rim) / (1 - rim) }
})

function paintPool(context: CoverContext, pool: CoverPool, size: number): void {
  const x = pool.x * size
  const y = pool.y * size
  const r = pool.r * size
  const gradient = context.createRadialGradient(x, y, 0, x, y, r)
  // A canvas that makes no gradient has no pool; the rest is drawn.
  if (!gradient) return
  for (const stop of POOL_STOPS) gradient.addColorStop(stop.at, withAlpha(pool.color, stop.alpha))
  context.globalAlpha = pool.alpha
  context.fillStyle = gradient
  context.fillRect(x - r, y - r, 2 * r, 2 * r)
}

function paintWash(context: CoverContext, wash: CoverWash, size: number): void {
  if (wash.kind === 'pool') return paintPool(context, wash, size)
  // The fade's line runs through the middle of the square and is as long as the square is across at that angle, so its ends reach the corners.
  const across = Math.cos(wash.angle)
  const down = Math.sin(wash.angle)
  const half = ((Math.abs(across) + Math.abs(down)) * size) / 2
  const middle = size / 2
  const gradient = context.createLinearGradient(
    middle - across * half,
    middle - down * half,
    middle + across * half,
    middle + down * half,
  )
  if (!gradient) return
  for (const stop of wash.stops) gradient.addColorStop(stop.at, stop.color)
  context.globalAlpha = 1
  context.fillStyle = gradient
  context.fillRect(0, 0, size, size)
}

/** The flat ground and the washes over it, on a context whose alpha is 1. */
function paintGround(context: CoverContext, scene: CoverScene, size: number): void {
  context.fillStyle = scene.background
  context.fillRect(0, 0, size, size)
  for (const wash of scene.washes) paintWash(context, wash, size)
}

/**
 * The ground alone, as a paint: what the grain that is knocked out to the
 * ground is filled with where the ground fades, so a fibre shows the ground
 * as it is under that fibre and not the one colour under the washes. It is
 * the ground painted on a canvas of its own and laid at the cover's own
 * corner. Null on a plain ground, which is one colour everywhere, on a cover
 * with no such grain, and where there is no canvas to paint on; the grain is
 * then the colour under the washes.
 */
function groundAlone(context: CoverContext, scene: CoverScene, size: number): CanvasPattern | null {
  if (scene.washes.length === 0 || !scene.grain.some((mark) => mark.tone === 'ground')) return null
  if (typeof document === 'undefined') return null
  const canvas = document.createElement('canvas')
  canvas.width = size
  canvas.height = size
  const own = canvas.getContext('2d')
  if (!own) return null
  paintGround(own, scene, size)
  return context.createPattern(canvas, 'no-repeat') ?? null
}

/** A soft shape's outline is this many squares to the left of its shadow: off the canvas, however far past the edge the shape reaches. */
const SHADOW_AWAY = 3

/** The outline a line or a shape holds, as a path, `shift` pixels to the left of where it is. */
function trace(context: CoverContext, points: readonly number[], size: number, shift = 0): void {
  context.beginPath()
  context.moveTo(points[0] * size - shift, points[1] * size)
  for (let at = 2; at < points.length; at += 2) context.lineTo(points[at] * size - shift, points[at + 1] * size)
}

function paintMark(context: CoverContext, mark: CoverMark, size: number): void {
  switch (mark.kind) {
    case 'pool':
      return paintPool(context, mark, size)
    case 'dot':
      context.globalAlpha = mark.alpha
      context.fillStyle = mark.color
      context.beginPath()
      context.arc(mark.x * size, mark.y * size, mark.r * size, 0, 2 * Math.PI)
      context.fill()
      return
    case 'line':
      if (mark.points.length < 4) return
      context.globalAlpha = mark.alpha
      context.strokeStyle = mark.color
      context.lineWidth = mark.width * size
      trace(context, mark.points, size)
      context.stroke()
      return
    case 'shape': {
      if (mark.points.length < 6) return
      context.globalAlpha = mark.alpha
      context.fillStyle = mark.color
      // A soft shape is painted as a band is: as the shadow of its outline, which is itself off the canvas.
      const away = mark.soft ? size * SHADOW_AWAY : 0
      if (mark.soft) {
        context.shadowColor = mark.color
        context.shadowBlur = mark.soft * size * 2
        context.shadowOffsetX = away
      }
      trace(context, mark.points, size, away)
      context.closePath()
      context.fill()
      if (mark.soft) {
        context.shadowColor = 'transparent'
        context.shadowBlur = 0
        context.shadowOffsetX = 0
      }
    }
  }
}

/** One tile of noise is this many grains a side; it is laid side by side over the square. */
const NOISE_TILE = 256
/** The lightest and the darkest a grain of the strongest noise is, as an alpha of white or of black. */
const NOISE_DEPTH = 0.2

/** The last tile made, and the noise it is of: the panel paints the same scene again with every letter typed in the Title. */
let lastTile: { noise: CoverNoise; tile: HTMLCanvasElement } | null = null

/** Whether two noises give the same tile: the size of a grain is set when the tile is laid, not when it is made. */
const sameTile = (a: CoverNoise, b: CoverNoise) =>
  a.seed === b.seed && a.amount === b.amount && a.light === b.light && a.dark === b.dark

/**
 * A tile of noise: each grain white or black at an alpha of its own, so that
 * laid over a picture it lightens and darkens it and leaves its colours
 * alone. Null where there is no canvas to make it on; the cover is then
 * drawn without it.
 */
function noiseTile(noise: CoverNoise): HTMLCanvasElement | null {
  if (lastTile && sameTile(lastTile.noise, noise)) return lastTile.tile
  if (typeof document === 'undefined') return null
  const tile = document.createElement('canvas')
  tile.width = NOISE_TILE
  tile.height = NOISE_TILE
  const context = tile.getContext('2d')
  if (!context || typeof context.createImageData !== 'function') return null
  const image = context.createImageData(NOISE_TILE, NOISE_TILE)
  if (!image?.data) return null
  const random = seededRandom(noise.seed, 'cover-noise')
  const depth = Math.min(1, noise.amount * NOISE_DEPTH) * 255
  for (let at = 0; at < image.data.length; at += 4) {
    // Two draws make a grain more often faint than strong, as film's is.
    const grain = random() + random() - 1
    const tone = grain > 0 ? 255 : 0
    image.data[at] = tone
    image.data[at + 1] = tone
    image.data[at + 2] = tone
    image.data[at + 3] = Math.abs(grain) * depth * (grain > 0 ? noise.light : noise.dark)
  }
  context.putImageData(image, 0, 0)
  lastTile = { noise, tile }
  return tile
}

function paintNoise(context: CoverContext, noise: CoverNoise, size: number): void {
  const tile = noiseTile(noise)
  if (!tile) return
  // A grain is as large against the square at any size, so the small cover in the panel is the large one seen from further off.
  const side = NOISE_TILE * noise.cell * size
  context.globalAlpha = 1
  for (let y = 0; y < size; y += side) {
    for (let x = 0; x < size; x += side) context.drawImage(tile, x, y, side, side)
  }
}

/**
 * Draws a scene over a whole canvas `size` pixels square. The context must be
 * as the canvas made it, with no scale or other transform on it: a shadow's
 * offset is in the canvas's own pixels whatever the transform.
 */
export function paintCover(context: CoverContext, scene: CoverScene, size: number = COVER_SIZE): void {
  context.globalAlpha = 1
  context.shadowColor = 'transparent'
  paintGround(context, scene, size)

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

  context.lineCap = 'round'
  context.lineJoin = 'round'
  for (const mark of scene.marks) paintMark(context, mark, size)

  // A mark knocked out to the ground is the ground as it is there, laid back over what was drawn on it.
  const ground = groundAlone(context, scene, size) ?? scene.background
  for (const mark of scene.grain) {
    context.globalAlpha = mark.alpha
    context.fillStyle = mark.tone === 'ink' ? scene.title.color : ground
    context.fillRect(mark.x * size, mark.y * size, mark.width * size, mark.height * size)
  }
  if (scene.noise) paintNoise(context, scene.noise, size)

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
