// @vitest-environment jsdom

// The live input's device, picked while the browser is still opening another:
// a device takes a moment to open (a wireless one, seconds), and the pickers
// in Settings and the agent's tools do not wait for it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { linkInputId } from '@/audio/link-receive'
import type { LiveEngine } from '@/audio/live-engine'
import { INPUT_SETTINGS_KEY } from '@/pages/live/live-input-settings'
import { useLiveInput } from '@/pages/live/use-live-input'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  Reflect.deleteProperty(navigator, 'mediaDevices')
  Reflect.deleteProperty(navigator, 'audioSession')
})

const RATE = 48000

function storage() {
  const items = new Map<string, string>()
  return {
    items,
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

/** The engine as far as the input hook uses it, saying which stream is on its input. */
function fakeEngine() {
  let stream: MediaStream | null = null
  return {
    get liveInputNode() {
      return null
    },
    get liveInputStream() {
      return stream
    },
    enableLiveInputNode: vi.fn(),
    enableLiveInput: vi.fn((next: MediaStream) => {
      stream = next
    }),
    disableLiveInput: vi.fn(() => {
      stream = null
    }),
    setRecordWet: vi.fn(),
    setLiveInputMode: vi.fn(),
    latency: () => ({ sampleRate: RATE, baseLatencySec: 128 / RATE, outputLatencySec: 0.01 }),
    masterLatencySec: () => 0,
  }
}

/** A browser whose devices open when the test says so, each with a stream that names it. */
function browserWithSlowDevices() {
  const asked: {
    deviceId: string
    open: () => Promise<void>
    refuse: (error: Error) => Promise<void>
    /** The device goes away while it is open: its track ends. */
    unplug: () => void
  }[] = []
  const stopped: string[] = []
  const getUserMedia = vi.fn((constraints: MediaStreamConstraints) => {
    const wanted = (constraints.audio as MediaTrackConstraints).deviceId as ConstrainDOMStringParameters | undefined
    const deviceId = String(wanted?.exact ?? 'first')
    const ended: (() => void)[] = []
    const track = {
      label: `Device ${deviceId}`,
      stop: () => void stopped.push(deviceId),
      addEventListener: vi.fn((type: string, listener: () => void) => {
        if (type === 'ended') ended.push(listener)
      }),
      getSettings: () => ({ deviceId, channelCount: 2 }),
    }
    const stream = { id: deviceId, getTracks: () => [track], getAudioTracks: () => [track] } as unknown as MediaStream
    return new Promise<MediaStream>((resolve, reject) => {
      asked.push({
        deviceId,
        open: () => act(async () => resolve(stream)),
        refuse: (error) => act(async () => reject(error)),
        unplug: () => act(() => ended.forEach((listener) => listener())),
      })
    })
  })
  Object.defineProperty(navigator, 'mediaDevices', {
    configurable: true,
    value: {
      getUserMedia,
      enumerateDevices: async () => [],
      addEventListener: vi.fn(),
      removeEventListener: vi.fn(),
    },
  })
  return { asked, stopped, getUserMedia }
}

function openHook() {
  const engine = fakeEngine()
  const kept = storage()
  const engineRef = { current: engine as unknown as LiveEngine }
  const hook = renderHook(() => useLiveInput({ engineRef, started: false, storage: kept }))
  return {
    engine,
    hook,
    input: () => hook.result.current,
    /** The device kept for the next visit. */
    remembered: () => (JSON.parse(kept.items.get(INPUT_SETTINGS_KEY) ?? '{}') as { deviceId?: string | null }).deviceId,
    /** The device whose sound is on the input now. */
    playing: () => (engine.liveInputStream as { id: string } | null)?.id ?? null,
  }
}

/** The input switched on and playing in from device `a`. */
async function openOnA() {
  const browser = browserWithSlowDevices()
  const opened = openHook()
  act(() => opened.input().setDevice('a'))
  let on: Promise<boolean> = Promise.resolve(false)
  act(() => {
    on = opened.input().enable()
  })
  await browser.asked[0]!.open()
  expect(await on).toBe(true)
  expect(opened.playing()).toBe('a')
  return { ...browser, ...opened }
}

/** A Link channel as the input's device: a browser tab has no way in from Link, and refuses it. */
const LINK = linkInputId({ peerName: 'Studio', name: 'Main' })

describe('the input device, picked while the browser is opening another', () => {
  it('is the one that plays in once the browser has answered', async () => {
    const { asked, input, playing, remembered } = await openOnA()
    // Arrowing down the list in Settings: b, then c before b has opened.
    act(() => input().setDevice('b'))
    act(() => input().setDevice('c'))
    expect(asked.map((ask) => ask.deviceId)).toEqual(['a', 'b'])
    await asked[1]!.open()
    // It is asked for once the browser is free, and takes b's place.
    expect(asked.map((ask) => ask.deviceId)).toEqual(['a', 'b', 'c'])
    await asked[2]!.open()
    expect(playing()).toBe('c')
    expect(input().capture).toMatchObject({ enabled: true, busy: false, deviceId: 'c' })
    expect(input().deviceId).toBe('c')
    expect(remembered()).toBe('c')
  })

  it('opens nothing twice when the pick comes back to the one being opened', async () => {
    const { asked, input, playing } = await openOnA()
    act(() => input().setDevice('b'))
    act(() => input().setDevice('c'))
    act(() => input().setDevice('b'))
    await asked[1]!.open()
    expect(asked.map((ask) => ask.deviceId)).toEqual(['a', 'b'])
    expect(playing()).toBe('b')
    expect(input().capture).toMatchObject({ enabled: true, busy: false, deviceId: 'b' })
  })

  it('is opened too when the one before it would not open', async () => {
    const { asked, input, playing } = await openOnA()
    act(() => input().setDevice('b'))
    act(() => input().setDevice('c'))
    await asked[1]!.refuse(Object.assign(new Error('in use'), { name: 'NotReadableError' }))
    expect(asked.map((ask) => ask.deviceId)).toEqual(['a', 'b', 'c'])
    await asked[2]!.open()
    expect(playing()).toBe('c')
    expect(input().capture).toMatchObject({ enabled: true, error: null, deviceId: 'c' })
  })

  it('stays the one remembered when the one before it turns out to be gone', async () => {
    const { asked, input, playing, remembered } = await openOnA()
    act(() => input().setDevice('b'))
    act(() => input().setDevice('c'))
    // b was unplugged: the browser's first device is opened in its place, and then c, which was picked since.
    await asked[1]!.refuse(Object.assign(new Error('gone'), { name: 'NotFoundError' }))
    expect(asked.map((ask) => ask.deviceId)).toEqual(['a', 'b', 'first'])
    await asked[2]!.open()
    await asked[3]!.open()
    expect(playing()).toBe('c')
    expect(input().deviceId).toBe('c')
    expect(remembered()).toBe('c')
  })

  it('is the one opened when it is picked while the input is first being switched on', async () => {
    const { asked } = browserWithSlowDevices()
    const { input, playing } = openHook()
    act(() => input().setDevice('a'))
    act(() => void input().enable())
    // The browser is asking whether the page may use the microphone; Settings is open beside it.
    act(() => input().setDevice('b'))
    await asked[0]!.open()
    expect(asked.map((ask) => ask.deviceId)).toEqual(['a', 'b'])
    await asked[1]!.open()
    expect(playing()).toBe('b')
    expect(input().capture).toMatchObject({ enabled: true, busy: false, deviceId: 'b' })
  })

  it('is let go of when a Link channel is picked in its place, though the channel is refused', async () => {
    const { asked, stopped } = browserWithSlowDevices()
    const { engine, input, playing } = openHook()
    act(() => input().setDevice('a'))
    act(() => void input().enable())
    act(() => input().setDevice(LINK))
    expect(input().capture).toMatchObject({ enabled: false, kind: 'link' })
    await asked[0]!.open()
    // The channel was the newest asking: the device given up for it does not come on behind it.
    expect(engine.enableLiveInput).not.toHaveBeenCalled()
    expect(playing()).toBeNull()
    expect(stopped).toEqual(['a'])
  })
})

describe('the input, switched off while the browser is opening it', () => {
  it('stays off, and the device is let go of', async () => {
    const { asked, stopped } = browserWithSlowDevices()
    const { engine, input, playing } = openHook()
    act(() => input().setDevice('a'))
    let on: Promise<boolean> = Promise.resolve(true)
    act(() => {
      on = input().enable()
    })
    act(() => input().disable())
    await asked[0]!.open()
    expect(await on).toBe(false)
    expect(playing()).toBeNull()
    expect(engine.enableLiveInput).not.toHaveBeenCalled()
    expect(stopped).toEqual(['a'])
    expect(input().capture).toMatchObject({ enabled: false, busy: false, error: null })
  })

  it('stays off when a Link channel is then asked for and refused', async () => {
    const { asked, stopped } = browserWithSlowDevices()
    const { engine, input, playing } = openHook()
    act(() => input().setDevice('a'))
    act(() => void input().enable())
    // Off again while the browser is still asking; then the channel is picked and the input switched on for it.
    act(() => input().disable())
    act(() => input().setDevice(LINK))
    let on: Promise<boolean> = Promise.resolve(true)
    act(() => {
      on = input().enable()
    })
    expect(await on).toBe(false)
    expect(input().capture).toMatchObject({ enabled: false, kind: 'link' })
    // The browser answers for the device that was switched off.
    await asked[0]!.open()
    expect(engine.enableLiveInput).not.toHaveBeenCalled()
    expect(playing()).toBeNull()
    expect(stopped).toEqual(['a'])
    expect(input().capture.enabled).toBe(false)
  })

  it('comes on after all when it is switched on again before the browser has answered', async () => {
    const { asked } = browserWithSlowDevices()
    const { input, playing } = openHook()
    act(() => input().setDevice('a'))
    act(() => void input().enable())
    act(() => input().disable())
    act(() => void input().enable())
    await asked[0]!.open()
    expect(asked.map((ask) => ask.deviceId)).toEqual(['a'])
    expect(playing()).toBe('a')
    expect(input().capture).toMatchObject({ enabled: true, busy: false, deviceId: 'a' })
  })
})

describe('Record, pressed while the browser is still opening the input', () => {
  /** The input switched on for device `a`, with the browser's question still open, and Record asking for it. */
  function recordWhileAsking() {
    const browser = browserWithSlowDevices()
    const opened = openHook()
    act(() => opened.input().setDevice('a'))
    act(() => void opened.input().enable())
    let answer: boolean | 'waiting' = 'waiting'
    act(() => {
      void opened.input().ensure().then((on) => {
        answer = on
      })
    })
    return { ...browser, ...opened, answer: () => answer }
  }

  it('waits for the answer, and has the input once the microphone is allowed', async () => {
    const { asked, answer, playing } = recordWhileAsking()
    await act(async () => {})
    // Nothing has been refused: the question is still open.
    expect(answer()).toBe('waiting')
    await asked[0]!.open()
    expect(answer()).toBe(true)
    // The one asking was enough.
    expect(asked.map((ask) => ask.deviceId)).toEqual(['a'])
    expect(playing()).toBe('a')
  })

  it('says why when the microphone is then refused', async () => {
    const { asked, answer, input } = recordWhileAsking()
    await asked[0]!.refuse(Object.assign(new Error('denied'), { name: 'NotAllowedError' }))
    expect(answer()).toBe(false)
    expect(input().refusal()).toBe('The microphone is not allowed on this page.')
  })

  it('has the device that was picked meanwhile, once that one is open', async () => {
    const { asked, answer, input, playing } = recordWhileAsking()
    act(() => input().setDevice('b'))
    await asked[0]!.open()
    expect(answer()).toBe('waiting')
    await asked[1]!.open()
    expect(answer()).toBe(true)
    expect(playing()).toBe('b')
  })
})

describe('a device the browser opened and the engine cannot take', () => {
  it('is let go of: no microphone stays open behind a panel that says the input is off', async () => {
    const { asked, stopped } = browserWithSlowDevices()
    const { engine, input, playing } = openHook()
    // What a browser says that cannot play a device running at another rate than its own.
    engine.enableLiveInput.mockImplementation(() => {
      throw new DOMException('Connecting nodes of another sample rate is not supported', 'NotSupportedError')
    })
    act(() => input().setDevice('a'))
    let on: Promise<boolean> = Promise.resolve(true)
    act(() => {
      on = input().enable()
    })
    await asked[0]!.open()
    expect(await on).toBe(false)
    expect(playing()).toBeNull()
    expect(input().capture).toMatchObject({
      enabled: false,
      busy: false,
      error: 'The microphone could not be opened (NotSupportedError).',
    })
    expect(stopped).toEqual(['a'])
  })
})

describe('measuring the round trip', () => {
  it('sends one run of chirps when it is asked for twice in the same moment', async () => {
    browserWithSlowDevices()
    const { engine, input } = openHook()
    let finish: (result: unknown) => void = () => {}
    const measureRoundTripLatency = vi.fn(() => new Promise((resolve) => (finish = resolve)))
    Object.assign(engine, { measureRoundTripLatency })
    // The Push's Measure and an agent's measure_latency, before the page has been drawn again.
    let second: Promise<void> = Promise.resolve()
    let answered = false
    act(() => {
      void input().measure()
      second = input().measure().then(() => void (answered = true))
    })
    expect(measureRoundTripLatency).toHaveBeenCalledTimes(1)
    expect(input().measuring).toBe(true)
    // The second ask waits for the run that is under way: what it reads then is that run's result.
    await act(async () => {})
    expect(answered).toBe(false)
    await act(async () => finish({ roundTripSec: null, passes: [], context: engine.latency() }))
    await second
    expect(answered).toBe(true)
    expect(input().measuring).toBe(false)
    // Done, it can be asked for again.
    act(() => void input().measure())
    expect(measureRoundTripLatency).toHaveBeenCalledTimes(2)
    await act(async () => finish({ roundTripSec: null, passes: [], context: engine.latency() }))
  })
})

describe('the list of inputs, asked for twice before the browser has answered', () => {
  it('is the later ask’s, though the earlier answer comes after it', async () => {
    const answers: ((listed: unknown[]) => void)[] = []
    Object.defineProperty(navigator, 'mediaDevices', {
      configurable: true,
      value: {
        enumerateDevices: () => new Promise((resolve) => answers.push(resolve)),
        addEventListener: vi.fn(),
        removeEventListener: vi.fn(),
      },
    })
    const { input } = openHook()
    const mic = (deviceId: string) => ({ kind: 'audioinput', deviceId, label: `Device ${deviceId}` })
    // Asked when the panel opened, with an interface plugged in; asked again when it was pulled out.
    act(() => void input().refreshDevices())
    expect(answers).toHaveLength(2)
    await act(async () => answers[1]!([mic('built-in')]))
    await act(async () => answers[0]!([mic('built-in'), mic('interface')]))
    expect(input().devices.map((device) => device.id)).toEqual(['built-in'])
  })
})

describe('the microphone on an iPhone, where the page plays under a session that has none', () => {
  // The engine here is a stand-in that stops nothing: what a test left open is closed, as the engine closes it.
  const made: { stop: () => void }[] = []
  afterEach(() => made.forEach((track) => track.stop()))

  /** Safari as the session decides it: a microphone only under a session that can record. `asked` is the session of each ask. */
  function iphone(refusal: DOMException | null = null) {
    const session = { type: 'playback' }
    const asked: string[] = []
    const stopped: string[] = []
    Object.defineProperty(navigator, 'audioSession', { value: session, configurable: true })
    made.length = 0
    Object.defineProperty(navigator, 'mediaDevices', {
      configurable: true,
      value: {
        getUserMedia: async () => {
          asked.push(session.type)
          if (session.type !== 'auto' && session.type !== 'play-and-record') {
            throw new DOMException('AudioSession category is not compatible with audio capture.', 'InvalidStateError')
          }
          if (refusal) throw refusal
          const track = {
            label: 'iPhone Microphone',
            readyState: 'live',
            stop: () => {
              track.readyState = 'ended'
              stopped.push('iphone')
            },
            addEventListener: vi.fn(),
            getSettings: () => ({ deviceId: 'iphone', channelCount: 1 }),
          }
          made.push(track)
          return { id: 'iphone', getTracks: () => [track], getAudioTracks: () => [track] } as unknown as MediaStream
        },
        enumerateDevices: async () => [],
        addEventListener: vi.fn(),
        removeEventListener: vi.fn(),
      },
    })
    return { session, asked, stopped }
  }

  it('opens: it is asked for under the recording session, which the page keeps while it plays in', async () => {
    const { session, asked } = iphone()
    const { input, playing } = openHook()
    let on = false
    await act(async () => {
      on = await input().enable()
    })
    expect(asked).toEqual(['play-and-record'])
    expect(on).toBe(true)
    expect(playing()).toBe('iphone')
    expect(input().capture).toMatchObject({ enabled: true, error: null, deviceLabel: 'iPhone Microphone' })
    expect(session.type).toBe('play-and-record')
  })

  it('is back under playback, with the browser\'s reason said, when the person does not allow it', async () => {
    const { session } = iphone(new DOMException('Permission denied', 'NotAllowedError'))
    const { input } = openHook()
    await act(async () => {
      await input().enable()
    })
    expect(input().capture).toMatchObject({ enabled: false, error: 'The microphone is not allowed on this page.' })
    expect(session.type).toBe('playback')
  })

  it('is back under playback when it opened after the input was switched off again', async () => {
    const { session, stopped } = iphone()
    const { input } = openHook()
    await act(async () => {
      const opening = input().enable()
      input().disable()
      await opening
    })
    expect(stopped).toEqual(['iphone'])
    expect(input().capture.enabled).toBe(false)
    expect(session.type).toBe('playback')
  })
})
