// @vitest-environment jsdom
//
// The device panels render the live-mix React kit (Knob, Fader, DeviceFrame)
// where the app's own `components/daw` primitives used to be. These pin the
// behaviour the page relies on: the control targets' ranges and defaults reach
// the controls, the readouts, keyboard and pointer semantics, and the
// live-input gating. The master's reverb has no panel here: it is an effect of
// the master's chain, drawn by the kit like any other (`device-strip.test.tsx`).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, type RenderResult } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { defaultLiveControls, liveControl } from '@/audio/live-controls'
import LiveInputControls, {
  type LiveInputSource,
  type LiveInputState,
} from '@/pages/live/live-input-controls'
import MasterControls, {
  DEFAULT_MASTER_SETTINGS,
  MASTER_SETTING_TARGETS,
  masterSettingsFrom,
  type MasterSettings,
} from '@/pages/live/master-controls'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

const slider = (testId: string): HTMLButtonElement =>
  screen.getByTestId(testId).querySelector<HTMLButtonElement>('[role="slider"]')!

const valueOf = (testId: string): number => Number(slider(testId).getAttribute('aria-valuenow'))

/**
 * The page feeds every `onChange` back into the settings it renders (the
 * `changeControl` path), so the controls are controlled; mirror that here.
 */
function Harness({
  enabled = true,
  initial = DEFAULT_MASTER_SETTINGS,
  onChange,
}: {
  enabled?: boolean
  initial?: MasterSettings
  onChange?: (field: keyof MasterSettings, value: number) => void
}) {
  const [settings, setSettings] = useState(initial)
  const change = (field: keyof MasterSettings, value: number) => {
    onChange?.(field, value)
    setSettings((previous) => ({ ...previous, [field]: value }))
  }
  return <MasterControls enabled={enabled} settings={settings} onChange={change} />
}

function drag(target: HTMLElement, from: { x: number; y: number }, to: { x: number; y: number }) {
  fireEvent.pointerDown(target, { pointerId: 1, button: 0, clientX: from.x, clientY: from.y })
  fireEvent.pointerMove(target, { pointerId: 1, clientX: to.x, clientY: to.y })
  fireEvent.pointerUp(target, { pointerId: 1, clientX: to.x, clientY: to.y })
}

describe('MasterControls (kit Fader)', () => {
  it('is a horizontal fader over the master.gain target that steps and drags along its axis', () => {
    const onChange = vi.fn()
    render(<Harness onChange={onChange} />)
    const spec = liveControl('master.gain')
    const fader = slider('master-gain')
    expect(fader.getAttribute('aria-orientation')).toBe('horizontal')
    expect(fader.getAttribute('aria-label')).toBe(spec.label)
    expect(Number(fader.getAttribute('aria-valuemax'))).toBe(spec.max)
    expect(valueOf('master-gain')).toBe(spec.default)
    expect(screen.getByTestId('master-gain').textContent).toBe('Gain0.80')

    fireEvent.keyDown(fader, { key: 'ArrowRight' })
    expect(onChange).toHaveBeenLastCalledWith('masterGain', 0.81)
    fireEvent.keyDown(fader, { key: 'ArrowDown' })
    expect(onChange).toHaveBeenLastCalledWith('masterGain', 0.8)

    // 140 px of horizontal travel spans the range; a vertical move does nothing.
    drag(fader, { x: 100, y: 10 }, { x: 135, y: 10 })
    const dragged = valueOf('master-gain')
    expect(dragged).toBeCloseTo(0.8 + spec.max * (35 / 140), 1)
    expect(onChange).toHaveBeenLastCalledWith('masterGain', dragged)
    drag(fader, { x: 100, y: 10 }, { x: 100, y: 60 })
    expect(valueOf('master-gain')).toBe(dragged)

    fireEvent.doubleClick(fader)
    expect(valueOf('master-gain')).toBe(0.8)
  })

  it('tenth-steps with Shift and jumps with Home, End and PageUp, and leaves Space and the letters to the page', () => {
    const onChange = vi.fn()
    const outer = vi.fn()
    render(<Harness onChange={onChange} />)
    const spec = liveControl('master.gain')
    const fader = slider('master-gain')

    fireEvent.keyDown(fader, { key: 'ArrowRight', shiftKey: true })
    expect(onChange).toHaveBeenLastCalledWith('masterGain', 0.801)
    fireEvent.keyDown(fader, { key: 'End' })
    expect(onChange).toHaveBeenLastCalledWith('masterGain', spec.max)
    fireEvent.keyDown(fader, { key: 'Home' })
    expect(onChange).toHaveBeenLastCalledWith('masterGain', spec.min)
    expect(valueOf('master-gain')).toBe(spec.min)
    fireEvent.keyDown(fader, { key: 'PageUp' })
    expect(valueOf('master-gain')).toBeGreaterThan(spec.min)

    // Space and letters belong to the page (transport, synth keys), and a stepping key does not reach its shortcuts.
    onChange.mockClear()
    document.addEventListener('keydown', outer)
    try {
      fireEvent.keyDown(fader, { key: 'Home' })
      expect(outer).not.toHaveBeenCalled()
      fireEvent.keyDown(fader, { key: ' ' })
      fireEvent.keyDown(fader, { key: 'a' })
      expect(outer).toHaveBeenCalledTimes(2)
    } finally {
      document.removeEventListener('keydown', outer)
    }
    expect(onChange).toHaveBeenCalledTimes(1)
    expect(onChange).toHaveBeenLastCalledWith('masterGain', spec.min)
  })

  it('gives the piece its own level back when the browser takes a press that had moved the fader', () => {
    const onChange = vi.fn()
    // Left between two of the fader's steps by another writer: a mapped controller, the agent, a piece opened.
    render(<Harness initial={{ masterGain: 0.8333 }} onChange={onChange} />)
    const fader = slider('master-gain')
    expect(valueOf('master-gain')).toBe(0.83)

    fireEvent.pointerDown(fader, { pointerId: 1, button: 0, clientX: 100, clientY: 10 })
    fireEvent.pointerMove(fader, { pointerId: 1, clientX: 107, clientY: 10 })
    expect(onChange).toHaveBeenCalled()
    expect(onChange.mock.lastCall![1]).toBeGreaterThan(0.8333)
    fireEvent.pointerCancel(fader, { pointerId: 1 })
    // Nothing was meant for the fader: the piece holds what it held, not that rounded to a step.
    expect(onChange).toHaveBeenLastCalledWith('masterGain', 0.8333)
    expect(valueOf('master-gain')).toBe(0.83)
  })

  it('ignores every input while audio has not started', () => {
    const onChange = vi.fn()
    render(<Harness enabled={false} onChange={onChange} />)
    const fader = slider('master-gain')
    expect(fader.disabled).toBe(true)
    fireEvent.keyDown(fader, { key: 'ArrowUp' })
    drag(fader, { x: 100, y: 10 }, { x: 135, y: 10 })
    fireEvent.doubleClick(fader)
    expect(onChange).not.toHaveBeenCalled()
  })

  it('says in the info view what every control does, with audio and before it has started', () => {
    const { container } = render(<Harness />)
    expect(undescribedControls(container)).toEqual([])
    cleanup()

    const idle = render(<Harness enabled={false} />)
    expect(undescribedControls(idle.container)).toEqual([])
  })
})

