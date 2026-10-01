// @vitest-environment jsdom
import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { createScore, serializeScore, type StorageLike } from '@kieranklaassen/live-mix'

import { Arrangement } from './arrangement'
import {
  ARRANGEMENT_BACKUP_KEY,
  ARRANGEMENT_STORAGE_KEY,
  SAVE_DELAY_MS,
  readStoredArrangement,
  storeArrangement,
} from './arrangement-storage'
import { createSampleRegion } from './timeline-model'
import { useArrangement } from './use-arrangement'

afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  const storage: StorageLike = {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
  }
  return { storage, items }
}

const rain = () =>
  createSampleRegion({
    sampleId: 7,
    name: 'Rain',
    url: '/rain.wav',
    startSec: 4,
    sourceDurationSec: 6,
    id: 'a',
  })

describe('arrangement storage', () => {
  it('reads back what it wrote', () => {
    const { storage, items } = memoryStorage()
    const arrangement = new Arrangement()
    arrangement.commit([rain()], 'Paint')
    expect(storeArrangement(storage, arrangement.serialize(), new Date('2026-10-01T12:00:00Z'))).toBe(true)
    const saved = JSON.parse(items.get(ARRANGEMENT_STORAGE_KEY) ?? '') as Record<string, unknown>
    expect(saved.version).toBe(1)
    expect(saved.savedAt).toBe('2026-10-01T12:00:00.000Z')

    const score = readStoredArrangement(storage)
    expect(score).not.toBeNull()
    expect(new Arrangement(score ?? undefined).strokes).toEqual(arrangement.strokes)
  })

  it('has nothing to read from an empty or missing store', () => {
    expect(readStoredArrangement(null)).toBeNull()
    expect(readStoredArrangement(memoryStorage().storage)).toBeNull()
  })

  it('sets aside a save it cannot read instead of letting the next one replace it', () => {
    for (const unreadable of [
      'not json',
      JSON.stringify({ version: 99, score: {} }),
      JSON.stringify({ version: 1, score: { format: 999 } }),
      // A valid score that is not this app's arrangement.
      JSON.stringify({ version: 1, score: JSON.parse(serializeScore(createScore())) }),
    ]) {
      const { storage, items } = memoryStorage({ [ARRANGEMENT_STORAGE_KEY]: unreadable })
      expect(readStoredArrangement(storage)).toBeNull()
      expect(items.get(ARRANGEMENT_BACKUP_KEY)).toBe(unreadable)
    }
  })

  it('reports a browser that refuses the write, and survives one that throws on read', () => {
    const refusing: StorageLike = {
      getItem: () => {
        throw new Error('blocked')
      },
      setItem: () => {
        throw new Error('quota')
      },
      removeItem: () => {},
    }
    expect(storeArrangement(refusing, new Arrangement().serialize())).toBe(false)
    expect(storeArrangement(null, new Arrangement().serialize())).toBe(false)
    expect(readStoredArrangement(refusing)).toBeNull()
  })
})

describe('useArrangement', () => {
  it('starts from the saved arrangement and writes each change back a moment later', () => {
    vi.useFakeTimers()
    const { storage, items } = memoryStorage()
    const first = renderHook(() => useArrangement(storage))
    expect(first.result.current.strokes).toEqual([])
    expect(first.result.current.saveState).toBe('saved')

    act(() => first.result.current.arrangement.commit([rain()], 'Paint'))
    expect(first.result.current.strokes.map((stroke) => stroke.id)).toEqual(['a'])
    expect(first.result.current.canUndo).toBe(true)
    expect(first.result.current.saveState).toBe('saving')
    expect(items.has(ARRANGEMENT_STORAGE_KEY)).toBe(false)
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS))
    expect(first.result.current.saveState).toBe('saved')
    expect(items.has(ARRANGEMENT_STORAGE_KEY)).toBe(true)
    first.unmount()

    // The page opened again: the stroke is back, with nothing to undo.
    const second = renderHook(() => useArrangement(storage))
    expect(second.result.current.strokes).toEqual([
      expect.objectContaining({ id: 'a', sampleId: 7, name: 'Rain', startSec: 4, durationSec: 6 }),
    ])
    expect(second.result.current.sounds.map((sound) => sound.name)).toEqual(['Rain'])
    expect(second.result.current.canUndo).toBe(false)
  })

  it('writes at once when asked, when the tab is put away, and when the page goes', () => {
    vi.useFakeTimers()
    const { storage, items } = memoryStorage()
    const { result, unmount } = renderHook(() => useArrangement(storage))
    const saved = () => items.get(ARRANGEMENT_STORAGE_KEY) ?? ''

    act(() => result.current.arrangement.commit([rain()], 'Paint'))
    act(() => result.current.saveNow())
    expect(saved()).toContain('"id":"a"')

    act(() => result.current.arrangement.commit([], 'Clear'))
    act(() => void window.dispatchEvent(new Event('pagehide')))
    expect(saved()).not.toContain('"id":"a"')

    act(() => result.current.arrangement.commit([rain()], 'Paint'))
    unmount()
    expect(saved()).toContain('"id":"a"')
  })

  it('says so when the browser will not keep the arrangement', () => {
    vi.useFakeTimers()
    const storage: StorageLike = {
      getItem: () => null,
      setItem: () => {
        throw new Error('quota')
      },
      removeItem: () => {},
    }
    const { result } = renderHook(() => useArrangement(storage))
    act(() => result.current.arrangement.commit([rain()], 'Paint'))
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS))
    expect(result.current.saveState).toBe('failed')
  })

  it('follows undo and redo', () => {
    const { result } = renderHook(() => useArrangement(memoryStorage().storage))
    act(() => result.current.arrangement.commit([rain()], 'Paint'))
    act(() => void result.current.arrangement.undo())
    expect(result.current.strokes).toEqual([])
    expect([result.current.canUndo, result.current.canRedo]).toEqual([false, true])
    act(() => void result.current.arrangement.redo())
    expect(result.current.strokes).toHaveLength(1)
  })
})
