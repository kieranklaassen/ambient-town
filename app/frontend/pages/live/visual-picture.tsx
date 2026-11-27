// The picture of the visuals, on a canvas: painted again on every frame from whatever `frameAt` answers.
//
// It knows nothing of the piece. The page hands it the frame to show (`use-visuals.ts`): the piece's own, or one
// style alone while a row of the browser is looked at. Where the browser has no WebGL 2 it says so in place of
// the picture.

import { useEffect, useRef, useState, type CSSProperties, type ReactNode } from 'react'

import { frameIntervalMs, subscribeFrames, useFrameScheduler, type InfoProps } from '@kieranklaassen/live-mix/react'
import { createStage, type VisualFrame, VISUALS_NOT_DRAWN_NOTE, visualsReady, watchVisuals } from '@kieranklaassen/live-mix/visuals'


/** A screen sharper than this is drawn as one this sharp: the picture is soft, and every pixel of it costs. */
/** What painting may take of a frame, in milliseconds, before the picture is painted no larger than it is shown. */
const DEAR_MS = 10
const SHARPEST = 2
/** How often the picture is painted for someone who asked their system for less motion, a second. */
const CALM_FPS = 4

export interface VisualPictureProps {
  /** The frame to show at a time in milliseconds that only ever grows. */
  frameAt: (nowMs: number) => VisualFrame
  /** What the picture is, for a screen reader. */
  label: string
  /** How often it is painted, a second. */
  fps?: number
  /** Painted at `fps` whatever the system says of motion: the picture that was asked to fill the window. */
  always?: boolean
  /** Nothing is painted meanwhile: the picture is covered, as by the one that fills the window. */
  still?: boolean
  /** Drawn at least this many pixels wide, however small it is shown: the picture that is copied behind the strokes is seen large there. */
  leastWidth?: number
  /** Told after each frame is painted, with the canvas it is on: what measures the picture reads it there (`visual-sync.ts`). */
  onPaint?: (canvas: HTMLCanvasElement) => void
  info?: InfoProps
  className?: string
  style?: CSSProperties
  testId?: string
  children?: ReactNode
}

export default function VisualPicture({ frameAt, label, fps = 30, always = false, still = false, leastWidth = 0, onPaint, info, className, style, testId, children }: VisualPictureProps) {
  const canvasRef = useRef<HTMLCanvasElement>(null)
  const frameAtRef = useRef(frameAt)
  frameAtRef.current = frameAt
  const onPaintRef = useRef(onPaint)
  onPaintRef.current = onPaint
  const stillRef = useRef(still)
  stillRef.current = still
  const leastWidthRef = useRef(leastWidth)
  leastWidthRef.current = leastWidth
  const scheduler = useFrameScheduler()
  // Asked once the picture is on the page: making the rig makes a WebGL context.
  const [ready, setReady] = useState<boolean | null>(null)
  useEffect(() => {
    setReady(visualsReady())
    return watchVisuals(() => setReady(visualsReady()))
  }, [])

  useEffect(() => {
    const canvas = canvasRef.current
    if (!canvas || !ready) return
    const context = canvas.getContext('2d')
    if (!context) return
    const stage = createStage()
    const calm = !always && typeof matchMedia === 'function' && matchMedia('(prefers-reduced-motion: reduce)').matches
    let scale = 1
    // Painting it at its least width took too long here: it is painted as it is shown, and is seen softer where it is copied.
    let dear = false
    const size = () => {
      scale = Math.min(window.devicePixelRatio || 1, SHARPEST)
      if (!dear && canvas.clientWidth > 0) scale = Math.max(scale, leastWidthRef.current / canvas.clientWidth)
      const width = Math.round(canvas.clientWidth * scale)
      const height = Math.round(canvas.clientHeight * scale)
      if (width > 0 && height > 0 && (canvas.width !== width || canvas.height !== height)) {
        canvas.width = width
        canvas.height = height
      }
    }
    size()
    let sizedFor = leastWidthRef.current
    let took = 0
    const sized = typeof ResizeObserver === 'function' ? new ResizeObserver(size) : null
    sized?.observe(canvas)
    const stop = subscribeFrames(scheduler, frameIntervalMs(calm ? CALM_FPS : fps), () => {
      // Put away (a folded pane, a tab that is not shown): nothing to paint on.
      if (stillRef.current || canvas.clientWidth === 0 || canvas.width === 0) return
      if (sizedFor !== leastWidthRef.current) {
        sizedFor = leastWidthRef.current
        dear = false
        size()
      }
      try {
        const began = performance.now()
        stage.paint(context, frameAtRef.current(began), scale)
        onPaintRef.current?.(canvas)
        took += (performance.now() - began - took) / 12
        if (sizedFor > 0 && !dear && took > DEAR_MS) {
          dear = true
          size()
        }
      } catch (error) {
        // A frame that cannot be painted leaves the one before it; the page stays.
        console.error('Ambient Town: the visuals could not be painted', error)
      }
    })
    return () => {
      stop()
      sized?.disconnect()
    }
  }, [ready, scheduler, fps, always])

  if (ready === false) {
    return (
      <div role="status" className={className} style={style} data-testid={testId} {...info}>
        <p className="p-2 text-[11px] leading-4 text-al-muted">{VISUALS_NOT_DRAWN_NOTE}</p>
        {children}
      </div>
    )
  }
  return (
    <div className={className} style={style} data-testid={testId}>
      <canvas ref={canvasRef} role="img" aria-label={label} className="block h-full w-full bg-black" {...info} />
      {children}
    </div>
  )
}
