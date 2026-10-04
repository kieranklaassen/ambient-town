import { useEffect, useRef, type CSSProperties, type PointerEvent as ReactPointerEvent } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine, keysLine } from './info-keys'
import { formatShortcutKeys, isMacPlatform, shortcutKeys } from './keymap'
import {
  MARKER_JUMPS,
  MARKER_NAME_MAX,
  clampMarkerSec,
  markerLabel,
  type Marker,
} from './markers'
import { LOOP_LENGTH_SEC, dragSnapSec, snapSec } from './timeline-model'

// The lane under the ruler where the markers stand, and the cell at its left
// end that sets one. A marker is a flag at its place with its number or name
// beside it: a click sends the playhead there, a double click plays from it,
// and a drag moves it along the grid.

/** A press that moves less than this is a click, not a drag. */
const DRAG_SLOP_PX = 3

/** What the timeline needs to draw the markers and say what was done to them. */
export interface TimelineMarkers {
  list: readonly Marker[]
  selectedId: string | null
  /** The marker whose name is being typed in the lane. */
  renamingId: string | null
  /** The marker the playhead stands on: Set removes it instead of setting another. */
  atPlayhead: Marker | null
  /** The Set cell: a marker where the playhead is, or the one there taken away. */
  onToggleAtPlayhead: () => void
  /** A double click on the open lane. */
  onAdd: (sec: number) => void
  onJump: (marker: Marker) => void
  /** A double click on a marker: play from it. */
  onPlay: (marker: Marker) => void
  onSelect: (markerId: string | null) => void
  onMove: (markerId: string, sec: number) => void
  /** Every move between these two is one edit. */
  onMoveStart: () => void
  onMoveEnd: () => void
  /** The name typed for a marker; null when the typing was given up. */
  onRename: (markerId: string, name: string | null) => void
}

/** What a marker says when it is pointed at. */
export function markerTitle(number: number, name: string, isMac: boolean = isMacPlatform()): string {
  const called = name !== '' ? `Marker ${number}, ${name}` : `Marker ${number}`
  const rename = formatShortcutKeys(shortcutKeys('marker.rename'), isMac)
  return `${called}. Click to put the playhead here, double-click to play from here, drag to move it. Selected: Delete removes it, ${rename} names it`
}

/** What the Set cell says it does. */
export function setMarkerTitle(remove: boolean, isMac: boolean = isMacPlatform()): string {
  const keys = formatShortcutKeys(shortcutKeys('marker.set'), isMac)
  return remove
    ? `Remove the marker the playhead is on (${keys})`
    : `Set a marker where the playhead is (${keys}). A double click in the lane sets one too`
}

interface DragState {
  pointerId: number
  markerId: string
  startX: number
  /** How far the press was from the marker's own place, so it does not jump under the pointer. */
  grabSec: number
  moved: boolean
}

