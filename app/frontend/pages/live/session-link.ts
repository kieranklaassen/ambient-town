// Which saved session is on the field: the link from the arrangement there to
// where it was opened from or last saved to, a session in the account, a file
// on disk, or both. The arrangement itself is kept in this browser under a key
// of its own (arrangement-storage.ts). The link is kept beside it under
// another, so that a page that opens again knows which saved session it
// holds, whether it has changed since, and under which account it was linked.
//
// A piece may be someone else's, shared with that account. Its link says
// whose, and has a mark that the piece the browser keeps carries too: the two
// keys are written apart, and the mark is what says they still go together.
//
// Nothing here asks the server anything and there is no React in it: the hook
// that keeps the link as the piece is saved and opened is use-saved-sessions.ts.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { readStoredMark } from './arrangement-storage'
import type { SavedSummary, SessionServer } from './saved-sessions'
import type { NewerSave } from './saved-sessions-contract'

export const SESSION_LINK_KEY = 'ambient-live.session'

/**
 * Where the arrangement on the field was opened from or last saved to: a
 * session in the account, a file on disk, or both. One that has been saved to
 * neither has no link.
 */
export interface SessionLink {
  /** The saved session in the account; null when it is in none. */
  id: number | null
  /** The file on disk, where the app can find a file again by its path (the desktop app); null otherwise. */
  file: string | null
  name: string
  /** Changed since it was last saved there (the browser has the changes either way). */
  edited: boolean
  /** The account's revision of it that the field was opened from or last saved as; null when it is in no account or the server does not count. */
  revision: number | null
  /** Its file has a save the account does not: the account could not be reached then, and gets it at the next chance. */
  behind: boolean
  /** The opaque id of the account it was opened or saved under (`Account.id`); null for a link made before links said, or under a server that names none. */
  account: string | null
  /** Set when the piece is someone else's, shared with that account: `by` is the name of the person whose piece it is. Null for an own piece. */
  shared: { by: string } | null
  /**
   * What a shared link is told apart by from an older one to the same piece:
   * a value it is given each time a shared piece's content takes the field,
   * and that the piece kept in the browser carries too (`storeArrangement`).
   * Null for an own piece.
   */
  mark: string | null
}

/**
 * A link as storage keeps it. A build from before pieces were shared reads
 * `id` and `revision` at the top and would save over, or afresh, whatever it
 * found there. So a link to someone else's piece is kept with both null and
 * the two inside `shared`, which that build does not read: to it the piece is
 * on its file alone, or saved nowhere.
 */
export interface KeptSessionLink extends Omit<SessionLink, 'shared'> {
  shared: { id: number; revision: number | null; by: string } | null
}

/** The link as it goes into storage: wherever one is kept, it is kept in this form. */
export function keptSessionLink(link: SessionLink): KeptSessionLink {
  if (link.shared === null || link.id === null) return { ...link, shared: null }
  return { ...link, id: null, revision: null, shared: { id: link.id, revision: link.revision, by: link.shared.by } }
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

/** The link in what was kept of one, as it was parsed; null for what is none. */
export function sessionLinkOf(saved: unknown): SessionLink | null {
  if (!isRecord(saved) || typeof saved.name !== 'string') return null
  // Someone else's piece is named inside `shared`, and an own one at the top.
  const shared = isRecord(saved.shared) && typeof saved.shared.id === 'number' ? saved.shared : null
  const { id, revision } = shared ?? saved
  const file = typeof saved.file === 'string' && saved.file !== '' ? saved.file : null
  if (typeof id !== 'number' && file === null) return null
  const inAccount = typeof id === 'number'
  return {
    id: inAccount ? id : null,
    file,
    name: saved.name,
    edited: saved.edited === true,
    revision: inAccount && typeof revision === 'number' ? revision : null,
    behind: inAccount && saved.behind === true,
    account: typeof saved.account === 'string' ? saved.account : null,
    shared: shared ? { by: typeof shared.by === 'string' ? shared.by : '' } : null,
    mark: typeof saved.mark === 'string' ? saved.mark : null,
  }
}

export function readSessionLink(storage: StorageLike | null): SessionLink | null {
  try {
    return sessionLinkOf(JSON.parse(storage?.getItem(SESSION_LINK_KEY) ?? 'null'))
  } catch {
    return null
  }
}

export function storeSessionLink(storage: StorageLike | null, link: SessionLink | null): void {
  try {
    if (link) storage?.setItem(SESSION_LINK_KEY, JSON.stringify(keptSessionLink(link)))
    else storage?.removeItem(SESSION_LINK_KEY)
  } catch {
    // Storage blocked: the link lasts as long as the page.
  }
}

/** A value no other link has: what ties a link to someone else's piece to the piece the browser keeps beside it. */
export function newMark(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') return crypto.randomUUID()
  return Array.from({ length: 32 }, () => Math.floor(Math.random() * 16).toString(16)).join('')
}

/** What a link to a file alone says of the account: the piece is in none. */
export const IN_NO_ACCOUNT = { account: null, shared: null, mark: null } as const

/** The link once its piece is in no account: still on its file where it has one, and changed since; otherwise none. */
export function cutLink(link: SessionLink): SessionLink | null {
  if (link.file === null) return null
  return { ...link, id: null, revision: null, behind: false, edited: true, ...IN_NO_ACCOUNT }
}

/**
 * The link the browser kept, as the page takes it up. One to someone else's
 * piece is that piece's only while the piece kept beside it carries the
 * link's mark. A page from before pieces were shared read no such link, and
 * wrote the piece without a mark: what it left on the field is not the piece
 * the link names, and must never be saved over it. Nor is a piece that
 * carries a mark the one a link to a session of the account's own names:
 * such a piece is written with none, so this one is someone else's, kept
 * there by a page that was closed between the two being written, or by
 * another tab of the browser. The link is cut then, and the field stays as a
 * piece saved nowhere in the account.
 */
export function keptLink(storage: StorageLike | null): SessionLink | null {
  const kept = readSessionLink(storage)
  if (!kept || kept.id === null) return kept
  const mark = readStoredMark(storage)
  if (kept.shared ? kept.mark !== null && mark === kept.mark : mark === null) return kept
  const cut = cutLink(kept)
  storeSessionLink(storage, cut)
  return cut
}

/** The server a piece is asked of. Someone else's piece keeps its audio with its owner, so that goes through the piece. */
export function serverFor(server: SessionServer, piece: Pick<SessionLink, 'id' | 'shared'> | null): SessionServer {
  return piece?.shared && piece.id !== null ? server.forPiece(piece.id) : server
}

/**
 * What a newer save in the account asks. A save by another person is never
 * one that loses nothing to open: there is one copy for everyone, and theirs
 * went over the one the field started from. On someone else's piece a saver
 * the server cannot name is another person too: such a save went in under a
 * build that takes a piece's saves from its owner alone.
 */
export function newerSave(theirs: SavedSummary, mine: boolean, shared: boolean): NewerSave {
  const by = theirs.savedBy
  if (by?.you === true || (!by && !shared)) return { theirs, mine }
  return { theirs, mine: true, savedBy: { name: by?.name ?? null } }
}
