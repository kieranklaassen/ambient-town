import { describe, expect, it, vi } from 'vitest'

import { DEFAULT_GLASS, GLASS_STORAGE_KEY, GlassPrefsStore, glassPrefsFrom, pressesByMoving } from './glass-prefs'

function storage(kept: Record<string, string> = {}) {
  const held = new Map(Object.entries(kept))
  return { getItem: (key: string) => held.get(key) ?? null, setItem: (key: string, value: string) => void held.set(key, value) }
}

describe('the choices of the glass', () => {
  it('are kept by this browser and found again', () => {
    const kept = storage()
    const store = new GlassPrefsStore(kept)
    expect(store.get()).toEqual(DEFAULT_GLASS)
    store.change({ layout: 'ribbon', octave: -1, settle: false, playedOn: 'glass' })
    expect(new GlassPrefsStore(kept).get()).toEqual({ ...DEFAULT_GLASS, layout: 'ribbon', octave: -1, settle: false, playedOn: 'glass' })
  })

  it('are told to who listens once for each change, and not where nothing changed', () => {
    const store = new GlassPrefsStore(null)
    const heard = vi.fn()
    const stop = store.subscribe(heard)
    store.change({ rows: 3 })
    store.change({ rows: 3 })
    expect(heard).toHaveBeenCalledOnce()
    stop()
    store.change({ rows: 2 })
    expect(heard).toHaveBeenCalledOnce()
  })

  it('that were kept wrong are as the glass starts', () => {
    expect(glassPrefsFrom({ layout: 'circle', octave: 99, rows: 'many', settle: 'yes', byMoving: 1, height: -4 })).toEqual({ ...DEFAULT_GLASS, octave: 3, height: 120 })
    expect(new GlassPrefsStore(storage({ [GLASS_STORAGE_KEY]: '{not' })).get()).toEqual(DEFAULT_GLASS)
  })

  it('hold for the visit where the browser keeps nothing', () => {
    const store = new GlassPrefsStore({
      getItem: () => null,
      setItem: () => {
        throw new Error('full')
      },
    })
    store.change({ octave: 2 })
    expect(store.get().octave).toBe(2)
  })

  it('press by moving where nothing was ever felt, until the screen says it feels or the person says otherwise', () => {
    expect(pressesByMoving({ byMoving: null, felt: false })).toBe(true)
    expect(pressesByMoving({ byMoving: null, felt: true })).toBe(false)
    expect(pressesByMoving({ byMoving: true, felt: true })).toBe(true)
    expect(pressesByMoving({ byMoving: false, felt: false })).toBe(false)
  })
})
