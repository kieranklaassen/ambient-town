import { useCallback, useEffect, useMemo, useRef, useState, type ReactNode, type RefObject } from 'react'
import { createPortal } from 'react-dom'

import { slicePeaks, type SoundAnalysis, type WaveformPeaks } from '@kieranklaassen/live-mix'
import { Stroke } from '@kieranklaassen/live-mix/react'

import { dropPlace, droppedStroke, type DraggedSample, type DropPlace } from './sample-drag'
import { strokeSize } from './timeline-clip'
import { clipRepeats, passLengthSec } from './timeline-clips'
import type { SampleRegion } from './timeline-model'

// A sample on its way from the browser to the field, drawn as the stroke it
// will be. Off the field it hangs from the pointer; over the field it stands
// where it would land, on the grid. Either way it is the stroke the drop
// makes, at its length and in its colour, with its waveform as soon as the
// sound has been read.

/** What a carried stroke says on itself while its sound is still being read. */
const READING_TAGS = ['reading'] as const

interface DraggedStrokeProps {
  stroke: SampleRegion
  peaks: WaveformPeaks | null
  analysis: SoundAnalysis | null
  /** Brush colour of the sound, 1 … 6. */
  brush: number
  pxPerSec: number
  rowPx: number
  /** Hanging from the pointer, off the field: placed by the drag, not by its start and row. */
  floating?: boolean
  strokeRef?: (element: HTMLElement | null) => void
}

/** The stroke a dragged sample will be. It takes no pointer: the drag goes on through it. */
export function DraggedStroke({ stroke, peaks, analysis, brush, pxPerSec, rowPx, floating = false, strokeRef }: DraggedStrokeProps) {
  const { width, height } = strokeSize(stroke, pxPerSec, rowPx)
  const pass = passLengthSec(stroke)

  const passPeaks = useMemo(() => {
    if (!peaks || stroke.sourceDurationSec == null) return null
    const audible = Math.min(stroke.durationSec, pass ?? stroke.durationSec)
    const sliced = slicePeaks(peaks, stroke.offsetSec, audible, stroke.sourceDurationSec)
    return sliced.min.length === 0 ? null : sliced
  }, [peaks, stroke.offsetSec, stroke.durationSec, stroke.sourceDurationSec, pass])

  return (
    <Stroke
      ref={strokeRef}
      aria-hidden="true"
      className={`al-dragged-stroke ${floating ? 'al-dragged-stroke--floating' : ''}`}
      // In the style, as a painted stroke has it: the kit's own rule for a stroke outranks a class here.
      style={
        floating
          ? { position: 'fixed', left: 0, top: 0, visibility: 'hidden' }
          : { position: 'absolute', left: stroke.startSec * pxPerSec, top: stroke.row * rowPx }
      }
      width={width}
      height={height}
      brush={brush}
      name={width >= 72 ? stroke.name : undefined}
      kind={analysis?.kind}
      peaks={passPeaks}
      repeats={clipRepeats(stroke)}
      tags={passPeaks ? undefined : READING_TAGS}
      data-testid={floating ? 'dragged-stroke-floating' : 'dragged-stroke'}
      data-reading={passPeaks ? undefined : 'true'}
      data-start={stroke.startSec}
      data-row={stroke.row}
    />
  )
}

interface SampleDragGhost {
  /** Where the sample would land, while the pointer is over the field or just beside it. */
  place: DropPlace | null
  /** The stroke to draw: on the field at `place`, else hanging from the pointer. Null when nothing is dragged. */
  stroke: SampleRegion | null
  /** Goes on the hanging stroke: the drag moves it with the pointer. */
  floatRef: (element: HTMLElement | null) => void
  /** Where the hanging stroke is drawn, so it lies over every pane: the shell, which carries the theme. */
  host: HTMLElement | null
}

/**
 * Follows a sample being dragged: over the part of the field that shows, and
 * just beside it, the place it would land; anywhere else, the pointer, which
 * the hanging stroke is moved to without a render. Let go beside the field,
 * it is handed to `onDropBeside`: the field takes a drop on itself.
 */
