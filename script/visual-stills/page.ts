// The page the stills are drawn on (`make.mjs`): one style at a time, as it draws itself, at one moment of the
// engine's stand-in piece, in the palette a new piece has.

import { sampleFrame, VISUAL_STYLES, VisualDesk, visualPalette, visualRig } from '@kieranklaassen/live-mix/visuals'

const W = 480
const H = 270
/** The moment of the stand-in piece it is drawn at, in milliseconds: one with most of it sounding. */
const AT_MS = 6200

function moment() {
  const palette = visualPalette('soft')
  const desk = new VisualDesk(() => ({
    set: { palette: palette.id, grain: 0, list: [], pedals: [] },
    playheadSec: 0,
    pieceSec: 16,
    beatSec: 0.5,
    playing: false,
    strokes: [],
    heard: null,
    energy: 0.6,
    space: 0.5,
    tone: 0.5,
    input: 0,
  }))
  let { signals } = desk.sample(VISUAL_STYLES[0].id, 0, AT_MS - 1500)
  for (let now = AT_MS - 1480; now <= AT_MS; now += 20) signals = desk.sample(VISUAL_STYLES[0].id, 0, now).signals
  signals.time = AT_MS / 1000
  return { signals, palette }
}

/** How large a still is: the second variation's is only ever shown small. */
const SIZES = [[240, 135], [160, 90]] as const

const canvas = document.createElement('canvas')
const pen = canvas.getContext('2d', { willReadFrequently: true })!
const now = moment()

/** How much lighter a still is made, so that a dark style can be told from another in a list: by its lightest fiftieth. */
function lift(pixels: Uint8ClampedArray) {
  const lights: number[] = []
  for (let at = 0; at < pixels.length; at += 4) lights.push(Math.max(pixels[at], pixels[at + 1], pixels[at + 2]))
  lights.sort((a, b) => a - b)
  const top = lights[Math.floor(lights.length * 0.98)]
  const by = Math.min(1.9, Math.max(1, 215 / Math.max(1, top)))
  if (by === 1) return
  for (let at = 0; at < pixels.length; at += 4) for (let part = 0; part < 3; part++) pixels[at + part] = Math.min(255, pixels[at + part] * by)
}

/** A still as a data address; null where the style cannot be drawn. */
async function still(kind: string, variation: 0 | 1): Promise<string | null> {
  const rig = visualRig()
  if (!rig) return null
  const layer = sampleFrame(kind, variation, now.signals, now.palette, 0).layers[0]
  if (!layer || !('paint' in layer)) return null
  for (let tries = 0; tries < 2000; tries++) {
    rig.hear(now.signals)
    const at = rig.draw({ ...layer, id: kind, palette: now.palette }, W, H, now.signals)
    if (at === null) return null
    if (at && !at.stand) {
      const [width, height] = SIZES[variation]
      canvas.width = width
      canvas.height = height
      pen.globalCompositeOperation = 'copy'
      pen.imageSmoothingQuality = 'high'
      pen.drawImage(rig.canvas, at.x, at.y, W, H, 0, 0, canvas.width, canvas.height)
      const image = pen.getImageData(0, 0, canvas.width, canvas.height)
      lift(image.data)
      pen.putImageData(image, 0, 0)
      return canvas.toDataURL('image/webp', 0.52)
    }
    await new Promise((done) => setTimeout(done, 5))
  }
  return null
}

Object.assign(window, { stills: { ids: VISUAL_STYLES.map((style) => style.id), still } })
