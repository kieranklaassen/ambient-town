// The exports an account keeps.
//
// An export is saved to the downloads of the machine it was made on, as it
// always was. Where someone is signed in it is also sent to their account,
// so the file is there on every machine they sign in on, whichever made it:
// exported in the desktop app, it is listed on the website, and the other
// way round. The file goes up in slices once the export has written it, one
// file after another, and carries on while the panel is closed.
//
// Keeping can be switched off (the choice is kept in this browser). A file
// that was not sent, or whose sending failed, is sent with a press: the
// server knows a file by the id the page gave it, so a second try carries on
// from the bytes it already has.

import { useCallback, useEffect, useRef, useState } from 'react'

import { levelDb } from '@/audio/loudness'
import { EXPORT_MIME, saveBlob, type ExportFile, type ExportResult } from '../export-file'
import { ServerError, messageOf } from '../saved-sessions'
import { WrongOffset } from '../soundcloud/server'
import { MIN_SLICE_BYTES, SLICE_BYTES, type KeptExport, type KeptExportsServer, type KeptList } from './server'

/** Where a file of the last export stands with the account. */
export type KeepState =
  | { kind: 'waiting' }
  | { kind: 'sending'; sentBytes: number; totalBytes: number }
  | { kind: 'kept' }
  | { kind: 'failed'; error: string }

/** A file of the last export, and where it stands. */
export interface KeepingFile {
  uid: string
  name: string
  format: 'wav' | 'mp3'
  state: KeepState
}

/** Why exports are not kept now, or `ready` when they are. */
export type KeepingState = 'ready' | 'off' | 'signed-out' | 'no-server'

export const KEEP_SIGNED_OUT = 'Sign in to keep exports in your account.'
const NOT_KEPT = 'The server did not say it kept the file. Press Keep to send it again.'
const NOTHING_TO_KEEP = 'There is no export to keep. Export the piece first.'
const KEEP_KEY = 'ambient-live:keep-exports'

export interface KeptExports {
  state: KeepingState
  /** The switch: an export is sent to the account when it is written. On until switched off. */
  keeping: boolean
  setKeeping: (on: boolean) => void
  /** The files of the last export that were sent, or are waiting to be; none when it was not sent. */
  files: KeepingFile[]
  /** A file is on its way to the account. */
  sending: boolean
  /** There is a last export, and a file of it is not in the account and not on its way: Keep sends it. */
  canKeepLast: boolean
  /** What the account keeps; null until it was read. */
  list: KeptList | null
  /** Why the list could not be read, or why a save or a delete came to nothing. */
  error: string | null
  /** The kept file that is being fetched to be saved here, and how far it is. */
  saving: { uid: string; fraction: number } | null
  /** Hears of each export as it is written: sent, when exports are kept and someone is signed in. */
  exported: (result: ExportResult, piece: string | null) => void
  /** Sends the last export's files that are not in the account. Rejects with why not. */
  keepLast: () => Promise<void>
  /** Reads the list again. Rejects with why it could not be read. */
  refresh: () => Promise<void>
  /** Fetches a kept file and hands it to the downloads of this machine. Rejects with why not. */
  save: (uid: string) => Promise<void>
  /** Deletes a kept export from the account for good. Rejects with why not. */
  remove: (uid: string) => Promise<void>
  /** Another piece takes the field: the lines about the last export go. A file on its way carries on. */
  forget: () => void
}

interface Options {
  /** The account's server; null where the page has none. */
  server: KeptExportsServer | null
  signedIn: boolean
  /** "Mac app" or "Website": said of each export, for the list. */
  madeOn: string
  /** The Kept page is on screen: the list is read. */
  shown: boolean
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** The server answered that nobody is signed in: the page finds out who is. */
  onSignedOut?: () => void
  save?: (blob: Blob, name: string) => void
  newUid?: () => string
}

interface Job {
  /** Which export it is a file of: only the last one's are shown. */
  round: number
  uid: string
  file: ExportFile
  result: ExportResult
  piece: string | null
}

function readKeeping(storage: Options['storage']): boolean {
  try {
    return storage?.getItem(KEEP_KEY) !== 'off'
  } catch {
    return true
  }
}

function storeKeeping(storage: Options['storage'], on: boolean): void {
  try {
    storage?.setItem(KEEP_KEY, on ? 'on' : 'off')
  } catch {
    // Full or blocked storage: the choice holds for this visit.
  }
}

/** The server was not reached, or fell over: nothing is wrong with what was sent, and it can be sent again. */
const passing = (error: unknown): boolean =>
  error instanceof ServerError && (error.status === 0 || (error.status >= 500 && error.status !== 507))

const finite = (value: number): number | null => (Number.isFinite(value) ? Math.round(value * 10) / 10 : null)

const defaultUid = (): string => crypto.randomUUID()

