import { useCallback, useRef, useState, type PointerEvent as ReactPointerEvent, type RefObject } from 'react'

import {
  clipEndSec,
  isClipTrimmable,
  moveClip,
  moveClipRows,
  setFadeIn,
  setFadeOut,
  trimClipEnd,
  trimClipStart,
  type ClipFades,
} from './timeline-clips'
import { LOOP_LENGTH_SEC, ROW_PX, SNAP_SEC, snapSec, type SampleRegion } from './timeline-model'

export type ClipDragTarget = 'move' | 'trim-start' | 'trim-end' | 'fade-in' | 'fade-out'

/** Width of the trim strip on each edge of a clip. */
export const EDGE_ZONE_PX = 6
/** Grab radius of a fade handle, and the height of the band it lives in. */
export const FADE_HANDLE_PX = 10

export interface ClipHit {
  offsetXPx: number
  offsetYPx: number
  widthPx: number
  fadeInPx: number
  fadeOutPx: number
  trimmable: boolean
  /** Radius of the stroke's rounded ends; nothing can be pressed in the corners outside them. */
  capPx?: number
}

/**
 * Which part of a clip a press landed on. Fade handles sit in the top band and
 * win over the trim strip they overlap. A fade shorter than the rounded end is
 * grabbed where the end meets the top edge, so one dragged to zero can still
 * be picked up.
 */
export function resolveClipDragTarget(hit: ClipHit): ClipDragTarget {
  if (!hit.trimmable) return 'move'

  if (hit.offsetYPx <= FADE_HANDLE_PX) {
    const cap = Math.min(hit.capPx ?? 0, hit.widthPx / 2)
    const fadeInX = Math.max(hit.fadeInPx, cap)
    const fadeOutX = hit.widthPx - Math.max(hit.fadeOutPx, cap)
    if (Math.abs(hit.offsetXPx - fadeInX) <= FADE_HANDLE_PX) return 'fade-in'
    if (Math.abs(hit.offsetXPx - fadeOutX) <= FADE_HANDLE_PX) return 'fade-out'
  }

  // A narrow clip shrinks its trim strips so there is always an interior to grab.
  const edge = Math.min(EDGE_ZONE_PX, hit.widthPx / 3)
  if (hit.offsetXPx <= edge) return 'trim-start'
  if (hit.offsetXPx >= hit.widthPx - edge) return 'trim-end'
  return 'move'
}

export function secondsPerPixel(widthPx: number, loopLengthSec: number = LOOP_LENGTH_SEC): number {
  if (widthPx <= 0) return 0
  return loopLengthSec / widthPx
}

export interface ClipDragOptions {
  /** Rows the pointer moved; only a move follows it. */
  deltaRows?: number
  /** Rows the field shows, so a move stays inside it. */
  fieldRows?: number
  /** Grid the dragged edge lands on, in seconds; 0 leaves it free. */
  snapStepSec?: number
}

/**
 * Applies a drag of `deltaSec` from where the clip stood when the press
 * landed. A move and the trims land the edge they carry on the snap grid;
 * fades stay free.
 */
export function applyClipDrag(
  origin: SampleRegion,
  target: ClipDragTarget,
  deltaSec: number,
  loopLengthSec: number = LOOP_LENGTH_SEC,
  { deltaRows = 0, fieldRows = Infinity, snapStepSec = 0 }: ClipDragOptions = {},
): SampleRegion {
  const snappedDelta = (edgeSec: number) => snapSec(edgeSec + deltaSec, snapStepSec) - edgeSec
  switch (target) {
    case 'move':
      return moveClipRows(
        moveClip(origin, snappedDelta(origin.startSec), loopLengthSec),
        deltaRows,
        fieldRows,
      )
    case 'trim-start':
      return trimClipStart(origin, snappedDelta(origin.startSec))
    case 'trim-end':
      return trimClipEnd(origin, snappedDelta(clipEndSec(origin)), loopLengthSec)
    case 'fade-in':
      return setFadeIn(origin, origin.fadeInSec + deltaSec)
    case 'fade-out':
      return setFadeOut(origin, origin.fadeOutSec - deltaSec)
    default: {
      const _exhaustive: never = target
      return _exhaustive
    }
  }
}

