// @vitest-environment node

import { afterEach, describe, expect, it, vi } from 'vitest'

import { DeviceRegistry } from '@kieranklaassen/live-mix'
import {
  NativeHostClient,
  type NativeHostAddress,
  type NativePluginInfo,
} from '@kieranklaassen/live-mix/native'
import {
  FAKE_BROKEN_REASON,
  FAKE_HOST_ADDRESS,
  FAKE_REVERB,
  FAKE_SYNTH,
  FakePluginHost,
} from '@kieranklaassen/live-mix/testing'

import {
  PLUGIN_BUFFER_STORAGE_KEY,
  PLUGIN_SCAN_STOPPED_STORAGE_KEY,
  PluginHost,
  onDesktopClose,
  pluginFolders,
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
  vi.restoreAllMocks()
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

describe('pluginFolders', () => {
  it('is the folders the desktop shell was given, and null for the standard ones', () => {
    expect(pluginFolders()).toBeNull()
    const desktop: { pluginFolders?: unknown } = {}
    ;(globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop = desktop
    expect(pluginFolders()).toBeNull()
    desktop.pluginFolders = null
    expect(pluginFolders()).toBeNull()
    desktop.pluginFolders = []
    expect(pluginFolders()).toBeNull()
    desktop.pluginFolders = ['/Library/Audio/Plug-Ins/VST3', 7]
    expect(pluginFolders()).toEqual(['/Library/Audio/Plug-Ins/VST3'])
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
    expect(host.state.crashed).toEqual([])
    expect(host.state.names).toEqual({ '/plugins/Broken.vst3': 'Broken' })
    // with what the scan found wrong with it.
    expect(host.state.reasons).toEqual({ '/plugins/Broken.vst3': FAKE_BROKEN_REASON })
    expect(host.state.scanning).toBeNull()
  })

  it('says which plug-ins were left out from the start, by the names the host gave them', async () => {
    // The host keeps them between launches: no scan is needed to know.
    const fake = new FakePluginHost({
      crashed: ['/plugins/Stuck.vst3'],
      failed: ['/plugins/Empty.vst3'],
    })
    const { host } = rig(fake)
    await host.open()
    expect(fake.calls('scan')).toHaveLength(0)
    expect(host.state.crashed).toEqual(['/plugins/Stuck.vst3'])
    expect(host.state.failed).toEqual(['/plugins/Empty.vst3'])
    expect(host.state.names).toEqual({
      '/plugins/Stuck.vst3': 'Stuck',
      '/plugins/Empty.vst3': 'Empty',
    })
    // So is what was wrong with a file, for the ones that were merely not loaded.
    expect(host.state.reasons).toEqual({ '/plugins/Empty.vst3': FAKE_BROKEN_REASON })
    await host.scan()
    expect(host.state.crashed).toEqual(['/plugins/Stuck.vst3'])
    expect(host.state.failed).toEqual(['/plugins/Empty.vst3', '/plugins/Broken.vst3'])

    // One a host names both ways is listed once, as left out.
    const both = rig(
      new FakePluginHost({ crashed: ['/plugins/Stuck.vst3'], failed: ['/plugins/Stuck.vst3'] }),
    )
    await both.host.open()
    expect(both.host.state.crashed).toEqual(['/plugins/Stuck.vst3'])
    expect(both.host.state.failed).toEqual([])
  })

  it('gives a plug-in that was left out another go, and only that one', async () => {
    const fake = new FakePluginHost({ crashed: ['/plugins/Stuck.vst3', '/plugins/Other.vst3'] })
    const { host, seen } = rig(fake)
    await host.open()
    await host.retry([])
    expect(fake.calls('scan')).toHaveLength(0)

    await host.retry(['/plugins/Stuck.vst3'])
    expect(fake.calls('scan').map((call) => call.params)).toEqual([
      { rescan: false, retry: ['/plugins/Stuck.vst3'] },
    ])
    expect(seen).toEqual(['connecting', 'ready', 'scanning', 'ready'])
    expect(host.state.crashed).toEqual(['/plugins/Other.vst3'])

    // Not while a scan runs: the scan that is running is not asked twice.
    const scan = host.scan()
    await host.retry(['/plugins/Other.vst3'])
    await scan
    expect(fake.calls('scan')).toHaveLength(2)
    expect(host.state.crashed).toEqual(['/plugins/Other.vst3'])
  })

  it('carries on a scan that was cut short, although the host has a list', async () => {
    const fake = new FakePluginHost({ scanUnfinished: true })
    const { host, seen } = rig(fake)
    await host.open()
    // What it found until then is there at once.
    expect(host.state.plugins).toHaveLength(2)
    expect(seen).toEqual(['connecting', 'ready', 'scanning'])
    await host.whenIdle()
    expect(fake.calls('scan').map((call) => call.params)).toEqual([{ rescan: false }])
  })

  it('stops a scan that is running, keeps what it found, and does not start one by itself again', async () => {
    const fake = new FakePluginHost({ scanUnfinished: true, holdScans: true })
    const { host, storage, seen } = rig(fake)
    await host.open()
    expect(host.state.status).toBe('scanning')
    expect(host.state.stopped).toBe(false)

    await host.stop()
    expect(fake.calls('stopScan')).toHaveLength(1)
    expect(seen).toEqual(['connecting', 'ready', 'scanning', 'ready'])
    expect(host.state.plugins).toHaveLength(2)
    expect(host.state.stopped).toBe(true)
    expect(storage.values.get(PLUGIN_SCAN_STOPPED_STORAGE_KEY)).toBe('1')
    // Nothing to stop now.
    await host.stop()
    expect(fake.calls('stopScan')).toHaveLength(1)

    // At the next launch the host still says its list is not all there is,
    // and nothing scans until it is asked for.
    const later = rig(new FakePluginHost({ scanUnfinished: true, holdScans: true }), storage)
    await later.host.open()
    expect(later.host.state.status).toBe('ready')
    expect(later.host.state.stopped).toBe(true)
    expect(later.fake.calls('scan')).toHaveLength(0)

    // Scan carries on, and takes the mark away as it starts: quit in the
    // middle of this one, the app carries it on at the launch after.
    const scan = later.host.scan()
    await vi.waitFor(() => expect(later.fake.calls('scan')).toHaveLength(1))
    expect(later.host.state.stopped).toBe(false)
    expect(storage.values.get(PLUGIN_SCAN_STOPPED_STORAGE_KEY)).toBe('0')
    const quit = rig(new FakePluginHost({ scanUnfinished: true, holdScans: true }), storage)
    await quit.host.open()
    expect(quit.host.state.status).toBe('scanning')
    expect(quit.fake.calls('scan')).toHaveLength(1)

    expect(later.fake.finishScan()).toBe(true)
    await scan
    expect(later.host.state.stopped).toBe(false)
    expect(storage.values.get(PLUGIN_SCAN_STOPPED_STORAGE_KEY)).toBe('0')
  })

  it('looks only in the folders it was given', async () => {
    const fake = new FakePluginHost()
    const host = new PluginHost({
      address: FAKE_HOST_ADDRESS,
      folders: ['/Library/Audio/Plug-Ins/VST3'],
      connect: (address: NativeHostAddress) =>
        NativeHostClient.connect(address, { createSocket: fake.createSocket }),
    })
    await host.open()
    await host.scan(true)
    expect(fake.calls('scan').map((call) => call.params)).toEqual([
      { rescan: true, paths: ['/Library/Audio/Plug-Ins/VST3'], defaultPaths: false },
    ])

    // Without the option it is what the desktop shell was given.
    ;(globalThis as { ambientLiveDesktop?: unknown }).ambientLiveDesktop = {
      pluginFolders: ['/tmp/plug-ins'],
    }
    const other = rig()
    await other.host.open()
    await other.host.scan()
    expect(other.fake.calls('scan').map((call) => call.params)).toEqual([
      { rescan: false, paths: ['/tmp/plug-ins'], defaultPaths: false },
    ])
  })

  it('lists what a scan has found while the scan still runs', async () => {
    let now = 1_000_000
    vi.spyOn(Date, 'now').mockImplementation(() => now)
    const found: NativePluginInfo[] = []
    const fake = new FakePluginHost({ plugins: found })
    // The scan's answer is held back until the test lets it go.
    let answer: (() => void) | null = null
    const host = new PluginHost({
      address: FAKE_HOST_ADDRESS,
      connect: (address: NativeHostAddress) =>
        NativeHostClient.connect(address, {
          createSocket: (url: string) => {
            const socket = fake.createSocket(url)
            const deliver = socket.deliver.bind(socket)
            socket.deliver = (message: unknown) => {
              const scan = fake.calls('scan')[0]
              const id = (message as { id?: number }).id
              if (scan && id !== undefined && id === scan.id) answer = () => deliver(message)
              else deliver(message)
            }
            return socket
          },
        }),
    })
    const registry = new DeviceRegistry()
    host.register(registry)
    await host.open()
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(host.state.status).toBe('scanning')
    expect(host.state.scanning).toBe('Fake Verb')
    expect(answer).not.toBeNull()

    // The host has found one; the next file it names is soon after, so the list is not read yet.
    found.push(FAKE_REVERB)
    now += 1000
    fake.emit('scanProgress', { format: 'VST3', file: '/plugins/Other.vst3', progress: 0.5 })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(host.state.scanning).toBe('/plugins/Other.vst3')
    expect(fake.calls('plugins')).toHaveLength(1)
    expect(host.state.plugins).toEqual([])

    // A few seconds on it is, and the plug-in can be used though the scan goes on.
    now += 2500
    fake.emit('scanProgress', { format: 'VST3', file: '/plugins/Third.vst3', progress: 0.75 })
    await new Promise((resolve) => setTimeout(resolve, 0))
    expect(fake.calls('plugins')).toHaveLength(2)
    expect(host.state.status).toBe('scanning')
    expect(host.state.plugins.map((plugin) => plugin.name)).toEqual(['Fake Verb'])
    expect(registry.has(REVERB_ID)).toBe(true)

    found.push(FAKE_SYNTH)
    ;(answer as (() => void) | null)?.()
    await host.whenIdle()
    expect(host.state.status).toBe('ready')
    expect(host.state.plugins.map((plugin) => plugin.name)).toEqual(['Fake Synth', 'Fake Verb'])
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

  it('says the host stopped when it goes away while its list is being read', async () => {
    const fake = new FakePluginHost()
    const host = new PluginHost({
      address: FAKE_HOST_ADDRESS,
      connect: async (address: NativeHostAddress) => {
        const client = await NativeHostClient.connect(address, { createSocket: fake.createSocket })
        const known = client.known.bind(client)
        // The host is asked for its list, and is gone before it answers.
        client.known = () => {
          const answer = known()
          fake.socket.close()
          return answer
        }
        return client
      },
    })
    await host.open()
    expect(host.state.status).toBe('lost')
    expect(host.state.error).toMatch(/Restart the app/)
    await host.scan()
    expect(fake.calls('scan')).toHaveLength(0)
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
