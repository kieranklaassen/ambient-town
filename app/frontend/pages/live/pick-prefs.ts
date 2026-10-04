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
// `sample:local:<name>`.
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

function writeList(storage: StorageLike | null, key: string, list: readonly string[]): void {
  try {
    storage?.setItem(key, JSON.stringify(list))
  } catch {
    // Storage full or blocked: it holds for this visit only.
  }
}

export interface PickPrefsSnapshot {
  starred: ReadonlySet<string>
  /** Newest first. */
  recent: readonly string[]
}

/** Stars and recent picks, read once from storage and written back on every change. */
export interface PickPrefs {
  getSnapshot(): PickPrefsSnapshot
  subscribe(listener: () => void): () => void
  toggleStar(key: string): void
  setStarred(key: string, on: boolean): void
  /** Puts a pick at the head of Recent. */
  noteRecent(key: string): void
  /** Lets go of a thing that is no more: its star, and its place in Recent. */
  forget(key: string): void
}

export function createPickPrefs(storage: StorageLike | null): PickPrefs {
  let snapshot: PickPrefsSnapshot = {
    starred: new Set(readList(storage, STARRED_STORAGE_KEY)),
    recent: readList(storage, RECENT_STORAGE_KEY).slice(0, RECENT_LIMIT),
  }
  const listeners = new Set<() => void>()
  const set = (next: PickPrefsSnapshot) => {
    snapshot = next
    for (const listener of listeners) listener()
  }
  const setStarred = (key: string, on: boolean) => {
    if (snapshot.starred.has(key) === on) return
    const starred = new Set(snapshot.starred)
    if (on) starred.add(key)
    else starred.delete(key)
    writeList(storage, STARRED_STORAGE_KEY, [...starred])
    set({ ...snapshot, starred })
  }
  return {
    getSnapshot: () => snapshot,
    subscribe: (listener) => {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
    setStarred,
    toggleStar: (key) => setStarred(key, !snapshot.starred.has(key)),
    noteRecent: (key) => {
      if (snapshot.recent[0] === key) return
      const recent = [key, ...snapshot.recent.filter((other) => other !== key)].slice(0, RECENT_LIMIT)
      writeList(storage, RECENT_STORAGE_KEY, recent)
      set({ ...snapshot, recent })
    },
    forget: (key) => {
      setStarred(key, false)
      if (!snapshot.recent.includes(key)) return
      const recent = snapshot.recent.filter((other) => other !== key)
      writeList(storage, RECENT_STORAGE_KEY, recent)
      set({ ...snapshot, recent })
    },
  }
}

function browserStorage(): StorageLike | null {
  try {
    return typeof window === 'undefined' ? null : window.localStorage
  } catch {
    return null
  }
}

let shared: PickPrefs | null = null

/** The one store every picker and list on the page reads, so a star set in one shows in the others. */
export function pickPrefs(): PickPrefs {
  shared ??= createPickPrefs(browserStorage())
  return shared
}

/** Forgets the shared store, so the next read starts from storage again: for tests. */
export function resetPickPrefs(): void {
  shared = null
}
