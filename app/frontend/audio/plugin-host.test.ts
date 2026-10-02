// @vitest-environment node

import { afterEach, describe, expect, it } from 'vitest'

import { DeviceRegistry } from '@kieranklaassen/live-mix'
import { NativeHostClient, type NativeHostAddress } from '@kieranklaassen/live-mix/native'
import {
  FAKE_HOST_ADDRESS,
  FAKE_REVERB,
  FAKE_SYNTH,
  FakePluginHost,
} from '@kieranklaassen/live-mix/testing'

import {
  PLUGIN_BUFFER_STORAGE_KEY,
  PluginHost,
  onDesktopClose,
  pluginHostAvailable,
  pluginHostProblem,
  readPluginBuffer,
  storePluginBuffer,
  type PluginHostStatus,
} from './plugin-host'

const REVERB_ID = `native:${FAKE_REVERB.id}`
const SYNTH_ID = `native:${FAKE_SYNTH.id}`

function memoryStorage(initial: Record<string, string> = {}) {
  const values = new Map(Object.entries(initial))
  return {
    values,
    getItem: (key: string) => values.get(key) ?? null,
    setItem: (key: string, value: string) => void values.set(key, value),
  }
}

/** A `PluginHost` talking to the library's fake host through the real client. */
function rig(fake = new FakePluginHost(), storage = memoryStorage()) {
  const host = new PluginHost({
    address: FAKE_HOST_ADDRESS,
    storage,
    connect: (address: NativeHostAddress) =>
      NativeHostClient.connect(address, { createSocket: fake.createSocket }),
  })
  const seen: PluginHostStatus[] = []
  host.onChange(() => {
    if (seen.at(-1) !== host.state.status) seen.push(host.state.status)
  })
  return { host, fake, storage, seen }
}

