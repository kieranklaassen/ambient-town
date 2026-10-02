// Sessions saved to the account. The arrangement on the field is always kept
// in this browser (arrangement-storage.ts); signed in, it can also be saved to
// the server under a name and opened again, here or in another browser.
//
// A saved session is the score document as it stands, with the recipes of the
// made sounds it uses beside it: those live in a browser's own storage
// (made-library.ts), so another browser would otherwise have strokes that name
// sounds it never made.
//
// This module is the part with no React in it: what the server is asked, what
// is remembered about the session on the field, and how a saved session's
// made sounds are brought into the browser that opens it.

import { parseScore, sameJson, type JsonValue, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import {
  brushLaneId,
  brushTrackName,
  brushTrimId,
  isArrangementScore,
  sampleSourceId,
} from '@/audio/arrangement-score'
import { isMadeSampleId, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'

import { isMadeSound, type MadeLibrary } from './made-library'

/** Who is signed in, as the page shows it. */
export interface Account {
  email: string
}

/** A saved session as the list shows it. */
export interface SavedSummary {
  id: number
  name: string
  /** When it was last saved, as ISO 8601. */
  updatedAt: string
}

/** A saved session with everything in it, as the server hands it back. */
export interface SavedSession extends SavedSummary {
  score: unknown
  made: readonly unknown[]
}

/** What is sent to be saved: over the session `id` names, or as a new one without it. */
export interface SessionDraft {
  id?: number
  name: string
  score: unknown
  made: readonly MadeSound[]
}

/** The longest name the server takes. */
export const SESSION_NAME_LENGTH = 80

/** The server said no, or could not be reached (`status` 0). The message is one a person can read. */
export class ServerError extends Error {
  constructor(
    message: string,
    readonly status: number,
  ) {
    super(message)
    this.name = 'ServerError'
  }
}

/** What the page asks of the Rails app. The static build has none of this. */
export interface SessionServer {
  signIn(email: string, password: string): Promise<Account>
  signOut(): Promise<void>
  /** The account's saved sessions, latest first. */
  list(): Promise<SavedSummary[]>
  open(id: number): Promise<SavedSession>
  save(draft: SessionDraft): Promise<SavedSummary>
  remove(id: number): Promise<void>
}

function csrfToken(): string {
  return document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? ''
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function summaryFrom(value: unknown): SavedSummary {
  if (!isRecord(value) || typeof value.id !== 'number' || typeof value.name !== 'string') {
    throw new ServerError('The server answered with something that is not a saved session.', 200)
  }
  return {
    id: value.id,
    name: value.name,
    updatedAt: typeof value.updated_at === 'string' ? value.updated_at : '',
  }
}

/** The Rails app, reached with `fetch`: nothing navigates, so what is playing carries on. */
export function railsSessionServer(
  send: typeof fetch = (input, init) => fetch(input, init),
): SessionServer {
  async function request(method: string, path: string, body?: unknown): Promise<unknown> {
    let response: Response
    try {
      response = await send(path, {
        method,
        credentials: 'same-origin',
        headers: {
          Accept: 'application/json',
          'Content-Type': 'application/json',
          'X-CSRF-Token': csrfToken(),
        },
        ...(body === undefined ? {} : { body: JSON.stringify(body) }),
      })
    } catch {
      throw new ServerError('The server could not be reached. Nothing was lost: this browser still has the session.', 0)
    }
    if (response.status === 204) return null
    let answer: unknown = null
    try {
      answer = await response.json()
    } catch {
      // No body, or not JSON: the status says what happened.
    }
    if (!response.ok) {
      const said = isRecord(answer) && typeof answer.error === 'string' ? answer.error : null
      throw new ServerError(said ?? `The server answered ${response.status}.`, response.status)
    }
    return answer
  }

  return {
    async signIn(email, password) {
      const answer = await request('POST', '/session', { email_address: email, password })
      const account = isRecord(answer) ? answer.account : null
      if (!isRecord(account) || typeof account.email !== 'string') {
        throw new ServerError('The server did not say who signed in.', 200)
      }
      return { email: account.email }
    },
    async signOut() {
      await request('DELETE', '/session')
    },
    async list() {
      const answer = await request('GET', '/arrangements')
      const listed = isRecord(answer) && Array.isArray(answer.arrangements) ? answer.arrangements : []
      return listed.map(summaryFrom)
    },
    async open(id) {
      const answer = await request('GET', `/arrangements/${id}`)
      const made = isRecord(answer) && Array.isArray(answer.made) ? answer.made : []
      return { ...summaryFrom(answer), score: (answer as Record<string, unknown>).score, made }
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
  }
}

// Which saved session is on the field ------------------------------------------------

export const SESSION_LINK_KEY = 'ambient-live.session'

/** The saved session the arrangement on the field was opened from or last saved to. */
export interface SessionLink {
  id: number
  name: string
  /** Changed since it was last saved to the account (the browser has the changes either way). */
  edited: boolean
}

export function readSessionLink(storage: StorageLike | null): SessionLink | null {
  try {
    const saved = JSON.parse(storage?.getItem(SESSION_LINK_KEY) ?? 'null') as unknown
    if (!isRecord(saved) || typeof saved.id !== 'number' || typeof saved.name !== 'string') return null
    return { id: saved.id, name: saved.name, edited: saved.edited === true }
  } catch {
    return null
  }
}

export function storeSessionLink(storage: StorageLike | null, link: SessionLink | null): void {
  try {
    if (link) storage?.setItem(SESSION_LINK_KEY, JSON.stringify(link))
    else storage?.removeItem(SESSION_LINK_KEY)
  } catch {
    // Storage blocked: the link lasts as long as the page.
  }
}

/** A name as it will be saved, or null when there is nothing left of it. */
export function sessionName(typed: string): string | null {
  const name = typed.replace(/\s+/g, ' ').trim().slice(0, SESSION_NAME_LENGTH).trim()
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

function soundIds(score: Score): number[] {
  return score.sources.map((source) => Number(source.id)).filter((id) => Number.isSafeInteger(id))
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
 * Brings a saved session's made sounds into this browser's library and
 * returns the score to open. A recipe this browser already has is used where
 * it is; one it lacks is added under its id; and where that id is taken by a
 * different sound (made here, in another session) the recipe gets a fresh id.
 * The score is renumbered to match whatever moved.
 */
export function adoptMadeSounds(
  score: unknown,
  recipes: readonly unknown[],
  made: MadeLibrary,
): unknown {
  const ids = new Map<number, number>()
  let next = made.nextSampleId()
  const adopted: MadeSound[] = []
  for (const recipe of recipes) {
    if (!isMadeSound(recipe) || ids.has(recipe.sampleId)) continue
    // What it is made from may itself have moved: sources come first in the list.
    const source = recipe.source === null ? null : (ids.get(recipe.source) ?? recipe.source)
    const wanted: MadeSound = { ...recipe, source }
    const here = made.sound(recipe.sampleId)
    // Under its own id, or under the one an earlier opening gave it.
    const kept =
      here && sameRecipe(here, wanted) ? here : made.snapshot.sounds.find((entry) => sameRecipe(entry, wanted))
    if (kept) {
      ids.set(recipe.sampleId, kept.sampleId)
      continue
    }
    const sampleId = here ? next++ : recipe.sampleId
    if (!here) next = Math.max(next, sampleId + 1)
    ids.set(recipe.sampleId, sampleId)
    adopted.push({ ...wanted, sampleId })
  }
  for (const sound of adopted) made.saveSound(sound)
  return renumberSounds(score, ids)
}

/** What is saved of the arrangement on the field. */
export function packSession(serialized: string, made: MadeLibrary): Pick<SessionDraft, 'score' | 'made'> {
  const score = parseScore(serialized)
  return { score: JSON.parse(serialized) as unknown, made: madeSoundsIn(score, made) }
}

/**
 * The score of a saved session, ready to take the arrangement's place, with
 * its made sounds in this browser's library. Throws what to tell the person
 * when it is not something this app saved.
 */
export function unpackSession(saved: Pick<SavedSession, 'score' | 'made'>, made: MadeLibrary): Score {
  let score: Score
  try {
    // Checked as it was saved before anything is added to the library for it.
    if (!isArrangementScore(parseScore(saved.score))) throw new Error('not an arrangement')
    score = parseScore(adoptMadeSounds(saved.score, saved.made, made))
  } catch {
    throw new Error('This saved session cannot be read by this version of the app.')
  }
  return score
}
