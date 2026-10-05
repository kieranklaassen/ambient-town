// @vitest-environment jsdom
import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  createScore,
  emptyPerformSet,
  serializeScore,
  type PerformSet,
  type StorageLike,
} from '@kieranklaassen/live-mix'

import { instrumentOf } from '@/audio/arrangement-score'
import { earlierReadStoredArrangement, earlierStoreArrangement } from '@/test/earlier-build'

import { Arrangement } from './arrangement'
import {
  ARRANGEMENT_BACKUP_KEY,
  ARRANGEMENT_STORAGE_KEY,
  SAVE_DELAY_MS,
  readStoredArrangement,
  readStoredMark,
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

  it('keeps the plug-ins\' knobs when what they hold besides does not fit', () => {
    const arrangement = new Arrangement()
    const instrument = instrumentOf(arrangement.score)!
    arrangement.document.apply({ type: 'device.setParam', device: instrument.id, param: 'gain', value: 0.5 })
    arrangement.document.apply(
      { type: 'device.setState', device: instrument.id, state: 'x'.repeat(4000) },
      { history: false },
    )
    const { storage, items } = memoryStorage()
    const small: StorageLike = {
      ...storage,
      setItem: (key, value) => {
        if (value.length > 3000) throw new Error('quota')
        storage.setItem(key, value)
      },
    }
    const warned = vi.spyOn(console, 'warn').mockImplementation(() => {})
    expect(storeArrangement(small, arrangement.serialize())).toBe(true)
    expect(warned).toHaveBeenCalledWith(expect.stringContaining('saved with their knobs only'))
    warned.mockRestore()

    const kept = instrumentOf(readStoredArrangement(small)!)!
    expect(kept.params).toEqual({ gain: 0.5 })
    expect(kept.state).toBeUndefined()
    expect(items.get(ARRANGEMENT_STORAGE_KEY)).not.toContain('xxxx')

    // With room for it, the state is saved as it is.
    expect(storeArrangement(storage, arrangement.serialize())).toBe(true)
    expect(instrumentOf(readStoredArrangement(storage)!)!.state).toHaveLength(4000)
    // And an arrangement too large even without it is still a refused write.
    const tiny: StorageLike = { ...storage, setItem: () => { throw new Error('quota') } }
    expect(storeArrangement(tiny, arrangement.serialize())).toBe(false)
  })
})

