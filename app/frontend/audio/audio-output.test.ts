import { describe, expect, it, vi } from 'vitest'

import {
  BUFFER_CHOICES,
  DEFAULT_BUFFER,
  bufferFrames,
  canChooseOutput,
  deviceSampleRate,
  formatRate,
  isBluetooth,
  isBufferChoice,
  latencyHintSec,
  namedFrames,
  openOutputContext,
  otherBufferGiven,
  outputDevices,
  outputTrouble,
  sinkOf,
  systemOutputLabel,
} from './audio-output'

function device(kind: MediaDeviceKind, deviceId: string, label: string): MediaDeviceInfo {
  return { kind, deviceId, label, groupId: '', toJSON: () => ({}) }
}

/** What Chrome listed on a Mac with a Bluetooth headset as the system's output (2026-10-02). */
const MAC = [
  device('audioinput', 'default', 'Default - HDB 630 (Bluetooth)'),
  device('audioinput', 'mic', 'MacBook Pro Microphone (Built-in)'),
  device('audiooutput', 'default', 'Default - HDB 630 (Bluetooth)'),
  device('audiooutput', 'hdmi', 'Odyssey G75F (HDMI)'),
  device('audiooutput', 'headset', 'HDB 630 (Bluetooth)'),
  device('audiooutput', 'speakers', 'MacBook Pro Speakers (Built-in)'),
]

describe('the buffer asked for', () => {
  it('is the smallest by default, as a hint of zero seconds', () => {
    expect(DEFAULT_BUFFER).toBe('min')
    expect(latencyHintSec('min')).toBe(0)
  })

  it('is named in frames at the device\'s own rate, and at 48 kHz while that is not known', () => {
    // Half a frame under the size named: a browser rounding up lands on it.
    expect(latencyHintSec(256)).toBeCloseTo(255.5 / 48000, 9)
    expect(latencyHintSec(256, null)).toBe(latencyHintSec(256))
    expect(latencyHintSec(2048)).toBeCloseTo(2047.5 / 48000, 9)
    // The same 256 frames is a longer time on a slower device and a shorter one on a faster.
    expect(latencyHintSec(256, 16000)).toBeCloseTo(255.5 / 16000, 9)
    expect(latencyHintSec(256, 96000)).toBeCloseTo(255.5 / 96000, 9)
    // Each choice asks for more than the one before it.
    const hints = BUFFER_CHOICES.map((choice) => latencyHintSec(choice))
    expect([...hints].sort((a, b) => a - b)).toEqual(hints)
  })

  it('lands on the size named where a browser rounds up to steps of 128, as Chrome on a Mac does', () => {
    const given = (hintSec: number, rateHz: number) => Math.max(128, Math.ceil((hintSec * rateHz) / 128) * 128)
    for (const rateHz of [16000, 44100, 48000, 88200, 96000]) {
      for (const choice of BUFFER_CHOICES) {
        expect(given(latencyHintSec(choice, rateHz), rateHz)).toBe(namedFrames(choice))
      }
    }
  })

  it('knows its own choices from anything else in storage', () => {
    for (const choice of BUFFER_CHOICES) expect(isBufferChoice(choice)).toBe(true)
    for (const other of [128, '256', 'interactive', null, undefined, 0]) expect(isBufferChoice(other)).toBe(false)
  })

  it('reads back as the frames the device gave', () => {
    expect(bufferFrames({ sampleRate: 48000, baseLatencySec: 128 / 48000 })).toBe(128)
    expect(bufferFrames({ sampleRate: 44100, baseLatencySec: 0.01 })).toBe(441)
    expect(bufferFrames({ sampleRate: 48000, baseLatencySec: 0 })).toBe(0)
  })

  it('says when the device gave another size than the one named', () => {
    // Chromium on Linux: 10 ms for anything above the smallest.
    expect(otherBufferGiven(256, { sampleRate: 44100, baseLatencySec: 0.01 })).toBe(441)
    expect(otherBufferGiven('min', { sampleRate: 48000, baseLatencySec: 0.01 })).toBe(480)
    // The size named, give or take the rounding of a time: nothing to say.
    expect(otherBufferGiven(256, { sampleRate: 48000, baseLatencySec: 256 / 48000 })).toBeNull()
    expect(otherBufferGiven('min', { sampleRate: 44100, baseLatencySec: 0.0029 })).toBeNull()
    // No figure, nothing to say.
    expect(otherBufferGiven(512, null)).toBeNull()
    expect(otherBufferGiven(512, { sampleRate: 48000, baseLatencySec: 0 })).toBeNull()
  })
})

