import {
  useEffect,
  useLayoutEffect,
  useMemo,
  useRef,
  useState,
  type CSSProperties,
  type DragEvent,
  type MouseEvent as ReactMouseEvent,
  type PointerEvent as ReactPointerEvent,
  type ReactNode,
} from 'react'

import type { SoundAnalysis, WaveformPeaks } from '@kieranklaassen/live-mix'
import { PaintField, Stroke, automationPositions } from '@kieranklaassen/live-mix/react'

import DepthRuler from './depth-ruler'
import {
  automationAt,
  automationNodeAt,
  dragAutomationPoint,
  paintRow,
  paintedSpan,
  strokeCursor,
  strokesUnderErase,
  type PaintTool,
  type StrokeHover,
} from './paint-tools'
import { readSampleDragData, type SampleDragPayload } from './sample-drag'
import StrokeHandles, { AutomationGuide } from './stroke-handles'
import TimelineClip from './timeline-clip'
import {
  addAutomationPoint,
  crossfadedEdges,
  moveAutomationPoint,
  removeAutomationPoint,
  setClipGain,
  setFadeIn,
  setFadeOut,
  type ClipFades,
} from './timeline-clips'
import {
  LOOP_LENGTH_SEC,
  ROW_PX,
  SNAP_SEC,
  createSampleRegion,
  snapSec,
  type AutomationPoint,
  type SampleRegion,
} from './timeline-model'
import { useClipDrag, type ClipDragTarget } from './use-clip-drag'
import type { RecordingStroke } from './use-live-recording'

export type { TransportState } from './transport'

/** The ruler labels every fourth second, where the field draws its stronger line. */
const RULER_STEP_SEC = 4
const RULER_MARKS = Array.from(
  { length: LOOP_LENGTH_SEC / RULER_STEP_SEC },
  (_, i) => i * RULER_STEP_SEC,
)
/** What a take says on itself while it is still being played. */
const RECORDING_TAGS = ['rec'] as const
/** A press that moves less than this is a click, not a drag. */
const CLICK_SLOP_PX = 3

/** What the field knows about a sample once it has been decoded. */
export interface SampleInfo {
  peaks: WaveformPeaks | null
  analysis: SoundAnalysis | null
  durationSec: number
}

/** The sample the paint tool lays down. */
export interface Brush {
  sampleId: number
  name: string
  url: string
  rows: number
}

type Gesture =
  | { kind: 'paint'; pointerId: number; id: string; anchorSec: number; originX: number; moved: boolean }
  | { kind: 'erase'; pointerId: number; fromSec: number; row: number; pressedId: string | null; originX: number }
  | {
      kind: 'automate'
      pointerId: number
      clipId: string
      index: number
      bounds: DOMRect
      /** The point as it stood when the press took hold of it, and what the pointer stood for then. */
      origin: AutomationPoint
      grab: AutomationPoint
      originX: number
      originY: number
      moved: boolean
    }

/** What the pointer is over: a stroke and the part of it a press would take hold of. */
interface Hover {
  clipId: string
  part: StrokeHover
  /** With the automate tool: the point under the pointer, or −1. */
  node: number
  /** With the automate tool: where a click would put a new point, in px inside the stroke. */
  ghost: readonly [number, number] | null
}

function sameHover(a: Hover | null, b: Hover | null): boolean {
  if (a === null || b === null) return a === b
  return (
    a.clipId === b.clipId &&
    a.part === b.part &&
    a.node === b.node &&
    a.ghost?.[0] === b.ghost?.[0] &&
    a.ghost?.[1] === b.ghost?.[1]
  )
}

/** The part of a stroke the select tool drags, when that is what the pointer is over. */
function dragPart(part: StrokeHover | null): ClipDragTarget | null {
  return part === 'point' || part === 'level' ? null : part
}

