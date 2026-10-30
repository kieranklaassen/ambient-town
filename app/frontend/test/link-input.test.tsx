// @vitest-environment jsdom
//
// Audio in from Link: a channel another Link program sends, as the live
// input. The hook that listens to it, the Input panel and the Settings rows
// that offer it, and the top bar's note that says one has appeared.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, renderHook, screen } from '@testing-library/react'
import { findInfo } from '@kieranklaassen/live-mix/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { linkInputId, type LinkChannel, type LinkChannelName } from '@/audio/link-receive'
import type { LinkReceiveState } from '@/audio/link-sync'
import type { LiveEngine } from '@/audio/live-engine'
import AudioRows, { type AudioSettings } from '@/pages/live/audio-settings'
import LiveInputControls, { type LiveInputSource, type LiveInputState } from '@/pages/live/live-input-controls'
import { INPUT_SETTINGS_KEY, LINK_INPUT_REFUSALS, linkInputsHere } from '@/pages/live/live-input-settings'
import { LinkOfferNote, useLinkOffers } from '@/pages/live/link-offer-note'
import SettingsMenu, { linkReceiveLine, type LinkSettings } from '@/pages/live/settings-menu'
import { linkInputDevice, useLiveInput, type LinkInputSource } from '@/pages/live/use-live-input'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  Reflect.deleteProperty(navigator, 'mediaDevices')
})

const RATE = 48000
const MASTER_SEC = 77 / RATE

const MAIN: LinkChannel = { id: 'ch-1', name: 'Main', peerName: 'Studio' }
const AUDIO: LinkChannel = { id: 'ch-2', name: '1-Audio', peerName: 'Studio' }
const MAIN_ID = linkInputId(MAIN)

const info = (element: Element) => findInfo(element, document.body)?.entry.text ?? ''

function storage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    items,
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

/** A node as a receiver hands one over: the hook only passes it on. */
function node(): AudioNode {
  return {} as AudioNode
}

/** The engine as far as the input hook uses it, saying what was attached to its input. */
function fakeEngine() {
  let attached: AudioNode | null = null
  let stream: MediaStream | null = null
  const engine = {
    get liveInputNode() {
      return attached
    },
    get liveInputStream() {
      return stream
    },
    enableLiveInputNode: vi.fn((next: AudioNode) => {
      attached = next
      stream = null
    }),
    enableLiveInput: vi.fn((next: MediaStream) => {
      stream = next
      attached = null
    }),
    disableLiveInput: vi.fn(() => {
      attached = null
      stream = null
    }),
    setRecordWet: vi.fn(),
    setLiveInputMode: vi.fn(),
    measureRoundTripLatency: vi.fn(),
    latency: () => ({ sampleRate: RATE, baseLatencySec: 128 / RATE, outputLatencySec: 0.01 }),
    masterLatencySec: () => MASTER_SEC,
  }
  return engine
}

/** Link as far as the input hook uses it: who is listening to what, and a way to say how it stands. */
function fakeSync() {
  const listeners: { wanted: LinkChannelName; heard: (state: LinkReceiveState) => void; stopped: boolean }[] = []
  return {
    listeners,
    sync: {
      listen: vi.fn((wanted: LinkChannelName, heard: (state: LinkReceiveState) => void) => {
        const listener = { wanted, heard, stopped: false }
        listeners.push(listener)
        return () => {
          listener.stopped = true
        }
      }),
    },
    /** What Link says to whoever listens now. */
    says: (state: LinkReceiveState) => act(() => listeners.at(-1)?.heard(state)),
  }
}

/** A browser with one microphone, which says when it is asked for it. */
function browserWithMicrophone() {
  const track = {
    label: 'Built-in Microphone',
    stop: vi.fn(),
    addEventListener: vi.fn(),
    getSettings: () => ({ deviceId: 'mic', channelCount: 1 }),
  }
  const stream = { getTracks: () => [track], getAudioTracks: () => [track] } as unknown as MediaStream
  const getUserMedia = vi.fn(async () => stream)
  Object.defineProperty(navigator, 'mediaDevices', {
    configurable: true,
    value: {
      getUserMedia,
      enumerateDevices: async () => [
        { kind: 'audioinput', deviceId: 'mic', label: 'Built-in Microphone', groupId: '', toJSON: () => ({}) },
      ],
      addEventListener: vi.fn(),
      removeEventListener: vi.fn(),
    },
  })
  return { getUserMedia, stream }
}

function openHook({
  link: given,
  stored,
}: { link?: Partial<LinkInputSource> | null; stored?: Record<string, unknown> } = {}) {
  const engine = fakeEngine()
  const link = fakeSync()
  const kept = storage(stored ? { [INPUT_SETTINGS_KEY]: JSON.stringify(stored) } : {})
  const source = (overrides: Partial<LinkInputSource> = {}): LinkInputSource => ({
    sync: link.sync,
    channels: [MAIN],
    hosted: true,
    ...overrides,
  })
  const engineRef = { current: engine as unknown as LiveEngine }
  const hook = renderHook(
    (props: { link?: LinkInputSource }) =>
      useLiveInput({ engineRef, started: false, storage: kept, link: props.link }),
    { initialProps: { link: given === null ? undefined : source(given ?? {}) } },
  )
  return {
    engine,
    link,
    kept,
    source,
    hook,
    input: () => hook.result.current,
    /** What is kept for the next visit. */
    remembered: () => JSON.parse(kept.items.get(INPUT_SETTINGS_KEY) ?? '{}') as Record<string, unknown>,
  }
}

