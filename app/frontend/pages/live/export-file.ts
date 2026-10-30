// What the page does with a finished export: names its files, hands them to
// the browser as downloads, and says in a line what was written.

import { levelDb, overLossyCeiling } from '@/audio/loudness'
import { fadeInFor, type ExportSettings } from './export-settings'

/** What the header shows after an export: the file that was written, or why none was. */
export interface ExportNote {
  kind: 'done' | 'error'
  text: string
}

/** One file an export wrote. The bytes stay with it, so it can be saved again or sent somewhere else. */
export interface ExportFile {
  format: 'wav' | 'mp3'
  name: string
  blob: Blob
  /**
   * How far under the render this file was turned down, dB: an MP3 written
   * afterwards from an export's WAV, where that stands closer to full scale
   * than an MP3 is held (`mp3OfExport`). Left out of a file that is the
   * render as it is.
   */
  heldDb?: number
}

/** A finished export: its files, and what was measured of the sound in them. */
export interface ExportResult {
  files: ExportFile[]
  settings: ExportSettings
  /** Length of the sound: a one shot's with its tail, a loop's to the loop's edge. */
  durationSec: number
  /** How many layers of the field came in one after another; 0 unless the file comes in by layer. */
  fadeInLayers: number
  /** Highest sample, linear; above 1 the file clips. */
  peak: number
  /** The highest the wave goes between samples, linear. */
  truePeak: number
  /** Loudness of the whole file, LUFS; -Infinity when too quiet to measure. */
  integratedLufs: number
  /** The sound as a drawn wave: 120 heights from 0 to 100, the loudest part at 100 (`audio/envelope.ts`). */
  wave: number[]
  /**
   * How far the Master limiter's Auto gain turned the whole file up, in dB;
   * null when it is off (or the limiter is off, or not last on the master).
   */
  autoGainDb: number | null
  /** How long the export took, from the press to the files. */
  tookMs: number
  at: Date
  /**
   * The sounds of the piece that are silent in the files because they have
   * no audio here, and why, in one line; null when none is.
   */
  silentNote: string | null
  /**
   * Where the files hold only what an effect takes away, because its Listen
   * switch was on, in one line (`listen-note.ts`); null when it was nowhere.
   */
  listenNote: string | null
}

export const EXPORT_MIME = { wav: 'audio/wav', mp3: 'audio/mpeg' } as const

/** One file of an export with what was measured of its sound: what is uploaded or published. */
export interface RenderedFile {
  blob: Blob
  name: string
  durationSec: number
  /** Highest sample of the render, linear; above 1 the file clips. */
  peak: number
  /** The render as a drawn wave, as its export measured it: what a published piece is shown with. */
  wave: number[]
}

export function renderedFile(
  result: Pick<ExportResult, 'durationSec' | 'peak' | 'wave'>,
  file: ExportFile,
): RenderedFile {
  return { blob: file.blob, name: file.name, durationSec: result.durationSec, peak: result.peak, wave: result.wave }
}

/** The file of one kind an export wrote, with what was measured of its sound; null when it wrote none of that kind. */
export function exportedFile(
  result: Pick<ExportResult, 'files' | 'durationSec' | 'peak' | 'wave'>,
  format: 'wav' | 'mp3',
): RenderedFile | null {
  const file = result.files.find((each) => each.format === format)
  return file ? renderedFile(result, file) : null
}

const pad = (value: number): string => String(value).padStart(2, '0')

/** `2026-10-01`, in the clock the person is looking at. */
export function localDay(at: Date): string {
  return `${at.getFullYear()}-${pad(at.getMonth() + 1)}-${pad(at.getDate())}`
}

/** `ambient-town-2026-10-01-1454`: what a file made at this minute is called, before what kind it is. */
function fileStem(at: Date): string {
  return `ambient-town-${localDay(at)}-${pad(at.getHours())}${pad(at.getMinutes())}`
}

