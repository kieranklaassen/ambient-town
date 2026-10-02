// Where rendered audio is kept so it outlives the page: a factory sound is a
// recipe that takes up to a second to render, and without this every visit
// rendered it again. The browser's IndexedDB holds the float PCM as it was
// rendered, under the job's key (render-jobs.ts), with what the lists and
// the field draw of it (its "look": peaks, kind, length), so a sound can be
// shown before its audio is read. A browser that refuses storage (a
// sandboxed frame, private browsing in some) gets a store that keeps nothing.
//
// Two object stores, so listing what is kept never reads audio:
//   entries  one per render: its key, size, when it was last used, its look
//   audio    the PCM, by the same key
//
// The store has a size it keeps under: what was used longest ago goes first.

import type { PlanarAudio, SoundAnalysis, WaveformPeaks } from '@kieranklaassen/live-mix'

import { audioBytes, compactAudio } from './render-jobs'

export const RENDER_DATABASE = 'ambient-live-renders'
export const RENDER_DATABASE_VERSION = 1
const ENTRIES = 'entries'
const AUDIO = 'audio'

/** How long after a read the store writes down that the render was used, in milliseconds. */
const USES_WRITTEN_AFTER_MS = 2000

/** What is kept on disk before the least recently used renders go: about three times the factory sounds. */
export const RENDER_STORE_BUDGET_BYTES = 512 * 1024 * 1024

/** What a list row and a stroke on the field show of a sound, without its audio. */
export interface SoundLook {
  peaks: WaveformPeaks | null
  analysis: SoundAnalysis | null
  durationSec: number
}

export interface RenderEntry {
  key: string
  bytes: number
  /** Milliseconds since the epoch. */
  usedAt: number
  look?: SoundLook
}

export interface RenderStore {
  /** False when nothing is kept past the page. */
  readonly persistent: boolean
  /** Everything kept, without audio. */
  entries(): Promise<RenderEntry[]>
  has(key: string): boolean
  look(key: string): SoundLook | undefined
  audio(key: string): Promise<PlanarAudio | null>
  put(key: string, audio: PlanarAudio): Promise<void>
  setLook(key: string, look: SoundLook): Promise<void>
  /** Bytes of audio kept. */
  readonly bytes: number
}

/** The store of a browser that keeps nothing: every render is made again. */
export class NullRenderStore implements RenderStore {
  readonly persistent = false
  readonly bytes = 0
  async entries(): Promise<RenderEntry[]> {
    return []
  }
  has(): boolean {
    return false
  }
  look(): SoundLook | undefined {
    return undefined
  }
  async audio(): Promise<PlanarAudio | null> {
    return null
  }
  async put(): Promise<void> {}
  async setLook(): Promise<void> {}
}

/** Renders kept as long as the page: what tests use, with the same size limit as the real one. */
export class MemoryRenderStore implements RenderStore {
  readonly persistent = false
  private readonly kept = new Map<string, { entry: RenderEntry; audio: PlanarAudio }>()
  private readonly budgetBytes: number
  private clock = 0

  constructor(budgetBytes = Infinity) {
    this.budgetBytes = budgetBytes
  }

  get bytes(): number {
    let total = 0
    for (const { entry } of this.kept.values()) total += entry.bytes
    return total
  }

  async entries(): Promise<RenderEntry[]> {
    return [...this.kept.values()].map(({ entry }) => entry)
  }

  has(key: string): boolean {
    return this.kept.has(key)
  }

  look(key: string): SoundLook | undefined {
    return this.kept.get(key)?.entry.look
  }

  async audio(key: string): Promise<PlanarAudio | null> {
    const kept = this.kept.get(key)
    if (!kept) return null
    kept.entry = { ...kept.entry, usedAt: ++this.clock }
    return kept.audio
  }

  async put(key: string, audio: PlanarAudio): Promise<void> {
    const entry = { key, bytes: audioBytes(audio), usedAt: ++this.clock, look: this.kept.get(key)?.entry.look }
    this.kept.set(key, { entry, audio })
    const entries = [...this.kept.values()].map((kept) => kept.entry)
    for (const gone of entriesToEvict(entries, this.budgetBytes, new Set([key]))) this.kept.delete(gone.key)
  }