export function MarkerLane({
  list,
  selectedId,
  renamingId,
  onAdd,
  onJump,
  onPlay,
  onSelect,
  onMove,
  onMoveStart,
  onMoveEnd,
  onRename,
}: TimelineMarkers) {
  const laneRef = useRef<HTMLDivElement>(null)
  const dragRef = useRef<DragState | null>(null)

  // A marker taken away while it is held (an undo took back its setting, say),
  // or one whose name is now typed where it stood, has no button left for the
  // pointer to be let go of: the move ends here.
  useEffect(() => {
    const state = dragRef.current
    if (!state || list.some((marker) => marker.id === state.markerId && marker.id !== renamingId)) return
    dragRef.current = null
    if (state.moved) onMoveEnd()
    // Only the markers changing, or one of them being named, can take the button away.
  }, [list, renamingId])

  // The lane itself can be taken away under a held marker: focus mode has no
  // markers. The move ends then as well, with the page's ending as it is now.
  const onMoveEndRef = useRef(onMoveEnd)
  onMoveEndRef.current = onMoveEnd
  useEffect(
    () => () => {
      const state = dragRef.current
      dragRef.current = null
      if (state?.moved) onMoveEndRef.current()
    },
    [],
  )

  function secAt(clientX: number): number {
    const bounds = laneRef.current?.getBoundingClientRect()
    if (!bounds || bounds.width <= 0) return 0
    return ((clientX - bounds.left) / bounds.width) * LOOP_LENGTH_SEC
  }

  function press(event: ReactPointerEvent<HTMLButtonElement>, marker: Marker) {
    if (event.button !== 0) return
    // The lane keeps the press from moving the focus, so the keys stay the field's.
    event.preventDefault()
    event.currentTarget.setPointerCapture?.(event.pointerId)
    dragRef.current = {
      pointerId: event.pointerId,
      markerId: marker.id,
      startX: event.clientX,
      grabSec: secAt(event.clientX) - marker.sec,
      moved: false,
    }
    onSelect(marker.id)
  }

  function drag(event: ReactPointerEvent<HTMLButtonElement>) {
    const state = dragRef.current
    if (!state || state.pointerId !== event.pointerId) return
    if (!state.moved) {
      if (Math.abs(event.clientX - state.startX) < DRAG_SLOP_PX) return
      state.moved = true
      onMoveStart()
    }
    onMove(state.markerId, clampMarkerSec(snapSec(secAt(event.clientX) - state.grabSec, dragSnapSec(event))))
  }

  function release(event: ReactPointerEvent<HTMLButtonElement>, marker: Marker, cancelled = false) {
    const state = dragRef.current
    if (!state || state.pointerId !== event.pointerId) return
    dragRef.current = null
    if (state.moved) onMoveEnd()
    else if (!cancelled) onJump(marker)
  }

  return (
    <div
      ref={laneRef}
      // A marker by the end of the loop is cut at the end: its name never makes the pane scroll past the loop.
      className="relative h-5 shrink-0 overflow-x-clip border-b border-al-border bg-al-panel"
      onPointerDown={(event) => {
        // A press on the open lane lets go of the marker that was selected.
        if (event.target === event.currentTarget) onSelect(null)
      }}
      onDoubleClick={(event) => {
        if (event.target !== event.currentTarget) return
        onAdd(clampMarkerSec(snapSec(secAt(event.clientX), dragSnapSec(event))))
      }}
      title="Markers: places to send the playhead to. Double-click to set one here"
      data-testid="marker-lane"
      data-markers={list.length}
      {...infoProps(
        'Markers',
        infoText(
          'Places to send the playhead to. Double-click here to set one; Set, at the left, sets one where the playhead is. A key or a pad can be given to each in Key Map and MIDI Map.',
          keyLine('marker.set'),
        ),
      )}
    >
      {list.length === 0 && (
        <p className="pointer-events-none absolute inset-y-0 left-1 font-mono text-[9px] leading-5 text-al-dim">
          Markers
        </p>
      )}
      {list.map((marker, index) => {
        const number = index + 1
        const selected = marker.id === selectedId
        const left = `${(marker.sec / LOOP_LENGTH_SEC) * 100}%`
        if (marker.id === renamingId) {
          return (
            <MarkerNameField
              key={marker.id}
              marker={marker}
              number={number}
              left={left}
              onDone={(name) => onRename(marker.id, name)}
            />
          )
        }
        return (
          <button
            key={marker.id}
            type="button"
            // A marker's own keys are the field's: it is selected, not focused.
            tabIndex={-1}
            className={`al-marker ${selected ? 'al-marker--selected' : ''}`}
            style={{ left, '--al-marker-at': left } as CSSProperties}
            onPointerDown={(event) => press(event, marker)}
            onPointerMove={drag}
            onPointerUp={(event) => release(event, marker)}
            onPointerCancel={(event) => release(event, marker, true)}
            onDoubleClick={(event) => {
              event.stopPropagation()
              onPlay(marker)
            }}
            // A press without a pointer (a screen reader, a mapped key) is the jump.
            onClick={(event) => {
              if (event.detail === 0) onJump(marker)
            }}
            aria-label={
              marker.name !== '' ? `Marker ${number}, ${marker.name}` : `Marker ${number}`
            }
            aria-pressed={selected}
            title={markerTitle(number, marker.name)}
            data-testid={`marker-${number}`}
            data-marker-id={marker.id}
            data-marker-sec={marker.sec}
            data-selected={selected || undefined}
            data-map-target={number <= MARKER_JUMPS ? `marker.jump.${number}` : undefined}
            {...infoProps(
              marker.name !== '' ? `Marker ${number}: ${marker.name}` : `Marker ${number}`,
              infoText(
                `Click to send the playhead here, double-click to play from here, drag to move it. Markers are counted from the left: a key or pad mapped to marker ${number} jumps here.`,
                selected && 'Selected: Delete removes it, the arrows move it, and the key below names it.',
                selected && keyLine('marker.rename'),
              ),
            )}
          >
            <svg viewBox="0 0 6 8" className="h-2 w-1.5 shrink-0" aria-hidden="true">
              <path d="M0 0 L6 4 L0 8 Z" fill="currentColor" />
            </svg>
            <span className="truncate">{markerLabel(marker, number)}</span>
          </button>
        )
      })}
    </div>
  )
}

