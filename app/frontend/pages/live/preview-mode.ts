import type { StorageLike } from '@kieranklaassen/live-mix'

// Preview mode: with it on, a click on a row of the browser plays the row as
// well as picking it. It is the person's own setting, kept like the colour
// scheme, and on until they turn it off.

export const DEFAULT_PREVIEW_MODE = true
export const PREVIEW_MODE_STORAGE_KEY = 'ambient-live.preview-mode'

export function readStoredPreviewMode(storage: StorageLike | null): boolean {
  try {
    const stored = storage?.getItem(PREVIEW_MODE_STORAGE_KEY)
    return stored === 'on' ? true : stored === 'off' ? false : DEFAULT_PREVIEW_MODE
  } catch {
    return DEFAULT_PREVIEW_MODE
  }
}

export function storePreviewMode(storage: StorageLike | null, on: boolean): void {
  try {
    storage?.setItem(PREVIEW_MODE_STORAGE_KEY, on ? 'on' : 'off')
  } catch {
    // Storage full or blocked: the setting holds for this visit only.
  }
}