  async setLook(key: string, look: SoundLook): Promise<void> {
    const kept = this.kept.get(key)
    if (kept) kept.entry = { ...kept.entry, look }
  }
}

function settled<T>(request: IDBRequest<T>): Promise<T> {
  return new Promise((resolve, reject) => {
    request.onsuccess = () => resolve(request.result)
    request.onerror = () => reject(request.error ?? new Error('The render store refused a request'))
  })
}

function finished(transaction: IDBTransaction): Promise<void> {
  return new Promise((resolve, reject) => {
    transaction.oncomplete = () => resolve()
    transaction.onabort = () =>
      reject(transaction.error ?? new Error('The render store dropped a change'))
    transaction.onerror = () =>
      reject(transaction.error ?? new Error('The render store dropped a change'))
  })
}

/**
 * The entries to drop so that what is kept fits `budgetBytes`: least recently
 * used first, never one of `keep`.
 */
export function entriesToEvict(
  entries: readonly RenderEntry[],
  budgetBytes: number,
  keep: ReadonlySet<string> = new Set(),
): RenderEntry[] {
  let total = entries.reduce((sum, entry) => sum + entry.bytes, 0)
  const dropped: RenderEntry[] = []
  for (const entry of [...entries].sort((a, b) => a.usedAt - b.usedAt)) {
    if (total <= budgetBytes) break
    if (keep.has(entry.key)) continue
    dropped.push(entry)
    total -= entry.bytes
  }
  return dropped
}

export interface RenderStoreOptions {
  /**
   * What every key kept starts with: the build's render stamp and the sample
   * rate. A render under another prefix was made by other code or at another
   * rate, and is dropped when the store opens.
   */
  prefix: string
  budgetBytes?: number
  now?: () => number
}

/** Renders in the browser's IndexedDB. What is kept is listed in memory, so `has` and `look` answer at once. */
export class IndexedDbRenderStore implements RenderStore {
  readonly persistent = true
  private readonly database: IDBDatabase
  private readonly prefix: string
  private readonly budgetBytes: number
  private readonly now: () => number
  private readonly known = new Map<string, RenderEntry>()
  private readonly used = new Set<string>()
  /** Renders being written: what is said of one meanwhile waits for it to be there. */
  private readonly putting = new Map<string, Promise<void>>()
  private usesTimer: ReturnType<typeof setTimeout> | null = null

  private constructor(database: IDBDatabase, options: RenderStoreOptions) {
    this.database = database
    this.prefix = options.prefix
    this.budgetBytes = options.budgetBytes ?? RENDER_STORE_BUDGET_BYTES
    this.now = options.now ?? Date.now
  }

  static async open(factory: IDBFactory, options: RenderStoreOptions): Promise<IndexedDbRenderStore> {
    const request = factory.open(RENDER_DATABASE, RENDER_DATABASE_VERSION)
    request.onupgradeneeded = () => {
      const database = request.result
      if (!database.objectStoreNames.contains(ENTRIES)) {
        database.createObjectStore(ENTRIES, { keyPath: 'key' })
      }
      if (!database.objectStoreNames.contains(AUDIO)) database.createObjectStore(AUDIO)
    }
    const store = new IndexedDbRenderStore(await settled(request), options)
    await store.read()
    return store
  }

  /** Reads what is kept, and drops what another build or another sample rate rendered. */
  private async read(): Promise<void> {
    const reading = this.database.transaction(ENTRIES, 'readonly').objectStore(ENTRIES)
    const entries = (await settled(reading.getAll())) as RenderEntry[]
    const stale = entries.filter((entry) => !entry.key.startsWith(this.prefix))
    for (const entry of entries) {
      if (entry.key.startsWith(this.prefix)) this.known.set(entry.key, entry)
    }
    if (stale.length > 0) await this.drop(stale.map((entry) => entry.key))
  }

  get bytes(): number {
    let total = 0
    for (const entry of this.known.values()) total += entry.bytes
    return total
  }

  async entries(): Promise<RenderEntry[]> {
    return [...this.known.values()]
  }

  has(key: string): boolean {
    return this.known.has(this.prefix + key)
  }

  look(key: string): SoundLook | undefined {
    return this.known.get(this.prefix + key)?.look
  }

