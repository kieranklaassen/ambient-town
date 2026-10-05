// The build that was live before a piece could be shared, where it reads and
// writes what a page keeps in the browser: its functions as they were shipped,
// copied here and never changed. A page of that build can run again on what
// this one stored (a tab left open, or the site's code rolled back), so the
// tests hand it this build's stored forms, and hand this build what it writes.

import { parseScore, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import { isArrangementScore } from '@/audio/arrangement-score'
import {
  ARRANGEMENT_SAVE_VERSION,
  ARRANGEMENT_STORAGE_KEY,
  backUpArrangement,
  withoutPluginStates,
} from '@/pages/live/arrangement-storage'
import { isRecord } from '@/pages/live/saved-sessions'

/** `SessionLink` as that build has it. */
export interface EarlierSessionLink {
  id: number | null
  file: string | null
  name: string
  edited: boolean
  revision: number | null
  behind: boolean
}

/** `sessionLinkOf` of `saved-sessions.ts` as it was. */
export function earlierSessionLinkOf(saved: unknown): EarlierSessionLink | null {
  if (!isRecord(saved) || typeof saved.name !== 'string') return null
  const id = typeof saved.id === 'number' ? saved.id : null
  const file = typeof saved.file === 'string' && saved.file !== '' ? saved.file : null
  if (id === null && file === null) return null
  return {
    id,
    file,
    name: saved.name,
    edited: saved.edited === true,
    revision: id !== null && typeof saved.revision === 'number' ? saved.revision : null,
    behind: id !== null && saved.behind === true,
  }
}

/** `readStoredArrangement` of `arrangement-storage.ts` as it was. */
export function earlierReadStoredArrangement(storage: StorageLike | null): Score | null {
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
    backUpArrangement(storage, raw)
    return null
  }
}

/** `storeArrangement` of `arrangement-storage.ts` as it was. */
export function earlierStoreArrangement(
  storage: StorageLike | null,
  serialized: string,
  savedAt: Date = new Date(),
): boolean {
  if (!storage) return false
  const score = JSON.parse(serialized) as unknown
  const write = (saved: unknown): boolean => {
    try {
      storage.setItem(
        ARRANGEMENT_STORAGE_KEY,
        JSON.stringify({
          version: ARRANGEMENT_SAVE_VERSION,
          savedAt: savedAt.toISOString(),
          score: saved,
        }),
      )
      return true
    } catch {
      return false
    }
  }
  if (write(score)) return true
  const lighter = withoutPluginStates(score)
  if (JSON.stringify(lighter).length === JSON.stringify(score).length) return false
  return write(lighter)
}
