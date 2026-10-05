// @vitest-environment jsdom
//
// The way out: the output device the app plays to and the buffer it asks that
// device for, as Settings, Audio changes them and the context opens on them.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook, waitFor } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import { OUTPUT_SETTINGS_KEY } from '@/pages/live/audio-output-settings'
import { useAudioOutput, type OutputEnvironment } from '@/pages/live/use-audio-output'

afterEach(cleanup)

function storage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    items,
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

function device(kind: MediaDeviceKind, deviceId: string, label: string): MediaDeviceInfo {
  return { kind, deviceId, label, groupId: '', toJSON: () => ({}) }
}

const SPEAKERS = device('audiooutput', 'speakers', 'MacBook Pro Speakers (Built-in)')
const INTERFACE = device('audiooutput', 'interface', 'Scarlett 2i2 USB')
const SYSTEM = device('audiooutput', 'default', 'Default - MacBook Pro Speakers (Built-in)')

/** A browser with the devices given, whose list a test can change as a plug does. */
function browser(listed: MediaDeviceInfo[], overrides: Partial<OutputEnvironment> = {}) {
  let devices = listed
  let onChange: (() => void) | null = null
  const environment: OutputEnvironment = {
    listDevices: async () => devices,
    watchDevices: (listener) => {
      onChange = listener
      return () => {
        onChange = null
      }
    },
    askForNames: vi.fn(async () => {}),
    sampleRateOf: vi.fn(() => 48000),
    restart: vi.fn(),
    supported: true,
    ...overrides,
  }
  return {
    environment,
    /** Plugs devices in or out, as the browser's `devicechange` tells it. */
    plug: async (next: MediaDeviceInfo[]) => {
      devices = next
      await act(async () => onChange?.())
    },
  }
}

/** An engine as the hook sees it: a context with a rate, and a sink that can be moved. */
function engine({ sampleRate = 48000, sink = null as string | null, refuses = false } = {}) {
  const live = {
    context: { sampleRate },
    outputDeviceId: sink,
    setOutputDevice: vi.fn(async (deviceId: string | null) => {
      // As `setSinkId` rejects for a device it cannot open.
      if (refuses) throw new DOMException('Requested device not found', 'NotFoundError')
      live.outputDeviceId = deviceId
    }),
  }
  return live
}

function mount(options: {
  listed?: MediaDeviceInfo[]
  stored?: Record<string, unknown>
  live?: ReturnType<typeof engine> | null
  environment?: Partial<OutputEnvironment>
} = {}) {
  const store = storage(options.stored ? { [OUTPUT_SETTINGS_KEY]: JSON.stringify(options.stored) } : {})
  const world = browser(options.listed ?? [SYSTEM, SPEAKERS, INTERFACE], options.environment)
  const engineRef = { current: (options.live ?? null) as unknown as LiveEngine | null }
  const hook = renderHook(() => useAudioOutput({ engineRef, storage: store, environment: world.environment }))
  const kept = () => JSON.parse(store.items.get(OUTPUT_SETTINGS_KEY) ?? 'null') as Record<string, unknown> | null
  return { ...hook, ...world, engineRef, store, kept }
}

