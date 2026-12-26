// The glass, drawn on one canvas: keys as hairlines with their names, and a light under each finger. What
// does not move is drawn once, onto sheets of its own, and laid down whole at each frame: the keys, and
// the light itself. So a frame is a few pictures for each finger, all on the one canvas: a second canvas,
// drawn on and then laid down within a frame, would have the browser finish the first drawing each time.

import type { GlassFinger } from '@kieranklaassen/live-mix'

import { type Rgb, mixed, rgba } from './glass-colour'
import type { GlassKey, GlassSheet } from './glass-layout'
import { GlassGrid, type GlassLook, type GlassSizes, LIGHT_PX, drawKeys, drawLight } from './glass-still'

export type { GlassLook, GlassSizes }

/** How long a light goes on once its finger is off, and how long a place it was at shows. */
const FADE_MS = 420
const TRAIL_MS = 460
/** A landing is a little brighter than what follows. */
const FLASH_MS = 220
const TRAIL_EVERY_MS = 24
/** The places of a trail are drawn this close, and no more of them than this for one finger. */
const TRAIL_STEP_PX = 9
const TRAIL_MOST = 22
const WHITE: Rgb = [255, 255, 255]
/** How far a light is thrown, unpressed and pressed all the way, in px. */
const THROW_PX = 74
const THROW_PRESSED_PX = 92
/** A bend of this many semitones leans the light as far as it goes. */
const LEAN_FULL = 3

interface Place {
  x: number
  y: number
  atMs: number
}

interface Lit {
  x: number
  y: number
  press: number
  slide: number
  bend: number
  key: GlassKey | undefined
  sinceMs: number
  /** When its finger was lifted; null while it lies there. */
  goneMs: number | null
  trail: Place[]
}

const eased = (share: number) => share * share * (3 - 2 * share)

export class GlassPainter {
  private readonly context: CanvasRenderingContext2D | null
  private grid: GlassGrid | null = null
  private look: GlassLook | null = null
  private spill = 0
  private ratio = 1
  /** The keys at rest, the light, its white heart, and the ring round it where the lines between keys are lit. */
  private rest: HTMLCanvasElement | null = null
  private light: HTMLCanvasElement | null = null
  private heart: HTMLCanvasElement | null = null
  private around: HTMLCanvasElement | null = null
  private readonly lit = new Map<number, Lit>()
  /** The notes something holds with no finger here. */
  private standing: ReadonlySet<number> = new Set()

  constructor(private readonly canvas: HTMLCanvasElement) {
    this.context = canvas.getContext('2d')
  }

  /** Another sheet of keys, another size or another look: everything that stands still is drawn anew. */
  lay(sheet: GlassSheet, { width, height, spill, ratio }: GlassSizes, look: GlassLook): void {
    this.grid = new GlassGrid(sheet, { width, height, ratio })
    this.look = look
    this.spill = spill
    this.ratio = ratio
    const [across, down] = [Math.max(1, Math.round(width * ratio)), Math.max(1, Math.round((height + spill) * ratio))]
    if (this.canvas.width !== across) this.canvas.width = across
    if (this.canvas.height !== down) this.canvas.height = down
    this.lit.clear()
    this.rest = drawKeys(this.grid, look)
    this.light = drawLight(look.light)
    this.heart = drawLight(look.dark ? mixed(look.light, WHITE, 0.8) : mixed(look.light, WHITE, 0.94))
    this.around = drawLight(
      mixed(look.light, WHITE, look.dark ? 0.45 : 0.7),
      (out) => 0.95 * Math.exp(-4.2 * out * out) * (1 - out ** 6) * (1 - 0.86 * Math.exp(-26 * out * out)),
    )
  }

  stand(notes: Iterable<number>): void {
    this.standing = new Set(notes)
  }

