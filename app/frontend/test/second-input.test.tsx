// @vitest-environment jsdom

// A second device on the live input: the hook that opens it with the first
// and closes it with it, its panel beside the first input's, the cell that
// brings the panel up, and its row in the settings.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, renderHook, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { faderDbToLevel, resolveInfo } from '@kieranklaassen/live-mix/react'

import type { LiveEngine } from '@/audio/live-engine'
import AudioRows, { type AudioSettings } from '@/pages/live/audio-settings'
import LiveInputControls from '@/pages/live/live-input-controls'
import { SECOND_INPUT_GAIN_MAX, SECOND_INPUT_ONE_AT_A_TIME, SECOND_INPUT_SETTINGS_KEY } from '@/pages/live/second-input'
import SecondInputControls, { type SecondInputSource } from '@/pages/live/second-input-controls'
import {
  IDLE_SECOND_CAPTURE,
  SECOND_INPUT_STOPPED,
  SECOND_INPUT_WAIT_MS,
  useSecondInput,
} from '@/pages/live/use-second-input'
import { undescribedControls } from './info-coverage'
import { drawn, sliderPart, types } from './pro-hand'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  vi.useRealTimers()
  Reflect.deleteProperty(navigator, 'mediaDevices')
})

function storage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  return {
    items,
    getItem: (key: string) => items.get(key) ?? null,
    setItem: (key: string, value: string) => void items.set(key, value),
    removeItem: (key: string) => void items.delete(key),
  }
}

const USB = { id: 'usb-mic', label: 'USB microphone', groupId: 'usb' }
const INTERFACE = { id: 'interface', label: 'Audio interface', groupId: 'rack' }
const BUILT_IN = { id: 'built-in', label: 'Built-in microphone', groupId: 'laptop' }
const DEVICES = [USB, INTERFACE, BUILT_IN]

/** The engine as far as the second input's hook uses it, saying which stream is its second device. */
function fakeEngine() {
  let stream: MediaStream | null = null
  return {
    get secondInputStream() {
      return stream
    },
    enableSecondInput: vi.fn((next: MediaStream, _mode: string, _gain: number, _voiceOver: boolean) => {
      stream = next
    }),
    disableSecondInput: vi.fn(() => {
      stream = null
    }),
    setSecondInputMode: vi.fn(),
    setSecondInputGain: vi.fn(),
    setSecondInputVoiceOver: vi.fn(),
  }
}