/** `ambient-town-2026-10-01-1454.wav`, in the clock the person is looking at. */
export function exportFileName(at: Date, format: 'wav' | 'mp3' = 'wav'): string {
  return `${fileStem(at)}.${format}`
}

/** The WAV's name; see `exportFileName`. */
export function bounceFileName(at: Date): string {
  return exportFileName(at, 'wav')
}

/** `ambient-town-2026-10-01-1454-cover.jpg`: named as an export made at the same minute is. */
export function coverFileName(at: Date): string {
  return `${fileStem(at)}-cover.jpg`
}

/** Seconds as `m:ss`. */
export function formatDuration(sec: number): string {
  const whole = Math.max(0, Math.round(sec))
  return `${Math.floor(whole / 60)}:${pad(whole % 60)}`
}

/** A file's size the way a file browser prints it: `812 KB`, `17.3 MB`. */
export function formatFileSize(bytes: number): string {
  if (bytes < 1000) return `${bytes} B`
  if (bytes < 999_500) return `${Math.round(bytes / 1000)} KB`
  const mb = bytes / 1_000_000
  return `${mb < 99.95 ? mb.toFixed(1) : Math.round(mb)} MB`
}

/** How long something took: `0.8 s`, `12 s`, `2:05`. */
export function formatTook(ms: number): string {
  const sec = Math.max(0, ms) / 1000
  if (sec < 9.95) return `${sec.toFixed(1)} s`
  if (sec < 59.5) return `${Math.round(sec)} s`
  return formatDuration(sec)
}

/** A level in dB with its sign, one decimal: `-3.1 dB`, `+0.4 dB`. */
export function formatDb(db: number): string {
  if (!Number.isFinite(db)) return '-∞ dB'
  const rounded = Math.round(db * 10) / 10
  return `${rounded > 0 ? '+' : ''}${rounded.toFixed(1)} dB`
}

/** Loudness as a meter prints it: `-16.3 LUFS`. */
export function formatLufs(lufs: number): string {
  return Number.isFinite(lufs) ? `${lufs.toFixed(1)} LUFS` : 'too quiet to measure'
}

/** How far the loudest sample is over full scale, in dB; 0 when the file does not clip. */
export function overFullScaleDb(peak: number): number {
  return peak > 1 ? 20 * Math.log10(peak) : 0
}

/**
 * What is wrong with a file's level, if anything, and what to do about it.
 * A file over full scale clips in any format. An MP3 is also told when its
 * peaks are within a decibel of full scale: encoding moves them, and what
 * goes over is clipped by whatever plays the file. A piece held at that
 * decibel by the master's limiter is not told, and where the limiter's Auto
 * gain sets the file's level the export holds an MP3 there itself
 * (`ceilingDb` in export-job.ts). Neither is an MP3 written afterwards from
 * the export's WAV, which is turned down to that decibel as it is written.
 */
export function levelWarning(
  result: Pick<ExportResult, 'peak' | 'truePeak' | 'files'>,
): string | null {
  const over = overFullScaleDb(result.peak)
  if (over > 0) return `Clips by ${over.toFixed(1)} dB: lower the master and export again.`
  const mp3 = result.files.find((file) => file.format === 'mp3')
  if (mp3 && overLossyCeiling(result.truePeak * 10 ** (-(mp3.heldDb ?? 0) / 20))) {
    return `Peaks reach ${formatDb(levelDb(result.truePeak))}: the MP3 may clip. Lower the master a little.`
  }
  return null
}

/**
 * What is not as it should be in a written file, if anything, in one line:
 * its level (`levelWarning`), the sounds that are silent in it, and where it
 * holds only what an effect takes away.
 */
export function exportWarning(
  result: Pick<ExportResult, 'peak' | 'truePeak' | 'files' | 'silentNote' | 'listenNote'>,
): string | null {
  const said = [levelWarning(result), result.silentNote, result.listenNote].filter((line) => line !== null)
  return said.length > 0 ? said.join(' ') : null
}

