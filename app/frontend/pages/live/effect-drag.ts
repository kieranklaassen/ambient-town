// An effect on its way from the browser to a chain of the bottom bar: what the
// drag carries, and where in the chain it would land. The chain itself draws
// the marker in the gap (the kit's, the one a carry inside the chain shows).

import { useEffect, type DragEvent as ReactDragEvent, type RefObject } from 'react'

export const EFFECT_DRAG_MIME = 'application/x-ambient-effect'

/** An effect as a drag carries it: which one, and the settings it lands on. */
export interface EffectDragPayload {
  deviceId: string
  /** One of the effect's own presets by name. */
  preset?: string
  /** Knob values of a preset the person saved: written as they are, never by name. */
  params?: Record<string, number>
  /** What the row said, for the words of the place it lands. */
  name: string
}

export function parseEffectDrag(raw: string | null | undefined): EffectDragPayload | null {
  if (raw == null || raw === '') return null
  try {
    const parsed: unknown = JSON.parse(raw)
    if (!parsed || typeof parsed !== 'object') return null
    const record = parsed as Record<string, unknown>
    const { deviceId, preset, params, name } = record
    if (typeof deviceId !== 'string' || deviceId === '' || typeof name !== 'string') return null
    if (preset !== undefined && typeof preset !== 'string') return null
    let values: Record<string, number> | undefined
    if (params !== undefined) {
      if (!params || typeof params !== 'object' || Array.isArray(params)) return null
      values = {}
      for (const [key, value] of Object.entries(params)) {
        if (typeof value !== 'number' || !Number.isFinite(value)) return null
        values[key] = value
      }
    }
    return {
      deviceId,
      name,
      ...(preset !== undefined ? { preset } : {}),
      ...(values !== undefined ? { params: values } : {}),
    }
  } catch {
    return null
  }
}

export function setEffectDragData(dataTransfer: DataTransfer, payload: EffectDragPayload): void {
  dataTransfer.setData(EFFECT_DRAG_MIME, JSON.stringify(payload))
  // text/plain helps some browsers surface the drag; readers must not trust it alone.
  dataTransfer.setData('text/plain', payload.name)
  dataTransfer.effectAllowed = 'copy'
}

export function readEffectDragData(dataTransfer: DataTransfer): EffectDragPayload | null {
  // Only the typed MIME, never text/plain, which any page can forge on a drop.
  return parseEffectDrag(dataTransfer.getData(EFFECT_DRAG_MIME))
}

/** Whether a drag over the page carries an effect: its data cannot be read until it is let go, its type can. */
export function carriesEffect(event: DragEvent | ReactDragEvent): boolean {
  const types = event.dataTransfer?.types
  return types !== undefined && Array.from(types).includes(EFFECT_DRAG_MIME)
}

/** How near an edge of the bar a carried effect starts the chain scrolling, and how far it goes in a frame at the edge itself. */
const EDGE_REACH = 56
const EDGE_FASTEST = 16

/**
 * How far a chain scrolls in a frame with a carried effect at `x`, between
 * the `left` and `right` edge of the bar that shows it: nothing in the
 * middle, more the nearer an edge, and to the left as a negative.
 */
export function edgeScrollStep(x: number, left: number, right: number): number {
  // A bar too narrow for two reaches and a middle keeps a third of itself as the middle.
  const reach = Math.min(EDGE_REACH, (right - left) / 3)
  if (!(reach > 0)) return 0
  if (x > right - reach) return Math.ceil(EDGE_FASTEST * Math.min(1, (x - (right - reach)) / reach))
  if (x < left + reach) return -Math.ceil(EDGE_FASTEST * Math.min(1, (left + reach - x) / reach))
  return 0
}

/** A drag that stops sending `dragover` for this long has left the window or ended without a word. */
const EDGE_QUIET_MS = 300

/**
 * A chain wider than the bar scrolls under an effect carried to the bar's
 * edge, so a place that is out of sight can be dropped on. The scrolling is
 * a frame loop on the element itself, not state: nothing renders for it.
 */
export function useEdgeScroll(scroller: RefObject<HTMLElement | null>): void {
  useEffect(() => {
    const bar = scroller.current
    if (!bar) return
    let step = 0
    let frame = 0
    let heard = 0
    const tick = () => {
      frame = 0
      if (step === 0 || performance.now() - heard > EDGE_QUIET_MS) return
      bar.scrollLeft += step
      frame = requestAnimationFrame(tick)
    }
    const over = (event: DragEvent) => {
      if (!carriesEffect(event)) return
      const box = bar.getBoundingClientRect()
      step = edgeScrollStep(event.clientX, box.left, box.right)
      heard = performance.now()
      if (step !== 0 && frame === 0) frame = requestAnimationFrame(tick)
    }
    const leave = (event: DragEvent) => {
      // Leaving one block of the chain for the next is not leaving the bar.
      if (event.relatedTarget instanceof Node && bar.contains(event.relatedTarget)) return
      step = 0
    }
    const stop = () => {
      step = 0
    }
    bar.addEventListener('dragover', over)
    bar.addEventListener('dragleave', leave)
    bar.addEventListener('drop', stop)
    window.addEventListener('dragend', stop, true)
    return () => {
      bar.removeEventListener('dragover', over)
      bar.removeEventListener('dragleave', leave)
      bar.removeEventListener('drop', stop)
      window.removeEventListener('dragend', stop, true)
      if (frame !== 0) cancelAnimationFrame(frame)
    }
  }, [scroller])
}