export function useKeptExports({
  server,
  signedIn,
  madeOn,
  shown,
  storage,
  onSignedOut,
  save = saveBlob,
  newUid = defaultUid,
}: Options): KeptExports {
  const [keeping, setKeepingState] = useState(() => readKeeping(storage))
  const [files, setFiles] = useState<KeepingFile[]>([])
  // The same as they are this moment: the sending reads and changes them between draws.
  const filesRef = useRef<KeepingFile[]>([])
  const [list, setList] = useState<KeptList | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [saving, setSaving] = useState<{ uid: string; fraction: number } | null>(null)
  // The last export, kept so that a press can send it: with the switch off nothing of it went.
  const lastRef = useRef<{ round: number; result: ExportResult; piece: string | null } | null>(null)
  const [hasLast, setHasLast] = useState(false)
  // A file's id is its own for as long as the page has the file, so a second try is the same export to the server.
  const uids = useRef(new WeakMap<Blob, string>())
  const queue = useRef<Job[]>([])
  const pumping = useRef(false)
  const round = useRef(0)
  // Answers about the list come back in any order: only the one asked for last is the list.
  const listTurn = useRef(0)
  const alive = useRef(true)
  useEffect(() => {
    alive.current = true
    return () => {
      alive.current = false
    }
  }, [])
  const live = useRef({ server, signedIn, keeping, onSignedOut, madeOn })
  live.current = { server, signedIn, keeping, onSignedOut, madeOn }

  const setKeeping = useCallback(
    (on: boolean) => {
      storeKeeping(storage, on)
      setKeepingState(on)
    },
    [storage],
  )

  /** The one place the lines about the last export change. */
  const putFiles = useCallback((next: KeepingFile[]) => {
    filesRef.current = next
    if (alive.current) setFiles(next)
  }, [])

  /** The line of one file of the last export; a file of an earlier one has none. */
  const show = useCallback(
    (job: Job, state: KeepState) => {
      if (job.round !== round.current) return
      putFiles(filesRef.current.map((file) => (file.uid === job.uid ? { ...file, state } : file)))
    },
    [putFiles],
  )

  const takeList = useCallback((turn: number, next: KeptList) => {
    if (alive.current && turn === listTurn.current) {
      setList(next)
      setError(null)
    }
  }, [])

  const refresh = useCallback(async () => {
    const { server: asked, signedIn: who } = live.current
    if (!asked) throw new ServerError('There is no account here to keep exports in.', 0)
    if (!who) throw new ServerError(KEEP_SIGNED_OUT, 401)
    const turn = ++listTurn.current
    try {
      takeList(turn, await asked.list())
    } catch (failure) {
      if (failure instanceof ServerError && failure.status === 401) live.current.onSignedOut?.()
      if (alive.current && turn === listTurn.current) setError(messageOf(failure))
      throw failure
    }
  }, [takeList])

  /** One file, from announcing it to the server's word that it is kept. */
  const sendOne = useCallback(
    async (asked: KeptExportsServer, job: Job) => {
      const { file, result } = job
      const total = file.blob.size
      show(job, { kind: 'sending', sentBytes: 0, totalBytes: total })
      let said: KeptExport = await asked.announce({
        uid: job.uid,
        name: file.name,
        contentType: EXPORT_MIME[file.format],
        byteSize: total,
        durationSec: result.durationSec,
        lufs: finite(result.integratedLufs),
        peakDb: finite(levelDb(result.truePeak)),
        piece: job.piece,
        madeOn: live.current.madeOn,
      })
      let offset = Math.min(total, said.bytesReceived)
      let sliceBytes = SLICE_BYTES
      while (said.status !== 'kept' && offset < total) {
        show(job, { kind: 'sending', sentBytes: offset, totalBytes: total })
        const end = Math.min(total, offset + sliceBytes)
        try {
          said = await asked.sendSlice(job.uid, offset, file.blob.slice(offset, end))
          offset = end
        } catch (failure) {
          if (failure instanceof WrongOffset && failure.bytesReceived !== offset) offset = Math.min(total, failure.bytesReceived)
          else if (passing(failure) && sliceBytes > MIN_SLICE_BYTES) sliceBytes = Math.max(MIN_SLICE_BYTES, Math.floor(sliceBytes / 2))
          else throw failure
        }
      }
      if (said.status !== 'kept') throw new Error(NOT_KEPT)
    },
    [show],
  )

  /** Sends what waits, one file after another, until nothing waits. */
  const pump = useCallback(async () => {
    if (pumping.current) return
    pumping.current = true
    try {
      for (let job = queue.current.shift(); job; job = queue.current.shift()) {
        const { server: asked, signedIn: who } = live.current
        if (!asked || !who) {
          show(job, { kind: 'failed', error: KEEP_SIGNED_OUT })
          continue
        }
        try {
          await sendOne(asked, job)
          show(job, { kind: 'kept' })
          // The list has one more: read again where it is on the page.
          const turn = ++listTurn.current
          void asked.list().then(
            (next) => takeList(turn, next),
            () => {},
          )
        } catch (failure) {
          if (failure instanceof ServerError && failure.status === 401) live.current.onSignedOut?.()
          show(job, { kind: 'failed', error: messageOf(failure) })
        }
      }
    } finally {
      pumping.current = false
    }
  }, [sendOne, show, takeList])

  /** Puts the files of the last export that are not kept, and not on their way, in line. */
  const queueLast = useCallback(() => {
    const last = lastRef.current
    if (!last) return
    const known = new Map(filesRef.current.map((file) => [file.uid, file]))
    putFiles(
      last.result.files.map((file): KeepingFile => {
        const uid = uids.current.get(file.blob) ?? newUid()
        uids.current.set(file.blob, uid)
        const before = known.get(uid)
        if (before && before.state.kind !== 'failed') return before
        queue.current.push({ round: last.round, uid, file, result: last.result, piece: last.piece })
        return { uid, name: file.name, format: file.format, state: { kind: 'waiting' } }
      }),
    )
    void pump()
  }, [newUid, pump, putFiles])

  const exported = useCallback(
    (result: ExportResult, piece: string | null) => {
      round.current += 1
      lastRef.current = { round: round.current, result, piece }
      setHasLast(true)
      putFiles([])
      const { server: asked, signedIn: who, keeping: on } = live.current
      if (asked && who && on) queueLast()
    },
    [queueLast, putFiles],
  )

  const keepLast = useCallback(async () => {
    const { server: asked, signedIn: who } = live.current
    if (!asked) throw new ServerError('There is no account here to keep exports in.', 0)
    if (!who) throw new ServerError(KEEP_SIGNED_OUT, 401)
    if (!lastRef.current) throw new Error(NOTHING_TO_KEEP)
    queueLast()
  }, [queueLast])

  const forget = useCallback(() => {
    round.current += 1
    lastRef.current = null
    setHasLast(false)
    putFiles([])
  }, [putFiles])

  const saveKept = useCallback(
    async (uid: string) => {
      const asked = live.current.server
      const kept = list?.exports.find((each) => each.uid === uid)
      if (!asked || !kept) throw new Error('That export is not in the list. Read the list again.')
      setSaving({ uid, fraction: 0 })
      setError(null)
      try {
        const blob = await asked.fetch(kept, (fraction) => alive.current && setSaving({ uid, fraction }))
        save(blob, kept.name)
      } catch (failure) {
        if (alive.current) setError(messageOf(failure))
        throw failure
      } finally {
        if (alive.current) setSaving((now) => (now?.uid === uid ? null : now))
      }
    },
    [list, save],
  )

  const remove = useCallback(
    async (uid: string) => {
      const asked = live.current.server
      if (!asked) throw new ServerError('There is no account here to keep exports in.', 0)
      const turn = ++listTurn.current
      try {
        takeList(turn, await asked.remove(uid))
        // A file of the last export that was deleted is no longer in the account: its line says nothing.
        putFiles(filesRef.current.filter((file) => file.uid !== uid))
      } catch (failure) {
        if (alive.current) setError(messageOf(failure))
        throw failure
      }
    },
    [takeList, putFiles],
  )

  // The list is read when its page comes on screen, and is nobody's once signed out.
  useEffect(() => {
    if (!signedIn) {
      listTurn.current += 1
      setList(null)
      setError(null)
      return
    }
    if (shown) void refresh().catch(() => {})
  }, [signedIn, shown, refresh])

  // Leaving the page while a file is on its way stops it there.
  const sending = files.some((file) => file.state.kind === 'sending' || file.state.kind === 'waiting')
  useEffect(() => {
    if (!sending) return
    const warn = (event: BeforeUnloadEvent) => {
      event.preventDefault()
      // Older browsers ask only when this is set.
      event.returnValue = true
    }
    window.addEventListener('beforeunload', warn)
    return () => window.removeEventListener('beforeunload', warn)
  }, [sending])

  const state: KeepingState = server === null ? 'no-server' : !signedIn ? 'signed-out' : keeping ? 'ready' : 'off'
  // Every file of the last export has a line that says it is kept or on its way: nothing is left to send.
  const settled = hasLast && files.length === (lastRef.current?.result.files.length ?? 0) && files.every((file) => file.state.kind !== 'failed')
  return {
    state,
    keeping,
    setKeeping,
    files,
    sending,
    canKeepLast: server !== null && signedIn && hasLast && !settled,
    list,
    error,
    saving,
    exported,
    keepLast,
    refresh,
    save: saveKept,
    remove,
    forget,
  }
}
