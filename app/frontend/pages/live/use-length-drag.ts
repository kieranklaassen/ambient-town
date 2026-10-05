import {
  useEffect,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
  type PointerEvent as ReactPointerEvent,
  type RefObject,
} from 'react'

import { BEATS_PER_BAR, MAX_BARS, clampBars } from '@/audio/tempo'

/** A press on the end of the brace that moves less than this is no drag. */
const CLICK_SLOP_PX = 3
/** Held this near either edge of the pane, or past it, the drag scrolls on. */
const EDGE_PX = 28
const EDGE_TICK_MS = 50
/** The slowest and the fastest the pane scrolls under a drag held at its edge, in px a tick. */
const EDGE_STEP_MIN_PX = 6
const EDGE_STEP_MAX_PX = 64
/** How many bars Shift and an arrow key step by. */
export const LENGTH_SHIFT_STEP = 4

/**
 * How the timeline is laid out while the end of the brace is dragged. The
 * timeline is otherwise fitted to its pane (zoom 1 is the whole piece), so a
 * length that changed under the pointer would rescale everything and the end
 * would never leave the pane's edge. For the length of the drag the scale
 * stands still instead: a beat stays `pxPerBeat` wide, the piece is as wide
 * as its bars come to, and the pane scrolls over `extentPx`, which only grows
 * (a pane whose scroll range shrank under the pointer would drag the end
 * along with it).
 */
export interface LengthDragView {
  pxPerBeat: number
  extentPx: number
}

interface Drag extends LengthDragView {
  pointerId: number
  originX: number
  /** Where the pointer is now: the edge timer reads it between moves. */
  clientX: number
  /** How far from the end the press landed, so the end does not jump to the pointer. */
  grabPx: number
  /** How long the piece was at the press. */
  bars: number
  moved: boolean
  timer: ReturnType<typeof setInterval> | null
}

interface UseLengthDragOptions {
  /** The pane the timeline scrolls in. */
  viewRef: RefObject<HTMLDivElement | null>
  /** What is as wide as the pane scrolls over: widened here, ahead of the render, as the drag runs on. */
  extentRef: RefObject<HTMLDivElement | null>
  bars: number
  /** How wide a beat is drawn while nothing is dragged. */
  pxPerBeat: number
  /** Left out, the end does not move. */
  onBarsChange?: (bars: number) => void
  /** Every length the drag passes through is one edit. */
  onGestureStart: () => void
  onGestureEnd: () => void
  /** The drag took hold: following waits. */
  onHold: () => void
  /** The drag scrolled the pane itself, to this many px. */
  onScroll: (scrollLeft: number) => void
}

/**
 * The end of the loop brace, dragged or stepped with the arrow keys: how
 * long the piece is, to the bar. Held at either edge of the pane the drag
 * scrolls on, so a piece can be made longer than what is in view, or cut back
 * to a bar that is out of it.
 */
