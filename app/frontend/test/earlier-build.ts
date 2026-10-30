// The build that was live before a piece could be shared (commit ac4b41c),
// where it reads and writes what a page keeps in the browser: its functions as
// they were shipped, copied here and never changed. A page of that build can
// run again on what this one stored (a tab left open, or the site's code
// rolled back), so the tests hand it this build's stored forms, and hand this
// build what it writes.

// What is imported here is in this build word for word what it was in that
// one: the score's parser, the two guards, the copy that is set aside and the
// score without its plug-ins' states. One that changes is copied in as it was.
import { parseScore, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import { isArrangementScore } from '@/audio/arrangement-score'
import { backUpArrangement, withoutPluginStates } from '@/pages/live/arrangement-storage'
import { isRecord } from '@/pages/live/saved-sessions'

// The key and the version that build stores the arrangement under, written
// out: read from this build, they would move with it, and a page of that
// build would be tested against a key or a version it never knew.
const ARRANGEMENT_STORAGE_KEY = 'ambient-live.arrangement'
const ARRANGEMENT_SAVE_VERSION = 1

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

/** What that build does when it has looked at the account's list for the session on the field. */
export type EarlierLook =
  /** Nothing: the list does not have the session, or does not count saves. */
  | 'nothing'
  /** The link takes the listed revision, and is in step from there. */
  | 'in step'
  /** Its question about a newer save goes, and with it the panel that asks. */
  | 'settled'
  /** The question goes, and the save the account was not given goes to it again, from the link's revision. */
  | 'push again'
  /** It asks which of the two stays. */
  | 'newer'
  /** It opens the account's copy by itself. */
  | 'pull'

/**
 * What `look` of `use-saved-sessions.ts` decides, as it was (lines 843 to 876
 * there): from the session's row in the list and the link the page holds.
 * `theirs` is that row, of which that build reads the `revision` and nothing
 * the list has gained since. `mayPull` is set for the look at sign-in and when
 * the page starts, and not for the one when the window is back at the front.
 * What a save or an open that follows from it answers is not decided here.
 */
export function earlierLook(
  link: EarlierSessionLink,
  theirs: { revision: number | null } | undefined,
  mayPull = false,
): EarlierLook {
  if (!theirs || theirs.revision === null) return 'nothing'
  if (link.revision === null) return 'in step'
  if (theirs.revision <= link.revision) {
    if (!link.behind || link.edited) return 'settled'
    return 'push again'
  }
  const mine = link.edited || link.behind
  if (mine || !mayPull) return 'newer'
  return 'pull'
}
