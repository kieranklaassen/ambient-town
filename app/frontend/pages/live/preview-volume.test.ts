import { describe, expect, it } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'
import { FADER_MAX_DB, FADER_MIN_DB, faderDbToLevel } from '@kieranklaassen/live-mix/react'

import {
  DEFAULT_PREVIEW_VOLUME_DB,
  PREVIEW_VOLUME_MAX_DB,
  PREVIEW_VOLUME_MIN_DB,
  PREVIEW_VOLUME_STORAGE_KEY,
  clampPreviewVolume,
  previewVolumeGain,
  previewVolumeText,
  readStoredPreviewVolume,
  storePreviewVolume,
} from './preview-volume'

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

describe('the preview volume', () => {
  it('rests where a preview is as loud as it was made, until the person moves it', () => {
    expect(DEFAULT_PREVIEW_VOLUME_DB).toBe(0)
    expect(previewVolumeGain(DEFAULT_PREVIEW_VOLUME_DB)).toBe(1)
    expect(readStoredPreviewVolume(memoryStorage().storage)).toBe(0)
    expect(readStoredPreviewVolume(null)).toBe(0)
  })

  it('has the travel of a mixer strip, and is the same gain as a strip at that level', () => {
    expect(PREVIEW_VOLUME_MIN_DB).toBe(FADER_MIN_DB)
    expect(PREVIEW_VOLUME_MAX_DB).toBe(FADER_MAX_DB)
    for (const db of [6, 3, 0, -6, -12.5, -36, -59.9, -60]) {
      expect(previewVolumeGain(db), `${db} dB`).toBeCloseTo(faderDbToLevel(db), 9)
    }
    // At the foot there is nothing, not a very quiet something.
    expect(previewVolumeGain(-60)).toBe(0)
    expect(previewVolumeGain(-59.9)).toBeGreaterThan(0)
    expect(previewVolumeGain(-6)).toBeCloseTo(0.501, 3)
  })

  it('keeps a level inside the travel, to a tenth of a dB', () => {
    expect(clampPreviewVolume(12)).toBe(6)
    expect(clampPreviewVolume(-200)).toBe(-60)
    expect(clampPreviewVolume(-12.34)).toBe(-12.3)
    expect(clampPreviewVolume(-12.35)).toBe(-12.3)
    expect(clampPreviewVolume(0.04)).toBe(0)
    // Nothing that is a number: where the fader rests.
    expect(clampPreviewVolume(Number.NaN)).toBe(0)
    expect(clampPreviewVolume(Number.POSITIVE_INFINITY)).toBe(0)
  })

  it('reads as a strip does', () => {
    expect(previewVolumeText(0)).toBe('0.0 dB')
    expect(previewVolumeText(-12.5)).toBe('−12.5 dB')
    expect(previewVolumeText(3)).toBe('+3.0 dB')
    expect(previewVolumeText(-60)).toBe('−∞ dB')
    expect(previewVolumeText(-90)).toBe('−∞ dB')
  })

  it('survives a reload: what was stored is what the next visit reads', () => {
    const { storage, data } = memoryStorage()
    storePreviewVolume(storage, -18.5)
    expect(data.get(PREVIEW_VOLUME_STORAGE_KEY)).toBe('-18.5')
    // The page as it opens again, over the same storage.
    expect(readStoredPreviewVolume(storage)).toBe(-18.5)
    storePreviewVolume(storage, 40)
    expect(data.get(PREVIEW_VOLUME_STORAGE_KEY)).toBe('6')
    expect(readStoredPreviewVolume(storage)).toBe(6)
  })

  it('takes anything it did not store to be where the fader rests', () => {
    for (const stored of ['', '  ', 'loud', 'NaN', 'null']) {
      expect(readStoredPreviewVolume(memoryStorage({ [PREVIEW_VOLUME_STORAGE_KEY]: stored }).storage), JSON.stringify(stored)).toBe(0)
    }
    // A number outside the travel is brought inside it.
    expect(readStoredPreviewVolume(memoryStorage({ [PREVIEW_VOLUME_STORAGE_KEY]: '-300' }).storage)).toBe(-60)
  })

  it('works for the visit where storage is blocked or full', () => {
    expect(readStoredPreviewVolume(blockedStorage)).toBe(0)
    expect(() => storePreviewVolume(blockedStorage, -6)).not.toThrow()
    expect(() => storePreviewVolume(null, -6)).not.toThrow()
  })
})
