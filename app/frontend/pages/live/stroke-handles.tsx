import { useLayoutEffect, useRef, useState, type CSSProperties, type ReactNode, type Ref } from 'react'

import { automationPositions, infoProps, type InfoEntry } from '@kieranklaassen/live-mix/react'

import { dragCopyLabel, dragFreeLabel } from './keymap'
import { fadeReadout, levelReadout } from './paint-tools'
import { strokeSize } from './timeline-clip'
import { automationValueAt, type ClipFades } from './timeline-clips'
import { ROW_PX, STROKE_GAIN_MAX_DB, STROKE_GAIN_MIN_DB, type SampleRegion } from './timeline-model'
import { LEVEL_GRIP_HALF_PX, clipHandles, clipShape, type ClipDragTarget } from './use-clip-drag'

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
/** Height of the grip on the level line, as tall as a fade knob. */
export const LEVEL_GRIP_HEIGHT_PX = 7
/** Side of a ghost automation point, as the kit draws a real one. */
const NODE_PX = 5

/**
 * What the info view says about each part of a stroke the select tool takes
 * hold of. The overlay takes no pointer events, so the field puts the entry
 * of the part under the pointer on the stroke itself (`strokeInfo`).
 */
export const HANDLE_INFO: Record<ClipDragTarget, InfoEntry> = {
  move: {
    title: 'Stroke',
    text: `A click selects the stroke and a drag moves it, along the loop and through the depth. ${dragFreeLabel()} lets go of the snap; ${dragCopyLabel()} drags a copy and leaves the stroke where it is.`,
  },
  'trim-start': {
    title: 'Trim start',
    text: 'Drag to trim the start: the stroke begins later on the loop and further into its sound, and its end stays where it is. Pulled back out, it stops where its sound begins.\nAlt lets go of the snap.',
  },
  'trim-end': {
    title: 'Trim end',
    text: 'Drag to set where the stroke ends; its start stays where it is. Pulled out past the end of its sound, the stroke repeats it, as far as the end of the loop. A fill or a rise, which keeps time and ends, is not repeated: its end stops there.\nAlt lets go of the snap.',
  },
  'fade-in': {
    title: 'Fade in',
    text: 'Drag along the top edge to set how long the stroke takes to rise from silence to its level. A double-click takes the fade away.',
  },
  'fade-out': {
    title: 'Fade out',
    text: 'Drag along the top edge to set how long the stroke takes to fall to silence at its end. A double-click takes the fade away.',
  },
  gain: {
    title: 'Stroke level',
    text: `Drag up or down to set the stroke's own level, from ${STROKE_GAIN_MIN_DB} to +${STROKE_GAIN_MAX_DB} dB: the line across it. A double-click puts it back at 0 dB.\nThe mixer sets the level of the whole sound.`,
  },
}

/** What the info view says about a point of a stroke's level, with the automate tool. */
export const LEVEL_POINT_INFO: InfoEntry = {
  title: 'Level point',
  text: "Drag to move this point of the stroke's level: the top is its full level, the bottom silence. It cannot pass the points beside it.\nAlt-click removes it.",
}

/** The entry of a part, as the attributes its handle carries. */
function handleInfo(part: ClipDragTarget) {
  return infoProps(HANDLE_INFO[part].title, HANDLE_INFO[part].text)
}

interface OverlayProps {
  clip: SampleRegion
  pxPerSec: number
  /** How tall a row of the field is drawn. */
  rowPx: number
  children: ReactNode
  testId: string
  ref?: Ref<HTMLDivElement>
}

function StrokeOverlay({ clip, pxPerSec, rowPx, children, testId, ref }: OverlayProps) {
  const { width, height } = strokeSize(clip, pxPerSec, rowPx)
  return (
    <div
      ref={ref}
      aria-hidden="true"
      className="pointer-events-none absolute z-[3]"
      style={{ left: clip.startSec * pxPerSec, top: clip.row * rowPx, width, height }}
      data-testid={testId}
      data-for={clip.id}
    >
      {children}
    </div>
  )
}

/** A box inside a stroke, in px from its top left corner. */
interface Box {
  left: number
  right: number
  top: number
  bottom: number
}

