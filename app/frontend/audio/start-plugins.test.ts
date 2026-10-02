// The hosted reverbs a new piece can start in: which plug-ins are on the short
// list, what is kept about each, and the look that finds a plug-in's Mix.

import { describe, expect, it } from 'vitest'

import { DeviceRegistry, type Device, type DeviceDescriptor, type ParamSpec, type StorageLike } from '@kieranklaassen/live-mix'
import { missingNativeDescriptor, nativeDeviceId, type NativePluginInfo } from '@kieranklaassen/live-mix/native'

import {
  START_PLUGINS_STORAGE_KEY,
  findMixParam,
  isStartReverb,
  readKnownMixParams,
  startPluginsFrom,
  startReverbs,
  storeKnownMixParams,
} from './start-plugins'

function plugin(name: string, overrides: Partial<NativePluginInfo> = {}): NativePluginInfo {
  const format = overrides.format ?? 'VST3'
  return {
    id: `${format}-${name}-1`,
    name,
    vendor: 'Valhalla DSP',
    format,
    category: 'Fx|Reverb',
    version: '4.0.5',
    file: `/Library/Audio/Plug-Ins/${format}/${name}`,
    isInstrument: false,
    ...overrides,
  }
}

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  const storage: StorageLike = {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
  }
  return { storage, items }
}

describe('the short list', () => {
  it('has three reverbs on it, by the name the host reports', () => {
    for (const name of ['ValhallaVintageVerb', 'ValhallaRoom', 'ValhallaPlate', 'Valhalla Vintage Verb', ' valhallaroom ']) {
      expect(isStartReverb(plugin(name)), name).toBe(true)
    }
  })

  it('leaves every other plug-in alone, a reverb or not, whoever made it', () => {
    for (const name of [
      'ValhallaSupermassive',
      'ValhallaShimmer',
      'ValhallaDelay',
      'ValhallaRoomMono',
      'Raum',
      'GRM Reson',
      'EchoBoy',
      'Pro-R 2',
      '',
    ]) {
      expect(isStartReverb(plugin(name)), name).toBe(false)
    }
    // An instrument that happens to have the name is not an effect to put on the master.
    expect(isStartReverb(plugin('ValhallaRoom', { isInstrument: true }))).toBe(false)
  })

  it('counts a plug-in that is there in two formats once, as its VST3', () => {
    const list = [
      plugin('ValhallaRoom', { format: 'AudioUnit' }),
      plugin('ValhallaRoom'),
      plugin('ValhallaPlate', { format: 'AudioUnit' }),
      plugin('EchoBoy'),
    ]
    expect(startReverbs(list).map((entry) => [entry.name, entry.format])).toEqual([
      ['ValhallaRoom', 'VST3'],
      ['ValhallaPlate', 'AudioUnit'],
    ])
    expect(startReverbs([])).toEqual([])
  })
})

describe('what is known about each plug-in', () => {
  it('is kept in the browser’s storage and read back', () => {
    const { storage, items } = memoryStorage()
    expect(readKnownMixParams(storage)).toEqual({})
    storeKnownMixParams(storage, { 'VST3-ValhallaRoom-1': 'p12', 'VST3-ValhallaPlate-1': null })
    expect(JSON.parse(items.get(START_PLUGINS_STORAGE_KEY) ?? '')).toEqual({
      'VST3-ValhallaRoom-1': 'p12',
      'VST3-ValhallaPlate-1': null,
    })
    expect(readKnownMixParams(storage)).toEqual({ 'VST3-ValhallaRoom-1': 'p12', 'VST3-ValhallaPlate-1': null })
  })

  it('reads nothing from what is not a list of it, and survives storage that throws', () => {
    for (const stored of ['', 'nonsense', '[]', '"p1"', '7']) {
      expect(readKnownMixParams(memoryStorage({ [START_PLUGINS_STORAGE_KEY]: stored }).storage), stored).toEqual({})
    }
    expect(
      readKnownMixParams(memoryStorage({ [START_PLUGINS_STORAGE_KEY]: '{"a":"p1","b":7,"c":null}' }).storage),
    ).toEqual({ a: 'p1', c: null })
    expect(readKnownMixParams(null)).toEqual({})
    const broken: StorageLike = {
      getItem: () => {
        throw new Error('blocked')
      },
      setItem: () => {
        throw new Error('full')
      },
      removeItem: () => {},
    }
    expect(readKnownMixParams(broken)).toEqual({})
    expect(() => storeKnownMixParams(broken, { a: 'p1' })).not.toThrow()
  })

  it('makes a start possible only on a reverb that is here, on the list, and has a Mix that is known', () => {
    const room = plugin('ValhallaRoom')
    const plate = plugin('ValhallaPlate')
    const vintage = plugin('ValhallaVintageVerb')
    const other = plugin('EchoBoy')
    const known = { [room.id]: 'p12', [plate.id]: null, [other.id]: 'p3', 'VST3-Gone-1': 'p1' }
    expect(startPluginsFrom([room, plate, vintage, other], known)).toEqual([
      { id: room.id, name: 'ValhallaRoom', mixParam: 'p12' },
    ])
    expect(startPluginsFrom([room], {})).toEqual([])
    expect(startPluginsFrom([], known)).toEqual([])
  })
})

