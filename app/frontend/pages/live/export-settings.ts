// What an export is asked for: the kind of file, its shape and its length.
// The choices are the browser's, kept from one export to the next; the piece
// does not hold them, since one piece is exported many ways. Pure.

import { BOUNCE_FADE_SEC, clampFadeSec, loopComesRound, type BounceShape } from '@/audio/bounce'
import { clampExportPasses, maxExportPasses } from '@/audio/passes'
import { LOOP_LENGTH_SEC } from './timeline-model'

/** The files an export writes: the render as it is, a small one to pass on, or the two from one render. */
export type ExportFormat = 'wav' | 'mp3' | 'both'

export interface ExportSettings {
  format: ExportFormat
  shape: BounceShape
  /** How many passes of the loop the file holds. */
  passes: number
  /** How long a fade-out's fade is, in seconds. Kept while another shape is chosen, which has no fade. */
  fadeSec: number
}

export const DEFAULT_EXPORT_SETTINGS: ExportSettings = {
  format: 'wav',
  shape: 'one-shot',
  passes: 1,
  fadeSec: BOUNCE_FADE_SEC,
}

export const EXPORT_FORMATS: readonly { value: ExportFormat; label: string }[] = [
  { value: 'wav', label: 'WAV' },
  { value: 'mp3', label: 'MP3' },
  { value: 'both', label: 'Both' },
]

export const EXPORT_SHAPES: readonly { value: BounceShape; label: string }[] = [
  { value: 'one-shot', label: 'One shot' },
  { value: 'loop', label: 'Loop' },
  { value: 'fade-out', label: 'Fade out' },
]

/** How far the fade's − and + move it: a fade is set in seconds and heard in fives. */
export const FADE_STEP_SEC = 5

/** The fade one step shorter or longer, on the fives: 12 goes down to 10 and up to 15. */
export function steppedFadeSec(fadeSec: number, direction: -1 | 1): number {
  const on = fadeSec / FADE_STEP_SEC
  const next = direction < 0 ? Math.ceil(on) - 1 : Math.floor(on) + 1
  return clampFadeSec(next * FADE_STEP_SEC)
}

/** A shape in running text: `one shot`, `loop`, `fade out`. */
export function exportShapeWords(shape: BounceShape): string {
  return (EXPORT_SHAPES.find((each) => each.value === shape)?.label ?? shape).toLowerCase()
}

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

/** How long the passes of an export are, without a one shot's tail or a fade-out's fade. */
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

/** What an export is set to besides its passes, which are kept on their own (`audio/passes.ts`). */
export type ExportChoices = Pick<ExportSettings, 'format' | 'shape' | 'fadeSec'>

/** The format, shape and fade the last export was set to, in this browser; the defaults where nothing is kept. */
export function readStoredExportChoices(storage: ChoiceStorage | null): ExportChoices {
  const { format, shape, fadeSec } = DEFAULT_EXPORT_SETTINGS
  try {
    const kept = storage?.getItem(CHOICES_KEY)
    if (kept == null) return { format, shape, fadeSec }
    const read = JSON.parse(kept) as { format?: unknown; shape?: unknown; fadeSec?: unknown } | null
    return {
      format: isExportFormat(read?.format) ? read.format : format,
      shape: isExportShape(read?.shape) ? read.shape : shape,
      fadeSec: typeof read?.fadeSec === 'number' ? clampFadeSec(read.fadeSec) : fadeSec,
    }
  } catch {
    return { format, shape, fadeSec }
  }
}

export function storeExportChoices(storage: ChoiceStorage | null, choices: ExportChoices): void {
  try {
    storage?.setItem(
      CHOICES_KEY,
      JSON.stringify({ format: choices.format, shape: choices.shape, fadeSec: choices.fadeSec }),
    )
  } catch {
    // Storage that cannot be written (a private window): the panel keeps its choices for the session.
  }
}