describe('what audio opens with', () => {
  it('is the system output and the smallest buffer on a first visit', async () => {
    const { result, environment } = mount()
    let opened
    await act(async () => {
      opened = await result.current.open()
    })
    expect(opened).toEqual({ buffer: 'min', sinkId: null, rateHz: null })
    expect(result.current).toMatchObject({ deviceId: null, activeId: null, buffer: 'min', runningBuffer: 'min' })
    // The smallest buffer needs no rate, so no device is opened to read one.
    expect(environment.sampleRateOf).not.toHaveBeenCalled()
  })

  it('is the device and the buffer kept from the last visit, while the device is there', async () => {
    const { result, environment } = mount({
      stored: { deviceId: 'interface', deviceLabel: 'Scarlett 2i2 USB', buffer: 512 },
    })
    let opened
    await act(async () => {
      opened = await result.current.open()
    })
    // A size in frames is asked for at the rate of the device it is asked of.
    expect(opened).toEqual({ buffer: 512, sinkId: 'interface', rateHz: 48000 })
    expect(environment.sampleRateOf).toHaveBeenCalledWith('interface')
    expect(result.current).toMatchObject({
      activeId: 'interface',
      activeLabel: 'Scarlett 2i2 USB',
      missing: false,
      runningBuffer: 512,
    })
  })

  it('is the system output while the kept device is unplugged, and the choice is not forgotten', async () => {
    const { result, kept } = mount({
      listed: [SYSTEM, SPEAKERS],
      stored: { deviceId: 'interface', deviceLabel: 'Scarlett 2i2 USB', buffer: 'min' },
    })
    let opened
    await act(async () => {
      opened = await result.current.open()
    })
    expect(opened).toEqual({ buffer: 'min', sinkId: null, rateHz: null })
    expect(result.current).toMatchObject({
      deviceId: 'interface',
      deviceLabel: 'Scarlett 2i2 USB',
      activeId: null,
      missing: true,
    })
    expect(kept()).toMatchObject({ deviceId: 'interface' })
  })

  it('never names a device to a browser that cannot choose one', async () => {
    const { result } = mount({ stored: { deviceId: 'interface', buffer: 256 }, environment: { supported: false } })
    let opened
    await act(async () => {
      opened = await result.current.open()
    })
    expect(opened).toEqual({ buffer: 256, sinkId: null, rateHz: 48000 })
    expect(result.current.supported).toBe(false)
    expect(result.current.namesHidden).toBe(false)
  })
})

describe('picking the output', () => {
  it('moves what is playing at once and keeps the choice with its name', async () => {
    const live = engine()
    const { result, kept } = mount({ live })
    await waitFor(() => expect(result.current.devices).toHaveLength(2))
    await act(async () => {
      expect(await result.current.setDevice('interface')).toBe(true)
    })
    expect(live.setOutputDevice).toHaveBeenCalledWith('interface')
    expect(result.current).toMatchObject({ deviceId: 'interface', activeId: 'interface', activeLabel: 'Scarlett 2i2 USB' })
    expect(kept()).toEqual({ deviceId: 'interface', deviceLabel: 'Scarlett 2i2 USB', buffer: 'min' })

    await act(async () => {
      await result.current.setDevice(null)
    })
    expect(live.setOutputDevice).toHaveBeenLastCalledWith(null)
    expect(result.current).toMatchObject({ deviceId: null, activeId: null })
    // The system output goes by the name the browser gives it.
    expect(result.current.activeLabel).toBe('MacBook Pro Speakers (Built-in)')
    expect(kept()).toEqual({ deviceId: null, deviceLabel: null, buffer: 'min' })
  })

  it('only keeps the choice while there is no audio yet', async () => {
    const { result, kept } = mount()
    await waitFor(() => expect(result.current.devices).toHaveLength(2))
    await act(async () => {
      expect(await result.current.setDevice('interface')).toBe(true)
    })
    expect(kept()).toMatchObject({ deviceId: 'interface' })
    // Audio then opens there.
    let opened
    await act(async () => {
      opened = await result.current.open()
    })
    expect(opened).toEqual({ buffer: 'min', sinkId: 'interface', rateHz: null })
  })

  it('says why when the browser will not move the sound, and leaves it where it was', async () => {
    const live = engine({ refuses: true })
    const { result } = mount({ live })
    await waitFor(() => expect(result.current.devices).toHaveLength(2))
    await act(async () => {
      expect(await result.current.setDevice('interface')).toBe(false)
    })
    expect(result.current.activeId).toBeNull()
    // In the app's words, not the browser's.
    expect(result.current.error).toBe('That output could not be opened. The sound stays where it was.')
  })

  it('says so no longer once the choice is back on the output the sound never left', async () => {
    const live = engine({ refuses: true })
    const { result } = mount({ live })
    await waitFor(() => expect(result.current.devices).toHaveLength(2))
    await act(async () => {
      await result.current.setDevice('interface')
    })
    expect(result.current.error).not.toBeNull()
    // Back to the system output, where the sound still is: nothing is asked of the browser, and nothing is wrong.
    await act(async () => {
      expect(await result.current.setDevice(null)).toBe(true)
    })
    expect(result.current).toMatchObject({ deviceId: null, activeId: null })
    expect(result.current.error).toBeNull()
  })

  it('says when the device runs at another rate than the app was started at', async () => {
    // Started on a headset in call mode, 16 kHz; the speakers run at 48.
    const live = engine({ sampleRate: 16000 })
    const { result } = mount({ live })
    await waitFor(() => expect(result.current.devices).toHaveLength(2))
    await act(async () => {
      await result.current.setDevice('speakers')
    })
    expect(result.current.resampledFromHz).toBe(48000)
    // Audio started again opens on the device itself: nothing is converted any more.
    await act(async () => {
      await result.current.open()
    })
    expect(result.current.resampledFromHz).toBeNull()
  })
})

