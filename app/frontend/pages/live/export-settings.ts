// What an export is asked for: the kind of file, its shape and its length.
// The choices are the browser's, kept from one export to the next; the piece
// does not hold them, since one piece is exported many ways. Pure.

import type { BounceShape } from '@/audio/bounce'
import { clampExportPasses } from '@/audio/passes'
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

/** How long the passes of an export are, without a one shot's tail. */
export function exportLengthSec(passes: number): number {
  return clampExportPasses(passes) * LOOP_LENGTH_SEC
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