describe('openOutputContext', () => {
  it('asks by number, never for "interactive", which is not the smallest', () => {
    const make = vi.fn((options: AudioContextOptions) => options as unknown as AudioContext)
    openOutputContext({ buffer: 'min', sinkId: null }, make)
    expect(make).toHaveBeenLastCalledWith({ latencyHint: 0 })
    openOutputContext({ buffer: 512, sinkId: null }, make)
    expect(make).toHaveBeenLastCalledWith({ latencyHint: 511.5 / 48000 })
    // The device's rate, where it was told: the same frames there.
    openOutputContext({ buffer: 512, sinkId: 'interface', rateHz: 96000 }, make)
    expect(make).toHaveBeenLastCalledWith({ latencyHint: 511.5 / 96000, sinkId: 'interface' })
  })

  it('opens on the chosen device, so the context runs at that device\'s rate', () => {
    const make = vi.fn((options: AudioContextOptions) => options as unknown as AudioContext)
    openOutputContext({ buffer: 'min', sinkId: 'interface' }, make)
    expect(make).toHaveBeenCalledTimes(1)
    expect(make).toHaveBeenLastCalledWith({ latencyHint: 0, sinkId: 'interface' })
  })

  it('falls back to the system output where the browser refuses the device', () => {
    const make = vi.fn((options: AudioContextOptions & { sinkId?: string }) => {
      if (options.sinkId) throw new TypeError('sinkId')
      return options as unknown as AudioContext
    })
    expect(openOutputContext({ buffer: 256, sinkId: 'gone' }, make)).toEqual({ latencyHint: 255.5 / 48000 })
    expect(make).toHaveBeenCalledTimes(2)
  })
})

describe('the devices a browser lists', () => {
  it('are the outputs with a name of their own, without the system\'s entries', () => {
    expect(outputDevices(MAC)).toEqual([
      { id: 'hdmi', label: 'Odyssey G75F (HDMI)' },
      { id: 'headset', label: 'HDB 630 (Bluetooth)' },
      { id: 'speakers', label: 'MacBook Pro Speakers (Built-in)' },
    ])
  })

  it('are none before the microphone is allowed: one entry with no id and no name', () => {
    expect(outputDevices([device('audiooutput', '', '')])).toEqual([])
    expect(systemOutputLabel([device('audiooutput', '', '')])).toBeNull()
  })

  it('get a number where the browser gives an id and no name', () => {
    expect(outputDevices([device('audiooutput', 'a', ''), device('audiooutput', 'b', '')])).toEqual([
      { id: 'a', label: 'Output 1' },
      { id: 'b', label: 'Output 2' },
    ])
  })

  it('say what the system output is, without "Default -"', () => {
    expect(systemOutputLabel(MAC)).toBe('HDB 630 (Bluetooth)')
    expect(systemOutputLabel([])).toBeNull()
  })
})

describe('sinkOf', () => {
  it('is null for the system output, however the browser spells it', () => {
    expect(sinkOf({})).toBeNull()
    expect(sinkOf({ sinkId: '' })).toBeNull()
    expect(sinkOf({ sinkId: 'default' })).toBeNull()
    expect(sinkOf({ sinkId: { type: 'none' } })).toBeNull()
    expect(sinkOf({ sinkId: 'speakers' })).toBe('speakers')
  })
})

describe('canChooseOutput', () => {
  it('follows setSinkId on the context', () => {
    expect(canChooseOutput({ setSinkId: () => Promise.resolve() })).toBe(true)
    expect(canChooseOutput({})).toBe(false)
    expect(canChooseOutput(null)).toBe(false)
  })
})

describe('what no buffer removes', () => {
  it('names Bluetooth by its label', () => {
    expect(isBluetooth('HDB 630 (Bluetooth)')).toBe(true)
    expect(isBluetooth("Kieran's AirPods Pro")).toBe(true)
    expect(isBluetooth('MacBook Pro Speakers (Built-in)')).toBe(false)
    expect(isBluetooth(null)).toBe(false)
  })

  it('calls a headset in call mode by its rate, whatever it is named', () => {
    // The Mac above: its headset's microphone was in use, and the output ran at 16 kHz.
    expect(outputTrouble({ label: 'HDB 630 (Bluetooth)', sampleRate: 16000 })).toBe('call-mode')
    expect(outputTrouble({ label: null, sampleRate: 8000 })).toBe('call-mode')
    expect(outputTrouble({ label: 'HDB 630 (Bluetooth)', sampleRate: 48000 })).toBe('bluetooth')
    expect(outputTrouble({ label: 'Scarlett 2i2 USB', sampleRate: 44100 })).toBeNull()
    expect(outputTrouble({ label: null, sampleRate: null })).toBeNull()
  })
})

describe('deviceSampleRate', () => {
  it('reads the rate of a context opened on the device, and closes it', () => {
    const close = vi.fn(() => Promise.resolve())
    const make = vi.fn(() => ({ sampleRate: 96000, close }) as unknown as AudioContext)
    expect(deviceSampleRate('interface', make)).toBe(96000)
    expect(make).toHaveBeenCalledWith({ latencyHint: 'playback', sinkId: 'interface' })
    expect(close).toHaveBeenCalledTimes(1)
    deviceSampleRate(null, make)
    expect(make).toHaveBeenLastCalledWith({ latencyHint: 'playback' })
  })

  it('is null where no context opens there', () => {
    expect(
      deviceSampleRate('gone', () => {
        throw new Error('NotFoundError')
      }),
    ).toBeNull()
  })
})

describe('formatRate', () => {
  it('writes whole and fractional kilohertz', () => {
    expect(formatRate(48000)).toBe('48 kHz')
    expect(formatRate(44100)).toBe('44.1 kHz')
    expect(formatRate(16000)).toBe('16 kHz')
  })
})
