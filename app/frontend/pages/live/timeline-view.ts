// What part of the loop the timeline shows: how far it is zoomed in, where
// it is scrolled to, and whether it follows the playhead as Ableton's does:
// playing, the playhead stays in the middle and the loop scrolls past.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { FIELD_BARS } from '@/audio/tempo'

/** 1 fits the whole loop in the pane; 16 shows a sixteenth of it. */
export const ZOOM_MIN = 1
export const ZOOM_MAX = 16

/**
 * How far in the zoom goes for the piece as long as it is now: to a
 * sixteenth of it, and in a piece longer than sixteen bars, on to one bar
 * across the pane.
 */
export function zoomMax(bars: number = FIELD_BARS): number {
  return Math.max(ZOOM_MAX, bars)
}
export const DEFAULT_ZOOM = ZOOM_MIN
/** Following is on until it is turned off, as in Ableton. */
export const DEFAULT_FOLLOW = true

export const ZOOM_STORAGE_KEY = 'ambient-live.zoom'
export const FOLLOW_STORAGE_KEY = 'ambient-live.follow'

/** How fast a Ctrl/Cmd wheel zooms: one notch of a mouse wheel (100) is about ×1.65. */
const WHEEL_ZOOM_RATE = 0.005
/** How far into the view the playhead lands when following turns the page. */
const FOLLOW_LEAD = 0.1
/** How long the view takes to bring the playhead to its middle from somewhere else in view. */
export const FOLLOW_GLIDE_MS = 300
/** A playhead no further on than this much playing is the same one, a frame later. */
const FOLLOW_FRAME_SEC = 0.1

/**
 * Following as the transport bar shows it: `held` is on, but waiting since
 * the view was scrolled by hand or a stroke was edited while it played.
 */
export type FollowState = 'on' | 'held' | 'off'

export function clampZoom(zoom: number, max: number = zoomMax()): number {
  if (!Number.isFinite(zoom)) return DEFAULT_ZOOM
  const clamped = Math.min(max, Math.max(ZOOM_MIN, zoom))
  // Close enough to a whole fit is the whole fit, so nothing is left to scroll by a hair.
  return clamped < ZOOM_MIN * 1.02 ? ZOOM_MIN : Math.round(clamped * 1000) / 1000
}

/** The next doubling up or halving down: 1, 2, 4, 8, 16 and on in a longer piece, from wherever the zoom is. */
export function stepZoom(zoom: number, direction: 1 | -1, max: number = zoomMax()): number {
  const power = Math.log2(clampZoom(zoom, max))
  const whole = Math.round(power)
  const onStep = Math.abs(power - whole) < 1e-6
  const next = direction > 0 ? (onStep ? whole + 1 : Math.ceil(power)) : onStep ? whole - 1 : Math.floor(power)
  return clampZoom(2 ** next, max)
}

/** The zoom after a Ctrl/Cmd wheel or a pinch: up zooms in. */
export function wheelZoom(zoom: number, deltaY: number): number {
  return clampZoom(zoom * Math.exp(-deltaY * WHEEL_ZOOM_RATE))
}

/** Two fingers nearer each other than this are measured as this far apart, so a pinch that closes does not run away. */
export const PINCH_MIN_GAP_PX = 24

/** The zoom two fingers make: as much further in as they are further apart than when they landed. */
export function pinchZoom(startZoom: number, startGapPx: number, gapPx: number, max: number = zoomMax()): number {
  const from = Math.max(PINCH_MIN_GAP_PX, startGapPx)
  return clampZoom(startZoom * (Math.max(PINCH_MIN_GAP_PX, gapPx) / from), max)
}

/** What the zoom reads as: "1×", "2.8×". */
export function zoomLabel(zoom: number): string {
  return `${Number.isInteger(zoom) ? zoom : zoom.toFixed(1)}×`
}

/**
 * The round times the ruler's labels step by, in seconds, each with the step
 * of the shorter marks between them. The labels stand at times, not at bars:
 * at a tempo where a bar is 2.449 s the ruler still reads 0:00, 0:05, 0:10.
 * Under a second the steps are for a short piece zoomed far in, where a whole
 * second is wider than the pane.
 */
const RULER_STEPS: readonly (readonly [stepSec: number, minorSec: number])[] = [
  [0.01, 0.005],
  [0.02, 0.01],
  [0.05, 0.01],
  [0.1, 0.05],
  [0.2, 0.1],
  [0.5, 0.1],
  [1, 0.5],
  [2, 1],
  [5, 1],
  [10, 5],
  [15, 5],
  [30, 10],
  [60, 15],
  [120, 30],
  [300, 60],
]

/** How the ruler is marked at a zoom: the time between its labels, between the shorter marks, and the decimals a label needs. */
export interface RulerScale {
  stepSec: number
  minorSec: number
  /** Decimals of a second the labels are written with, so two labels never read the same. */
  decimals: number
}

function decimalsOf(stepSec: number): number {
  return stepSec >= 1 ? 0 : stepSec >= 0.1 ? 1 : 2
}

/**
 * Labels on the ruler are never nearer each other than this, in px. Whole
 * seconds have room for the longest label there is ("25:30") and a gap after
 * it. Parts of a second are kept further apart, so the ruler reads in whole
 * seconds until a second is some two hundred px wide and the zoom needs more.
 */
export function rulerLabelPx(decimals: number): number {
  return decimals === 0 ? 44 : 96
}

/**
 * The ruler's marks for a timeline drawn `pxPerSec` wide a second: the
 * shortest round step whose labels have room. A piece longer than the ladder
 * reaches, seen whole in a narrow pane, goes on in doublings of its last step.
 */
