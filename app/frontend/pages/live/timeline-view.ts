// What part of the loop the timeline shows: how far it is zoomed in, where
// it is scrolled to, and whether it follows the playhead as Ableton's does:
// playing, the playhead stays in the middle and the loop scrolls past.
// Following never eases: the view is where it belongs on the frame it is asked.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { FIELD_BARS, barBeatsOf, barPlaceOf, gridBeatsOf, unitBeatsOf, type FieldGrid, type TimeSignature } from '@/audio/tempo'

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

/**
 * The marks for the page of the pane the scroll is on and the page on either
 * side, each `pageSec` long: what a piece zoomed far in has made of its
 * thousands. The loop comes round: where that stretch reaches the end of the
 * piece it takes in the start of it too, as far as it would from the first
 * page. A view that follows the playhead over the end then lands on marks
 * that are already there, and not on a bare ruler until they are made again
 * for the page it is on.
 */
export function rulerMarksAround(scale: RulerScale, loopSec: number, page: number, pageSec: number): number[] {
  const fromSec = (page - 1) * pageSec
  const toSec = (page + 2) * pageSec
  const marks = rulerMarks(scale, loopSec, fromSec, toSec)
  if (toSec < loopSec || !(fromSec > 0)) return marks
  // Up to where the stretch itself starts: no time is marked twice.
  return [...rulerMarks(scale, loopSec, 0, Math.min(fromSec, 2 * pageSec)), ...marks]
}

/**
 * How the ruler of a piece read by tempo is marked at a zoom: the beats
 * (quarter notes) between its labels and between the shorter marks, and what
 * a label names. The marks stand at bars and beats, whatever they come to in
 * seconds.
 */
export interface BarRulerScale {
  stepBeats: number
  minorBeats: number
  /** What the labels count: bars ("5"), the counts of the signature in them ("5.2"), or sixteenths of a count ("5.2.3"). */
  names: 'bar' | 'beat' | 'part'
}

/** Labels of a bar ruler are never nearer each other than this, in px: room for "128.4.3" at the finest, "128" at the widest. */
const BAR_LABEL_PX = { bar: 28, beat: 40, part: 52 } as const
/** The shorter marks are never nearer each other than this, in px. */
const BAR_MINOR_PX = 5

/**
 * The marks of a bar ruler drawn `pxPerBeat` wide a beat, for bars of
 * `signature`: the finest of sixteenths, counts, bars and bars in twos, fours
 * and so on whose labels have room.
 */
export function barRulerScale(pxPerBeat: number, signature: TimeSignature): BarRulerScale {
  const bar = barBeatsOf(signature)
  const unit = unitBeatsOf(signature)
  const part = unit / 4
  // Before the pane is measured: bars.
  if (!(pxPerBeat > 0)) return { stepBeats: bar, minorBeats: bar, names: 'bar' }
  const minor = (stepBeats: number, finer: number) => (finer * pxPerBeat >= BAR_MINOR_PX ? finer : stepBeats)
  if (part * pxPerBeat >= BAR_LABEL_PX.part) return { stepBeats: part, minorBeats: part, names: 'part' }
  if (unit * pxPerBeat >= BAR_LABEL_PX.beat) return { stepBeats: unit, minorBeats: minor(unit, part), names: 'beat' }
  let bars = 1
  while (bars * bar * pxPerBeat < BAR_LABEL_PX.bar) bars *= 2
  const stepBeats = bars * bar
  return { stepBeats, minorBeats: bars === 1 ? minor(stepBeats, unit) : minor(stepBeats, stepBeats / 2), names: 'bar' }
}

/** What a bar ruler writes at `beat`: the bar alone on a bar line, the count after it within a bar, a sixteenth after that. */
export function barRulerLabel(scale: BarRulerScale, beat: number, signature: TimeSignature): string {
  const place = barPlaceOf(beat, signature)
  if (scale.names === 'bar') return String(place.bar)
  const part = Math.min(3, Math.floor(place.part * 4 + 1e-6)) + 1
  if (scale.names === 'part' && part > 1) return `${place.bar}.${place.beat}.${part}`
  return place.beat === 1 ? String(place.bar) : `${place.bar}.${place.beat}`
}

/**
 * The beats a ruler or a grid marks in a piece `fieldBeats` long, every
 * `stepBeats` from the start to before the end. With `fromBeat` and `toBeat`
 * only those in that stretch.
 */
export function beatMarks(stepBeats: number, fieldBeats: number, fromBeat = 0, toBeat = Infinity): number[] {
  if (!(stepBeats > 0) || !(fieldBeats > 0)) return []
  const first = Math.max(0, Math.ceil(fromBeat / stepBeats - 1e-9))
  // The end of the piece is the brace's post, not a mark.
  const last = Math.ceil(Math.min(fieldBeats, toBeat) / stepBeats - 1e-9) - 1
  const marks: number[] = []
  // Counted in steps, with no dust from adding a step up: a third of a beat is a triplet's.
  for (let index = first; index <= last; index++) marks.push(Math.round(index * stepBeats * 1e6) / 1e6)
  return marks
}

/**
 * Whether the lines of a grid `stepBeats` apart start over at each bar of
 * `barBeats`: where the step does not go into the bar a whole number of times
 * (a half note in three four), as what is placed lands (`gridBarSec`).
 */
