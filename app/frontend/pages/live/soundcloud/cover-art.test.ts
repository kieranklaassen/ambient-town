import { describe, expect, it } from 'vitest'

import { LOOP_LENGTH_SEC, ROOM_ROWS } from '../timeline-model'
import { coverJpeg, coverScene, paintCover, type CoverBand, type CoverCanvas, type CoverStroke } from './cover-art'
import { GRAPHITE, PAPER, fullPiece, look, piece, printOf, recorder, stroke } from './cover-testing'
import { COVER_BYTE_LIMIT, COVER_SIZE } from './track-text'

const ROW = 1 / ROOM_ROWS

/** The one band of a piece with one stroke. */
function bandOf(only: CoverStroke): CoverBand {
  const { bands } = coverScene(piece({ strokes: [only] }), look())
  expect(bands).toHaveLength(1)
  return bands[0]
}

describe('the cover as a scene', () => {
  it('is the same for the same strokes, title, seed, variation and palette', () => {
    expect(coverScene(piece(), look())).toEqual(coverScene(piece(), look()))
  })

  it('is another picture for another variation, and for another seed', () => {
    const scene = coverScene(piece(), look())
    expect(coverScene(piece(), look({ variation: 1 }))).not.toEqual(scene)
    expect(coverScene(piece({ seed: 8 }), look())).not.toEqual(scene)
  })

  it('keeps every stroke at its time whatever the variation', () => {
    const first = coverScene(piece(), look())
    const second = coverScene(piece(), look({ variation: 3 }))
    expect(second.bands.map((band) => [band.x, band.width])).toEqual(first.bands.map((band) => [band.x, band.width]))
  })

  it('puts a stroke at the start of the loop on the top row at the top left', () => {
    const band = bandOf(stroke({ startSec: 0, durationSec: 8, row: 0, rows: 2 }))
    expect(band.x).toBe(0)
    expect(band.width).toBeCloseTo(8 / LOOP_LENGTH_SEC)
    expect(band.height).toBeCloseTo(2 * ROW)
    // Within a row of the top: it may drift, never out of the square.
    expect(band.y).toBeGreaterThanOrEqual(0)
    expect(band.y).toBeLessThan(ROW)
  })

  it('puts a stroke at the end of the loop on the bottom row at the bottom right', () => {
    const band = bandOf(
      stroke({ startSec: LOOP_LENGTH_SEC - 8, durationSec: 8, row: ROOM_ROWS - 2, rows: 2 }),
    )
    expect(band.x + band.width).toBeCloseTo(1)
    expect(band.x).toBeCloseTo(0.75)
    expect(band.y + band.height).toBeLessThanOrEqual(1)
    expect(band.y + band.height).toBeGreaterThan(1 - ROW)
  })

  it('clips a stroke that overhangs the loop to the square', () => {
    const band = bandOf(stroke({ startSec: LOOP_LENGTH_SEC - 4, durationSec: 10 }))
    expect(band.x).toBeCloseTo(0.875)
    expect(band.x + band.width).toBeCloseTo(1)
    expect(band.x + band.width).toBeLessThanOrEqual(1)
  })

  it('colours a band by its brush', () => {
    expect(bandOf(stroke({ brush: 1 })).color).toBe('#5fb3a6')
    expect(bandOf(stroke({ brush: 2 })).color).toBe('#5a9ac0')
    // The brushes wrap, as the strokes on the field do.
    expect(bandOf(stroke({ brush: 7 })).color).toBe('#5fb3a6')
  })

  it('paints the loudest stroke of the piece in full and the others against it', () => {
    const { bands } = coverScene(
      piece({
        strokes: [
          stroke({ gainDb: 0 }),
          stroke({ gainDb: -20, row: 12 }),
          // The brush size is loudness too: twice the height is 6 dB more.
          stroke({ rows: 4, row: 18 }),
        ],
      }),
      look(),
    )
    expect(bands[2].weight).toBe(1)
    expect(bands[0].weight).toBeCloseTo(2 ** (-6 / 20))
    // Every 20 dB under the loudest is half, and the quietest is still there.
    expect(bands[1].weight).toBeCloseTo(bands[0].weight / 2)
    expect(bands[1].weight).toBeGreaterThan(0)
  })

  it('paints a piece of quiet strokes as heavily as a piece of loud ones', () => {
    expect(bandOf(stroke({ gainDb: -12 })).weight).toBe(1)
    expect(bandOf(stroke({ rows: 1, gainDb: -12 })).weight).toBe(1)
  })

  it('keeps the edges of a band inside its own height, so a thin stroke is not blurred away', () => {
    for (let variation = 0; variation < 12; variation += 1) {
      for (const band of coverScene(piece(), look({ variation })).bands) {
        expect(band.soft).toBeLessThanOrEqual(band.height * 0.6)
      }
    }
  })

  it('makes a stroke at the back of the room softer and longer in its ring than one in front', () => {
    const front = bandOf(stroke({ row: 0 }))
    const back = bandOf(stroke({ row: ROOM_ROWS - 2 }))
    expect(front.soft).toBeGreaterThan(0)
    expect(back.soft).toBeGreaterThan(front.soft)
    expect(front.tail).toBeGreaterThan(0)
    expect(back.tail).toBeGreaterThan(front.tail)
  })

  it('leaves a muted stroke off, as the export does', () => {
    const scene = coverScene(piece({ strokes: [stroke({ brush: 1 }), stroke({ brush: 2, muted: true })] }), look())
    expect(scene.bands.map((band) => band.color)).toEqual(['#5fb3a6'])
  })

  it('draws bands from the chords when there are no strokes', () => {
    const scene = coverScene(piece({ strokes: [], chords: ['Dm', 'G', 'Am', 'G'] }), look())
    expect(scene.bands).toHaveLength(4)
    // Each chord has its share of the loop, in order.
    expect(scene.bands.map((band) => band.x)).toEqual([0, 0.25, 0.5, 0.75])
    for (const band of scene.bands) {
      expect(band.width).toBeCloseTo(0.25)
      expect(GRAPHITE.brushes).toContain(band.color)
      expect(band.y).toBeGreaterThanOrEqual(0)
      expect(band.y + band.height).toBeLessThanOrEqual(1)
    }
    // The same chord again is the same colour at the same height.
    expect(scene.bands[3].color).toBe(scene.bands[1].color)
    expect(scene.bands[3].y).toBe(scene.bands[1].y)
    expect(scene.bands[0].color).not.toBe(scene.bands[1].color)
  })

  it('has a background and the title only when the piece has nothing at all', () => {
    const scene = coverScene(piece({ strokes: [], chords: [] }), look())
    expect(scene.bands).toEqual([])
    expect(scene.background).toBe('#232826')
    expect(scene.title).toEqual({ lines: ['Low tide'], color: '#e6ebe8' })
  })

  it('cuts the title to two lines', () => {
    const two = 'Slow water under the old bridge at night, second take of three'
    expect(coverScene(piece(), look({ title: two })).title.lines).toHaveLength(2)
    expect(coverScene(piece(), look({ title: two })).title.lines.join(' ')).toBe(two)

    const long = 'A very long evening by the water '.repeat(6).trim()
    const { lines } = coverScene(piece(), look({ title: long })).title
    expect(lines).toHaveLength(2)
    expect(lines[0].startsWith('A very long evening by the water')).toBe(true)
    expect(lines[1].endsWith('…')).toBe(true)

    expect(coverScene(piece(), look({ title: '  ' })).title.lines).toEqual([])
  })

  it('does not cut a line of the title through the middle of an emoji', () => {
    // A line is cut at 45 units: the emoji that begins there is left off whole, not drawn as half of one.
    const title = `${'a'.repeat(44)}\u{1F327}\u{1F327}\u{1F327}`
    expect(coverScene(piece(), look({ title })).title.lines).toEqual([`${'a'.repeat(44)}…`])
  })
})

