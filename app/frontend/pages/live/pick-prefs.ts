import type { StorageLike } from '@kieranklaassen/live-mix'

import { currentPickKey } from '@/audio/device-ids'

import { effectPresetName } from './made-library'

// What a person starred and what they picked lately, for the pickers' Starred
// and Recent chips. Both are the person's own, kept like the colour scheme:
// in the browser, not in the arrangement.
//
// A key names one thing across every picker: `device:<id>` for an effect or
// an instrument, `preset:<deviceId>:<preset>` for a device's preset,
// `sound:<id>` for a factory sound, `chain:<id>` for a factory chain and
// `sample:<id>` for a sample to paint with. A file from a local folder is
// given a new id on every visit (a negative one), so it goes by its name:
// `sample:local:<name>`. A visual style or a bend is `visual:<id>`, a preset
// of a style `visual-preset:<style>/<preset>` and a look the person saved
// `visual-look:<id>` (`visual-looks.ts`).
//
// A device that was renamed keeps its stars: a key read from storage is moved
// on to the device's id of today, and written back under it with the next
// change. A preset goes by its name as it is kept (`effectPresetName`), so
// the spelling of its spaces, which never made it another preset, never makes
// it another key either.

export const STARRED_STORAGE_KEY = 'ambient-live.starred'
export const RECENT_STORAGE_KEY = 'ambient-live.recent'
/** How many picks Recent remembers. */
export const RECENT_LIMIT = 24

const PRESET = 'preset:'

// A plug-in's id has colons of its own, so a key read back cannot tell the id
// from the name. The spaces of both are spelt one way, here and there alike.
const presetTail = (tail: string) => `${PRESET}${effectPresetName(tail)}`

export const deviceKey = (id: string) => `device:${id}`
export const presetKey = (deviceId: string, preset: string) => presetTail(`${deviceId}:${effectPresetName(preset)}`)
export const soundKey = (id: string) => `sound:${id}`
export const chainKey = (id: string) => `chain:${id}`
export const sampleKey = (id: number, name = '') => (id < 0 ? `sample:local:${name}` : `sample:${id}`)

/** A key read from storage under the id and the spelling of today. */
function currentKey(key: string): string {
  const moved = currentPickKey(key)
  return moved.startsWith(PRESET) ? presetTail(moved.slice(PRESET.length)) : moved
}

function readList(storage: StorageLike | null, key: string): string[] {
  try {
    const parsed: unknown = JSON.parse(storage?.getItem(key) ?? '[]')
    if (!Array.isArray(parsed)) return []
    // The same thing kept under two ids (one of them a former one) is kept once, where it first stood.
    return [...new Set(parsed.filter((entry): entry is string => typeof entry === 'string').map(currentKey))]
  } catch {
    return []
  }
}

/** False when the list did not get into storage. */
function writeList(storage: StorageLike | null, key: string, list: readonly string[]): boolean {
  if (!storage) return false
  try {
    storage.setItem(key, JSON.stringify(list))
    return true
  } catch {
    // Storage full or blocked: it holds for this visit only.
    return false
  }
}

const sameList = (a: readonly string[], b: readonly string[]) =>
  a.length === b.length && a.every((entry, index) => entry === b[index])

export interface PickPrefsSnapshot {
  starred: ReadonlySet<string>
  /** Newest first. */
  recent: readonly string[]
}

/**
 * Stars and recent picks, kept in storage. Another tab of the app keeps the
 * same two lists, so the list in storage is the one a change is made to: it
 * is read again before every change and written back with it.
 */
export interface PickPrefs {
  getSnapshot(): PickPrefsSnapshot
  subscribe(listener: () => void): () => void
  toggleStar(key: string): void
  setStarred(key: string, on: boolean): void
  /** Puts a pick at the head of Recent. */
  noteRecent(key: string): void
  /** Lets go of a thing that is no more: its star, and its place in Recent. */
  forget(key: string): void
  /** Takes up what storage holds now: another tab of the app wrote to it. */
  reload(): void
}