interface TimelineProps {
  regions: readonly SampleRegion[]
  /** Fades after overlap crossfades, keyed by clip id. */
  clipFades: ReadonlyMap<string, ClipFades>
  sampleInfo: ReadonlyMap<number, SampleInfo>
  /** Brush colour per sample id. */
  brushColours: ReadonlyMap<number, number>
  tool: PaintTool
  brush: Brush | null
  selectedId: string | null
  /** How much a stroke's height on the field does to its sound, 0..1. */
  depth: number
  playheadSec: number
  onSeek: (timeSec: number) => void
  onDropSample: (sample: SampleDragPayload, startSec: number, row: number) => void
  onClipAdd: (clip: SampleRegion) => void
  onClipChange: (clip: SampleRegion) => void
  onClipRemove: (clipId: string) => void
  onErase: (clipId: string, fromSec: number, toSec: number) => void
  /** Everything changed between these two is one edit: a painted stroke, a drag, an erase. */
  onGestureStart: () => void
  onGestureEnd: () => void
  onSelect: (clipId: string | null) => void
  /** The part of a stroke under the pointer changed; null when it is over none. */
  onHoverChange?: (hover: StrokeHover | null) => void
  /** Painting is playing: the brush sounds while it is held down. */
  onPaintStart: (sampleId: number) => void
  onPaintEnd: () => void
  /** Takes being recorded: drawn where they are played, growing with the playhead. */
  recording?: readonly RecordingStroke[]
  /** The tool row above the ruler. */
  toolbar?: ReactNode
  /** Told how many rows the field shows once it is laid out, and when that changes. */
  onFieldRows?: (rows: number) => void
  className?: string
  style?: CSSProperties
}

const NO_RECORDING: readonly RecordingStroke[] = []

