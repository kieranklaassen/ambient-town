import { describe, expect, it } from 'vitest'

import { DeviceRegistry, ScoreDocument, hasPreset, validateScore, type DeviceDescriptor } from '@kieranklaassen/live-mix'
import { isMissingNativeDevice } from '@kieranklaassen/live-mix/native'

import { BUILT_IN_INSTRUMENT, INPUT_TRACK, SYNTH_TRACK, createArrangementScore, instrumentOf, repairOps, soundOps } from './arrangement-score'
import { SINE_DESCRIPTOR } from './instrument'
import {
  isUnknownDevice,
  isUnknownPreset,
  nameFromId,
  standInForUnknown,
  unknownInPatch,
  UNKNOWN_INFO,
  unknownInfo,
  unknownLine,
  unknownShortLine,
  unknownPartChannel,
  unknownPartName,
  unknownParts,
  type UnknownPart,
} from './unknown-devices'

/** A device of this build, with one knob and one preset. */
function known(id: string, name: string, more: Partial<DeviceDescriptor> = {}): DeviceDescriptor {
  return {
    id,
    name,
    kind: 'test',
    category: 'other',
    version: 1,
    params: { amount: { id: 0, name: 'amount', min: 0, max: 1, default: 0, taper: 'linear', unit: '' } },
    presets: { Init: {} },
    create: () => {
      throw new Error('not made in this test')
    },
    ...more,
  }
}

/** A registry with what `createArrangementScore` names, and one effect of this build. */
function registry(): DeviceRegistry {
  const devices = new DeviceRegistry()
  for (const { deviceId } of [...createArrangementScore().master.inserts]) devices.register(known(deviceId, 'Limiter', { dynamicParams: true }))
  // The trim every sound's track carries.
  devices.register(known('utility', 'Utility', { dynamicParams: true }))
  devices.register(known('echo', 'Echo'))
  return devices
}

/** A piece with an instrument, two effects, a preset and a setting of a later build. */
function later(harpPreset = 'Dusk', echoPreset = 'Wide'): ScoreDocument {
  const document = new ScoreDocument(createArrangementScore())
  document.apply({
    type: 'device.replace',
    id: instrumentOf(document.score)!.id,
    device: { id: 'keys-1', deviceId: 'wind-harp', preset: harpPreset, params: { tone: 0.4 }, bypass: false },
  })
  for (const op of soundOps(document.score, { sampleId: 7, name: 'Rain' })) document.apply(op)
  document.apply({
    type: 'device.add',
    owner: 'brush-7',
    device: { id: 'fx-1', deviceId: 'grain_cloud', params: { size: 2 }, bypass: false },
  })
  document.apply({
    type: 'device.add',
    owner: 'master',
    device: { id: 'echo-1', deviceId: 'echo', preset: echoPreset, params: { amount: 0.5, spread: 3 }, bypass: false },
  })
  return document
}

describe('the name of a device this build has only the id of', () => {
  it('sets the words of the id apart and capitalises them', () => {
    expect(nameFromId('wind-harp')).toBe('Wind Harp')
    expect(nameFromId('grain_cloud')).toBe('Grain Cloud')
    expect(nameFromId('flock')).toBe('Flock')
    expect(nameFromId('--')).toBe('--')
  })
})