export function createPickPrefs(storage: StorageLike | null): PickPrefs {
  let snapshot: PickPrefsSnapshot = {
    starred: new Set(readList(storage, STARRED_STORAGE_KEY)),
    recent: readList(storage, RECENT_STORAGE_KEY).slice(0, RECENT_LIMIT),
  }
  // The lists whose last write did not get into storage: what this tab holds
  // of them is in no storage to read back, so it is left as it is.
  const unsaved = new Set<string>()
  const write = (key: string, list: readonly string[]) => {
    if (writeList(storage, key, list)) unsaved.delete(key)
    else unsaved.add(key)
  }
  const listeners = new Set<() => void>()
  const set = (next: PickPrefsSnapshot) => {
    if (next === snapshot) return
    snapshot = next
    for (const listener of listeners) listener()
  }
  /** The two lists as storage holds them now; the snapshot itself where no other tab has written since. */
  const stored = (): PickPrefsSnapshot => {
    let { starred, recent } = snapshot
    if (!unsaved.has(STARRED_STORAGE_KEY)) {
      const list = readList(storage, STARRED_STORAGE_KEY)
      if (!sameList(list, [...starred])) starred = new Set(list)
    }
    if (!unsaved.has(RECENT_STORAGE_KEY)) {
      const list = readList(storage, RECENT_STORAGE_KEY).slice(0, RECENT_LIMIT)
      if (!sameList(list, recent)) recent = list
    }
    return starred === snapshot.starred && recent === snapshot.recent ? snapshot : { starred, recent }
  }
  const setStarred = (key: string, on: boolean) => {
    const from = stored()
    if (from.starred.has(key) === on) return set(from)
    const starred = new Set(from.starred)
    if (on) starred.add(key)
    else starred.delete(key)
    write(STARRED_STORAGE_KEY, [...starred])
    set({ ...from, starred })
  }
  return {
    getSnapshot: () => snapshot,
    subscribe: (listener) => {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
    setStarred,
    // The star as the page shows it is the one the person turns round.
    toggleStar: (key) => setStarred(key, !snapshot.starred.has(key)),
    noteRecent: (key) => {
      const from = stored()
      if (from.recent[0] === key) return set(from)
      const recent = [key, ...from.recent.filter((other) => other !== key)].slice(0, RECENT_LIMIT)
      write(RECENT_STORAGE_KEY, recent)
      set({ ...from, recent })
    },
    forget: (key) => {
      // Taking the star off has read both lists again.
      setStarred(key, false)
      if (!snapshot.recent.includes(key)) return
      const recent = snapshot.recent.filter((other) => other !== key)
      write(RECENT_STORAGE_KEY, recent)
      set({ ...snapshot, recent })
    },
    reload: () => set(stored()),
  }
}

/** What tells of a write to storage from another tab: the window. */
interface StorageEvents {
  addEventListener(type: 'storage', listener: (event: { key: string | null }) => void): void
  removeEventListener(type: 'storage', listener: (event: { key: string | null }) => void): void
}

/**
 * Keeps the stars and recent picks in step with the other tabs of the app, so
 * a list that is open shows a star as another tab sets it. A storage event
 * comes only from another tab, with the key that was written, or none when
 * everything was cleared. Returns what stops it.
 */
export function followOtherTabs(prefs: PickPrefs, events: StorageEvents): () => void {
  const heard = (event: { key: string | null }) => {
    if (event.key === STARRED_STORAGE_KEY || event.key === RECENT_STORAGE_KEY || event.key === null) prefs.reload()
  }
  events.addEventListener('storage', heard)
  return () => events.removeEventListener('storage', heard)
}

function browserStorage(): StorageLike | null {
  try {
    return typeof window === 'undefined' ? null : window.localStorage
  } catch {
    return null
  }
}

let shared: PickPrefs | null = null
let unfollow: (() => void) | null = null

/** The one store every picker and list on the page reads, so a star set in one shows in the others. */
export function pickPrefs(): PickPrefs {
  if (!shared) {
    shared = createPickPrefs(browserStorage())
    // It is there for as long as the page is, and listens to the other tabs for as long.
    if (typeof window !== 'undefined') unfollow = followOtherTabs(shared, window)
  }
  return shared
}

/** Forgets the shared store, so the next read starts from storage again: for tests. */
export function resetPickPrefs(): void {
  unfollow?.()
  unfollow = null
  shared = null
}
