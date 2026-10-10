// What the tests of the cover share: a palette, a piece, and a canvas that
// writes down what was drawn on it.

import type { CoverContext, CoverLook, CoverPalette, CoverPiece, CoverStroke } from './cover-art'

/** The graphite theme's ground, text and six brushes. */
export const GRAPHITE: CoverPalette = {
  background: '#232826',
  ink: '#e6ebe8',
  brushes: ['#5fb3a6', '#5a9ac0', '#a9b060', '#6fa070', '#d0b860', '#8f9994'],
}

/** A light theme's, for what depends on whether the field is dark. */
export const PAPER: CoverPalette = {
  background: '#fbfbf8',
  ink: '#1a1a1a',
  brushes: ['#7bbab8', '#6fa3c0', '#b9c48a', '#8fb58a', '#d6d98a', '#b8c2be'],
}

export function stroke(patch: Partial<CoverStroke> = {}): CoverStroke {
  return { startSec: 4, durationSec: 8, row: 6, rows: 2, gainDb: 0, muted: false, brush: 1, ...patch }
}

/** Three strokes of two sounds, seed 7. */
export function piece(patch: Partial<CoverPiece> = {}): CoverPiece {
  return {
    strokes: [
      stroke(),
      stroke({ startSec: 12, durationSec: 16, row: 14, rows: 4, brush: 2 }),
      stroke({ startSec: 20, durationSec: 6, row: 2, rows: 1, gainDb: -9 }),
    ],
    chords: ['Dm', 'G', 'Am', 'C'],
    seed: 7,
    ...patch,
  }
}

export function look(patch: Partial<CoverLook> = {}): CoverLook {
  return { title: 'Low tide', variation: 0, palette: GRAPHITE, ...patch }
}

/** A gradient as it was asked for: where it runs, and its stops. */
export interface RecordedGradient {
  kind: 'linear' | 'radial'
  /** A linear one's two ends, or a radial one's middle and its two radii. */
  at: number[]
  stops: { at: number; color: string }[]
}

/** The box a path takes up. */
interface Box {
  left: number
  right: number
  top: number
  bottom: number
}

/**
 * A context that keeps what was drawn: each rectangle, each filled or
 * stroked outline as the box it takes up, each gradient, each picture and
 * each text, with `order` saying in which order the kinds came. As on a
 * canvas, a shape drawn with a shadow lands its paint the shadow's offset
 * away, so every `x` is where the paint is. A rectangle or an outline filled
 * with a gradient has that gradient as its `fill`.
 */
export function recorder() {
  const rects: { x: number; y: number; w: number; h: number; fill: string | RecordedGradient; alpha: number }[] = []
  const fills: (Box & { fill: string | RecordedGradient; alpha: number })[] = []
  const strokes: (Box & { stroke: string; alpha: number; width: number; cap: string; join: string })[] = []
  const texts: { text: string; x: number; y: number; fill: string; font: string; shadowed: boolean }[] = []
  const images: { x: number; y: number; w: number; h: number; alpha: number }[] = []
  const order: ('rect' | 'fill' | 'stroke' | 'text' | 'image')[] = []
  let outline: { x: number; y: number }[] = []
  const shadowed = () => !['transparent', 'rgba(0, 0, 0, 0)'].includes(context.shadowColor)
  const shift = () => (shadowed() ? context.shadowOffsetX : 0)
  const box = (): Box => {
    const xs = outline.map((point) => point.x + shift())
    const ys = outline.map((point) => point.y)
    return { left: Math.min(...xs), right: Math.max(...xs), top: Math.min(...ys), bottom: Math.max(...ys) }
  }
  const gradient = (kind: RecordedGradient['kind'], at: number[]) => {
    const recorded: RecordedGradient = { kind, at, stops: [] }
    return Object.assign(recorded, {
      addColorStop: (offset: number, color: string) => void recorded.stops.push({ at: offset, color }),
    }) as unknown as CanvasGradient
  }
  const paint = () => context.fillStyle as unknown as string | RecordedGradient
  const context: CoverContext = {
    fillStyle: '#000',
    strokeStyle: '#000',
    globalAlpha: 1,
    shadowColor: 'rgba(0, 0, 0, 0)',
    shadowBlur: 0,
    shadowOffsetX: 0,
    lineWidth: 1,
    lineCap: 'butt',
    lineJoin: 'miter',
    font: '10px sans-serif',
    textAlign: 'start',
    textBaseline: 'alphabetic',
    fillRect(x, y, w, h) {
      order.push('rect')
      rects.push({ x: x + shift(), y, w, h, fill: paint(), alpha: context.globalAlpha })
    },
    beginPath() {
      outline = []
    },
    moveTo(x, y) {
      outline.push({ x, y })
    },
    lineTo(x, y) {
      outline.push({ x, y })
    },
    arc(x, y, radius) {
      // A whole circle is all the cover draws with it: its box is what counts.
      outline.push({ x: x - radius, y: y - radius }, { x: x + radius, y: y + radius })
    },
    closePath() {},
    fill() {
      order.push('fill')
      fills.push({ ...box(), fill: paint(), alpha: context.globalAlpha })
    },
    stroke() {
      order.push('stroke')
      strokes.push({
        ...box(),
        stroke: String(context.strokeStyle),
        alpha: context.globalAlpha,
        width: context.lineWidth,
        cap: context.lineCap,
        join: context.lineJoin,
      })
    },
    fillText(text, x, y) {
      order.push('text')
      texts.push({ text, x, y, fill: String(context.fillStyle), font: context.font, shadowed: shadowed() })
    },
    createLinearGradient: (x0, y0, x1, y1) => gradient('linear', [x0, y0, x1, y1]),
    createRadialGradient: (x0, y0, r0, x1, y1, r1) => gradient('radial', [x0, y0, r0, x1, y1, r1]),
    drawImage(...args: unknown[]) {
      order.push('image')
      const [, x, y, w, h] = args as [unknown, number, number, number, number]
      images.push({ x, y, w, h, alpha: context.globalAlpha })
    },
  }
  return { context, rects, fills, strokes, texts, images, order }
}
