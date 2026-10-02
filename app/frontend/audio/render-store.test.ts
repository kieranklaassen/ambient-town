import { IDBFactory } from 'fake-indexeddb'
import { describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import {
  IndexedDbRenderStore,
  MemoryRenderStore,
  NullRenderStore,
  entriesToEvict,
  openRenderStore,
  type RenderEntry,
  type SoundLook,
} from './render-store'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

/** Mono audio of `frames` samples, each `value`: 4 bytes a frame. */
const audioOf = (frames: number, value = 0.25): PlanarAudio => ({
  sampleRate: 48000,
  channels: [new Float32Array(frames).fill(value)],
})
const look: SoundLook = { peaks: null, analysis: null, durationSec: 2 }
const entry = (key: string, bytes: number, usedAt: number): RenderEntry => ({ key, bytes, usedAt })

describe('entriesToEvict', () => {
  it('drops nothing while what is kept fits', () => {
    expect(entriesToEvict([entry('a', 40, 1), entry('b', 60, 2)], 100)).toEqual([])
  })

  it('drops what was used longest ago first, and only as much as it takes', () => {
    const entries = [entry('new', 40, 3), entry('old', 40, 1), entry('middle', 40, 2)]
    expect(entriesToEvict(entries, 80).map((gone) => gone.key)).toEqual(['old'])
    expect(entriesToEvict(entries, 30).map((gone) => gone.key)).toEqual(['old', 'middle', 'new'])
  })

  it('never drops what it is told to keep, even when that alone is too much', () => {
    const entries = [entry('old', 400, 1), entry('new', 40, 2)]
    expect(entriesToEvict(entries, 100, new Set(['old'])).map((gone) => gone.key)).toEqual(['new'])
  })
})

describe('MemoryRenderStore', () => {
  it('keeps audio and what is shown of it, and lets the least recently used go when it is full', async () => {
    const store = new MemoryRenderStore(100)
    await store.put('a', audioOf(10))
    await store.put('b', audioOf(10))
    await store.setLook('a', look)
    expect(store.bytes).toBe(80)
    expect(store.look('a')).toEqual(look)
    // Reading a makes b the one used longest ago.
    expect((await store.audio('a'))?.channels[0]).toHaveLength(10)
    await store.put('c', audioOf(10))
    expect(store.has('a')).toBe(true)
    expect(store.has('b')).toBe(false)
    expect(store.has('c')).toBe(true)
    expect(await store.audio('b')).toBeNull()
    // Rendered again, a sound keeps what was known of it.
    await store.put('a', audioOf(10))
    expect(store.look('a')).toEqual(look)
    // Kept with its look, it has it from the start.
    await store.put('d', audioOf(1), { ...look, durationSec: 9 })
    expect(store.look('d')?.durationSec).toBe(9)
  })
})

describe('NullRenderStore', () => {
  it('keeps nothing', async () => {
    const store = new NullRenderStore()
    await store.put()
    expect(store.has()).toBe(false)
    expect(await store.audio()).toBeNull()
    expect(await store.entries()).toEqual([])
    expect(store.persistent).toBe(false)
  })
})

describe('IndexedDbRenderStore', () => {
  const open = (factory: IDBFactory, prefix = 'v1:abc:48000:', budgetBytes?: number, now?: () => number) =>
    IndexedDbRenderStore.open(factory, { prefix, budgetBytes, now })

  it('reads back on a later visit what an earlier one rendered, with what is shown of it', async () => {
    const factory = new IDBFactory()
    const first = await open(factory)
    expect(first.has('sound:pad')).toBe(false)
    expect(await first.audio('sound:pad')).toBeNull()
    await first.put('sound:pad', audioOf(8, 0.5))
    await first.setLook('sound:pad', look)
    expect(first.has('sound:pad')).toBe(true)
    expect(first.bytes).toBe(32)

    const second = await open(factory)
    expect(second.persistent).toBe(true)
    // Known before any audio is read: a list row is drawn from this.
    expect(second.has('sound:pad')).toBe(true)
    expect(second.look('sound:pad')).toEqual(look)
    const audio = await second.audio('sound:pad')
    expect(audio?.sampleRate).toBe(48000)
    expect([...audio!.channels[0]]).toEqual(new Array(8).fill(0.5))
    // Kept with its look in one go, as a render from a worker is.
    const peaks = { min: Float32Array.of(-0.5, -0.25), max: Float32Array.of(0.5, 0.25) }
    await second.put('sound:bell', audioOf(4), { peaks, analysis: null, durationSec: 1 })
    const third = await open(factory)
    expect(third.look('sound:bell')).toEqual({ peaks, analysis: null, durationSec: 1 })
  })

  it('keeps what is said of a render while its audio is still being written', async () => {
    const factory = new IDBFactory()
    const store = await open(factory)
    // A sound asked for is in the engine, and described, before its megabytes are on disk.
    const writing = store.put('sound:pad', audioOf(8))
    const described = store.setLook('sound:pad', look)
    expect(store.has('sound:pad')).toBe(false)
    await Promise.all([writing, described])
    expect(store.look('sound:pad')).toEqual(look)
    expect((await open(factory)).look('sound:pad')).toEqual(look)
    // Nothing is said of a render that is neither kept nor on its way.
    await store.setLook('sound:nowhere', look)
    expect(store.look('sound:nowhere')).toBeUndefined()
  })

  it('drops what another build or another sample rate rendered', async () => {
    const factory = new IDBFactory()
    const old = await open(factory, 'v1:abc:48000:')
    await old.put('sound:pad', audioOf(8))
    const other = await open(factory, 'v1:abc:44100:')
    expect(other.has('sound:pad')).toBe(false)
    expect(other.bytes).toBe(0)
    // Dropped for good: the first build coming back renders it again.
    const back = await open(factory, 'v1:abc:48000:')
    expect(back.has('sound:pad')).toBe(false)
    expect(await back.entries()).toEqual([])
  })

  it('stays under its size by letting go of what was used longest ago', async () => {
    const factory = new IDBFactory()
    let time = 0
    const store = await open(factory, 'p:', 100, () => ++time)
    await store.put('a', audioOf(10))
    await store.put('b', audioOf(10))
    await store.audio('a')
    await store.put('c', audioOf(10))
    expect([store.has('a'), store.has('b'), store.has('c')]).toEqual([true, false, true])
    expect(store.bytes).toBe(80)
    const reopened = await open(factory, 'p:', 100)
    expect([reopened.has('a'), reopened.has('b'), reopened.has('c')]).toEqual([true, false, true])
    expect(await reopened.audio('b')).toBeNull()
  })

  it('writes down a moment later that a render was used, so a read never waits on a write', async () => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
    try {
      const factory = new IDBFactory()
      let time = 100
      const store = await open(factory, 'p:', undefined, () => time)
      await store.put('a', audioOf(4))
      time = 900
      await store.audio('a')
      vi.advanceTimersByTime(2000)
      // The write is its own transaction: a new connection sees it once it has finished.
      await store.setLook('a', look)
      const reopened = await open(factory, 'p:')
      expect((await reopened.entries())[0].usedAt).toBe(900)
    } finally {
      vi.useRealTimers()
    }
  })

  it('keeps only the part of a buffer a channel is', async () => {
    const store = await open(new IDBFactory())
    const long = new Float32Array(1000).fill(0.5)
    await store.put('part', { sampleRate: 48000, channels: [long.subarray(0, 10)] })
    expect(store.bytes).toBe(40)
    expect((await store.audio('part'))?.channels[0].buffer.byteLength).toBe(40)
  })

  it('reads several sounds side by side', async () => {
    const factory = new IDBFactory()
    const store = await open(factory)
    await Promise.all(['a', 'b', 'c'].map((key, index) => store.put(key, audioOf(4, index))))
    const read = await Promise.all(['a', 'b', 'c'].map((key) => store.audio(key)))
    expect(read.map((audio) => audio?.channels[0][0])).toEqual([0, 1, 2])
  })
})

describe('openRenderStore', () => {
  it('opens the browser’s store where it has one', async () => {
    const store = await openRenderStore({ prefix: 'p:' }, new IDBFactory())
    expect(store.persistent).toBe(true)
  })

  it('keeps nothing where the browser gives no storage, or refuses it', async () => {
    expect((await openRenderStore({ prefix: 'p:' }, null)).persistent).toBe(false)
    const refusing = {
      open: () => {
        throw new DOMException('The operation is insecure.', 'SecurityError')
      },
    } as unknown as IDBFactory
    const store = await openRenderStore({ prefix: 'p:' }, refusing)
    expect(store.persistent).toBe(false)
    await store.put('a', audioOf(4))
    expect(store.has('a')).toBe(false)
  })
})