interface ClipDragSession {
  pointerId: number
  target: ClipDragTarget
  origin: SampleRegion
  originClientX: number
  originClientY: number
  secondsPerPixel: number
  fieldRows: number
}

interface UseClipDragOptions {
  laneRef: RefObject<HTMLDivElement | null>
  loopLengthSec?: number
  onClipChange: (clip: SampleRegion) => void
  /** A press on a stroke starts one edit, and letting go ends it. */
  onGestureStart?: () => void
  onGestureEnd?: () => void
}

/**
 * Pointer-captured stroke editing. Every move re-applies the total drag to the
 * stroke as it stood at press time, so a clamped edge does not drift. `laneRef`
 * is the paint field: its width is the loop and its height the rows.
 */
export function useClipDrag({
  laneRef,
  loopLengthSec = LOOP_LENGTH_SEC,
  onClipChange,
  onGestureStart,
  onGestureEnd,
}: UseClipDragOptions) {
  const sessionRef = useRef<ClipDragSession | null>(null)
  const draggedRef = useRef(false)
  const [dragTarget, setDragTarget] = useState<ClipDragTarget | null>(null)

  const onPointerDown = useCallback(
    (event: ReactPointerEvent<HTMLElement>, clip: SampleRegion, fades: ClipFades) => {
      const lane = laneRef.current?.getBoundingClientRect()
      const laneWidth = lane?.width ?? 0
      const bounds = event.currentTarget.getBoundingClientRect()
      if (laneWidth <= 0 || bounds.width <= 0) return

      const perPixel = secondsPerPixel(laneWidth, loopLengthSec)
      // Hit-test against the fades the clip draws, crossfades included, so a
      // handle an overlap moved inward is still where the press lands.
      const target = resolveClipDragTarget({
        offsetXPx: event.clientX - bounds.left,
        offsetYPx: event.clientY - bounds.top,
        widthPx: bounds.width,
        fadeInPx: fades.fadeInSec / perPixel,
        fadeOutPx: fades.fadeOutSec / perPixel,
        trimmable: isClipTrimmable(clip),
        capPx: bounds.height / 2,
      })

      try {
        event.currentTarget.setPointerCapture(event.pointerId)
      } catch {
        // No capture available for this pointer; the drag still tracks moves
        // over the clip itself.
      }
      event.preventDefault()
      sessionRef.current = {
        pointerId: event.pointerId,
        target,
        origin: clip,
        originClientX: event.clientX,
        originClientY: event.clientY,
        secondsPerPixel: perPixel,
        fieldRows: Math.max(1, Math.floor((lane?.height ?? 0) / ROW_PX)),
      }
      draggedRef.current = false
      setDragTarget(target)
      onGestureStart?.()
    },
    [laneRef, loopLengthSec, onGestureStart],
  )

  const onPointerMove = useCallback(
    (event: ReactPointerEvent<HTMLElement>) => {
      const session = sessionRef.current
      if (!session || session.pointerId !== event.pointerId) return
      const deltaSec = (event.clientX - session.originClientX) * session.secondsPerPixel
      const deltaRows = Math.round((event.clientY - session.originClientY) / ROW_PX)
      if (deltaSec !== 0 || deltaRows !== 0) draggedRef.current = true
      onClipChange(
        applyClipDrag(session.origin, session.target, deltaSec, loopLengthSec, {
          deltaRows,
          fieldRows: session.fieldRows,
          // Alt lets go of the grid for the length of the press.
          snapStepSec: event.altKey ? 0 : SNAP_SEC,
        }),
      )
    },
    [loopLengthSec, onClipChange],
  )

  const onPointerUp = useCallback((event: ReactPointerEvent<HTMLElement>) => {
    const session = sessionRef.current
    if (!session || session.pointerId !== event.pointerId) return
    if (event.currentTarget.hasPointerCapture(event.pointerId)) {
      event.currentTarget.releasePointerCapture(event.pointerId)
    }
    sessionRef.current = null
    setDragTarget(null)
    onGestureEnd?.()
  }, [onGestureEnd])

  /** True while a drag is in flight or just ended, so the surface skips its seek click. */
  const consumeDragClick = useCallback(() => {
    if (!draggedRef.current) return false
    draggedRef.current = false
    return true
  }, [])

  return { dragTarget, onPointerDown, onPointerMove, onPointerUp, consumeDragClick }
}
