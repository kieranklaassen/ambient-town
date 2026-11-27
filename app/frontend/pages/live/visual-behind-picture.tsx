// The picture behind the strokes: the same picture the Visuals tab shows, under the field and covering it.
//
// While the tab's picture is painted this one is a copy of it, taken as it is painted (`BehindPicture.copy`), so the
// picture is worked out and drawn once. With the tab put away it paints itself, small: it lies under the strokes and
// is seen large and soft either way.

import { useEffect, useRef, type CSSProperties } from 'react'

import { frameIntervalMs, subscribeFrames, useFrameScheduler } from '@kieranklaassen/live-mix/react'
import { createStage, type VisualFrame, visualsReady } from '@kieranklaassen/live-mix/visuals'

/** How wide it is drawn, in pixels. A picture that is copied here is drawn at least this wide. */
export const BEHIND_WIDTH = 640
const BEHIND_HEIGHT = 360
/** How often it paints itself, a second. */
const BEHIND_FPS = 24
const CALM_FPS = 4
/** It paints itself no oftener than this many times as long as a painting takes: where that is slow, the page comes first. */
const REST = 6
/** How long after the last copy it paints itself. */
const COPIES_HOLD_MS = 250

function sized(canvas: HTMLCanvasElement, width: number, height: number): void {
  if (canvas.width === width && canvas.height === height) return
  canvas.width = width
  canvas.height = height
}

/** The picture behind the strokes as another picture reaches it. */
export class BehindPicture {
  private pen: CanvasRenderingContext2D | null = null
  private at = -Infinity

  /** The canvas it is drawn on now; null while it is put away. */
  put(canvas: HTMLCanvasElement | null): void {
    this.pen = canvas?.getContext('2d') ?? null
    this.at = -Infinity
  }

  /** A picture was painted elsewhere: taken over as it is. */
  copy(from: HTMLCanvasElement): void {
    const { pen } = this
    if (!pen || from.width === 0 || from.height === 0) return
    sized(pen.canvas, from.width, from.height)
    pen.setTransform(1, 0, 0, 1, 0, 0)
    pen.globalAlpha = 1
    pen.globalCompositeOperation = 'copy'
    pen.drawImage(from, 0, 0, pen.canvas.width, pen.canvas.height)
    pen.globalCompositeOperation = 'source-over'
    this.at = performance.now()
  }

  /** Whether another picture keeps it up to date. */
  copied(nowMs: number): boolean {
    return nowMs - this.at < COPIES_HOLD_MS
  }
}

interface VisualBehindPictureProps {
  picture: BehindPicture
  frameAt: (nowMs: number) => VisualFrame
  /** How strong it is, 0 to 1. */
  strength: number
  /** How far down the pane it starts, in pixels: under the ruler and the lanes. */
  top: number
  /** Nothing is painted meanwhile: the picture that fills the window covers it. */
  still?: boolean
}

export default function VisualBehindPicture({ picture, frameAt, strength, top, still = false }: VisualBehindPictureProps) {
  const canvasRef = useRef<HTMLCanvasElement>(null)
  const now = useRef({ frameAt, still })
  now.current = { frameAt, still }
  const scheduler = useFrameScheduler()
  useEffect(() => {
    const canvas = canvasRef.current
    const context = canvas?.getContext('2d')
    if (!canvas || !context || !visualsReady()) return
    picture.put(canvas)
    const stage = createStage()
    const calm = typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches
    let next = 0
    const stop = subscribeFrames(scheduler, frameIntervalMs(calm ? CALM_FPS : BEHIND_FPS), () => {
      const at = performance.now()
      if (now.current.still || at < next || picture.copied(at) || canvas.clientWidth === 0) return
      try {
        sized(canvas, BEHIND_WIDTH, BEHIND_HEIGHT)
        stage.paint(context, now.current.frameAt(at), 1)
        next = at + (performance.now() - at) * REST
      } catch (error) {
        // A frame that cannot be painted leaves the one before it; the page stays.
        console.error('Ambient Town: the visuals could not be painted behind the strokes', error)
      }
    })
    return () => {
      stop()
      picture.put(null)
    }
  }, [picture, scheduler])
  return (
    <canvas
      ref={canvasRef}
      width={BEHIND_WIDTH}
      height={BEHIND_HEIGHT}
      aria-hidden="true"
      className="al-behind"
      style={{ '--al-behind': strength, top, blockSize: `calc(100% - ${top}px)` } as CSSProperties}
      data-testid="visual-behind-picture"
    />
  )
}
