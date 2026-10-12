// The tools of the paint field and the pure geometry they share, so the
// gestures are testable without a DOM.

import { automationPositions } from '@kieranklaassen/live-mix/react'

import { dragCopyLabel, dragSketchLabel } from './keymap'
import { TOUCH_SLACK_SEC } from './timeline-clips'
import {
  LOOP_LENGTH_SEC,
  ROW_PX,
  clampRow,
  clampRows,
  gridSec,
  lastLineSec,
  snapDownSec,
  snapUpSec,
  stepAfterSec,
  type AutomationPoint,
  type SampleRegion,
} from './timeline-model'
import type { ClipDragTarget } from './use-clip-drag'

export type PaintTool = 'select' | 'paint' | 'erase' | 'automate' | 'sketch'

/**
 * `key` is the app's own digit for the tool; `liveKey` is the letter Ableton
 * Live has for the same mode, which takes the tool and gives it back.
 */
export const PAINT_TOOLS: readonly {
  tool: PaintTool
  label: string
  key: string
  liveKey?: string
  hint: string
}[] = [
  { tool: 'select', label: 'Select', key: '1', hint: 'Move, trim and fade strokes, and set their level' },
  { tool: 'paint', label: 'Paint', key: '2', liveKey: 'B', hint: 'Drag on the field to paint the brush' },
  { tool: 'erase', label: 'Erase', key: '3', hint: 'Drag across a stroke to take paint away' },
  {
    tool: 'automate',
    label: 'Automate',
    key: '4',
    liveKey: 'A with the computer keyboard off',
    hint: 'Click a stroke to draw its level',
  },
  { tool: 'sketch', label: 'Sketch', key: '5', hint: 'Draw where a sound should be, then say what it is' },
]

/** How close a press has to be to an automation node to grab it, in px. */
export const AUTOMATION_GRAB_PX = 7

/**
 * What the pointer is over on a stroke: a part the select tool drags, or with
 * the automate tool a level point or the stroke around it.
 */
export type StrokeHover = ClipDragTarget | 'point' | 'level'

/** What each tool does, for the hint line in the toolbar. */
export const TOOL_HINTS: Record<PaintTool, string> = {
  select: 'Drag a stroke to move it. Ends trim or loop, top corners fade, the line sets its level.',
  paint: 'Drag across the field to paint the brush. Bigger brush, louder. Lower, further away.',
  erase: 'Drag across a stroke to cut a gap. Click a stroke to remove it.',
  automate: 'Click a stroke to add a level point. Drag points to shape it. Alt-click removes one.',
  sketch: 'Drag from where a sound should start to where it ends, up for loud and down for soft. Then say what it is.',
}

/** What the sketch key does, as the Paint and Select tools say it: the key is the platform's own. */
export function sketchKeyHint(): string {
  return `${dragSketchLabel()}+drag sketches a sound to be made instead.`
}

const NO_BRUSH_HINT = 'Pick a sound in the browser to paint with, or drag one onto the field.'

/** With the pencil on, Select and Paint come to the same: what the pen does, and what the hand does. */
export const PENCIL_HINT =
  'The pencil paints: press harder for louder, scratch back and forth to rub out. A finger moves and trims strokes.'

// Short, and the verb first: with a stroke selected the line has little room.
const SELECT_HOVER_HINTS: Record<ClipDragTarget, string> = {
  move: `Drag to move, or with ${dragCopyLabel()} to copy.`,
  'trim-start': 'Drag to trim the start.',
  'trim-end': 'Drag to trim. Pull out to loop.',
  'fade-in': 'Drag to fade in. Double-click resets.',
  'fade-out': 'Drag to fade out. Double-click resets.',
  gain: 'Drag to set level. Double-click resets.',
}

/**
 * The toolbar's hint: what the tool does, or what a press would do to the
 * part of a stroke under the pointer.
 */
export function toolHint(
  tool: PaintTool,
  hover: StrokeHover | null = null,
  { hasBrush = true, pencil = false }: { hasBrush?: boolean; pencil?: boolean } = {},
): string {
  if (tool === 'select' && hover !== null && hover !== 'point' && hover !== 'level') {
    return SELECT_HOVER_HINTS[hover]
  }
  if (pencil && (tool === 'select' || tool === 'paint')) return hasBrush ? PENCIL_HINT : NO_BRUSH_HINT
  if (tool === 'automate' && hover === 'point') {
    return 'Drag to set the level. Alt-click removes.'
  }
  if (tool === 'automate' && hover === 'level') {
    return 'Click to add a level point.'
  }
  if (tool === 'paint' && !hasBrush) return NO_BRUSH_HINT
  return TOOL_HINTS[tool]
}

/**
 * The cursor over a stroke. With the select tool it says what a press there
 * would drag, and a drag in flight keeps the cursor it started with.
 */
export function strokeCursor(
  tool: PaintTool,
  hover: StrokeHover | null,
  dragTarget: ClipDragTarget | null = null,
): string {
  if (tool === 'erase') return 'cell'
  if (tool === 'paint' || tool === 'sketch') return 'crosshair'
  if (tool === 'automate') return hover === 'point' ? 'pointer' : 'crosshair'
  switch (dragTarget ?? hover) {
    case 'trim-start':
    case 'trim-end':
      return 'ew-resize'
    case 'fade-in':
      return 'nwse-resize'
    case 'fade-out':
      return 'nesw-resize'
    case 'gain':
      return 'ns-resize'
    default:
      return dragTarget === 'move' ? 'grabbing' : 'grab'
  }
}

