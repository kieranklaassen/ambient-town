import { describe, expect, it } from 'vitest'

import {
  DEFAULT_SECOND_INPUT,
  SECOND_INPUT_GAIN_MAX,
  SECOND_INPUT_SETTINGS_KEY,
  oneCaptureAtATime,
  readSecondInput,
  secondInputChoice,
  secondInputDevices,
  secondInputGainDb,
  secondInputNotice,
  storeSecondInput,
} from './second-input'

function storage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    items,
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

// A machine as Chrome lists it: the system's choice beside the device it stands for, under one group.
const DEFAULT = { id: 'default', label: 'Default - USB microphone', groupId: 'usb' }
const USB = { id: 'usb-mic', label: 'USB microphone', groupId: 'usb' }
const INTERFACE = { id: 'interface', label: 'Audio interface', groupId: 'rack' }
const BUILT_IN = { id: 'built-in', label: 'Built-in microphone', groupId: 'laptop' }
const LINK = { id: 'link:Studio/Main', label: 'Link: Main (Studio)', link: { name: 'Main', peerName: 'Studio' } }
const LISTED = [DEFAULT, USB, INTERFACE, BUILT_IN, LINK]

describe('the second input, kept between visits', () => {
  it('is off, on any other device, as it comes in, until something is chosen', () => {
    expect(readSecondInput(null)).toEqual(DEFAULT_SECOND_INPUT)
    expect(readSecondInput(storage())).toEqual({ on: false, deviceId: null, mode: 'stereo', gain: 1, voiceOver: false })
  })

  it('reads back what was stored', () => {
    const kept = storage()
    storeSecondInput(kept, { on: true, deviceId: 'interface', mode: 'left', gain: 0.5, voiceOver: true })
    expect(readSecondInput(kept)).toEqual({ on: true, deviceId: 'interface', mode: 'left', gain: 0.5, voiceOver: true })
    // One kept before there was a voice over is not one.
    kept.setItem(SECOND_INPUT_SETTINGS_KEY, JSON.stringify({ on: true, deviceId: 'interface', mode: 'left', gain: 0.5 }))
    expect(readSecondInput(kept).voiceOver).toBe(false)
  })

  it('takes nothing from a store that holds something else', () => {
    expect(readSecondInput(storage({ [SECOND_INPUT_SETTINGS_KEY]: 'not json' }))).toEqual(DEFAULT_SECOND_INPUT)
    expect(readSecondInput(storage({ [SECOND_INPUT_SETTINGS_KEY]: 'null' }))).toEqual(DEFAULT_SECOND_INPUT)
    expect(
      readSecondInput(storage({ [SECOND_INPUT_SETTINGS_KEY]: JSON.stringify({ on: 'yes', deviceId: 7, mode: 'both', gain: 40, voiceOver: 'yes' }) })),
    ).toEqual({ on: false, deviceId: null, mode: 'stereo', gain: SECOND_INPUT_GAIN_MAX, voiceOver: false })
  })
})