describe('the mark a stored piece carries for the link to someone else\'s piece', () => {
  it('is read back from a piece stored with one, and is none for a piece stored without', () => {
    const { storage, items } = memoryStorage()
    const arrangement = new Arrangement()
    arrangement.commit([rain()], 'Paint')
    expect(readStoredMark(storage)).toBeNull()

    expect(storeArrangement(storage, arrangement.serialize(), new Date('2026-10-01T12:00:00Z'), 'mark-1')).toBe(true)
    expect(readStoredMark(storage)).toBe('mark-1')
    // Beside when it was written, outside the piece itself.
    const saved = JSON.parse(items.get(ARRANGEMENT_STORAGE_KEY) ?? '') as Record<string, unknown>
    expect(saved).toMatchObject({ version: 1, savedAt: '2026-10-01T12:00:00.000Z', mark: 'mark-1' })
    expect(new Arrangement(readStoredArrangement(storage) ?? undefined).strokes).toEqual(arrangement.strokes)

    // An own piece is stored as it always was.
    expect(storeArrangement(storage, arrangement.serialize(), new Date('2026-10-01T12:00:00Z'))).toBe(true)
    expect(readStoredMark(storage)).toBeNull()
    expect(Object.keys(JSON.parse(items.get(ARRANGEMENT_STORAGE_KEY) ?? '') as object)).toEqual(['version', 'savedAt', 'score'])
  })

  it('is left out when a page of the build before writes the piece, which that build reads as it reads any', () => {
    const { storage, items } = memoryStorage()
    const arrangement = new Arrangement()
    arrangement.commit([rain()], 'Paint')
    storeArrangement(storage, arrangement.serialize(), new Date('2026-10-01T12:00:00Z'), 'mark-1')

    // The site's code went back: that build opens on the marked piece, and sets nothing aside.
    const opened = new Arrangement(earlierReadStoredArrangement(storage) ?? undefined)
    expect(opened.strokes).toEqual(arrangement.strokes)
    expect(items.has(ARRANGEMENT_BACKUP_KEY)).toBe(false)

    // The piece is changed there and written again: what this build finds no longer carries the link's mark.
    opened.commit([], 'Clear')
    expect(earlierStoreArrangement(storage, opened.serialize())).toBe(true)
    expect(readStoredMark(storage)).toBeNull()
    expect(new Arrangement(readStoredArrangement(storage) ?? undefined).strokes).toEqual([])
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

  it('tries again at the next ask a save the browser refused, with nothing changed since', () => {
    vi.useFakeTimers()
    const { storage, items } = memoryStorage()
    const room = { full: true }
    const tight: StorageLike = {
      ...storage,
      setItem: (key, value) => {
        if (room.full) throw new Error('quota')
        storage.setItem(key, value)
      },
    }
    const { result } = renderHook(() => useArrangement(tight))
    act(() => result.current.arrangement.commit([rain()], 'Paint'))
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS))
    expect(result.current.saveState).toBe('failed')
    expect(items.has(ARRANGEMENT_STORAGE_KEY)).toBe(false)

    // There is room again (something else was cleared), and the tab is put away.
    room.full = false
    act(() => void window.dispatchEvent(new Event('pagehide')))
    expect(items.get(ARRANGEMENT_STORAGE_KEY) ?? '').toContain('"id":"a"')
    expect(result.current.saveState).toBe('saved')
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

describe('the set a piece is performed with, in the saved arrangement', () => {
  function twoScenes(): PerformSet {
    return {
      ...emptyPerformSet(),
      scenes: [
        { id: 'dawn', name: 'Dawn', rides: { 'brush-7': 1, synth: 0 }, dials: { energy: 0.4 }, morphBars: 4 },
        {
          id: 'night',
          name: 'Night',
          rides: { 'brush-7': 0.5 },
          dials: {},
          follow: { a: 'next', b: 'stay', chance: 0.7, after: { unit: 'bars', value: 8 } },
        },
      ],
      cues: [{ id: 'bell', name: 'Bell', sample: '7' }],
      quantize: 'beat',
      follow: true,
    }
  }

  it('is read back as it was written, with the strokes', () => {
    const { storage, items } = memoryStorage()
    const arrangement = new Arrangement()
    arrangement.commit([rain()], 'Paint')
    arrangement.setPerform(twoScenes(), 'Add scenes')
    expect(storeArrangement(storage, arrangement.serialize())).toBe(true)
    expect(items.get(ARRANGEMENT_STORAGE_KEY)).toContain('"perform":{')

    const reopened = new Arrangement(readStoredArrangement(storage) ?? undefined)
    expect(reopened.snapshot.perform).toEqual(twoScenes())
    expect(reopened.strokes).toEqual(arrangement.strokes)
    expect(reopened.snapshot.canUndo).toBe(false)
  })

  it('takes no room in the save of a piece that has none', () => {
    const { storage, items } = memoryStorage()
    const arrangement = new Arrangement()
    arrangement.commit([rain()], 'Paint')
    arrangement.setPerform(twoScenes(), 'Add scenes')
    arrangement.undo()
    storeArrangement(storage, arrangement.serialize())
    expect(items.get(ARRANGEMENT_STORAGE_KEY)).not.toContain('"perform"')
    expect(new Arrangement(readStoredArrangement(storage) ?? undefined).snapshot.perform).toEqual(emptyPerformSet())
  })

  it('reads a set that was damaged in the store as none, and the rest of the piece as it was', () => {
    const { storage, items } = memoryStorage()
    const arrangement = new Arrangement()
    arrangement.commit([rain()], 'Paint')
    arrangement.setPerform(twoScenes(), 'Add scenes')
    storeArrangement(storage, arrangement.serialize())
    const saved = JSON.parse(items.get(ARRANGEMENT_STORAGE_KEY) ?? '') as { score: { meta: Record<string, unknown> } }
    saved.score.meta.perform = 'nonsense'
    items.set(ARRANGEMENT_STORAGE_KEY, JSON.stringify(saved))

    const reopened = new Arrangement(readStoredArrangement(storage) ?? undefined)
    expect(reopened.snapshot.perform).toEqual(emptyPerformSet())
    expect(reopened.strokes).toEqual(arrangement.strokes)
    // The save itself could be read: nothing was set aside.
    expect(items.has(ARRANGEMENT_BACKUP_KEY)).toBe(false)
  })

  it('is written back a moment after it changes, and is there when the page opens again', () => {
    vi.useFakeTimers()
    const { storage, items } = memoryStorage()
    const first = renderHook(() => useArrangement(storage))
    expect(first.result.current.perform).toEqual(emptyPerformSet())

    act(() => first.result.current.arrangement.setPerform(twoScenes(), 'Add scenes'))
    expect(first.result.current.perform).toEqual(twoScenes())
    expect(first.result.current.saveState).toBe('saving')
    expect(items.has(ARRANGEMENT_STORAGE_KEY)).toBe(false)
    act(() => void vi.advanceTimersByTime(SAVE_DELAY_MS))
    expect(first.result.current.saveState).toBe('saved')
    first.unmount()

    const second = renderHook(() => useArrangement(storage))
    expect(second.result.current.perform).toEqual(twoScenes())
    expect(second.result.current.canUndo).toBe(false)
    // Taken out of the piece again, it is out of the save.
    act(() => second.result.current.arrangement.setPerform(emptyPerformSet(), 'Delete scenes'))
    act(() => second.result.current.saveNow())
    expect(items.get(ARRANGEMENT_STORAGE_KEY)).not.toContain('"perform"')
  })
})