describe('a Link channel as the live input', () => {
  it('is listed after the hardware inputs, as Link: Main (Studio)', async () => {
    browserWithMicrophone()
    const { input, hook, source } = openHook({ link: { channels: [MAIN, AUDIO] } })
    await act(async () => {})
    expect(input().devices).toEqual([
      { id: 'mic', label: 'Built-in Microphone' },
      { id: 'link:Studio/Main', label: 'Link: Main (Studio)', link: { name: 'Main', peerName: 'Studio' } },
      { id: 'link:Studio/1-Audio', label: 'Link: 1-Audio (Studio)', link: { name: '1-Audio', peerName: 'Studio' } },
    ])
    // Link went off, or the host cannot receive: the hardware inputs alone, as in a browser tab.
    hook.rerender({ link: source({ channels: [] }) })
    expect(input().devices).toEqual([{ id: 'mic', label: 'Built-in Microphone' }])
  })

  it('opens with no microphone asked for, and plays in where a microphone would', async () => {
    const { getUserMedia } = browserWithMicrophone()
    const { input, link, engine } = openHook({ stored: { deviceId: MAIN_ID, mode: 'mono', recordWet: false } })
    let attached: Promise<boolean> | null = null
    act(() => {
      attached = input().enable()
    })
    // Link is asked for the channel by the two names it is known by.
    expect(link.listeners).toHaveLength(1)
    expect(link.listeners[0].wanted).toEqual({ name: 'Main', peerName: 'Studio' })
    expect(input().capture).toMatchObject({ kind: 'link', busy: true, enabled: false, waiting: true })

    const output = node()
    await link.says({ status: 'playing', output, delaySec: null })
    expect(engine.enableLiveInputNode).toHaveBeenCalledWith(output, 'mono')
    expect(engine.setRecordWet).toHaveBeenCalledWith(false)
    expect(engine.liveInputNode).toBe(output)
    expect(await attached).toBe(true)
    expect(input().capture).toEqual({
      enabled: true,
      busy: false,
      error: null,
      deviceLabel: 'Main from Studio',
      deviceId: 'link:Studio/Main',
      channelCount: 2,
      trackLatencySec: null,
      kind: 'link',
      waiting: false,
      notice: null,
      linkDelaySec: null,
    })
    expect(getUserMedia).not.toHaveBeenCalled()
    expect(engine.enableLiveInput).not.toHaveBeenCalled()
  })

  it('places takes by the channel\'s delay and what the master holds back, and says so while the delay settles', async () => {
    const { input, link } = openHook({ stored: { deviceId: MAIN_ID } })
    // Chosen and not switched on yet: a Link channel's takes are never placed by a guess.
    expect(input().compensation.source).toBe('link')
    act(() => void input().enable())
    const output = node()
    await link.says({ status: 'playing', output, delaySec: null })
    // Nothing has arrived yet to settle the delay: what the master holds back is all that is known.
    expect(input().compensation).toEqual({ sec: MASTER_SEC, source: 'link', settling: true })
    await link.says({ status: 'playing', output, delaySec: 0.065 })
    expect(input().capture.linkDelaySec).toBe(0.065)
    expect(input().compensation).toEqual({ sec: 0.065 + MASTER_SEC, source: 'link' })
    expect(input().compensationRef.current.sec).toBeCloseTo(0.065 + 77 / RATE, 9)
    // The delay only told the hook a number: the node was attached once.
    expect(link.listeners).toHaveLength(1)
  })

  it('waits in plain words for a channel that is not there, and attaches by itself when it appears', async () => {
    const { input, link, engine } = openHook({ link: { channels: [] }, stored: { deviceId: MAIN_ID } })
    let attached: Promise<boolean> | null = null
    act(() => {
      attached = input().enable()
    })
    await link.says({ status: 'waiting' })
    // Switching it on is done; the channel is what is waited for.
    expect(await attached).toBe(false)
    expect(input().capture).toMatchObject({
      enabled: false,
      busy: false,
      waiting: true,
      error: null,
      kind: 'link',
      deviceLabel: 'Main from Studio',
      notice: 'Waiting for Main from Studio on Link.',
    })
    expect(engine.enableLiveInputNode).not.toHaveBeenCalled()

    await link.says({ status: 'opening' })
    expect(input().capture).toMatchObject({ busy: true, waiting: true, notice: null })
    const output = node()
    await link.says({ status: 'playing', output, delaySec: 0.05 })
    expect(engine.liveInputNode).toBe(output)
    expect(input().capture).toMatchObject({ enabled: true, waiting: false, notice: null, linkDelaySec: 0.05 })
  })

  it('says Link is off, and that a channel stopped, without the library\'s words', async () => {
    const warn = vi.spyOn(console, 'warn').mockImplementation(() => {})
    const { input, link, engine } = openHook({ stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    await link.says({ status: 'link-off' })
    expect(input().capture.notice).toBe('Link is off. Main from Studio plays in once it is on.')

    const output = node()
    await link.says({ status: 'playing', output, delaySec: 0.05 })
    await link.says({ status: 'failed', during: 'playing', detail: 'ECONNRESET: socket hang up' })
    // The sound is off the input, and the input goes on waiting.
    expect(engine.liveInputNode).toBeNull()
    expect(input().capture).toMatchObject({ enabled: false, waiting: true, error: null })
    expect(input().capture.notice).toBe('Main from Studio stopped on Link. It plays in again when the channel comes back.')
    expect(input().capture.notice).not.toContain('ECONNRESET')
    // The detail is for whoever reads the console.
    expect(warn).toHaveBeenCalledWith(expect.stringContaining('Main from Studio'), 'ECONNRESET: socket hang up')
  })

  it('moves to the channel\'s new sound when its sender has been away', async () => {
    const { input, link, engine } = openHook({ stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    const first = node()
    await link.says({ status: 'playing', output: first, delaySec: 0.05 })
    await link.says({ status: 'waiting' })
    expect(engine.liveInputNode).toBeNull()
    const second = node()
    await link.says({ status: 'playing', output: second, delaySec: null })
    expect(engine.liveInputNode).toBe(second)
    expect(engine.enableLiveInputNode).toHaveBeenCalledTimes(2)
    // The new receiver has a delay of its own to settle.
    expect(input().compensation.settling).toBe(true)
  })

  it('waits for the plug-in host, and listens when it is back', async () => {
    const { input, link, hook, source, engine } = openHook({ link: { sync: null }, stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    expect(link.listeners).toHaveLength(0)
    expect(input().capture).toMatchObject({
      waiting: true,
      notice: 'The plug-in host is not running. Main from Studio plays in once it is back.',
    })
    hook.rerender({ link: source() })
    expect(link.listeners).toHaveLength(1)
    const output = node()
    await link.says({ status: 'playing', output, delaySec: null })
    expect(engine.liveInputNode).toBe(output)
    // The host goes away again: its sound comes off, and the channel is waited for as before.
    hook.rerender({ link: source({ sync: null }) })
    expect(link.listeners[0].stopped).toBe(true)
    expect(engine.liveInputNode).toBeNull()
    expect(input().capture).toMatchObject({ enabled: false, waiting: true })
  })

  it('switches off, and stops listening, when the host cannot receive', async () => {
    const { input, link } = openHook({ stored: { deviceId: MAIN_ID } })
    let attached: Promise<boolean> | null = null
    act(() => {
      attached = input().enable()
    })
    await link.says({ status: 'unsupported' })
    expect(await attached).toBe(false)
    expect(link.listeners[0].stopped).toBe(true)
    expect(input().capture).toMatchObject({
      enabled: false,
      waiting: false,
      kind: 'link',
      error: LINK_INPUT_REFUSALS.unsupported,
    })
    expect(input().capture.error).toBe('The plug-in host cannot receive Link audio. Build it again: npm run desktop:host.')
    // The same words for the note under Record, there as soon as `enable` has answered.
    expect(input().refusal()).toBe(LINK_INPUT_REFUSALS.unsupported)
  })

  it('says a browser tab has no way in from Link, and asks for no microphone', async () => {
    const { getUserMedia } = browserWithMicrophone()
    const { input, link } = openHook({ link: { sync: null, hosted: false, channels: [] }, stored: { deviceId: MAIN_ID } })
    let attached = true
    await act(async () => {
      attached = await input().enable()
    })
    expect(attached).toBe(false)
    expect(input().capture).toMatchObject({ enabled: false, waiting: false, error: LINK_INPUT_REFUSALS.browser })
    expect(input().capture.error).toBe('Link audio comes in through the desktop app.')
    expect(input().refusal()).toBe(LINK_INPUT_REFUSALS.browser)
    expect(link.listeners).toHaveLength(0)
    expect(getUserMedia).not.toHaveBeenCalled()
  })

  it('lets the receiver go when the input is switched off', async () => {
    const { input, link, engine } = openHook({ stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    await link.says({ status: 'playing', output: node(), delaySec: 0.05 })
    act(() => input().disable())
    expect(link.listeners[0].stopped).toBe(true)
    expect(engine.liveInputNode).toBeNull()
    expect(input().capture).toMatchObject({ enabled: false, waiting: false, kind: 'device', notice: null })
    // The channel is still what the input is set to.
    expect(input().deviceId).toBe(MAIN_ID)
  })

  it('answers an enable that was still waiting to hear when the input is switched off', async () => {
    const { input } = openHook({ stored: { deviceId: MAIN_ID } })
    let attached: Promise<boolean> | null = null
    act(() => {
      attached = input().enable()
    })
    act(() => input().disable())
    expect(await attached).toBe(false)
  })

  it('lets the receiver go when the input moves to a device, and the device\'s sound takes its place', async () => {
    const { getUserMedia, stream } = browserWithMicrophone()
    const { input, link, engine, remembered } = openHook({ stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    const output = node()
    await link.says({ status: 'playing', output, delaySec: 0.05 })
    await act(async () => input().setDevice('mic'))
    expect(link.listeners[0].stopped).toBe(true)
    expect(getUserMedia).toHaveBeenCalledTimes(1)
    expect(engine.enableLiveInput).toHaveBeenCalledWith(stream, 'stereo')
    expect(engine.liveInputStream).toBe(stream)
    expect(input().capture).toMatchObject({ enabled: true, kind: 'device', deviceLabel: 'Built-in Microphone', linkDelaySec: null })
    expect(input().compensation.source).toBe('estimated')
    expect(remembered().deviceId).toBe('mic')
  })

  it('gives way to a device that is picked again while the browser is still opening it', async () => {
    const { getUserMedia, stream } = browserWithMicrophone()
    const { input, link, engine, remembered } = openHook({ stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    await link.says({ status: 'waiting' })
    // The microphone, the channel again, and the microphone after all, before the browser has answered.
    act(() => input().setDevice('mic'))
    act(() => input().setDevice(MAIN_ID))
    act(() => input().setDevice('mic'))
    await act(async () => {})
    expect(link.listeners.map((listener) => listener.stopped)).toEqual([true, true])
    expect(getUserMedia).toHaveBeenCalledTimes(1)
    expect(engine.liveInputStream).toBe(stream)
    expect(input().capture).toMatchObject({ enabled: true, busy: false, kind: 'device', deviceLabel: 'Built-in Microphone' })
    expect(remembered().deviceId).toBe('mic')
  })

  it('moves from a waited-for channel to another one, which is on from the start', async () => {
    const { input, link, engine } = openHook({ link: { channels: [AUDIO] }, stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    await link.says({ status: 'waiting' })
    // Not playing in, and still "on": picking another device moves the input to it.
    act(() => input().setDevice(linkInputId(AUDIO)))
    expect(link.listeners).toHaveLength(2)
    expect(link.listeners[0].stopped).toBe(true)
    expect(link.listeners[1].wanted).toEqual({ name: '1-Audio', peerName: 'Studio' })
    const output = node()
    await link.says({ status: 'playing', output, delaySec: null })
    expect(engine.liveInputNode).toBe(output)
    expect(input().capture.deviceLabel).toBe('1-Audio from Studio')
  })

  it('takes a channel in one go: picked, kept for the next visit and switched on', async () => {
    const { getUserMedia } = browserWithMicrophone()
    const { input, link, remembered } = openHook()
    await act(async () => {})
    expect(input().capture.enabled).toBe(false)
    act(() => void input().openDevice(MAIN_ID))
    expect(input().deviceId).toBe(MAIN_ID)
    expect(remembered().deviceId).toBe(MAIN_ID)
    expect(link.listeners).toHaveLength(1)
    await link.says({ status: 'playing', output: node(), delaySec: null })
    expect(input().capture).toMatchObject({ enabled: true, kind: 'link', deviceLabel: 'Main from Studio' })
    expect(getUserMedia).not.toHaveBeenCalled()
  })

  it('leaves a waited-for channel listening when Record asks for the input, and says what it waits for', async () => {
    const { input, link } = openHook({ link: { channels: [] }, stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    await link.says({ status: 'waiting' })
    expect(link.sync.listen).toHaveBeenCalledTimes(1)

    await expect(input().ensure()).rejects.toThrow('Nothing to record yet. Waiting for Main from Studio on Link.')
    // Still the same listening: the channel attaches by itself when it appears.
    expect(link.sync.listen).toHaveBeenCalledTimes(1)
    expect(link.listeners[0]?.stopped).toBe(false)
    expect(input().capture).toMatchObject({ waiting: true, notice: 'Waiting for Main from Studio on Link.' })

    await link.says({ status: 'playing', output: node(), delaySec: 0.05 })
    expect(await input().ensure()).toBe(true)
    expect(link.sync.listen).toHaveBeenCalledTimes(1)
  })

  it('says why to Record, in the same words, for a channel that stopped or a Link that is off', async () => {
    const { input, link } = openHook({ stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    await link.says({ status: 'link-off' })
    await expect(input().ensure()).rejects.toThrow('Nothing to record yet. Link is off. Main from Studio plays in once it is on.')
    await link.says({ status: 'failed', during: 'playing', detail: 'socket closed' })
    await expect(input().ensure()).rejects.toThrow(
      'Nothing to record yet. Main from Studio stopped on Link. It plays in again when the channel comes back.',
    )
    expect(link.sync.listen).toHaveBeenCalledTimes(1)
  })

  it('switches a picked channel on for Record, and has it once it plays', async () => {
    const { input, link, engine } = openHook({ stored: { deviceId: MAIN_ID } })
    let ready: Promise<boolean> | null = null
    act(() => {
      ready = input().ensure()
    })
    const output = node()
    await link.says({ status: 'playing', output, delaySec: 0.03 })
    expect(await ready).toBe(true)
    expect(engine.liveInputNode).toBe(output)
    expect(link.sync.listen).toHaveBeenCalledTimes(1)
  })

  it('switches a picked channel on for Record and says what it waits for when it is not there', async () => {
    const { input, link } = openHook({ link: { channels: [] }, stored: { deviceId: MAIN_ID } })
    let ready: Promise<boolean> | null = null
    act(() => {
      ready = input().ensure()
      void ready.catch(() => {})
    })
    await link.says({ status: 'waiting' })
    await expect(ready).rejects.toThrow('Nothing to record yet. Waiting for Main from Studio on Link.')
    // The input stays on, as its power switch would have left it.
    expect(link.listeners[0]?.stopped).toBe(false)
    expect(input().capture).toMatchObject({ waiting: true, kind: 'link' })
  })

  it('refuses a channel only where the host has said it cannot receive', () => {
    expect(linkInputsHere(false, null)).toBe('absent')
    expect(linkInputsHere(false, { canReceive: true })).toBe('absent')
    // Link not heard from yet, or the host away: the input waits, and nothing needs building again.
    expect(linkInputsHere(true, null)).toBe('available')
    expect(linkInputsHere(true, { canReceive: true })).toBe('available')
    expect(linkInputsHere(true, { canReceive: false })).toBe('unsupported')
  })

  it('does not time a round trip for a channel', async () => {
    const { input, link, engine } = openHook({ stored: { deviceId: MAIN_ID } })
    act(() => void input().enable())
    await link.says({ status: 'playing', output: node(), delaySec: 0.05 })
    await act(async () => input().measure())
    expect(engine.measureRoundTripLatency).not.toHaveBeenCalled()
  })

  it('leaves a microphone alone where there is no Link at all', async () => {
    const { getUserMedia } = browserWithMicrophone()
    const { input, engine } = openHook({ link: null })
    await act(async () => void (await input().enable()))
    expect(getUserMedia).toHaveBeenCalledTimes(1)
    expect(engine.enableLiveInput).toHaveBeenCalledTimes(1)
    expect(input().capture).toMatchObject({ enabled: true, kind: 'device', waiting: false, notice: null })
    expect(input().compensation.source).toBe('estimated')
  })
})

// The Input panel ------------------------------------------------------------

const PLAYING: LiveInputState = {
  enabled: true,
  busy: false,
  error: null,
  monitor: true,
  level: 1,
  pan: 0,
  deviceLabel: 'Main from Studio',
  trackLatencySec: null,
  kind: 'link',
  waiting: false,
  notice: null,
  linkDelaySec: 0.065,
}

const WAITING: LiveInputState = {
  ...PLAYING,
  enabled: false,
  waiting: true,
  notice: 'Waiting for Main from Studio on Link.',
  linkDelaySec: null,
}

function renderPanel(input: LiveInputState, source: Partial<LiveInputSource> = {}) {
  const handlers = {
    onInputEnabledChange: vi.fn(),
    onMeasure: vi.fn(),
    onDeviceChange: vi.fn(),
  }
  const { container } = render(
    <LiveInputControls
      enabled
      input={input}
      latency={{ sampleRate: RATE, baseLatencySec: 128 / RATE, outputLatencySec: 0.01 }}
      measurement={null}
      measuring={false}
      measureError={null}
      onInputEnabledChange={handlers.onInputEnabledChange}
      onMonitorChange={vi.fn()}
      onLevelChange={vi.fn()}
      onPanChange={vi.fn()}
      onMeasure={handlers.onMeasure}
      source={{
        devices: [{ id: 'mic', label: 'Built-in Microphone' }, linkInputDevice(MAIN), linkInputDevice(AUDIO)],
        deviceId: MAIN_ID,
        onDeviceChange: handlers.onDeviceChange,
        mode: 'stereo',
        onModeChange: vi.fn(),
        channelCount: 2,
        recordWet: true,
        onRecordWetChange: vi.fn(),
        layerFadeDb: 0,
        onLayerFadeChange: vi.fn(),
        compensation: { sec: 0.065 + MASTER_SEC, source: 'link' },
        readLevel: () => 0,
        ...source,
      }}
    />,
  )
  return { ...handlers, container }
}

describe('the Input panel with a Link channel', () => {
  it('lists the channels after the hardware inputs, each with its own info text', () => {
    const { onDeviceChange, container } = renderPanel(PLAYING)
    const select = screen.getByTestId<HTMLSelectElement>('live-input-device-select')
    expect([...select.options].map((option) => option.textContent)).toEqual([
      'Default input',
      'Built-in Microphone',
      'Link: Main (Studio)',
      'Link: 1-Audio (Studio)',
    ])
    expect(select.value).toBe('link:Studio/Main')
    expect(info(select.options[2])).toBe(
      'The channel Main, which Studio sends over Ableton Link. Picked, it plays in where a microphone would, on the beat the two programs share, and no microphone is asked for.',
    )
    expect(info(select.options[3])).toContain('The channel 1-Audio, which Studio sends')
    // A microphone's entry says what the picker says.
    expect(info(select.options[1])).toBe(info(select))
    expect(info(select)).toContain('The input is set to a Link channel: Main from Studio')
    fireEvent.change(select, { target: { value: 'link:Studio/1-Audio' } })
    expect(onDeviceChange).toHaveBeenCalledWith('link:Studio/1-Audio')
    expect(undescribedControls(container)).toEqual([])
  })

  it('says what the Link entries are while a microphone is picked', () => {
    renderPanel({ ...PLAYING, kind: 'device', deviceLabel: 'Built-in Microphone', linkDelaySec: null }, { deviceId: 'mic' })
    const select = screen.getByTestId<HTMLSelectElement>('live-input-device-select')
    expect(info(select)).toContain('Entries that start with Link are channels another program sends over Ableton Link.')
  })

  it('shows the channel\'s delay and how far its takes are moved, and has nothing to measure', () => {
    const { onMeasure, container } = renderPanel(PLAYING)
    expect(screen.getByTestId('live-input-device').textContent).toBe('Main from Studio')
    expect(screen.getByTestId('latency-link').textContent).toBe('65.0 ms')
    expect(screen.queryByTestId('latency-input')).toBeNull()
    expect(screen.getByTestId('latency-round-trip').textContent).toBe('not used')
    const takes = screen.getByTestId('latency-takes')
    expect(takes.textContent).toBe('Takes move 66.6 ms earlier, by the Link beat')
    expect(takes.getAttribute('data-source')).toBe('link')
    expect(info(takes)).toContain('placed by the beat Link carries')
    const measure = screen.getByTestId<HTMLButtonElement>('live-input-measure')
    expect(measure.disabled).toBe(true)
    expect(info(measure)).toContain('Not used for a Link channel.')
    fireEvent.click(measure)
    expect(onMeasure).not.toHaveBeenCalled()
    expect(screen.queryByTestId('live-input-notice')).toBeNull()
    expect(undescribedControls(container)).toEqual([])
  })

  it('says the delay is settling until the first audio has arrived', () => {
    const { container } = renderPanel(
      { ...PLAYING, linkDelaySec: null },
      { compensation: { sec: MASTER_SEC, source: 'link', settling: true } },
    )
    expect(screen.getByTestId('latency-link').textContent).toBe('settling')
    expect(screen.getByTestId('latency-takes').textContent).toBe('Takes wait for the Link delay to settle')
    expect(info(screen.getByTestId('latency-takes'))).toContain('still settling')
    expect(undescribedControls(container)).toEqual([])
  })

  it('says what it waits for, and stays switched on while it waits', () => {
    const { onInputEnabledChange, container } = renderPanel(WAITING)
    const notice = screen.getByTestId('live-input-notice')
    expect(notice.textContent).toBe('Waiting for Main from Studio on Link.')
    expect(notice.getAttribute('role')).toBe('status')
    expect(info(notice)).toContain('the channel attaches by itself')
    expect(screen.getByTestId('device-live-input').getAttribute('data-powered')).toBe('true')
    const power = screen.getByTestId<HTMLButtonElement>('device-live-input-power')
    expect(power.disabled).toBe(false)
    expect(info(power)).toBe('Stops listening to the Link channel, so nothing comes in and nothing is waited for.')
    fireEvent.click(power)
    expect(onInputEnabledChange).toHaveBeenCalledWith(false)
    // Nothing plays in, so there is nothing to show a figure for.
    expect(screen.getByTestId('latency-link').textContent).toBe('—')
    expect(screen.getByTestId('latency-takes').textContent).toBe('Takes are placed by the Link beat')
    expect(screen.getByTestId<HTMLButtonElement>('live-input-monitor').disabled).toBe(true)
    expect(info(screen.getByTestId('live-input-monitor'))).toContain('Works once the channel is playing in.')
    expect(undescribedControls(container)).toEqual([])
  })

  it('says it is opening the channel, which can still be switched off', () => {
    const { container } = renderPanel({ ...WAITING, busy: true, notice: null })
    expect(screen.getByTestId('live-input-device').textContent).toBe('Opening Link…')
    expect(screen.getByTestId<HTMLButtonElement>('device-live-input-power').disabled).toBe(false)
    expect(screen.getByTestId<HTMLSelectElement>('live-input-device-select').disabled).toBe(false)
    expect(screen.queryByTestId('live-input-notice')).toBeNull()
    expect(undescribedControls(container)).toEqual([])
  })

  it('still names a chosen channel that is not in the session', () => {
    const { container } = renderPanel(WAITING, { devices: [{ id: 'mic', label: 'Built-in Microphone' }] })
    const select = screen.getByTestId<HTMLSelectElement>('live-input-device-select')
    expect([...select.options].map((option) => option.textContent)).toEqual([
      'Default input',
      'Link: Main (Studio)',
      'Built-in Microphone',
    ])
    expect(select.value).toBe('link:Studio/Main')
    expect(info(select.options[1])).toContain('The channel Main, which Studio sends')
    expect(undescribedControls(container)).toEqual([])
  })

  it('shows why a channel cannot be the input in place of what it waits for', () => {
    const { container } = renderPanel({
      ...WAITING,
      waiting: false,
      notice: null,
      error: LINK_INPUT_REFUSALS.unsupported,
    })
    const error = screen.getByTestId('live-input-error')
    expect(error.textContent).toBe('The plug-in host cannot receive Link audio. Build it again: npm run desktop:host.')
    expect(info(error)).toContain('Why a Link channel cannot be the input here.')
    expect(screen.queryByTestId('live-input-notice')).toBeNull()
    expect(screen.getByTestId('device-live-input').getAttribute('data-powered')).toBe('false')
    expect(undescribedControls(container)).toEqual([])
  })

  it('offers the channel before it is switched on, with a power switch that asks for no microphone', () => {
    const { onInputEnabledChange, container } = renderPanel({ ...WAITING, waiting: false, notice: null, deviceLabel: null })
    expect(screen.getByTestId('live-input-device').textContent).toBe('Off')
    const power = screen.getByTestId('device-live-input-power')
    expect(info(power)).toContain('No microphone is asked for.')
    fireEvent.click(power)
    expect(onInputEnabledChange).toHaveBeenCalledWith(true)
    expect(undescribedControls(container)).toEqual([])
  })
})

// Settings -------------------------------------------------------------------

describe('audio from Link in the settings panel', () => {
  function renderSettings(link: Partial<LinkSettings>) {
    const { container } = render(
      <main data-lm-theme="graphite">
        <SettingsMenu
          open
          onOpenChange={vi.fn()}
          scheme="graphite"
          onSchemeChange={vi.fn()}
          onShortcuts={vi.fn()}
          outsideAgent={{ on: false, status: 'off', agents: [], commands: null, desktop: false, note: null, setOn: vi.fn() }}
          canClear
          onClear={vi.fn()}
          onSignOut={vi.fn()}
          link={{
            on: true,
            startStopSync: false,
            audio: 'off',
            audioError: null,
            onStartStopSyncChange: vi.fn(),
            onAudioChange: vi.fn(),
            ...link,
          }}
        />
      </main>,
    )
    return container
  }

  it('says where a channel is picked while Link is on', () => {
    const container = renderSettings({ on: true, canReceive: true })
    const line = screen.getByTestId('link-receive')
    expect(line.textContent).toBe('Audio from Link: pick a channel under Audio, Input.')
    expect(line.getAttribute('data-can-receive')).toBe('true')
    expect(info(line)).toContain('is listed among the input devices')
    expect(undescribedControls(container)).toEqual([])
  })

  it('says the channels show once Link is on', () => {
    renderSettings({ on: false, canReceive: true })
    const line = screen.getByTestId('link-receive')
    expect(line.textContent).toBe('Audio from Link shows under Audio, Input once Link is on.')
    expect(info(line)).toContain('The channels show once Link is on')
  })

  it('says in one line that the host needs building again where it cannot receive', () => {
    const container = renderSettings({ on: true, canReceive: false })
    const line = screen.getByTestId('link-receive')
    expect(line.textContent).toBe('To take audio in from Link, build the plug-in host again: npm run desktop:host')
    expect(line.getAttribute('data-can-receive')).toBe('false')
    expect(info(line)).toContain('built before the app could take audio in over Link')
    expect(undescribedControls(container)).toEqual([])
  })

  it('has the same words wherever the line is asked for', () => {
    expect(linkReceiveLine({ on: true })).toBe('Audio from Link: pick a channel under Audio, Input.')
    expect(linkReceiveLine({ on: false, canReceive: true })).toBe('Audio from Link shows under Audio, Input once Link is on.')
    for (const line of [
      linkReceiveLine({ on: true }),
      linkReceiveLine({ on: false }),
      linkReceiveLine({ on: true, canReceive: false }),
    ]) {
      expect(line).not.toMatch(/[—–]/)
    }
  })

  function audio(input: Partial<AudioSettings['input']>): AudioSettings {
    return {
      output: {
        supported: true,
        devices: [{ id: 'speakers', label: 'MacBook Pro Speakers (Built-in)' }],
        systemLabel: 'MacBook Pro Speakers (Built-in)',
        deviceId: null,
        deviceLabel: null,
        missing: false,
        activeLabel: 'MacBook Pro Speakers (Built-in)',
        namesHidden: false,
        resampledFromHz: null,
        error: null,
        onDeviceChange: vi.fn(),
        onShowNames: vi.fn(),
      },
      input: {
        devices: [{ id: 'mic', label: 'MacBook Pro Microphone (Built-in)' }, linkInputDevice(MAIN)],
        deviceId: null,
        onDeviceChange: vi.fn(),
        ...input,
      },
      buffer: 'min',
      runningBuffer: 'min',
      onBufferChange: vi.fn(),
      latency: { sampleRate: RATE, baseLatencySec: 128 / RATE, outputLatencySec: 0.023 },
      onRestart: vi.fn(),
    }
  }

  it('lists the channels under In, after the hardware inputs, and hands a choice on', () => {
    const settings = audio({})
    const { container } = render(<AudioRows audio={settings} />)
    const select = screen.getByTestId<HTMLSelectElement>('audio-input-select')
    expect([...select.options].map((option) => option.textContent)).toEqual([
      'Default input',
      'MacBook Pro Microphone (Built-in)',
      'Link: Main (Studio)',
    ])
    expect(info(select.options[2])).toContain('The channel Main, which Studio sends over Ableton Link.')
    expect(info(select)).toContain('Link')
    fireEvent.change(select, { target: { value: MAIN_ID } })
    expect(settings.input.onDeviceChange).toHaveBeenCalledWith('link:Studio/Main')
    expect(undescribedControls(container)).toEqual([])
  })

  it('names a chosen channel under In while it is not in the session', () => {
    const { container } = render(
      <AudioRows audio={audio({ devices: [{ id: 'mic', label: 'MacBook Pro Microphone (Built-in)' }], deviceId: MAIN_ID })} />,
    )
    const select = screen.getByTestId<HTMLSelectElement>('audio-input-select')
    expect(select.value).toBe('link:Studio/Main')
    expect(select.selectedOptions[0].textContent).toBe('Link: Main (Studio)')
    expect(info(select)).toContain('Main from Studio')
    expect(undescribedControls(container)).toEqual([])
  })
})

// The top bar's note ---------------------------------------------------------

describe('the note that a channel is on Link', () => {
  it('draws nothing while nothing is on offer', () => {
    const { container } = render(<LinkOfferNote showing={[]} onUse={vi.fn()} onDismiss={vi.fn()} />)
    expect(container.innerHTML).toBe('')
  })

  it('names the channel as its sender does, and one press takes it as the input', () => {
    const onUse = vi.fn()
    const onDismiss = vi.fn()
    const { container } = render(<LinkOfferNote showing={[AUDIO]} onUse={onUse} onDismiss={onDismiss} />)
    const note = screen.getByTestId('link-offer')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.textContent).toBe('Studio: 1-Audio is on LinkUse as input×')
    expect(info(note)).toContain('Studio sends the channel 1-Audio over Ableton Link.')
    const use = screen.getByTestId('link-offer-use')
    expect(use.textContent).toBe('Use as input')
    expect(info(use)).toContain('Makes Studio: 1-Audio the live input and switches the input on.')
    fireEvent.click(use)
    expect(onUse).toHaveBeenCalledWith('link:Studio/1-Audio')
    const away = screen.getByTestId('link-offer-dismiss')
    expect(away.getAttribute('aria-label')).toBe('Not now')
    expect(info(away)).toContain('Puts this note away.')
    fireEvent.click(away)
    expect(onDismiss).toHaveBeenCalledTimes(1)
    expect(undescribedControls(container)).toEqual([])
  })

  it('says how many more there are, and takes the one it names', () => {
    const onUse = vi.fn()
    render(<LinkOfferNote showing={[AUDIO, MAIN]} onUse={onUse} onDismiss={vi.fn()} />)
    expect(screen.getByTestId('link-offer').textContent).toContain('Studio: 1-Audio is on Link, and 1 more')
    fireEvent.click(screen.getByTestId('link-offer-use'))
    expect(onUse).toHaveBeenCalledWith('link:Studio/1-Audio')
  })

  it('follows the session: one note for each channel that appears, none for a list sent again', () => {
    const hook = renderHook(
      ({ channels, listening }: { channels: readonly LinkChannel[]; listening: string | null }) =>
        useLinkOffers(channels, listening),
      { initialProps: { channels: [] as readonly LinkChannel[], listening: null as string | null } },
    )
    expect(hook.result.current.showing).toEqual([])
    hook.rerender({ channels: [AUDIO], listening: null })
    expect(hook.result.current.showing).toEqual([{ name: '1-Audio', peerName: 'Studio' }])
    const shown = hook.result.current.showing
    // The same channels in a new list.
    hook.rerender({ channels: [{ ...AUDIO }], listening: null })
    expect(hook.result.current.showing).toBe(shown)
    // Put away, and a second channel turns up.
    act(() => hook.result.current.dismiss())
    expect(hook.result.current.showing).toEqual([])
    hook.rerender({ channels: [AUDIO, MAIN], listening: null })
    expect(hook.result.current.showing).toEqual([{ name: 'Main', peerName: 'Studio' }])
    // Taken as the input: its note goes.
    hook.rerender({ channels: [AUDIO, MAIN], listening: MAIN_ID })
    expect(hook.result.current.showing).toEqual([])
    // Link goes off and comes back: a new session, said again, but not for the one that is the input.
    hook.rerender({ channels: [], listening: MAIN_ID })
    hook.rerender({ channels: [AUDIO, MAIN], listening: MAIN_ID })
    expect(hook.result.current.showing).toEqual([{ name: '1-Audio', peerName: 'Studio' }])
  })
})