/** A browser whose devices open when the test says so, each with a stream that names it. */
function browserWithSlowDevices() {
  const asked: {
    deviceId: string
    open: () => Promise<void>
    refuse: (error: Error) => Promise<void>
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
  Object.defineProperty(navigator, 'mediaDevices', { configurable: true, value: { getUserMedia } })
  return { asked, stopped, getUserMedia }
}

interface First {
  enabled: boolean
  deviceId: string | null
}

function openHook(first: First = { enabled: true, deviceId: 'usb-mic' }, kept = storage()) {
  const engine = fakeEngine()
  const engineRef = { current: engine as unknown as LiveEngine }
  const hook = renderHook(
    (props: { first: First; devices: typeof DEVICES }) =>
      useSecondInput({ engineRef, storage: kept, first: props.first, devices: props.devices }),
    { initialProps: { first, devices: DEVICES } },
  )
  return {
    engine,
    kept,
    hook,
    second: () => hook.result.current,
    /** The device playing in as the second now. */
    playing: () => (engine.secondInputStream as { id: string } | null)?.id ?? null,
    remembered: () => JSON.parse(kept.items.get(SECOND_INPUT_SETTINGS_KEY) ?? '{}') as Record<string, unknown>,
  }
}

describe('the second input', () => {
  it('opens nothing until it is switched on', () => {
    const { getUserMedia } = browserWithSlowDevices()
    const { second } = openHook()
    expect(second().on).toBe(false)
    expect(second().capture).toEqual(IDLE_SECOND_CAPTURE)
    expect(getUserMedia).not.toHaveBeenCalled()
  })

  it('opens the first other device beside the first, with its channels and level, and remembers it is on', async () => {
    const { asked } = browserWithSlowDevices()
    const { engine, second, playing, remembered } = openHook()
    act(() => second().setMode('left'))
    act(() => second().setGain(0.5))
    act(() => second().setOn(true))
    expect(asked.map((ask) => ask.deviceId)).toEqual(['interface'])
    expect(second().capture.busy).toBe(true)
    await asked[0]!.open()
    expect(playing()).toBe('interface')
    expect(engine.enableSecondInput).toHaveBeenCalledWith(expect.anything(), 'left', 0.5, false)
    expect(second().capture).toMatchObject({ enabled: true, busy: false, deviceLabel: 'Device interface', deviceId: 'interface', channelCount: 2 })
    expect(remembered()).toEqual({ on: true, deviceId: null, mode: 'left', gain: 0.5, voiceOver: false })
  })

  it('is on again on the next visit, on the device that was picked', async () => {
    const { asked } = browserWithSlowDevices()
    const kept = storage({ [SECOND_INPUT_SETTINGS_KEY]: JSON.stringify({ on: true, deviceId: 'built-in', mode: 'mono', gain: 1.5 }) })
    const { engine, second } = openHook({ enabled: true, deviceId: 'usb-mic' }, kept)
    expect(asked.map((ask) => ask.deviceId)).toEqual(['built-in'])
    await asked[0]!.open()
    expect(engine.enableSecondInput).toHaveBeenCalledWith(expect.anything(), 'mono', 1.5, false)
    expect(second()).toMatchObject({ on: true, deviceId: 'built-in', mode: 'mono', gain: 1.5 })
  })

  it('waits for the input, opens with it and closes with it: it never opens a microphone by itself', async () => {
    const { asked, stopped, getUserMedia } = browserWithSlowDevices()
    const { engine, hook, second, playing } = openHook({ enabled: false, deviceId: null })
    act(() => second().setOn(true))
    expect(getUserMedia).not.toHaveBeenCalled()
    expect(second().capture.notice).toBe('Plays in once the input is on.')

    hook.rerender({ first: { enabled: true, deviceId: 'usb-mic' }, devices: DEVICES })
    expect(asked.map((ask) => ask.deviceId)).toEqual(['interface'])
    await asked[0]!.open()
    expect(playing()).toBe('interface')

    hook.rerender({ first: { enabled: false, deviceId: null }, devices: DEVICES })
    expect(engine.disableSecondInput).toHaveBeenCalledTimes(1)
    expect(playing()).toBeNull()
    expect(second().capture).toMatchObject({ enabled: false, notice: 'Plays in once the input is on.' })
    // The engine lets go of the device with the stream; the hook did not have to.
    expect(stopped).toEqual([])
  })

  it('moves to another device at once, and lets go of one the browser was still opening', async () => {
    const { asked, stopped } = browserWithSlowDevices()
    const { engine, second, playing } = openHook()
    act(() => second().setOn(true))
    act(() => second().setDevice('built-in'))
    expect(asked.map((ask) => ask.deviceId)).toEqual(['interface', 'built-in'])
    // The first one answers late: it is not wanted any more.
    await asked[0]!.open()
    expect(stopped).toEqual(['interface'])
    expect(playing()).toBeNull()
    await asked[1]!.open()
    expect(playing()).toBe('built-in')
    expect(engine.enableSecondInput).toHaveBeenCalledTimes(1)
  })

  it('changes its channels and level as it plays, without opening it again', async () => {
    const { asked } = browserWithSlowDevices()
    const { engine, second, remembered } = openHook()
    act(() => second().setOn(true))
    await asked[0]!.open()
    act(() => second().setMode('right'))
    act(() => second().setGain(7))
    expect(engine.setSecondInputMode).toHaveBeenCalledWith('right')
    // Held to what its knob can ask for.
    expect(engine.setSecondInputGain).toHaveBeenCalledWith(2)
    expect(asked).toHaveLength(1)
    expect(remembered()).toMatchObject({ mode: 'right', gain: 2 })
  })

  it('is a voice over when asked: at once as it plays, and from the start the next time it is opened', async () => {
    const { asked } = browserWithSlowDevices()
    const { engine, second, remembered, hook } = openHook()
    act(() => second().setOn(true))
    await asked[0]!.open()
    expect(second().voiceOver).toBe(false)
    act(() => second().setVoiceOver(true))
    // The same capture, sent another way: nothing is opened again.
    expect(engine.setSecondInputVoiceOver).toHaveBeenCalledWith(true)
    expect(asked).toHaveLength(1)
    expect(second().voiceOver).toBe(true)
    expect(remembered()).toMatchObject({ on: true, voiceOver: true })
    // The input off and on again: it comes back as the voice over it was.
    hook.rerender({ first: { enabled: false, deviceId: null }, devices: DEVICES })
    hook.rerender({ first: { enabled: true, deviceId: 'usb-mic' }, devices: DEVICES })
    await asked[1]!.open()
    expect(engine.enableSecondInput).toHaveBeenLastCalledWith(expect.anything(), 'stereo', 1, true)
    act(() => second().setVoiceOver(false))
    expect(engine.setSecondInputVoiceOver).toHaveBeenLastCalledWith(false)
    expect(remembered()).toMatchObject({ voiceOver: false })
  })

  it('does not follow the first input around: the device that plays stays, with none asked for', async () => {
    const { asked } = browserWithSlowDevices()
    const { hook, second, playing } = openHook({ enabled: true, deviceId: 'built-in' })
    act(() => second().setOn(true))
    // The first other device listed.
    expect(asked.map((ask) => ask.deviceId)).toEqual(['usb-mic'])
    await asked[0]!.open()
    hook.rerender({ first: { enabled: true, deviceId: 'interface' }, devices: DEVICES })
    expect(asked).toHaveLength(1)
    expect(playing()).toBe('usb-mic')
    // Until the first input takes that very device: then it is the next one.
    hook.rerender({ first: { enabled: true, deviceId: 'usb-mic' }, devices: DEVICES })
    expect(asked.map((ask) => ask.deviceId)).toEqual(['usb-mic', 'interface'])
  })

  it('is not opened on the device the first input is on, and says so', () => {
    const { getUserMedia } = browserWithSlowDevices()
    const { second } = openHook()
    act(() => second().setDevice('usb-mic'))
    act(() => second().setOn(true))
    expect(getUserMedia).not.toHaveBeenCalled()
    expect(second().capture.notice).toBe('That is the device the first input is on. Pick another.')
  })

  it('says a device that is not plugged in is waited for, and opens it when it is back', async () => {
    const { asked } = browserWithSlowDevices()
    const { hook, second, playing } = openHook()
    act(() => second().setDevice('interface'))
    hook.rerender({ first: { enabled: true, deviceId: 'usb-mic' }, devices: [USB, BUILT_IN] })
    act(() => second().setOn(true))
    expect(asked).toHaveLength(0)
    expect(second().capture.notice).toBe('That device is not plugged in. It plays in once it is back.')
    hook.rerender({ first: { enabled: true, deviceId: 'usb-mic' }, devices: DEVICES })
    expect(asked.map((ask) => ask.deviceId)).toEqual(['interface'])
    await asked[0]!.open()
    expect(playing()).toBe('interface')
  })

  it('says why the browser would not open it, and leaves the first input alone', async () => {
    const { asked } = browserWithSlowDevices()
    const { engine, second } = openHook()
    act(() => second().setOn(true))
    await asked[0]!.refuse(Object.assign(new Error('in use'), { name: 'NotReadableError' }))
    expect(second().capture).toMatchObject({ enabled: false, busy: false, error: 'The microphone is in use elsewhere or could not be started.' })
    expect(engine.enableSecondInput).not.toHaveBeenCalled()
  })

  it('says so when its device goes away while it plays', async () => {
    const { asked } = browserWithSlowDevices()
    const { engine, second } = openHook()
    act(() => second().setOn(true))
    await asked[0]!.open()
    asked[0]!.unplug()
    expect(engine.disableSecondInput).toHaveBeenCalledTimes(1)
    expect(second().capture).toMatchObject({ enabled: false, error: SECOND_INPUT_STOPPED })
  })

  it('is never asked for in a browser that holds one device at a time', () => {
    const { getUserMedia } = browserWithSlowDevices()
    vi.spyOn(navigator, 'userAgent', 'get').mockReturnValue(
      'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15',
    )
    const { second } = openHook()
    act(() => second().setOn(true))
    expect(getUserMedia).not.toHaveBeenCalled()
    expect(second().capture.error).toBe(SECOND_INPUT_ONE_AT_A_TIME)
  })

  it('has Record wait for a device on its way in, and no longer than it should', async () => {
    const { asked } = browserWithSlowDevices()
    const { second } = openHook()
    // Nothing to wait for while it is off.
    await second().whenIn()
    act(() => second().setOn(true))
    let settled = false
    const waiting = second().whenIn().then(() => void (settled = true))
    await Promise.resolve()
    expect(settled).toBe(false)
    await asked[0]!.open()
    await waiting
    expect(settled).toBe(true)
    // Playing in: nothing to wait for.
    await second().whenIn()
  })

  it('lets Record go on without a device the browser never answers for', async () => {
    vi.useFakeTimers()
    browserWithSlowDevices()
    const { second } = openHook()
    act(() => second().setOn(true))
    let settled = false
    void second().whenIn().then(() => void (settled = true))
    await vi.advanceTimersByTimeAsync(SECOND_INPUT_WAIT_MS - 1)
    expect(settled).toBe(false)
    await vi.advanceTimersByTimeAsync(2)
    expect(settled).toBe(true)
  })
})

function source(over: Partial<SecondInputSource> = {}): SecondInputSource {
  return {
    on: true,
    onOnChange: vi.fn(),
    devices: [{ id: 'default', label: 'Default - USB microphone', groupId: 'usb' }, ...DEVICES],
    deviceId: null,
    onDeviceChange: vi.fn(),
    firstDeviceId: 'default',
    mode: 'stereo',
    onModeChange: vi.fn(),
    gain: 1,
    onGainChange: vi.fn(),
    voiceOver: false,
    onVoiceOverChange: vi.fn(),
    capture: { ...IDLE_SECOND_CAPTURE, enabled: true, deviceLabel: 'Audio interface', deviceId: 'interface', channelCount: 2 },
    readLevel: () => 0,
    ...over,
  }
}

describe('the second input’s panel', () => {
  it('offers every device but the first input’s own, and hands a choice on', () => {
    const second = source()
    const { container } = render(<SecondInputControls enabled second={second} />)
    const select = screen.getByTestId('second-input-device-select') as HTMLSelectElement
    // The system's stand-in and the USB microphone are one device, the first input's: neither is offered.
    expect([...select.options].map((option) => option.textContent)).toEqual([
      'Any other device',
      'Audio interface',
      'Built-in microphone',
    ])
    expect(select.value).toBe('')
    fireEvent.change(select, { target: { value: 'built-in' } })
    expect(second.onDeviceChange).toHaveBeenCalledWith('built-in')
    fireEvent.change(select, { target: { value: '' } })
    expect(second.onDeviceChange).toHaveBeenLastCalledWith(null)
    expect(undescribedControls(container)).toEqual([])
  })

  it('keeps a line for a device that was picked and is not plugged in', () => {
    render(<SecondInputControls enabled second={source({ deviceId: 'gone', capture: { ...IDLE_SECOND_CAPTURE, notice: 'That device is not plugged in. It plays in once it is back.' } })} />)
    const select = screen.getByTestId('second-input-device-select') as HTMLSelectElement
    expect(select.value).toBe('gone')
    expect(screen.getByTestId('second-input-status').textContent).toBe('That device is not plugged in. It plays in once it is back.')
    expect(screen.getByTestId('second-input-status').dataset.state).toBe('waiting')
  })

  it('picks its channels, and offers no single input on a device with one', () => {
    const second = source()
    const { rerender, container } = render(<SecondInputControls enabled second={second} />)
    fireEvent.click(screen.getByTestId('second-input-mode-left'))
    expect(second.onModeChange).toHaveBeenCalledWith('left')
    expect(screen.getByTestId('second-input-mode-stereo').getAttribute('aria-pressed')).toBe('true')
    rerender(<SecondInputControls enabled second={source({ capture: { ...second.capture, channelCount: 1 } })} />)
    expect((screen.getByTestId('second-input-mode-left') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('second-input-mode-mono') as HTMLButtonElement).disabled).toBe(false)
    expect(undescribedControls(container)).toEqual([])
  })

  it('says how it stands: opening, the device it plays from, or why not', () => {
    const { rerender } = render(<SecondInputControls enabled second={source({ capture: { ...IDLE_SECOND_CAPTURE, busy: true } })} />)
    const status = () => screen.getByTestId('second-input-status')
    expect(status().textContent).toBe('Requesting input…')
    expect(screen.getByTestId('second-input-state').textContent).toBe('Opening')
    expect(status().dataset.state).toBe('opening')
    rerender(<SecondInputControls enabled second={source()} />)
    expect(status().textContent).toBe('Audio interface')
    expect(status().dataset.state).toBe('playing')
    rerender(<SecondInputControls enabled second={source({ capture: { ...IDLE_SECOND_CAPTURE, error: SECOND_INPUT_ONE_AT_A_TIME } })} />)
    expect(status().textContent).toBe(SECOND_INPUT_ONE_AT_A_TIME)
    expect(status().dataset.state).toBe('refused')
    // The info view says what two clocks cost, on the line that names the device.
    rerender(<SecondInputControls enabled second={source()} />)
    expect(resolveInfo(status())?.text).toContain('two clocks')
  })

  it('has a meter of its own that is still while it does not play, and a power switch that takes it out', () => {
    const second = source({ capture: IDLE_SECOND_CAPTURE })
    const { container } = render(<SecondInputControls enabled second={second} />)
    const meter = screen.getByTestId('second-input-meter')
    expect(meter.getAttribute('role')).toBe('meter')
    expect(meter.getAttribute('aria-label')).toBe('Second input level')
    expect(resolveInfo(meter)?.text).toContain('Still while the input is off.')
    const power = container.querySelector('[data-testid="device-second-input"] button') as HTMLButtonElement
    fireEvent.click(power)
    expect(second.onOnChange).toHaveBeenCalledWith(false)
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('the level of the second input', () => {
  it('is read, typed and named in dB, and handed on as the factor the browser keeps', async () => {
    const second = source()
    const { container } = render(<SecondInputControls enabled second={second} />)
    await drawn()
    const level = screen.getByTestId('second-input-gain')
    expect(sliderPart(level).getAttribute('aria-valuetext')).toBe('0.0 dB')
    expect(level.hasAttribute('data-usual')).toBe(true)
    await types(level, '-6')
    expect(second.onGainChange).toHaveBeenLastCalledWith(faderDbToLevel(-6))
    // Twice as loud is the most it takes.
    fireEvent.keyDown(sliderPart(level), { key: 'End' })
    expect(second.onGainChange).toHaveBeenLastCalledWith(SECOND_INPUT_GAIN_MAX)
    expect(resolveInfo(level)?.text).toContain('in dB')
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('the second input as a voice over', () => {
  it('has a cell that sends it past the effects, and says which way it goes', () => {
    const through = source()
    const { container, rerender } = render(<SecondInputControls enabled second={through} />)
    const cell = screen.getByTestId('second-input-voice-over')
    expect(cell.textContent).toBe('Voice over')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(screen.getByTestId('second-input-route').textContent).toBe('Through this channel')
    expect(resolveInfo(cell)?.text).toContain('past the master’s reverb')
    expect(resolveInfo(cell)?.text).toContain('into the master’s limiter alone')
    fireEvent.click(cell)
    expect(through.onVoiceOverChange).toHaveBeenCalledWith(true)

    const past = source({ voiceOver: true })
    rerender(<SecondInputControls enabled second={past} />)
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('second-input-route').textContent).toBe('Dry, into the limiter')
    // Its Level is then the only thing that sets how loud it is.
    expect(resolveInfo(screen.getByTestId('second-input-gain'))?.text).toContain('How loud the voice over is over the music')
    fireEvent.click(cell)
    expect(past.onVoiceOverChange).toHaveBeenCalledWith(false)
    expect(undescribedControls(container)).toEqual([])
  })

  it('cannot be pressed before audio has started', () => {
    render(<SecondInputControls enabled={false} second={source()} />)
    expect((screen.getByTestId('second-input-voice-over') as HTMLButtonElement).disabled).toBe(true)
  })
})

describe('Second input, the tick on the first input’s panel', () => {
  function renderFirst(second: SecondInputSource | undefined) {
    return render(
      <LiveInputControls
        enabled
        input={{ enabled: true, busy: false, error: null, monitor: true, level: 1, pan: 0, deviceLabel: 'USB microphone', trackLatencySec: null }}
        latency={null}
        measurement={null}
        measuring={false}
        measureError={null}
        onInputEnabledChange={vi.fn()}
        onMonitorChange={vi.fn()}
        onLevelChange={vi.fn()}
        onPanChange={vi.fn()}
        onMeasure={vi.fn()}
        source={{
          devices: DEVICES,
          deviceId: 'usb-mic',
          onDeviceChange: vi.fn(),
          mode: 'stereo',
          onModeChange: vi.fn(),
          channelCount: 2,
          recordWet: true,
          onRecordWetChange: vi.fn(),
          layerFadeDb: 0,
          onLayerFadeChange: vi.fn(),
          compensation: { sec: 0.02, source: 'estimated' },
          readLevel: () => 0,
        }}
        second={second}
      />,
    )
  }

  it('switches a second device on and off, and says which it is', () => {
    const off = source({ on: false })
    const { container, unmount } = renderFirst(off)
    const cell = screen.getByTestId('live-input-second')
    expect(cell.getAttribute('aria-pressed')).toBe('false')
    expect(resolveInfo(cell)?.title).toBe('Second input')
    fireEvent.click(cell)
    expect(off.onOnChange).toHaveBeenCalledWith(true)
    expect(undescribedControls(container)).toEqual([])
    unmount()

    const on = source({ on: true })
    renderFirst(on)
    const pressed = screen.getByTestId('live-input-second')
    expect(pressed.getAttribute('aria-pressed')).toBe('true')
    expect(resolveInfo(pressed)?.title).toBe('Second input: on')
    fireEvent.click(pressed)
    expect(on.onOnChange).toHaveBeenCalledWith(false)
  })

  it('is not there where a second device cannot be had', () => {
    renderFirst(undefined)
    expect(screen.queryByTestId('live-input-second')).toBeNull()
  })
})

describe('the second input in the settings', () => {
  function audio(second: NonNullable<AudioSettings['input']['second']>): AudioSettings {
    return {
      output: {
        supported: true,
        devices: [],
        systemLabel: null,
        deviceId: null,
        deviceLabel: null,
        missing: false,
        activeLabel: null,
        namesHidden: false,
        resampledFromHz: null,
        error: null,
        onDeviceChange: vi.fn(),
        onShowNames: vi.fn(),
      },
      input: { devices: DEVICES, deviceId: 'usb-mic', onDeviceChange: vi.fn(), second },
      buffer: 'min',
      runningBuffer: 'min',
      onBufferChange: vi.fn(),
      latency: null,
      onRestart: vi.fn(),
    }
  }

  it('is off, any other device, or one by name, and never the first input’s own', () => {
    const onChange = vi.fn()
    const { container } = render(<AudioRows audio={audio({ on: false, deviceId: null, firstDeviceId: 'usb-mic', onChange })} />)
    const select = screen.getByTestId('audio-second-input-select') as HTMLSelectElement
    expect([...select.options].map((option) => option.textContent)).toEqual([
      'Off',
      'Any other device',
      'Audio interface',
      'Built-in microphone',
    ])
    expect(select.value).toBe('off')
    fireEvent.change(select, { target: { value: 'interface' } })
    expect(onChange).toHaveBeenLastCalledWith({ on: true, deviceId: 'interface' })
    fireEvent.change(select, { target: { value: '' } })
    expect(onChange).toHaveBeenLastCalledWith({ on: true, deviceId: null })
    fireEvent.change(select, { target: { value: 'off' } })
    expect(onChange).toHaveBeenLastCalledWith({ on: false })
    expect(undescribedControls(container)).toEqual([])
  })

  it('shows the device that is picked while it is on', () => {
    render(<AudioRows audio={audio({ on: true, deviceId: 'built-in', firstDeviceId: 'usb-mic', onChange: vi.fn() })} />)
    expect((screen.getByTestId('audio-second-input-select') as HTMLSelectElement).value).toBe('built-in')
  })
})
