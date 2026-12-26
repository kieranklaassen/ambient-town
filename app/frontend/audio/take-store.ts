// Where recorded takes are kept so they outlive the page: the browser's
// IndexedDB, as the float PCM that was captured. The arrangement only names a
// take (`take:<n>`); this is where its audio is. A browser that refuses
// storage (a sandboxed frame, private browsing in some) gets a store that
// lasts as long as the page does.
//
// Two object stores, so listing the takes never reads their audio:
//   takes   one summary per take, by sample id
//   audio   the PCM, by the same id

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import type { TakeNote } from './take-notes'

export const TAKE_DATABASE = 'ambient-live-takes'
export const TAKE_DATABASE_VERSION = 1
const SUMMARIES = 'takes'
const AUDIO = 'audio'

/** What the browser lists about a take. */
export interface TakeSummary {
  /** Sample id (`takeSampleId`). */
  id: number
  name: string
  durationSec: number
  channelCount: number
  sampleRate: number
  /** Milliseconds since the epoch. */
  createdAt: number
  /**
   * What the take is called outside this browser, where sample ids mean
   * nothing: given the first time a session that uses it is saved to the
   * account (see saved-sessions.ts), and kept from then on.
   */
  uid?: string
  /** What was played in it, for a take of the keys that was kept (take-notes.ts): with the bends, presses and slides of its fingers. */
  notes?: readonly TakeNote[]
}

/** A uid for a take: a UUID, also where the page is not a secure context and the browser hands none out. */
export function newTakeUid(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') return crypto.randomUUID()
  const hex = (count: number) =>
    Array.from({ length: count }, () => Math.floor(Math.random() * 16).toString(16)).join('')
  return `${hex(8)}-${hex(4)}-4${hex(3)}-${'89ab'[Math.floor(Math.random() * 4)]}${hex(3)}-${hex(12)}`
}

export interface TakeStore {
  /** False when takes are only kept until the page closes. */
  readonly persistent: boolean
  /** Every take, oldest first. */
  list(): Promise<TakeSummary[]>
  audio(id: number): Promise<PlanarAudio | null>
  put(summary: TakeSummary, audio: PlanarAudio): Promise<void>
  rename(id: number, name: string): Promise<void>
  /** Gives a take the uid it keeps. */
  identify(id: number, uid: string): Promise<void>
  delete(id: number): Promise<void>
}

function oldestFirst(takes: TakeSummary[]): TakeSummary[] {
  return takes.sort((a, b) => a.createdAt - b.createdAt || a.id - b.id)
}

/** Takes held in memory: what a browser without storage gets, and what tests use. */
export class MemoryTakeStore implements TakeStore {
  readonly persistent = false
  private readonly takes = new Map<number, { summary: TakeSummary; audio: PlanarAudio }>()

  async list(): Promise<TakeSummary[]> {
    return oldestFirst([...this.takes.values()].map((take) => take.summary))
  }

  async audio(id: number): Promise<PlanarAudio | null> {
    return this.takes.get(id)?.audio ?? null
  }

  async put(summary: TakeSummary, audio: PlanarAudio): Promise<void> {
    this.takes.set(summary.id, { summary, audio })
  }

  async rename(id: number, name: string): Promise<void> {
    const take = this.takes.get(id)
    if (take) take.summary = { ...take.summary, name }
  }

  async identify(id: number, uid: string): Promise<void> {
    const take = this.takes.get(id)
    if (take) take.summary = { ...take.summary, uid }
  }

  async delete(id: number): Promise<void> {
    this.takes.delete(id)
  }
}

function settled<T>(request: IDBRequest<T>): Promise<T> {
  return new Promise((resolve, reject) => {
    request.onsuccess = () => resolve(request.result)
    request.onerror = () => reject(request.error ?? new Error('The take store refused a request'))
  })
}

