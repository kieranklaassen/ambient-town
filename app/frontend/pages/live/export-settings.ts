// What an export is asked for: the kind of file, its shape and its length.
// The choices are the browser's, kept from one export to the next; the piece
// does not hold them, since one piece is exported many ways. Pure.

import { loopComesRound, type BounceShape } from '@/audio/bounce'
import { clampExportPasses, maxExportPasses } from '@/audio/passes'
import { LOOP_LENGTH_SEC } from './timeline-model'

/** The files an export writes: the render as it is, a small one to pass on, or the two from one render. */
export type ExportFormat = 'wav' | 'mp3' | 'both'

export interface ExportSettings {
  format: ExportFormat
  shape: BounceShape
  /** How many passes of the loop the file holds. */
  passes: number
}

export const DEFAULT_EXPORT_SETTINGS: ExportSettings = { format: 'wav', shape: 'one-shot', passes: 1 }

export const EXPORT_FORMATS: readonly { value: ExportFormat; label: string }[] = [
  { value: 'wav', label: 'WAV' },
  { value: 'mp3', label: 'MP3' },
  { value: 'both', label: 'Both' },
]

export const EXPORT_SHAPES: readonly { value: BounceShape; label: string }[] = [
  { value: 'one-shot', label: 'One shot' },
  { value: 'loop', label: 'Loop' },
]

export function isExportFormat(value: unknown): value is ExportFormat {
  return EXPORT_FORMATS.some((format) => format.value === value)
}

export function isExportShape(value: unknown): value is BounceShape {
  return EXPORT_SHAPES.some((shape) => shape.value === value)
}

/** The kinds of file a format writes, in the order they are written. */
export function formatFiles(format: ExportFormat): ('wav' | 'mp3')[] {
  return format === 'both' ? ['wav', 'mp3'] : [format]
}

/** The one kind of file an upload sends: where an export writes both, the WAV, since the MP3 is a copy of it. */
export function uploadFormat(format: ExportFormat): 'wav' | 'mp3' {
  return format === 'mp3' ? 'mp3' : 'wav'
}

/** How long the passes of an export are, without a one shot's tail. */
export function exportLengthSec(passes: number): number {
  return clampExportPasses(passes) * LOOP_LENGTH_SEC
}

/**
 * With Realign on, the sounds' lanes slide apart and a loop only repeats as
 * the piece does when it ends where they are all back at their starts. This
 * is the fewest passes that takes: `undefined` when every lane is the
 * field's length (any number of passes comes round), null when they do not
 * meet within what an export holds.
 */
export function passesToComeRound(
  laneSecs: readonly number[],
  passSec: number = LOOP_LENGTH_SEC,
): number | null | undefined {
  if (laneSecs.every((laneSec) => laneSec === passSec)) return undefined
  const most = maxExportPasses(passSec)
  for (let passes = 1; passes <= most; passes += 1) {
    if (loopComesRound(laneSecs, passes, passSec)) return passes
  }
  return null
}

/** Whether a loop of `passes` passes ends with the lanes together, given the fewest passes that takes. */
export function comesRoundAt(passes: number, comesRound: number | null | undefined): boolean {
  return comesRound === undefined || (comesRound !== null && passes % comesRound === 0)
}

const CHOICES_KEY = 'ambient-live.export'

interface ChoiceStorage {
  getItem(key: string): string | null
  setItem(key: string, value: string): void
}

/** The format and shape the last export was set to, in this browser; the defaults where nothing is kept. */
export function readStoredExportChoices(
  storage: ChoiceStorage | null,
): Pick<ExportSettings, 'format' | 'shape'> {
  const { format, shape } = DEFAULT_EXPORT_SETTINGS
  try {
    const kept = storage?.getItem(CHOICES_KEY)
    if (kept == null) return { format, shape }
    const read = JSON.parse(kept) as { format?: unknown; shape?: unknown } | null
    return {
      format: isExportFormat(read?.format) ? read.format : format,
      shape: isExportShape(read?.shape) ? read.shape : shape,
    }
  } catch {
    return { format, shape }
  }
}

export function storeExportChoices(
  storage: ChoiceStorage | null,
  choices: Pick<ExportSettings, 'format' | 'shape'>,
): void {
  try {
    storage?.setItem(CHOICES_KEY, JSON.stringify({ format: choices.format, shape: choices.shape }))
  } catch {
    // Storage that cannot be written (a private window): the panel keeps its choices for the session.
  }
}
