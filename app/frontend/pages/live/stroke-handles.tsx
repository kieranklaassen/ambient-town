import type { CSSProperties, ReactNode } from 'react'

import { automationPositions } from '@kieranklaassen/live-mix/react'

import { fadeReadout } from './paint-tools'
import { strokeSize } from './timeline-clip'
import { automationValueAt, type ClipFades } from './timeline-clips'
import { ROW_PX, type SampleRegion } from './timeline-model'
import { clipHandles, clipShape, type ClipDragTarget } from './use-clip-drag'

// The kit's stroke takes no children and clips what it draws, so what the
// app adds to one is laid over it: a box of the stroke's size on the field,
// which never takes a pointer event. Presses go to the stroke underneath and
// are tested against the same geometry these are drawn from.

/** Side of a fade handle's knob, in px. */
export const FADE_KNOB_PX = 7
/** Where the two ticks of a trim grip stand, in px from the stroke's end: where the kit draws its own. */
export const TRIM_GRIP_TICKS_PX = [5, 8] as const
/** Half the height of a trim grip's ticks. */
const TRIM_GRIP_REACH_PX = 5
/** A stroke narrower than this has no room for grips beside its fade handles. */
export const TRIM_GRIP_MIN_WIDTH_PX = 30
/** Side of a ghost automation point, as the kit draws a real one. */
const NODE_PX = 5

interface OverlayProps {
  clip: SampleRegion
  pxPerSec: number
  children: ReactNode
  testId: string
}

function StrokeOverlay({ clip, pxPerSec, children, testId }: OverlayProps) {
  const { width, height } = strokeSize(clip, pxPerSec)
  return (
    <div
      aria-hidden="true"
      className="pointer-events-none absolute z-[3]"
      style={{ left: clip.startSec * pxPerSec, top: clip.row * ROW_PX, width, height }}
      data-testid={testId}
      data-for={clip.id}
    >
      {children}
    </div>
  )
}

interface StrokeHandlesProps {
  clip: SampleRegion
  /** The fades the stroke draws, crossfades included: where its handles are grabbed. */
  fades: ClipFades
  pxPerSec: number
  /** The part under the pointer, or the one being dragged. */
  hot: ClipDragTarget | null
  /** The part a drag in flight has hold of. */
  dragging: ClipDragTarget | null
}

/**
 * What the select tool can take hold of on a stroke: a knob on the top edge
 * for each fade, a grip at each end for the trims, and while a fade is
 * dragged, how long it is.
 */
export default function StrokeHandles({ clip, fades, pxPerSec, hot, dragging }: StrokeHandlesProps) {
  const { width, height } = strokeSize(clip, pxPerSec)
  const shape = clipShape(clip, fades, width, height, 1 / pxPerSec)
  // Until its sound has decoded a stroke can only be moved.
  if (!shape.trimmable) return null
  const { fadeInX, fadeOutX } = clipHandles(shape)
  const grips = width >= TRIM_GRIP_MIN_WIDTH_PX

  const knob = (x: number, part: ClipDragTarget, testId: string) => (
    <span
      className={`absolute top-0 border border-al-text ${hot === part ? 'bg-al-text' : 'bg-al-panel'}`}
      style={{ left: Math.round(x - FADE_KNOB_PX / 2), width: FADE_KNOB_PX, height: FADE_KNOB_PX }}
      data-testid={testId}
    />
  )
  const grip = (part: ClipDragTarget, fromEnd: boolean) =>
    TRIM_GRIP_TICKS_PX.map((x) => (
      <span
        key={`${part}-${x}`}
        className={`absolute w-px outline ${
          hot === part ? 'bg-al-panel outline-al-text' : 'bg-al-text outline-al-panel'
        }`}
        style={{
          [fromEnd ? 'right' : 'left']: x,
          top: height / 2 - TRIM_GRIP_REACH_PX,
          height: TRIM_GRIP_REACH_PX * 2,
        }}
        data-testid={`trim-grip-${fromEnd ? 'end' : 'start'}`}
      />
    ))
  const readout = (sec: number, style: CSSProperties) => (
    <span
      className="absolute top-0 border border-al-text bg-al-panel px-1 font-mono text-[9px] leading-[11px] whitespace-nowrap text-al-text"
      style={style}
      data-testid="fade-readout"
    >
      {fadeReadout(sec)}
    </span>
  )

  return (
    <StrokeOverlay clip={clip} pxPerSec={pxPerSec} testId="stroke-handles">
      {grips && grip('trim-start', false)}
      {grips && grip('trim-end', true)}
      {knob(fadeInX, 'fade-in', 'fade-handle-in')}
      {knob(fadeOutX, 'fade-out', 'fade-handle-out')}
      {dragging === 'fade-in' && readout(clip.fadeInSec, { left: Math.round(fadeInX) + FADE_KNOB_PX })}
      {dragging === 'fade-out' &&
        readout(clip.fadeOutSec, { right: Math.round(width - fadeOutX) + FADE_KNOB_PX })}
    </StrokeOverlay>
  )
}

interface AutomationGuideProps {
  clip: SampleRegion
  pxPerSec: number
  /** Where a click would put a new point, in px inside the stroke. */
  ghost: readonly [number, number] | null
  /** Index of the point under the pointer or being dragged, or −1. */
  hotNode: number
}

/**
 * What the automate tool shows on a stroke: a dashed line at the level it
 * plays at while it has no points, a ghost of the point a click would add,
 * and a ring on the point the pointer has hold of.
 */
export function AutomationGuide({ clip, pxPerSec, ghost, hotNode }: AutomationGuideProps) {
  const { width, height } = strokeSize(clip, pxPerSec)
  const colour: CSSProperties = { stroke: 'var(--lm-automation)' }
  const flat = clip.automation.length === 0
  // The level line as the kit would draw it through a point: 5 px in from the top at full level.
  const restY = Math.round(5 + (1 - automationValueAt(clip.automation, 0)) * (height - 10)) + 0.5
  const hot = hotNode >= 0 ? automationPositions(clip.automation, width, height)[hotNode] : undefined

  return (
    <StrokeOverlay clip={clip} pxPerSec={pxPerSec} testId="automation-guide">
      {flat && (
        // Clipped to the stroke's own shape, so the line ends where the rounded ends do.
        <div className="absolute inset-0 overflow-hidden" style={{ borderRadius: height / 2 }}>
          <svg width={width} height={height} className="block">
            <path
              d={`M0 ${restY}H${width}`}
              fill="none"
              strokeWidth="1"
              strokeDasharray="3 3"
              opacity="0.7"
              style={colour}
              data-testid="automation-rest-line"
            />
          </svg>
        </div>
      )}
      <svg width={width} height={height} className="absolute inset-0 block overflow-visible">
        {ghost && (
          <rect
            x={ghost[0] - NODE_PX / 2}
            y={ghost[1] - NODE_PX / 2}
            width={NODE_PX}
            height={NODE_PX}
            className="fill-al-panel"
            strokeWidth="1"
            strokeDasharray="2 1"
            style={colour}
            data-testid="automation-ghost"
          />
        )}
        {hot && (
          <rect
            x={hot[0] - NODE_PX / 2 - 2}
            y={hot[1] - NODE_PX / 2 - 2}
            width={NODE_PX + 4}
            height={NODE_PX + 4}
            className="stroke-al-panel"
            strokeWidth="1"
            style={{ fill: 'var(--lm-automation)' }}
            data-testid="automation-hot-point"
          />
        )}
      </svg>
    </StrokeOverlay>
  )
}
