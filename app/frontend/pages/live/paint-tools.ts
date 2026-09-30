// The tools of the paint field and the pure geometry they share, so the
// gestures are testable without a DOM.

import { automationPositions } from '@kieranklaassen/live-mix/react'

import {
  LOOP_LENGTH_SEC,
  ROW_PX,
  SNAP_SEC,
  clampRows,
  type AutomationPoint,
  type SampleRegion,
} from './timeline-model'

export type PaintTool = 'select' | 'paint' | 'erase' | 'automate'

export const PAINT_TOOLS: readonly { tool: PaintTool; label: string; key: string; hint: string }[] = [
  { tool: 'select', label: 'Select', key: '1', hint: 'Move, trim and fade strokes' },
  { tool: 'paint', label: 'Paint', key: '2', hint: 'Drag on the field to paint the brush' },
  { tool: 'erase', label: 'Erase', key: '3', hint: 'Drag across a stroke to take paint away' },
  { tool: 'automate', label: 'Automate', key: '4', hint: 'Click a stroke to draw its level' },
]

/** How close a press has to be to an automation node to grab it, in px. */
export const AUTOMATION_GRAB_PX = 7

/** The top row of a stroke `rows` tall painted with the pointer at `yPx`, kept inside the field. */
export function paintRow(yPx: number, rows: number, fieldRows: number): number {
  const centred = Math.floor(yPx / ROW_PX) - Math.floor((clampRows(rows) - 1) / 2)
  return Math.min(Math.max(0, fieldRows - clampRows(rows)), Math.max(0, centred))
}

export interface PaintedSpan {
  startSec: number
  durationSec: number
}

/**
 * The span a paint drag covers, from the cell the press landed in to the
 * pointer, in either direction, at least one grid step long and inside the loop.
 */
export function paintedSpan(
  anchorSec: number,
  pointerSec: number,
  stepSec: number = SNAP_SEC,
  loopLengthSec: number = LOOP_LENGTH_SEC,
): PaintedSpan {
  const min = stepSec > 0 ? stepSec : 0.05
  const floor = (sec: number) => (stepSec > 0 ? Math.floor(sec / stepSec) * stepSec : sec)
  const ceil = (sec: number) => (stepSec > 0 ? Math.ceil(sec / stepSec) * stepSec : sec)
  const anchor = Math.min(Math.max(0, floor(anchorSec)), loopLengthSec - min)
  const forward = pointerSec >= anchor
  const from = forward ? anchor : Math.max(0, floor(pointerSec))
  const to = forward ? Math.min(loopLengthSec, Math.max(anchor + min, ceil(pointerSec))) : anchor + min
  return { startSec: from, durationSec: to - from }
}

/** The automation value a point inside a stroke stands for; the inverse of how the stroke draws it. */
export function automationAt(
  xPx: number,
  yPx: number,
  widthPx: number,
  heightPx: number,
): AutomationPoint {
  const pad = Math.min(widthPx / 2, Math.max(4, Math.round(heightPx * 0.15)))
  const span = Math.max(1, widthPx - pad * 2)
  const t = Math.min(1, Math.max(0, (xPx - pad) / span))
  const value = Math.min(1, Math.max(0, 1 - (yPx - 5) / Math.max(1, heightPx - 10)))
  return [t, value]
}

/** Index of the automation node under a press, or −1. */
export function automationNodeAt(
  clip: SampleRegion,
  xPx: number,
  yPx: number,
  widthPx: number,
  heightPx: number,
): number {
  const nodes = automationPositions(clip.automation, widthPx, heightPx)
  let best = -1
  let bestDistance = AUTOMATION_GRAB_PX
  nodes.forEach(([x, y], index) => {
    const distance = Math.hypot(x - xPx, y - yPx)
    if (distance <= bestDistance) {
      best = index
      bestDistance = distance
    }
  })
  return best
}

/** Strokes an erase drag on `row` between two seconds takes paint from. */
export function strokesUnderErase(
  regions: readonly SampleRegion[],
  row: number,
  fromSec: number,
  toSec: number,
): SampleRegion[] {
  const from = Math.min(fromSec, toSec)
  const to = Math.max(fromSec, toSec)
  return regions.filter(
    (region) =>
      row >= region.row &&
      row < region.row + region.rows &&
      region.startSec < to &&
      region.startSec + region.durationSec > from,
  )
}
