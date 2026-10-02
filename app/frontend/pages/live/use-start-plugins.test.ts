// @vitest-environment jsdom
//
// The hosted reverbs a new piece can start in, as the page learns of them: a
// reverb on the short list is loaded once to find its Mix, when audio runs,
// and from then on is known as soon as the host's list is in.

import { cleanup, renderHook, waitFor } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import { DeviceRegistry, type Device, type DeviceDescriptor, type StorageLike } from '@kieranklaassen/live-mix'
import { missingNativeDescriptor, nativeDeviceId, type NativePluginInfo } from '@kieranklaassen/live-mix/native'

import type { LiveEngine } from '@/audio/live-engine'
import { START_PLUGINS_STORAGE_KEY } from '@/audio/start-plugins'

import { useStartPlugins } from './use-start-plugins'

afterEach(cleanup)

function plugin(name: string): NativePluginInfo {
  return {
    id: `VST3-${name}-1`,
    name,
    vendor: 'Valhalla DSP',
    format: 'VST3',
    category: 'Fx|Reverb',
    version: '4.0.5',
    file: `/Library/Audio/Plug-Ins/VST3/${name}.vst3`,
    isInstrument: false,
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

/** An engine whose host has `plugins`, each with the parameters named; counts the loads of each. */
function engineWith(plugins: Record<string, readonly string[]>) {
  const devices = new DeviceRegistry()
  const loads: string[] = []
  for (const [pluginId, names] of Object.entries(plugins)) {
    const id = nativeDeviceId(pluginId)
    const params = Object.fromEntries(names.map((name, index) => [`p${index}`, { name, min: 0, max: 1, default: 0.5 }]))
    const descriptor: DeviceDescriptor = {
      ...missingNativeDescriptor(id),
      create: () => {
        loads.push(pluginId)
        return { id, params, dispose: () => {} } as unknown as Device
      },
    }
    delete (descriptor as { unavailable?: boolean }).unavailable
    devices.register(descriptor)
  }
  const engine = { engine: { devices }, context: {} } as unknown as LiveEngine
  return { engine, loads }
}

const ROOM = plugin('ValhallaRoom')
const VINTAGE = plugin('ValhallaVintageVerb')
const OTHER = plugin('EchoBoy')

describe('useStartPlugins', () => {
  it('has none in a browser tab, and none before audio runs: nothing is loaded to find out', () => {
    const { storage, items } = memoryStorage()
    expect(renderHook(() => useStartPlugins(undefined, null, storage)).result.current).toEqual([])
    const { loads } = engineWith({ [ROOM.id]: ['Decay', 'Mix'] })
    expect(renderHook(() => useStartPlugins([ROOM, OTHER], null, storage)).result.current).toEqual([])
    expect(loads).toEqual([])
    expect(items.has(START_PLUGINS_STORAGE_KEY)).toBe(false)
  })

  it('loads each reverb on the short list once when audio runs, and keeps what it found', async () => {
    const { storage, items } = memoryStorage()
    const { engine, loads } = engineWith({
      [ROOM.id]: ['Decay', 'Mix'],
      [VINTAGE.id]: ['Mix', 'PreDelay'],
      [OTHER.id]: ['Mix'],
    })
    const list = [ROOM, VINTAGE, OTHER]
    const { result, rerender } = renderHook(() => useStartPlugins(list, engine, storage))
    await waitFor(() => expect(result.current).toHaveLength(2))
    expect(result.current).toEqual([
      { id: ROOM.id, name: 'ValhallaRoom', mixParam: 'p1' },
      { id: VINTAGE.id, name: 'ValhallaVintageVerb', mixParam: 'p0' },
    ])
    // Never the plug-in that is not on the list, and each of the others once.
    expect(loads).toEqual([ROOM.id, VINTAGE.id])
    expect(JSON.parse(items.get(START_PLUGINS_STORAGE_KEY) ?? '')).toEqual({ [ROOM.id]: 'p1', [VINTAGE.id]: 'p0' })
    rerender()
    expect(loads).toEqual([ROOM.id, VINTAGE.id])
  })

  it('knows a reverb from an earlier visit as soon as the list is in, without loading it', () => {
    const { storage } = memoryStorage({ [START_PLUGINS_STORAGE_KEY]: JSON.stringify({ [ROOM.id]: 'p1' }) })
    const { engine, loads } = engineWith({ [ROOM.id]: ['Decay', 'Mix'] })
    const before = renderHook(() => useStartPlugins([ROOM], null, storage))
    expect(before.result.current).toEqual([{ id: ROOM.id, name: 'ValhallaRoom', mixParam: 'p1' }])
    const after = renderHook(() => useStartPlugins([ROOM], engine, storage))
    expect(after.result.current).toEqual([{ id: ROOM.id, name: 'ValhallaRoom', mixParam: 'p1' }])
    expect(loads).toEqual([])
    // Known, but not in the host's list on this machine: not one to start in here.
    expect(renderHook(() => useStartPlugins([OTHER], engine, storage)).result.current).toEqual([])
  })

  it('leaves out a reverb with no Mix for good, and asks again another time about one that did not load', async () => {
    const { storage, items } = memoryStorage()
    // ValhallaRoom has no parameter called Mix here; ValhallaVintageVerb is in the list but the host cannot load it.
    const { engine, loads } = engineWith({ [ROOM.id]: ['Decay', 'Depth'] })
    const list = [ROOM, VINTAGE]
    const { result, rerender } = renderHook(() => useStartPlugins(list, engine, storage))
    await waitFor(() => expect(items.has(START_PLUGINS_STORAGE_KEY)).toBe(true))
    expect(result.current).toEqual([])
    expect(JSON.parse(items.get(START_PLUGINS_STORAGE_KEY) ?? '')).toEqual({ [ROOM.id]: null })
    rerender()
    expect(loads).toEqual([ROOM.id])
  })
})