afterEach(() => {
  delete (globalThis as { liveMixHost?: unknown }).liveMixHost
  delete (globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop
})

describe('the plug-in buffer choice', () => {
  it('is auto until one of the sizes on offer is stored', () => {
    expect(readPluginBuffer(null)).toBe('auto')
    expect(readPluginBuffer(memoryStorage())).toBe('auto')
    expect(readPluginBuffer(memoryStorage({ [PLUGIN_BUFFER_STORAGE_KEY]: '1024' }))).toBe(1024)
    expect(readPluginBuffer(memoryStorage({ [PLUGIN_BUFFER_STORAGE_KEY]: '300' }))).toBe('auto')
    expect(readPluginBuffer(memoryStorage({ [PLUGIN_BUFFER_STORAGE_KEY]: 'auto' }))).toBe('auto')
  })

  it('survives storage that throws', () => {
    const broken = {
      getItem: (): string | null => {
        throw new Error('blocked')
      },
      setItem: (): void => {
        throw new Error('full')
      },
    }
    expect(readPluginBuffer(broken)).toBe('auto')
    expect(() => storePluginBuffer(broken, 512)).not.toThrow()
  })
})

describe('pluginHostAvailable', () => {
  it('is false in a browser tab and true where the desktop shell left an address', () => {
    expect(pluginHostAvailable()).toBe(false)
    ;(globalThis as { liveMixHost?: unknown }).liveMixHost = { url: 'ws://127.0.0.1:1', token: 't' }
    expect(pluginHostAvailable()).toBe(true)
    expect(new PluginHost().available).toBe(true)
  })
})

describe('pluginHostProblem', () => {
  it('is what the desktop shell says went wrong, and null anywhere else', async () => {
    expect(pluginHostProblem()).toBeNull()
    const desktop = { platform: 'darwin', pluginHostError: null as string | null }
    ;(globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop = desktop
    expect(pluginHostProblem()).toBeNull()
    desktop.pluginHostError = 'The plug-in host has not been built.'
    expect(pluginHostProblem()).toBe('The plug-in host has not been built.')

    // A host made with it says so and stays that way.
    const host = new PluginHost({ address: null, problem: pluginHostProblem() })
    expect(host.state).toMatchObject({
      status: 'failed',
      error: 'The plug-in host has not been built.',
    })
    await host.open()
    await host.scan()
    expect(host.state.status).toBe('failed')
  })
})

describe('onDesktopClose', () => {
  it('hands the listener to the desktop shell, which waits for it before the window closes', async () => {
    const listeners = new Set<() => Promise<void> | void>()
    ;(globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop = {
      onBeforeClose: (listener: () => Promise<void> | void) => {
        listeners.add(listener)
        return () => listeners.delete(listener)
      },
    }
    const done: string[] = []
    const stop = onDesktopClose(async () => {
      await Promise.resolve()
      done.push('saved')
    })
    await Promise.all([...listeners].map((listener) => listener()))
    expect(done).toEqual(['saved'])
    stop()
    expect(listeners.size).toBe(0)
  })

  it('is nothing in a browser tab, or in a shell from before it could wait', () => {
    expect(() => onDesktopClose(() => {})()).not.toThrow()
    ;(globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop = { pluginHostError: null }
    expect(() => onDesktopClose(() => {})()).not.toThrow()
  })
})

describe('PluginHost', () => {
  it('does nothing without a host', async () => {
    const host = new PluginHost({ address: null })
    expect(host.available).toBe(false)
    await host.open()
    await host.scan()
    expect(host.state.status).toBe('absent')
    const registry = new DeviceRegistry()
    host.register(registry)
    expect(registry.list()).toEqual([])
  })

  it('connects, reads the plug-ins the host knows and sorts them by name', async () => {
    const { host, fake, seen } = rig()
    await host.open()
    expect(seen).toEqual(['connecting', 'ready'])
    expect(host.state.info?.formats).toEqual(['VST3', 'AudioUnit'])
    expect(host.state.plugins.map((plugin) => plugin.name)).toEqual(['Fake Synth', 'Fake Verb'])
    // The host had a list already: no scan on the way in.
    expect(fake.calls('scan')).toHaveLength(0)
    // Asking again is the same connection.
    await host.open()
    expect(fake.sockets).toHaveLength(1)
  })

  it('scans the standard folders the first time, when the host knows nothing yet', async () => {
    const fake = new FakePluginHost({ plugins: [] })
    const { host, seen } = rig(fake)
    const registry = new DeviceRegistry()
    host.register(registry)
    // Opening does not wait for the scan: starting audio must not either.
    await host.open()
    expect(seen).toEqual(['connecting', 'ready', 'scanning'])
    expect(host.state.plugins).toEqual([])

    // A second ask while it runs joins it.
    void host.scan()
    await host.whenIdle()
    expect(fake.calls('scan').map((call) => call.params)).toEqual([{ rescan: false }])
    expect(seen).toEqual(['connecting', 'ready', 'scanning', 'ready'])
    expect(host.state.failed).toEqual(['/plugins/Broken.vst3'])
    expect(host.state.scanning).toBeNull()
  })

  it('puts the plug-ins in a registry: effects under Plug-ins, instruments among the instruments', async () => {
    const { host } = rig()
    await host.open()
    const registry = new DeviceRegistry()
    host.register(registry)
    expect(registry.describe(REVERB_ID)).toMatchObject({
      name: 'Fake Verb',
      kind: 'native',
      category: 'plugin',
      dynamicParams: true,
    })
    expect(registry.describe(SYNTH_ID).category).toBe('instrument')
  })

  it('fills a registry handed over before the list is in, and again after a rescan', async () => {
    const { host, fake } = rig()
    const registry = new DeviceRegistry()
    host.register(registry)
    expect(registry.list()).toEqual([])
    await host.open()
    expect(registry.list().map((descriptor) => descriptor.id).sort()).toEqual(
      [REVERB_ID, SYNTH_ID].sort(),
    )

    await host.scan(true)
    expect(fake.calls('scan').at(-1)?.params).toEqual({ rescan: true })
    expect(host.state.status).toBe('ready')
    expect(registry.has(REVERB_ID)).toBe(true)

    // A registry that was let go is left alone from then on.
    const other = new DeviceRegistry()
    host.register(other)
    host.forget(other)
    other.unregister(REVERB_ID)
    await host.scan()
    expect(other.has(REVERB_ID)).toBe(false)
  })

  it('keeps the buffer choice and gives it to the plug-ins added from then on', async () => {
    const { host, storage } = rig()
    await host.open()
    const registry = new DeviceRegistry()
    host.register(registry)
    const before = registry.describe(REVERB_ID)
    let changes = 0
    host.onChange(() => (changes += 1))

    host.setBuffer(1024)
    expect(host.state.buffer).toBe(1024)
    expect(storage.values.get(PLUGIN_BUFFER_STORAGE_KEY)).toBe('1024')
    expect(changes).toBe(1)
    // The descriptor was made again, with the new default.
    expect(registry.describe(REVERB_ID)).not.toBe(before)

    host.setBuffer(1024)
    expect(changes).toBe(1)

    // The next page load starts from the stored choice.
    expect(rig(new FakePluginHost(), storage).host.state.buffer).toBe(1024)
  })

  it('says so when the host cannot be reached', async () => {
    const host = new PluginHost({
      address: FAKE_HOST_ADDRESS,
      connect: () => Promise.reject(new Error('connection refused')),
    })
    await host.open()
    expect(host.state.status).toBe('failed')
    expect(host.state.error).toBe('The plug-in host did not answer: connection refused')
  })

  it('says so when the host goes away, and does not scan after that', async () => {
    const { host, fake } = rig()
    await host.open()
    fake.socket.close()
    expect(host.state.status).toBe('lost')
    expect(host.state.error).toMatch(/Restart the app/)
    await host.scan()
    expect(fake.calls('scan')).toHaveLength(0)
    // What was found stays listed: an arrangement that uses it still names it.
    expect(host.state.plugins).toHaveLength(2)
  })

  it('is quiet once closed', async () => {
    const { host, fake } = rig()
    await host.open()
    let changes = 0
    host.onChange(() => (changes += 1))
    host.close()
    expect(fake.socket.closed).toBe(true)
    expect(changes).toBe(0)
    expect(host.state.status).toBe('ready')
  })
})
