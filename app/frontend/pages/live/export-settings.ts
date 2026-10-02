// What an export is asked for: the kind of file, its shape, how it comes in
// and its length.
// The choices are the browser's, kept from one export to the next; the piece
// does not hold them, since one piece is exported many ways. Pure.

import { BOUNCE_FADE_SEC, clampFadeSec, loopComesRound, type BounceShape } from '@/audio/bounce'
import { FADE_IN_SEC, clampFadeInSec, isFadeIn, type FadeIn } from '@/audio/fade-in'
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
  /** How the file comes in: as the piece is, the whole of it on one fade, or layer by layer. A loop has none. */
  fadeIn: FadeIn
  /** How long coming in takes, in seconds. Kept while the fade in is off. */
  fadeInSec: number
}

export const DEFAULT_EXPORT_SETTINGS: ExportSettings = {
  format: 'wav',
  shape: 'one-shot',
  passes: 1,
  fadeSec: BOUNCE_FADE_SEC,
  fadeIn: 'off',
  fadeInSec: FADE_IN_SEC,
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

export const EXPORT_FADE_INS: readonly { value: FadeIn; label: string }[] = [
  { value: 'off', label: 'Off' },
  { value: 'whole', label: 'Whole piece' },
  { value: 'layers', label: 'By layer' },
]

/** How far the fade's − and + move it: a fade is set in seconds and heard in fives. */
export const FADE_STEP_SEC = 5

/** The fade one step shorter or longer, on the fives: 12 goes down to 10 and up to 15. `clamp` is the fade's own bounds. */
export function steppedFadeSec(
  fadeSec: number,
  direction: -1 | 1,
  clamp: (sec: number) => number = clampFadeSec,
): number {
  const on = fadeSec / FADE_STEP_SEC
  const next = direction < 0 ? Math.ceil(on) - 1 : Math.floor(on) + 1
  return clamp(next * FADE_STEP_SEC)
}

/** A fade in's seconds one step shorter or longer. */
export function steppedFadeInSec(fadeInSec: number, direction: -1 | 1): number {
  return steppedFadeSec(fadeInSec, direction, clampFadeInSec)
}

/** The fade in an export of this shape gets: a loop starts where its end leaves off, so it has none. */
export function fadeInFor(settings: Pick<ExportSettings, 'shape' | 'fadeIn'>): FadeIn {
  return settings.shape === 'loop' ? 'off' : settings.fadeIn
}

/** How long coming in takes in an export of these passes: never longer than they are. */
export function fadeInSecFor(settings: Pick<ExportSettings, 'passes' | 'fadeInSec'>): number {
  return Math.min(settings.fadeInSec, exportLengthSec(settings.passes))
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
export type ExportChoices = Omit<ExportSettings, 'passes'>

/** The format, shape and fades the last export was set to, in this browser; the defaults where nothing is kept. */
export function readStoredExportChoices(storage: ChoiceStorage | null): ExportChoices {
  const { passes: _passes, ...defaults } = DEFAULT_EXPORT_SETTINGS
  try {
    const kept = storage?.getItem(CHOICES_KEY)
    if (kept == null) return defaults
    const read = JSON.parse(kept) as Partial<Record<keyof ExportChoices, unknown>> | null
    return {
      format: isExportFormat(read?.format) ? read.format : defaults.format,
      shape: isExportShape(read?.shape) ? read.shape : defaults.shape,
      fadeSec: typeof read?.fadeSec === 'number' ? clampFadeSec(read.fadeSec) : defaults.fadeSec,
      fadeIn: isFadeIn(read?.fadeIn) ? read.fadeIn : defaults.fadeIn,
      fadeInSec:
        typeof read?.fadeInSec === 'number' ? clampFadeInSec(read.fadeInSec) : defaults.fadeInSec,
    }
  } catch {
    return defaults
  }
}

export function storeExportChoices(storage: ChoiceStorage | null, choices: ExportChoices): void {
  try {
    storage?.setItem(
      CHOICES_KEY,
      JSON.stringify({
        format: choices.format,
        shape: choices.shape,
        fadeSec: choices.fadeSec,
        fadeIn: choices.fadeIn,
        fadeInSec: choices.fadeInSec,
      }),
    )
  } catch {
    // Storage that cannot be written (a private window): the panel keeps its choices for the session.
  }
}