  async audio(key: string): Promise<PlanarAudio | null> {
    const full = this.prefix + key
    const entry = this.known.get(full)
    if (!entry) return null
    // Read-only, so several sounds are read side by side.
    const reading = this.database.transaction(AUDIO, 'readonly').objectStore(AUDIO)
    const audio = (await settled(reading.get(full))) as PlanarAudio | undefined
    if (!audio) {
      // The entry outlived its audio (a write cut short): it is forgotten.
      await this.drop([full]).catch(() => {})
      return null
    }
    this.known.set(full, { ...entry, look: this.known.get(full)?.look, usedAt: this.now() })
    this.used.add(full)
    this.noteUsesLater()
    return audio
  }

  /** When a render was last used is written down a moment later, for everything read since: a read does not wait on a write. */
  private noteUsesLater(): void {
    if (this.usesTimer !== null) return
    this.usesTimer = setTimeout(() => {
      this.usesTimer = null
      const keys = [...this.used]
      this.used.clear()
      try {
        const store = this.database.transaction(ENTRIES, 'readwrite').objectStore(ENTRIES)
        for (const key of keys) {
          const entry = this.known.get(key)
          if (entry) store.put(entry)
        }
      } catch {
        // The database closed under the page: the next visit only orders what it drops a little worse.
      }
    }, USES_WRITTEN_AFTER_MS)
  }

  put(key: string, rendered: PlanarAudio): Promise<void> {
    const full = this.prefix + key
    // One write of a render at a time: a second waits for the first, whether or not it landed.
    const before = this.putting.get(full)
    const writing = (before ? before.catch(() => {}) : Promise.resolve()).then(() => this.write(full, rendered))
    this.putting.set(full, writing)
    const done = () => {
      if (this.putting.get(full) === writing) this.putting.delete(full)
    }
    writing.then(done, done)
    return writing
  }

  private async write(full: string, rendered: PlanarAudio): Promise<void> {
    const audio = compactAudio(rendered)
    const entry: RenderEntry = {
      key: full,
      bytes: audioBytes(audio),
      usedAt: this.now(),
      look: this.known.get(full)?.look,
    }
    const evicted = entriesToEvict(
      [...this.known.values()].filter((known) => known.key !== full).concat(entry),
      this.budgetBytes,
      new Set([full]),
    )
    const transaction = this.database.transaction([ENTRIES, AUDIO], 'readwrite')
    for (const gone of evicted) {
      transaction.objectStore(ENTRIES).delete(gone.key)
      transaction.objectStore(AUDIO).delete(gone.key)
    }
    transaction.objectStore(ENTRIES).put(entry)
    transaction.objectStore(AUDIO).put({ sampleRate: audio.sampleRate, channels: [...audio.channels] }, full)
    const writing = finished(transaction).then(() => {
      for (const gone of evicted) this.known.delete(gone.key)
      this.known.set(full, entry)
    })
    this.writing.set(full, writing)
    try {
      await writing
    } finally {
      if (this.writing.get(full) === writing) this.writing.delete(full)
    }
  }

  async setLook(key: string, look: SoundLook): Promise<void> {
    const full = this.prefix + key
    // The audio is still being written (a sound is taken in faster than it is kept): its look waits for it.
    await this.putting.get(full)?.catch(() => {})
    const entry = this.known.get(full)
    if (!entry) return
    const next = { ...entry, look }
    this.known.set(full, next)
    const transaction = this.database.transaction(ENTRIES, 'readwrite')
    transaction.objectStore(ENTRIES).put(next)
    await finished(transaction)
  }

  private async drop(keys: readonly string[]): Promise<void> {
    const transaction = this.database.transaction([ENTRIES, AUDIO], 'readwrite')
    for (const key of keys) {
      transaction.objectStore(ENTRIES).delete(key)
      transaction.objectStore(AUDIO).delete(key)
      this.known.delete(key)
    }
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

/** The browser's render store, or one that keeps nothing when it has none to give. */
export async function openRenderStore(
  options: RenderStoreOptions,
  factory: IDBFactory | null = browserDatabases(),
): Promise<RenderStore> {
  if (!factory) return new NullRenderStore()
  try {
    return await IndexedDbRenderStore.open(factory, options)
  } catch {
    return new NullRenderStore()
  }
}