describe('standing in for what a piece names that this build lacks', () => {
  it('registers a stand-in for each device, an instrument where it is under the keys, and makes the piece one the renderer takes', () => {
    const devices = registry()
    const { score } = later()
    expect(validateScore(score, { devices }).length).toBeGreaterThan(0)

    standInForUnknown(score, devices)
    expect(devices.describe('wind-harp')).toMatchObject({
      name: 'Wind Harp',
      category: 'instrument',
      unavailable: true,
      dynamicParams: true,
    })
    expect(devices.describe('grain_cloud')).toMatchObject({ name: 'Grain Cloud', category: 'other', unavailable: true })
    expect(isUnknownDevice(devices.describe('wind-harp'))).toBe(true)
    expect(isUnknownDevice(devices.describe('echo'))).toBe(false)
    // The preset of a stand-in and the preset this build's echo lacks are both names the registry now answers to.
    expect(hasPreset(devices.describe('wind-harp'), 'Dusk')).toBe(true)
    expect(hasPreset(devices.describe('echo'), 'Wide')).toBe(true)
    // What is left for the document to mend is the one setting the echo has no knob for.
    expect(validateScore(score, { devices }).map((issue) => issue.message)).toEqual([expect.stringContaining('spread')])
  })

  it('leaves the list of presets a picker shows as it was, and the device of this build otherwise the same', () => {
    const devices = registry()
    const before = devices.describe('echo')
    standInForUnknown(later().score, devices)
    const after = devices.describe('echo')
    expect(Object.keys(after.presets ?? {})).toEqual(['Init'])
    expect(after.params).toBe(before.params)
    expect(after.name).toBe('Echo')
    // A stand-in is in no list a picker reads: it is marked as one that cannot be had.
    expect(devices.list().filter((descriptor) => !descriptor.unavailable).map((descriptor) => descriptor.id)).not.toContain('wind-harp')
  })

  it('changes nothing when asked again, and keeps a preset name it was given for the next piece', () => {
    const devices = registry()
    const { score } = later()
    standInForUnknown(score, devices)
    const harp = devices.describe('wind-harp')
    const echo = devices.describe('echo')
    standInForUnknown(score, devices)
    expect(devices.describe('wind-harp')).toBe(harp)
    expect(devices.describe('echo')).toBe(echo)

    // Another piece names another preset of each: the same descriptors answer to both.
    standInForUnknown(later('Dawn', 'Narrow').score, devices)
    expect(devices.describe('echo')).toBe(echo)
    for (const name of ['Wide', 'Narrow']) expect(isUnknownPreset(devices, 'echo', name)).toBe(true)
    for (const name of ['Dusk', 'Dawn']) expect(hasPreset(devices.describe('wind-harp'), name)).toBe(true)
  })

  it('tells a preset this build lacks from one it has, and says nothing of a stand-in’s own', () => {
    const devices = registry()
    standInForUnknown(later().score, devices)
    expect(isUnknownPreset(devices, 'echo', 'Wide')).toBe(true)
    expect(isUnknownPreset(devices, 'echo', 'Init')).toBe(false)
    expect(isUnknownPreset(devices, 'echo', undefined)).toBe(false)
    expect(isUnknownPreset(devices, 'wind-harp', 'Dusk')).toBe(false)
    expect(isUnknownPreset(devices, 'never-named', 'Wide')).toBe(false)
    // Another registry was told nothing.
    expect(isUnknownPreset(registry(), 'echo', 'Wide')).toBe(false)
  })

  it('does not call a preset the device itself retired unknown, beside one that is', () => {
    const devices = registry()
    devices.register(known('tape', 'Tape', { retiredPresets: { 'Studio master': { amount: 0.3 } } }))
    const document = later()
    const add = (id: string, preset: string) =>
      document.apply({ type: 'device.add', owner: 'master', device: { id, deviceId: 'tape', preset, params: {}, bypass: false } })
    add('tape-1', 'Studio master')
    add('tape-2', 'Of a later build')
    standInForUnknown(document.score, devices)
    // The retired preset loads as it always did, with its own settings; only the other is kept by name alone.
    expect(devices.describe('tape').retiredPresets?.['Studio master']).toEqual({ amount: 0.3 })
    expect(isUnknownPreset(devices, 'tape', 'Studio master')).toBe(false)
    expect(isUnknownPreset(devices, 'tape', 'Of a later build')).toBe(true)
    expect(unknownParts(document.score, devices).filter((part) => part.deviceId === 'tape')).toEqual([
      { kind: 'preset', owner: 'master', device: 'tape-2', deviceId: 'tape', name: 'Tape', preset: 'Of a later build' },
    ])
  })

  it('keeps the names it added when the device is registered again by someone else', () => {
    const devices = registry()
    const document = later()
    standInForUnknown(document.score, devices)
    expect(hasPreset(devices.describe('echo'), 'Wide')).toBe(true)
    // As a host does when it finds the device again: the descriptor is replaced, and with it the added name.
    devices.register(known('echo', 'Echo'), { replace: true })
    expect(hasPreset(devices.describe('echo'), 'Wide')).toBe(false)
    standInForUnknown(later('Dusk', 'Narrow').score, devices)
    for (const name of ['Wide', 'Narrow']) {
      expect(hasPreset(devices.describe('echo'), name)).toBe(true)
      expect(isUnknownPreset(devices, 'echo', name)).toBe(true)
    }
  })

  it('keeps a preset the sine core is named with, though the core itself is never stood in for', () => {
    const devices = registry()
    // The knobs of the real one, since a new piece says where its Gain stands.
    devices.register(known(BUILT_IN_INSTRUMENT, 'Sine', { category: 'instrument', presets: {}, params: SINE_DESCRIPTOR.params }))
    const document = new ScoreDocument(createArrangementScore())
    const sine = instrumentOf(document.score)!
    document.apply({ type: 'device.replace', id: sine.id, device: { ...sine, preset: 'Of a later build' } })
    expect(validateScore(document.score, { devices }).length).toBeGreaterThan(0)
    standInForUnknown(document.score, devices)
    expect(validateScore(document.score, { devices })).toEqual([])
    expect(isUnknownDevice(devices.describe(BUILT_IN_INSTRUMENT))).toBe(false)
    expect(unknownParts(document.score, devices)).toEqual([
      { kind: 'preset', owner: SYNTH_TRACK, device: sine.id, deviceId: BUILT_IN_INSTRUMENT, name: 'Sine', preset: 'Of a later build' },
    ])
  })

  it('names what a preset or a chain about to be loaded holds that this build only keeps', () => {
    const devices = registry()
    standInForUnknown(later().score, devices)
    expect(unknownInPatch({ effects: [{ deviceId: 'echo', params: {} }] }, devices)).toBeNull()
    expect(unknownInPatch({ effects: [{ deviceId: 'echo', params: {} }, { deviceId: 'grain_cloud', params: {} }] }, devices)).toBe(
      'this build does not have the effect Grain Cloud',
    )
    expect(unknownInPatch({ instrument: { deviceId: 'wind-harp', params: {} }, effects: [] }, devices)).toBe(
      'this build does not have the instrument Wind Harp',
    )
    expect(unknownInPatch({ effects: [{ deviceId: 'echo', preset: 'Wide', params: {} }] }, devices)).toBe(
      'this build does not have the preset Wide of Echo',
    )
    expect(unknownInPatch({ effects: [{ deviceId: 'echo', preset: 'Init', params: {} }] }, devices)).toBeNull()
  })

  it('makes a stand-in that holds its settings, plays nothing, passes sound through and binds any knob asked of it', () => {
    const devices = registry()
    standInForUnknown(later().score, devices)
    const context = { createGain: () => ({ connect() {}, disconnect() {}, gain: { value: 1 } }) } as unknown as BaseAudioContext
    const harp = devices.describe('wind-harp').create(context, { params: { tone: 0.4 } }) as ReturnType<DeviceDescriptor['create']> & {
      notice?: string
      params: Record<string, unknown>
    }
    expect(isMissingNativeDevice(harp)).toBe(true)
    expect(harp.notice).toBe('Not in this build. It plays nothing and its settings are kept.')
    expect(harp.getParam('tone')).toBe(0.4)
    expect(harp.params.anything).toMatchObject({ name: 'anything', min: 0, max: 1 })
    expect(Object.keys(harp.params)).toEqual([])
    const cloud = devices.describe('grain_cloud').create(context, { params: { size: 2 } }) as typeof harp
    expect(cloud.notice).toBe('Not in this build. Its sound passes through unchanged and its settings are kept.')
    expect(cloud.output).toBe(cloud.input)
  })
})

