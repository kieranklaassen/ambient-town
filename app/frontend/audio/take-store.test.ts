import { describe, expect, it, vi } from 'vitest'

import { MemoryTakeStore, compactTake, newTakeUid, openTakeStore, type TakeSummary } from './take-store'
import { takeSampleId } from './takes'

function summary(number: number, createdAt: number): TakeSummary {
  return {
    id: takeSampleId(number),
    name: `Take ${number}`,
    durationSec: 1,
    channelCount: 1,
    sampleRate: 48000,
    createdAt,
  }
}

const audio = (...values: number[]) => ({ sampleRate: 48000, channels: [Float32Array.from(values)] })

describe('a take\u2019s uid', () => {
  it('is a UUID, and never the same twice', () => {
    const shape = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/
    const uids = Array.from({ length: 50 }, newTakeUid)
    for (const uid of uids) expect(uid).toMatch(shape)
    expect(new Set(uids).size).toBe(50)
  })

  it('is one where the browser hands none out', () => {
    vi.stubGlobal('crypto', {})
    try {
      const uids = Array.from({ length: 50 }, newTakeUid)
      for (const uid of uids) expect(uid).toMatch(/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/)
      expect(new Set(uids).size).toBe(50)
    } finally {
      vi.unstubAllGlobals()
    }
  })

  it('is kept with the take once given, beside its name', async () => {
    const store = new MemoryTakeStore()
    await store.put(summary(1, 100), audio(0.1))
    await store.identify(takeSampleId(1), 'a-uid')
    await store.rename(takeSampleId(1), 'Left hand')
    expect((await store.list())[0]).toMatchObject({ name: 'Left hand', uid: 'a-uid' })
    // A take that is not there is passed over.
    await store.identify(takeSampleId(9), 'another')
    expect(await store.list()).toHaveLength(1)
  })
})

describe('MemoryTakeStore', () => {
  it('lists takes oldest first and hands a take its audio back', async () => {
    const store = new MemoryTakeStore()
    await store.put(summary(2, 200), audio(0.2))
    await store.put(summary(1, 100), audio(0.1))
    expect((await store.list()).map((take) => take.name)).toEqual(['Take 1', 'Take 2'])
    expect((await store.audio(takeSampleId(2)))?.channels[0][0]).toBeCloseTo(0.2)
    expect(await store.audio(takeSampleId(9))).toBeNull()
    expect(store.persistent).toBe(false)
  })

  it('renames and deletes', async () => {
    const store = new MemoryTakeStore()
    await store.put(summary(1, 100), audio(0.1))
    await store.rename(takeSampleId(1), 'Left hand')
    expect((await store.list())[0].name).toBe('Left hand')
    await store.delete(takeSampleId(1))
    expect(await store.list()).toEqual([])
    expect(await store.audio(takeSampleId(1))).toBeNull()
  })
})

describe('openTakeStore', () => {
  it('keeps takes in memory where the browser has no storage to give', async () => {
    expect((await openTakeStore(null)).persistent).toBe(false)
  })

  it('falls back to memory when the database will not open', async () => {
    const refusing = {
      open: () => {
        throw new Error('blocked')
      },
    } as unknown as IDBFactory
    expect((await openTakeStore(refusing)).persistent).toBe(false)
  })
})

describe('compactTake', () => {
  it('keeps one channel of a take whose sides are the same', () => {
    const side = Float32Array.from([0.1, -0.2, 0.3])
    const compact = compactTake({ sampleRate: 48000, channels: [side, Float32Array.from(side)] })
    expect(compact.channels).toHaveLength(1)
    expect(compact.channels[0]).toBe(side)
  })

  it('leaves a stereo take alone', () => {
    const stereo = {
      sampleRate: 48000,
      channels: [Float32Array.from([0.1, 0.2]), Float32Array.from([0.1, 0.25])],
    }
    expect(compactTake(stereo)).toBe(stereo)
  })
})
