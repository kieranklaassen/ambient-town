import { describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  DEFAULT_PLATE_LOOK,
  PLATE_LOOKS,
  PLATE_LOOK_STORAGE_KEY,
  isPlateLook,
  plateLookDrawn,
  readStoredPlateLook,
  storePlateLook,
} from './plate-look'

function memoryStorage(initial: Record<string, string> = {}) {
  const data = new Map(Object.entries(initial))
  const storage: StorageLike = {
    getItem: (key) => data.get(key) ?? null,
    setItem: (key, value) => void data.set(key, value),
    removeItem: (key) => void data.delete(key),
  }
  return { storage, data }
}

/** Storage as a browser with site data blocked presents it: every call throws. */
const blockedStorage: StorageLike = {
  getItem: () => {
    throw new Error('SecurityError')
  },
  setItem: () => {
    throw new Error('QuotaExceededError')
  },
  removeItem: () => {
    throw new Error('SecurityError')
  },
}

describe('plate looks', () => {
  it('offers two looks, Studio first and by default', () => {
    expect(PLATE_LOOKS.map((entry) => entry.look)).toEqual(['studio', 'flat'])
    expect(PLATE_LOOKS.map((entry) => entry.label)).toEqual(['Studio', 'Flat'])
    expect(DEFAULT_PLATE_LOOK).toBe('studio')
  })

  it('says what the plates are drawn in: flat where Studio is picked and cannot be drawn', () => {
    expect(plateLookDrawn('studio', true)).toBe('studio')
    expect(plateLookDrawn('studio', false)).toBe('flat')
    // Flat is drawn as picked whatever the browser can do; it is not asked.
    expect(plateLookDrawn('flat', false)).toBe('flat')
    expect(plateLookDrawn('flat', true)).toBe('flat')
  })

  it('knows a look from anything else', () => {
    expect(isPlateLook('studio')).toBe(true)
    expect(isPlateLook('flat')).toBe(true)
    expect(isPlateLook('3d')).toBe(false)
    expect(isPlateLook(null)).toBe(false)
  })

  it('reads the stored look, and Studio where none or an unknown one is stored', () => {
    expect(readStoredPlateLook(memoryStorage().storage)).toBe('studio')
    expect(readStoredPlateLook(memoryStorage({ [PLATE_LOOK_STORAGE_KEY]: 'flat' }).storage)).toBe('flat')
    expect(readStoredPlateLook(memoryStorage({ [PLATE_LOOK_STORAGE_KEY]: 'glass' }).storage)).toBe('studio')
    expect(readStoredPlateLook(null)).toBe('studio')
    expect(readStoredPlateLook(blockedStorage)).toBe('studio')
  })

  it('stores a look, and holds without storage', () => {
    const { storage, data } = memoryStorage()
    storePlateLook(storage, 'flat')
    expect(data.get(PLATE_LOOK_STORAGE_KEY)).toBe('flat')
    expect(readStoredPlateLook(storage)).toBe('flat')
    expect(() => storePlateLook(blockedStorage, 'flat')).not.toThrow()
    expect(() => storePlateLook(null, 'flat')).not.toThrow()
  })
})
