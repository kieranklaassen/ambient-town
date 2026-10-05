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

/**
 * The mark the saved arrangement was written with (`storeArrangement`), or
 * null when it has none. A link to someone else's piece is kept only while the
 * piece beside it carries the link's mark: a page from before pieces were
 * shared writes the piece without one, and what it wrote is not that piece.
 */
export function readStoredMark(storage: StorageLike | null): string | null {
  try {
    const saved = JSON.parse(storage?.getItem(ARRANGEMENT_STORAGE_KEY) ?? 'null') as { mark?: unknown } | null
    return typeof saved?.mark === 'string' ? saved.mark : null
  } catch {
    return null
  }
}

/**
 * The score without what its hosted plug-ins hold besides their knobs. A
 * plug-in's state is as large as the plug-in makes it (a sampler's can run to
 * megabytes), and the browser's storage is small.
 */
export function withoutPluginStates(value: unknown): unknown {
  if (Array.isArray(value)) return value.map(withoutPluginStates)
  if (typeof value !== 'object' || value === null) return value
  const entries = Object.entries(value)
  // A device as a score declares it: the one thing with a `deviceId`.
  const device = typeof (value as { deviceId?: unknown }).deviceId === 'string'
  return Object.fromEntries(
    entries
      .filter(([key]) => !(device && key === 'state'))
      .map(([key, inner]) => [key, withoutPluginStates(inner)]),
  )
}

/**
 * Writes the arrangement (the document serialised by `Arrangement.serialize`).
 * When the browser refuses it whole, it is written once more without the
 * plug-ins' own states, so one large plug-in does not cost the save of
 * everything else: its knobs are still in it. False when the browser refused
 * that too. `mark` is the mark of the link to someone else's piece, while the
 * piece on the field is one (`SessionLink.mark`): it is written beside the
 * piece, for `readStoredMark`.
 */
export function storeArrangement(
  storage: StorageLike | null,
  serialized: string,
  savedAt: Date = new Date(),
  mark: string | null = null,
): boolean {
  if (!storage) return false
  // The document serialises indented, for reading and diffing; the store gets it compact.
  const score = JSON.parse(serialized) as unknown
  const write = (saved: unknown): boolean => {
    try {
      storage.setItem(
        ARRANGEMENT_STORAGE_KEY,
        JSON.stringify({
          version: ARRANGEMENT_SAVE_VERSION,
          savedAt: savedAt.toISOString(),
          ...(mark === null ? {} : { mark }),
          score: saved,
        }),
      )
      return true
    } catch {
      // Storage full or blocked.
      return false
    }
  }
  if (write(score)) return true
  const lighter = withoutPluginStates(score)
  if (JSON.stringify(lighter).length === JSON.stringify(score).length) return false
  if (!write(lighter)) return false
  console.warn(
    'Ambient Town: the arrangement did not fit in the browser\u2019s storage with what its plug-ins hold, so it was saved with their knobs only.',
  )
  return true
}

export function backUpArrangement(storage: StorageLike | null, text: string): void {
  try {
    storage?.setItem(ARRANGEMENT_BACKUP_KEY, text)
  } catch {
    // No room for the copy; nothing more to do.
  }
}
