// Sessions saved to the account, and what a saved session is made of. The
// arrangement on the field is always kept in this browser
// (arrangement-storage.ts); signed in, it can also be saved to the server
// under a name and opened again, here or in another browser. The same saved
// session is what goes into a file on disk (session-file.ts).
//
// A saved session is the score document as it stands, with what it uses that
// lives only in the browser that made it: the recipes of its made sounds
// (made-library.ts) and the audio of its recorded takes (take-store.ts).
// Without them another browser would have strokes that name sounds it never
// had. The recipes go in the saved session itself; a take's audio is uploaded
// once, under a uid, and the session names it by that. A file carries the
// audio beside the session instead.
//
// This module is the part with no React in it: what the server is asked, what
// is remembered about the session on the field, and how a saved session's
// made sounds and takes are brought into the browser that opens it.

import {
  PERFORM_META_KEY,
  decodeWav,
  parseScore,
  sameJson,
  wavBlob,
  type JsonValue,
  type PlanarAudio,
  type Score,
  type StorageLike,
} from '@kieranklaassen/live-mix'

import {
  brushLaneId,
  brushTrackName,
  brushTrimId,
  isArrangementScore,
  sampleSourceId,
} from '@/audio/arrangement-score'
import { isMadeSampleId, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import type { TakeSummary } from '@/audio/take-store'
import { isTakeSampleId, takeUrl } from '@/audio/takes'

import { currentMadeSound, isMadeSound, type MadeLibrary } from './made-library'
import type { NewerSave } from './saved-sessions-contract'
import type { SavedSoundFile } from './session-audio-files'

/** Who is signed in, as the page shows it. */
export interface Account {
  email: string
  /** What other people are shown of the account, in place of its address; null while it has none. */
  name: string | null
  /**
   * What the server tells the account apart by where its address must not go:
   * the same value the list of saved sessions and a piece that is gone are
   * answered with. Null from a server that gives none.
   */
  id: string | null
  /** The account makes the invitations other accounts are made by. */
  invites: boolean
}

/**
 * The account in what a server or the Mac app's shell said of one, or null
 * for what names nobody. One that says the address alone (a server or a shell
 * from before accounts had more) has no name, no id and makes no invitations.
 */
export function accountFrom(value: unknown): Account | null {
  if (!isRecord(value) || typeof value.email !== 'string') return null
  return {
    email: value.email,
    name: typeof value.name === 'string' ? value.name : null,
    id: typeof value.id === 'string' ? value.id : null,
    invites: value.invites === true,
  }
}

/** Who saved a session last, as the server tells whoever asks. */
export interface SavedBy {
  /** Their name; null for an account that has none. */
  name: string | null
  /** It was the account that asks. */
  you: boolean
}

/** A saved session as the list shows it. */
export interface SavedSummary {
  id: number
  name: string
  /** When it was last saved, as ISO 8601. */
  updatedAt: string
  /**
   * How many times it has been saved over: it goes up by one with each save,
   * wherever that is from, so a copy of it elsewhere can tell that it is
   * behind. Null from a server that does not count.
   */
  revision: number | null
  /** Who saved it last: null when the server cannot say, and left out where it does not (the answer to a save, a server from before pieces were shared). */
  savedBy?: SavedBy | null
  /** How many addresses it is shared with, on a row of the account's own list. */
  sharedWith?: number
}

/** A piece someone else shares with the account, as the list shows it. */
export interface SharedSummary extends SavedSummary {
  /** The name of the person whose piece it is. */
  by: string
  /** It has been opened from this account, so its owner is shown this account's name. */
  opened: boolean
}

/** What the account's server lists. */
export interface SavedLists {
  /** The account's own saved sessions, latest first. */
  own: SavedSummary[]
  /** The pieces other people share with it, latest first. Null from a server that shares none: one from before it did. */
  shared: SharedSummary[] | null
  /** The id of the account that answered (`Account.id`); null from a server that says none. */
  account: string | null
}

/** One address a piece is shared with, as its owner is shown it. */
export interface PieceShare {
  id: number
  /** The address as far as it is shown again: its first character and its domain. */
  hint: string
  /** When the piece was shared with it, as ISO 8601. */
  since: string
  /** An account with that address has opened the piece. */
  opened: boolean
  /** That account's name; null until the piece has been opened. */
  name: string | null
}

/** A copy of a piece, made on the server as a session of the account's own. */
export interface PieceCopy extends SavedSummary {
  /** The names of the sounds it was made without: their audio is no longer with the piece. */
  leftOut: string[]
}

/** A recorded take a saved session uses: what its score calls it, and what the account does. */
export interface SavedTake extends Omit<TakeSummary, 'id'> {
  /** The sample id the saved score names it by: the one it had in the browser that saved it. */
  sampleId: number
  /** What the account keeps its audio under. */
  uid: string
}

/** A saved session with everything in it, as the server hands it back. */
export interface SavedSession extends SavedSummary {
  score: unknown
  made: readonly unknown[]
  takes: readonly unknown[]
  /** The audio files of its Local and Library sounds that the account has (session-audio-files.ts); none from a server that keeps none. */
  files: readonly unknown[]
}

/** What is sent to be saved: over the session `id` names, or as a new one without it. */
export interface SessionDraft {
  id?: number
  /**
   * The revision the session on the field was opened or last saved at: the
   * server refuses the save when the account's copy has been saved over since
   * (`SessionConflict`). Left out, the save goes over whatever is there.
   */
  revision?: number
  name: string
  score: unknown
  made: readonly MadeSound[]
  takes: readonly SavedTake[]
  /** What it says of the audio files it carries; left out for a server that keeps none. */
  files?: readonly SavedSoundFile[]
}

/** The longest name the server takes. */
export const SESSION_NAME_LENGTH = 80

/** What a failure says, as the page shows it. */
export function messageOf(error: unknown): string {
  return error instanceof Error ? error.message : String(error)
}

/** The server said no, or could not be reached (`status` 0). The message is one a person can read. */
export class ServerError extends Error {
  constructor(
    message: string,
    readonly status: number,
    /**
     * The account that was asked (`Account.id`), where the server says it has
     * no such piece (`status` 404): a page may hold a piece that it opened
     * under another account. Null for every other refusal.
     */
    readonly account: string | null = null,
  ) {
    super(message)
    this.name = 'ServerError'
  }
}

/**
 * The save was refused: the session in the account has been saved from
 * somewhere else since this one was opened or last saved here. `theirs` is
 * the account's copy as it stands.
 */
export class SessionConflict extends ServerError {
  constructor(
    message: string,
    readonly theirs: SavedSummary,
  ) {
    super(message, 409)
    this.name = 'SessionConflict'
  }
}

/**
 * The request was refused because the piece is someone else's and is no
 * longer shared with the account: the share was ended, or the piece is gone.
 * Whatever was asked of the piece is answered so. `id` is the piece the
 * request named; null where it named none.
 */
export class ShareEnded extends ServerError {
  constructor(
    message: string,
    readonly id: number | null,
  ) {
    super(message, 403)
    this.name = 'ShareEnded'
  }
}

/** What the page asks of the Rails app. The static build has none of this; the desktop app asks through its shell (session-account.ts). */
export interface SessionServer {
  signIn(email: string, password: string): Promise<Account>
  signOut(): Promise<void>
  /** The account's saved sessions and the pieces shared with it, each latest first. */
  list(): Promise<SavedLists>
  open(id: number): Promise<SavedSession>
  save(draft: SessionDraft): Promise<SavedSummary>
  remove(id: number): Promise<void>
  /**
   * The same server for a piece that is someone else's: its audio is kept
   * with its owner, so the takes and the audio files are listed, uploaded and
   * fetched through the piece. Everything else is asked where it always is.
   */
  forPiece(id: number): SessionServer
  /** Who an own piece is shared with, the first share first. */
  shares(id: number): Promise<PieceShare[]>
  /** Shares an own piece with an address. Answers with what the server says of it, which is the same whether or not the address has an account. */
  share(id: number, email: string): Promise<string>
  /** Ends one share of an own piece. */
  endShare(id: number, share: number): Promise<void>
  /** Ends the account's own share of someone else's piece, which takes the piece off its list. */
  leave(id: number): Promise<void>
  /** Copies a piece the account may open as a session of its own. */
  copy(id: number): Promise<PieceCopy>
  /** The uids of the takes whose audio the account has. */
  takes(): Promise<string[]>
  /** Puts a take's audio in the account, as a WAV file. One it already has is left as it is. */
  uploadTake(uid: string, wav: Blob): Promise<void>
  /** A take's audio as it was uploaded. */
  takeAudio(uid: string): Promise<ArrayBuffer>
  /** The uids of the audio files the account has. Null from a server that keeps none: one from before it did. */
  soundFiles(): Promise<string[] | null>
  /** Puts an audio file in the account as it is. One it already has is left as it is. */
  uploadSoundFile(uid: string, file: Blob): Promise<void>
  /** An audio file's bytes as they were uploaded. */
  soundFile(uid: string): Promise<ArrayBuffer>
}

/** The token Rails wants on every request that changes something. */
export function csrfToken(): string {
  return document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? ''
}

export function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function summaryFrom(value: unknown): SavedSummary {
  if (!isRecord(value) || typeof value.id !== 'number' || typeof value.name !== 'string') {
    throw new ServerError('The server answered with something that is not a saved session.', 200)
  }
  // A row of the account's own list says the owner's last save as `revision`, which is what a build from
  // before pieces were shared goes by, and the piece's own count as `latest`.
  const revision = typeof value.latest === 'number' ? value.latest : value.revision
  const { saved_by: by, shared_with: sharedWith } = value
  return {
    id: value.id,
    name: value.name,
    updatedAt: typeof value.updated_at === 'string' ? value.updated_at : '',
    revision: typeof revision === 'number' ? revision : null,
    ...(by === undefined
      ? {}
      : { savedBy: isRecord(by) ? { name: typeof by.name === 'string' ? by.name : null, you: by.you === true } : null }),
    ...(typeof sharedWith === 'number' ? { sharedWith } : {}),
  }
}

function sharedFrom(value: unknown): SharedSummary {
  const summary = summaryFrom(value)
  const { by, opened } = value as Record<string, unknown>
  return { ...summary, by: typeof by === 'string' ? by : '', opened: opened === true }
}

function shareFrom(value: unknown): PieceShare[] {
  if (!isRecord(value) || typeof value.id !== 'number') return []
  return [
    {
      id: value.id,
      hint: typeof value.hint === 'string' ? value.hint : '',
      since: typeof value.since === 'string' ? value.since : '',
      opened: value.opened === true,
      name: typeof value.name === 'string' ? value.name : null,
    },
  ]
}

const MEGABYTE = 1024 * 1024
/** The largest take the server keeps, as the WAV file it is uploaded as: `Take::MAX_FILE_SIZE` (app/models/take.rb). */
const TAKE_BYTES_MAX = 96 * MEGABYTE

/** The Rails app, reached with `fetch`: nothing navigates, so what is playing carries on. */
export function railsSessionServer(
  send: typeof fetch = (input, init) => fetch(input, init),
): SessionServer {
  /** The server's answer to a request; a refusal is thrown with what it said. A form goes as it is, anything else as JSON. */
  async function ask(method: string, path: string, body?: unknown): Promise<Response> {
    const form = typeof FormData !== 'undefined' && body instanceof FormData
    let response: Response
    try {
      response = await send(path, {
        method,
        credentials: 'same-origin',
        headers: {
          Accept: 'application/json',
          // A form names its own type, with the boundary between its parts.
          ...(form ? {} : { 'Content-Type': 'application/json' }),
          'X-CSRF-Token': csrfToken(),
        },
        ...(body === undefined ? {} : { body: form ? body : JSON.stringify(body) }),
      })
    } catch {
      throw new ServerError('The server could not be reached. Nothing was lost: this browser still has the session.', 0)
    }
    if (!response.ok) {
      const answer = await read(response)
      const said = isRecord(answer) && typeof answer.error === 'string' ? answer.error : null
      if (response.status === 409 && isRecord(answer) && isRecord(answer.current)) {
        throw new SessionConflict(said ?? 'This session was saved from somewhere else.', summaryFrom(answer.current))
      }
      // A field beside the sentence says that a share ended: without it, the refusal is any other.
      if (response.status === 403 && isRecord(answer) && answer.share === 'ended') {
        const piece = /^\/arrangements\/(\d+)/.exec(path)
        throw new ShareEnded(said ?? 'This piece is no longer shared with you.', piece ? Number(piece[1]) : null)
      }
      const account = response.status === 404 && isRecord(answer) && typeof answer.account === 'string' ? answer.account : null
      throw new ServerError(said ?? `The server answered ${response.status}.`, response.status, account)
    }
    return response
  }

  async function read(response: Response): Promise<unknown> {
    if (response.status === 204) return null
    try {
      return (await response.json()) as unknown
    } catch {
      // No body, or not JSON: the status says what happened.
      return null
    }
  }

  async function request(method: string, path: string, body?: unknown): Promise<unknown> {
    return read(await ask(method, path, body))
  }

  /** The server with its audio asked for under `audio`: the account's own at the top, a shared piece's under the piece. */
  const at = (audio: string): SessionServer => ({
    async signIn(email, password) {
      const answer = await request('POST', '/session', { email_address: email, password })
      const account = accountFrom(isRecord(answer) ? answer.account : null)
      if (!account) throw new ServerError('The server did not say who signed in.', 200)
      return account
    },
    async signOut() {
      await request('DELETE', '/session')
    },
    async list() {
      const answer = await request('GET', '/arrangements')
      const { arrangements, shared, account } = isRecord(answer) ? answer : {}
      return {
        own: (Array.isArray(arrangements) ? arrangements : []).map(summaryFrom),
        // No such key at all is a server from before pieces were shared.
        shared: Array.isArray(shared) ? shared.map(sharedFrom) : null,
        account: typeof account === 'string' ? account : null,
      }
    },
    async open(id) {
      const answer = await request('GET', `/arrangements/${id}`)
      const list = (value: unknown): unknown[] => (Array.isArray(value) ? value : [])
      const { score, made, takes, files } = isRecord(answer) ? answer : {}
      return { ...summaryFrom(answer), score, made: list(made), takes: list(takes), files: list(files) }
    },
    async save({ id, ...draft }) {
      return summaryFrom(
        id === undefined
          ? await request('POST', '/arrangements', draft)
          : await request('PATCH', `/arrangements/${id}`, draft),
      )
    },
    async remove(id) {
      await request('DELETE', `/arrangements/${id}`)
    },
    forPiece: (id) => at(`/arrangements/${id}`),
    async shares(id) {
      const answer = await request('GET', `/arrangements/${id}/shares`)
      return (isRecord(answer) && Array.isArray(answer.shares) ? answer.shares : []).flatMap(shareFrom)
    },
    async share(id, email) {
      const answer = await request('POST', `/arrangements/${id}/shares`, { email_address: email })
      return isRecord(answer) && typeof answer.message === 'string' ? answer.message : ''
    },
    async endShare(id, share) {
      await request('DELETE', `/arrangements/${id}/shares/${share}`)
    },
    async leave(id) {
      await request('DELETE', `/arrangements/${id}/shares/mine`)
    },
    async copy(id) {
      const answer = await request('POST', `/arrangements/${id}/copy`)
      const left = isRecord(answer) && Array.isArray(answer.left_out) ? answer.left_out : []
      return { ...summaryFrom(answer), leftOut: left.filter((name): name is string => typeof name === 'string') }
    },
    async takes() {
      const answer = await request('GET', `${audio}/takes`)
      const listed = isRecord(answer) && Array.isArray(answer.takes) ? answer.takes : []
      return listed.filter((uid): uid is string => typeof uid === 'string')
    },
    async uploadTake(uid, wav) {
      // What the server would refuse for its size is not sent only to be refused.
      if (wav.size > TAKE_BYTES_MAX) {
        throw new ServerError(
          `It comes to ${Math.ceil(wav.size / MEGABYTE)} MB as a recording, and the account takes none over ${TAKE_BYTES_MAX / MEGABYTE} MB.`,
          422,
        )
      }
      const form = new FormData()
      form.set('uid', uid)
      form.set('audio', wav, `${uid}.wav`)
      await ask('POST', `${audio}/takes`, form)
    },
    async takeAudio(uid) {
      return (await ask('GET', `${audio}/takes/${encodeURIComponent(uid)}`)).arrayBuffer()
    },
    async soundFiles() {
      let answer: unknown
      try {
        answer = await request('GET', `${audio}/sound_files`)
      } catch (error) {
        // A server from before it kept audio files has no such place. One that names the account
        // that asked has the place, and no such piece.
        if (error instanceof ServerError && error.status === 404 && error.account === null) return null
        throw error
      }
      const listed = isRecord(answer) && Array.isArray(answer.sound_files) ? answer.sound_files : []
      return listed.filter((uid): uid is string => typeof uid === 'string')
    },
    async uploadSoundFile(uid, file) {
      const form = new FormData()
      form.set('uid', uid)
      form.set('audio', file, uid)
      await ask('POST', `${audio}/sound_files`, form)
    },
    async soundFile(uid) {
      return (await ask('GET', `${audio}/sound_files/${encodeURIComponent(uid)}`)).arrayBuffer()
    },
  })

  return at('')
}

// Which saved session is on the field ------------------------------------------------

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

/** What a link to a file alone says of the account: the piece is in none. */
export const IN_NO_ACCOUNT = { account: null, shared: null, mark: null } as const

/** The link once its piece is in no account: still on its file where it has one, and changed since; otherwise none. */
export function cutLink(link: SessionLink): SessionLink | null {
  if (link.file === null) return null
  return { ...link, id: null, revision: null, behind: false, edited: true, ...IN_NO_ACCOUNT }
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

/** A name as it will be saved, or null when there is nothing left of it. */
export function sessionName(typed: string): string | null {
  const name = typed
    .replace(/\s+/g, ' ')
    .trim()
    .slice(0, SESSION_NAME_LENGTH)
    // The cut may fall inside a character that takes two places (an emoji). Half of one is no
    // character: the server cannot read a save that has it, and refuses it for want of a name.
    .replace(/[\uD800-\uDBFF]$/, '')
    .trim()
  return name === '' ? null : name
}

/** "today 14:05", "1 Oct", "3 Mar 2025": when a session was saved, short enough for a list row. */
export function savedWhen(updatedAt: string, now: Date = new Date()): string {
  const at = new Date(updatedAt)
  if (Number.isNaN(at.getTime())) return ''
  const sameDay = at.toDateString() === now.toDateString()
  if (sameDay) {
    return at.toLocaleTimeString(undefined, { hour: '2-digit', minute: '2-digit' })
  }
  return at.toLocaleDateString(undefined, {
    day: 'numeric',
    month: 'short',
    ...(at.getFullYear() === now.getFullYear() ? {} : { year: 'numeric' }),
  })
}

// Made sounds travel with the session ------------------------------------------------

/** The cues a score is performed with (`meta.perform`, perform.ts), as they are written there. */
export function cuesIn(score: { meta?: Record<string, unknown> }): unknown[] {
  const set = score.meta?.[PERFORM_META_KEY]
  return isRecord(set) && Array.isArray(set.cues) ? set.cues : []
}

/**
 * The sound a cue plays as it is written in a score, where it names one by its number; null where it does
 * not. (`perform-view.ts` has the same for a cue of the set the page holds.)
 */
export function savedCueSound(cue: unknown): number | null {
  if (!isRecord(cue) || typeof cue.sample !== 'string' || !/^-?\d+$/.test(cue.sample)) return null
  // `|| 0`: "-0" is the sound 0, not a number of its own.
  const id = Number(cue.sample) || 0
  return Number.isSafeInteger(id) ? id : null
}

/** The sounds the piece's cues play. A cue's sound need not be on the field. */
export function cueSoundIds(score: { meta?: Record<string, unknown> }): number[] {
  return cuesIn(score).flatMap((cue) => {
    const id = savedCueSound(cue)
    return id === null ? [] : [id]
  })
}

/** Every sound the piece needs to sound: the ones it has a source for, and the ones its cues play. */
function soundIds(score: Score): number[] {
  const ids = score.sources.map((source) => Number(source.id)).filter((id) => Number.isSafeInteger(id))
  return [...new Set([...ids, ...cueSoundIds(score)])]
}

/**
 * The recipes a score needs to sound in a browser that has never seen it:
 * every made sound it has a sound for, and the made sounds those are made
 * from, each before whatever is made from it.
 */
export function madeSoundsIn(score: Score, made: MadeLibrary): MadeSound[] {
  const needed: MadeSound[] = []
  const seen = new Set<number>()
  const take = (sampleId: number) => {
    if (seen.has(sampleId) || !isMadeSampleId(sampleId)) return
    seen.add(sampleId)
    const sound = made.sound(sampleId)
    if (!sound) return
    if (sound.source !== null) take(sound.source)
    needed.push(sound)
  }
  for (const sampleId of soundIds(score)) take(sampleId)
  return needed
}

/**
 * The score with some of its sounds under other sample ids. A sound's id is
 * in the names of everything the score keeps for it (its source, its track,
 * the trim on that track and the level lane), so each of those is renamed,
 * wherever it is referred to.
 */
export function renumberSounds(score: unknown, ids: ReadonlyMap<number, number>): unknown {
  const names = new Map<string, string>()
  for (const [from, to] of ids) {
    if (from === to) continue
    names.set(sampleSourceId(from), sampleSourceId(to))
    names.set(brushTrackName(from), brushTrackName(to))
    names.set(brushTrimId(from), brushTrimId(to))
    names.set(brushLaneId(from), brushLaneId(to))
    if (isMadeSampleId(from)) names.set(madeSoundUrl(from), madeSoundUrl(to))
    if (isTakeSampleId(from)) names.set(takeUrl(from), takeUrl(to))
  }
  if (names.size === 0) return score
  const renamed = (value: unknown): unknown => {
    if (typeof value === 'string') return names.get(value) ?? value
    if (Array.isArray(value)) return value.map(renamed)
    if (!isRecord(value)) return value
    return Object.fromEntries(
      Object.entries(value).map(([key, inner]) => [names.get(key) ?? key, renamed(inner)]),
    )
  }
  return renamed(score)
}

/** The same recipe, whatever id each is kept under. */
function sameRecipe(a: MadeSound, b: MadeSound): boolean {
  return sameJson({ ...a, sampleId: 0 } as unknown as JsonValue, { ...b, sampleId: 0 } as unknown as JsonValue)
}

/**
 * The same sound: the same recipe, or the same generated sound, whatever key
 * each was last made in. A generated sound follows the key of the piece that
 * is open, so the one kept here may have moved since the session was saved;
 * it moves back when the session's own key is set.
 */
function sameSound(a: MadeSound, b: MadeSound): boolean {
  if (sameRecipe(a, b)) return true
  const [one, other] = [a.generated, b.generated]
  return (
    one !== undefined &&
    other !== undefined &&
    one.seed === other.seed &&
    one.kind === other.kind &&
    one.degree === other.degree
  )
}

/**
 * Brings a saved session's made sounds into this browser's library and
 * returns the score to open. A recipe this browser already has is used where
 * it is; one it lacks is added under its id; and where that id is taken by a
 * different sound (made here, in another session, or still being rendered
 * here) the recipe gets a fresh id.
 * The score is renumbered to match whatever moved, the takes in `moved`
 * (see `fetchTakes`) among it: a recipe made from one of those follows it.
 */
export function adoptMadeSounds(
  score: unknown,
  recipes: readonly unknown[],
  made: MadeLibrary,
  moved: ReadonlyMap<number, number> = new Map(),
): unknown {
  const ids = new Map<number, number>(moved)
  let next = made.nextSampleId()
  const adopted: MadeSound[] = []
  // A sound kept here stands in for one recipe of the session: two generated from the same seed stay two.
  const claimed = new Set<number>()
  for (const recipe of recipes) {
    if (!isMadeSound(recipe) || ids.has(recipe.sampleId)) continue
    // What it is made from may itself have moved: sources come first in the list.
    const source = recipe.source === null ? null : (ids.get(recipe.source) ?? recipe.source)
    // A recipe saved while a device went by another id is the one this browser keeps under the id of today.
    const wanted: MadeSound = { ...currentMadeSound(recipe), source }
    // Ids taken earlier in this opening are not in the library until the end.
    const here = made.sound(recipe.sampleId) ?? adopted.find((entry) => entry.sampleId === recipe.sampleId)
    // Under its own id, or under the one an earlier opening gave it; the very recipe before a
    // generated sound that has moved key since.
    const free = (entry: MadeSound | undefined, same: typeof sameSound): entry is MadeSound =>
      entry !== undefined && !claimed.has(entry.sampleId) && same(entry, wanted)
    const kept = [sameRecipe, sameSound]
      .map((same) => (free(here, same) ? here : made.snapshot.sounds.find((entry) => free(entry, same))))
      .find((entry) => entry !== undefined)
    if (kept) {
      claimed.add(kept.sampleId)
      ids.set(recipe.sampleId, kept.sampleId)
      continue
    }
    // Its id is taken here by a different sound: one that is kept, or one still being rendered.
    const taken = here !== undefined || made.isClaimed(recipe.sampleId)
    const sampleId = taken ? next++ : recipe.sampleId
    if (!taken) next = Math.max(next, sampleId + 1)
    ids.set(recipe.sampleId, sampleId)
    adopted.push({ ...wanted, sampleId })
  }
  for (const sound of adopted) made.saveSound(sound)
  return renumberSounds(score, ids)
}

// Recorded takes travel with the session ---------------------------------------------

function isNumber(value: unknown): value is number {
  return typeof value === 'number' && Number.isFinite(value)
}

/** Structural check for a take read back from a saved session. */
export function isSavedTake(value: unknown): value is SavedTake {
  return (
    isRecord(value) &&
    isNumber(value.sampleId) &&
    isTakeSampleId(value.sampleId) &&
    typeof value.uid === 'string' &&
    value.uid !== '' &&
    typeof value.name === 'string' &&
    isNumber(value.durationSec) &&
    isNumber(value.channelCount) &&
    isNumber(value.sampleRate) &&
    isNumber(value.createdAt)
  )
}

/** The takes a score needs the audio of: the ones it has sounds for, and the ones its made sounds are made from. */
export function takesIn(score: Score, made: MadeLibrary): number[] {
  const takes = new Set<number>()
  for (const sampleId of soundIds(score)) if (isTakeSampleId(sampleId)) takes.add(sampleId)
  for (const sound of madeSoundsIn(score, made)) {
    if (sound.source !== null && isTakeSampleId(sound.source)) takes.add(sound.source)
  }
  return [...takes]
}

/**
 * The takes a saved session names, read from it as it was saved: the same as
 * `takesIn`, from its own recipes rather than this browser's library. Not all
 * of them are in its `takes`: one whose audio the browser saving it no longer
 * had was left out (see `keepTakes`).
 */
export function takesNamedBy(saved: Pick<SavedSession, 'score' | 'made'>): number[] {
  const takes = new Set<number>()
  try {
    for (const sampleId of soundIds(parseScore(saved.score))) {
      if (isTakeSampleId(sampleId)) takes.add(sampleId)
    }
  } catch {
    // Not a score this build can read: opening it says so (`unpackSession`).
  }
  for (const recipe of saved.made) {
    if (isMadeSound(recipe) && recipe.source !== null && isTakeSampleId(recipe.source)) takes.add(recipe.source)
  }
  return [...takes]
}

/** What saving and opening need of this browser's takes (use-takes.ts). */
export interface TakeShelf {
  /** A take with the uid it keeps, given now if it had none; null for one this browser does not have. */
  identify(sampleId: number): Promise<(TakeSummary & { uid: string }) | null>
  audio(sampleId: number): Promise<PlanarAudio | null>
  /** The take here that has this uid, or null. */
  withUid(uid: string): Promise<number | null>
  /** A sample id no take here has had. */
  reserve(): Promise<number>
  /** Takes in a take from elsewhere and answers with its sample id here. */
  adopt(take: Omit<TakeSummary, 'id'> & { uid: string }, audio: PlanarAudio): Promise<number>
}

/**
 * Sees to it that the account has the audio of these takes, uploading the
 * ones it lacks, and answers with what the saved session says of each. A
 * take this browser no longer has the audio of is left out: its strokes are
 * silent wherever the session is opened, as they are here. One the account
 * will not store stops it, in a sentence that names the take.
 */
export async function keepTakes(
  server: Pick<SessionServer, 'takes' | 'uploadTake'>,
  shelf: TakeShelf,
  sampleIds: readonly number[],
): Promise<SavedTake[]> {
  const kept: SavedTake[] = []
  let inAccount: Set<string> | null = null
  for (const sampleId of sampleIds) {
    const take = await shelf.identify(sampleId)
    if (!take) continue
    inAccount ??= new Set(await server.takes())
    if (!inAccount.has(take.uid)) {
      const audio = await shelf.audio(sampleId)
      if (!audio) continue
      try {
        // As it was recorded: 32-bit float, at the rate it was captured at.
        await server.uploadTake(take.uid, wavBlob(audio, { bitDepth: 32 }))
      } catch (error) {
        // A refusal of the audio itself says nothing of which sound it was, and a session can have many.
        if (!(error instanceof ServerError) || error.status !== 422) throw error
        throw new ServerError(`“${take.name}” could not be stored. ${error.message}`, 422)
      }
      inAccount.add(take.uid)
    }
    const { id: _id, ...summary } = take
    kept.push({ ...summary, sampleId })
  }
  return kept
}

/**
 * Brings a saved session's takes into this browser and answers where each
 * went: the sample id the saved score names it by, to its sample id here. A
 * take already here (this browser recorded it, or opened it before) is used
 * where it is; another is fetched from the account and kept here under a free
 * id. One the account no longer has, and one the session names but lists
 * nothing for (`named`, from `takesNamedBy`), get a free id with nothing
 * behind them, so their strokes are silent and not played with whichever take
 * here happens to have their number.
 */
export async function fetchTakes(
  server: Pick<SessionServer, 'takeAudio'>,
  shelf: TakeShelf,
  takes: readonly unknown[],
  named: readonly number[] = [],
): Promise<Map<number, number>> {
  const moved = new Map<number, number>()
  for (const take of takes) {
    if (!isSavedTake(take) || moved.has(take.sampleId)) continue
    let here = await shelf.withUid(take.uid)
    if (here === null) {
      const audio = await takeAudio(server, take.uid)
      const { sampleId: _sampleId, ...summary } = take
      here = audio
        ? await shelf.adopt({ ...summary, sampleRate: audio.sampleRate, channelCount: audio.channels.length }, audio)
        : await shelf.reserve()
    }
    moved.set(take.sampleId, here)
  }
  for (const sampleId of named) {
    if (!moved.has(sampleId)) moved.set(sampleId, await shelf.reserve())
  }
  return moved
}

/** A take's audio from the account; null when it is not there or cannot be read. Anything else that goes wrong is thrown. */
async function takeAudio(server: Pick<SessionServer, 'takeAudio'>, uid: string): Promise<PlanarAudio | null> {
  let wav: ArrayBuffer
  try {
    wav = await server.takeAudio(uid)
  } catch (error) {
    if (error instanceof ServerError && error.status === 404) return null
    throw error
  }
  try {
    const audio = decodeWav(wav)
    return audio.channels.length > 0 && audio.channels[0].length > 0 ? audio : null
  } catch {
    return null
  }
}

// The takes of a session in a file ----------------------------------------------------

/**
 * Stands where the account does while a session's takes are gathered for a
 * file (`keepTakes`): a file has none of them yet, so each one's audio is
 * asked for, and kept in `audio` under its uid for `packSessionFile`.
 */
export function takesForFile(): {
  server: Pick<SessionServer, 'takes' | 'uploadTake'>
  audio: Map<string, Blob>
} {
  const audio = new Map<string, Blob>()
  return {
    audio,
    server: {
      takes: async () => [],
      uploadTake: async (uid, wav) => void audio.set(uid, wav),
    },
  }
}

/**
 * Stands where the account does while a session read from a file is opened
 * (`fetchTakes`): a take's audio is the file's, and one the file does not
 * carry is one that is not there.
 */
export function takesFromFile(file: { audio(uid: string): ArrayBuffer | null }): Pick<SessionServer, 'takeAudio'> {
  return {
    takeAudio: async (uid) => {
      const wav = file.audio(uid)
      if (!wav) throw new ServerError('The file does not carry this take.', 404)
      return wav
    },
  }
}

/** What is saved of the arrangement on the field; `takes` is what `keepTakes` answered for `takesIn` of it. */
export function packSession(
  serialized: string,
  made: MadeLibrary,
  takes: readonly SavedTake[] = [],
): Pick<SessionDraft, 'score' | 'made' | 'takes'> {
  const score = parseScore(serialized)
  return { score: JSON.parse(serialized) as unknown, made: madeSoundsIn(score, made), takes }
}

/**
 * The score of a saved session, ready to take the arrangement's place, with
 * its made sounds in this browser's library and its takes under the ids
 * `moved` gives them here (see `fetchTakes`). Throws what to tell the person
 * when it is not something this app saved.
 */
export function unpackSession(
  saved: Pick<SavedSession, 'score' | 'made'>,
  made: MadeLibrary,
  moved: ReadonlyMap<number, number> = new Map(),
): Score {
  let score: Score
  try {
    // Checked as it was saved before anything is added to the library for it.
    if (!isArrangementScore(parseScore(saved.score))) throw new Error('not an arrangement')
    score = parseScore(adoptMadeSounds(saved.score, saved.made, made, moved))
  } catch {
    throw new Error('This saved session cannot be read by this version of the app.')
  }
  return score
}

/** Whether a saved session is one this app saved, before anything is fetched or kept for it. */
export function isReadableSession(saved: Pick<SavedSession, 'score'>): boolean {
  try {
    return isArrangementScore(parseScore(saved.score))
  } catch {
    return false
  }
}