interface MarkerNameFieldProps {
  marker: Marker
  number: number
  left: string
  onDone: (name: string | null) => void
}

/** The marker's name, typed where the marker stands: Enter keeps it, Esc leaves it as it was. */
function MarkerNameField({ marker, number, left, onDone }: MarkerNameFieldProps) {
  const fieldRef = useRef<HTMLInputElement>(null)
  // Enter, Esc and the blur that follows either would each answer: the first one does.
  const doneRef = useRef(false)
  useEffect(() => {
    fieldRef.current?.focus()
    fieldRef.current?.select()
  }, [])
  function done(name: string | null) {
    if (doneRef.current) return
    doneRef.current = true
    onDone(name)
  }
  return (
    <input
      ref={fieldRef}
      type="text"
      defaultValue={marker.name}
      maxLength={MARKER_NAME_MAX}
      placeholder={String(number)}
      className="al-marker-name"
      style={{ '--al-marker-at': left } as CSSProperties}
      onKeyDown={(event) => {
        // While a word of the name is being composed, Enter takes the word and Esc calls it off: the name goes on.
        if (event.nativeEvent.isComposing) return
        if (event.key === 'Enter') {
          event.preventDefault()
          done(event.currentTarget.value)
        } else if (event.key === 'Escape') {
          event.preventDefault()
          // The page's own Esc would blur the field, which keeps what was typed.
          event.stopPropagation()
          done(null)
        }
      }}
      onBlur={(event) => done(event.currentTarget.value)}
      aria-label={`Name of marker ${number}`}
      data-testid="marker-name-field"
      {...infoProps(
        `Name of marker ${number}`,
        infoText(
          'What the marker is called in the lane, in place of its number. Left empty, it shows its number again.',
          keysLine('Enter'),
          'Esc leaves the name as it was.',
        ),
      )}
    />
  )
}

interface MarkerCornerProps {
  atPlayhead: Marker | null
  onToggleAtPlayhead: () => void
}

/** The cell at the left end of the lane: Set, or Del while the playhead stands on a marker. */
export function MarkerCorner({ atPlayhead, onToggleAtPlayhead }: MarkerCornerProps) {
  const remove = atPlayhead !== null
  return (
    <button
      type="button"
      onClick={onToggleAtPlayhead}
      className="al-cell h-5 w-full shrink-0 border-b border-r-0 border-al-border font-mono text-[9px]"
      aria-label={remove ? 'Remove the marker at the playhead' : 'Set a marker at the playhead'}
      title={setMarkerTitle(remove)}
      data-testid="marker-set"
      data-marker-at-playhead={remove || undefined}
      data-map-target="marker.set"
      {...infoProps(
        remove ? 'Remove marker' : 'Set marker',
        infoText(
          remove
            ? 'The playhead stands on a marker: this takes it away. The markers after it each count one lower.'
            : 'Sets a marker where the playhead is: a place to send the playhead back to. While it plays the marker lands on the nearest step of the snap, since a press never lands on the moment that was meant.',
          keyLine('marker.set'),
        ),
      )}
    >
      {remove ? 'Del' : 'Set'}
    </button>
  )
}
