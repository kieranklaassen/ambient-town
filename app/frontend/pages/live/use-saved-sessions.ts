import { useCallback, useEffect, useRef, useState } from 'react'

import { parseScore, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import type { Arrangement } from './arrangement'
import type { MadeLibrary } from './made-library'
import {
  ServerError,
  fetchTakes,
  isReadableSession,
  keepTakes,
  packSession,
  readSessionLink,
  sessionName,
  storeSessionLink,
  takesIn,
  takesNamedBy,
  unpackSession,
  type Account,
  type SavedSummary,
  type SessionLink,
  type SessionServer,
  type TakeShelf,
} from './saved-sessions'

/** What the session controls are waiting on, so they can say so and hold their buttons. */
export type SessionBusy = 'signing-in' | 'saving' | 'opening' | 'deleting' | null

interface UseSavedSessionsOptions {
  /** The Rails app; null in the static build, which can start a new session and nothing else here. */
  server: SessionServer | null
  /** Who the page was served to; null when signed out. */
  account: Account | null
  arrangement: Arrangement
  made: MadeLibrary
  /** The takes recorded in this browser: their audio goes to the account with a session that uses them. */
  takes: TakeShelf
  storage: StorageLike | null
  /**
   * Puts a score in place of the arrangement on the field, or an empty one
   * for null. Throws what to tell the person when it cannot (this browser
   * cannot play it, a take is being recorded); nothing has changed then.
   */
  swap: (score: Score | null) => void
  /** Before the arrangement is read for a save: whatever is still on its way into it (a plug-in's own state). */
  beforeSave?: () => Promise<void>
  /** Signed in or out: what the server hands the page (the library) is out of date. */
  onAccountChange?: () => void
}

export interface SavedSessions {
  /** There is a server to sign in to and save on. */
  available: boolean
  account: Account | null
  /** The account's saved sessions, latest first; empty while signed out. */
  sessions: readonly SavedSummary[]
  /** The saved session on the field, or null for one that has never been saved. */
  current: SessionLink | null
  /** Something on the field would be lost by opening another session or starting a new one. */
  unsaved: boolean
  busy: SessionBusy
  signIn: (email: string, password: string) => Promise<Account>
  signOut: () => Promise<void>
  refresh: () => Promise<readonly SavedSummary[]>
  /**
   * Saves the arrangement to the account: over the session on the field, or
   * as a new one when there is none or `copy` is set. `name` renames it.
   */
  save: (name?: string, options?: { copy?: boolean }) => Promise<SavedSummary>
  open: (id: number) => Promise<SavedSummary>
  remove: (id: number) => Promise<void>
  /** Clears the field, the instrument and the effects: an empty session, saved nowhere yet. Throws when it cannot right now. */
  startNew: () => void
}

/** True while the field holds something a person made: a stroke, a sound, or an edit that can be undone. */
function touched(arrangement: Arrangement): boolean {
  const { strokes, sounds, canUndo } = arrangement.snapshot
  return strokes.length > 0 || sounds.length > 0 || canUndo
}

/**
 * Signing in, and the sessions saved to the account. The arrangement on the
 * field stays where it always was, in this browser; this keeps track of which
 * saved session it belongs to and whether it has changed since.
 */
export function useSavedSessions({
  server,
  account: servedAccount,
  arrangement,
  made,
  takes,
  storage,
  swap,
  beforeSave,
  onAccountChange,
}: UseSavedSessionsOptions): SavedSessions {
  const [account, setAccount] = useState<Account | null>(servedAccount)
  const [sessions, setSessions] = useState<readonly SavedSummary[]>([])
  const [busy, setBusy] = useState<SessionBusy>(null)
  const [link, setLink] = useState<SessionLink | null>(() => (server ? readSessionLink(storage) : null))
  const linkRef = useRef(link)
  // The arrangement's edit mark when it last matched what the account has.
  // The page opens with nothing to undo, so that is mark 0, unless the session
  // had changes the last visit left unsaved: then nothing matches.
  const savedMarkRef = useRef<number>(link?.edited ? Number.NaN : 0)
  const [isTouched, setTouched] = useState(() => touched(arrangement))
  const swapRef = useRef(swap)
  swapRef.current = swap
  const beforeSaveRef = useRef(beforeSave)
  beforeSaveRef.current = beforeSave
  const onAccountChangeRef = useRef(onAccountChange)
  onAccountChangeRef.current = onAccountChange
  const takesRef = useRef(takes)
  takesRef.current = takes

  /** The one place the link changes: state, the ref the callbacks read, and storage. */
  const relink = useCallback(
    (next: SessionLink | null) => {
      linkRef.current = next
      setLink(next)
      storeSessionLink(storage, next)
    },
    [storage],
  )

  /** The arrangement as it stands is what the account has (or, with no link, is a fresh start). */
  const markSaved = useCallback(
    (mark: number) => {
      savedMarkRef.current = mark
      const current = linkRef.current
      const edited = arrangement.editMark !== mark
      if (current && current.edited !== edited) relink({ ...current, edited })
    },
    [arrangement, relink],
  )

  useEffect(
    () =>
      arrangement.onChange(() => {
        setTouched(touched(arrangement))
        const current = linkRef.current
        if (!current) return
        const edited = arrangement.editMark !== savedMarkRef.current
        if (current.edited !== edited) relink({ ...current, edited })
      }),
    [arrangement, relink],
  )

  // Whenever the server hands the page its props again, they say who is signed
  // in: after signing in or out here, and in development, where signing out
  // is followed by the server signing the owner straight back in.
  useEffect(() => {
    setAccount(servedAccount)
  }, [servedAccount])

  /** A request the server refused for want of a sign-in means the sign-in has lapsed. */
  const asking = useCallback(async <T,>(what: SessionBusy, ask: () => Promise<T>): Promise<T> => {
    // Reading the list holds nothing up.
    if (what !== null) setBusy(what)
    try {
      return await ask()
    } catch (error) {
      if (error instanceof ServerError && error.status === 401 && what !== 'signing-in') {
        setAccount(null)
        setSessions([])
      }
      throw error
    } finally {
      if (what !== null) setBusy(null)
    }
  }, [])

  const requireServer = useCallback((): SessionServer => {
    if (!server) throw new Error('This build has no server to save on: the session is kept in this browser.')
    return server
  }, [server])

  const refresh = useCallback(async () => {
    const listed = await asking(null, () => requireServer().list())
    setSessions(listed)
    return listed
  }, [asking, requireServer])

  const email = account?.email ?? null
  useEffect(() => {
    if (!server || email === null) {
      setSessions([])
      return
    }
    void refresh().catch(() => {
      // The list stays empty; opening the panel asks again and says why.
    })
  }, [server, email, refresh])

  const signIn = useCallback(
    async (address: string, password: string) => {
      const signedIn = await asking('signing-in', () => requireServer().signIn(address, password))
      setAccount(signedIn)
      onAccountChangeRef.current?.()
      return signedIn
    },
    [asking, requireServer],
  )

  const signOut = useCallback(async () => {
    await asking(null, () => requireServer().signOut())
    setAccount(null)
    setSessions([])
    onAccountChangeRef.current?.()
  }, [asking, requireServer])

  const save = useCallback(
    async (name?: string, options: { copy?: boolean } = {}) => {
      const target = requireServer()
      const current = linkRef.current
      const wanted = sessionName(name ?? current?.name ?? '')
      if (!wanted) throw new Error('Give the session a name to save it under.')
      return asking('saving', async () => {
        await beforeSaveRef.current?.()
        // Read together: edits made while the requests are out are not in it.
        const mark = arrangement.editMark
        const serialized = arrangement.serialize()
        // The audio of its takes goes first: the session is saved once the account has it.
        const kept = await keepTakes(target, takesRef.current, takesIn(parseScore(serialized), made))
        const packed = packSession(serialized, made, kept)
        const over = options.copy || !current ? undefined : current.id
        let saved: SavedSummary
        try {
          saved = await target.save({ ...(over === undefined ? {} : { id: over }), name: wanted, ...packed })
        } catch (error) {
          // Deleted from the account meanwhile (in another browser): it is saved afresh.
          if (!(error instanceof ServerError && error.status === 404 && over !== undefined)) throw error
          saved = await target.save({ name: wanted, ...packed })
        }
        relink({ id: saved.id, name: saved.name, edited: false })
        markSaved(mark)
        setSessions((listed) => [saved, ...listed.filter((entry) => entry.id !== saved.id)])
        return saved
      })
    },
    [arrangement, asking, made, markSaved, relink, requireServer],
  )

  const open = useCallback(
    async (id: number) => {
      const target = requireServer()
      return asking('opening', async () => {
        const saved = await target.open(id)
        if (!isReadableSession(saved)) {
          throw new Error('This saved session cannot be read by this version of the app.')
        }
        // Its takes come first: the strokes that use them have something to play.
        const moved = await fetchTakes(target, takesRef.current, saved.takes, takesNamedBy(saved))
        const score = unpackSession(saved, made, moved)
        swapRef.current(score)
        relink({ id: saved.id, name: saved.name, edited: false })
        markSaved(arrangement.editMark)
        return { id: saved.id, name: saved.name, updatedAt: saved.updatedAt }
      })
    },
    [arrangement, asking, made, markSaved, relink, requireServer],
  )

  const remove = useCallback(
    async (id: number) => {
      const target = requireServer()
      await asking('deleting', async () => {
        try {
          await target.remove(id)
        } catch (error) {
          // Already gone is what was asked for.
          if (!(error instanceof ServerError && error.status === 404)) throw error
        }
      })
      setSessions((listed) => listed.filter((entry) => entry.id !== id))
      // What is on the field stays; it is no longer a saved session.
      if (linkRef.current?.id === id) relink(null)
    },
    [asking, relink, requireServer],
  )

  const startNew = useCallback(() => {
    swapRef.current(null)
    relink(null)
    savedMarkRef.current = arrangement.editMark
  }, [arrangement, relink])

  return {
    available: server !== null,
    account,
    sessions,
    current: link,
    unsaved: link ? link.edited : isTouched,
    busy,
    signIn,
    signOut,
    refresh,
    save,
    open,
    remove,
    startNew,
  }
}