function finished(transaction: IDBTransaction): Promise<void> {
  return new Promise((resolve, reject) => {
    transaction.oncomplete = () => resolve()
    transaction.onabort = () =>
      reject(transaction.error ?? new Error('The take store dropped a change'))
    transaction.onerror = () =>
      reject(transaction.error ?? new Error('The take store dropped a change'))
  })
}

/** Takes in the browser's IndexedDB. */
export class IndexedDbTakeStore implements TakeStore {
  readonly persistent = true
  private readonly database: IDBDatabase

  constructor(database: IDBDatabase) {
    this.database = database
  }

  static async open(factory: IDBFactory): Promise<IndexedDbTakeStore> {
    const request = factory.open(TAKE_DATABASE, TAKE_DATABASE_VERSION)
    request.onupgradeneeded = () => {
      const database = request.result
      if (!database.objectStoreNames.contains(SUMMARIES)) {
        database.createObjectStore(SUMMARIES, { keyPath: 'id' })
      }
      if (!database.objectStoreNames.contains(AUDIO)) database.createObjectStore(AUDIO)
    }
    return new IndexedDbTakeStore(await settled(request))
  }

  async list(): Promise<TakeSummary[]> {
    const store = this.database.transaction(SUMMARIES, 'readonly').objectStore(SUMMARIES)
    return oldestFirst((await settled(store.getAll())) as TakeSummary[])
  }

  async audio(id: number): Promise<PlanarAudio | null> {
    const store = this.database.transaction(AUDIO, 'readonly').objectStore(AUDIO)
    const audio = (await settled(store.get(id))) as PlanarAudio | undefined
    return audio ?? null
  }

  async put(summary: TakeSummary, audio: PlanarAudio): Promise<void> {
    const transaction = this.database.transaction([SUMMARIES, AUDIO], 'readwrite')
    transaction.objectStore(SUMMARIES).put(summary)
    transaction
      .objectStore(AUDIO)
      .put({ sampleRate: audio.sampleRate, channels: [...audio.channels] }, summary.id)
    await finished(transaction)
  }

  async rename(id: number, name: string): Promise<void> {
    await this.amend(id, { name })
  }

  async identify(id: number, uid: string): Promise<void> {
    await this.amend(id, { uid })
  }

  private async amend(id: number, change: Partial<Pick<TakeSummary, 'name' | 'uid'>>): Promise<void> {
    const transaction = this.database.transaction(SUMMARIES, 'readwrite')
    const store = transaction.objectStore(SUMMARIES)
    const summary = (await settled(store.get(id))) as TakeSummary | undefined
    if (summary) store.put({ ...summary, ...change })
    await finished(transaction)
  }

  async delete(id: number): Promise<void> {
    const transaction = this.database.transaction([SUMMARIES, AUDIO], 'readwrite')
    transaction.objectStore(SUMMARIES).delete(id)
    transaction.objectStore(AUDIO).delete(id)
    await finished(transaction)
  }
}

function browserDatabases(): IDBFactory | null {
  try {
    return typeof indexedDB === 'undefined' ? null : indexedDB
  } catch {
    // Reading the global can throw where storage is blocked outright.
    return null
  }
}

/** The browser's take store, or one in memory when it has none to give. */
export async function openTakeStore(
  factory: IDBFactory | null = browserDatabases(),
): Promise<TakeStore> {
  if (!factory) return new MemoryTakeStore()
  try {
    return await IndexedDbTakeStore.open(factory)
  } catch {
    return new MemoryTakeStore()
  }
}

/**
 * The audio as it is kept: a take whose channels are the same sample for
 * sample (a mono source, with no stereo effect on it) is kept as one.
 */
export function compactTake(audio: PlanarAudio): PlanarAudio {
  const [left, right] = audio.channels
  if (!left || !right || audio.channels.length !== 2 || left.length !== right.length) return audio
  for (let i = 0; i < left.length; i += 1) {
    if (left[i] !== right[i]) return audio
  }
  return { sampleRate: audio.sampleRate, channels: [left] }
}
