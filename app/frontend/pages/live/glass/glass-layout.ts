// Which keys there are on a glass of this size, and what each is called. Pure: the surface draws them
// and the fingers are read on them (`GlassFingers`).

import { type GlassKeys, glassKeys } from '@kieranklaassen/live-mix'

import { NOTE_NAMES, SCALES, type ScaleLock, inScale, snapToScale } from '@/audio/play-tools'

import { GLASS_ROWS_MAX, type GlassPrefs } from './glass-prefs'

/** No key is smaller than this either way: a fingertip finds it. */
export const KEY_MIN_PX = 44
/** How wide a key is drawn where there is room, by layout: a scale has fewer keys, so each has more of it. */
const KEY_PX = { scale: 78, semitones: 58, ribbon: 46 } as const
/** The same on a narrow glass, a phone's: more keys, still over the least. */
const KEY_NARROW_PX = { scale: 50, semitones: 46, ribbon: 44 } as const
const NARROW_PX = 560
/** How tall a row is where nothing says how many there are. */
const ROW_PX = 84
const ROWS_BY_ITSELF = 4
/** A kit's lowest pad, where its drums begin. */
const KIT_LOWEST = 36
/** The root the glass starts on is the one from G2 up to F♯3. */
const LOWEST = 43
/** A glass with many keys starts an octave lower, so what lies under two hands is in the middle of what can be played. */
const MIDDLE = 66
const TOP_NOTE = 127

export interface GlassKey {
  row: number
  column: number
  note: number
  /** What the key is called where it carries a name; null for one that is left plain. */
  name: string | null
  root: boolean
  /** Outside the piece's scale: drawn back. */
  outside: boolean
  /** No instrument has this note: nothing is there to press. */
  none: boolean
}

export interface GlassSheet {
  keys: GlassKeys
  columns: number
  rows: number
  /** The most rows this height has room for. */
  rowsMost: number
  /** From the lowest row up, each from the left. */
  all: readonly GlassKey[]
}

export interface GlassSize {
  width: number
  height: number
}

export interface GlassPiece {
  scale: ScaleLock
  /** Every note is snapped to the scale before it sounds. */
  locked: boolean
  /** The keys are drums: no scale and no root. */
  kit: boolean
  /** A bass is played: the keys lie an octave lower. */
  low?: boolean
}

const count = (px: number, each: number) => Math.max(1, Math.floor(px / each))
const pitchClass = (note: number) => ((note % 12) + 12) % 12

/** A note's name with its octave, middle C being C4. */
export const glassNoteName = (note: number): string => `${NOTE_NAMES[pitchClass(note)]}${Math.floor(note / 12) - 1}`

export function glassSheet({ width, height }: GlassSize, prefs: Pick<GlassPrefs, 'layout' | 'octave' | 'rows'>, piece: GlassPiece): GlassSheet {
  const { scale, kit, low = false } = piece
  // A kit has no scale to lay its drums by.
  const layout = kit && prefs.layout === 'scale' ? 'semitones' : prefs.layout
  const columns = Math.min(count(width, KEY_MIN_PX), Math.max(1, Math.round(width / (width < NARROW_PX ? KEY_NARROW_PX : KEY_PX)[layout])))
  const rowsMost = layout === 'ribbon' ? 1 : Math.min(GLASS_ROWS_MAX, count(height, KEY_MIN_PX))
  const rows = Math.min(rowsMost, prefs.rows ?? Math.min(ROWS_BY_ITSELF, Math.max(1, Math.round(height / ROW_PX))))
  const from = (lowest: number) =>
    glassKeys({
      columns,
      rows,
      lowest,
      ...(layout === 'scale' ? { root: scale.root, steps: SCALES.find(({ id }) => id === scale.scale)?.steps ?? [] } : {}),
    })
  let start = kit ? KIT_LOWEST : LOWEST + pitchClass(scale.root - LOWEST)
  if (!kit && low) start -= 12
  if (!kit && (start + from(start).noteAt(rows - 1, columns - 1)) / 2 > MIDDLE - (low ? 12 : 0)) start -= 12
  const laid = from(start + 12 * prefs.octave)
  // With every note snapped to the scale, a finger that slides hears the notes the keys would play.
  const keys: GlassKeys =
    piece.locked && !kit && layout !== 'scale' ? { ...laid, noteAt: (row, column) => snapToScale(laid.noteAt(row, column), scale) } : laid
  const all: GlassKey[] = []
  for (let row = 0; row < rows; row += 1) {
    for (let column = 0; column < columns; column += 1) {
      const note = laid.noteAt(row, column)
      const none = note < 0 || note > TOP_NOTE
      const outside = !kit && !inScale(note, scale)
      const root = !kit && pitchClass(note) === pitchClass(scale.root)
      const name = none || outside ? null : root || kit ? glassNoteName(note) : NOTE_NAMES[pitchClass(note)]
      all.push({ row, column, note, name, root, outside, none })
    }
  }
  return { keys, columns, rows, rowsMost, all }
}