export function useLengthDrag(options: UseLengthDragOptions) {
  const [view, setView] = useState<LengthDragView | null>(null)
  const dragRef = useRef<Drag | null>(null)
  const latest = useRef(options)
  latest.current = options

  useEffect(
    () => () => {
      const drag = dragRef.current
      if (drag?.timer != null) clearInterval(drag.timer)
      dragRef.current = null
    },
    [],
  )

  /** The pane may scroll over at least this much. */
  function reach(drag: Drag, neededPx: number) {
    const most = MAX_BARS * BEATS_PER_BAR * drag.pxPerBeat
    const next = Math.min(most, Math.max(drag.extentPx, Math.ceil(neededPx)))
    if (next === drag.extentPx) return
    drag.extentPx = next
    const extent = latest.current.extentRef.current
    // Before the render: a scroll set in the same turn has somewhere to go.
    if (extent) extent.style.width = `${next}px`
    setView({ pxPerBeat: drag.pxPerBeat, extentPx: next })
  }

  /** Puts the end where the pointer is, to the nearest bar. */
  function follow(drag: Drag) {
    const pane = latest.current.viewRef.current
    if (!pane) return
    const bounds = pane.getBoundingClientRect()
    // Past an edge of the pane the pointer counts as on it: the timer does the rest.
    const inPane = Math.min(bounds.width, Math.max(0, drag.clientX - bounds.left))
    const barPx = drag.pxPerBeat * BEATS_PER_BAR
    const wanted = clampBars((inPane + pane.scrollLeft - drag.grabPx) / barPx)
    reach(drag, wanted * barPx)
    if (wanted !== latest.current.bars) latest.current.onBarsChange?.(wanted)
  }

  /** Held at an edge: the pane scrolls on under the pointer, and the end goes with it. */
  function edge() {
    const drag = dragRef.current
    const pane = latest.current.viewRef.current
    if (!drag || !drag.moved || !pane) return
    const bounds = pane.getBoundingClientRect()
    const past = drag.clientX - (bounds.right - EDGE_PX)
    const before = bounds.left + EDGE_PX - drag.clientX
    if (past > 0) {
      const step = Math.min(EDGE_STEP_MAX_PX, EDGE_STEP_MIN_PX + past)
      reach(drag, pane.scrollLeft + pane.clientWidth + step)
      pane.scrollLeft += step
    } else if (before > 0 && pane.scrollLeft > 0) {
      pane.scrollLeft -= Math.min(EDGE_STEP_MAX_PX, EDGE_STEP_MIN_PX + before)
    } else {
      return
    }
    latest.current.onScroll(pane.scrollLeft)
    follow(drag)
  }

  /** Ends the drag where it is: the piece stays as long as the drag made it. */
  function letGo() {
    const drag = dragRef.current
    if (!drag) return
    dragRef.current = null
    if (drag.timer != null) clearInterval(drag.timer)
    if (!drag.moved) return
    latest.current.onGestureEnd()
    setView(null)
  }

  function finish(event: ReactPointerEvent<HTMLElement>) {
    if (dragRef.current?.pointerId !== event.pointerId) return
    if (event.currentTarget.hasPointerCapture?.(event.pointerId)) {
      event.currentTarget.releasePointerCapture(event.pointerId)
    }
    letGo()
  }

  return {
    /** Set while the end is being dragged: the timeline is laid out by it. */
    view,
    /**
     * For a handle that is taken away while it is held (focus mode has no
     * brace): no pointer is let go of it there, so whoever takes it away ends
     * the drag here. Otherwise the timer would scroll on at the pane's edge,
     * the edit would stay open, and the handle would take no press again.
     */
    letGo,
    handleProps: {
      onPointerDown(event: ReactPointerEvent<HTMLElement>) {
        const { viewRef, bars, pxPerBeat, onBarsChange } = latest.current
        const pane = viewRef.current
        if (event.button !== 0 || !onBarsChange || !pane || !(pxPerBeat > 0) || dragRef.current) return
        event.preventDefault()
        try {
          event.currentTarget.setPointerCapture(event.pointerId)
        } catch {
          // No capture for this pointer; the drag still follows moves over the handle.
        }
        const pressPx = event.clientX - pane.getBoundingClientRect().left + pane.scrollLeft
        dragRef.current = {
          pointerId: event.pointerId,
          originX: event.clientX,
          clientX: event.clientX,
          grabPx: pressPx - bars * BEATS_PER_BAR * pxPerBeat,
          bars,
          pxPerBeat,
          extentPx: pane.scrollWidth,
          moved: false,
          timer: null,
        }
      },
      onPointerMove(event: ReactPointerEvent<HTMLElement>) {
        const drag = dragRef.current
        if (!drag || drag.pointerId !== event.pointerId) return
        drag.clientX = event.clientX
        if (!drag.moved) {
          if (Math.abs(event.clientX - drag.originX) <= CLICK_SLOP_PX) return
          // The scale and the end as they are now that the drag takes hold, not as they were at the press: a
          // length that changed under a press held still (an arrow key, an undo, an agent) has moved both, and
          // read against the old ones the first move would take that change back. A pane that only scrolled
          // under the press (following, when the loop comes round) is read as it always was, from the press.
          const { viewRef, bars, pxPerBeat } = latest.current
          const pane = viewRef.current
          if (pane && pxPerBeat > 0 && (bars !== drag.bars || pxPerBeat !== drag.pxPerBeat)) {
            const pressPx = drag.originX - pane.getBoundingClientRect().left + pane.scrollLeft
            drag.grabPx = pressPx - bars * BEATS_PER_BAR * pxPerBeat
            drag.pxPerBeat = pxPerBeat
            drag.extentPx = pane.scrollWidth
          }
          drag.moved = true
          latest.current.onHold()
          latest.current.onGestureStart()
          setView({ pxPerBeat: drag.pxPerBeat, extentPx: drag.extentPx })
          drag.timer = setInterval(edge, EDGE_TICK_MS)
        }
        follow(drag)
      },
      onPointerUp: finish,
      onPointerCancel: finish,
      onKeyDown(event: ReactKeyboardEvent<HTMLElement>) {
        const { bars, onBarsChange } = latest.current
        if (!onBarsChange || event.metaKey || event.ctrlKey || event.altKey) return
        const direction =
          event.key === 'ArrowRight' || event.key === 'ArrowUp'
            ? 1
            : event.key === 'ArrowLeft' || event.key === 'ArrowDown'
              ? -1
              : 0
        if (direction === 0) return
        event.preventDefault()
        const next = clampBars(bars + direction * (event.shiftKey ? LENGTH_SHIFT_STEP : 1))
        if (next !== bars) onBarsChange(next)
      },
    },
  }
}