/**
 * Where the stroke under an overlay has its name: null when it shows none,
 * undefined until the overlay has been laid out and looked. The kit draws its
 * own lines behind the name; a line laid over the stroke has to step round it
 * to look the same.
 */
function useNameBox(clipId: string) {
  const overlayRef = useRef<HTMLDivElement>(null)
  const [box, setBox] = useState<Box | null | undefined>(undefined)
  // After every render: the name moves with a fade and grows with its readouts.
  useLayoutEffect(() => {
    const overlay = overlayRef.current
    const name = [...(overlay?.parentElement?.querySelectorAll<HTMLElement>('[data-region]') ?? [])]
      .find((stroke) => stroke.dataset.region === clipId)
      ?.querySelector('.lm-stroke__tag')
    let next: Box | null = null
    if (overlay && name) {
      const origin = overlay.getBoundingClientRect()
      const bounds = name.getBoundingClientRect()
      next = {
        left: bounds.left - origin.left,
        right: bounds.right - origin.left,
        top: bounds.top - origin.top,
        bottom: bounds.bottom - origin.top,
      }
    }
    setBox((was) =>
      was !== undefined &&
      (was === null) === (next === null) &&
      was?.left === next?.left &&
      was?.right === next?.right &&
      was?.top === next?.top &&
      was?.bottom === next?.bottom
        ? was
        : next,
    )
  })
  return { overlayRef, nameBox: box }
}

interface StrokeHandlesProps {
  clip: SampleRegion
  /** The fades the stroke draws, crossfades included: where its handles are grabbed. */
  fades: ClipFades
  pxPerSec: number
  /** How tall a row of the field is drawn. */
  rowPx?: number
  /** The part under the pointer, or the one being dragged. */
  hot: ClipDragTarget | null
  /** The part a drag in flight has hold of. */
  dragging: ClipDragTarget | null
}

/**
 * What the select tool can take hold of on a stroke: a knob on the top edge
 * for each fade, a grip at each end for the trims, and a line across it at
 * its level with a grip on it. While a fade is dragged it says how long it
 * is, and the level says what it is under the pointer and in a drag.
 */
