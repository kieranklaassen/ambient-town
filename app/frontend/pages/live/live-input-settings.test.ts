import { describe, expect, it } from 'vitest'

import { linkInputId } from '@/audio/link-receive'

import {
  ASSUMED_INPUT_LATENCY_SEC,
  DEFAULT_INPUT_SETTINGS,
  INPUT_SETTINGS_KEY,
  LINK_INPUT_REFUSALS,
  linkInputNotice,
  MICROPHONE_NONE,
  microphonePlace,
  microphoneRefusal,
  recordRefusal,
  singRefusal,
  speakerBesideMicrophone,
  outputPath,
  readInputSettings,
  storeInputSettings,
  takeLatency,
  type LinkInputStanding,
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

  it('keep a Link channel as the device, by the id built from its names', () => {
    const storage = memoryStorage()
    const deviceId = linkInputId({ name: 'Main', peerName: 'Studio' })
    storeInputSettings(storage, { ...DEFAULT_INPUT_SETTINGS, deviceId })
    expect(readInputSettings(storage).deviceId).toBe('link:Studio/Main')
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

  it('places a take from a Link channel by the channel’s delay and the master’s chain, with nothing guessed', () => {
    // The master limiter's 77 samples at 48 kHz, and a channel that plays 65 ms behind its sender.
    const masterLatencySec = 77 / 48000
    const placed = takeLatency({
      measuredSec: null,
      context,
      trackLatencySec: null,
      link: { delaySec: 0.065, masterLatencySec },
    })
    expect(placed.source).toBe('link')
    expect(placed.settling).toBeUndefined()
    expect(placed.sec).toBeCloseTo(0.065 + 77 / 48000, 12)
    // The way out to the speakers is no part of it: Link already counts where the sound is heard.
    const elsewhere = takeLatency({
      measuredSec: null,
      context: { sampleRate: 48000, baseLatencySec: 0.04, outputLatencySec: 0.2 },
      trackLatencySec: 0.03,
      link: { delaySec: 0.065, masterLatencySec },
    })
    expect(elsewhere.sec).toBe(placed.sec)
  })

  it('leaves a round trip measured on some device out of a Link channel’s takes', () => {
    const placed = takeLatency({
      measuredSec: 0.021,
      context,
      trackLatencySec: 0.004,
      link: { delaySec: 0.01, masterLatencySec: 0 },
    })
    expect(placed).toEqual({ sec: 0.01, source: 'link' })
  })

  it('counts a Link channel’s delay as nothing while it is settling, and says so', () => {
    const settling = takeLatency({
      measuredSec: null,
      context,
      trackLatencySec: null,
      link: { delaySec: null, masterLatencySec: 0.002 },
    })
    expect(settling).toEqual({ sec: 0.002, source: 'link', settling: true })
    // A master that cannot say what it holds back counts as nothing too.
    expect(
      takeLatency({ measuredSec: null, context, trackLatencySec: null, link: { delaySec: null, masterLatencySec: NaN } }),
    ).toEqual({ sec: 0, source: 'link', settling: true })
  })

  it('is a device’s again once the input is no Link channel', () => {
    expect(takeLatency({ measuredSec: 0.021, context, trackLatencySec: 0.004, link: null }).source).toBe('measured')
  })
})

describe('linkInputNotice', () => {
  const main = { name: 'Main', peerName: 'Studio' }
  const output = {} as AudioNode

  it('says what a Link input that is on and silent is waiting for', () => {
    const standing: [LinkInputStanding, string][] = [
      [{ status: 'waiting' }, 'Waiting for Main from Studio on Link.'],
      [{ status: 'link-off' }, 'Link is off. Main from Studio plays in once it is on.'],
      [{ status: 'no-host' }, 'The plug-in host is not running. Main from Studio plays in once it is back.'],
      [
        { status: 'failed', during: 'opening', detail: 'WebSocket closed: 1006' },
        'Main from Studio could not be opened on Link. It is tried again when the channel comes back.',
      ],
      [
        { status: 'failed', during: 'playing', detail: 'ECONNRESET' },
        'Main from Studio stopped on Link. It plays in again when the channel comes back.',
      ],
    ]
    for (const [state, words] of standing) expect(linkInputNotice(main, state)).toBe(words)
  })

  it('never shows the library’s own words for a failure', () => {
    for (const during of ['opening', 'playing'] as const) {
      const notice = linkInputNotice(main, { status: 'failed', during, detail: 'TypeError: x is undefined' })
      expect(notice).not.toContain('TypeError')
    }
  })

  it('has nothing to say while the channel plays or is being opened', () => {
    expect(linkInputNotice(main, { status: 'playing', output, delaySec: null })).toBeNull()
    expect(linkInputNotice(main, { status: 'opening' })).toBeNull()
    // A host that cannot receive is a refusal, not something to wait for.
    expect(linkInputNotice(main, { status: 'unsupported' })).toBeNull()
    expect(LINK_INPUT_REFUSALS.unsupported).toContain('npm run desktop:host')
  })

  it('uses no dash where a comma or a full stop will do', () => {
    const all = [
      ...Object.values(LINK_INPUT_REFUSALS),
      linkInputNotice(main, { status: 'waiting' }),
      linkInputNotice(main, { status: 'link-off' }),
      linkInputNotice(main, { status: 'no-host' }),
      linkInputNotice(main, { status: 'failed', during: 'opening', detail: '' }),
      linkInputNotice(main, { status: 'failed', during: 'playing', detail: '' }),
    ]
    for (const words of all) expect(words).not.toMatch(/[—–]/)
  })
})

describe('recordRefusal', () => {
  const NOT_ALLOWED = microphoneRefusal(new DOMException('Permission denied', 'NotAllowedError'))
  const NOT_FOUND = microphoneRefusal(new DOMException('Requested device not found', 'NotFoundError'))
  const IN_USE = microphoneRefusal(new DOMException('Could not start audio source', 'NotReadableError'))

  it('says what Record needs, what the browser said, and what to do about it', () => {
    expect(recordRefusal(NOT_FOUND, 'browser')).toBe(
      'Record needs the live input. No microphone was found. Plug an input in or switch it on, then pick it under Device on the Input tab.',
    )
    expect(recordRefusal(IN_USE, 'browser')).toBe(
      'Record needs the live input. The microphone is in use elsewhere or could not be started. Close what is holding it, or pick another under Device on the Input tab.',
    )
  })

  it('sends a refused microphone to whoever allows it where the app runs', () => {
    expect(recordRefusal(NOT_ALLOWED, 'browser')).toContain('Allow the microphone for this page in the browser')
    expect(recordRefusal(NOT_ALLOWED, 'desktop')).toContain('System Settings, Privacy & Security, Microphone')
    expect(recordRefusal(NOT_ALLOWED, 'frame')).toContain('open the app in a tab of its own')
    for (const place of ['browser', 'desktop', 'frame'] as const) {
      expect(recordRefusal(NOT_ALLOWED, place)).toContain('The microphone is not allowed on this page.')
    }
  })

  it('points at the Input tab when the input gave no reason, or one of its own', () => {
    expect(recordRefusal(null, 'browser')).toBe(
      'Record needs the live input. It could not be opened. The Input tab has the device to pick and says more.',
    )
    expect(recordRefusal('No audio input in this browser.', 'browser')).toBe(
      'Record needs the live input. No audio input in this browser. The Input tab has the device to pick and says more.',
    )
  })
})

describe('microphonePlace', () => {
  it('knows the desktop app, a page inside another page, and a tab of its own', () => {
    const tab = { self: {} as unknown, top: null as unknown }
    tab.top = tab.self
    expect(microphonePlace(tab)).toBe('browser')
    expect(microphonePlace({ self: {}, top: {} })).toBe('frame')
    expect(microphonePlace({ ambientLiveDesktop: {}, self: {}, top: {} })).toBe('desktop')
    // Not a page at all (a test, a worker): nobody is round it.
    expect(microphonePlace({})).toBe('browser')
  })

  it('knows a browser on a phone or a tablet by the finger that works it', () => {
    const finger = { matchMedia: (query: string) => ({ matches: query === '(pointer: coarse)' }) }
    const pointer = { matchMedia: () => ({ matches: false }) }
    expect(microphonePlace(finger)).toBe('touch')
    expect(microphonePlace(pointer)).toBe('browser')
    expect(microphonePlace({ ...finger, ambientLiveDesktop: {} })).toBe('desktop')
    expect(speakerBesideMicrophone(finger)).toBe(true)
    expect(speakerBesideMicrophone(pointer)).toBe(false)
    expect(speakerBesideMicrophone({})).toBe(false)
  })

  it('says what to do on a phone, where there is no cell beside the address', () => {
    expect(singRefusal('The microphone is not allowed on this page.', 'touch')).toBe(
      "Sing listens to the live input. The microphone is not allowed on this page. Load the page again and allow it when asked, or allow this browser the microphone in the device's settings, then switch Sing on again.",
    )
    expect(singRefusal(MICROPHONE_NONE, 'touch')).toBe(
      "Sing listens to the live input. No audio input in this browser. Open the page in the phone's own browser, at an address that begins with https.",
    )
  })

  it('takes a page that may not look outward for one inside another', () => {
    const walled = {
      self: {},
      get top(): unknown {
        throw new DOMException('Blocked a frame', 'SecurityError')
      },
    }
    expect(microphonePlace(walled)).toBe('frame')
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
    expect(microphoneRefusal('nope')).toBe('The microphone could not be opened.')
    expect(microphoneRefusal(new Error(''))).toBe('The microphone could not be opened.')
  })

  it('keeps the browser\'s name for a refusal it has no words for', () => {
    expect(microphoneRefusal(new DOMException('Something new', 'UnknownError'))).toBe(
      'The microphone could not be opened (UnknownError).',
    )
    expect(
      microphoneRefusal(new DOMException('AudioSession category is not compatible with audio capture.', 'InvalidStateError')),
    ).toBe('The microphone could not be opened (InvalidStateError).')
  })

  it('passes on a reason the app wrote itself', () => {
    expect(microphoneRefusal(new Error('No audio input in this browser.'))).toBe('No audio input in this browser.')
  })
})