// The painter ----------------------------------------------------------------------

describe('painting the cover', () => {
  it('fills the whole square with the background first, 1400 pixels unless told otherwise', () => {
    const scene = coverScene(piece(), look())
    const full = recorder()
    paintCover(full.context, scene)
    expect(full.rects[0]).toEqual({ x: 0, y: 0, w: COVER_SIZE, h: COVER_SIZE, fill: '#232826', alpha: 1 })
    // The grain is over it, on the square.
    expect(full.rects.length).toBeGreaterThan(1)
    for (const rect of full.rects) {
      expect(rect.x + rect.w).toBeGreaterThanOrEqual(0)
      expect(rect.x).toBeLessThanOrEqual(COVER_SIZE)
    }

    const small = recorder()
    paintCover(small.context, scene, 140)
    expect(small.rects[0]).toEqual({ x: 0, y: 0, w: 140, h: 140, fill: '#232826', alpha: 1 })
  })

  it('issues one fill per band, in its colour at its weight, where the scene puts it', () => {
    const scene = coverScene(piece(), look())
    const { context, fills } = recorder()
    paintCover(context, scene, 1000)
    expect(fills).toHaveLength(3)
    fills.forEach((fill, index) => {
      const band = scene.bands[index]
      expect(fill.fill).toBe(band.color)
      expect(fill.alpha).toBeCloseTo(band.weight)
      // As tall as the band, on its rows.
      expect(fill.top).toBeCloseTo(band.y * 1000)
      expect(fill.bottom).toBeCloseTo((band.y + band.height) * 1000)
      // It comes in a little before the stroke starts and rings on past its end by its tail.
      expect(fill.left).toBeLessThanOrEqual(band.x * 1000)
      expect(fill.left).toBeGreaterThan((band.x - band.height) * 1000)
      expect(fill.right).toBeCloseTo((band.x + band.width + band.tail) * 1000)
    })
  })

  it('draws the title small at the bottom left, in the ink', () => {
    const title = 'Slow water under the old bridge at night, second take of three'
    const scene = coverScene(piece(), look({ title }))
    const { context, texts } = recorder()
    paintCover(context, scene, 1000)
    expect(texts.map((entry) => entry.text)).toEqual(scene.title.lines)
    for (const entry of texts) {
      expect(entry.fill).toBe('#e6ebe8')
      expect(entry.shadowed).toBe(false)
      expect(entry.x).toBeLessThan(100)
      expect(entry.y).toBeGreaterThan(800)
      expect(entry.y).toBeLessThan(1000)
      expect(parseFloat(entry.font)).toBeLessThanOrEqual(40)
    }
    // The second line sits under the first.
    expect(texts[1].y).toBeGreaterThan(texts[0].y)
  })

  it('draws no bands and still the title for a piece with nothing on it', () => {
    const scene = coverScene(piece({ strokes: [], chords: [] }), look())
    const { context, fills, texts } = recorder()
    paintCover(context, scene)
    expect(fills).toEqual([])
    expect(texts.map((entry) => entry.text)).toEqual(['Low tide'])
  })
})

