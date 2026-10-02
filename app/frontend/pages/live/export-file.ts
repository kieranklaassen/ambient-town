// What the page does with a finished bounce: names it, hands it to the
// browser as a download, and says in a line what was written.

import type { Bounce } from '@/audio/bounce'

/** The piece rendered to a file. Export saves it and Upload sends it: there is one way of rendering. */
export interface RenderedFile {
  bytes: ArrayBuffer
  name: string
  /** Its media type, `audio/wav`. */
  type: string
  durationSec: number
  /** Highest sample in the file, linear; above 1 the file clips. */
  peak: number
}

/** What the header shows after an export: the file that was written, or why none was. */
export interface ExportNote {
  kind: 'done' | 'error'
  text: string
}

const pad = (value: number): string => String(value).padStart(2, '0')

/** `ambient-town-2026-10-01-1454.wav`, in the clock the person is looking at. */
export function bounceFileName(at: Date): string {
  const day = `${at.getFullYear()}-${pad(at.getMonth() + 1)}-${pad(at.getDate())}`
  return `ambient-town-${day}-${pad(at.getHours())}${pad(at.getMinutes())}.wav`
}

/** Seconds as `m:ss`. */
export function formatDuration(sec: number): string {
  const whole = Math.max(0, Math.round(sec))
  return `${Math.floor(whole / 60)}:${pad(whole % 60)}`
}

/** How far the loudest sample is over full scale, in dB; 0 when the file does not clip. */
export function overFullScaleDb(peak: number): number {
  return peak > 1 ? 20 * Math.log10(peak) : 0
}

/** The line for a written file; a file that clips says by how much, since the fix is the master fader. */
export function exportDoneNote(name: string, result: Pick<Bounce, 'durationSec' | 'peak'>): ExportNote {
  const over = overFullScaleDb(result.peak)
  const clipped = over > 0 ? `, clips by ${over.toFixed(1)} dB: lower the master` : ''
  return { kind: 'done', text: `Saved ${name} (${formatDuration(result.durationSec)}${clipped})` }
}

/** How long the download's URL is kept; the browser has taken the bytes long before. */
const REVOKE_AFTER_MS = 60_000

/** Hands `bytes` to the browser as a download called `name`. */
export function saveFile(bytes: ArrayBuffer, name: string, type: string): void {
  const url = URL.createObjectURL(new Blob([bytes], { type }))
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