export default function Timeline({
  regions,
  clipFades,
  sampleInfo,
  brushColours,
  tool,
  brush,
  selectedId,
  depth,
  playheadSec,
  onSeek,
  onDropSample,
  onClipAdd,
  onClipChange,
  onClipRemove,
  onErase,
  onGestureStart,
  onGestureEnd,
  onSelect,
  onHoverChange,
  onPaintStart,
  onPaintEnd,
  recording = NO_RECORDING,
  toolbar,
  onFieldRows,
  className = '',
  style,
}: TimelineProps) {
  const laneRef = useRef<HTMLDivElement>(null)
  const gestureRef = useRef<Gesture | null>(null)
  const regionsRef = useRef(regions)
  regionsRef.current = regions
  const [size, setSize] = useState({ width: 0, height: 0 })
  const [eraseSpan, setEraseSpan] = useState<{ fromSec: number; toSec: number; row: number } | null>(
    null,
  )
  const clipDrag = useClipDrag({ laneRef, onClipChange, onGestureStart, onGestureEnd })
  const [hover, setHover] = useState<Hover | null>(null)
  const hoverRef = useRef<Hover | null>(null)

  function showHover(next: Hover | null) {
    if (sameHover(hoverRef.current, next)) return
    const part = next?.part ?? null
    if ((hoverRef.current?.part ?? null) !== part) onHoverChange?.(part)
    hoverRef.current = next
    setHover(next)
  }

  // Another tool reads the same place on a stroke differently; the next move says how.
  useEffect(() => {
    if (hoverRef.current === null) return
    hoverRef.current = null
    setHover(null)
    onHoverChange?.(null)
    // Only a change of tool clears it; the callback is whatever it is by then.
  }, [tool])

  // A stroke deleted or cleared under a still pointer takes its hover with it.
  useEffect(() => {
    const hovered = hoverRef.current
    if (hovered === null || regions.some((region) => region.id === hovered.clipId)) return
    hoverRef.current = null
    setHover(null)
    onHoverChange?.(null)
    // Only the strokes changing can orphan a hover.
  }, [regions])

  useLayoutEffect(() => {
    const lane = laneRef.current
    if (!lane) return
    const measure = () => setSize({ width: lane.clientWidth, height: lane.clientHeight })
    measure()
    if (typeof ResizeObserver === 'undefined') return
    const observer = new ResizeObserver(measure)
    observer.observe(lane)
    return () => observer.disconnect()
  }, [])

  const pxPerSec = size.width > 0 ? size.width / LOOP_LENGTH_SEC : 0
  const fieldRows = Math.max(1, Math.floor(size.height / ROW_PX))
  const laidOut = size.height > 0
  useEffect(() => {
    if (laidOut) onFieldRows?.(fieldRows)
  }, [laidOut, fieldRows, onFieldRows])
  const playheadPx = playheadSec * pxPerSec

  const crossfaded = useMemo(() => crossfadedEdges(regions, clipFades), [regions, clipFades])

  /** Where a pointer is on the field: its second, its y and the row under it. */
  function locate(event: { clientX: number; clientY: number }) {
    const bounds = laneRef.current?.getBoundingClientRect()
    if (!bounds || bounds.width <= 0) return null
    const x = Math.min(bounds.width, Math.max(0, event.clientX - bounds.left))
    const y = Math.min(bounds.height, Math.max(0, event.clientY - bounds.top))
    return {
      sec: (x / bounds.width) * LOOP_LENGTH_SEC,
      y,
      row: Math.min(fieldRows - 1, Math.floor(y / ROW_PX)),
    }
  }

  function strokeUnder(target: EventTarget | null): { id: string; element: HTMLElement } | null {
    const element = (target as HTMLElement | null)?.closest<HTMLElement>('[data-region]')
    const id = element?.dataset.region
    return element && id ? { id, element } : null
  }

  function capture(event: ReactPointerEvent<HTMLElement>) {
    try {
      event.currentTarget.setPointerCapture(event.pointerId)
    } catch {
      // No capture for this pointer; the gesture still follows moves over the field.
    }
  }

  function handleDrop(event: DragEvent<HTMLDivElement>) {
    event.preventDefault()
    const payload = readSampleDragData(event.dataTransfer)
    const at = locate(event)
    if (!payload || !at) return
    onDropSample(payload, snapSec(at.sec), paintRow(at.y, brush?.rows ?? 2, fieldRows))
  }

  function handleFieldPointerDown(event: ReactPointerEvent<HTMLDivElement>) {
    if (event.button !== 0) return
    const at = locate(event)
    if (!at) return
    const pressed = strokeUnder(event.target)

    if (tool === 'erase') {
      capture(event)
      event.preventDefault()
      gestureRef.current = {
        kind: 'erase',
        pointerId: event.pointerId,
        fromSec: at.sec,
        row: at.row,
        pressedId: pressed?.id ?? null,
        originX: event.clientX,
      }
      setEraseSpan({ fromSec: at.sec, toSec: at.sec, row: at.row })
      return
    }

    if (tool === 'automate') {
      if (!pressed) return
      const clip = regionsRef.current.find((region) => region.id === pressed.id)
      if (!clip) return
      const bounds = pressed.element.getBoundingClientRect()
      const x = event.clientX - bounds.left
      const y = event.clientY - bounds.top
      onSelect(clip.id)
      const existing = automationNodeAt(clip, x, y, bounds.width, bounds.height)
      if (existing >= 0 && event.altKey) {
        onClipChange(removeAutomationPoint(clip, existing))
        return
      }
      // A node added and then dragged into place is one edit.
      onGestureStart()
      const grab = automationAt(x, y, bounds.width, bounds.height)
      let index = existing
      let origin = clip.automation[existing]
      if (index < 0) {
        const added = addAutomationPoint(clip, grab[0], grab[1])
        onClipChange(added.clip)
        index = added.index
        origin = added.clip.automation[index]
      }
      capture(event)
      event.preventDefault()
      gestureRef.current = {
        kind: 'automate',
        pointerId: event.pointerId,
        clipId: clip.id,
        index,
        bounds,
        origin,
        grab,
        originX: event.clientX,
        originY: event.clientY,
        moved: false,
      }
      showHover({ clipId: clip.id, part: 'point', node: index, ghost: null })
      return
    }

    // The select tool edits a stroke that is pressed; the stroke's own handler
    // has already started that drag. The brush paints over whatever is there.
    if (pressed && tool === 'select') return

    if (tool === 'paint' && brush) {
      capture(event)
      event.preventDefault()
      const stepSec = event.altKey ? 0 : SNAP_SEC
      const span = paintedSpan(at.sec, at.sec, stepSec)
      const info = sampleInfo.get(brush.sampleId)
      const region = createSampleRegion({
        sampleId: brush.sampleId,
        name: brush.name,
        url: brush.url,
        startSec: span.startSec,
        durationSec: span.durationSec,
        sourceDurationSec: info?.durationSec,
        row: paintRow(at.y, brush.rows, fieldRows),
        rows: brush.rows,
        fixedLength: true,
      })
      gestureRef.current = {
        kind: 'paint',
        pointerId: event.pointerId,
        id: region.id,
        anchorSec: at.sec,
        originX: event.clientX,
        moved: false,
      }
      onGestureStart()
      onClipAdd(region)
      onSelect(region.id)
      onPaintStart(brush.sampleId)
      return
    }

    // Open field with the select tool: let go of the selection and move the playhead.
    onSelect(null)
    onSeek(at.sec)
  }

  function handleFieldPointerMove(event: ReactPointerEvent<HTMLDivElement>) {
    const gesture = gestureRef.current
    // Off every stroke with nothing held: there is no part of one to point at.
    if (!gesture && !clipDrag.isDragging() && !strokeUnder(event.target)) showHover(null)
    if (!gesture || gesture.pointerId !== event.pointerId) return
    const at = locate(event)
    if (!at) return

    if (gesture.kind === 'paint') {
      if (Math.abs(event.clientX - gesture.originX) > CLICK_SLOP_PX) gesture.moved = true
      if (!gesture.moved) return
      const clip = regionsRef.current.find((region) => region.id === gesture.id)
      if (!clip) return
      const span = paintedSpan(gesture.anchorSec, at.sec, event.altKey ? 0 : SNAP_SEC)
      if (span.startSec === clip.startSec && span.durationSec === clip.durationSec) return
      onClipChange({ ...clip, ...span })
      return
    }

    if (gesture.kind === 'erase') {
      setEraseSpan({ fromSec: gesture.fromSec, toSec: at.sec, row: gesture.row })
      return
    }

    // A press that has not moved leaves the point where it is: its node is
    // drawn pulled in from a rounded end, so the pointer is rarely right on it.
    if (!gesture.moved) {
      if (event.clientX === gesture.originX && event.clientY === gesture.originY) return
      gesture.moved = true
    }
    const clip = regionsRef.current.find((region) => region.id === gesture.clipId)
    if (!clip) return
    const pointer = automationAt(
      event.clientX - gesture.bounds.left,
      event.clientY - gesture.bounds.top,
      gesture.bounds.width,
      gesture.bounds.height,
    )
    const [t, value] = dragAutomationPoint(gesture.origin, gesture.grab, pointer)
    onClipChange(moveAutomationPoint(clip, gesture.index, t, value))
  }

  function handleFieldPointerUp(event: ReactPointerEvent<HTMLDivElement>) {
    const gesture = gestureRef.current
    if (!gesture || gesture.pointerId !== event.pointerId) return
    gestureRef.current = null
    if (event.currentTarget.hasPointerCapture(event.pointerId)) {
      event.currentTarget.releasePointerCapture(event.pointerId)
    }

    if (gesture.kind === 'paint') {
      onPaintEnd()
      // A click lays the whole sound down from that point, as far as the loop has room.
      const clip = gesture.moved
        ? undefined
        : regionsRef.current.find((region) => region.id === gesture.id)
      if (clip) {
        const room = LOOP_LENGTH_SEC - clip.startSec
        if (clip.sourceDurationSec == null) {
          onClipChange({ ...clip, fixedLength: false })
        } else {
          onClipChange({ ...clip, durationSec: Math.min(clip.sourceDurationSec, room) })
        }
      }
      onGestureEnd()
      return
    }

    if (gesture.kind === 'automate') {
      onGestureEnd()
      return
    }

    if (gesture.kind === 'erase') {
      setEraseSpan(null)
      const at = locate(event)
      const dragged = Math.abs(event.clientX - gesture.originX) > CLICK_SLOP_PX
      if (!dragged || !at) {
        // A click takes the whole stroke away.
        if (gesture.pressedId) onClipRemove(gesture.pressedId)
        return
      }
      const step = event.altKey ? 0 : SNAP_SEC
      const from = snapSec(Math.min(gesture.fromSec, at.sec), step)
      const to = snapSec(Math.max(gesture.fromSec, at.sec), step)
      // One drag of the eraser is one edit, however many strokes it crosses.
      onGestureStart()
      for (const region of strokesUnderErase(regionsRef.current, gesture.row, from, to)) {
        onErase(region.id, from, to)
      }
      onGestureEnd()
    }
  }

  function handleStrokePointerDown(
    event: ReactPointerEvent<HTMLElement>,
    clip: SampleRegion,
    fades: ClipFades,
  ) {
    // Paint, erase and automate work on the stroke through the field's handler.
    if (event.button !== 0 || tool !== 'select') return
    onSelect(clip.id)
    clipDrag.onPointerDown(event, clip, fades)
  }

  /** Follows the pointer over a stroke: which part of it a press would take hold of. */
  function handleStrokePointerMove(
    event: ReactPointerEvent<HTMLElement>,
    clip: SampleRegion,
    fades: ClipFades,
  ) {
    clipDrag.onPointerMove(event)
    if (clipDrag.isDragging() || gestureRef.current) return
    if (tool === 'select') {
      const part = clipDrag.targetAt(event, clip, fades)
      showHover(part ? { clipId: clip.id, part, node: -1, ghost: null } : null)
      return
    }
    if (tool !== 'automate') return
    const bounds = event.currentTarget.getBoundingClientRect()
    const x = event.clientX - bounds.left
    const y = event.clientY - bounds.top
    const node = automationNodeAt(clip, x, y, bounds.width, bounds.height)
    if (node >= 0) {
      showHover({ clipId: clip.id, part: 'point', node, ghost: null })
      return
    }
    // The ghost stands where the kit would draw the point a click here adds.
    const [ghost] = automationPositions(
      [automationAt(x, y, bounds.width, bounds.height)],
      bounds.width,
      bounds.height,
    )
    showHover({ clipId: clip.id, part: 'level', node: -1, ghost })
  }

  /** A double-click on a fade handle takes the fade away; one on the level grip puts the level back at 0 dB. */
  function handleStrokeDoubleClick(
    event: ReactMouseEvent<HTMLElement>,
    clip: SampleRegion,
    fades: ClipFades,
  ) {
    if (tool !== 'select') return
    const part = clipDrag.targetAt(event, clip, fades)
    if (part === 'fade-in') onClipChange(setFadeIn(clip, 0))
    if (part === 'fade-out') onClipChange(setFadeOut(clip, 0))
    if (part === 'gain') onClipChange(setClipGain(clip, 0))
  }

  const hoverPart = (clipId: string) => (hover?.clipId === clipId ? hover.part : null)
  const fieldCursor = tool === 'paint' && brush ? 'crosshair' : tool === 'erase' ? 'cell' : 'default'

  return (
    <section
      className={`workstation-region flex flex-col border-l border-al-border bg-al-chrome ${className}`}
      style={style}
      data-testid="paint-timeline"
      aria-label="Paint field"
    >
      {toolbar}
      <div className="flex min-h-0 flex-1">
        <DepthRuler
          amount={depth}
          heightPx={size.height}
          marked={regions.find((region) => region.id === selectedId) ?? null}
        />
        <div className="flex min-w-0 flex-1 flex-col">
          <div
            className="relative h-5 shrink-0 cursor-pointer border-b border-al-border bg-al-panel"
            onClick={(event) => {
              const bounds = event.currentTarget.getBoundingClientRect()
              if (bounds.width <= 0) return
              onSeek(((event.clientX - bounds.left) / bounds.width) * LOOP_LENGTH_SEC)
            }}
            data-testid="timeline-ruler"
            aria-hidden="true"
          >
            {RULER_MARKS.map((sec) => (
              <span
                key={sec}
                className="absolute inset-y-0 border-l border-al-rule pl-1 font-mono text-[9px] leading-5 text-al-dim tabular-nums"
                style={{ left: `${(sec / LOOP_LENGTH_SEC) * 100}%` }}
              >
                {sec}
              </span>
            ))}
            <div
              className="pointer-events-none absolute bottom-0 size-0 -translate-x-1/2 border-x-4 border-t-[6px] border-x-transparent border-t-al-playhead"
              style={{ left: playheadPx }}
            />
          </div>
          <PaintField
            ref={laneRef}
            columnPx={pxPerSec > 0 ? pxPerSec : undefined}
            rowPx={ROW_PX}
            majorColumns={RULER_STEP_SEC}
            majorRows={2}
            className="min-h-0 flex-1 touch-none select-none"
            style={{ cursor: fieldCursor }}
            onDragOver={(event) => {
              event.preventDefault()
              event.dataTransfer.dropEffect = 'copy'
            }}
            onDrop={handleDrop}
            onPointerDown={handleFieldPointerDown}
            onPointerMove={handleFieldPointerMove}
            onPointerUp={handleFieldPointerUp}
            onPointerCancel={handleFieldPointerUp}
            onPointerLeave={() => {
              if (!gestureRef.current && !clipDrag.isDragging()) showHover(null)
            }}
            data-testid="timeline-surface"
          >
            {regions.length === 0 && recording.length === 0 && (
              <p
                className="pointer-events-none absolute inset-0 flex items-center justify-center text-[11px] text-al-dim"
                data-testid="timeline-empty"
              >
                <span className="bg-al-sunken px-2">
                  {brush
                    ? 'Drag across the field to paint the brush onto the loop'
                    : 'Pick a sample as your brush, or drag one here'}
                </span>
              </p>
            )}
            {pxPerSec > 0 &&
              regions.map((region) => (
                <TimelineClip
                  key={region.id}
                  clip={region}
                  fades={clipFades.get(region.id) ?? region}
                  crossfade={crossfaded.fadeIn.has(region.id) || crossfaded.fadeOut.has(region.id)}
                  peaks={sampleInfo.get(region.sampleId)?.peaks ?? null}
                  analysis={sampleInfo.get(region.sampleId)?.analysis ?? null}
                  brush={brushColours.get(region.sampleId) ?? 1}
                  pxPerSec={pxPerSec}
                  selected={region.id === selectedId}
                  cursor={strokeCursor(
                    tool,
                    hoverPart(region.id),
                    region.id === selectedId ? clipDrag.dragTarget : null,
                  )}
                  onPointerDown={handleStrokePointerDown}
                  onPointerMove={handleStrokePointerMove}
                  onPointerUp={clipDrag.onPointerUp}
                  onDoubleClick={handleStrokeDoubleClick}
                />
              ))}
            {pxPerSec > 0 &&
              tool === 'select' &&
              regions
                .filter((region) => region.id === selectedId || region.id === hover?.clipId)
                .map((region) => {
                  // A press selects the stroke it lands on, so a drag in flight is the selection's.
                  const dragging = region.id === selectedId ? clipDrag.dragTarget : null
                  return (
                    <StrokeHandles
                      key={region.id}
                      clip={region}
                      fades={clipFades.get(region.id) ?? region}
                      pxPerSec={pxPerSec}
                      hot={dragging ?? dragPart(hoverPart(region.id))}
                      dragging={dragging}
                    />
                  )
                })}
            {pxPerSec > 0 &&
              tool === 'automate' &&
              regions
                .filter((region) => region.automation.length === 0 || region.id === hover?.clipId)
                .map((region) => (
                  <AutomationGuide
                    key={region.id}
                    clip={region}
                    pxPerSec={pxPerSec}
                    ghost={hover?.clipId === region.id ? hover.ghost : null}
                    hotNode={hover?.clipId === region.id ? hover.node : -1}
                  />
                ))}
            {pxPerSec > 0 &&
              recording.map((take) => (
                <Stroke
                  key={`${take.pass}-${take.sampleId}`}
                  aria-hidden="true"
                  className="al-recording-stroke"
                  style={{ left: take.startSec * pxPerSec, top: take.row * ROW_PX }}
                  // Never thinner than a hairline, so the first moment of a take shows.
                  width={Math.max(take.durationSec * pxPerSec, 2)}
                  height={take.rows * ROW_PX}
                  brush={take.colour}
                  name={take.durationSec * pxPerSec >= 72 ? take.name : undefined}
                  peaks={take.peaks}
                  tags={take.landing ? undefined : RECORDING_TAGS}
                  data-testid="recording-stroke"
                  data-landing={take.landing}
                  data-pass={take.pass}
                />
              ))}
            {eraseSpan && (
              <div
                aria-hidden="true"
                className="pointer-events-none absolute z-10 border-x border-al-danger bg-al-danger/20"
                style={{
                  left: Math.min(eraseSpan.fromSec, eraseSpan.toSec) * pxPerSec,
                  width: Math.abs(eraseSpan.toSec - eraseSpan.fromSec) * pxPerSec,
                  top: eraseSpan.row * ROW_PX,
                  height: ROW_PX,
                }}
                data-testid="erase-span"
              />
            )}
            <div
              aria-hidden="true"
              className="pointer-events-none absolute inset-y-0 z-10 w-px bg-al-playhead"
              style={{ left: playheadPx }}
              data-testid="playhead"
            />
          </PaintField>
        </div>
      </div>
    </section>
  )
}