export default function StrokeHandles({
  clip,
  fades,
  pxPerSec,
  rowPx = ROW_PX,
  hot,
  dragging,
}: StrokeHandlesProps) {
  const { overlayRef, nameBox } = useNameBox(clip.id)
  // Where the level grip stood when a drag took it.
  const heldX = useRef<number | null>(null)
  const { width, height } = strokeSize(clip, pxPerSec, rowPx)
  const shape = clipShape(clip, fades, width, height, 1 / pxPerSec, nameBox?.right)
  // Until its sound has decoded a stroke can only be moved.
  if (!shape.trimmable) return null
  const { fadeInX, fadeOutX, level } = clipHandles(shape)
  // A grip that is being dragged stays, wherever the drag takes its line.
  const levelGrip = level !== null && (level.grip || dragging === 'gain')
  const levelHot = hot === 'gain'
  // On a whole px, so the line is one sharp px and the grip sits evenly on it.
  const levelY = level ? Math.round(level.y) : 0
  // The name grows and shrinks with the level it shows: a grip that is held stays where it was taken.
  if (dragging !== 'gain') heldX.current = null
  else if (level && nameBox !== undefined) heldX.current ??= level.x
  const levelX = Math.round(heldX.current ?? level?.x ?? 0)
  // The line passes behind the stroke's name, as the kit's own lines do.
  const behindName = nameBox != null && levelY >= nameBox.top && levelY < nameBox.bottom
  const levelSpans: (readonly [number, number])[] = behindName
    ? [
        [0, Math.max(0, nameBox.left)],
        [Math.min(width, nameBox.right), width],
      ]
    : [[0, width]]
  const grips = width >= TRIM_GRIP_MIN_WIDTH_PX

  const knob = (x: number, part: ClipDragTarget, testId: string) => (
    <span
      className={`absolute top-0 border border-al-text ${hot === part ? 'bg-al-text' : 'bg-al-panel'}`}
      style={{ left: Math.round(x - FADE_KNOB_PX / 2), width: FADE_KNOB_PX, height: FADE_KNOB_PX }}
      data-testid={testId}
      {...handleInfo(part)}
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
        {...handleInfo(part)}
      />
    ))
  const readout = (sec: number, style: CSSProperties) => (
    <span
      className="absolute top-0 border border-al-text bg-al-panel px-1 font-mono text-[9px] leading-[11px] whitespace-nowrap text-al-text"
      style={style}
      data-testid="fade-readout"
      {...infoProps('Fade length', 'How long the fade being dragged is, in seconds.')}
    >
      {fadeReadout(sec)}
    </span>
  )

  return (
    <StrokeOverlay
      clip={clip}
      pxPerSec={pxPerSec}
      rowPx={rowPx}
      testId="stroke-handles"
      ref={overlayRef}
    >
      {level && (
        // Clipped to the stroke's own shape, so the line ends where the rounded ends do.
        <div className="absolute inset-0 overflow-hidden" style={{ borderRadius: height / 2 }}>
          {levelSpans.map(([from, to]) => (
            <span
              key={from}
              className={`absolute h-px bg-al-text ${levelHot ? '' : 'opacity-60'}`}
              style={{ left: from, width: Math.max(0, to - from), top: levelY }}
              data-testid="level-line"
              {...infoProps(
                'Stroke level',
                "The stroke's own level: the higher the line, the louder it plays. It is set with the grip on the line, or with Level in the toolbar.",
              )}
            />
          ))}
        </div>
      )}
      {level && levelGrip && (
        <span
          className={`absolute flex items-center border border-al-text ${levelHot ? 'bg-al-text' : 'bg-al-panel'}`}
          style={{
            left: levelX - LEVEL_GRIP_HALF_PX,
            top: levelY - (LEVEL_GRIP_HEIGHT_PX - 1) / 2,
            width: LEVEL_GRIP_HALF_PX * 2,
            height: LEVEL_GRIP_HEIGHT_PX,
          }}
          data-testid="level-grip"
          {...handleInfo('gain')}
        >
          {/* The line runs on through the grip, so it reads as a fader's cap. */}
          <span className={`h-px w-full ${levelHot ? 'bg-al-panel' : 'bg-al-text'}`} />
        </span>
      )}
      {level && levelHot && (
        <span
          className="absolute border border-al-text bg-al-panel px-1 font-mono text-[9px] leading-[11px] whitespace-nowrap text-al-text"
          style={{
            left: levelX + LEVEL_GRIP_HALF_PX + 3,
            top: Math.max(0, levelY - 6),
          }}
          data-testid="level-readout"
          {...infoProps('Stroke level', "The stroke's own level in dB, read out while the pointer is on the grip.")}
        >
          {levelReadout(clip.gainDb)}
        </span>
      )}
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
  /** How tall a row of the field is drawn. */
  rowPx?: number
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
export function AutomationGuide({
  clip,
  pxPerSec,
  rowPx = ROW_PX,
  ghost,
  hotNode,
}: AutomationGuideProps) {
  const { width, height } = strokeSize(clip, pxPerSec, rowPx)
  const colour: CSSProperties = { stroke: 'var(--lm-automation)' }
  const flat = clip.automation.length === 0
  // The level line as the kit would draw it through a point: 5 px in from the top at full level.
  const restY = Math.round(5 + (1 - automationValueAt(clip.automation, 0)) * (height - 10)) + 0.5
  const hot = hotNode >= 0 ? automationPositions(clip.automation, width, height)[hotNode] : undefined

  return (
    <StrokeOverlay clip={clip} pxPerSec={pxPerSec} rowPx={rowPx} testId="automation-guide">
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
              {...infoProps(
                'Level line',
                'The level the stroke plays at while it has no level points: flat, at its full level.',
              )}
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
            {...infoProps('New level point', 'Where a click would add a level point to the stroke.')}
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
            {...infoProps(LEVEL_POINT_INFO.title, LEVEL_POINT_INFO.text)}
          />
        )}
      </svg>
    </StrokeOverlay>
  )
}
