import { describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  DEFAULT_PREVIEW_MODE,
  PREVIEW_MODE_STORAGE_KEY,
  readStoredPreviewMode,
  storePreviewMode,
} from './preview-mode'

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

describe('preview mode', () => {
  it('is on until the person turns it off', () => {
    expect(DEFAULT_PREVIEW_MODE).toBe(true)
    expect(readStoredPreviewMode(memoryStorage().storage)).toBe(true)
    expect(readStoredPreviewMode(null)).toBe(true)
  })

  it('survives a reload: what was stored is what the next visit reads', () => {
    const { storage, data } = memoryStorage()
    storePreviewMode(storage, false)
    expect(data.get(PREVIEW_MODE_STORAGE_KEY)).toBe('off')
    // The page as it opens again, over the same storage.
    expect(readStoredPreviewMode(storage)).toBe(false)
    storePreviewMode(storage, true)
    expect(data.get(PREVIEW_MODE_STORAGE_KEY)).toBe('on')
    expect(readStoredPreviewMode(storage)).toBe(true)
  })

  it('falls back to on for anything it did not store', () => {
    expect(readStoredPreviewMode(memoryStorage({ [PREVIEW_MODE_STORAGE_KEY]: 'true' }).storage)).toBe(true)
    expect(readStoredPreviewMode(memoryStorage({ [PREVIEW_MODE_STORAGE_KEY]: '' }).storage)).toBe(true)
  })

  it('holds for the visit when storage is blocked', () => {
    expect(readStoredPreviewMode(blockedStorage)).toBe(true)
    expect(() => storePreviewMode(blockedStorage, false)).not.toThrow()
    expect(() => storePreviewMode(null, false)).not.toThrow()
  })
})
