// The arrangement saved in the browser: the score document as JSON under one
// key, written a moment after every change and read back when the page opens.
// It works the same in the Rails app and in the standalone build.

import { parseScore, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import { isArrangementScore } from '@/audio/arrangement-score'

export const ARRANGEMENT_STORAGE_KEY = 'ambient-live.arrangement'
/** Where a save that could not be read or played is set aside before it is written over. */
export const ARRANGEMENT_BACKUP_KEY = 'ambient-live.arrangement.backup'
export const ARRANGEMENT_SAVE_VERSION = 1
/** How long after the last change the save is written. */
export const SAVE_DELAY_MS = 400

export type SaveState = 'saved' | 'saving' | 'failed'

/** The saved arrangement, or null when there is none or it cannot be read. */
export function readStoredArrangement(storage: StorageLike | null): Score | null {
  let raw: string | null | undefined
  try {
    raw = storage?.getItem(ARRANGEMENT_STORAGE_KEY)
  } catch {
    return null
  }
  if (!raw) return null
  try {
    const saved = JSON.parse(raw) as { version?: unknown; score?: unknown } | null
    if (saved?.version !== ARRANGEMENT_SAVE_VERSION) throw new Error('unknown save version')
    const score = parseScore(saved.score as string | object)
    if (!isArrangementScore(score)) throw new Error('not an arrangement')
    return score
  } catch {
    // Written by a newer build, or damaged: the next save would replace it, so keep a copy.
    backUpArrangement(storage, raw)
    return null
  }
}

/** Writes the arrangement (the document serialised by `Arrangement.serialize`). False when the browser refused. */
export function storeArrangement(
  storage: StorageLike | null,
  serialized: string,
  savedAt: Date = new Date(),
): boolean {
  if (!storage) return false
  try {
    storage.setItem(
      ARRANGEMENT_STORAGE_KEY,
      // The document serialises indented, for reading and diffing; the store gets it compact.
      JSON.stringify({
        version: ARRANGEMENT_SAVE_VERSION,
        savedAt: savedAt.toISOString(),
        score: JSON.parse(serialized) as unknown,
      }),
    )
    return true
  } catch {
    // Storage full or blocked.
    return false
  }
}

export function backUpArrangement(storage: StorageLike | null, text: string): void {
  try {
    storage?.setItem(ARRANGEMENT_BACKUP_KEY, text)
  } catch {
    // No room for the copy; nothing more to do.
  }
}
