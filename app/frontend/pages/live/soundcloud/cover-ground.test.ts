import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  COVER_GROUNDS,
  COVER_GROUND_WORDS,
  COVER_STYLES,
  COVER_TEXTURES,
  COVER_TEXTURE_WORDS,
  coverScene,
  isCoverGround,
  isCoverTexture,
  paintCover,
  type CoverGround,
  type CoverPool,
  type CoverScene,
  type CoverTexture,
  type CoverWash,
} from './cover-art'
import { lightnessOf, rgbOf } from './cover-colour'
import { GRAPHITE, PAPER, look, piece, recorder, stroke, type RecordedGradient } from './cover-testing'

const scene = (patch: Parameters<typeof look>[0] = {}, of = piece()): CoverScene => coverScene(of, look(patch))
const pools = (washes: readonly CoverWash[]) => washes.filter((wash): wash is CoverPool & { kind: 'pool' } => wash.kind === 'pool')
const fade = (washes: readonly CoverWash[]) => washes.find((wash) => wash.kind === 'fade') as Extract<CoverWash, { kind: 'fade' }>

/** How far a colour is from grey: the spread of its red, green and blue. */
function strength(color: string): number {
  const rgb = rgbOf(color)!
  return Math.max(...rgb) - Math.min(...rgb)
}

describe('the grounds and the textures of the cover', () => {
  it('has four of each, the first the one a cover has always had, each with a name and a line', () => {
    expect(COVER_GROUNDS).toEqual(['plain', 'fade', 'mesh', 'glow'])
    expect(COVER_TEXTURES).toEqual(['tape', 'film', 'paper', 'none'])
    for (const ground of COVER_GROUNDS) {
      expect(COVER_GROUND_WORDS[ground].label).toMatch(/^[A-Z][a-z]+$/)
      expect(COVER_GROUND_WORDS[ground].info.length).toBeGreaterThan(20)
    }
    for (const texture of COVER_TEXTURES) {
      expect(COVER_TEXTURE_WORDS[texture].label).toMatch(/^[A-Z][a-z]+$/)
      expect(COVER_TEXTURE_WORDS[texture].info.length).toBeGreaterThan(20)
    }
    expect(isCoverGround('mesh')).toBe(true)
    expect(isCoverGround('tape')).toBe(false)
    expect(isCoverGround(undefined)).toBe(false)
    expect(isCoverTexture('paper')).toBe(true)
    expect(isCoverTexture('mesh')).toBe(false)
    expect(isCoverTexture(null)).toBe(false)
  })

  it('draws the cover it always drew when nothing is chosen: Brush on a plain ground under tape', () => {
    const plain = scene()
    expect(scene({ style: 'brush', ground: 'plain', texture: 'tape' })).toEqual(plain)
    expect(plain.background).toBe(GRAPHITE.background)
    expect(plain.washes).toEqual([])
    expect(plain.marks).toEqual([])
    expect(plain.noise).toBeNull()
    expect(plain.bands).toHaveLength(3)
    expect(plain.grain).toHaveLength(1920)
  })

  it('leaves the drawing of the sound alone whatever the ground and the texture', () => {
    for (const style of COVER_STYLES) {
      const first = scene({ style })
      for (const ground of COVER_GROUNDS) {
        for (const texture of COVER_TEXTURES) {
          const other = scene({ style, ground, texture })
          expect(other.bands, `${style} ${ground} ${texture}`).toEqual(first.bands)
          expect(other.marks, `${style} ${ground} ${texture}`).toEqual(first.marks)
        }
      }
    }
  })

  it('leaves the texture alone whatever the ground, but for the breath of noise under a ground that fades', () => {
    for (const texture of COVER_TEXTURES) {
      const first = scene({ texture })
      for (const ground of COVER_GROUNDS) expect(scene({ texture, ground }).grain).toEqual(first.grain)
    }
  })
})

