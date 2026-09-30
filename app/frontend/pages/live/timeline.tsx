import { useRef, type CSSProperties, type DragEvent, type MouseEvent } from 'react'

import type { WaveformPeaks } from '@kieranklaassen/live-mix'
import { readSampleDragData, type SampleDragPayload } from './sample-drag'
import TimelineClip from './timeline-clip'
import type { ClipFades } from './timeline-clips'
import { LOOP_LENGTH_SEC, timeToX, xToTime, type SampleRegion } from './timeline-model'
import { useClipDrag } from './use-clip-drag'

export type { TransportState } from './transport'

/** One ruler mark per grid division (8 across the loop). */
const RULER_MARKS = Array.from({ length: 8 }, (_, i) => (i * LOOP_LENGTH_SEC) / 8)

interface TimelineProps {
  regions: SampleRegion[]
  /** Fades after overlap crossfades, keyed by clip id. */
  clipFades: ReadonlyMap<string, ClipFades>
  peaksBySampleId: ReadonlyMap<number, WaveformPeaks>
  playheadSec: number
  onSeek: (timeSec: number) => void
  onDropSample: (sample: SampleDragPayload, startSec: number) => void
  onClipChange: (clip: SampleRegion) => void
  className?: string
  style?: CSSProperties
}

export default function Timeline({
  regions,
  clipFades,
  peaksBySampleId,
  playheadSec,
  onSeek,
  onDropSample,
  onClipChange,
  className = '',
  style,
}: TimelineProps) {
  const playheadPercent = timeToX(playheadSec, 100, LOOP_LENGTH_SEC)
  const laneRef = useRef<HTMLDivElement>(null)
  const clipDrag = useClipDrag({ laneRef, onClipChange })

  function handleDrop(event: DragEvent<HTMLDivElement>) {
    event.preventDefault()
    const payload = readSampleDragData(event.dataTransfer)
    if (!payload) return
    const bounds = event.currentTarget.getBoundingClientRect()
    onDropSample(payload, xToTime(event.clientX - bounds.left, bounds.width, LOOP_LENGTH_SEC))
  }

  function handleSeekClick(event: MouseEvent<HTMLDivElement>) {
    // Consume first either way: a drag that ended on the clip still has to
    // clear the flag, or it would swallow the next seek on open canvas.
    const endedADrag = clipDrag.consumeDragClick()
    if ((event.target as HTMLElement).closest('[data-region]')) return
    if (endedADrag) return
    const bounds = event.currentTarget.getBoundingClientRect()
    onSeek(xToTime(event.clientX - bounds.left, bounds.width, LOOP_LENGTH_SEC))
  }

  return (
    <section
      className={`workstation-region flex flex-col border-l border-al-border bg-al-chrome ${className}`}
      style={style}
      data-testid="paint-timeline"
      aria-label="Paint timeline"
    >
      <div
        className="relative h-4 shrink-0 cursor-pointer border-b border-al-border bg-al-panel"
        onClick={(event) => {
          const bounds = event.currentTarget.getBoundingClientRect()
          onSeek(xToTime(event.clientX - bounds.left, bounds.width, LOOP_LENGTH_SEC))
        }}
        data-testid="timeline-ruler"
        aria-hidden="true"
      >
        {RULER_MARKS.map((sec) => (
          <span
            key={sec}
            className="absolute inset-y-0 border-l border-al-hairline pl-1 font-mono text-[9px] leading-4 text-al-dim tabular-nums"
            style={{ left: `${timeToX(sec, 100, LOOP_LENGTH_SEC)}%` }}
          >
            {sec}
          </span>
        ))}
        <div
          className="pointer-events-none absolute top-0 size-0 -translate-x-1/2 border-x-4 border-t-[6px] border-x-transparent border-t-al-accent"
          style={{ left: `${playheadPercent}%` }}
        />
      </div>
      <div
        className="relative min-h-0 flex-1 overflow-hidden bg-al-sunken"
        onDragOver={(e) => {
          e.preventDefault()
          e.dataTransfer.dropEffect = 'copy'
        }}
        onDrop={handleDrop}
        onClick={handleSeekClick}
        data-testid="timeline-surface"
      >
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-0"
          style={{
            backgroundImage:
              'repeating-linear-gradient(90deg, transparent 0, transparent calc(12.5% - 1px), var(--color-al-hairline) calc(12.5% - 1px), var(--color-al-hairline) 12.5%)',
          }}
        />
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-x-0 top-1/2 h-px -translate-y-1/2 bg-al-hairline"
        />
        {regions.length === 0 && (
          <p
            className="pointer-events-none absolute inset-0 flex items-center justify-center text-[10px] uppercase tracking-[0.16em] text-al-dim"
            data-testid="timeline-empty"
          >
            <span className="bg-al-sunken px-3 py-1">Drag a sample here to paint it onto the loop</span>
          </p>
        )}
        <div ref={laneRef} className="absolute inset-x-0 top-[20%] bottom-[24%]">
          {regions.map((region) => (
            <TimelineClip
              key={region.id}
              clip={region}
              fades={clipFades.get(region.id) ?? region}
              peaks={peaksBySampleId.get(region.sampleId) ?? null}
              dragging={clipDrag.dragTarget !== null}
              onPointerDown={clipDrag.onPointerDown}
              onPointerMove={clipDrag.onPointerMove}
              onPointerUp={clipDrag.onPointerUp}
            />
          ))}
        </div>
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-y-0 w-px bg-al-accent"
          style={{ left: `${playheadPercent}%` }}
          data-testid="playhead"
        />
      </div>
    </section>
  )
}