export function useSampleDragGhost({
  dragged,
  decodedSec,
  laneRef,
  viewRef,
  rowPx,
  onDropBeside,
  onPointerDrop,
}: {
  dragged: DraggedSample | null
  /** The sample's length once it has been read; null until then. */
  decodedSec: number | null
  laneRef: RefObject<HTMLElement | null>
  viewRef: RefObject<HTMLElement | null>
  rowPx: number
  /** The sample was let go beside the field, near enough to land: at this place, the nearest on the field. */
  onDropBeside?: (event: DragEvent, place: DropPlace) => void
  /** A sample carried by a pointer was let go: on the field at this place, or off it (null). */
  onPointerDrop?: (place: DropPlace | null) => void
}): SampleDragGhost {
  const [place, setPlace] = useState<DropPlace | null>(null)
  const float = useRef<HTMLElement | null>(null)
  // Where the pointer was last seen during this drag; null before its first move and once it has left the window.
  const pointer = useRef<{ x: number; y: number } | null>(null)
  const rows = dragged?.rows ?? 0
  const rowPxRef = useRef(rowPx)
  rowPxRef.current = rowPx
  const onDropBesideRef = useRef(onDropBeside)
  onDropBesideRef.current = onDropBeside
  const onPointerDropRef = useRef(onPointerDrop)
  onPointerDropRef.current = onPointerDrop

  /** Hangs the stroke from the pointer: its start at the pointer, its rows around it, as it lands. */
  const hang = useCallback(() => {
    const element = float.current
    if (!element) return
    const at = pointer.current
    if (!at) {
      element.style.visibility = 'hidden'
      return
    }
    const lift = (Math.floor((rows - 1) / 2) + 0.5) * rowPxRef.current
    element.style.transform = `translate(${Math.round(at.x)}px, ${Math.round(at.y - lift)}px)`
    element.style.visibility = 'visible'
  }, [rows])

  const active = dragged !== null
  const byPointer = dragged?.byPointer === true
  const carrier = dragged?.pointerId

  // Carried by a pointer held down: it is followed by its own moves, and lands where it lifts.
  useEffect(() => {
    if (!active || !byPointer) return
    // Only on the field itself: the hand it came from lies right under the field's edge.
    const placeAt = (event: PointerEvent): DropPlace | null => {
      const lane = laneRef.current?.getBoundingClientRect()
      const view = viewRef.current?.getBoundingClientRect()
      if (!lane || !view) return null
      return dropPlace(event, lane, view, rows, rowPxRef.current, 0)
    }
    // A second finger, or a palm beside the pen, is not the one that carries it.
    const other = (event: PointerEvent) => carrier !== undefined && event.pointerId !== carrier
    const onMove = (event: PointerEvent) => {
      if (other(event)) return
      pointer.current = { x: event.clientX, y: event.clientY }
      const next = placeAt(event)
      setPlace((previous) =>
        previous?.startSec === next?.startSec && previous?.row === next?.row ? previous : next,
      )
      hang()
    }
    const onUp = (event: PointerEvent) => {
      if (!other(event)) onPointerDropRef.current?.(placeAt(event))
    }
    const onCancel = (event: PointerEvent) => {
      if (!other(event)) onPointerDropRef.current?.(null)
    }
    // Ahead of everything on the page: whoever started the carry hears of its end after the field has.
    window.addEventListener('pointermove', onMove, true)
    window.addEventListener('pointerup', onUp, true)
    window.addEventListener('pointercancel', onCancel, true)
    return () => {
      window.removeEventListener('pointermove', onMove, true)
      window.removeEventListener('pointerup', onUp, true)
      window.removeEventListener('pointercancel', onCancel, true)
      pointer.current = null
      setPlace(null)
    }
  }, [active, byPointer, carrier, rows, hang, laneRef, viewRef])

  useEffect(() => {
    if (!active || byPointer) return
    /** Where a drop at this point lands: on the field, or beside it within reach, unless something else there takes drops. */
    const placeAt = (event: DragEvent): DropPlace | null => {
      const lane = laneRef.current?.getBoundingClientRect()
      const view = viewRef.current?.getBoundingClientRect()
      if (!lane || !view) return null
      const elsewhere = event.defaultPrevented && !laneRef.current?.contains(event.target as Node | null)
      return elsewhere ? null : dropPlace(event, lane, view, rows, rowPxRef.current)
    }
    const onDragOver = (event: DragEvent) => {
      pointer.current = { x: event.clientX, y: event.clientY }
      const next = placeAt(event)
      // Beside the field nothing takes a drop by itself: this says the sample lands, so the drop is made.
      if (next && !event.defaultPrevented) {
        event.preventDefault()
        if (event.dataTransfer) event.dataTransfer.dropEffect = 'copy'
      }
      setPlace((previous) =>
        previous?.startSec === next?.startSec && previous?.row === next?.row ? previous : next,
      )
      hang()
    }
    // Out of the window: there is no pointer to hang from until it comes back.
    const onDragLeave = (event: DragEvent) => {
      if (event.relatedTarget !== null) return
      pointer.current = null
      setPlace(null)
      hang()
    }
    // Let go beside the field: the field never hears of it, so it is laid from here, where the stroke was shown.
    const onDrop = (event: DragEvent) => {
      if (event.defaultPrevented) return
      const at = placeAt(event)
      if (!at) return
      event.preventDefault()
      onDropBesideRef.current?.(event, at)
    }
    document.addEventListener('dragover', onDragOver)
    document.addEventListener('dragleave', onDragLeave)
    document.addEventListener('drop', onDrop)
    return () => {
      document.removeEventListener('dragover', onDragOver)
      document.removeEventListener('dragleave', onDragLeave)
      document.removeEventListener('drop', onDrop)
      pointer.current = null
      setPlace(null)
    }
  }, [active, byPointer, rows, hang, laneRef, viewRef])

  const floatRef = useCallback(
    (element: HTMLElement | null) => {
      float.current = element
      hang()
    },
    [hang],
  )

  const stroke = useMemo(() => {
    if (!dragged) return null
    // One id for the whole drag, so the stroke is the same element from place to place.
    return droppedStroke(
      dragged,
      { startSec: place?.startSec ?? 0, row: place?.row ?? 0, rows: dragged.rows },
      { decodedSec, knownSec: dragged.durationSec },
      'dragged',
    )
  }, [dragged, place, decodedSec])

  return {
    place,
    stroke,
    floatRef,
    host: laneRef.current?.closest<HTMLElement>('.workstation-shell') ?? null,
  }
}

/** The hanging stroke, drawn over every pane. */
export function FloatingStroke({ host, children }: { host: HTMLElement | null; children: ReactNode }) {
  return createPortal(children, host ?? document.body)
}