describe('the ground', () => {
  it.each(COVER_GROUNDS)('%s is the same for the same piece', (ground) => {
    expect(scene({ ground })).toEqual(scene({ ground }))
  })

  it('fades from the leading sound\'s colour to the second\'s, both kept near the field', () => {
    const { background, washes } = scene({ ground: 'fade' })
    expect(washes).toHaveLength(1)
    const { stops, angle } = fade(washes)
    expect(stops.map((stop) => stop.at)).toEqual([0, 0.2, 0.4, 0.6, 0.8, 1])
    expect(Number.isFinite(angle)).toBe(true)
    // What shows where the fade ends is under it too.
    expect(background).toBe(stops[stops.length - 1].color)
    // Both ends carry colour and stay dark: the marks in the sounds' own colours stand on them.
    for (const end of [stops[0].color, stops[5].color]) {
      expect(strength(end)).toBeGreaterThan(strength(GRAPHITE.background))
      expect(lightnessOf(end)).toBeLessThan(lightnessOf(GRAPHITE.brushes[0]) - 0.15)
    }
    expect(stops[0].color).not.toBe(stops[5].color)
  })

  it('turns the fade with every Another: one of eight ways and a little off it, three ways on from the last', () => {
    const angles = Array.from({ length: 12 }, (_, variation) => fade(scene({ ground: 'fade', variation }).washes).angle)
    const ways = angles.map((angle) => ((Math.round(angle / (Math.PI / 4)) % 8) + 8) % 8)
    // Eight covers in a row run all eight ways.
    expect(new Set(ways.slice(0, 8)).size).toBe(8)
    ways.slice(1).forEach((way, at) => expect((way - ways[at] + 8) % 8, `variation ${at + 1}`).toBe(3))
    for (const angle of angles) {
      expect(angle).toBeGreaterThan(-0.16)
      expect(angle).toBeLessThan(2 * Math.PI)
      expect(Math.abs(angle / (Math.PI / 4) - Math.round(angle / (Math.PI / 4)))).toBeGreaterThan(0)
    }
    // Which way the first runs is the piece's own.
    const first = (seed: number) => Math.round(fade(scene({ ground: 'fade' }, piece({ seed })).washes).angle / (Math.PI / 4))
    expect(new Set([1, 2, 3, 4, 5, 6, 7, 8, 9, 10].map(first)).size).toBeGreaterThan(2)
  })

  it('lays a mesh of one pool for each leading sound, where that sound sits on the field', () => {
    const early = stroke({ brush: 1, startSec: 2, durationSec: 6, row: 2, rows: 3 })
    const late = stroke({ brush: 2, startSec: 22, durationSec: 4, row: 19, rows: 3 })
    const washes = pools(scene({ ground: 'mesh' }, piece({ strokes: [early, late] })).washes)
    expect(washes).toHaveLength(2)
    const [upper, lower] = [...washes].sort((a, b) => a.y - b.y)
    expect(upper.x).toBeLessThan(lower.x)
    expect(upper.y).toBeLessThan(0.4)
    expect(lower.y).toBeGreaterThan(0.6)
    for (const pool of washes) {
      expect(pool.r).toBeGreaterThan(0.3)
      expect(pool.alpha).toBeLessThanOrEqual(1)
    }
  })

  it('has three pools at most, and a second faint one when the piece is one sound', () => {
    const many = piece({ strokes: [1, 2, 3, 4, 5].map((brush) => stroke({ brush, row: brush * 4 })) })
    expect(pools(scene({ ground: 'mesh' }, many).washes)).toHaveLength(3)
    expect(pools(scene({ ground: 'mesh' }, piece({ strokes: [stroke()] })).washes)).toHaveLength(2)
  })

  it('lights a glow from where the piece is heaviest and darkens toward the edges', () => {
    const low = scene({ ground: 'glow' }, piece({ strokes: [stroke({ row: 20, rows: 3, startSec: 24, durationSec: 6 })] }))
    const [pool] = pools(low.washes)
    expect(low.washes).toHaveLength(1)
    expect(pool.x).toBeGreaterThan(0.5)
    expect(pool.y).toBeGreaterThan(0.5)
    // Pulled toward the middle: never out at the edge itself.
    expect(pool.x).toBeLessThan(0.85)
    expect(pool.y).toBeLessThan(0.85)
    expect(lightnessOf(low.background)).toBeLessThan(lightnessOf(GRAPHITE.background))
    expect(lightnessOf(pool.color)).toBeGreaterThan(lightnessOf(low.background))
  })

  it('keeps a light field light: its glow and its fade are pale shades', () => {
    for (const ground of ['fade', 'mesh', 'glow'] as const) {
      const light = scene({ ground, palette: PAPER })
      expect(lightnessOf(light.background), ground).toBeGreaterThan(0.85)
      for (const pool of pools(light.washes)) expect(lightnessOf(pool.color), ground).toBeGreaterThan(0.85)
      for (const stop of fade(light.washes)?.stops ?? []) expect(lightnessOf(stop.color), ground).toBeGreaterThan(0.85)
    }
  })

  it.each(['fade', 'mesh', 'glow'] as const)('%s gives a piece with nothing on it a ground all the same, a breath of the text colour', (ground) => {
    const empty = scene({ ground }, piece({ strokes: [], chords: [] }))
    expect(empty.washes.length).toBeGreaterThan(0)
    expect(Math.abs(lightnessOf(empty.background) - lightnessOf(GRAPHITE.background))).toBeLessThan(0.2)
    for (const pool of pools(empty.washes)) {
      expect([pool.x, pool.y, pool.r].every(Number.isFinite)).toBe(true)
      expect(lightnessOf(pool.color)).toBeLessThan(0.5)
    }
  })

  it.each(['fade', 'mesh', 'glow'] as const)('%s takes a sound the theme has no colour for as the text colour', (ground) => {
    // Brush 0 is no brush of the theme's.
    const drawn = scene({ ground }, piece({ strokes: [stroke({ brush: 0 })] }))
    expect(drawn.background).toMatch(/^#[0-9a-f]{6}$/)
    for (const pool of pools(drawn.washes)) expect(pool.color).toMatch(/^#[0-9a-f]{6}$/)
    for (const stop of fade(drawn.washes)?.stops ?? []) expect(stop.color).toMatch(/^#[0-9a-f]{6}$/)
    // Brush itself is handed the piece as it is.
    expect(drawn.bands).toEqual(scene({}, piece({ strokes: [stroke({ brush: 0 })] })).bands)
  })

  it('draws a ground on a palette that is not hex without mixing it', () => {
    const named = { background: 'black', ink: 'white', brushes: ['teal', 'navy'] }
    for (const ground of COVER_GROUNDS) {
      const drawn = scene({ ground, palette: named })
      expect(drawn.background).toBe('black')
      const { context } = recorder()
      expect(() => paintCover(context, drawn, 200)).not.toThrow()
    }
  })
})

describe('the texture', () => {
  const textured = (texture: CoverTexture, ground: CoverGround = 'plain') => scene({ texture, ground })

  it('is hairlines and dust for tape, nothing but grain for film, short fibres both ways for paper, and nothing for none', () => {
    expect(textured('tape').grain).toHaveLength(1920)
    expect(textured('tape').noise).toBeNull()

    expect(textured('film').grain).toEqual([])
    expect(textured('film').noise).toMatchObject({ amount: 1 })

    const paper = textured('paper')
    expect(paper.grain).toHaveLength(900)
    const across = paper.grain.filter((mark) => mark.width > mark.height).length
    expect(across).toBeGreaterThan(300)
    expect(across).toBeLessThan(600)
    for (const mark of paper.grain) expect(Math.max(mark.width, mark.height)).toBeLessThan(0.04)
    // Paper's grain is finer and fainter than film's.
    expect(paper.noise!.amount).toBeLessThan(textured('film').noise!.amount)
    expect(paper.noise!.cell).toBeLessThan(textured('film').noise!.cell)

    expect(textured('none').grain).toEqual([])
    expect(textured('none').noise).toBeNull()
  })

  it('gives a ground that fades a breath of noise under any texture, so it shows no stripes', () => {
    for (const ground of ['fade', 'mesh', 'glow'] as const) {
      expect(textured('none', ground).noise).toMatchObject({ amount: 0.07 })
      expect(textured('tape', ground).noise).toMatchObject({ amount: 0.07 })
      // Film and paper keep their own.
      expect(textured('film', ground).noise).toMatchObject({ amount: 1 })
      expect(textured('paper', ground).noise).toMatchObject({ amount: 0.5 })
    }
  })

  it('holds back the grains that would grey the ground: the light ones on a dark field, the dark ones on a light field', () => {
    const dark = textured('film').noise!
    expect(dark.light).toBeLessThan(dark.dark)
    expect(dark.light).toBeGreaterThan(0.4)
    expect(dark.dark).toBeLessThanOrEqual(1)
    const light = scene({ texture: 'film', palette: PAPER }).noise!
    expect(light.dark).toBeLessThan(light.light)
    expect(light.dark).toBeGreaterThan(0.4)
    expect(light.light).toBeLessThanOrEqual(1)
    // A palette that is not hex counts as a mid grey: neither is held back more than the other.
    const named = scene({ texture: 'film', palette: { background: 'black', ink: 'white', brushes: ['teal'] } }).noise!
    expect(named.light).toBe(named.dark)
  })

  it('seeds its noise from the piece and the variation', () => {
    const seed = (patch: Parameters<typeof look>[0], of = piece()) => scene({ texture: 'film', ...patch }, of).noise!.seed
    expect(seed({})).toBe(seed({}))
    expect(Number.isInteger(seed({}))).toBe(true)
    expect(seed({ variation: 1 })).not.toBe(seed({}))
    expect(seed({}, piece({ seed: 8 }))).not.toBe(seed({}))
  })
})

describe('painting a ground, a style and a texture', () => {
  afterEach(() => vi.unstubAllGlobals())

  it('paints a fade over the whole square, corner to corner at its angle', () => {
    const drawn = scene({ ground: 'fade', texture: 'none' })
    const { context, rects } = recorder()
    paintCover(context, drawn, 1000)
    expect(rects[0]).toMatchObject({ x: 0, y: 0, w: 1000, h: 1000, fill: drawn.background })
    const wash = rects[1]
    expect(wash).toMatchObject({ x: 0, y: 0, w: 1000, h: 1000, alpha: 1 })
    const gradient = wash.fill as RecordedGradient
    expect(gradient.kind).toBe('linear')
    expect(gradient.stops).toEqual(fade(drawn.washes).stops)
    // Its line goes through the middle of the square, and its ends are at least the square's side apart.
    const [x0, y0, x1, y1] = gradient.at
    expect((x0 + x1) / 2).toBeCloseTo(500)
    expect((y0 + y1) / 2).toBeCloseTo(500)
    expect(Math.hypot(x1 - x0, y1 - y0)).toBeGreaterThanOrEqual(999)
  })

  it('paints a pool as a round gradient of its colour that thins out to nothing at its rim', () => {
    const drawn = scene({ ground: 'glow', texture: 'none' })
    const [pool] = pools(drawn.washes)
    const { context, rects } = recorder()
    paintCover(context, drawn, 1000)
    const wash = rects[1]
    expect(wash.alpha).toBe(pool.alpha)
    expect(wash.w).toBeCloseTo(2 * pool.r * 1000)
    const gradient = wash.fill as RecordedGradient
    expect(gradient.kind).toBe('radial')
    expect(gradient.at).toEqual([pool.x * 1000, pool.y * 1000, 0, pool.x * 1000, pool.y * 1000, pool.r * 1000])
    const alphas = gradient.stops.map((stop) => Number(/([\d.]+)\)$/.exec(stop.color)![1]))
    expect(alphas[0]).toBe(1)
    expect(alphas[alphas.length - 1]).toBe(0)
    expect([...alphas].sort((a, b) => b - a)).toEqual(alphas)
    // The same colour all the way out: no grey on the way to nothing.
    expect(new Set(gradient.stops.map((stop) => stop.color.replace(/[\d.]+\)$/, ''))).size).toBe(1)
  })

  it('paints the ground, then the sound, then the texture, then the title', () => {
    const drawn = scene({ style: 'threads', ground: 'mesh', texture: 'paper' })
    const { context, order, strokes, rects } = recorder()
    paintCover(context, drawn, 1000)
    const washes = drawn.washes.length
    expect(order.slice(0, 1 + washes)).toEqual(Array(1 + washes).fill('rect'))
    expect(order.slice(1 + washes, 1 + washes + drawn.marks.length)).toEqual(Array(drawn.marks.length).fill('stroke'))
    expect(order.slice(1 + washes + drawn.marks.length, -1)).toEqual(Array(drawn.grain.length).fill('rect'))
    expect(order[order.length - 1]).toBe('text')
    expect(strokes).toHaveLength(drawn.marks.length)
    expect(rects).toHaveLength(1 + washes + drawn.grain.length)
    // A line is drawn round at its ends and its turns, as wide as the scene says.
    const first = drawn.marks[0] as Extract<(typeof drawn.marks)[number], { kind: 'line' }>
    expect(strokes[0]).toMatchObject({ stroke: first.color, alpha: first.alpha, cap: 'round', join: 'round' })
    expect(strokes[0].width).toBeCloseTo(first.width * 1000)
  })

  it('paints each kind of mark where the scene puts it: a dot as a circle, a shape filled, a pool as a gradient', () => {
    const size = 1000
    const dots = scene({ style: 'dots', texture: 'none' })
    const dotted = recorder()
    paintCover(dotted.context, dots, size)
    expect(dotted.fills).toHaveLength(dots.marks.length)
    const dot = dots.marks[0] as Extract<(typeof dots.marks)[number], { kind: 'dot' }>
    expect(dotted.fills[0]).toMatchObject({ fill: dot.color, alpha: dot.alpha })
    expect(dotted.fills[0].left).toBeCloseTo((dot.x - dot.r) * size)
    expect(dotted.fills[0].bottom).toBeCloseTo((dot.y + dot.r) * size)

    const stream = scene({ style: 'stream', texture: 'none' })
    const streamed = recorder()
    paintCover(streamed.context, stream, size)
    expect(streamed.fills.map((fill) => fill.fill)).toEqual(stream.marks.map((mark) => mark.color))
    // Its paint lands from past one side of the square to past the other.
    expect(streamed.fills[0].left).toBeLessThan(0)
    expect(streamed.fills[0].right).toBeGreaterThan(size)

    const haze = scene({ style: 'haze', texture: 'none' })
    const hazed = recorder()
    paintCover(hazed.context, haze, size)
    expect(hazed.rects).toHaveLength(1 + haze.marks.length)
    expect((hazed.rects[1].fill as RecordedGradient).kind).toBe('radial')
  })

  it('leaves no shadow on the marks of a style with hard edges', () => {
    const { context, order } = recorder()
    paintCover(context, scene({ style: 'grains', texture: 'none' }), 400)
    expect(order).toContain('fill')
    expect(context.shadowOffsetX).toBe(0)
    expect(context.shadowBlur).toBe(0)
    expect(context.shadowColor).toBe('transparent')
  })

  it('paints a soft shape as a band is painted: as the shadow of an outline that is off the canvas', () => {
    const size = 1000
    const drawn = scene({ style: 'stream', texture: 'none' })
    const first = drawn.marks[0] as Extract<(typeof drawn.marks)[number], { kind: 'shape' }>
    // What the canvas is told at each fill: where the outline itself is, and the shadow it throws.
    const { context } = recorder()
    const seen: { left: number; right: number; offset: number; blur: number; shadow: string }[] = []
    let xs: number[] = []
    const { beginPath, moveTo, lineTo, fill } = context
    context.beginPath = () => {
      xs = []
      beginPath.call(context)
    }
    context.moveTo = (x, y) => {
      xs.push(x)
      moveTo.call(context, x, y)
    }
    context.lineTo = (x, y) => {
      xs.push(x)
      lineTo.call(context, x, y)
    }
    context.fill = () => {
      seen.push({
        left: Math.min(...xs),
        right: Math.max(...xs),
        offset: context.shadowOffsetX,
        blur: context.shadowBlur,
        shadow: context.shadowColor,
      })
      fill.call(context)
    }
    paintCover(context, drawn, size)
    expect(seen).toHaveLength(drawn.marks.length)
    // The outline is wholly off the canvas to the left, and its shadow is thrown back by as much.
    expect(seen[0].right).toBeLessThan(0)
    expect(seen[0].left + seen[0].offset).toBeCloseTo(Math.min(...first.points.filter((_, at) => at % 2 === 0)) * size)
    expect(seen[0].blur).toBeCloseTo(first.soft! * size * 2)
    expect(seen[0].shadow).toBe(first.color)
    // Nothing after it is painted with that shadow: the title is not blurred.
    expect(context.shadowOffsetX).toBe(0)
    expect(context.shadowBlur).toBe(0)
    expect(context.shadowColor).toBe('transparent')
  })

  it('leaves the noise off where there is no canvas to make it on, and draws the rest', () => {
    const { context, images, texts } = recorder()
    paintCover(context, scene({ texture: 'film' }), 400)
    expect(images).toEqual([])
    expect(texts).toHaveLength(1)
  })

  describe('with a canvas for the noise', () => {
    /** A stand-in for the page: every canvas it makes is kept, with the grain put on it. */
    function page() {
      const tiles: { width: number; height: number; data: Uint8ClampedArray | null }[] = []
      vi.stubGlobal('document', {
        createElement: () => {
          const tile: (typeof tiles)[number] & { getContext: () => unknown } = {
            width: 0,
            height: 0,
            data: null,
            getContext: () => ({
              createImageData: (width: number, height: number) => ({ data: new Uint8ClampedArray(width * height * 4) }),
              putImageData: (image: { data: Uint8ClampedArray }) => void (tile.data = image.data),
            }),
          }
          tiles.push(tile)
          return tile
        },
      })
      return tiles
    }

    it('lays one tile of grain side by side over the whole square, after the marks and before the title', () => {
      const tiles = page()
      const drawn = scene({ texture: 'film', variation: 31 })
      const { context, images, order } = recorder()
      paintCover(context, drawn, 1400)
      expect(tiles).toHaveLength(1)
      expect(tiles[0]).toMatchObject({ width: 256, height: 256 })
      // A grain of film is 2.6 pixels of the full cover, so a tile is 665.6 across and nine cover the square.
      expect(images).toHaveLength(9)
      expect(images[0]).toMatchObject({ x: 0, y: 0, alpha: 1 })
      expect(images[0].w).toBeCloseTo(256 * 2.6)
      expect(Math.max(...images.map((image) => image.x + image.w))).toBeGreaterThanOrEqual(1400)
      expect(order.lastIndexOf('image')).toBe(order.length - 2)
      expect(order[order.length - 1]).toBe('text')
      expect(order.indexOf('image')).toBeGreaterThan(order.lastIndexOf('fill'))
    })

    it('makes the grain white and black only, more of it faint than strong, and none over a fifth', () => {
      const tiles = page()
      paintCover(recorder().context, scene({ texture: 'film', variation: 32 }), 400)
      const data = tiles[0].data!
      let light = 0
      let faint = 0
      let strongest = 0
      for (let at = 0; at < data.length; at += 4) {
        expect(data[at] === 0 || data[at] === 255).toBe(true)
        expect(data[at + 1]).toBe(data[at])
        expect(data[at + 2]).toBe(data[at])
        if (data[at] === 255) light += 1
        if (data[at + 3] < 0.1 * 255) faint += 1
        strongest = Math.max(strongest, data[at + 3])
      }
      const grains = data.length / 4
      // As many light grains as dark ones.
      expect(light / grains).toBeGreaterThan(0.48)
      expect(light / grains).toBeLessThan(0.52)
      expect(faint / grains).toBeGreaterThan(0.6)
      expect(strongest).toBeLessThanOrEqual(0.2 * 255)
      // On this dark field the light grains are the fainter: the strongest of them is under the strongest dark one.
      let lightest = 0
      let darkest = 0
      for (let at = 0; at < data.length; at += 4) {
        if (data[at] === 255) lightest = Math.max(lightest, data[at + 3])
        else darkest = Math.max(darkest, data[at + 3])
      }
      expect(lightest).toBeLessThan(darkest * 0.8)
    })

    it('is as coarse against the square at any size, and makes the tile once for a scene painted again', () => {
      const tiles = page()
      const drawn = scene({ texture: 'film', variation: 33 })
      const small = recorder()
      paintCover(small.context, drawn, 140)
      paintCover(small.context, drawn, 140)
      expect(tiles).toHaveLength(1)
      expect(small.images[0].w).toBeCloseTo((256 * 2.6) / 10)
      // Another variation is other grain.
      paintCover(recorder().context, scene({ texture: 'film', variation: 34 }), 140)
      expect(tiles).toHaveLength(2)
    })

    it('draws the cover without its noise and its pools on a canvas that makes neither', () => {
      // A stand-in that takes every call and gives nothing back, as some tests of the page use.
      const hollow = new Proxy({}, { get: () => () => undefined, set: () => true })
      vi.stubGlobal('document', { createElement: () => ({ getContext: () => hollow }) })
      for (const ground of COVER_GROUNDS) {
        const drawn = scene({ style: 'haze', ground, texture: 'paper', variation: 36 })
        expect(() => paintCover(hollow as never, drawn, 400), ground).not.toThrow()
      }
    })

    it('draws the cover without its noise where the canvas gives no context', () => {
      vi.stubGlobal('document', { createElement: () => ({ getContext: () => null }) })
      const { context, images, texts } = recorder()
      expect(() => paintCover(context, scene({ texture: 'film', variation: 35 }), 400)).not.toThrow()
      expect(images).toEqual([])
      expect(texts).toHaveLength(1)
    })
  })
})

describe('the grain on a ground that fades', () => {
  afterEach(() => vi.unstubAllGlobals())

  /** A stand-in for the page whose canvases write down what is drawn on them. */
  function page() {
    const canvases: (ReturnType<typeof recorder> & { width: number; height: number })[] = []
    vi.stubGlobal('document', {
      createElement: () => {
        const drawn = recorder()
        const canvas = {
          ...drawn,
          width: 0,
          height: 0,
          // The recorder's own context, so what it is set to is what it writes down.
          getContext: () =>
            Object.assign(drawn.context, {
              createImageData: (width: number, height: number) => ({ data: new Uint8ClampedArray(width * height * 4) }),
              putImageData: () => {},
            }),
        }
        canvases.push(canvas)
        return canvas
      },
    })
    return canvases
  }

  it.each(['tape', 'paper'] as const)('knocks the %s out to the ground as it is under each mark, not to one colour', (texture) => {
    const canvases = page()
    const size = 700
    const drawn = scene({ ground: 'glow', texture, variation: 41 })
    const knocked = drawn.grain.filter((mark) => mark.tone === 'ground')
    expect(knocked.length).toBeGreaterThan(100)
    const { context, rects, patterns } = recorder()
    paintCover(context, drawn, size)

    // The ground alone was painted on a canvas of its own, as large as the cover: its colour and its washes, no more.
    const ground = canvases.find((canvas) => canvas.rects.length > 0)!
    expect(ground).toMatchObject({ width: size, height: size })
    expect(ground.rects).toHaveLength(1 + drawn.washes.length)
    expect(ground.rects[0]).toMatchObject({ x: 0, y: 0, w: size, h: size, fill: drawn.background })
    expect(ground.fills).toEqual([])
    // It is made into one paint, laid once at the cover's own corner.
    expect(patterns).toEqual([{ kind: 'pattern', of: ground, repeat: 'no-repeat' }])

    // Each mark knocked out is filled with it, where the mark is; the marks in the text colour are painted as ever.
    const grain = rects.slice(1 + drawn.washes.length)
    expect(grain).toHaveLength(drawn.grain.length)
    drawn.grain.forEach((mark, at) => {
      expect(grain[at].fill).toBe(mark.tone === 'ground' ? patterns[0] : GRAPHITE.ink)
      expect(grain[at].alpha).toBe(mark.alpha)
      expect(grain[at].x).toBeCloseTo(mark.x * size)
      expect(grain[at].w).toBeCloseTo(mark.width * size)
    })
  })

  it('paints the grain as it always did on a plain ground: no canvas is made for it', () => {
    const canvases = page()
    const drawn = scene({ texture: 'tape' })
    const { context, images, rects, patterns } = recorder()
    paintCover(context, drawn, 700)
    expect(canvases).toEqual([])
    expect(images).toEqual([])
    expect(patterns).toEqual([])
    expect(rects).toHaveLength(1 + drawn.grain.length)
  })

  it('makes no canvas for a ground that fades under a texture with no marks', () => {
    const canvases = page()
    paintCover(recorder().context, scene({ ground: 'mesh', texture: 'none', variation: 42 }), 700)
    // The one canvas is the tile of noise.
    expect(canvases).toHaveLength(1)
    expect(canvases[0].rects).toEqual([])
  })

  it('knocks the grain out to the colour under the washes where there is no canvas to paint the ground on', () => {
    const drawn = scene({ ground: 'fade', texture: 'tape' })
    const { context, images, rects, patterns } = recorder()
    paintCover(context, drawn, 700)
    expect(images).toEqual([])
    expect(patterns).toEqual([])
    expect(rects).toHaveLength(1 + drawn.washes.length + drawn.grain.length)
    expect(rects.some((rect) => rect.fill === drawn.background && rect.w < 700)).toBe(true)
  })
})
