// What stands still on the glass, each drawn once onto a sheet of its own: the keys with their names and
// the lines between them, and the picture of a light, which is laid down at every size.

import { type Rgb, rgba } from './glass-colour'
import type { GlassKey, GlassSheet } from './glass-layout'

export interface GlassSizes {
  width: number
  height: number
  /** How far the canvas goes on over the glass: light falls there, and nothing else is drawn. */
  spill: number
  ratio: number
}

export interface GlassLook {
  ink: Rgb
  /** The light of the sound. */
  light: Rgb
  dark: boolean
  font: string
  /** The person asked for less motion: a light is there or it is not. */
  calm: boolean
}

/** The light's own picture, across; it is drawn at every size. */
export const LIGHT_PX = 256

function sheetOf(width: number, height: number): [HTMLCanvasElement, CanvasRenderingContext2D] | null {
  const canvas = document.createElement('canvas')
  canvas.width = Math.max(1, Math.round(width))
  canvas.height = Math.max(1, Math.round(height))
  const context = canvas.getContext('2d')
  return context ? [canvas, context] : null
}

/** Where the keys lie on the screen, on whole pixels of it, so a hairline is one. */
export class GlassGrid {
  /** The lines between the columns, from the left, and between the rows, from the top. */
  readonly upright: readonly number[]
  readonly level: readonly number[]
  /** A line between two keys, in pixels of the screen: one, or as near half a pixel of the page as there is. */
  readonly hair: number

  constructor(
    readonly sheet: GlassSheet,
    readonly sizes: Pick<GlassSizes, 'width' | 'height' | 'ratio'>,
  ) {
    const between = (count: number, length: number) => Array.from({ length: Math.max(0, count - 1) }, (_, index) => this.snap(((index + 1) / count) * length))
    this.upright = between(sheet.columns, sizes.width)
    this.level = between(sheet.rows, sizes.height)
    this.hair = Math.max(1, Math.round(sizes.ratio / 2))
  }

  boxOf({ row, column }: Pick<GlassKey, 'row' | 'column'>): [left: number, top: number, width: number, height: number] {
    const { columns, rows } = this.sheet
    const { width, height } = this.sizes
    const left = this.snap((column / columns) * width)
    const top = this.snap(((rows - 1 - row) / rows) * height)
    return [left, top, this.snap(((column + 1) / columns) * width) - left, this.snap(((rows - row) / rows) * height) - top]
  }

  private snap(px: number): number {
    return Math.round(px * this.sizes.ratio) / this.sizes.ratio
  }
}

/** The keys at rest: the root brighter, what is outside the scale drawn back, hairlines between them and none round the outside, where the glass ends by itself. */
export function drawKeys(grid: GlassGrid, { ink, dark, font }: GlassLook): HTMLCanvasElement | null {
  const { sheet, sizes, hair } = grid
  const { ratio } = sizes
  const made = sheetOf(sizes.width * ratio, sizes.height * ratio)
  if (!made) return null
  const [canvas, context] = made
  context.scale(ratio, ratio)
  for (const key of sheet.all) {
    const box = grid.boxOf(key)
    if (key.root) {
      context.fillStyle = rgba(ink, dark ? 0.055 : 0.06)
      context.fillRect(...box)
    } else if (key.outside || key.none) {
      context.fillStyle = dark ? 'rgb(0 0 0 / 0.24)' : rgba(ink, 0.09)
      context.fillRect(...box)
    }
  }
  const lines = drawLines(canvas, grid, hair, rgba(ink, dark ? 0.17 : 0.24))
  context.setTransform(1, 0, 0, 1, 0, 0)
  if (lines) context.drawImage(lines, 0, 0)
  context.scale(ratio, ratio)
  context.textBaseline = 'top'
  for (const key of sheet.all) {
    if (!key.name) continue
    const [left, top, width] = grid.boxOf(key)
    context.font = `${key.root ? 500 : 400} ${width < 50 ? 11 : 12}px ${font}`
    context.fillStyle = rgba(ink, key.root ? 0.96 : 0.6)
    context.fillText(key.name, left + (width < 50 ? 6 : 8), top + 8)
  }
  return canvas
}

function drawLines({ width, height }: HTMLCanvasElement, { upright, level, sizes }: GlassGrid, hair: number, colour: string): HTMLCanvasElement | null {
  const made = sheetOf(width, height)
  if (!made) return null
  const [canvas, context] = made
  context.fillStyle = colour
  for (const at of upright) context.fillRect(Math.round(at * sizes.ratio), 0, hair, height)
  for (const at of level) context.fillRect(0, Math.round(at * sizes.ratio), width, hair)
  return canvas
}

/** A light with no edge: bright in the middle and gone at its rim, as light under glass is. */
export function drawLight(colour: Rgb, shine = (out: number) => Math.exp(-4.2 * out * out) * (1 - out ** 6)): HTMLCanvasElement | null {
  const made = sheetOf(LIGHT_PX, LIGHT_PX)
  if (!made) return null
  const [canvas, context] = made
  const middle = LIGHT_PX / 2
  const light = context.createRadialGradient(middle, middle, 0, middle, middle, middle)
  for (let step = 0; step <= 16; step += 1) {
    const out = step / 16
    light.addColorStop(out, rgba(colour, shine(out)))
  }
  context.fillStyle = light
  context.fillRect(0, 0, LIGHT_PX, LIGHT_PX)
  return canvas
}
