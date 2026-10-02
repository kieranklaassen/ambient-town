import { describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  COMPUTER_KEYS_STORAGE_KEY,
  DEFAULT_COMPUTER_KEYS,
  readStoredComputerKeys,
  storeComputerKeys,
} from './computer-keys'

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

describe('the computer keyboard switch', () => {
  it('is on until the person turns it off: the letters have always played the instrument', () => {
    expect(DEFAULT_COMPUTER_KEYS).toBe(true)
    expect(readStoredComputerKeys(memoryStorage().storage)).toBe(true)
    expect(readStoredComputerKeys(null)).toBe(true)
  })

  it('survives a reload: what was stored is what the next visit reads', () => {
    const { storage, data } = memoryStorage()
    storeComputerKeys(storage, false)
    expect(data.get(COMPUTER_KEYS_STORAGE_KEY)).toBe('off')
    expect(readStoredComputerKeys(storage)).toBe(false)
    storeComputerKeys(storage, true)
    expect(data.get(COMPUTER_KEYS_STORAGE_KEY)).toBe('on')
    expect(readStoredComputerKeys(storage)).toBe(true)
  })

  it('falls back to on for anything it did not store', () => {
    expect(readStoredComputerKeys(memoryStorage({ [COMPUTER_KEYS_STORAGE_KEY]: 'false' }).storage)).toBe(true)
    expect(readStoredComputerKeys(memoryStorage({ [COMPUTER_KEYS_STORAGE_KEY]: '' }).storage)).toBe(true)
  })

  it('holds for the visit when storage is blocked', () => {
    expect(readStoredComputerKeys(blockedStorage)).toBe(true)
    expect(() => storeComputerKeys(blockedStorage, false)).not.toThrow()
    expect(() => storeComputerKeys(null, false)).not.toThrow()
  })
})
