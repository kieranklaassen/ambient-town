import type { StorageLike } from '@kieranklaassen/live-mix'

// The preview volume: how loud the browser's previews are, beside the piece.
// It turns what a row sounds like while it is being chosen up or down, a
// sample as much as a preset, a chain or an effect, and nothing of the piece.
// It is the person's own setting, kept like Preview mode and the colour
// scheme, and not saved with a piece.

/** Where the fader rests: a preview as loud as it was made. */
export const DEFAULT_PREVIEW_VOLUME_DB = 0
/** The fader's travel, a mixer strip's: at the foot a preview is silent. */
export const PREVIEW_VOLUME_MIN_DB = -60
export const PREVIEW_VOLUME_MAX_DB = 6
export const PREVIEW_VOLUME_STORAGE_KEY = 'ambient-live.preview-volume'

/** A level inside the fader's travel, to a tenth of a dB; anything that is no number is where the fader rests. */
export function clampPreviewVolume(db: number): number {
  if (!Number.isFinite(db)) return DEFAULT_PREVIEW_VOLUME_DB
  return Math.round(Math.min(Math.max(db, PREVIEW_VOLUME_MIN_DB), PREVIEW_VOLUME_MAX_DB) * 10) / 10
}

/** What the engine multiplies a preview by: nothing at the fader's foot. */
export function previewVolumeGain(db: number): number {
  const at = clampPreviewVolume(db)
  return at <= PREVIEW_VOLUME_MIN_DB ? 0 : 10 ** (at / 20)
}

/** How the level reads beside the fader, as a mixer strip's does: "0.0 dB", "−12.5 dB", "+3.0 dB", and "−∞ dB" at the foot. */
export function previewVolumeText(db: number): string {
  const at = clampPreviewVolume(db)
  if (at <= PREVIEW_VOLUME_MIN_DB) return '−∞ dB'
  return `${at < 0 ? '−' : at > 0 ? '+' : ''}${Math.abs(at).toFixed(1)} dB`
}

export function readStoredPreviewVolume(storage: StorageLike | null): number {
  try {
    const stored = storage?.getItem(PREVIEW_VOLUME_STORAGE_KEY)
    // Nothing stored, or something this did not store: an empty string would read as 0 by chance, a word as no number.
    if (stored == null || stored.trim() === '') return DEFAULT_PREVIEW_VOLUME_DB
    return clampPreviewVolume(Number(stored))
  } catch {
    return DEFAULT_PREVIEW_VOLUME_DB
  }
}

export function storePreviewVolume(storage: StorageLike | null, db: number): void {
  try {
    storage?.setItem(PREVIEW_VOLUME_STORAGE_KEY, String(clampPreviewVolume(db)))
  } catch {
    // Storage full or blocked: the setting holds for this visit only.
  }
}