describe('the look for a plug-in’s Mix', () => {
  const context = { createGain: () => ({ disconnect() {} }) } as unknown as BaseAudioContext
  const spec = (name: string): ParamSpec => ({ name, min: 0, max: 1, default: 0.5 }) as ParamSpec

  /** A registry with one hosted plug-in whose parameters are `params`; says how often it was loaded and let go. */
  function hosted(pluginId: string, params: Record<string, ParamSpec>) {
    const registry = new DeviceRegistry()
    const seen = { loaded: 0, disposed: 0 }
    const id = nativeDeviceId(pluginId)
    const descriptor: DeviceDescriptor = {
      ...missingNativeDescriptor(id, 'ValhallaRoom'),
      create: () => {
        seen.loaded += 1
        return { id, params, dispose: () => void (seen.disposed += 1) } as unknown as Device
      },
    }
    delete (descriptor as { unavailable?: boolean }).unavailable
    registry.register(descriptor)
    return { registry, seen }
  }

  it('finds the parameter the plug-in calls Mix, whatever its key, and lets the plug-in go again', async () => {
    const { registry, seen } = hosted('VST3-ValhallaRoom-1', {
      p0: spec('Decay'),
      p7: spec('PreDelay'),
      p12: spec('Mix'),
      p13: spec('Mix Lock'),
    })
    expect(await findMixParam(registry, context, 'VST3-ValhallaRoom-1')).toBe('p12')
    expect(seen).toEqual({ loaded: 1, disposed: 1 })
  })

  it('knows the other names a plug-in gives it', async () => {
    for (const name of ['mix', 'MIX', ' Mix ', 'Dry/Wet', 'Dry Wet', 'Wet/Dry', 'DryWet']) {
      const { registry } = hosted('VST3-ValhallaRoom-1', { p0: spec('Decay'), p4: spec(name) })
      expect(await findMixParam(registry, context, 'VST3-ValhallaRoom-1'), name).toBe('p4')
    }
  })

  it('says null for a plug-in with nothing by that name: an answer, not asked again', async () => {
    const { registry, seen } = hosted('VST3-ValhallaRoom-1', { p0: spec('Decay'), p1: spec('Mix Lock'), p2: spec('Wet') })
    expect(await findMixParam(registry, context, 'VST3-ValhallaRoom-1')).toBeNull()
    expect(seen.disposed).toBe(1)
  })

  it('says nothing for a plug-in the host does not have, or has only a stand-in for', async () => {
    const empty = new DeviceRegistry()
    expect(await findMixParam(empty, context, 'VST3-ValhallaRoom-1')).toBeUndefined()
    const standIn = new DeviceRegistry()
    standIn.register(missingNativeDescriptor(nativeDeviceId('VST3-ValhallaRoom-1')))
    expect(await findMixParam(standIn, context, 'VST3-ValhallaRoom-1')).toBeUndefined()
  })

  it('lets the plug-in go when reading it fails', async () => {
    const registry = new DeviceRegistry()
    let disposed = 0
    const id = nativeDeviceId('VST3-ValhallaRoom-1')
    const descriptor: DeviceDescriptor = {
      ...missingNativeDescriptor(id),
      create: () =>
        ({
          id,
          get params(): never {
            throw new Error('The host went away.')
          },
          dispose: () => void (disposed += 1),
        }) as unknown as Device,
    }
    delete (descriptor as { unavailable?: boolean }).unavailable
    registry.register(descriptor)
    await expect(findMixParam(registry, context, 'VST3-ValhallaRoom-1')).rejects.toThrow('The host went away.')
    expect(disposed).toBe(1)
  })
})
