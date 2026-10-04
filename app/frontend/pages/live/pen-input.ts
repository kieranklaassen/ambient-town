// The pen and the hand on the paint field. Once a pen has touched a touch
// screen, the pen paints and a finger does what the select tool does; a palm
// that lands while the pen is at work is ignored. Everything here is what a
// web page is told about a pen: its pointer type, its pressure and, on pens
// that have one, the eraser at the other end. (An Apple Pencil has no eraser
// end, and its double tap and squeeze never reach a page.) The rules are pure,
// so the gestures are testable without a screen; the one thing kept is whether
// a pen has been seen, and when it was last at work.

import { useSyncExternalStore } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import type { PaintTool } from './paint-tools'
import type { AutomationPoint } from './timeline-model'

export type PointerKind = 'mouse' | 'touch' | 'pen'

/** What a pointer event came from; anything that does not say is a mouse. */
export function pointerKind(event: { pointerType?: string }): PointerKind {
  return event.pointerType === 'pen' ? 'pen' : event.pointerType === 'touch' ? 'touch' : 'mouse'
}

/** The eraser end of a pen in `buttons`, and the button its press names. */
const ERASER_BUTTONS = 32
const ERASER_BUTTON = 5

/** A pen turned around, on pens that have an eraser at the other end. */
export function isEraserEnd(event: { pointerType?: string; buttons?: number; button?: number }): boolean {
  if (event.pointerType !== 'pen') return false
  return ((event.buttons ?? 0) & ERASER_BUTTONS) !== 0 || event.button === ERASER_BUTTON
}

/**
 * The tool a pointer works with. An eraser end erases, whatever is picked.
 * With the pencil on, the pen paints unless Erase or Automate is picked, and
 * a finger selects; a mouse, and everything with the pencil off, has the tool
 * that is picked.
 */
export function pointerTool(
  tool: PaintTool,
  kind: PointerKind,
  { pencil, eraser = false }: { pencil: boolean; eraser?: boolean },
): PaintTool {
  if (eraser) return 'erase'
  if (!pencil) return tool
  if (kind === 'touch') return 'select'
  if (kind === 'pen') return tool === 'select' ? 'paint' : tool
  return tool
}

// The pencil switch ----------------------------------------------------------------

export const PENCIL_STORAGE_KEY = 'ambient-live.pencil'

/** A screen that takes fingers: where a pen and a hand can share the work. */
export function hasTouchScreen(): boolean {
  return typeof navigator !== 'undefined' && (navigator.maxTouchPoints ?? 0) > 0
}

/**
 * Whether the pen paints and a finger selects. Until the person says, it is on
 * where the screen takes fingers: a pen on a tablet beside a mouse has no
 * hand on the screen to select with, and keeps the tool that is picked.
 */
export function readStoredPencil(storage: StorageLike | null, touchScreen: boolean = hasTouchScreen()): boolean {
  try {
    const stored = storage?.getItem(PENCIL_STORAGE_KEY)
    return stored === 'on' ? true : stored === 'off' ? false : touchScreen
  } catch {
    return touchScreen
  }
}

export function storePencil(storage: StorageLike | null, on: boolean): void {
  try {
    storage?.setItem(PENCIL_STORAGE_KEY, on ? 'on' : 'off')
  } catch {
    // Storage full or blocked: the setting holds for this visit only.
  }
}

// The pen, as the page has seen it ----------------------------------------------------

/** How long after the pen was last on the screen a touch that lands is still taken for the palm of the hand holding it. */
export const PALM_AFTER_PEN_MS = 350

interface PenEvent {
  type: string
  pointerType?: string
  pointerId?: number
}

/**
 * What the page knows of the pen: whether one has been seen this visit, whether
 * it is on the screen, when it was last heard from and how often it has come down.
 */
export class PenWatch {
  seen = false
  /** How many times a pen has come down: what a held tool reads to know the pen worked meanwhile. */
  presses = 0
  private down = new Set<number>()
  private lastAt = -Infinity
  private listeners = new Set<() => void>()

  /**
   * Takes every pointer event: the ones not from a pen change nothing. A pen
   * that only hovers has been seen, and is not at work: the other hand is
   * free to select while it waits over the screen.
   */
  note(event: PenEvent, now: number = performance.now()): void {
    if (event.pointerType !== 'pen') return
    const id = event.pointerId ?? 0
    if (event.type === 'pointerdown') {
      if (!this.down.has(id)) this.presses += 1
      this.down.add(id)
    }
    if (this.down.has(id)) this.lastAt = now
    if (event.type === 'pointerup' || event.type === 'pointercancel') this.down.delete(id)
    if (this.seen) return
    this.seen = true
    for (const listener of this.listeners) listener()
  }