export function rulerScale(pxPerSec: number): RulerScale {
  const scaleOf = ([stepSec, minorSec]: readonly [number, number]): RulerScale => ({
    stepSec,
    minorSec,
    decimals: decimalsOf(stepSec),
  })
  // Before the pane is measured: seconds, two apart.
  if (!(pxPerSec > 0)) return scaleOf([2, 1])
  for (const step of RULER_STEPS) {
    if (step[0] * pxPerSec >= rulerLabelPx(decimalsOf(step[0]))) return scaleOf(step)
  }
  let stepSec = RULER_STEPS[RULER_STEPS.length - 1][0] * 2
  while (stepSec * pxPerSec < rulerLabelPx(0)) stepSec *= 2
  return { stepSec, minorSec: stepSec / 2, decimals: 0 }
}

/**
 * The times the ruler labels in a piece `loopSec` long, from 0: every step
 * that is before the end. With `fromSec` and `toSec` only those in that
 * stretch, for a piece zoomed so far in that it has thousands.
 */
export function rulerMarks(scale: RulerScale, loopSec: number, fromSec = 0, toSec = Infinity): number[] {
  const { stepSec } = scale
  if (!(stepSec > 0) || !(loopSec > 0)) return []
  const first = Math.max(0, Math.ceil(fromSec / stepSec - 1e-9))
  // The end of the piece is the brace's post, not a mark.
  const last = Math.ceil(Math.min(loopSec, toSec) / stepSec - 1e-9) - 1
  const marks: number[] = []
  // Counted in steps and written to a thousandth: no dust from adding a step up.
  for (let index = first; index <= last; index++) marks.push(Math.round(index * stepSec * 1000) / 1000)
  return marks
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
 * Where to scroll to so a playhead that stands still is in view, or null
 * while it is: the view turns the page to a playhead off either side, and
 * puts it a little way in from the left.
 */
export function followScroll({ playheadPx, scrollLeft, viewPx, contentPx }: ViewExtent): number | null {
  if (viewPx <= 0 || contentPx <= viewPx) return null
  if (playheadPx >= scrollLeft && playheadPx < scrollLeft + viewPx) return null
  const max = contentPx - viewPx
  const next = Math.min(max, Math.max(0, Math.round(playheadPx - viewPx * FOLLOW_LEAD)))
  return next === Math.round(scrollLeft) ? null : next
}

/**
 * Where the view sits to hold the playhead in its middle, or null when the
 * whole loop fits: at either end of the loop the view stops and the playhead
 * runs on to the edge.
 */
export function centredScroll({ playheadPx, viewPx, contentPx }: Omit<ViewExtent, 'scrollLeft'>): number | null {
  if (viewPx <= 0 || contentPx <= viewPx) return null
  return Math.min(contentPx - viewPx, Math.max(0, Math.round(playheadPx) - Math.floor(viewPx / 2)))
}

/** How much of a gap is still open `elapsedMs` into closing it: it starts and ends gently. */
export function glideLeft(gapPx: number, elapsedMs: number): number {
  const t = Math.min(1, Math.max(0, elapsedMs / FOLLOW_GLIDE_MS))
  return gapPx * (1 - t * t * (3 - 2 * t))
}

/** What following keeps from one frame to the next while it plays. */
export interface Following {
  /** Where it last put the view. */
  scrollLeft: number
  /** Whether that had the playhead in the middle, or the view at an end of the loop. */
  centred: boolean
  /** A gap being closed: how wide it was, and when closing it began. */
  glide: { gapPx: number; atMs: number } | null
}

/**
 * One frame of following while it plays, or null when the whole loop fits.
 * The playhead is held in the middle of the view and the loop runs past
 * under it. A playhead somewhere else in view (Play, a click, following
 * picked up again) is brought there in a short glide, and one out of view
 * (the loop coming round, a jump) at once. A view moved by anything else
 * since `before` starts afresh from where it now is.
 */
export function followPlaying(
  extent: ViewExtent,
  pxPerSec: number,
  nowMs: number,
  before: Following | null,
): Following | null {
  const target = centredScroll(extent)
  if (target === null) return null
  const { playheadPx, scrollLeft, viewPx } = extent
  const untouched = before !== null && Math.abs(scrollLeft - before.scrollLeft) < 1
  const gapPx = target - scrollLeft
  const inView = playheadPx >= scrollLeft && playheadPx < scrollLeft + viewPx
  const playedOn = untouched && before.centred && gapPx >= 0 && gapPx <= pxPerSec * FOLLOW_FRAME_SEC + 2
  if (!inView || Math.abs(gapPx) < 1 || playedOn) return { scrollLeft: target, centred: true, glide: null }
  const glide = (untouched && before.glide) || { gapPx, atMs: nowMs }
  const left = glideLeft(glide.gapPx, nowMs - glide.atMs)
  if (Math.abs(left) < 1) return { scrollLeft: target, centred: true, glide: null }
  return { scrollLeft: Math.round(target - left), centred: false, glide }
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

/** How wide the post at the end of the loop brace is drawn, in px. */
export const BRACE_END_PX = 10

/**
 * Where in the pane the end of the piece stays once the end of the brace is
 * let go: where it was held, or as near to that as has its post in the pane.
 * The end goes to the bar, so near an edge of the pane it can be let go on a
 * bar line a little way past it.
 */
export function heldInPane(heldPx: number, viewPx: number): number {
  return Math.min(viewPx, Math.max(Math.min(BRACE_END_PX, viewPx), heldPx))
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
