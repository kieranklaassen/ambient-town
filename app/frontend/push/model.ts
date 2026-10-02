// What the Push script keeps and what it shows. The script turns the page
// into two things: LEDs (set on the device as it goes) and a `PushScreen`,
// a plain description of the display that `screen.ts` draws. Keeping the
// screen as data lets a test read what the display says without a canvas.

import type { PushNoteLayout } from '@kieranklaassen/live-mix'

/** What the 64 pads are: notes of the key, or the chord grid over four rows of notes. */
export type PushPadMode = 'notes' | 'chords'

/** What the display and the eight encoders work on. */
export type PushPage = 'device' | 'mix' | 'chords' | 'scale'

export const PUSH_PAD_MODES: readonly PushPadMode[] = ['notes', 'chords']
export const PUSH_PAGES: readonly PushPage[] = ['device', 'mix', 'chords', 'scale']
export const PUSH_LAYOUTS: readonly PushNoteLayout[] = ['in-key', 'chromatic']

/** The choices the device remembers between visits. */
export interface PushSettings {
  pads: PushPadMode
  page: PushPage
  /** `in-key` puts only the key's notes on the pads; `chromatic` every semitone. */
  layout: PushNoteLayout
  /** MIDI octave of the bottom-left pad's root; 2 puts C2 (note 36) there in C. */
  octave: number
  /** Every pad plays at full level, however softly it is hit. */
  accent: boolean
}

export const DEFAULT_PUSH_SETTINGS: PushSettings = {
  pads: 'notes',
  page: 'device',
  layout: 'in-key',
  octave: 2,
  accent: false,
}

export const PUSH_OCTAVE_MIN = -1
export const PUSH_OCTAVE_MAX = 7

/** Settings read back from where they were stored; anything unreadable is the default. */
export function pushSettingsFrom(value: unknown): PushSettings {
  if (typeof value !== 'object' || value === null) return DEFAULT_PUSH_SETTINGS
  const stored = value as Partial<Record<keyof PushSettings, unknown>>
  const one = <T,>(known: readonly T[], given: unknown, otherwise: T): T =>
    known.includes(given as T) ? (given as T) : otherwise
  const octave =
    typeof stored.octave === 'number' && Number.isInteger(stored.octave)
      ? Math.max(PUSH_OCTAVE_MIN, Math.min(PUSH_OCTAVE_MAX, stored.octave))
      : DEFAULT_PUSH_SETTINGS.octave
  return {
    pads: one(PUSH_PAD_MODES, stored.pads, DEFAULT_PUSH_SETTINGS.pads),
    page: one(PUSH_PAGES, stored.page, DEFAULT_PUSH_SETTINGS.page),
    layout: one(PUSH_LAYOUTS, stored.layout, DEFAULT_PUSH_SETTINGS.layout),
    octave,
    accent: stored.accent === true,
  }
}

// The display ---------------------------------------------------------------------

/** One of the labels over an upper button or under a lower one. */
export interface PushScreenButton {
  label: string
  /** Drawn filled: the one chosen among its neighbours, or a switch that is on. */
  on?: boolean
  /** A CSS colour for the label's mark; the accent when left out. */
  color?: string
}

/** One of the eight columns under the encoders. */
export interface PushScreenCell {
  /** What the encoder above turns. */
  label: string
  value: string
  /** Where the value stands in its range, 0 to 1; null draws no bar. */
  bar: number | null
  /** Where the bar grows from: 0.5 for a pan, 0 otherwise. */
  from?: number
  /** A finger is on the encoder. */
  touched?: boolean
  color?: string
}

export interface PushScreen {
  /** What the columns are about: "Keys · Tape echo". */
  title: string
  /** The key, the transport and the like, at the right of the title. */
  status: string
  top: readonly (PushScreenButton | null)[]
  cells: readonly (PushScreenCell | null)[]
  bottom: readonly (PushScreenButton | null)[]
  /** Where the playhead is in the loop, 0 to 1; null while it is stopped at the start. */
  progress: number | null
  /** Shown across the columns when there are none: "Audio is starting". */
  note?: string
}

export const PUSH_SCREEN_COLUMNS = 8

export function emptyColumns<T>(): (T | null)[] {
  return new Array<T | null>(PUSH_SCREEN_COLUMNS).fill(null)
}