describe('LiveInputControls (kit Knob + DeviceFrame)', () => {
  const idle: LiveInputState = {
    enabled: false,
    busy: false,
    error: null,
    monitor: true,
    level: 1,
    pan: 0,
    deviceLabel: null,
    trackLatencySec: null,
  }

  function renderInput(input: Partial<LiveInputState>, handlers: Record<string, ReturnType<typeof vi.fn>> = {}): RenderResult {
    return render(
      <LiveInputControls
        enabled
        input={{ ...idle, ...input }}
        latency={null}
        measurement={null}
        measuring={false}
        measureError={null}
        onInputEnabledChange={handlers.onInputEnabledChange ?? vi.fn()}
        onMonitorChange={vi.fn()}
        onLevelChange={handlers.onLevelChange ?? vi.fn()}
        onPanChange={handlers.onPanChange ?? vi.fn()}
        onMeasure={vi.fn()}
      />,
    )
  }

  it('keeps level and pan locked until the input is on, and the power switch enables it', () => {
    const onInputEnabledChange = vi.fn()
    renderInput({}, { onInputEnabledChange })
    expect(slider('live-input-level').disabled).toBe(true)
    expect(slider('live-input-pan').disabled).toBe(true)
    expect(screen.getByTestId('device-live-input').getAttribute('data-powered')).toBe('false')
    fireEvent.click(screen.getByTestId('device-live-input-power'))
    expect(onInputEnabledChange).toHaveBeenCalledWith(true)
  })

  it('exposes level and pan with the control targets and a centred bipolar pan readout', () => {
    const onLevelChange = vi.fn()
    const onPanChange = vi.fn()
    renderInput({ enabled: true, deviceLabel: 'USB Interface' }, { onLevelChange, onPanChange })
    const level = liveControl('input.level')
    const pan = liveControl('input.pan')
    expect(Number(slider('live-input-level').getAttribute('aria-valuemax'))).toBe(level.max)
    expect(Number(slider('live-input-pan').getAttribute('aria-valuemin'))).toBe(pan.min)
    expect(screen.getByTestId('live-input-level').textContent).toBe('1.00')
    expect(screen.getByTestId('live-input-pan').textContent).toBe('C')
    fireEvent.keyDown(slider('live-input-level'), { key: 'ArrowDown' })
    expect(onLevelChange).toHaveBeenLastCalledWith(0.99)
    fireEvent.keyDown(slider('live-input-pan'), { key: 'ArrowUp' })
    expect(onPanChange).toHaveBeenLastCalledWith(0.01)
  })

  it('says in the info view what every control does, with the input off and on', () => {
    const off = renderInput({})
    expect(undescribedControls(off.container)).toEqual([])
    cleanup()

    const on = renderInput({ enabled: true, deviceLabel: 'USB Interface' })
    expect(undescribedControls(on.container)).toEqual([])
    cleanup()

    const asking = renderInput({ busy: true })
    expect(undescribedControls(asking.container)).toEqual([])
  })
})

