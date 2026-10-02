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
  takesForFile,
  takesFromFile,
  takesIn,
  takesNamedBy,
  unpackSession,
  type Account,
  type SavedSummary,
  type SessionLink,
  type SessionServer,
  type TakeShelf,
} from './saved-sessions'
import {
  adoptSoundFiles,
  browserSoundFiles,
  readSoundFiles,
  soundFilesIn,
  type SoundFileHost,
} from './session-audio-files'
import { packSessionFile, readSessionFile } from './session-file'
import type { RecentFile, SessionFiles } from './session-files'

/** What the session controls are waiting on, so they can say so and hold their buttons. */
export type SessionBusy = 'signing-in' | 'saving' | 'opening' | 'deleting' | null

/** A session file that was written or opened: its name, where it is when the app can say, and its size. */
export interface SessionFile {
  name: string
  /** The file's path in the desktop app; null in a browser, where it is a copy the session does not stay on. */
  path: string | null
  bytes: number
}

/** What a session that has never been saved is called, in the file it is first saved to. */
const UNTITLED = 'Untitled'

interface UseSavedSessionsOptions {
  /** The Rails app; null in the static build and the desktop app, which keep sessions in files. */
  server: SessionServer | null
  /** Where a session is written as a file and read from one; null where there is nowhere to. */
  files?: SessionFiles | null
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
  /**
   * The audio files of Local and Library sounds, which a session file carries:
   * where each is listed now, how one is fetched, and how one is decoded when
   * a file brings it. What is left out is as a browser does it by itself
   * (`browserSoundFiles`).
   */
  soundFiles?: Partial<SoundFileHost>
}