describe('a device that comes and goes', () => {
  it('hands the sound to the system output when it is unplugged, and takes it back', async () => {
    const live = engine({ sink: 'interface' })
    const { result, plug, kept } = mount({
      live,
      stored: { deviceId: 'interface', deviceLabel: 'Scarlett 2i2 USB', buffer: 'min' },
    })
    await act(async () => {
      await result.current.open()
    })
    expect(result.current.activeId).toBe('interface')

    await plug([SYSTEM, SPEAKERS])
    await waitFor(() => expect(result.current.activeId).toBeNull())
    expect(live.setOutputDevice).toHaveBeenLastCalledWith(null)
    expect(result.current).toMatchObject({ missing: true, deviceLabel: 'Scarlett 2i2 USB' })
    expect(kept()).toMatchObject({ deviceId: 'interface' })

    await plug([SYSTEM, SPEAKERS, INTERFACE])
    await waitFor(() => expect(result.current.activeId).toBe('interface'))
    expect(live.setOutputDevice).toHaveBeenLastCalledWith('interface')
    expect(result.current.missing).toBe(false)
  })

  it('follows a context that could not reach the device it was opened on', async () => {
    // The browser left it on the system output: its sink reads as none.
    const live = engine({ sink: null })
    const { result } = mount({
      live,
      stored: { deviceId: 'interface', deviceLabel: 'Scarlett 2i2 USB', buffer: 'min' },
    })
    await act(async () => {
      await result.current.open()
    })
    expect(result.current.activeId).toBe('interface')
    await act(async () => {
      await result.current.refresh()
    })
    // It is asked again, now that the device is listed.
    expect(live.setOutputDevice).toHaveBeenCalledWith('interface')
    expect(result.current.activeId).toBe('interface')
  })

  it('goes by the last ask for the list, whichever answer the browser gives last', async () => {
    const live = engine({ sink: 'interface' })
    // Each ask for the list is answered when the test says so.
    const answers: ((devices: MediaDeviceInfo[]) => void)[] = []
    const { result } = mount({
      live,
      stored: { deviceId: 'interface', deviceLabel: 'Scarlett 2i2 USB', buffer: 'min' },
      environment: { listDevices: () => new Promise<MediaDeviceInfo[]>((resolve) => answers.push(resolve)) },
    })
    await act(async () => answers[0]([SYSTEM, SPEAKERS, INTERFACE]))
    expect(result.current.activeId).toBe('interface')

    // Two asks under way at once: one from before the interface was pulled out, one from after.
    act(() => {
      void result.current.refresh()
      void result.current.refresh()
    })
    expect(answers).toHaveLength(3)
    await act(async () => answers[2]([SYSTEM, SPEAKERS]))
    await waitFor(() => expect(result.current.activeId).toBeNull())
    // The older answer comes last, and still names the interface.
    await act(async () => answers[1]([SYSTEM, SPEAKERS, INTERFACE]))
    await act(async () => {})
    expect(result.current.devices.map((each) => each.id)).not.toContain('interface')
    expect(result.current).toMatchObject({ activeId: null, missing: true })
    expect(live.setOutputDevice).toHaveBeenLastCalledWith(null)
  })

  it('lists the last ask’s answer when audio starts while a newer ask is under way too', async () => {
    const answers: ((devices: MediaDeviceInfo[]) => void)[] = []
    const { result } = mount({
      stored: { deviceId: 'interface', deviceLabel: 'Scarlett 2i2 USB', buffer: 'min' },
      environment: { listDevices: () => new Promise<MediaDeviceInfo[]>((resolve) => answers.push(resolve)) },
    })
    await act(async () => answers[0]([SYSTEM, SPEAKERS, INTERFACE]))
    let opened: unknown
    act(() => {
      void result.current.open().then((options) => (opened = options))
      void result.current.refresh()
    })
    expect(answers).toHaveLength(3)
    // The newer ask is answered first (the interface is gone), then the one audio started on.
    await act(async () => answers[2]([SYSTEM, SPEAKERS]))
    await act(async () => answers[1]([SYSTEM, SPEAKERS, INTERFACE]))
    expect(result.current.devices.map((each) => each.id)).toEqual(['speakers'])
    // Audio still starts on what its own ask was answered with, as it always did.
    expect(opened).toEqual({ buffer: 'min', sinkId: 'interface', rateHz: null })
  })
})