describe('LiveInputControls monitor, measure and latency readout', () => {
  const on: LiveInputState = {
    enabled: true,
    busy: false,
    error: null,
    monitor: true,
    level: 1,
    pan: 0,
    deviceLabel: 'USB Interface',
    trackLatencySec: 0.004,
  }

  function renderPanel(props: Partial<Parameters<typeof LiveInputControls>[0]> = {}) {
    const onMonitorChange = vi.fn()
    const onMeasure = vi.fn()
    render(
      <LiveInputControls
        enabled
        input={on}
        latency={null}
        measurement={null}
        measuring={false}
        measureError={null}
        onInputEnabledChange={vi.fn()}
        onMonitorChange={onMonitorChange}
        onLevelChange={vi.fn()}
        onPanChange={vi.fn()}
        onMeasure={onMeasure}
        {...props}
      />,
    )
    return { onMonitorChange, onMeasure }
  }

  it('toggles monitoring and starts a measurement once the input is on', () => {
    const { onMonitorChange, onMeasure } = renderPanel()
    const monitor = screen.getByTestId('live-input-monitor') as HTMLButtonElement
    expect(monitor.getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(monitor)
    expect(onMonitorChange).toHaveBeenCalledWith(false)
    fireEvent.click(screen.getByTestId('live-input-measure'))
    expect(onMeasure).toHaveBeenCalledTimes(1)
    expect(screen.getByTestId('live-input-device').textContent).toBe('USB Interface')
  })

  it('locks monitor and measure while the input is off or a measurement runs', () => {
    renderPanel({ input: { ...on, enabled: false, deviceLabel: null } })
    expect((screen.getByTestId('live-input-monitor') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('live-input-measure') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('live-input-device').textContent).toBe('Off')
    cleanup()

    renderPanel({ measuring: true })
    expect((screen.getByTestId('live-input-monitor') as HTMLButtonElement).disabled).toBe(false)
    expect((screen.getByTestId('live-input-measure') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('latency-round-trip').textContent).toBe('measuring…')
  })

  it('reads dashes until the figures are known and shows an error when there is one', () => {
    renderPanel({ input: { ...on, trackLatencySec: null }, measureError: 'No loopback' })
    expect(screen.getByTestId('latency-base').textContent).toBe('—')
    expect(screen.getByTestId('latency-output').textContent).toBe('—')
    expect(screen.getByTestId('latency-input').textContent).toBe('—')
    expect(screen.getByTestId('latency-round-trip').textContent).toBe('not measured')
    expect(screen.getByTestId('live-input-error').textContent).toBe('No loopback')
  })

  it('says in the info view what every control does, with a device to choose and without', () => {
    const panel = () => screen.getByTestId('device-live-input')
    renderPanel()
    expect(undescribedControls(panel())).toEqual([])
    cleanup()

    renderPanel({ measuring: true, measureError: 'No loopback' })
    expect(undescribedControls(panel())).toEqual([])
    cleanup()

    // The page's panel: the device, its channels, how takes are recorded and the tape loop.
    const source: LiveInputSource = {
      devices: [{ id: 'usb', label: 'USB Interface' }],
      deviceId: 'usb',
      onDeviceChange: vi.fn(),
      mode: 'stereo',
      onModeChange: vi.fn(),
      channelCount: 2,
      recordWet: true,
      onRecordWetChange: vi.fn(),
      layerFadeDb: 0,
      onLayerFadeChange: vi.fn(),
      compensation: { sec: 0.0184, source: 'measured' },
      readLevel: () => 0,
    }
    renderPanel({ source })
    expect(screen.getByTestId('live-input-device-select')).toBeTruthy()
    expect(undescribedControls(panel())).toEqual([])
    cleanup()

    // One channel, recorded dry, with the takes placed by an estimate, and the input off.
    renderPanel({
      input: { ...on, enabled: false, deviceLabel: null },
      source: {
        ...source,
        channelCount: 1,
        recordWet: false,
        layerFadeDb: 3,
        compensation: { sec: 0.03, source: 'estimated' },
      },
    })
    expect((screen.getByTestId('live-input-mode-left') as HTMLButtonElement).disabled).toBe(true)
    expect(undescribedControls(panel())).toEqual([])
  })
})

describe('masterSettingsFrom', () => {
  it('projects the control values the page keeps onto the panel settings', () => {
    const values = { ...defaultLiveControls(), 'reverb.mix': 0.5, 'master.gain': 1.2 }
    // The reverb's knobs are not the panel's: they are on the plate's own box in the chain.
    expect(masterSettingsFrom(values)).toEqual({ masterGain: 1.2 })
    expect(masterSettingsFrom(defaultLiveControls())).toEqual(DEFAULT_MASTER_SETTINGS)
  })

  it('names the control each setting is, with the fader’s default the control’s own', () => {
    expect(MASTER_SETTING_TARGETS).toEqual({ masterGain: 'master.gain' })
    expect(DEFAULT_MASTER_SETTINGS).toEqual({ masterGain: liveControl('master.gain').default })
  })
})
