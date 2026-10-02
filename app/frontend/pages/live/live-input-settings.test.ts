import { describe, expect, it } from 'vitest'

import {
  ASSUMED_INPUT_LATENCY_SEC,
  DEFAULT_INPUT_SETTINGS,
  INPUT_SETTINGS_KEY,
  microphoneRefusal,
  outputPath,
  readInputSettings,
  storeInputSettings,
  takeLatency,
} from './live-input-settings'

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

describe('input settings', () => {
  it('round-trip through storage', () => {
    const storage = memoryStorage()
    const settings = {
      deviceId: 'usb-interface',
      mode: 'left' as const,
      recordWet: false,
      layerFadeDb: 3 as const,
      roundTrip: { deviceId: 'usb-interface', sec: 0.0184 },
    }
    storeInputSettings(storage, settings)
    expect(readInputSettings(storage)).toEqual(settings)
  })

  it('start from the defaults with nothing stored, no storage, or junk', () => {
    expect(readInputSettings(null)).toEqual(DEFAULT_INPUT_SETTINGS)
    expect(readInputSettings(memoryStorage())).toEqual(DEFAULT_INPUT_SETTINGS)
    expect(readInputSettings(memoryStorage({ [INPUT_SETTINGS_KEY]: '{nope' }))).toEqual(
      DEFAULT_INPUT_SETTINGS,
    )
    expect(readInputSettings(memoryStorage({ [INPUT_SETTINGS_KEY]: 'null' }))).toEqual(
      DEFAULT_INPUT_SETTINGS,
    )
  })

  it('keep what is sound of a stored value and drop the rest', () => {
    const stored = JSON.stringify({
      deviceId: 7,
      mode: 'surround',
      recordWet: 'yes',
      layerFadeDb: 2,
      roundTrip: { deviceId: 'a', sec: 30 },
    })
    expect(readInputSettings(memoryStorage({ [INPUT_SETTINGS_KEY]: stored }))).toEqual(
      DEFAULT_INPUT_SETTINGS,
    )
  })

  it('survive storage that throws', () => {
    const throwing = {
      getItem: () => {
        throw new Error('blocked')
      },
      setItem: () => {
        throw new Error('full')
      },
      removeItem: () => {},
    }
    expect(readInputSettings(throwing)).toEqual(DEFAULT_INPUT_SETTINGS)
    expect(() => storeInputSettings(throwing, DEFAULT_INPUT_SETTINGS)).not.toThrow()
  })
})

describe('the way out a round trip was timed through', () => {
  const context = { sampleRate: 48000, baseLatencySec: 128 / 48000, outputLatencySec: 0.012 }

  it('is the output device, its rate and the buffer it gave', () => {
    expect(outputPath('interface', context)).toBe('interface@48000/128')
    expect(outputPath(null, context)).toBe('system@48000/128')
    expect(outputPath(null, null)).toBeNull()
  })

  it('is another one on another device, another buffer or another rate', () => {
    const here = outputPath('interface', context)
    expect(outputPath('speakers', context)).not.toBe(here)
    expect(outputPath('interface', { ...context, baseLatencySec: 256 / 48000 })).not.toBe(here)
    expect(outputPath('interface', { ...context, sampleRate: 96000 })).not.toBe(here)
    // What the device adds after the buffer is filled in a moment after audio starts: the same way out.
    expect(outputPath('interface', { ...context, outputLatencySec: 0 })).toBe(here)
  })

  it('is kept with the round trip, and a record from before it was kept still reads', () => {
    const storage = memoryStorage()
    const roundTrip = { deviceId: 'mic', sec: 0.0184, output: 'interface@48000/128' }
    storeInputSettings(storage, { ...DEFAULT_INPUT_SETTINGS, roundTrip })
    expect(readInputSettings(storage).roundTrip).toEqual(roundTrip)
    const old = JSON.stringify({ roundTrip: { deviceId: 'mic', sec: 0.03 } })
    expect(readInputSettings(memoryStorage({ [INPUT_SETTINGS_KEY]: old })).roundTrip).toEqual({
      deviceId: 'mic',
      sec: 0.03,
    })
  })
})

describe('takeLatency', () => {
  const context = { sampleRate: 48000, baseLatencySec: 0.005, outputLatencySec: 0.012 }

  it('uses a measured round trip as it is', () => {
    expect(takeLatency({ measuredSec: 0.021, context, trackLatencySec: 0.004 })).toEqual({
      sec: 0.021,
      source: 'measured',
    })
  })

  it('adds up the way out and the way in when nothing was measured', () => {
    const estimate = takeLatency({ measuredSec: null, context, trackLatencySec: 0.004 })
    expect(estimate.source).toBe('estimated')
    expect(estimate.sec).toBeCloseTo(0.021, 9)
  })

  it('assumes one capture buffer for an input the browser says nothing about', () => {
    const estimate = takeLatency({ measuredSec: null, context: null, trackLatencySec: null })
    expect(estimate).toEqual({ sec: ASSUMED_INPUT_LATENCY_SEC, source: 'estimated' })
  })
})

describe('microphoneRefusal', () => {
  it('says in the app\'s own words why a microphone did not open', () => {
    expect(microphoneRefusal(new DOMException('Permission denied', 'NotAllowedError'))).toBe(
      'The microphone is not allowed on this page.',
    )
    expect(microphoneRefusal(new DOMException('Requested device not found', 'NotFoundError'))).toBe(
      'No microphone was found.',
    )
    expect(microphoneRefusal(new DOMException('Could not start audio source', 'NotReadableError'))).toBe(
      'The microphone is in use elsewhere or could not be started.',
    )
    expect(microphoneRefusal(new DOMException('Something new', 'UnknownError'))).toBe(
      'The microphone could not be opened.',
    )
    expect(microphoneRefusal('nope')).toBe('The microphone could not be opened.')
  })

  it('passes on a reason the app wrote itself', () => {
    expect(microphoneRefusal(new Error('No audio input in this browser.'))).toBe('No audio input in this browser.')
  })
})