  /** The pen is on the screen. */
  get isDown(): boolean {
    return this.down.size > 0
  }

  /** The pen is on the screen, or was a moment ago: a touch that lands now is a palm. */
  atWork(now: number = performance.now()): boolean {
    return this.isDown || now - this.lastAt < PALM_AFTER_PEN_MS
  }

  subscribe = (listener: () => void): (() => void) => {
    this.listeners.add(listener)
    return () => this.listeners.delete(listener)
  }

  /** As if no pen had ever been seen: for tests. */
  reset(): void {
    const was = this.seen
    this.seen = false
    this.presses = 0
    this.down.clear()
    this.lastAt = -Infinity
    if (was) for (const listener of this.listeners) listener()
  }
}

/** The one pen watch of the page. */
export const penWatch = new PenWatch()

const PEN_EVENTS = ['pointerdown', 'pointermove', 'pointerup', 'pointercancel'] as const
let watchers = 0
// One listener for every watcher: the last to stop takes off the one the first put on.
const notePen = (event: Event) => penWatch.note(event as PointerEvent)

/**
 * Tells the pen watch of every pen event on the page, before anything the
 * event lands on hears of it. Returns what stops it.
 */
export function watchPens(target: Pick<Window, 'addEventListener' | 'removeEventListener'> = window): () => void {
  watchers += 1
  if (watchers === 1) for (const type of PEN_EVENTS) target.addEventListener(type, notePen, true)
  return () => {
    watchers -= 1
    if (watchers === 0) for (const type of PEN_EVENTS) target.removeEventListener(type, notePen, true)
  }
}

/** Whether a pen has touched the screen, or hovered over it, this visit. */
export function usePenSeen(): boolean {
  return useSyncExternalStore(
    penWatch.subscribe,
    () => penWatch.seen,
    () => false,
  )
}

// Pressure -----------------------------------------------------------------------------

/** The pressure that plays a stroke at its full level; a pencil pressed harder than this is no louder. */
export const PEN_FULL_PRESSURE = 0.5
/** The level the lightest touch draws, as an automation value: 18 dB under the full level. */
export const PEN_LIGHTEST_LEVEL = 0.55
/** Pressures closer together than this are one pressure: a pen that reports none says 0.5 throughout. */
export const PEN_PRESSURE_SPREAD = 0.08
/** How many level points a stroke painted with pressure keeps at most. */
export const PEN_LEVEL_POINTS = 16

/** The level a pressure draws, as an automation value: light is quiet, and it rises fast at first. */
export function pressureLevel(pressure: number): number {
  const pressed = Math.min(1, Math.max(0, pressure / PEN_FULL_PRESSURE))
  const level = PEN_LIGHTEST_LEVEL + (1 - PEN_LIGHTEST_LEVEL) * Math.pow(pressed, 0.7)
  return Math.round(level * 100) / 100
}

/** How hard the pen pressed along a stroke as it was painted: the last pressure at each step along the loop. */
export interface PressureTrace {
  stepSec: number
  samples: Map<number, number>
}

export function createPressureTrace(stepSec: number): PressureTrace {
  return { stepSec: stepSec > 0 ? stepSec : 0.01, samples: new Map() }
}

/** The pen was at `sec` with this pressure; going back over a place draws it again. */
export function tracePressure(trace: PressureTrace, sec: number, pressure: number): void {
  if (!Number.isFinite(sec) || !Number.isFinite(pressure)) return
  trace.samples.set(Math.round(sec / trace.stepSec), Math.min(1, Math.max(0, pressure)))
}

/** The pen pressed harder in some places than in others: it has a level to draw. */
export function pressureVaries(trace: PressureTrace): boolean {
  let low = Infinity
  let high = -Infinity
  for (const pressure of trace.samples.values()) {
    low = Math.min(low, pressure)
    high = Math.max(high, pressure)
  }
  return high - low >= PEN_PRESSURE_SPREAD
}

/** Drops the points a straight line between their neighbours already draws, within `slack` of level. */
export function thinned(points: readonly AutomationPoint[], slack: number): AutomationPoint[] {
  if (points.length <= 2) return [...points]
  const keep = new Array<boolean>(points.length).fill(false)
  keep[0] = true
  keep[points.length - 1] = true
  const spans: [number, number][] = [[0, points.length - 1]]
  while (spans.length > 0) {
    const [from, to] = spans.pop() as [number, number]
    const [t0, v0] = points[from]
    const [t1, v1] = points[to]
    let worst = -1
    let off = slack
    for (let index = from + 1; index < to; index += 1) {
      const [t, value] = points[index]
      const line = t1 === t0 ? v0 : v0 + ((v1 - v0) * (t - t0)) / (t1 - t0)
      const distance = Math.abs(value - line)
      if (distance > off) {
        worst = index
        off = distance
      }
    }
    if (worst < 0) continue
    keep[worst] = true
    spans.push([from, worst], [worst, to])
  }
  return points.filter((_, index) => keep[index])
}

