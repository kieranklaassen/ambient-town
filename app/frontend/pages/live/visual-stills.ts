// The stills the Visuals tab lists the styles with.
//
// A style has a still of each of its two variations, drawn beforehand and kept with the page (`visual-stills/`,
// `script/visual-stills/make.mjs`): a style's id is never given another picture, so its still holds. What has none, a
// preset, a look of the person's own, or a style that came after the stills were drawn, is drawn here when it comes
// into sight: one at a time, small, at one moment of the engine's stand-in piece, and kept for the visit.

import { useCallback, useSyncExternalStore } from 'react'

import {
  sampleFrame,
  VisualDesk,
  visualPalette,
  visualRig,
  visualsMayDraw,
  VISUAL_STYLES,
  type VisualLook,
  type VisualPreset,
  type VisualSignals,
} from '@kieranklaassen/live-mix/visuals'

const files = import.meta.glob<string>('./visual-stills/*.webp', { eager: true, import: 'default', query: '?url&no-inline' })

/** The still of a style as it draws itself; null where none was drawn beforehand. */
export function styleStill(kind: string, variation: 0 | 1): string | null {
  return files[`./visual-stills/${kind}${variation === 1 ? '-b' : ''}.webp`] ?? null
}

/** What a still is of: a style in one of its variations, and the preset or the look it is drawn in. */
export interface StillOf {
  kind: string
  variation: 0 | 1
  worn: VisualPreset | VisualLook | null
}

/** Names what a still is of, so that the same picture is drawn once. */
export function stillKey({ kind, variation, worn }: StillOf): string {
  if (worn === null) return `${kind} ${variation}`
  return 'id' in worn ? `${kind} ${worn.id}` : `${kind} ${worn.variation} ${JSON.stringify([worn.world, worn.size, worn.glow, worn.colour])}`
}

const DRAWN_W = 240
const DRAWN_H = 135
/** The moment of the stand-in piece a still is drawn at, in milliseconds: one with most of it sounding. */
const MOMENT_MS = 6200
/** How long a shader is waited for before its still is given up on, in milliseconds. */
const LONGEST_MS = 8000
/** The most stills kept of those drawn in a visit: some seven kilobytes each. */
const KEPT = 800

let signals: VisualSignals | null = null
function momentNow(): VisualSignals {
  if (signals) return signals
  const desk = new VisualDesk(() => ({
    set: { palette: 'soft', grain: 0, list: [], pedals: [] },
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
  const kind = VISUAL_STYLES[0].id
  // Followed from a little before, in steps of a frame, so that every level has come to where it would be.
  let made = desk.sample(kind, 0, MOMENT_MS - 1500).signals
  for (let now = MOMENT_MS - 1480; now <= MOMENT_MS; now += 20) made = desk.sample(kind, 0, now).signals
  made.time = MOMENT_MS / 1000
  signals = made
  return made
}

/** Draws one; null where it cannot be drawn. */
async function drawStill({ kind, variation, worn }: StillOf): Promise<string | null> {
  const rig = visualRig()
  if (!rig) return null
  const now = momentNow()
  const palette = visualPalette('soft')
  const layer = sampleFrame(kind, worn?.variation ?? variation, now, palette, 0, worn).layers[0]
  if (!layer || !('paint' in layer)) return null
  const until = performance.now() + LONGEST_MS
  for (;;) {
    rig.hear(now)
    const at = rig.draw({ ...layer, id: kind, palette, world: worn?.world ?? null }, DRAWN_W, DRAWN_H, now)
    if (at === null) return null
    if (at && !at.stand) {
      const canvas = document.createElement('canvas')
      canvas.width = DRAWN_W
      canvas.height = DRAWN_H
      const pen = canvas.getContext('2d')
      if (!pen) return null
      pen.drawImage(rig.canvas, at.x, at.y, DRAWN_W, DRAWN_H, 0, 0, DRAWN_W, DRAWN_H)
      return canvas.toDataURL('image/webp', 0.6)
    }
    if (performance.now() > until) return null
    await new Promise<void>((done) => requestAnimationFrame(() => done()))
  }
}

/**
 * The stills drawn in this visit, and the ones waiting. What was asked for last is drawn first, so what is in sight
 * comes before what was scrolled past, and what nobody waits for any more is not drawn.
 */
export class Stills {
  private readonly drawn = new Map<string, string | null>()
  private readonly waiting = new Map<string, { of: StillOf; tell: Set<() => void> }>()
  private busy = false

  constructor(private readonly draw: (of: StillOf) => Promise<string | null> = drawStill) {}

  /** A still as far as it is here: undefined while it is not. */
  now(key: string): string | null | undefined {
    return this.drawn.get(key)
  }

  /** Asks for one; `tell` is called when it is there. Answers what takes the asking back. */
  want(of: StillOf, tell: () => void): () => void {
    const key = stillKey(of)
    if (this.drawn.has(key)) return () => {}
    const entry = this.waiting.get(key) ?? { of, tell: new Set() }
    this.waiting.delete(key)
    this.waiting.set(key, entry)
    entry.tell.add(tell)
    void this.run()
    return () => {
      entry.tell.delete(tell)
      if (entry.tell.size === 0 && this.waiting.get(key) === entry) this.waiting.delete(key)
    }
  }

  private async run(): Promise<void> {
    if (this.busy) return
    this.busy = true
    try {
      // A turn of the page first, so that all a list asks for at once is there to choose from.
      await Promise.resolve()
      for (let key = [...this.waiting.keys()].pop(); key !== undefined; key = [...this.waiting.keys()].pop()) {
        const entry = this.waiting.get(key)!
        let still: string | null = null
        try {
          still = await this.draw(entry.of)
        } catch (error) {
          console.error('Ambient Town: a still of a visual could not be drawn', error)
        }
        this.waiting.delete(key)
        this.drawn.set(key, still)
        for (const old of this.drawn.keys()) {
          if (this.drawn.size <= KEPT) break
          this.drawn.delete(old)
        }
        for (const tell of entry.tell) tell()
      }
    } finally {
      this.busy = false
    }
  }
}

const stills = new Stills()

/** The still of something while it is wanted; null while there is none. */
export function useDrawnStill(of: StillOf, wanted: boolean): string | null {
  const key = stillKey(of)
  const asks = wanted && visualsMayDraw()
  const subscribe = useCallback(
    (tell: () => void) => (asks ? stills.want(of, tell) : () => {}),
    // What it is of is named by its key: another object of the same picture asks for nothing new.
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [key, asks],
  )
  return useSyncExternalStore(subscribe, () => stills.now(key) ?? null)
}
