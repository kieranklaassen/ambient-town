// What part of the loop the timeline shows: how far it is zoomed in, where
// it is scrolled to, and whether it follows the playhead as Ableton's does.

import type { StorageLike } from '@kieranklaassen/live-mix'

/** 1 fits the whole loop in the pane; 16 shows a sixteenth of it. */
export const ZOOM_MIN = 1
export const ZOOM_MAX = 16
export const DEFAULT_ZOOM = ZOOM_MIN
/** Following is on until it is turned off, as in Ableton. */
export const DEFAULT_FOLLOW = true

export const ZOOM_STORAGE_KEY = 'ambient-live.zoom'
export const FOLLOW_STORAGE_KEY = 'ambient-live.follow'

/** How fast a Ctrl/Cmd wheel zooms: one notch of a mouse wheel (100) is about ×1.65. */
const WHEEL_ZOOM_RATE = 0.005
/** How far into the view the playhead lands when following turns the page. */
const FOLLOW_LEAD = 0.1

/**
 * Following as the transport bar shows it: `held` is on, but waiting since
 * the view was scrolled by hand or a stroke was edited while it played.
 */
export type FollowState = 'on' | 'held' | 'off'

export function clampZoom(zoom: number): number {
  if (!Number.isFinite(zoom)) return DEFAULT_ZOOM
  const clamped = Math.min(ZOOM_MAX, Math.max(ZOOM_MIN, zoom))
  // Close enough to a whole fit is the whole fit, so nothing is left to scroll by a hair.
  return clamped < ZOOM_MIN * 1.02 ? ZOOM_MIN : Math.round(clamped * 1000) / 1000
}

/** The next doubling up or halving down: 1, 2, 4, 8, 16, from wherever the zoom is. */
export function stepZoom(zoom: number, direction: 1 | -1): number {
  const power = Math.log2(clampZoom(zoom))
  const whole = Math.round(power)
  const onStep = Math.abs(power - whole) < 1e-6
  const next = direction > 0 ? (onStep ? whole + 1 : Math.ceil(power)) : onStep ? whole - 1 : Math.floor(power)
  return clampZoom(2 ** next)
}

/** The zoom after a Ctrl/Cmd wheel or a pinch: up zooms in. */
export function wheelZoom(zoom: number, deltaY: number): number {
  return clampZoom(zoom * Math.exp(-deltaY * WHEEL_ZOOM_RATE))
}

/** What the zoom reads as: "1×", "2.8×". */
export function zoomLabel(zoom: number): string {
  return `${Number.isInteger(zoom) ? zoom : zoom.toFixed(1)}×`
}

/** Seconds between the ruler's labels, so they stay about a thumb apart at any zoom. */
export function rulerStepSec(pxPerSec: number): number {
  if (pxPerSec >= 72) return 1
  if (pxPerSec >= 36) return 2
  return 4
}

export interface ViewExtent {
  /** The playhead, in px from the start of the loop. */
  playheadPx: number
  scrollLeft: number
  /** Width of the pane the loop is seen through. */
  viewPx: number
  /** Width of the whole loop at this zoom. */
  contentPx: number
}

/**
 * Where to scroll to so the playhead is in view, or null while it is: the
 * view turns the page when the playhead runs off either side (or the loop
 * comes round), and puts it a little way in from the left.
 */
export function followScroll({ playheadPx, scrollLeft, viewPx, contentPx }: ViewExtent): number | null {
  if (viewPx <= 0 || contentPx <= viewPx) return null
  if (playheadPx >= scrollLeft && playheadPx < scrollLeft + viewPx) return null
  const max = contentPx - viewPx
  const next = Math.min(max, Math.max(0, Math.round(playheadPx - viewPx * FOLLOW_LEAD)))
  return next === Math.round(scrollLeft) ? null : next
}

/** A time on the loop and where in the pane it is seen. */
export interface ZoomAnchor {
  sec: number
  viewPx: number
}

/**
 * What stays where it is when the zoom changes and the pointer names no
 * place: the playhead when it is in view, the middle of the pane otherwise.
 */
export function zoomAnchor(playheadSec: number, pxPerSec: number, scrollLeft: number, viewPx: number): ZoomAnchor {
  const playheadViewPx = playheadSec * pxPerSec - scrollLeft
  if (pxPerSec > 0 && playheadViewPx >= 0 && playheadViewPx <= viewPx) {
    return { sec: playheadSec, viewPx: playheadViewPx }
  }
  return { sec: pxPerSec > 0 ? (scrollLeft + viewPx / 2) / pxPerSec : 0, viewPx: viewPx / 2 }
}

/** The scroll that keeps an anchor where it was, at a new zoom. */
export function scrollForAnchor(anchor: ZoomAnchor, pxPerSec: number, viewPx: number, contentPx: number): number {
  const max = Math.max(0, contentPx - viewPx)
  return Math.min(max, Math.max(0, anchor.sec * pxPerSec - anchor.viewPx))
}

export function readStoredZoom(storage: StorageLike | null): number {
  try {
    const stored = storage?.getItem(ZOOM_STORAGE_KEY)
    return stored == null ? DEFAULT_ZOOM : clampZoom(Number(stored))
  } catch {
    return DEFAULT_ZOOM
  }
}

export function storeZoom(storage: StorageLike | null, zoom: number): void {
  try {
    storage?.setItem(ZOOM_STORAGE_KEY, String(clampZoom(zoom)))
  } catch {
    // Storage full or blocked: the zoom holds for this visit only.
  }
}

export function readStoredFollow(storage: StorageLike | null): boolean {
  try {
    const stored = storage?.getItem(FOLLOW_STORAGE_KEY)
    return stored === 'on' ? true : stored === 'off' ? false : DEFAULT_FOLLOW
  } catch {
    return DEFAULT_FOLLOW
  }
}

export function storeFollow(storage: StorageLike | null, follow: boolean): void {
  try {
    storage?.setItem(FOLLOW_STORAGE_KEY, follow ? 'on' : 'off')
  } catch {
    // Storage full or blocked: the choice holds for this visit only.
  }
}
