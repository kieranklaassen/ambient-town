import { useCallback, useEffect, useMemo, useRef, useState } from 'react'

import { parseScore, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import type { Arrangement } from './arrangement'
import type { MadeLibrary } from './made-library'
import {
  ServerError,
  SessionConflict,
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
  carriedBefore,
  fetchSoundFiles,
  isSavedSoundFile,
  keepSoundFiles,
  readSoundFiles,
  soundFilesIn,
  soundsWithoutFile,
  unreadSoundsNote,
  type CarriedSoundFile,
  type SilentSound,
  type SoundFileHost,
  type SoundToCarry,
} from './session-audio-files'
import { packSessionFile, readSessionFile } from './session-file'
import type { RecentFile, SessionFiles } from './session-files'
import { switchedOffLine } from './station-words'
import type { ReadableValue } from './value-store'

/** What the session controls are waiting on, so they can say so and hold their buttons. */
export type SessionBusy = 'signing-in' | 'saving' | 'opening' | 'deleting' | null

/** A session file that was written or opened: its name, where it is when the app can say, and its size. */
export interface SessionFile {
  name: string
  /** The file's path in the desktop app; null in a browser, where it is a copy the session does not stay on. */
  path: string | null
  bytes: number
  /**
   * How it went with the account, for a session that is kept there too:
   * `saved` when the account has this save, `behind` when it could not be
   * given it (`note` says why; it gets it at the next chance), `newer` when
   * the account's copy was saved from somewhere else meanwhile and the person
   * has to choose. Absent for a session that is in no account.
   */
  account?: 'saved' | 'behind' | 'newer'
  /** Something the person should be told: why the account lacks a save, or which carried sounds are silent where a file was opened. */
  note?: string
}

/** A saved session opened from the account. */
export type OpenedSession = SavedSummary & {
  /** Which of the sounds it carries are silent here, and why. */
  note?: string
}

/** The audio files an earlier copy of the session has: its own file, or what the account sent. */
interface EarlierCopy {
  files: readonly unknown[]
  soundFile(uid: string): ArrayBuffer | null
}

/** The audio files a save is to carry: the sounds that have one, and what could be read of them. */
interface Carried {
  sounds: readonly SoundToCarry[]
  read: readonly CarriedSoundFile[]
}

/**
 * The account's copy of the session on the field was saved from somewhere
 * else since this one was opened or last saved here.
 */
export interface NewerSave {
  /** The account's copy as it stands. */
  theirs: SavedSummary
  /** The session here has something that copy lacks: opening theirs loses it. */
  mine: boolean
  /**
   * The session here was never in the account, and the account has one of
   * its name: taken to be the same session, saved from another machine, for
   * the person to say which stays.
   */
  named?: boolean
}

/** What a session that has never been saved is called, in the file it is first saved to. */
const UNTITLED = 'Untitled'
/** What a save says when the session it was asked of has left the field before it could be read. */
const LEFT_BEFORE_SAVING = 'The session was not saved: another took its place on the field first.'
/** What a newer save that was coming by itself is refused with, when the session here has been changed meanwhile. */
const CHANGED_BEFORE_OPENING = 'The session here was changed before the newer save could take its place.'
/** What an open says when another session has taken the field since it was asked for. */
const LEFT_BEFORE_OPENING = 'The session was not opened: another took its place on the field first.'
/** No sound is silent: one list, so that saying so again changes nothing. */
const NO_SILENT_SOUNDS: readonly SilentSound[] = []
/** What the person is told of the sounds that could not be read. */
const silentSounds = (unread: readonly SilentSound[]): readonly SilentSound[] =>
  unread.length === 0 ? NO_SILENT_SOUNDS : unread.map(({ name, why }) => ({ name, why }))

interface UseSavedSessionsOptions {
  /** The account's server: the Rails app behind the page, or in the desktop app its shell's way to it; null in the static build. */
  server: SessionServer | null
  /** The server has answered at some time; false where it has not yet (the desktop app before it has seen its server). */
  reachable?: boolean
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
  /** The page's station, where it has one. */
  station?: SessionsStation | null
}

/** The marks a piece has beside what is in it: the saved session it belongs to, and whether it is as it was saved. */
export interface PieceMarks {
  link: SessionLink | null
  /** Nothing of it would be lost: it is as it was last saved or opened, or a start nobody has touched. */
  saved: boolean
}

/** What the page's station says to the saved sessions (`use-station.ts`). */
export interface SessionsStation {
  /**
   * True while the field holds a main station's piece: this station is a
   * remote. Nothing here reads or writes its saved sessions then, the link
   * stays as it is, and every session control is refused with the line that
   * names the main station. When it turns false this station's own piece is
   * back, and its marks are what they were.
   */
  follows: ReadableValue<boolean>
  /** The main station's name, for that line; null while it has none. */
  main: () => string | null
  /**
   * The marks of the piece this tab put aside when it became a remote, where
   * the page opened on that piece (`readOwnPiece` in `station/station.ts`);
   * null where it kept none.
   */
  own: PieceMarks | null
}

/** What the saved sessions tell the page's station. */
export interface SessionsForStation {
  /**
   * Resolves once nothing is out that could still change the piece or its
   * link: the look at the account made as the page opened, which may bring a
   * newer save, and any save, open or delete. The piece is put aside after it.
   */
  settled: () => Promise<void>
  /** The marks of the piece on the field as they stand. */
  marks: () => PieceMarks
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
  /**
   * The account's copy of the session on the field is not the one this
   * started from: someone saved it from another machine or browser. Null
   * while the two are in step.
   */
  newer: NewerSave | null
  /**
   * Looks at the account's copy of the session on the field. When the account
   * is only missing the last save to the file, it is given it. When the
   * account has a newer save and nothing here has changed, `pull` opens it
   * (and writes it to the session's file); otherwise `newer` says so and the
   * person chooses. Answers with what it did, or null for nothing.
   */
  sync: (options?: { pull?: boolean }) => Promise<'pulled' | 'pushed' | 'newer' | null>
  /** Answers `newer`: `theirs` opens the account's copy in place of this one, `mine` saves this one over it. */
  settle: (keep: 'theirs' | 'mine') => Promise<void>
  open: (id: number) => Promise<OpenedSession>
  /**
   * The sounds the last session opened here carries that could not be read,
   * each with why: their strokes are silent. Empty when there are none; a
   * save that lands, the next open or a new session empties it. The same
   * list as long as nothing of it changes, so an effect can wait on it.
   */
  silent: readonly SilentSound[]
  /** `silent` in one line, as an agent is told it. Null when there are none. */
  note: string | null
  remove: (id: number) => Promise<void>
  /**
   * Writes the session to a file: over its own, or to one the person picks
   * when it has none or `as` is set, and it is on that file from then on.
   * Null when they cancel. In a browser every save asks, and the session
   * stays where it was: the file is a copy. A session that is in the account
   * too goes there with the same press, and `account` puts one there that is
   * not yet.
   */
  saveFile: (options?: { as?: boolean; account?: boolean }) => Promise<SessionFile | null>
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

const messageFrom = (error: unknown): string => (error instanceof Error ? error.message : String(error))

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
  reachable = true,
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
  station = null,
}: UseSavedSessionsOptions): SavedSessions & SessionsForStation {
  const [account, setAccount] = useState<Account | null>(servedAccount)
  const [sessions, setSessions] = useState<readonly SavedSummary[]>([])
  const [busy, setBusy] = useState<SessionBusy>(null)
  // A page that opened on the piece its tab put aside as a remote has that piece's marks, which were put
  // aside with it: the link the browser keeps may be another tab's by now.
  const own = station?.own ?? null
  const [link, setLink] = useState<SessionLink | null>(() => {
    const kept = own ? own.link : readSessionLink(storage)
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
  // has never been saved at all: then nothing matches. A piece put aside says itself whether it matched.
  const savedMarkRef = useRef<number>((own ? own.saved : link && !link.edited) ? 0 : Number.NaN)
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
  const accountRef = useRef(account)
  accountRef.current = account
  const sessionsRef = useRef(sessions)
  sessionsRef.current = sessions
  const busyRef = useRef(busy)
  busyRef.current = busy
  const [newer, setNewer] = useState<NewerSave | null>(null)
  const [silent, setSilent] = useState<readonly SilentSound[]>(NO_SILENT_SOUNDS)
  const note = useMemo(() => unreadSoundsNote(silent), [silent])
  // Of the audio files the session last opened from the account came with, the ones that could
  // not be read here, as they came: the session's file is given them all the same.
  const unreadRef = useRef<EarlierCopy | null>(null)
  // Counts the sessions that have taken the field: a new one, one opened. A save that was out
  // while another came is not the save of what is on the field now.
  const fieldRef = useRef(0)
  // The save that is out, to the account or to the session's file, if one is.
  const savingRef = useRef<Promise<unknown> | null>(null)
  // The station is a remote: the piece on the field is a main station's, and none of this is about it.
  const follows = station?.follows ?? null
  const mainRef = useRef(station?.main)
  mainRef.current = station?.main
  /** Throws the line every session control is refused with while the station is a remote. */
  const requireOwnPiece = useCallback(() => {
    if (follows?.get()) throw new Error(switchedOffLine('session', mainRef.current?.() ?? null))
  }, [follows])
  // Whether this station's own piece was as it was saved when it was put aside.
  const asSavedRef = useRef(false)
  // Everything that is out and could still change the piece or its link: what `settled` waits for.
  const outRef = useRef(new Set<Promise<unknown>>())
  const out = useCallback(<T,>(asked: Promise<T>): Promise<T> => {
    outRef.current.add(asked)
    const done = () => void outRef.current.delete(asked)
    asked.then(done, done)
    return asked
  }, [])
  const settled = useCallback(async () => {
    while (outRef.current.size > 0) await Promise.allSettled([...outRef.current])
  }, [])
  const marks = useCallback(
    (): PieceMarks => ({ link: linkRef.current, saved: !touched(arrangement) || arrangement.editMark === savedMarkRef.current }),
    [arrangement],
  )
  // True while a session is put on the field from here: one opened, or a new one.
  const swappingRef = useRef(false)
  const swapIn = useCallback((score: Score | null) => {
    swappingRef.current = true
    try {
      swapRef.current(score)
    } finally {
      swappingRef.current = false
    }
  }, [])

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
        // A change to a main station's piece says nothing of this station's own.
        if (follows?.get()) return
        setLoose(loose())
        const current = linkRef.current
        if (!current) return
        const edited = arrangement.editMark !== savedMarkRef.current
        if (current.edited !== edited) relink({ ...current, edited })
      }),
    [arrangement, follows, loose, relink],
  )

  // Into control mode and out of it. Going in, the piece has just been put aside: whether it was as
  // it was saved is kept. Coming out, it is back on the field with a history of its own, so
  // the mark it is held against is taken anew, and the link, which nothing touched meanwhile, goes back
  // to the browser, where another tab may have written its own.
  useEffect(
    () =>
      follows?.subscribe(() => {
        if (follows.get()) {
          asSavedRef.current = arrangement.editMark === savedMarkRef.current
          // Another piece has the field: an open or a save still out is not of what is there now.
          fieldRef.current += 1
          return
        }
        savedMarkRef.current = asSavedRef.current ? arrangement.editMark : Number.NaN
        setLoose(loose())
        storeSessionLink(storage, linkRef.current)
      }),
    [arrangement, follows, loose, storage],
  )

  // Whenever the server hands the page its props again, they say who is signed
  // in: after signing in or out here, and in development, where signing out
  // is followed by the server signing the owner straight back in.
  useEffect(() => {
    setAccount(servedAccount)
  }, [servedAccount])

  /** A request the server refused for want of a sign-in means the sign-in has lapsed. */
  const asking = useCallback(
    <T,>(what: SessionBusy, ask: () => Promise<T>): Promise<T> => {
      const asked = (async () => {
        // Reading the list holds nothing up.
        if (what !== null) setBusy(what)
        try {
          return await ask()
        } catch (error) {
          if (error instanceof ServerError && error.status === 401 && what !== 'signing-in') {
            setAccount(null)
            setSessions([])
            setNewer(null)
          }
          throw error
        } finally {
          if (what !== null) setBusy(null)
        }
      })()
      return what === null ? asked : out(asked)
    },
    [out],
  )

  const requireServer = useCallback((): SessionServer => {
    if (!server) throw new Error('This build has no server to save on: the session is kept in this browser.')
    return server
  }, [server])

  const refresh = useCallback(async () => {
    const listed = await asking(null, () => requireServer().list())
    setSessions(listed)
    return listed
  }, [asking, requireServer])

  /** Signed out, by the person or by the server: the list goes, and so does any question about the account's copy. */
  const signedOut = useCallback(() => {
    setAccount(null)
    setSessions([])
    setNewer(null)
  }, [])

  /**
   * Puts what was read of the arrangement in the account: over the session
   * `id` names, which the server refuses when it has been saved from somewhere
   * else since `revision` (`newer` then says so), or as a new one.
   */
  /** The audio files of the Local and Library sounds a save needs, read as they are where they can be. */
  const readCarried = useCallback(
    async (serialized: string): Promise<Carried> => {
      const sounds = soundFilesIn(parseScore(serialized), made)
      return { sounds, read: await readSoundFiles(sounds, { ...browserSoundFiles, ...soundFilesRef.current }) }
    },
    [made],
  )

  const push = useCallback(
    async (
      target: SessionServer,
      serialized: string,
      name: string,
      {
        id,
        revision,
        carried,
        field = fieldRef.current,
      }: { id?: number; revision?: number | null; carried?: Carried; field?: number } = {},
    ): Promise<SavedSummary> => {
      // Which of two saves stays is asked of the session this save is of, and of no other: once
      // another has taken the field, neither the question nor its being settled is that one's.
      const onField = () => fieldRef.current === field
      // The audio of its takes goes first: the session is saved once the account has it.
      const kept = await keepTakes(target, takesRef.current, takesIn(parseScore(serialized), made))
      // So do the audio files of its Local and Library sounds, as they are. One that cannot be read
      // here now keeps the file the account's copy names for it.
      const { sounds, read } = carried ?? (await readCarried(serialized))
      const files = await keepSoundFiles(target, sounds, read, async () =>
        id === undefined ? [] : (await target.open(id)).files,
      )
      const packed = { ...packSession(serialized, made, kept), ...(files === null ? {} : { files }) }
      let saved: SavedSummary
      try {
        saved = await target.save({
          ...(id === undefined ? {} : { id, ...(revision == null ? {} : { revision }) }),
          name,
          ...packed,
        })
      } catch (error) {
        if (error instanceof SessionConflict && onField()) setNewer({ theirs: error.theirs, mine: true })
        // Deleted from the account meanwhile (in another browser): it is saved afresh.
        if (!(error instanceof ServerError && error.status === 404 && id !== undefined)) throw error
        saved = await target.save({ name, ...packed })
      }
      if (onField()) setNewer(null)
      setSessions((listed) => [saved, ...listed.filter((entry) => entry.id !== saved.id)])
      return saved
    },
    [made, readCarried],
  )

  /**
   * The audio files a save carries. A sound that cannot be read now (one from
   * a folder, after a restart, before the folder is opened again) keeps the
   * audio the session's file at `path` has for it: a save never takes out of
   * the session what only that file still has. `sent` is what the account
   * sent for such sounds, which comes before what the file had.
   */
  const carriedForFile = useCallback(
    async (serialized: string, path: string | null, sent: EarlierCopy | null = null): Promise<Carried> => {
      const carried = await readCarried(serialized)
      const { sounds } = carried
      let { read } = carried
      if (sent) read = [...read, ...carriedBefore(soundsWithoutFile(sounds, read), sent)]
      const missing = soundsWithoutFile(sounds, read)
      if (missing.length === 0 || path === null || !files) return { sounds, read }
      try {
        const earlier = await files.open(path)
        if (!earlier) return { sounds, read }
        return { sounds, read: [...read, ...carriedBefore(missing, await readSessionFile(earlier.bytes))] }
      } catch {
        // No file there any more, or not one that can be read: those sounds go without.
        return { sounds, read }
      }
    },
    [files, readCarried],
  )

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
    signedOut()
    onAccountChangeRef.current?.()
  }, [asking, requireServer, signedOut])

  const save = useCallback(
    async (name?: string, options: { copy?: boolean } = {}) => {
      requireOwnPiece()
      const target = requireServer()
      // Asked for again while a save is out (the key, pressed twice): it starts from what that
      // save leaves, or the account would take the first for a save from somewhere else.
      while (savingRef.current) await savingRef.current.catch(() => {})
      const current = linkRef.current
      const wanted = sessionName(name ?? current?.name ?? '')
      if (!wanted) throw new Error('Give the session a name to save it under.')
      const field = fieldRef.current
      const saving = asking('saving', async () => {
        await beforeSaveRef.current?.()
        // Another session took the field while that was waited for: what would be read now is not
        // the one this save was asked of, and would go over it.
        if (fieldRef.current !== field) throw new Error(LEFT_BEFORE_SAVING)
        // Read together: edits made while the requests are out are not in it.
        const mark = arrangement.editMark
        const serialized = arrangement.serialize()
        const over = options.copy || current?.id == null ? undefined : current.id
        // A sound that cannot be read here keeps the audio the session's own file has for it.
        const carried = await carriedForFile(serialized, current?.file ?? null)
        const saved = await push(target, serialized, wanted, { id: over, revision: current?.revision, carried, field })
        // Another session took the field while the request was out: the account has this save, and the field is not it.
        if (fieldRef.current !== field) return saved
        setSilent(NO_SILENT_SOUNDS)
        const file = options.copy ? null : (current?.file ?? null)
        if (file !== null && current) {
          // On a file too, which this did not write: the account has what is on the field, and the
          // session is as much changed since its file was written as it was.
          const now = linkRef.current ?? current
          relink({ ...now, id: saved.id, revision: saved.revision, behind: false })
          return saved
        }
        // A copy is a session of its own; the file, if it has one, stays the first one's.
        relink({ id: saved.id, file, name: saved.name, edited: false, revision: saved.revision, behind: false })
        markSaved(mark)
        return saved
      })
      savingRef.current = saving
      try {
        return await saving
      } finally {
        if (savingRef.current === saving) savingRef.current = null
      }
    },
    [arrangement, asking, carriedForFile, markSaved, push, relink, requireOwnPiece, requireServer],
  )

  const open = useCallback(
    // `lost` is asked just before the field is taken, by an open nobody pressed for: true leaves the field alone.
    async (id: number, lost?: () => boolean) => {
      requireOwnPiece()
      const target = requireServer()
      const field = fieldRef.current
      return asking('opening', async () => {
        const saved = await target.open(id)
        if (!isReadableSession(saved)) {
          throw new Error('This saved session cannot be read by this version of the app.')
        }
        // Its takes come first: the strokes that use them have something to play.
        const moved = await fetchTakes(target, takesRef.current, saved.takes, takesNamedBy(saved))
        // The audio files it carries are kept here as takes, as those of a session file are. A sound
        // of the library this page has is that sound already, and stays one.
        const host = { ...browserSoundFiles, ...soundFilesRef.current }
        const carried = saved.files.filter(
          (entry) => isSavedSoundFile(entry) && !(entry.sampleId > 0 && host.listed(entry.sampleId)?.name === entry.name),
        )
        const soundFile = await fetchSoundFiles(target, carried)
        const brought = await adoptSoundFiles(
          { score: saved.score, made: saved.made, files: carried, soundFile },
          takesRef.current,
          host.decode,
          moved,
        )
        // Another session took the field while this one was fetched: the later one stays, with what was done on it.
        // Asked before its made sounds are taken into the library: one that is not opened leaves none there.
        if (fieldRef.current !== field) throw new Error(LEFT_BEFORE_OPENING)
        if (lost?.()) throw new Error(CHANGED_BEFORE_OPENING)
        const score = unpackSession({ ...saved, ...brought }, made, brought.moved)
        swapIn(score)
        fieldRef.current += 1
        setNewer(null)
        const unread = unreadSoundsNote(brought.unread)
        setSilent(silentSounds(brought.unread))
        const silent = new Map(brought.unread.map(({ uid }) => [uid, soundFile(uid)]))
        unreadRef.current =
          silent.size === 0
            ? null
            : {
                files: carried.filter((entry) => isSavedSoundFile(entry) && silent.has(entry.uid)),
                soundFile: (uid) => silent.get(uid) ?? null,
              }
        relink({ id: saved.id, file: null, name: saved.name, edited: false, revision: saved.revision, behind: false })
        markSaved(arrangement.editMark)
        return {
          id: saved.id,
          name: saved.name,
          updatedAt: saved.updatedAt,
          revision: saved.revision,
          ...(unread ? { note: unread } : {}),
        }
      })
    },
    [arrangement, asking, made, markSaved, relink, requireOwnPiece, requireServer, swapIn],
  )

  const remove = useCallback(
    async (id: number) => {
      requireOwnPiece()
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
      setNewer(null)
      if (current.file !== null) return relink({ ...current, id: null, revision: null, behind: false })
      relink(null)
      // Saved nowhere now: what is on the field would be lost.
      savedMarkRef.current = Number.NaN
      setLoose(loose())
    },
    [asking, loose, relink, requireOwnPiece, requireServer],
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

  /** The bytes of a session file for what was read of the arrangement. */
  const fileBytes = useCallback(
    async (serialized: string, name: string, carried: readonly CarriedSoundFile[]): Promise<Uint8Array> => {
      // The audio of its takes goes into the file with it.
      const bundle = takesForFile()
      const kept = await keepTakes(bundle.server, takesRef.current, takesIn(parseScore(serialized), made))
      // So do the audio files of its Local and Library sounds, as they are.
      return packSessionFile({ name, ...packSession(serialized, made, kept), files: carried }, bundle.audio)
    },
    [made],
  )

  /**
   * Gives the account what was just written to the session's file. Whatever
   * goes wrong, the file has the save: the link says the account is behind,
   * and the answer says why in words for the person.
   */
  const pushAfterFile = useCallback(
    async (
      serialized: string,
      fileName: string,
      { id, revision, carried }: { id: number | null; revision: number | null; carried?: Carried },
    ): Promise<Pick<SessionFile, 'account' | 'note'>> => {
      if (!server) return {}
      const field = fieldRef.current
      // The link of the session this save is of: none once another has taken the field.
      const linkNow = () => (fieldRef.current === field ? linkRef.current : null)
      try {
        if (id === null) {
          // Its first save to the account. One of its name there is most likely this session,
          // saved from another machine: neither goes over the other until the person says which.
          const listed = await refresh().catch(() => sessionsRef.current)
          const theirs = listed.find((entry) => entry.name === (sessionName(fileName) ?? UNTITLED))
          if (theirs) {
            // Asked of this session only: a file opened meanwhile is not the one of that name.
            if (fieldRef.current === field) setNewer({ theirs, mine: true, named: true })
            return { account: 'newer' }
          }
        }
        // The account keeps the name it has for it: two machines may call their files differently.
        // A list that was not read yet (the app opened while the account was away) is read for it now.
        const nameThere = (listed: readonly SavedSummary[]) => listed.find((entry) => entry.id === id)?.name
        const there =
          nameThere(sessionsRef.current) ??
          (id === null ? undefined : nameThere(await refresh().catch(() => sessionsRef.current)))
        const name = there ?? sessionName(fileName) ?? UNTITLED
        const saved = await push(server, serialized, name, { id: id ?? undefined, revision, carried, field })
        const now = linkNow()
        // Edits made while the request was out stay marked.
        if (now) relink({ ...now, id: saved.id, revision: saved.revision, behind: false })
        return { account: 'saved' }
      } catch (error) {
        if (error instanceof SessionConflict) return { account: 'newer' }
        // The file has the save and the account does not, whether or not it had the session before.
        const now = linkNow()
        if (now && !now.behind) relink({ ...now, behind: true })
        if (error instanceof ServerError && error.status === 401) {
          signedOut()
          return { account: 'behind', note: 'Saved to its file. Sign in again to save it to your account too.' }
        }
        const why = error instanceof ServerError && error.status === 0 ? 'The account could not be reached' : messageFrom(error)
        return { account: 'behind', note: `Saved to its file. ${why.replace(/\.$/, '')}: your account gets it at the next save.` }
      }
    },
    [push, refresh, relink, server, signedOut],
  )

  const saveFile = useCallback(
    async ({ as = false, account: toAccount = false }: { as?: boolean; account?: boolean } = {}): Promise<SessionFile | null> => {
      requireOwnPiece()
      const target = requireFiles()
      // Asked for again while a save is out (an agent's, beside the person's): it starts from what
      // that save leaves, or the account would take the first for a save from somewhere else.
      while (savingRef.current) await savingRef.current.catch(() => {})
      const current = linkRef.current
      const field = fieldRef.current
      const saving = asking('saving', async () => {
        await beforeSaveRef.current?.()
        // Another session took the field while that was waited for: it is not the one whose file this is.
        if (fieldRef.current !== field) throw new Error(LEFT_BEFORE_SAVING)
        // Read together: edits made while the file is written are not in it.
        const mark = arrangement.editMark
        const serialized = arrangement.serialize()
        const name = current?.name ?? UNTITLED
        const carried = await carriedForFile(serialized, current?.file ?? null)
        const bytes = await fileBytes(serialized, name, carried.read)
        const written = await target.save({ path: as ? null : (current?.file ?? null), name, bytes })
        if (!written) return null
        readRecent()
        const file: SessionFile = { name: written.name, path: written.path, bytes: bytes.length }
        // Another session took the field while the file was written: the file has this save, and the field is not it.
        if (fieldRef.current !== field) return file
        setSilent(NO_SILENT_SOUNDS)
        // In a browser the file is a copy: the session stays where it was.
        if (written.path === null) return file
        // The session is on this file from here on, under the file's name. Saved as another file, it
        // leaves the account's copy behind with the first one; a session that had no file keeps it.
        const detached = as && current?.file != null
        const id = detached ? null : (current?.id ?? null)
        const revision = id === null ? null : (current?.revision ?? null)
        // A save the account was meant to have and did not get is owed it still, and goes with this one.
        const behind = id !== null || (!detached && current?.behind === true)
        const goes = accountRef.current !== null && (behind || toAccount)
        relink({ id, file: written.path, name: written.name, edited: false, revision, behind })
        markSaved(mark)
        // On another file now, and not in the account: what was asked of the first one is not asked of this.
        if (as && id === null) setNewer(null)
        if (!goes) return file
        return { ...file, ...(await pushAfterFile(serialized, written.name, { id, revision, carried })) }
      })
      savingRef.current = saving
      try {
        return await saving
      } finally {
        if (savingRef.current === saving) savingRef.current = null
      }
    },
    [arrangement, asking, carriedForFile, fileBytes, markSaved, pushAfterFile, readRecent, relink, requireFiles, requireOwnPiece],
  )

  const openFile = useCallback(
    async (path?: string): Promise<SessionFile | null> => {
      requireOwnPiece()
      // The dialog is the person's for as long as they like: nothing is held until there is a file to read.
      const picked = await requireFiles().open(path)
      if (!picked) return null
      const field = fieldRef.current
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
        // Another session took the field while the file was read: the later one stays, and none of
        // this one's made sounds are taken into the library.
        if (fieldRef.current !== field) throw new Error(LEFT_BEFORE_OPENING)
        const score = unpackSession(brought, made, brought.moved)
        swapIn(score)
        fieldRef.current += 1
        // In a browser the file was only where it came from: the session is on none.
        setNewer(null)
        relink(
          picked.path === null
            ? null
            : { id: null, file: picked.path, name: picked.name, edited: false, revision: null, behind: false },
        )
        markSaved(arrangement.editMark)
        readRecent()
        const unread = unreadSoundsNote(brought.unread)
        setSilent(silentSounds(brought.unread))
        return { name: picked.name, path: picked.path, bytes: picked.bytes.length, ...(unread ? { note: unread } : {}) }
      })
    },
    [arrangement, asking, made, markSaved, readRecent, relink, requireFiles, requireOwnPiece, swapIn],
  )


  /** The field holds a piece that is saved nowhere, in place of the session that was on it. */
  const letGo = useCallback(() => {
    fieldRef.current += 1
    setNewer(null)
    setSilent(NO_SILENT_SOUNDS)
    relink(null)
    markSaved(arrangement.editMark)
  }, [arrangement, markSaved, relink])

  const startNew = useCallback(() => {
    requireOwnPiece()
    swapIn(null)
    letGo()
  }, [letGo, requireOwnPiece, swapIn])

  // Another piece was loaded onto the field, and not from here: the engine could not play the one that was
  // there and put an empty arrangement in its place as it was built (`makePlayable` in `audio/live-engine.ts`).
  // The session is that piece's and not this one's, so it is let go of, as one whose piece did not come back
  // from the browser is (`openingScore`): left as it was, Save would write the empty piece over the session,
  // and so would the save an account is owed, with nobody pressing.
  useEffect(
    () =>
      arrangement.document.onChange((change) => {
        // Nor is it the engine's doing while the station is a remote: a main station's piece took the field, or
        // this station's own came back to it, and the session that is put aside keeps its link either way.
        if (change.kind === 'load' && !swappingRef.current && !follows?.get()) letGo()
      }),
    [arrangement, follows, letGo],
  )

  /**
   * Opens the account's copy of the session on the field in its place. A
   * session that is on a file stays on it, and the file is written with what
   * came, so the two are in step again.
   */
  const pull = useCallback(
    async (id: number, onto: SessionLink | null = null, lost?: () => boolean) => {
      const before = linkRef.current
      const kept = onto ?? (before?.id === id ? before : null)
      const opened = await open(id, lost)
      if (!kept || kept.file === null || !files) return
      const { file } = kept
      // Still on its file, which has yet to be given what was opened: should
      // the write fail, the session shows as changed and Save tries again.
      relink({ id, file, name: kept.name, edited: true, revision: opened.revision, behind: false })
      savedMarkRef.current = Number.NaN
      const serialized = arrangement.serialize()
      const mark = arrangement.editMark
      const field = fieldRef.current
      await asking('saving', async () => {
        // A sound whose file could not be read here (the others became takes) goes into the file
        // as the account sent it, else as the file had it.
        const { read } = await carriedForFile(serialized, file, unreadRef.current)
        const written = await files.save({ path: file, name: kept.name, bytes: await fileBytes(serialized, kept.name, read) })
        if (!written || written.path === null) return
        // Another session took the field while the file was written: it is not on this file.
        if (fieldRef.current !== field) return void readRecent()
        relink({ id, file: written.path, name: written.name, edited: false, revision: opened.revision, behind: false })
        markSaved(mark)
        readRecent()
      })
    },
    [arrangement, asking, carriedForFile, fileBytes, files, markSaved, open, readRecent, relink],
  )

  const look = useCallback(
    async ({ pull: mayPull = false }: { pull?: boolean } = {}) => {
      const current = linkRef.current
      // A remote asks the account nothing: its own session is put aside, and the one on the field is not its own.
      if (!server || accountRef.current === null || busyRef.current !== null || follows?.get()) return null
      let listed: readonly SavedSummary[]
      try {
        listed = await refresh()
      } catch {
        // Not reachable, or signed out meanwhile: nothing to say about it now.
        return null
      }
      const link = linkRef.current
      // It became a remote while the list was fetched.
      if (follows?.get()) return null
      if (!current || current.id === null || link?.id !== current.id || busyRef.current !== null) return null
      const theirs = listed.find((entry) => entry.id === link.id)
      // Gone from the account (the next save puts it back), or a server that does not count saves.
      if (!theirs || theirs.revision === null) return null
      if (link.revision === null) {
        // Linked before saves were counted: taken to be in step from here.
        relink({ ...link, revision: theirs.revision })
        return null
      }
      if (theirs.revision <= link.revision) {
        setNewer(null)
        // The file has a save the account could not be given then, and nothing has changed since: it goes now.
        if (!link.behind || link.edited) return null
        try {
          // The session this save is of: another may take the field while its sounds are read.
          const field = fieldRef.current
          const saved = await asking('saving', async () => {
            const serialized = arrangement.serialize()
            // On a launch the folder is not open: a sound that cannot be read keeps what its file has.
            const carried = await carriedForFile(serialized, link.file)
            return push(server, serialized, theirs.name, { id: link.id ?? undefined, revision: link.revision, carried, field })
          })
          const now = linkRef.current
          if (now?.id === saved.id) relink({ ...now, revision: saved.revision, behind: false })
          return 'pushed'
        } catch (error) {
          return error instanceof SessionConflict ? 'newer' : null
        }
      }
      const mine = link.edited || link.behind
      if (mine || !mayPull) {
        setNewer({ theirs, mine })
        return 'newer'
      }
      try {
        // Nothing here would be lost as this is decided. A change made while the save is on its way would be.
        await pull(theirs.id, null, () => linkRef.current?.edited === true)
        return 'pulled'
      } catch {
        const now = linkRef.current
        // Another session has the field by now: which save of this one stays is not asked of it.
        if (!now || now.id !== theirs.id) return null
        // It is on the field and its file could not be written: the session shows as changed, and Save writes it.
        if (now.revision !== null && now.revision >= theirs.revision) return 'pulled'
        // It could not take the field's place right now, or the session here has changed since: the person is asked instead.
        setNewer({ theirs, mine: now.edited || now.behind })
        return 'newer'
      }
    },
    [arrangement, asking, carriedForFile, follows, pull, push, refresh, relink, server],
  )
  const sync = useCallback((options?: { pull?: boolean }) => out(look(options)), [look, out])

  const settle = useCallback(
    async (keep: 'theirs' | 'mine') => {
      requireOwnPiece()
      const asked = newer
      const link = linkRef.current
      // The account's session of this name becomes this one's, whichever of the two stays.
      const theirsToBe = asked?.named === true && link !== null && link.id === null
      if (!asked || !link || (link.id !== asked.theirs.id && !theirsToBe)) return void setNewer(null)
      if (keep === 'theirs') return pull(asked.theirs.id, link)
      // This one goes over theirs: it is saved as if it had started from their save.
      relink({ ...link, id: asked.theirs.id, revision: asked.theirs.revision })
      setNewer(null)
      if (link.file !== null && files) {
        const written = await saveFile()
        if (written?.account === 'behind') throw new Error(written.note)
      } else {
        await save()
      }
    },
    [files, newer, pull, relink, requireOwnPiece, save, saveFile],
  )

  // Signed in, at the start or just now: the list, and a look at whether the
  // session on the field is still the account's latest. Nothing here has to be
  // lost for the newer one to come, so it comes by itself.
  const email = account?.email ?? null
  const syncRef = useRef(sync)
  syncRef.current = sync
  useEffect(() => {
    if (!server || email === null) {
      // Signed out, here or by a token the shell found dead: the list goes, and so does any question about the account's copy.
      setSessions([])
      setNewer(null)
      return
    }
    void syncRef.current({ pull: true })
  }, [server, email])

  return {
    available: server !== null && reachable,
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
    newer,
    sync,
    settle,
    open,
    silent,
    note,
    remove,
    saveFile,
    openFile,
    recentFiles,
    startNew,
    settled,
    marks,
  }
}