describe('picking the buffer', () => {
  it('keeps it and starts the app again, since a buffer is fixed when audio starts', async () => {
    const { result, environment, kept } = mount()
    await act(async () => {
      await result.current.open()
    })
    act(() => result.current.setBuffer(512))
    expect(kept()).toMatchObject({ buffer: 512 })
    expect(environment.restart).toHaveBeenCalledTimes(1)
  })

  it('does nothing for the buffer that is running', async () => {
    const { result, environment } = mount({ stored: { deviceId: null, buffer: 256 } })
    await act(async () => {
      await result.current.open()
    })
    act(() => result.current.setBuffer(256))
    expect(environment.restart).not.toHaveBeenCalled()
  })

  it('waits for the next start when an agent keeps one, and shows which is running', async () => {
    const { result, environment } = mount()
    await act(async () => {
      await result.current.open()
    })
    act(() => result.current.storeBuffer(1024))
    expect(environment.restart).not.toHaveBeenCalled()
    expect(result.current).toMatchObject({ buffer: 1024, runningBuffer: 'min' })
    // Back to the one that runs: nothing waits any more, and nothing starts again.
    act(() => result.current.setBuffer('min'))
    expect(environment.restart).not.toHaveBeenCalled()
    expect(result.current).toMatchObject({ buffer: 'min', runningBuffer: 'min' })
  })
})

describe('device names', () => {
  it('are hidden until the microphone has been allowed, and asking shows them', async () => {
    const hidden = [device('audiooutput', '', '')]
    const world = mount({ listed: hidden })
    await waitFor(() => expect(world.result.current.namesHidden).toBe(true))
    expect(world.result.current.devices).toEqual([])

    // Allowed: the same call now lists them.
    ;(world.environment.askForNames as ReturnType<typeof vi.fn>).mockImplementation(async () => {
      await world.plug([SYSTEM, SPEAKERS, INTERFACE])
    })
    await act(async () => {
      await world.result.current.showNames()
    })
    expect(world.result.current.namesHidden).toBe(false)
    expect(world.result.current.devices.map((entry) => entry.label)).toEqual([
      'MacBook Pro Speakers (Built-in)',
      'Scarlett 2i2 USB',
    ])
  })

  it('say so in plain words when the page may not use the microphone', async () => {
    const { result } = mount({
      listed: [device('audiooutput', '', '')],
      environment: {
        askForNames: async () => {
          throw new DOMException('Permission denied', 'NotAllowedError')
        },
      },
    })
    await act(async () => {
      await result.current.showNames()
    })
    expect(result.current.error).toBe(
      'The microphone is not allowed on this page. Without it the browser gives no device names; the system output still plays.',
    )
    expect(result.current.namesHidden).toBe(true)
  })

  it('never show the browser\'s own text for a microphone that is not there', async () => {
    // What Chromium says inside a frame that blocks the microphone.
    const { result } = mount({
      listed: [device('audiooutput', '', '')],
      environment: {
        askForNames: async () => {
          throw new DOMException('Requested device not found', 'NotFoundError')
        },
      },
    })
    await act(async () => {
      await result.current.showNames()
    })
    expect(result.current.error).toBe(
      'No microphone was found. Without it the browser gives no device names; the system output still plays.',
    )
    expect(result.current.error).not.toContain('Requested device')
  })
})
