import { describe, expect, it } from 'vitest'

import {
  DEFAULT_OUTPUT_SETTINGS,
  OUTPUT_SETTINGS_KEY,
  readOutputSettings,
  storeOutputSettings,
} from './audio-output-settings'

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

describe('output settings', () => {
  it('round-trip through storage', () => {
    const storage = memoryStorage()
    const settings = { deviceId: 'interface', deviceLabel: 'Scarlett 2i2 USB', buffer: 512 as const }
    storeOutputSettings(storage, settings)
    expect(readOutputSettings(storage)).toEqual(settings)
  })

  it('start on the system output with the smallest buffer: nothing stored, no storage, or junk', () => {
    expect(DEFAULT_OUTPUT_SETTINGS).toEqual({ deviceId: null, deviceLabel: null, buffer: 'min' })
    expect(readOutputSettings(null)).toEqual(DEFAULT_OUTPUT_SETTINGS)
    expect(readOutputSettings(memoryStorage())).toEqual(DEFAULT_OUTPUT_SETTINGS)
    expect(readOutputSettings(memoryStorage({ [OUTPUT_SETTINGS_KEY]: '{nope' }))).toEqual(DEFAULT_OUTPUT_SETTINGS)
    expect(readOutputSettings(memoryStorage({ [OUTPUT_SETTINGS_KEY]: '7' }))).toEqual(DEFAULT_OUTPUT_SETTINGS)
  })

  it('keep what is sound of a damaged record', () => {
    const stored = JSON.stringify({ deviceId: '', deviceLabel: 'Ghost', buffer: 300 })
    expect(readOutputSettings(memoryStorage({ [OUTPUT_SETTINGS_KEY]: stored }))).toEqual(DEFAULT_OUTPUT_SETTINGS)
    const partial = JSON.stringify({ deviceId: 'interface', buffer: 1024 })
    expect(readOutputSettings(memoryStorage({ [OUTPUT_SETTINGS_KEY]: partial }))).toEqual({
      deviceId: 'interface',
      deviceLabel: null,
      buffer: 1024,
    })
  })

  it('survive a storage that refuses to write', () => {
    const full = { ...memoryStorage(), setItem: () => { throw new Error('QuotaExceededError') } }
    expect(() => storeOutputSettings(full, DEFAULT_OUTPUT_SETTINGS)).not.toThrow()
  })
})