/**
 * The level line a pressure trace draws on a stroke from `startSec` that is
 * `durationSec` long: what the automate tool would have drawn by hand, in as
 * few points as say it. Empty when the pen pressed the same throughout, which
 * leaves the stroke flat.
 */
export function pressureLevels(
  trace: PressureTrace,
  startSec: number,
  durationSec: number,
  maxPoints: number = PEN_LEVEL_POINTS,
): AutomationPoint[] {
  if (durationSec <= 0 || !pressureVaries(trace)) return []
  const along = [...trace.samples.entries()]
    .map(([step, pressure]): AutomationPoint => [(step * trace.stepSec - startSec) / durationSec, pressureLevel(pressure)])
    .filter(([t]) => t >= 0 && t <= 1)
    .sort((a, b) => a[0] - b[0])
  if (along.length < 2) return []
  let slack = 0.03
  let points = thinned(along, slack)
  while (points.length > maxPoints) {
    slack *= 1.5
    points = thinned(along, slack)
  }
  return points.map(([t, value]): AutomationPoint => [Math.round(t * 1000) / 1000, value])
}

// Scratching out -----------------------------------------------------------------------

/** How far the pen has to go each way for it to count as a stroke of a scratch, in px. */
export const SCRATCH_LEG_PX = 12
/** How many times it has to turn back, */
export const SCRATCH_TURNS = 3
/** and within how long: a hand rubbing turns four times a second or more, one choosing a length does not. */
export const SCRATCH_WINDOW_MS = 500

/**
 * A pen going back and forth over the same place, as one rubs something out.
 * Painting goes one way, so a drag that turns back three times within half a
 * second is no stroke: it is a scratch, and takes the paint under it.
 */
export interface Scratch {
  /** Where the pen last turned, and the furthest it has gone since. */
  pivotX: number
  farX: number
  /** When each turn came. */
  turns: number[]
  /** Everything the pen has covered since it came down: seconds along the loop and px down the field. */
  fromSec: number
  toSec: number
  topPx: number
  bottomPx: number
}

export function startScratch(x: number, sec: number, yPx: number): Scratch {
  return { pivotX: x, farX: x, turns: [], fromSec: sec, toSec: sec, topPx: yPx, bottomPx: yPx }
}

/** Follows the pen; true once it has turned back often enough, fast enough, to be a scratch. */
export function followScratch(scratch: Scratch, x: number, sec: number, yPx: number, now: number): boolean {
  scratch.fromSec = Math.min(scratch.fromSec, sec)
  scratch.toSec = Math.max(scratch.toSec, sec)
  scratch.topPx = Math.min(scratch.topPx, yPx)
  scratch.bottomPx = Math.max(scratch.bottomPx, yPx)
  const direction = Math.sign(scratch.farX - scratch.pivotX)
  if (direction === 0 || (x - scratch.farX) * direction > 0) {
    // Not yet going anywhere, or still going the way it was.
    scratch.farX = x
  } else if (Math.abs(x - scratch.farX) >= SCRATCH_LEG_PX) {
    // Come back far enough to be on its way the other way: a turn, when the way there was long enough too.
    const leg = Math.abs(scratch.farX - scratch.pivotX)
    scratch.pivotX = scratch.farX
    scratch.farX = x
    if (leg >= SCRATCH_LEG_PX) scratch.turns.push(now)
  }
  const turns = scratch.turns
  return turns.length >= SCRATCH_TURNS && now - turns[turns.length - SCRATCH_TURNS] <= SCRATCH_WINDOW_MS
}

/**
 * What a scratch rubs out: the rows it covered, and the time it covered taken
 * out to the grid on both sides, so it always takes the cells it touched.
 * `stepSec` of 0 leaves the time as it was rubbed.
 */
export function scratchedSpan(
  scratch: Scratch,
  rowPx: number,
  rows: number,
  stepSec: number,
  loopLengthSec: number,
): { fromSec: number; toSec: number; row: number; rows: number } {
  const clampRow = (row: number) => Math.min(rows - 1, Math.max(0, row))
  const top = clampRow(Math.floor(scratch.topPx / rowPx))
  const bottom = clampRow(Math.floor(scratch.bottomPx / rowPx))
  const from = stepSec > 0 ? Math.floor(scratch.fromSec / stepSec) * stepSec : scratch.fromSec
  const to = stepSec > 0 ? Math.ceil(scratch.toSec / stepSec) * stepSec : scratch.toSec
  return {
    fromSec: Math.max(0, from),
    toSec: Math.min(loopLengthSec, to),
    row: top,
    rows: bottom - top + 1,
  }
}