describe('the device a second input opens', () => {
  it('is the one asked for', () => {
    expect(secondInputChoice('interface', LISTED, 'usb-mic')).toEqual({ deviceId: 'interface' })
  })

  it('is the first other device there is when none is asked for', () => {
    expect(secondInputChoice(null, LISTED, 'usb-mic')).toEqual({ deviceId: 'interface' })
    expect(secondInputChoice(null, LISTED, 'interface')).toEqual({ deviceId: 'usb-mic' })
  })

  it('stays on the device that is open while it can, with none asked for', () => {
    // The first input moves off the USB microphone: the interface, already playing, is not left for it.
    expect(secondInputChoice(null, LISTED, 'built-in')).toEqual({ deviceId: 'usb-mic' })
    expect(secondInputChoice(null, LISTED, 'built-in', 'interface')).toEqual({ deviceId: 'interface' })
    // Until the first input takes it, or it is unplugged.
    expect(secondInputChoice(null, LISTED, 'interface', 'interface')).toEqual({ deviceId: 'usb-mic' })
    expect(secondInputChoice(null, [DEFAULT, USB, BUILT_IN], 'default', 'interface')).toEqual({ deviceId: 'built-in' })
    // A device asked for by name is the choice whatever was open.
    expect(secondInputChoice('built-in', LISTED, 'usb-mic', 'interface')).toEqual({ deviceId: 'built-in' })
  })

  it('is never the hardware the first is on, under whichever of its names', () => {
    // The first input on the system's choice, which here is the USB microphone: its own entry is the same device.
    expect(secondInputChoice(null, LISTED, 'default')).toEqual({ deviceId: 'interface' })
    expect(secondInputChoice('usb-mic', LISTED, 'default')).toEqual({ none: 'same' })
    expect(secondInputChoice('default', LISTED, 'usb-mic')).toEqual({ none: 'same' })
    expect(secondInputChoice('interface', LISTED, 'interface')).toEqual({ none: 'same' })
  })

  it('is never the system’s stand-in by itself, nor a Link channel', () => {
    // Where the browser groups nothing, the stand-in could be any of them: it is passed over.
    const ungrouped = [{ id: 'default', label: 'Default' }, { id: 'a', label: 'A' }, { id: 'b', label: 'B' }]
    expect(secondInputChoice(null, ungrouped, 'a')).toEqual({ deviceId: 'b' })
    expect(secondInputChoice(null, [LINK, USB], 'usb-mic')).toEqual({ none: 'alone' })
    expect(secondInputChoice(LINK.id, LISTED, 'usb-mic')).toEqual({ none: 'missing' })
  })

  it('says a device that was asked for is not there, and that one device is one', () => {
    expect(secondInputChoice('gone', LISTED, 'usb-mic')).toEqual({ none: 'missing' })
    expect(secondInputChoice(null, [DEFAULT, USB], 'usb-mic')).toEqual({ none: 'alone' })
    expect(secondInputChoice(null, [], null)).toEqual({ none: 'alone' })
  })

  it('tries a device asked for by name while the browser lists nothing', () => {
    // No microphone has been allowed yet (the first input is a Link channel): nothing is listed by id.
    expect(secondInputChoice('interface', [LINK], LINK.id)).toEqual({ deviceId: 'interface' })
  })

  it('goes beside a Link channel as it goes beside a device', () => {
    expect(secondInputChoice(null, LISTED, LINK.id)).toEqual({ deviceId: 'usb-mic' })
  })

  it('offers every device but the first input’s own and Link channels', () => {
    expect(secondInputDevices(LISTED, 'default').map((device) => device.id)).toEqual(['interface', 'built-in'])
    expect(secondInputDevices(LISTED, 'interface').map((device) => device.id)).toEqual(['default', 'usb-mic', 'built-in'])
    expect(secondInputDevices(LISTED, null).map((device) => device.id)).toEqual(['default', 'usb-mic', 'interface', 'built-in'])
  })

  it('says in plain words why it is not playing', () => {
    expect(secondInputNotice(null)).toBeNull()
    for (const reason of ['input-off', 'same', 'missing', 'alone'] as const) {
      expect(secondInputNotice(reason)).toMatch(/\.$/)
    }
  })
})

describe('a browser that holds one capture at a time', () => {
  const SAFARI = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15'
  const CHROME = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36'
  const DESKTOP = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) ambient-live/1.0.0 Chrome/140.0.0.0 Electron/38.0.0 Safari/537.36'
  const CHROME_ON_A_PHONE = 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) CriOS/140.0.0.0 Mobile/15E148 Safari/604.1'
  const FIREFOX = 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10.15; rv:143.0) Gecko/20100101 Firefox/143.0'

  it('is Safari, and every browser on a phone of the same maker', () => {
    expect(oneCaptureAtATime(SAFARI)).toBe(true)
    expect(oneCaptureAtATime(CHROME_ON_A_PHONE)).toBe(true)
  })

  it('is not Chrome, the desktop app or Firefox', () => {
    expect(oneCaptureAtATime(CHROME)).toBe(false)
    expect(oneCaptureAtATime(DESKTOP)).toBe(false)
    expect(oneCaptureAtATime(FIREFOX)).toBe(false)
    expect(oneCaptureAtATime('')).toBe(false)
  })
})

describe('the second input’s level in dB', () => {
  it('is 0 as it comes in, about 6 at the top, and nothing at the bottom', () => {
    expect(secondInputGainDb(1)).toBe(0)
    expect(secondInputGainDb(SECOND_INPUT_GAIN_MAX)).toBeCloseTo(6.02, 2)
    expect(secondInputGainDb(0)).toBeNull()
  })
})
