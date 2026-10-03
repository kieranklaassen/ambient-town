// A device keeps answering to the id it shipped with: what names it by a
// former id is moved on to the id of today, and nothing else is touched.

import { describe, expect, it } from 'vitest'

import { allDevices, type Patch } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { createArrangementScore } from './arrangement-score'
import {
  currentDeviceId,
  currentPatchDevice,
  currentPickKey,
  withCurrentIds,
  withCurrentPatchIds,
} from './device-ids'

/** Every id a device of the library went by, with the id it goes by today. */
const RENAMED: readonly (readonly [former: string, current: string])[] = [
  ['dattorro', 'plate-reverb'],
  ['zita-rev1', 'hall-reverb'],
  ['limiter-1176', 'fet-limiter'],
]

describe('currentDeviceId', () => {
  it('gives the id of today for an id a device had before', () => {
    for (const [former, current] of RENAMED) {
      expect(currentDeviceId(former)).toBe(current)
      expect(currentDeviceId(current)).toBe(current)
    }
  })

  it('knows every former id the library lists, so a device renamed there needs nothing here', () => {
    const listed = STOCK_WASM_DEVICES.flatMap((device) =>
      (device.formerIds ?? []).map((former) => [former, device.id] as const),
    )
    expect(listed).toEqual(expect.arrayContaining(RENAMED.map((pair) => [...pair])))
    for (const [former, current] of listed) expect(currentDeviceId(former)).toBe(current)
  })

  it('leaves alone an id that was never renamed, the sine core and what the library does not ship', () => {
    for (const id of ['tape-echo', 'sine', 'utility', 'vst3:0123:Some Reverb', '', 'default']) {
      expect(currentDeviceId(id)).toBe(id)
    }
  })
})

describe('withCurrentIds', () => {
  it('moves a score saved under former ids on to the ids of today, with every instance as it was', () => {
    const fresh = createArrangementScore()
    const saved = {
      ...fresh,
      master: {
        ...fresh.master,
        inserts: [
          { id: 'zita-rev1-1', deviceId: 'zita-rev1', preset: 'Hall', params: { mix: 0.4 }, bypass: false },
          { id: 'dattorro-1', deviceId: 'dattorro', params: { decay: 0.62 }, bypass: true },
          ...fresh.master.inserts,
        ],
      },
    }
    const opened = withCurrentIds(saved)
    expect(opened.master.inserts.slice(0, 2)).toEqual([
      { id: 'zita-rev1-1', deviceId: 'hall-reverb', preset: 'Hall', params: { mix: 0.4 }, bypass: false },
      { id: 'dattorro-1', deviceId: 'plate-reverb', params: { decay: 0.62 }, bypass: true },
    ])
    // Everything else is the very same.
    expect(opened.master.inserts.slice(2)).toEqual(fresh.master.inserts)
    expect(opened.tracks).toEqual(saved.tracks)
    expect(allDevices(opened).map((device) => device.id)).toEqual(allDevices(saved).map((device) => device.id))
  })

  it('hands back the same score when no device was renamed', () => {
    const score = createArrangementScore()
    expect(withCurrentIds(score)).toBe(score)
  })
})

describe('withCurrentPatchIds', () => {
  const patch: Patch = {
    id: 'made-old-rooms',
    name: 'Old rooms',
    category: 'space',
    description: '',
    effects: [
      { deviceId: 'tape-echo', preset: 'Three heads' },
      { deviceId: 'zita-rev1', preset: 'Hall', params: { mix: 0.4 } },
      { deviceId: 'limiter-1176', bypass: true },
    ],
  }

  it('moves the devices of a patch on, with their presets, values and order', () => {
    expect(withCurrentPatchIds(patch)).toEqual({
      ...patch,
      effects: [
        { deviceId: 'tape-echo', preset: 'Three heads' },
        { deviceId: 'hall-reverb', preset: 'Hall', params: { mix: 0.4 } },
        { deviceId: 'fet-limiter', bypass: true },
      ],
    })
  })

  it('moves an instrument on too, and adds none where there is none', () => {
    const chain = withCurrentPatchIds(patch)
    expect('instrument' in chain).toBe(false)
    const preset = { ...patch, instrument: { deviceId: 'sine', params: { gain: 0.2 } } }
    expect(withCurrentPatchIds(preset).instrument).toBe(preset.instrument)
  })

  it('hands back the same patch, and the same device, when nothing was renamed', () => {
    const current = withCurrentPatchIds(patch)
    expect(withCurrentPatchIds(current)).toBe(current)
    expect(currentPatchDevice(current.effects[0])).toBe(current.effects[0])
  })
})

describe('currentPickKey', () => {
  it('moves the star of a device and of a device\'s preset on', () => {
    expect(currentPickKey('device:dattorro')).toBe('device:plate-reverb')
    expect(currentPickKey('preset:zita-rev1:Hall')).toBe('preset:hall-reverb:Hall')
    expect(currentPickKey('preset:limiter-1176:All: in')).toBe('preset:fet-limiter:All: in')
  })

  it('leaves every other key as it is', () => {
    for (const key of [
      'device:tape-echo',
      'preset:ember:Warm Pad',
      'preset:vst3:0123:Some Reverb:Big',
      'sound:dattorro',
      'chain:zita-rev1',
      'sample:12',
      'sample:local:dattorro.wav',
      'device',
      '',
    ]) {
      expect(currentPickKey(key)).toBe(key)
    }
  })
})