/** A fade's length as the handle's readout shows it: "1.5 s". */
export function fadeReadout(sec: number): string {
  return `${Math.max(0, sec).toFixed(1)} s`
}

/** A fade's length as its number field shows it: hundredths at most, no trailing zeros. */
export function fadeFieldValue(sec: number): string {
  return String(Math.round(Math.max(0, sec) * 100) / 100)
}

/** A stroke's level as the grip's readout shows it: "−6.0 dB", "+3.0 dB", "0.0 dB". */
export function levelReadout(gainDb: number): string {
  const tenths = Math.round(gainDb * 10) / 10
  const sign = tenths < 0 ? '−' : tenths > 0 ? '+' : ''
  return `${sign}${Math.abs(tenths).toFixed(1)} dB`
}

/** A stroke's level as its number field shows it: tenths at most, no trailing zeros. */
export function levelFieldValue(gainDb: number): string {
  return String(Math.round(gainDb * 10) / 10 || 0)
}

/**
 * The top row of a stroke `rows` tall painted with the pointer at `yPx`, kept
 * inside the room. `rowPx` is how tall a row is drawn.
 */
export function paintRow(yPx: number, rows: number, rowPx: number = ROW_PX): number {
  const centred = Math.floor(yPx / rowPx) - Math.floor((clampRows(rows) - 1) / 2)
  return clampRow(centred, rows)
}

export interface PaintedSpan {
  startSec: number
  durationSec: number
}

/**
 * The span a paint drag covers, from the cell the press landed in to the
 * pointer, in either direction, at least one grid step long and inside the loop.
 * `mostSec` is the longest the brush's sound lets a stroke be (`mostLengthSec`):
 * past it the span stops growing, and stays against the cell of the press.
 */
export function paintedSpan(
  anchorSec: number,
  pointerSec: number,
  stepSec: number = gridSec(),
  loopLengthSec: number = LOOP_LENGTH_SEC,
  mostSec = Infinity,
): PaintedSpan {
  const min = stepSec > 0 ? stepSec : 0.05
  const floor = (sec: number) => snapDownSec(sec, stepSec)
  const ceil = (sec: number) => snapUpSec(sec, stepSec)
  // The last line a stroke can start on: a step before the end, or nearer it where the piece is no whole number of steps.
  const last = stepSec > 0 ? lastLineSec(stepSec, loopLengthSec) : loopLengthSec - min
  const anchor = Math.min(Math.max(0, floor(anchorSec)), last)
  // The cell the press landed in: a step, or what is left of the bar or of the piece where the grid stops short of one.
  const cell = stepSec > 0 ? Math.min(stepAfterSec(anchor, stepSec), loopLengthSec - anchor) : min
  const forward = pointerSec >= anchor
  const from = forward ? anchor : Math.max(0, floor(pointerSec))
  const to = forward ? Math.min(loopLengthSec, Math.max(anchor + cell, ceil(pointerSec))) : anchor + cell
  if (to - from <= mostSec + TOUCH_SLACK_SEC) return { startSec: from, durationSec: to - from }
  // A sound that ends is not painted past its end: forward the span stops there, backward it starts that far before the press.
  return forward ? { startSec: from, durationSec: mostSec } : { startSec: to - mostSec, durationSec: mostSec }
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

/**
 * Where a dragged automation point goes: as far from where it stood as the
 * pointer is from where it took hold. A node is drawn pulled in from a
 * stroke's rounded ends, and a press lands a few px off its centre, so the
 * pointer's own position is not the point's; a press that does not move
 * leaves the point where it was.
 */
export function dragAutomationPoint(
  origin: AutomationPoint,
  grab: AutomationPoint,
  pointer: AutomationPoint,
): AutomationPoint {
  // Exactly where it was, not a rounding error away from it.
  if (pointer[0] === grab[0] && pointer[1] === grab[1]) return origin
  const unit = (value: number) => Math.min(1, Math.max(0, value))
  // The offset between the point and the press is kept, so a point pressed dead on follows the pointer.
  return [unit(pointer[0] + (origin[0] - grab[0])), unit(pointer[1] + (origin[1] - grab[1]))]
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

/**
 * Strokes an erase drag on `row` between two seconds takes paint from; a
 * scratch covers `rows` of them from there down. One the span only touches is
 * not among them, a hair into it or not.
 */
export function strokesUnderErase(
  regions: readonly SampleRegion[],
  row: number,
  fromSec: number,
  toSec: number,
  rows = 1,
): SampleRegion[] {
  const from = Math.min(fromSec, toSec)
  const to = Math.max(fromSec, toSec)
  return regions.filter(
    (region) =>
      row + rows > region.row &&
      row < region.row + region.rows &&
      region.startSec < to - TOUCH_SLACK_SEC &&
      region.startSec + region.durationSec > from + TOUCH_SLACK_SEC,
  )
}