/** A finished export in plain numbers, for whoever asks without looking at the panel. */
export interface ExportSummary {
  files: { name: string; bytes: number }[]
  lengthSec: number
  /** Loudness of the whole file, LUFS; null when too quiet to measure. */
  loudnessLufs: number | null
  /** The highest the wave goes between samples, dB below full scale; null for silence. */
  truePeakDb: number | null
  /** How far the Master limiter's Auto gain turned the whole file up, dB; left out when it is off. */
  autoGainDb?: number
  /**
   * What is wrong with the level, which sounds are silent in the file, and where it holds only
   * what an effect with Listen on takes away, if anything; see `exportWarning`.
   */
  warning: string | null
  tookSec: number
  /**
   * How the file comes in, when it does not start as the piece does: as one
   * fade or layer by layer, over how many seconds, and by layer how many
   * layers of the field came in one after another.
   */
  fadeIn?: { how: 'whole' | 'layers'; sec: number; layers?: number }
}

const tenth = (value: number): number => Math.round(value * 10) / 10

export function summarizeExport(result: ExportResult): ExportSummary {
  const peakDb = levelDb(result.truePeak)
  // A loop has no fade in, whatever the panel keeps for the other shapes.
  const how = fadeInFor(result.settings)
  return {
    files: result.files.map((file) => ({ name: file.name, bytes: file.blob.size })),
    lengthSec: tenth(result.durationSec),
    loudnessLufs: Number.isFinite(result.integratedLufs) ? tenth(result.integratedLufs) : null,
    truePeakDb: Number.isFinite(peakDb) ? tenth(peakDb) : null,
    ...(typeof result.autoGainDb === 'number' ? { autoGainDb: tenth(result.autoGainDb) } : {}),
    warning: exportWarning(result),
    tookSec: tenth(result.tookMs / 1000),
    ...(how === 'whole' || how === 'layers'
      ? {
          fadeIn: {
            how,
            sec: tenth(result.settings.fadeInSec),
            ...(how === 'layers' ? { layers: result.fadeInLayers } : {}),
          },
        }
      : {}),
  }
}

function fileList(names: readonly string[]): string {
  return names.length <= 1 ? (names[0] ?? '') : `${names.slice(0, -1).join(', ')} and ${names[names.length - 1]}`
}

/** The line for a written export; a file that clips says by how much, since the fix is the master fader. */
export function exportDoneNote(
  files: readonly Pick<ExportFile, 'name'>[] | string,
  result: Pick<ExportResult, 'durationSec' | 'peak'>,
): ExportNote {
  const names = typeof files === 'string' ? files : fileList(files.map((file) => file.name))
  const over = overFullScaleDb(result.peak)
  const clipped = over > 0 ? `, clips by ${over.toFixed(1)} dB: lower the master` : ''
  return { kind: 'done', text: `Saved ${names} (${formatDuration(result.durationSec)}${clipped})` }
}

/** How long the download's URL is kept; the browser has taken the bytes long before. */
const REVOKE_AFTER_MS = 60_000

/** Hands `blob` to the browser as a download called `name`. */
export function saveBlob(blob: Blob, name: string): void {
  const url = URL.createObjectURL(blob)
  const link = document.createElement('a')
  link.href = url
  link.download = name
  link.rel = 'noopener'
  link.hidden = true
  document.body.append(link)
  link.click()
  link.remove()
  setTimeout(() => URL.revokeObjectURL(url), REVOKE_AFTER_MS)
}

/** Hands `bytes` to the browser as a download called `name`. */
export function saveFile(bytes: ArrayBuffer, name: string, type: string): void {
  saveBlob(new Blob([bytes], { type }), name)
}

/** Hands the cover to the browser as a download, and says what the file is called. Throws what `coverJpeg` throws. */
export async function saveCover(coverJpeg: () => Promise<Blob>): Promise<string> {
  const name = coverFileName(new Date())
  saveBlob(await coverJpeg(), name)
  return name
}
