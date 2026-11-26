import { memo, type PointerEvent as ReactPointerEvent } from 'react'

import { Stroke, infoProps, infoText, type InfoEntry } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { sameGhostStroke, type KeepChannel, type KeepGhostStroke } from './use-keep'

/** A section never shows its notes over fewer semitones than this: one held note is a line, not a slab. */
export const GHOST_MIN_PITCH_SPAN = 12
/** The thinnest and the thickest a note is drawn, in px. */
const NOTE_MIN_PX = 2
const NOTE_MAX_PX = 5

/** Where a note of a ghost is drawn inside it, in px. */
export interface GhostNoteBox {
  x: number
  y: number
  width: number
  height: number
}

/**
 * The notes of a ghost as a small piano roll over its sound: time left to
 * right at the timeline's scale, pitch bottom to top across the section's own
 * range.
 */
export function ghostNoteBoxes(
  ghost: Pick<KeepGhostStroke, 'notes' | 'pitches'>,
  pxPerSec: number,
  width: number,
  height: number,
): GhostNoteBox[] {
  if (!ghost.pitches || ghost.notes.length === 0) return []
  const [low, high] = ghost.pitches
  const span = Math.max(GHOST_MIN_PITCH_SPAN, high - low + 1)
  // The section's range sits in the middle of what is drawn.
  const bottom = (low + high) / 2 - span / 2
  const thick = Math.min(NOTE_MAX_PX, Math.max(NOTE_MIN_PX, height / span))
  return ghost.notes.map((note) => {
    const x = Math.min(Math.max(0, note.startSec * pxPerSec), Math.max(0, width - 1))
    const centre = height - ((note.pitch - bottom + 0.5) / (span + 1)) * height
    return {
      x,
      y: Math.min(Math.max(0, centre - thick / 2), Math.max(0, height - thick)),
      // A note just struck is still a mark.
      width: Math.max(1.5, Math.min(note.durationSec * pxPerSec, width - x)),
      height: thick,
    }
  })
}

/** What the info view calls a section that was played and is not kept yet. */
export const KEEP_GHOST_TITLE = 'Played, not kept'

/**
 * What the info view says about a section that was played and is not kept
 * yet. `pressable` is the select tool, where a press anywhere on it keeps it.
 */
export function keepGhostInfo(
  ghost: Pick<KeepGhostStroke, 'durationSec' | 'notes' | 'landing'> & Partial<Pick<KeepGhostStroke, 'from'>>,
  pressable: boolean,
): InfoEntry {
  const notes = ghost.notes.length
  const what = `${ghost.durationSec.toFixed(1)} s${notes > 0 ? ` and ${notes} ${notes === 1 ? 'note' : 'notes'}` : ''}`
  const played = ghost.from === 'input' ? 'you just played into the live input' : 'you just played'
  return {
    title: KEEP_GHOST_TITLE,
    text: infoText(
      `${what} ${played}, drawn where it would land. It is only remembered for now: it does not sound again and is not saved until you keep it.`,
      ghost.landing
        ? 'It is being kept: it lands as a stroke once its sound has died away.'
        : pressable
          ? 'Press it to keep this section as a stroke.'
          : 'Its corner keeps this section as a stroke; with the Select tool a press anywhere on it does.',
      `Keep takes every section at once. ${keyLine('transport.keep')}`,
    ),
  }
}

interface KeepGhostProps {
  ghost: KeepGhostStroke
  pxPerSec: number
  /** How tall a row of the room is drawn. */
  rowPx: number
  /** The whole ghost takes a press: the select tool. Other tools reach the field through it. */
  pressable: boolean
  onKeep: (section: number, from: KeepChannel) => void
}

/**
 * What was just played and is still only in the keep buffer: the sound as a
 * faint stroke, the notes over it, where the section would land. Its corner
 * keeps it with any tool; with the select tool a press anywhere on it does.
 */
export const KeepGhost = memo(function KeepGhost({ ghost, pxPerSec, rowPx, pressable, onKeep }: KeepGhostProps) {
  // Never thinner than a hairline, so the first moment of what is played shows.
  const width = Math.max(ghost.durationSec * pxPerSec, 2)
  const height = ghost.rows * rowPx
  const notes = ghostNoteBoxes(ghost, pxPerSec, width, height)
  const seconds = ghost.durationSec.toFixed(1)
  const label = `Keep this section: ${seconds} s${ghost.notes.length > 0 ? `, ${ghost.notes.length} notes` : ''}`
  // The field under it would move the playhead or paint: the press is the ghost's.
  const hold = (event: ReactPointerEvent<HTMLElement>) => event.stopPropagation()
  const keep = () => {
    if (!ghost.landing) onKeep(ghost.section, ghost.from)
  }
  const entry = keepGhostInfo(ghost, pressable)
  return (
    <div
      className="al-keep-ghost"
      style={{ left: ghost.startSec * pxPerSec, top: ghost.row * rowPx, width, height }}
      onPointerDown={pressable ? hold : undefined}
      onClick={pressable ? keep : undefined}
      title={pressable ? label : undefined}
      data-testid="keep-ghost"
      data-section={ghost.section}
      data-from={ghost.from}
      data-newest={ghost.newest}
      data-landing={ghost.landing}
      data-pressable={pressable}
      data-notes={ghost.notes.length}
      {...infoProps(entry.title, entry.text)}
    >
      <Stroke
        aria-hidden="true"
        className="al-keep-ghost__sound"
        width={width}
        height={height}
        brush={ghost.colour}
        peaks={ghost.peaks}
      />
      {notes.length > 0 && (
        <svg
          className="al-keep-ghost__notes"
          width={width}
          height={height}
          aria-hidden="true"
          style={{ color: `var(--lm-brush-ink-${ghost.colour})` }}
        >
          {notes.map((note, index) => (
            <rect
              key={index}
              x={note.x}
              y={note.y}
              width={note.width}
              height={note.height}
              rx={1}
              fill="currentColor"
              data-testid="keep-ghost-note"
            />
          ))}
        </svg>
      )}
      {/* On the section's first piece only: one section, one corner. */}
      {ghost.key.endsWith('-0') && (
        <button
          type="button"
          className="al-keep-ghost__keep"
          onPointerDown={hold}
          onClick={(event) => {
            event.stopPropagation()
            keep()
          }}
          disabled={ghost.landing}
          aria-label={label}
          title={label}
          data-testid="keep-ghost-keep"
          {...infoProps(
            'Keep this section',
            infoText(
              ghost.landing
                ? 'This section is being kept: it lands as a stroke once its sound has died away.'
                : 'Keeps this section of what you just played as a stroke, where it is drawn, with any tool in hand. The other sections stay as they are.',
              `Keep takes every section at once. ${keyLine('transport.keep')}`,
            ),
          )}
        >
          <svg viewBox="0 0 12 10" className="h-2 w-2.5" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.5">
            <path d="M1 3.5 V1 H3.5 M8.5 1 H11 V3.5 M11 6.5 V9 H8.5 M3.5 9 H1 V6.5" />
            <circle cx="6" cy="5" r="1.5" fill="currentColor" stroke="none" />
          </svg>
        </button>
      )}
    </div>
  )
}, sameGhost)

/** A ghost is drawn again only when something of it changed: its sound's outline and its notes are made anew each time it is said. */
function sameGhost(a: KeepGhostProps, b: KeepGhostProps): boolean {
  return (
    a.pxPerSec === b.pxPerSec &&
    a.rowPx === b.rowPx &&
    a.pressable === b.pressable &&
    a.onKeep === b.onKeep &&
    sameGhostStroke(a.ghost, b.ghost)
  )
}