// The file -------------------------------------------------------------------------

/** A canvas whose JPEG weighs what `bytesAt` says for the quality asked. */
function canvasOf(bytesAt: (quality: number) => number) {
  const asked: { type: string | undefined; quality: number }[] = []
  const canvas: CoverCanvas = {
    toBlob(callback, type, quality) {
      asked.push({ type, quality: quality as number })
      callback(new Blob([new Uint8Array(bytesAt(quality as number))], { type }))
    },
  }
  return { canvas, asked }
}

describe('the cover as a JPEG', () => {
  it('is the first one made when that is under the limit', async () => {
    const { canvas, asked } = canvasOf(() => 400_000)
    const blob = await coverJpeg(canvas)
    expect(blob.size).toBe(400_000)
    expect(blob.type).toBe('image/jpeg')
    expect(asked).toHaveLength(1)
    expect(asked[0].type).toBe('image/jpeg')
  })

  it('lowers the quality in steps until the file is under the limit, and stops there', async () => {
    // Under the limit from a quality of 0.7 down.
    const { canvas, asked } = canvasOf((quality) => (quality > 0.7 ? COVER_BYTE_LIMIT + 1 : COVER_BYTE_LIMIT - 1))
    const blob = await coverJpeg(canvas)
    expect(blob.size).toBeLessThan(COVER_BYTE_LIMIT)
    const qualities = asked.map((entry) => entry.quality)
    expect(qualities.length).toBeGreaterThan(1)
    // Each try is lower than the one before, and only the last is under the limit.
    expect(qualities).toEqual([...qualities].sort((a, b) => b - a))
    expect(new Set(qualities).size).toBe(qualities.length)
    expect(qualities.filter((quality) => quality <= 0.7)).toHaveLength(1)
  })

  it('says so when the canvas gives no image', async () => {
    const canvas: CoverCanvas = { toBlob: (callback) => callback(null) }
    await expect(coverJpeg(canvas)).rejects.toThrow('The cover could not be made into an image.')
  })
})

