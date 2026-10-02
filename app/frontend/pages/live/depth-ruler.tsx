import type { ReactNode } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { DEPTH_ROWS, placeAt, strokeCentreRow, type StrokePlace, type StrokeRows } from './paint-depth'
import { ROW_PX } from './timeline-model'

// The ruler down the left of the field, as the seconds run along its top: how
// much quieter a stroke plays with its middle at each height, and the line
// its place between left and right follows on the way down. Both are read
// from `paint-depth.ts`, the numbers the engine plays.

/** Width of the ruler: two cells of the grid. */
export const DEPTH_RULER_PX = 40
/** Where the middle of the stereo field is drawn across the ruler, and how far a hard pan reaches from it. */
const PAN_CENTRE_PX = 29
const PAN_REACH_PX = 10
/** The level is marked every this many rows: a quarter of the depth, 3 dB with all of it. */
const MARK_ROWS = DEPTH_ROWS / 4
/** How finely the pan line is drawn. */
const WEAVE_STEP_PX = 2

export interface DepthMark {
  /** Where the mark sits, in px from the top of the field. */
  y: number
  /** The level there, as the ruler writes it: "-3". */
  label: string
}

/** A level in dB as the ruler writes it: whole where it is whole, else one decimal. */
function levelLabel(db: number): string {
  const tenths = Math.round(db * 10) / 10
  return tenths === 0 ? '0' : String(tenths)
}

/**
 * The level marks down a field `heightPx` tall with rows `rowPx` tall: one
 * where a stroke on the top row has its middle, then every few rows down to
 * the back. A flat field has the one at the top, since every row plays the
 * same.
 */
export function depthMarks(heightPx: number, amount: number, rowPx: number = ROW_PX): DepthMark[] {
  const marks: DepthMark[] = []
  for (let down = 0; down <= DEPTH_ROWS; down += MARK_ROWS) {
    const y = (down + 1) * rowPx
    if (y > heightPx) break
    marks.push({ y, label: levelLabel(placeAt(down + 1, amount).levelDb) })
    if (amount <= 0) break
  }
  return marks
}

/** Where on the ruler a pan sits, in px from its left edge. */
export function panX(pan: number): number {
  return PAN_CENTRE_PX + pan * PAN_REACH_PX
}

/** The line a stroke's pan follows down a field `heightPx` tall, as SVG path data. */
export function depthWeavePath(heightPx: number, amount: number, rowPx: number = ROW_PX): string {
  const points: string[] = []
  for (let y = 0; y < heightPx + WEAVE_STEP_PX; y += WEAVE_STEP_PX) {
    const at = Math.min(y, heightPx)
    const x = panX(placeAt(at / rowPx, amount).pan)
    points.push(`${points.length === 0 ? 'M' : 'L'}${x.toFixed(1)} ${at}`)
  }
  return points.join(' ')
}

/** A stroke's place in the depth as the info view says it: "-3 dB, 40% to the right". */
export function placeReadout(place: StrokePlace): string {
  const side =
    place.pan === 0
      ? 'in the middle'
      : `${Math.round(Math.abs(place.pan) * 100)}% to the ${place.pan < 0 ? 'left' : 'right'}`
  return `${levelLabel(place.levelDb)} dB, ${side}`
}

/** What the info view says about the ruler: what it draws, and where the selected stroke stands on it. */
export function depthRulerInfo(amount: number, marked: StrokePlace | null): string {
  return infoText(
    amount > 0
      ? "What a stroke's height on the field does to its sound: lower down it plays quieter, duller, off to a side and further into the room. The numbers are the dB at that height, the line its place between left and right."
      : 'Depth is at 0, so a stroke sounds the same on every row. Turned up in the toolbar, it makes lower strokes play quieter, duller, off to a side and further into the room.',
    marked && `The dot is the selected stroke: ${placeReadout(marked)}.`,
  )
}

interface DepthRulerProps {
  /** How much the depth does, 0..1. */
  amount: number
  /** Height of the field, in px, and of one of its rows. */
  heightPx: number
  rowPx?: number
  /** The stroke whose place is pointed out: the selected one. */
  marked: StrokeRows | null
  /** What sits under the ruler's own heading, beside the lane under the seconds: the markers' Set cell. */
  corner?: ReactNode
}

export default function DepthRuler({
  amount,
  heightPx,
  rowPx = ROW_PX,
  marked,
  corner,
}: DepthRulerProps) {
  const markedRow = marked ? strokeCentreRow(marked) : null
  const markedPlace = markedRow === null ? null : placeAt(markedRow, amount)
  return (
    <div
      className="flex shrink-0 flex-col border-r border-al-border bg-al-panel"
      style={{ width: DEPTH_RULER_PX }}
      title="Depth: a stroke lower on the field plays quieter, duller, off to a side and further into the room. The numbers are dB, the line is left to right."
      data-testid="depth-ruler"
      data-depth={amount}
      {...infoProps('Depth ruler', depthRulerInfo(amount, markedPlace))}
    >
      <div
        className="h-5 shrink-0 border-b border-al-border pl-1 font-mono text-[9px] leading-5 text-al-dim"
        aria-hidden="true"
        {...infoProps(
          'Depth',
          `Heads the ruler down the left of the field: what a stroke's height does to its sound. Depth is at ${Math.round(amount * 100)} percent, set with Depth in the toolbar.`,
        )}
      >
        Depth
      </div>
      {corner}
      <div className="relative min-h-0 flex-1 overflow-hidden" aria-hidden="true">
        {depthMarks(heightPx, amount, rowPx).map((mark) => (
          <span
            key={mark.y}
            className="absolute left-0 w-4 border-t border-al-rule pl-1 font-mono text-[9px] leading-[11px] text-al-dim tabular-nums"
            style={{ top: mark.y }}
            data-testid="depth-mark"
            {...infoProps(
              'Depth level',
              `A stroke with its middle at this height plays at ${mark.label} dB against one at the top of the field.`,
            )}
          >
            {mark.label}
          </span>
        ))}
        {heightPx > 0 && (
          <svg
            className="absolute inset-0"
            width={DEPTH_RULER_PX}
            height={heightPx}
            viewBox={`0 0 ${DEPTH_RULER_PX} ${heightPx}`}
          >
            <line
              x1={PAN_CENTRE_PX}
              x2={PAN_CENTRE_PX}
              y1={0}
              y2={heightPx}
              className="stroke-al-line"
              strokeWidth={1}
            />
            <path
              d={depthWeavePath(heightPx, amount, rowPx)}
              fill="none"
              className="stroke-al-muted"
              strokeWidth={1}
              data-testid="depth-weave"
            />
            {markedRow !== null && markedPlace && (
              <circle
                cx={panX(markedPlace.pan)}
                cy={Math.min(heightPx, markedRow * rowPx)}
                r={2.5}
                className="fill-al-text"
                data-testid="depth-marker"
                data-pan={markedPlace.pan}
                data-level={markedPlace.levelDb}
                {...infoProps(
                  'Selected stroke',
                  `Where the selected stroke stands in the depth: ${placeReadout(markedPlace)}. Moving the stroke up or down the field moves it here.`,
                )}
              />
            )}
          </svg>
        )}
      </div>
    </div>
  )
}