export function gridStartsOver(stepBeats: number, barBeats: number): boolean {
  if (!(stepBeats > 0) || !(stepBeats < barBeats)) return false
  const fits = barBeats / stepBeats
  return Math.abs(fits - Math.round(fits)) >= 1e-6
}

/**
 * The beats a grid marks, as `beatMarks` has them, in bars of `barBeats`:
 * counted from the start of each bar where the step does not fit the bar, so
 * every bar line has a line and the last step of a bar is the shorter one.
 */
export function gridMarks(stepBeats: number, barBeats: number, fieldBeats: number, fromBeat = 0, toBeat = Infinity): number[] {
  if (!gridStartsOver(stepBeats, barBeats)) return beatMarks(stepBeats, fieldBeats, fromBeat, toBeat)
  if (!(fieldBeats > 0)) return []
  const end = Math.min(fieldBeats, toBeat)
  const inBar = Math.ceil(barBeats / stepBeats - 1e-9)
  const marks: number[] = []
  for (let bar = Math.max(0, Math.floor(fromBeat / barBeats + 1e-9)); bar * barBeats < end - 1e-9; bar++) {
    for (let index = 0; index < inBar; index++) {
      const beat = Math.round((bar * barBeats + index * stepBeats) * 1e6) / 1e6
      if (beat >= fromBeat - 1e-9 && beat < end - 1e-9) marks.push(beat)
    }
  }
  return marks
}

/**
 * The beats marked for the page of the pane the scroll is on and the page on
 * either side, as `rulerMarksAround` has them for times. With `barBeats` they
 * are a grid's, which can start over at each bar (`gridMarks`).
 */
export function beatMarksAround(stepBeats: number, fieldBeats: number, page: number, pageBeats: number, barBeats?: number): number[] {
  const fromBeat = (page - 1) * pageBeats
  const toBeat = (page + 2) * pageBeats
  const between = (from: number, to: number) =>
    barBeats === undefined ? beatMarks(stepBeats, fieldBeats, from, to) : gridMarks(stepBeats, barBeats, fieldBeats, from, to)
  const marks = between(fromBeat, toBeat)
  if (toBeat < fieldBeats || !(fromBeat > 0)) return marks
  return [...between(0, Math.min(fromBeat, 2 * pageBeats)), ...marks]
}

/** Lines of the grid are never drawn nearer each other than this, in px. */
export const GRID_LINE_PX = 8

/**
 * How far apart the field's grid lines are drawn, in beats: the grid's own
 * step where its lines have room. Where they have none, the lines are those
 * of the next wider step that has (quarters and halves of a count, counts,
 * bars, then bars in twos and fours), so a fine grid seen from far off thins
 * out and never smears. What is placed still lands on the grid's own step,
 * and a line is only drawn where one of those is: a wider step is taken only
 * if it is whole steps of the grid's (triplets thin out to counts, not to
 * halves of them), and the bar always is, since the lines start over at it.
 */
export function gridLineBeats(grid: FieldGrid, pxPerBeat: number, signature: TimeSignature): number {
  const step = gridBeatsOf(grid, barBeatsOf(signature))
  if (!(pxPerBeat > 0) || step * pxPerBeat >= GRID_LINE_PX) return step
  const unit = unitBeatsOf(signature)
  let wider = barBeatsOf(signature)
  const wholeSteps = (one: number) => Math.abs(one / step - Math.round(one / step)) < 1e-6
  for (const one of [unit / 4, unit / 2, unit]) {
    // Inside the bar the wider lines must be the grid's own, and go into the bar as the grid's do.
    if (one > step && one < wider && one * pxPerBeat >= GRID_LINE_PX && wholeSteps(one) && !gridStartsOver(one, wider)) return one
  }
  if (wider > step && wider * pxPerBeat >= GRID_LINE_PX) return wider
  while (wider <= step || wider * pxPerBeat < GRID_LINE_PX) wider *= 2
  return wider
}

/** Whether `beat` is on a bar line of `signature`: those lines are drawn stronger. */
export function onBarLine(beat: number, signature: TimeSignature): boolean {
  const bar = barBeatsOf(signature)
  const within = beat - Math.floor(beat / bar + 1e-9) * bar
  return Math.abs(within) < 1e-6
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
 * Where the view sits to hold the playhead in its middle, or null when the
 * whole loop fits: at either end of the loop the view stops and the playhead
 * runs on to the edge. Playing, the view is put here on every frame, from
 * wherever it was: Play, a click and the loop coming round all land at once,
 * with nothing eased.
 */
export function centredScroll({ playheadPx, viewPx, contentPx }: Omit<ViewExtent, 'scrollLeft'>): number | null {
  if (viewPx <= 0 || contentPx <= viewPx) return null
  return Math.min(contentPx - viewPx, Math.max(0, Math.round(playheadPx) - Math.floor(viewPx / 2)))
}

/**
 * Where to scroll to so a playhead that stands still is in view, or null
 * while it is: the view goes at once to a playhead off either side, and puts
 * it where playing holds it, so that Play from there moves nothing.
 */
export function followScroll(extent: ViewExtent): number | null {
  const { playheadPx, scrollLeft, viewPx, contentPx } = extent
  if (viewPx <= 0 || contentPx <= viewPx) return null
  if (playheadPx >= scrollLeft && playheadPx < scrollLeft + viewPx) return null
  const next = centredScroll(extent)
  return next === null || next === Math.round(scrollLeft) ? null : next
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