describe('the cover with nothing chosen', () => {
  // The cover every piece had before there was a style, a ground or a texture to choose, as prints taken from it
  // then: of the scene, and of what is painted of it at 700 pixels. A piece published or uploaded with nothing
  // chosen must go on getting that picture, so a print that changes here is a change to covers already out.
  it.each([
    ['three strokes', piece(), 0, GRAPHITE, '3d162569', '3813f6c4'],
    ['three strokes, another variation', piece(), 3, GRAPHITE, 'd64376d8', '9a030754'],
    ['three strokes on a light field', piece(), 0, PAPER, 'f10e0da3', '3a78397c'],
    ['chords alone', piece({ strokes: [] }), 0, GRAPHITE, 'c692fe19', '2d720040'],
    ['chords alone, another variation', piece({ strokes: [] }), 3, GRAPHITE, 'f82c42ef', '01ff364e'],
    ['twelve strokes', fullPiece(), 0, GRAPHITE, 'fea15d6f', '22bf7578'],
    ['twelve strokes, another variation', fullPiece(), 3, GRAPHITE, 'd553a8ad', 'd0ac3f32'],
  ] as const)('is the picture it always was: %s', (_name, cover, variation, palette, sceneWas, paintWas) => {
    const scene = coverScene(cover, { title: 'Low tide', variation, palette })
    const { background, bands, grain, title } = scene
    expect(printOf({ background, bands, grain, title })).toBe(sceneWas)
    // What has come since is empty on it.
    expect(scene.washes).toEqual([])
    expect(scene.marks).toEqual([])
    expect(scene.noise).toBeNull()
    const { context, rects, fills, strokes, texts, images, order } = recorder()
    paintCover(context, scene, 700)
    expect(printOf({ rects, fills, strokes, texts, images, order })).toBe(paintWas)
    // Brush, Plain and Tape by name are that same cover.
    expect(coverScene(cover, { title: 'Low tide', variation, palette, style: 'brush', ground: 'plain', texture: 'tape' })).toEqual(scene)
  })

  it('tells one picture from another by its print', () => {
    expect(printOf({ at: 0.1 })).toBe(printOf({ at: 0.1 + 1e-12 }))
    expect(printOf({ at: 0.1 })).not.toBe(printOf({ at: 0.1001 }))
    expect(printOf(coverScene(piece(), look()))).not.toBe(printOf(coverScene(piece(), look({ variation: 1 }))))
  })
})