  /** Draws the glass as it is now. True while anything still moves by itself. */
  draw(held: readonly GlassFinger[], timeMs: number): boolean {
    const { context, look, rest } = this
    if (!context || !look || !rest) return false
    this.follow(held, timeMs, look)
    context.setTransform(1, 0, 0, 1, 0, 0)
    context.globalAlpha = 1
    context.globalCompositeOperation = 'source-over'
    context.clearRect(0, 0, this.canvas.width, this.canvas.height)
    const down = Math.round(this.spill * this.ratio)
    context.drawImage(rest, 0, down)
    context.setTransform(this.ratio, 0, 0, this.ratio, 0, down)
    this.soften(context)
    for (const key of this.grid?.sheet.all ?? []) if (this.standing.has(key.note)) this.drawKey(context, look, key, 0.5)
    if (look.dark) context.globalCompositeOperation = 'lighter'
    for (const lit of this.lit.values()) this.drawLit(context, look, lit, timeMs)
    if (down > 0 && this.lit.size > 0) this.fadeSpill(context, down)
    return this.lit.size > 0
  }

  // What the fingers are at -------------------------------------------------------------

  private follow(held: readonly GlassFinger[], timeMs: number, look: GlassLook): void {
    const there = new Set<number>()
    for (const { finger, row, column, x, y, press, slide, bend } of held) {
      there.add(finger)
      let lit = this.lit.get(finger)
      if (!lit) {
        const key = this.grid?.sheet.all[row * this.grid.sheet.columns + column]
        lit = { x, y, press, slide, bend, key, sinceMs: timeMs, goneMs: null, trail: [] }
        this.lit.set(finger, lit)
      }
      const last = lit.trail[lit.trail.length - 1]
      if (!look.calm && (lit.x !== x || lit.y !== y) && (!last || timeMs - last.atMs >= TRAIL_EVERY_MS)) lit.trail.push({ x: lit.x, y: lit.y, atMs: timeMs })
      Object.assign(lit, { x, y, press, slide, bend })
    }
    for (const [finger, lit] of this.lit) {
      while (lit.trail.length > 0 && timeMs - lit.trail[0]!.atMs > TRAIL_MS) lit.trail.shift()
      if (there.has(finger)) continue
      lit.goneMs ??= timeMs
      if (look.calm || timeMs - lit.goneMs >= FADE_MS) this.lit.delete(finger)
    }
  }

  private drawLit(context: CanvasRenderingContext2D, look: GlassLook, lit: Lit, timeMs: number): void {
    const { light, heart, around } = this
    if (!light || !heart || !around) return
    const { x, y, press, slide } = lit
    const left = lit.goneMs === null ? 1 : 1 - eased(Math.min(1, (timeMs - lit.goneMs) / FADE_MS))
    const flash = look.calm ? 0 : Math.max(0, 1 - (timeMs - lit.sinceMs) / FLASH_MS) ** 2
    const thrown = THROW_PX + THROW_PRESSED_PX * press
    const lean = Math.min(1, Math.max(-1, lit.bend / LEAN_FULL))
    const strength = left * (look.dark ? 0.34 + 0.5 * press + 0.22 * flash : 0.5 + 0.36 * press + 0.12 * flash)

    if (lit.key) this.drawKey(context, look, lit.key, left * (0.55 + 0.45 * press))

    this.drawTrail(context, lit, timeMs, left, light, heart)

    // The light, leaning the way the note is bent: it is long that way, and its far side goes ahead of the finger.
    context.save()
    context.translate(x, y)
    context.transform(1 + 0.5 * Math.abs(lean), 0, -0.75 * lean, 1 - 0.12 * Math.abs(lean), 0.2 * lean * thrown, 0)
    context.globalAlpha = Math.min(1, strength)
    context.drawImage(light, -thrown, -thrown, 2 * thrown, 2 * thrown)
    context.restore()
    context.save()
    context.translate(x, y)
    context.transform(1 + 0.25 * Math.abs(lean), 0, -0.4 * lean, 1, 0, 0)
    const core = 15 + 16 * press
    context.globalAlpha = Math.min(1, left * (0.42 + 0.3 * slide + 0.28 * press + 0.2 * flash))
    context.drawImage(heart, -core, -core, 2 * core, 2 * core)
    context.restore()

    this.drawEdges(context, x, y, thrown * 1.05, Math.min(1, left * (0.5 + 0.35 * press)), around)
  }

