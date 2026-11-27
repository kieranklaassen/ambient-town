import {
  useEffect,
  useRef,
  useState,
  type DragEvent as ReactDragEvent,
  type KeyboardEvent as ReactKeyboardEvent,
  type MouseEvent as ReactMouseEvent,
  type PointerEvent as ReactPointerEvent,
} from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'
import {
  paints,
  type Visual,
  VISUAL_FIRST_BEATS,
  VISUAL_LANES,
  VISUAL_SHORTEST_BEATS,
  visualLabel,
  type VisualSet,
} from '@kieranklaassen/live-mix/visuals'

import { BEAT_SEC, LOOP_LENGTH_SEC } from '@/audio/tempo'

import { LOADED_ROW } from './browser-list'
import { carriesVisual, readVisualDragData } from './visual-drag'
import { withPreset } from './visual-presets'
import type { VisualsControl } from './visuals-control'

// The Visuals section of the timeline: the lane over the field where the
// visuals that are not linked to a stroke are drawn. It has up to four rows,
// and a visual in a lower row is drawn over the ones above it. A visual is a
// block as long as the stretch of the piece it shows for, or as long as the
// lane when it shows for the whole piece. A click picks a block, a drag moves
// it along the grid and from row to row, its two ends drag to make it longer
// or shorter, and a double click draws it for the whole piece or for a
// stretch again. A style dragged here from the browser's Visuals tab is
// added where it is let go.
//
// The tempo and the length of the piece are read each time they are used:
// they change under the lane, and a place kept in beats stays where it is in
// the music when they do.

/** A row of the section is as tall as one cell of the grid. */
export const VISUAL_ROW_PX = 20
const ROW_PX = VISUAL_ROW_PX
/** A press that moves less than this is a click, not a drag. */
const DRAG_SLOP_PX = 3

export interface VisualLaneProps {
  control: VisualsControl
  /** A place in beats put on the grid the timeline snaps to. */
  snapBeat: (beat: number) => number
  className?: string
}

/**
 * How many rows the section shows for a piece: one more than the lowest row
 * in use, so there is always a free row to drop on until all four are used.
 * What stands beside the lane (the ruler down the left of the field) is as
 * tall as this many rows.
 */
export function visualLaneRows(set: VisualSet): number {
  let highest = -1
  for (const visual of set.list) if (visual.stroke === null) highest = Math.max(highest, visual.lane)
  return Math.min(VISUAL_LANES, highest + 2)
}

/** What of a block is held: the whole of it, or one of its two ends. */
type DragPart = 'body' | 'start' | 'end'

interface Placed {
  lane: number
  beat: number
  beats: number | null
}

interface DragState {
  pointerId: number
  visualId: string
  part: DragPart
  startX: number
  startY: number
  /** The beat that was under the pointer when it went down: the drag is counted from it, so a pane that scrolls under a held block does not carry the block along. */
  grabBeat: number
  /** The visual as it was when it was pressed. */
  from: Placed
  /** What the drag wrote last, so a move that changes nothing writes nothing. */
  placed: Placed
  moved: boolean
}

/** How many beats the piece is now. */
function pieceBeats(): number {
  return LOOP_LENGTH_SEC / BEAT_SEC
}

/** The last beat a stretch can start at and still be in the piece. */
function lastStart(): number {
  return Math.max(0, pieceBeats() - VISUAL_SHORTEST_BEATS)
}

/** How long a stretch that starts at `beat` is at first: the usual length, or what is left of the piece. */
function firstBeats(beat: number): number {
  return Math.max(VISUAL_SHORTEST_BEATS, Math.min(VISUAL_FIRST_BEATS, pieceBeats() - beat))
}

/** A value kept between two others; the lower one where they cross. */
function clamp(value: number, low: number, high: number): number {
  return Math.max(low, Math.min(high, value))
}

function clampLane(lane: number): number {
  return clamp(lane, 0, VISUAL_LANES - 1)
}

/** Where a block lies along the lane, in percent of the piece; null for one that starts past the end. */
function stretchOf(visual: Visual): { left: number; width: number } | null {
  if (visual.beats === null) return { left: 0, width: 100 }
  const left = (visual.beat * BEAT_SEC) / LOOP_LENGTH_SEC
  if (left >= 1) return null
  // A block that runs past the end of the piece is drawn to the end.
  const beats = Math.min(visual.beats, pieceBeats() - visual.beat)
  return { left: left * 100, width: ((beats * BEAT_SEC) / LOOP_LENGTH_SEC) * 100 }
}

/** The end of a block a press landed on, or its body. */
function partAt(target: EventTarget): DragPart {
  const handle = target instanceof Element ? target.closest('[data-handle]')?.getAttribute('data-handle') : null
  return handle === 'start' || handle === 'end' ? handle : 'body'
}

