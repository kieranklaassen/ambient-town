import { infoProps } from '@kieranklaassen/live-mix/react'

import { pieceSecOf } from '@/audio/loop-brace'

import { createValueStore, useValue, type ReadableValue, type ValueStore } from './value-store'

// What a way of recording marks on the field while it is at work: a stretch
// left empty for an answer, notes to play. Marks are not strokes: they are
// in no piece, nothing plays them, and a press goes through them.
//
// A mark's start is counted as the transport counts, from the start of the
// loop that plays (`LiveEngine.placeAt`): the way of recording works out its
// stretch there, coming round with the loop. Drawn, it is put on the piece's
// timeline, which is the same second unless a loop brace is on.

/** A stretch of the field marked out and left empty. */
export interface FieldGap {
  startSec: number
  durationSec: number
}

/** A note to play, drawn where it would lie. */
export interface FieldNote {
  note: number
  startSec: number
  durationSec: number
}

export interface FieldMarks {
  gaps: readonly FieldGap[]
  notes: readonly FieldNote[]
  /** What the info view calls them, and says of them. */
  title: string
  info: string
}

export const NO_MARKS: FieldMarks = { gaps: [], notes: [], title: '', info: '' }

export function createMarksStore(): ValueStore<FieldMarks> {
  return createValueStore<FieldMarks>(NO_MARKS)
}

/** Marks never show their notes over fewer semitones than this. */
export const MARKS_MIN_PITCH_SPAN = 12
/** The share of the field's height the notes are drawn in, about its middle. */
const NOTES_BAND = 0.5

/** Where a note stands from the top of the field, 0 to 1: higher notes higher, the phrase about the middle. */
export function markNoteTop(note: number, notes: readonly Pick<FieldNote, 'note'>[]): number {
  const pitches = notes.map((one) => one.note)
  const low = Math.min(...pitches)
  const high = Math.max(...pitches)
  const span = Math.max(MARKS_MIN_PITCH_SPAN, high - low)
  const middle = (low + high) / 2
  return 0.5 - ((note - middle) / span) * NOTES_BAND
}

/**
 * The marks on the field. It listens for the store itself, so a new mark
 * does not render the timeline.
 */
export default function RecordMarks({ marks, pxPerSec }: { marks: ReadableValue<FieldMarks>; pxPerSec: number }) {
  const { gaps, notes, title, info } = useValue(marks)
  return (
    <>
      {gaps.map((gap, index) => (
        <div
          key={`gap-${index}`}
          className="al-record-gap"
          style={{ left: pieceSecOf(gap.startSec) * pxPerSec, width: Math.max(2, gap.durationSec * pxPerSec) }}
          data-testid="record-gap"
          {...infoProps(title, info)}
        />
      ))}
      {notes.map((note, index) => (
        <div
          key={`note-${index}`}
          className="al-record-note"
          style={{
            left: pieceSecOf(note.startSec) * pxPerSec,
            width: Math.max(3, note.durationSec * pxPerSec),
            top: `${markNoteTop(note.note, notes) * 100}%`,
          }}
          data-testid="record-note"
          data-note={note.note}
          {...infoProps(title, info)}
        />
      ))}
    </>
  )
}