describe('what a piece holds that this build lacks', () => {
  function parts(): { found: UnknownPart[]; document: ScoreDocument; devices: DeviceRegistry } {
    const devices = registry()
    const document = later()
    standInForUnknown(document.score, devices)
    const repairs = repairOps(document.score, devices)
    document.apply({ type: 'batch', ops: repairs, label: 'Keep' }, { history: false })
    return { found: unknownParts(document.score, devices), document, devices }
  }

  it('lists each part where it is: what is not heard first, then what only waits', () => {
    const { found } = parts()
    expect(found).toEqual([
      { kind: 'instrument', owner: SYNTH_TRACK, device: 'keys-1', deviceId: 'wind-harp', name: 'Wind Harp' },
      { kind: 'effect', owner: 'brush-7', device: 'fx-1', deviceId: 'grain_cloud', name: 'Grain Cloud' },
      { kind: 'preset', owner: 'master', device: 'echo-1', deviceId: 'echo', name: 'Echo', preset: 'Wide' },
      { kind: 'settings', owner: 'master', device: 'echo-1', deviceId: 'echo', name: 'Echo', params: ['spread'] },
    ])
    expect(found.map(unknownPartName)).toEqual([
      'the instrument Wind Harp',
      'the effect Grain Cloud',
      'the preset Wide of Echo',
      'a setting of Echo',
    ])
    expect(found.map(unknownPartChannel)).toEqual([
      { channel: 'instrument' },
      { channel: 'sound', soundId: 7 },
      { channel: 'master' },
      { channel: 'master' },
    ])
  })

  it('names a device before the registry was told of it, and finds nothing in a piece this build has all of', () => {
    const devices = registry()
    expect(unknownParts(later().score, devices).map((part) => `${part.kind} ${part.name}`)).toEqual([
      'instrument Wind Harp',
      'effect Grain Cloud',
    ])
    devices.register(known('sine', 'Sine', { category: 'instrument' }))
    expect(unknownParts(createArrangementScore(), devices)).toEqual([])
  })

  it('names the channel of the live input, and none for a strip the device strip does not show', () => {
    const at = { kind: 'effect', device: 'x', deviceId: 'x', name: 'X' } as const
    expect(unknownPartChannel({ ...at, owner: INPUT_TRACK })).toEqual({ channel: 'input' })
    expect(unknownPartChannel({ ...at, owner: 'a-strip-of-another-kind' })).toBeNull()
  })

  it('says it in one line: one by name, two by name, and the rest counted', () => {
    const { found } = parts()
    expect(unknownLine([])).toBeNull()
    expect(unknownLine(found.slice(0, 1))).toBe('This build does not have the instrument Wind Harp: it is kept in the piece as it came.')
    expect(unknownLine(found.slice(0, 2))).toBe(
      'This build does not have the instrument Wind Harp and the effect Grain Cloud: they are kept in the piece as they came.',
    )
    // A kept setting is in the list and not in the line: a piece from before a knob left would carry it for good.
    expect(unknownLine(found)).toBe(
      'This build does not have the instrument Wind Harp, the effect Grain Cloud and 1 more: they are kept in the piece as they came.',
    )
    expect(unknownLine(found.filter((part) => part.kind === 'settings'))).toBeNull()
  })

  it('says it with the names first where room is short, and names every part in the info view', () => {
    const { found } = parts()
    const preset = { kind: 'preset', owner: 'master', device: 'hall-1', deviceId: 'hall', name: 'Hall Reverb', preset: 'Dusk' } as const
    expect(unknownShortLine([])).toBeNull()
    expect(unknownShortLine(found.slice(0, 1))).toBe('Wind Harp is not in this build')
    expect(unknownShortLine(found.slice(0, 2))).toBe('Wind Harp and Grain Cloud are not in this build')
    expect(unknownShortLine([...found.slice(0, 2), preset])).toBe('Wind Harp, Grain Cloud and 1 more are not in this build')
    expect(unknownShortLine([preset])).toBe('preset Dusk of Hall Reverb is not in this build')
    expect(unknownShortLine(found.filter((part) => part.kind === 'settings'))).toBeNull()
    expect(unknownInfo([])).toBe(UNKNOWN_INFO)
    expect(unknownInfo(found.slice(0, 1))).toBe(`This build does not have the instrument Wind Harp. ${UNKNOWN_INFO}`)
    expect(unknownInfo([...found.slice(0, 2), preset])).toBe(
      `This build does not have the instrument Wind Harp, the effect Grain Cloud and the preset Dusk of Hall Reverb. ${UNKNOWN_INFO}`,
    )
    expect(unknownInfo(Array.from({ length: 8 }, () => preset))).toContain('and 2 more. The piece holds')
  })

  it('names a kept setting for whatever asks', () => {
    expect(unknownPartName({ kind: 'settings', owner: 'master', device: 'echo-1', deviceId: 'echo', name: 'Echo', params: ['a', 'b'] })).toBe(
      '2 settings of Echo',
    )
  })
})