function blockInfo(visual: Visual): string {
  const picks = "Click to pick it: its knobs show in the browser's Visuals tab."
  if (visual.beats === null) {
    return infoText(
      `Drawn for the whole piece. ${picks} Drag it up or down to another row. A double click draws it for a stretch from where it was clicked.`,
      'Delete removes it. The up and down arrows move it to another row.',
    )
  }
  return infoText(
    `${picks} Drag it along the grid or to another row; drag an end to make it longer or shorter. A double click draws it for the whole piece.`,
    'Delete removes it. The arrows move it; with Shift, left and right make it shorter or longer.',
  )
}

export default function VisualLane({ control, snapBeat, className = '' }: VisualLaneProps) {
  const laneRef = useRef<HTMLDivElement>(null)
  const dragRef = useRef<DragState | null>(null)
  /** Where a visual dragged over the lane would land. */
  const [drop, setDrop] = useState<{ lane: number; beat: number } | null>(null)

  const list = control.set.list
  // The linked ones are shown on their strokes.
  const unlinked = list.filter((visual) => visual.stroke === null)
  const rows = visualLaneRows(control.set)
  const blocks = unlinked.flatMap((visual) => {
    const stretch = stretchOf(visual)
    return stretch ? [{ visual, stretch }] : []
  })

  const endGestureRef = useRef(control.endGesture)
  endGestureRef.current = control.endGesture

  // A visual taken away while it is held (an undo took back its adding, say),
  // or linked to a stroke meanwhile, has no block left for the pointer to be
  // let go of: the drag ends here.
  useEffect(() => {
    const state = dragRef.current
    if (!state || list.some((visual) => visual.id === state.visualId && visual.stroke === null)) return
    dragRef.current = null
    if (state.moved) endGestureRef.current()
  }, [list])

  // The lane itself can be taken away under a held block: focus mode has no
  // Visuals section. The drag ends then as well, so the undo step it opened is closed.
  useEffect(
    () => () => {
      const state = dragRef.current
      dragRef.current = null
      if (state?.moved) endGestureRef.current()
    },
    [],
  )

  /** The beat and the row under a point of the screen; null while the lane has no width to measure by. */
  function pointAt(clientX: number, clientY: number): { beat: number; lane: number } | null {
    const bounds = laneRef.current?.getBoundingClientRect()
    if (!bounds || bounds.width <= 0) return null
    return {
      beat: (((clientX - bounds.left) / bounds.width) * LOOP_LENGTH_SEC) / BEAT_SEC,
      lane: clampLane(Math.floor((clientY - bounds.top) / ROW_PX)),
    }
  }

  /** Where something let go at a point lands: its row, and the beat on the grid, inside the piece. */
  function landingAt(clientX: number, clientY: number): { beat: number; lane: number } | null {
    const at = pointAt(clientX, clientY)
    return at && { lane: at.lane, beat: clamp(snapBeat(at.beat), 0, lastStart()) }
  }

  /** One step from a place: the line of the grid a beat on, or a plain beat where the grid is wider than that and would bring it back. */
  function stepped(at: number, by: number): number {
    const snapped = snapBeat(at + by)
    return (snapped - at) * by > 0 ? snapped : at + by
  }

  function press(event: ReactPointerEvent<HTMLButtonElement>, visual: Visual) {
    if (event.button !== 0) return
    // A press under one still held (a second finger) ends that one's drag first.
    const held = dragRef.current
    dragRef.current = null
    if (held?.moved) control.endGesture()
    event.currentTarget.setPointerCapture?.(event.pointerId)
    // The block takes the keys, in every browser: Delete is then this visual's, not the selected stroke's.
    event.currentTarget.focus({ preventScroll: true })
    const from = { lane: visual.lane, beat: visual.beat, beats: visual.beats }
    dragRef.current = {
      pointerId: event.pointerId,
      visualId: visual.id,
      part: partAt(event.target),
      startX: event.clientX,
      startY: event.clientY,
      grabBeat: pointAt(event.clientX, event.clientY)?.beat ?? 0,
      from,
      placed: from,
      moved: false,
    }
  }

  function drag(event: ReactPointerEvent<HTMLButtonElement>) {
    const state = dragRef.current
    if (!state || state.pointerId !== event.pointerId) return
    if (!state.moved) {
      const still =
        Math.abs(event.clientX - state.startX) < DRAG_SLOP_PX && Math.abs(event.clientY - state.startY) < DRAG_SLOP_PX
      if (still) return
      state.moved = true
      control.beginGesture()
      if (control.selectedId !== state.visualId) control.select(state.visualId)
    }
    const at = pointAt(event.clientX, event.clientY)
    if (!at) return
    const { from, placed } = state
    const by = at.beat - state.grabBeat
    if (state.part === 'body') {
      // A visual drawn for the whole piece has nowhere to go along it: only its row changes.
      const beat = from.beats === null ? placed.beat : clamp(snapBeat(from.beat + by), 0, lastStart())
      if (at.lane === placed.lane && beat === placed.beat) return
      state.placed = { ...placed, lane: at.lane, beat }
      control.place(state.visualId, from.beats === null ? { lane: at.lane } : { lane: at.lane, beat })
      return
    }
    if (from.beats === null) return
    const end = from.beat + from.beats
    if (state.part === 'end') {
      const beats = Math.max(VISUAL_SHORTEST_BEATS, Math.min(pieceBeats(), snapBeat(end + by)) - from.beat)
      if (beats === placed.beats) return
      state.placed = { ...placed, beats }
      control.place(state.visualId, { beats })
      return
    }
    // The start is dragged and the end stays where it is.
    const beat = clamp(snapBeat(from.beat + by), 0, end - VISUAL_SHORTEST_BEATS)
    if (beat === placed.beat) return
    state.placed = { ...placed, beat, beats: end - beat }
    control.place(state.visualId, { beat, beats: end - beat })
  }

  function release(event: ReactPointerEvent<HTMLButtonElement>, visual: Visual, cancelled = false) {
    const state = dragRef.current
    if (!state || state.pointerId !== event.pointerId) return
    dragRef.current = null
    if (state.moved) control.endGesture()
    else if (!cancelled) control.select(visual.id)
  }

  /** A double click: a stretch becomes the whole piece, and the whole piece a stretch from where it was clicked. */
  function spread(event: ReactMouseEvent<HTMLButtonElement>, visual: Visual) {
    event.stopPropagation()
    if (visual.beats !== null) {
      control.place(visual.id, { beat: 0, beats: null })
      return
    }
    const beat = landingAt(event.clientX, event.clientY)?.beat ?? 0
    control.place(visual.id, { beat, beats: firstBeats(beat) })
  }

  function keyed(event: ReactKeyboardEvent<HTMLButtonElement>, visual: Visual) {
    if (event.metaKey || event.ctrlKey || event.altKey || event.nativeEvent.isComposing) return
    const { key } = event
    const removes = key === 'Delete' || key === 'Backspace'
    const along = key === 'ArrowLeft' ? -1 : key === 'ArrowRight' ? 1 : 0
    const down = key === 'ArrowUp' ? -1 : key === 'ArrowDown' ? 1 : 0
    if (!removes && along === 0 && down === 0) return
    // These keys are the block's while it has them: the page's own Delete would take the selected stroke away.
    event.preventDefault()
    event.stopPropagation()
    if (removes) {
      control.remove(visual.id)
      return
    }
    if (down !== 0) {
      const lane = clampLane(visual.lane + down)
      if (lane !== visual.lane) control.place(visual.id, { lane })
      return
    }
    // A visual drawn for the whole piece has no start or end to move.
    if (visual.beats === null) return
    if (event.shiftKey) {
      const end = Math.min(pieceBeats(), stepped(visual.beat + visual.beats, along))
      const beats = Math.max(VISUAL_SHORTEST_BEATS, end - visual.beat)
      // Longer never makes a block shorter: one that runs past the end of the piece stays as it is.
      if ((beats - visual.beats) * along > 0) control.place(visual.id, { beats })
      return
    }
    const beat = clamp(stepped(visual.beat, along), 0, lastStart())
    if ((beat - visual.beat) * along > 0) control.place(visual.id, { beat })
  }

  function dragOver(event: ReactDragEvent<HTMLDivElement>) {
    // Anything else on its way over the lane (a sample to the field, an effect to a chain) is not the lane's.
    if (!carriesVisual(event)) return
    event.preventDefault()
    event.dataTransfer.dropEffect = 'copy'
    const at = landingAt(event.clientX, event.clientY)
    setDrop((was) => (was && at && was.lane === at.lane && was.beat === at.beat ? was : at))
  }

  function dragLeave(event: ReactDragEvent<HTMLDivElement>) {
    // Onto a block of the lane is not out of the lane.
    const to = event.relatedTarget
    if (to instanceof Node && event.currentTarget.contains(to)) return
    setDrop(null)
  }

  function dropped(event: ReactDragEvent<HTMLDivElement>) {
    if (!carriesVisual(event)) return
    event.preventDefault()
    // The lane took it: nothing around it lays it anywhere else.
    event.stopPropagation()
    setDrop(null)
    const payload = readVisualDragData(event.dataTransfer)
    const at = landingAt(event.clientX, event.clientY)
    if (!payload || !at) return
    if ('visualId' in payload) {
      // One the piece has already, linked or not: it is put here, as long as it was.
      const existing = list.find((visual) => visual.id === payload.visualId)
      if (!existing) return
      control.place(existing.id, { lane: at.lane, beat: at.beat, beats: existing.beats ?? firstBeats(at.beat) })
      control.select(existing.id)
      return
    }
    withPreset(payload.kind, payload.preset, payload.variation, (preset) => {
      const made = control.add(payload.kind, { lane: at.lane, beat: at.beat, beats: firstBeats(at.beat) }, payload.variation, preset)
      if (made) control.select(made.id)
    })
  }

  return (
    <div
      ref={laneRef}
      // What is stacked inside the lane (the picked block, the drop line) stays inside it.
      className={`relative isolate shrink-0 border-b border-al-border bg-al-panel ${className}`}
      style={{ height: rows * ROW_PX }}
      onClick={(event) => {
        // A click on the open lane lets go of the visual that was picked.
        if (event.target === event.currentTarget) control.select(null)
      }}
      onDragOver={dragOver}
      onDragLeave={dragLeave}
      onDrop={dropped}
      data-testid="visual-lane"
      data-rows={rows}
      data-visuals={blocks.length}
      // A block is no button to give a key or a pad to.
      data-map-skip=""
      {...infoProps(
        'Visuals',
        'Pictures that follow the music, each drawn here for a stretch of the piece. A visual lower down is drawn over the ones above it. Drag a style here from the Visuals tab of the browser.',
      )}
    >
      {Array.from({ length: rows - 1 }, (_, index) => (
        <div
          key={index}
          className="pointer-events-none absolute inset-x-0 border-t border-al-line"
          style={{ top: (index + 1) * ROW_PX }}
          aria-hidden="true"
        />
      ))}
      {blocks.length === 0 && (
        <p
          className="pointer-events-none absolute top-0 left-1 truncate font-mono text-[9px] leading-5 text-al-dim"
          data-testid="visual-lane-hint"
        >
          Drag a visual here from the Visuals tab
        </p>
      )}
      {blocks.map(({ visual, stretch }) => {
        const selected = visual.id === control.selectedId
        const label = visualLabel(visual)
        const whole = visual.beats === null
        return (
          <button
            key={visual.id}
            type="button"
            // No padding of its own: a block is exactly as wide as its stretch, however short.
            className={`absolute flex cursor-pointer touch-none items-center overflow-hidden border text-left text-[10px] leading-none text-al-text select-none ${
              // A bend paints nothing of its own: its edge is dashed, so it reads as another kind of thing.
              paints(visual.kind) ? '' : 'border-dashed'
            } ${selected ? `z-10 border-al-accent ${LOADED_ROW}` : 'border-al-border bg-al-raised'}`}
            style={{ left: `${stretch.left}%`, width: `${stretch.width}%`, top: visual.lane * ROW_PX, height: ROW_PX }}
            onPointerDown={(event) => press(event, visual)}
            onPointerMove={drag}
            onPointerUp={(event) => release(event, visual)}
            onPointerCancel={(event) => release(event, visual, true)}
            onDoubleClick={(event) => spread(event, visual)}
            // A press without a pointer (Enter, Space, a screen reader) picks it.
            onClick={(event) => {
              if (event.detail === 0) control.select(visual.id)
            }}
            onKeyDown={(event) => keyed(event, visual)}
            aria-pressed={selected}
            title={label}
            data-testid="visual-block"
            data-visual={visual.id}
            data-lane={visual.lane}
            data-whole={whole || undefined}
            {...infoProps(label, blockInfo(visual))}
          >
            <span className="min-w-0 truncate px-1.5">{label}</span>
            {!whole && (
              <>
                <span className="absolute inset-y-0 left-0 w-1.5 cursor-ew-resize" data-handle="start" aria-hidden="true" />
                <span className="absolute inset-y-0 right-0 w-1.5 cursor-ew-resize" data-handle="end" aria-hidden="true" />
              </>
            )}
          </button>
        )
      })}
      {drop && (
        <div
          className="pointer-events-none absolute z-20 w-px bg-al-accent"
          style={{ left: `${((drop.beat * BEAT_SEC) / LOOP_LENGTH_SEC) * 100}%`, top: drop.lane * ROW_PX, height: ROW_PX }}
          data-testid="visual-drop"
          data-lane={drop.lane}
          data-beat={drop.beat}
          aria-hidden="true"
        />
      )}
    </div>
  )
}