export interface SavedSessions {
  /** There is a server to sign in to and save on. */
  available: boolean
  account: Account | null
  /** The account's saved sessions, latest first; empty while signed out. */
  sessions: readonly SavedSummary[]
  /** Where the session on the field is saved, in the account, a file or both; null for one that has never been saved. */
  current: SessionLink | null
  /** Sessions can be saved to a file and opened from one here; `keepsPaths` where a file is saved over again by itself. */
  files: { keepsPaths: boolean } | null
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
  /**
   * Writes the session to a file: over its own, or to one the person picks
   * when it has none or `as` is set, and it is on that file from then on.
   * Null when they cancel. In a browser every save asks, and the session
   * stays where it was: the file is a copy.
   */
  saveFile: (options?: { as?: boolean }) => Promise<SessionFile | null>
  /**
   * Opens a session from the file at `path` (one saved or opened here
   * before), or from one the person picks. Null when they cancel.
   */
  openFile: (path?: string) => Promise<SessionFile | null>
  /** The files saved or opened lately that are still there, latest first; none in a browser. */
  recentFiles: readonly RecentFile[]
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
  files = null,
  account: servedAccount,
  arrangement,
  made,
  takes,
  storage,
  swap,
  beforeSave,
  onAccountChange,
  soundFiles,
}: UseSavedSessionsOptions): SavedSessions {
  const [account, setAccount] = useState<Account | null>(servedAccount)
  const [sessions, setSessions] = useState<readonly SavedSummary[]>([])
  const [busy, setBusy] = useState<SessionBusy>(null)
  const [link, setLink] = useState<SessionLink | null>(() => {
    const kept = readSessionLink(storage)
    if (!kept) return null
    // A link to what this build cannot reach is none: an account with no server, a file with no way to it.
    const id = server ? kept.id : null
    const file = files?.keepsPaths ? kept.file : null
    return id === null && file === null ? null : { ...kept, id, file }
  })
  const linkRef = useRef(link)
  // The arrangement's edit mark when it last matched what was saved, or when
  // it was put on the field. The page opens with nothing to undo, so that is
  // mark 0, unless the session had changes the last visit left unsaved, or
  // has never been saved at all: then nothing matches.
  const savedMarkRef = useRef<number>(link && !link.edited ? 0 : Number.NaN)
  // With no link: the field holds something that was neither opened nor started just now.
  const loose = useCallback(
    () => touched(arrangement) && arrangement.editMark !== savedMarkRef.current,
    [arrangement],
  )
  const [isLoose, setLoose] = useState(loose)
  const swapRef = useRef(swap)
  swapRef.current = swap
  const beforeSaveRef = useRef(beforeSave)
  beforeSaveRef.current = beforeSave
  const onAccountChangeRef = useRef(onAccountChange)
  onAccountChangeRef.current = onAccountChange
  const takesRef = useRef(takes)
  takesRef.current = takes
  const soundFilesRef = useRef(soundFiles)
  soundFilesRef.current = soundFiles

  /** The one place the link changes: state, the ref the callbacks read, and storage. */
  const relink = useCallback(
    (next: SessionLink | null) => {
      linkRef.current = next
      setLink(next)
      storeSessionLink(storage, next)
    },
    [storage],
  )

  /** The arrangement as it stands is what was saved (or, with no link, is a fresh start). */
  const markSaved = useCallback(
    (mark: number) => {
      savedMarkRef.current = mark
      setLoose(loose())
      const current = linkRef.current
      const edited = arrangement.editMark !== mark
      if (current && current.edited !== edited) relink({ ...current, edited })
    },
    [arrangement, loose, relink],
  )

  useEffect(
    () =>
      arrangement.onChange(() => {
        setLoose(loose())
        const current = linkRef.current
        if (!current) return
        const edited = arrangement.editMark !== savedMarkRef.current
        if (current.edited !== edited) relink({ ...current, edited })
      }),
    [arrangement, loose, relink],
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
        const over = options.copy || current?.id == null ? undefined : current.id
        let saved: SavedSummary
        try {
          saved = await target.save({ ...(over === undefined ? {} : { id: over }), name: wanted, ...packed })
        } catch (error) {
          // Deleted from the account meanwhile (in another browser): it is saved afresh.
          if (!(error instanceof ServerError && error.status === 404 && over !== undefined)) throw error
          saved = await target.save({ name: wanted, ...packed })
        }
        // A copy is a session of its own; the file, if it has one, stays the first one's.
        relink({ id: saved.id, file: options.copy ? null : (current?.file ?? null), name: saved.name, edited: false })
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
        relink({ id: saved.id, file: null, name: saved.name, edited: false })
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
      // What is on the field stays; it is no longer a session of the account, though its file is still its file.
      const current = linkRef.current
      if (current?.id !== id) return
      if (current.file !== null) return relink({ ...current, id: null })
      relink(null)
      // Saved nowhere now: what is on the field would be lost.
      savedMarkRef.current = Number.NaN
      setLoose(loose())
    },
    [asking, loose, relink, requireServer],
  )

  // The files saved or opened lately, as the shell last listed them.
  const [recentFiles, setRecentFiles] = useState<readonly RecentFile[]>([])
  const readRecent = useCallback(() => {
    void files?.recent().then(setRecentFiles, () => {})
  }, [files])
  useEffect(readRecent, [readRecent])

  const requireFiles = useCallback((): SessionFiles => {
    if (!files) throw new Error('This build cannot save a session to a file: it is kept in this browser.')
    return files
  }, [files])

  const saveFile = useCallback(
    async ({ as = false }: { as?: boolean } = {}): Promise<SessionFile | null> => {
      const target = requireFiles()
      const current = linkRef.current
      return asking('saving', async () => {
        await beforeSaveRef.current?.()
        // Read together: edits made while the file is written are not in it.
        const mark = arrangement.editMark
        const serialized = arrangement.serialize()
        // The audio of its takes goes into the file with it.
        const bundle = takesForFile()
        const kept = await keepTakes(bundle.server, takesRef.current, takesIn(parseScore(serialized), made))
        // So do the audio files of its Local and Library sounds, as they are.
        const carried = await readSoundFiles(soundFilesIn(parseScore(serialized), made), {
          ...browserSoundFiles,
          ...soundFilesRef.current,
        })
        const name = current?.name ?? UNTITLED
        const bytes = await packSessionFile(
          { name, ...packSession(serialized, made, kept), files: carried },
          bundle.audio,
        )
        const written = await target.save({ path: as ? null : (current?.file ?? null), name, bytes })
        if (!written) return null
        readRecent()
        if (written.path !== null) {
          // The session is on this file from here on, under the file's name; Save As leaves the account's copy behind.
          relink({ id: as ? null : (current?.id ?? null), file: written.path, name: written.name, edited: false })
          markSaved(mark)
        }
        return { name: written.name, path: written.path, bytes: bytes.length }
      })
    },
    [arrangement, asking, made, markSaved, readRecent, relink, requireFiles],
  )

  const openFile = useCallback(
    async (path?: string): Promise<SessionFile | null> => {
      // The dialog is the person's for as long as they like: nothing is held until there is a file to read.
      const picked = await requireFiles().open(path)
      if (!picked) return null
      return asking('opening', async () => {
        const file = await readSessionFile(picked.bytes)
        if (!isReadableSession(file)) {
          throw new Error('This session file cannot be read by this version of the app.')
        }
        // Its takes come first: the strokes that use them have something to play.
        const moved = await fetchTakes(takesFromFile(file), takesRef.current, file.takes, takesNamedBy(file))
        // The audio files it carries are kept here as takes, and its strokes of those sounds go to them.
        const decode = soundFilesRef.current?.decode ?? browserSoundFiles.decode
        const brought = await adoptSoundFiles(file, takesRef.current, decode, moved)
        const score = unpackSession(brought, made, brought.moved)
        swapRef.current(score)
        // In a browser the file was only where it came from: the session is on none.
        relink(picked.path === null ? null : { id: null, file: picked.path, name: picked.name, edited: false })
        markSaved(arrangement.editMark)
        readRecent()
        return { name: picked.name, path: picked.path, bytes: picked.bytes.length }
      })
    },
    [arrangement, asking, made, markSaved, readRecent, relink, requireFiles],
  )


  const startNew = useCallback(() => {
    swapRef.current(null)
    relink(null)
    markSaved(arrangement.editMark)
  }, [arrangement, markSaved, relink])

  return {
    available: server !== null,
    account,
    sessions,
    current: link,
    files: files ? { keepsPaths: files.keepsPaths } : null,
    unsaved: link ? link.edited : isLoose,
    busy,
    signIn,
    signOut,
    refresh,
    save,
    open,
    remove,
    saveFile,
    openFile,
    recentFiles,
    startNew,
  }
}