  /** The hairlines a light falls on are lit by it, and go out where it does: each is a slice of the ring's picture, a hair wide, laid along the line. */
  private drawEdges(context: CanvasRenderingContext2D, x: number, y: number, reach: number, alpha: number, around: HTMLCanvasElement): void {
    if (!this.grid) return
    const { upright, level } = this.grid
    const hair = this.grid.hair / this.ratio
    const slice = (away: number) => Math.min(LIGHT_PX - 1, Math.max(0, Math.floor(((away + reach) / (2 * reach)) * LIGHT_PX)))
    context.globalAlpha = alpha
    for (const at of upright) {
      if (Math.abs(at - x) < reach) context.drawImage(around, slice(at - x), 0, 1, LIGHT_PX, at, y - reach, hair, 2 * reach)
    }
    for (const at of level) {
      if (Math.abs(at - y) < reach) context.drawImage(around, 0, slice(at - y), LIGHT_PX, 1, x - reach, at, 2 * reach, hair)
    }
  }

  /** The hairlines give way under a finger: a light that lines run through is a light behind a grid. */
  private soften(context: CanvasRenderingContext2D): void {
    if (!this.light) return
    context.globalCompositeOperation = 'destination-out'
    for (const { x, y, press, goneMs } of this.lit.values()) {
      if (goneMs !== null) continue
      const size = 46 + 26 * press
      context.globalAlpha = 0.9
      context.drawImage(this.light, x - size, y - size, 2 * size, 2 * size)
    }
    context.globalAlpha = 1
    context.globalCompositeOperation = 'source-over'
  }

  /** Where the finger was a moment ago: a tail of light, thinner and fainter the longer ago. */
  private drawTrail(context: CanvasRenderingContext2D, lit: Lit, timeMs: number, left: number, light: HTMLCanvasElement, heart: HTMLCanvasElement): void {
    let from: Place = { x: lit.x, y: lit.y, atMs: timeMs }
    let drawn = 0
    for (let index = lit.trail.length - 1; index >= 0; index -= 1) {
      const to = lit.trail[index]!
      const steps = Math.max(1, Math.round(Math.hypot(to.x - from.x, to.y - from.y) / TRAIL_STEP_PX))
      for (let step = 1; step <= steps; step += 1) {
        if (++drawn > TRAIL_MOST) return
        const way = step / steps
        const share = Math.max(0, 1 - (timeMs - (from.atMs + (to.atMs - from.atMs) * way)) / TRAIL_MS)
        const [x, y] = [from.x + (to.x - from.x) * way, from.y + (to.y - from.y) * way]
        const size = 9 + 34 * share
        context.globalAlpha = left * share * 0.26
        context.drawImage(light, x - size, y - size, 2 * size, 2 * size)
        const core = 3 + 9 * share
        context.globalAlpha = left * share * share * 0.3
        context.drawImage(heart, x - core, y - core, 2 * core, 2 * core)
      }
      from = to
    }
  }

  /** Past the edge of the glass the light only catches what lies there: faint at the edge, and soon gone. */
  private fadeSpill(context: CanvasRenderingContext2D, down: number): void {
    context.setTransform(1, 0, 0, 1, 0, 0)
    context.globalAlpha = 1
    context.globalCompositeOperation = 'destination-out'
    const away = context.createLinearGradient(0, 0, 0, down)
    away.addColorStop(0, 'rgb(0 0 0 / 1)')
    away.addColorStop(1, 'rgb(0 0 0 / 0.5)')
    context.fillStyle = away
    context.fillRect(0, 0, this.canvas.width, down)
  }

  private drawKey(context: CanvasRenderingContext2D, look: GlassLook, key: GlassKey, share: number): void {
    if (!this.grid) return
    const [left, top, width, height] = this.grid.boxOf(key)
    context.globalAlpha = share * (look.dark ? 0.13 : 0.2)
    context.fillStyle = rgba(look.light, 1)
    context.fillRect(left + 0.5, top + 0.5, width - 1, height - 1)
  }
}
