// What a station keeps between visits, and between a page and its reload.
//
// For the browser, in `localStorage`: the answer to the offer (Control mode
// or Play here), so a phone made a remote once is a remote the next time
// without a question, and an id of the browser's own, by which a station
// knows that the main station is another tab beside it.
//
// For the page, in `sessionStorage`, which a reload keeps and another tab
// does not share: the station's id, the claim it holds with the time it was
// last on the line (a page that reloads within the roster's thirty seconds
// claims with the time it had), and an answer that holds for this page only.
// A duplicated tab starts with a copy of all of it; the roster notices and
// gives the copy an id of its own (`roster.ts`).
//
// Every read and write swallows a storage that is blocked or full: the
// station then works for this visit only.

import type { StorageLike } from '@kieranklaassen/live-mix'

export const STATION_CHOICE_KEY = 'ambient-live.station'
export const STATION_BROWSER_KEY = 'ambient-live.station-browser'
export const STATION_PAGE_KEY = 'ambient-live.station-page'

/** The two answers to the offer: `control` is Control mode, `play` is Play here. */
export type StationChoice = 'control' | 'play'

/** What a page keeps of the station it is. */
export interface StationPage {
  id: string
  /** The server's time of the claim it holds; null when it holds none. */
  claimedAt: number | null
  /** When the page was last on the line, by its own clock in milliseconds. */
  seenAt: number | null
  /** An answer that holds for this page only. */
  choice: StationChoice | null
}

/** The shape the channel takes for a station's id. */
const ID = /^[A-Za-z0-9_-]{1,64}$/

/** An id in the letters the channel takes, for a station or a browser. */
export function newStationId(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') return crypto.randomUUID()
  return Array.from({ length: 32 }, () => Math.floor(Math.random() * 16).toString(16)).join('')
}

function choiceOf(value: unknown): StationChoice | null {
  return value === 'control' || value === 'play' ? value : null
}

function timeOf(value: unknown): number | null {
  return typeof value === 'number' && Number.isFinite(value) ? value : null
}

export function readStoredChoice(storage: StorageLike | null): StationChoice | null {
  try {
    return choiceOf(storage?.getItem(STATION_CHOICE_KEY))
  } catch {
    return null
  }
}

/** Remembers the answer for this browser; null forgets it. */
export function storeChoice(storage: StorageLike | null, choice: StationChoice | null): void {
  try {
    if (choice === null) storage?.removeItem(STATION_CHOICE_KEY)
    else storage?.setItem(STATION_CHOICE_KEY, choice)
  } catch {
    // Storage full or blocked: the answer holds for this visit only.
  }
}

/** The browser's id, made the first time it is asked for. */
export function readBrowserId(storage: StorageLike | null): string {
  try {
    const stored = storage?.getItem(STATION_BROWSER_KEY)
    if (stored != null && ID.test(stored)) return stored
  } catch {
    // Blocked: an id for this visit, below.
  }
  const id = newStationId()
  try {
    storage?.setItem(STATION_BROWSER_KEY, id)
  } catch {
    // Storage full or blocked: every page of this browser then looks like another browser's.
  }
  return id
}

/** What the page kept, or a station with a new id that holds nothing. A new id is not written until the roster stores the page. */
export function readStationPage(storage: StorageLike | null): StationPage {
  try {
    const stored = storage?.getItem(STATION_PAGE_KEY)
    const page = stored == null ? null : (JSON.parse(stored) as Partial<Record<keyof StationPage, unknown>> | null)
    if (page && typeof page.id === 'string' && ID.test(page.id)) {
      return { id: page.id, claimedAt: timeOf(page.claimedAt), seenAt: timeOf(page.seenAt), choice: choiceOf(page.choice) }
    }
  } catch {
    // Blocked, or not what this wrote: a new station, below.
  }
  return { id: newStationId(), claimedAt: null, seenAt: null, choice: null }
}

export function storeStationPage(storage: StorageLike | null, page: StationPage): void {
  try {
    storage?.setItem(STATION_PAGE_KEY, JSON.stringify(page))
  } catch {
    // Storage full or blocked: a reload is a new station.
  }
}
