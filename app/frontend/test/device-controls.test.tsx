// @vitest-environment jsdom
//
// The device panels render the live-mix React kit (Knob, Fader, DeviceFrame)
// where the app's own `components/daw` primitives used to be. These pin the
// behaviour the page relies on: the control targets' ranges and defaults reach
// the controls, the readouts, keyboard and pointer semantics, the reverb
// bypass gesture and the live-input gating.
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
import ReverbControls, {
  DEFAULT_REVERB_SETTINGS,
  MasterControls,
  REVERB_SETTING_TARGETS,
  reverbSettingsFrom,
  type ReverbSettings,
} from '@/pages/live/reverb-controls'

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
  initial = DEFAULT_REVERB_SETTINGS,
  onChange,
  master = false,
}: {
  enabled?: boolean
  initial?: ReverbSettings
  onChange?: (field: keyof ReverbSettings, value: number) => void
  master?: boolean
}) {
  const [settings, setSettings] = useState(initial)
  const change = (field: keyof ReverbSettings, value: number) => {
    onChange?.(field, value)
    setSettings((previous) => ({ ...previous, [field]: value }))
  }
  return master ? (
    <MasterControls enabled={enabled} settings={settings} onChange={change} />
  ) : (
    <ReverbControls enabled={enabled} settings={settings} onChange={change} />
  )
}

function drag(target: HTMLElement, from: { x: number; y: number }, to: { x: number; y: number }) {
  fireEvent.pointerDown(target, { pointerId: 1, button: 0, clientX: from.x, clientY: from.y })
  fireEvent.pointerMove(target, { pointerId: 1, clientX: to.x, clientY: to.y })
  fireEvent.pointerUp(target, { pointerId: 1, clientX: to.x, clientY: to.y })
}

describe('ReverbControls (kit Knob + DeviceFrame)', () => {
  it('renders one knob per reverb target with its range, default and readout', () => {
    render(<Harness />)
    for (const field of ['mix', 'decay', 'damping', 'predelayMs'] as const) {
      const spec = liveControl(REVERB_SETTING_TARGETS[field])
      const knob = slider(`reverb-${field}`)
      expect(knob.getAttribute('aria-label')).toBe(spec.label)
      expect(Number(knob.getAttribute('aria-valuemin'))).toBe(spec.min)
      expect(Number(knob.getAttribute('aria-valuemax'))).toBe(spec.max)
      expect(Number(knob.getAttribute('aria-valuenow'))).toBe(spec.default)
    }
    expect(screen.getByTestId('reverb-mix').textContent).toBe('Mix0.35')
    expect(screen.getByTestId('reverb-predelayMs').textContent).toBe('Predelay20 ms')
    expect(screen.getByTestId('device-reverb').getAttribute('data-powered')).toBe('true')
  })

  it('steps with the arrow keys by the knob step, tenth-steps with Shift, jumps with Home/End/PageUp', () => {
    const onChange = vi.fn()
    render(<Harness onChange={onChange} />)
    const mix = slider('reverb-mix')

    fireEvent.keyDown(mix, { key: 'ArrowUp' })
    expect(onChange).toHaveBeenLastCalledWith('mix', 0.36)
    fireEvent.keyDown(mix, { key: 'ArrowLeft' })
    expect(onChange).toHaveBeenLastCalledWith('mix', 0.35)
    fireEvent.keyDown(mix, { key: 'ArrowRight', shiftKey: true })
    expect(onChange).toHaveBeenLastCalledWith('mix', 0.351)
    fireEvent.keyDown(mix, { key: 'PageUp' })
    expect(onChange).toHaveBeenLastCalledWith('mix', 0.45)
    fireEvent.keyDown(mix, { key: 'End' })
    expect(onChange).toHaveBeenLastCalledWith('mix', 1)
    fireEvent.keyDown(mix, { key: 'Home' })
    expect(onChange).toHaveBeenLastCalledWith('mix', 0)
    expect(valueOf('reverb-mix')).toBe(0)

    // Space and letters belong to the page (transport, synth keys).
    onChange.mockClear()
    fireEvent.keyDown(mix, { key: ' ' })
    fireEvent.keyDown(mix, { key: 'a' })
    expect(onChange).not.toHaveBeenCalled()
  })

  it('does not let a stepping key reach the page-level shortcuts', () => {
    const outer = vi.fn()
    render(<Harness />)
    document.addEventListener('keydown', outer)
    try {
      fireEvent.keyDown(slider('reverb-decay'), { key: 'Home' })
      expect(outer).not.toHaveBeenCalled()
      fireEvent.keyDown(slider('reverb-decay'), { key: ' ' })
      expect(outer).toHaveBeenCalledTimes(1)
    } finally {
      document.removeEventListener('keydown', outer)
    }
  })

  it('drags up to raise, accumulates fine (Shift) travel, and double-clicks back to the default', () => {
    const onChange = vi.fn()
    render(<Harness onChange={onChange} />)
    const damping = slider('reverb-damping')

    drag(damping, { x: 20, y: 100 }, { x: 20, y: 45 })
    const raised = valueOf('reverb-damping')
    expect(raised).toBeGreaterThan(0.3)
    expect(raised).toBeCloseTo(0.3 + 0.99 * (55 / 110), 1)
    expect(onChange).toHaveBeenLastCalledWith('damping', raised)

    // Ten 1 px fine moves land where one 10 px fine move does.
    fireEvent.pointerDown(damping, { pointerId: 2, button: 0, clientX: 20, clientY: 100 })
    for (let step = 1; step <= 10; step++) {
      fireEvent.pointerMove(damping, { pointerId: 2, clientX: 20, clientY: 100 - step, shiftKey: true })
    }
    fireEvent.pointerUp(damping, { pointerId: 2 })
    const fine = valueOf('reverb-damping')
    expect(fine).toBeGreaterThan(raised)
    expect(fine - raised).toBeLessThan(0.05)

    fireEvent.doubleClick(damping)
    expect(valueOf('reverb-damping')).toBe(0.3)
    expect(onChange).toHaveBeenLastCalledWith('damping', 0.3)
  })

  it('gives the piece its own mix back when the browser takes a press that had turned the knob', () => {
    const onChange = vi.fn()
    // Left between two of the knob's steps by another writer: a mapped controller, the agent, a piece opened.
    render(<Harness initial={{ ...DEFAULT_REVERB_SETTINGS, mix: 0.3333 }} onChange={onChange} />)
    const mix = slider('reverb-mix')
    expect(valueOf('reverb-mix')).toBe(0.33)

    fireEvent.pointerDown(mix, { pointerId: 1, button: 0, clientX: 20, clientY: 100 })
    fireEvent.pointerMove(mix, { pointerId: 1, clientX: 20, clientY: 98 })
    expect(onChange).toHaveBeenLastCalledWith('mix', 0.35)
    fireEvent.pointerCancel(mix, { pointerId: 1 })
    // Nothing was meant for the knob: the piece holds what it held, not that rounded to a step.
    expect(onChange).toHaveBeenLastCalledWith('mix', 0.3333)
    expect(valueOf('reverb-mix')).toBe(0.33)
  })

  it('ignores every input while audio has not started', () => {
    const onChange = vi.fn()
    render(<Harness enabled={false} onChange={onChange} />)
    const mix = slider('reverb-mix')
    expect(mix.disabled).toBe(true)
    fireEvent.keyDown(mix, { key: 'ArrowUp' })
    drag(mix, { x: 0, y: 100 }, { x: 0, y: 0 })
    fireEvent.doubleClick(mix)
    expect(onChange).not.toHaveBeenCalled()
    expect((screen.getByTestId('device-reverb-power') as HTMLButtonElement).disabled).toBe(true)
  })

  it('bypass drives the mix to 0, locks the knobs, and power-on restores the remembered mix', () => {
    const onChange = vi.fn()
    render(<Harness initial={{ ...DEFAULT_REVERB_SETTINGS, mix: 0.6 }} onChange={onChange} />)
    const power = screen.getByTestId('device-reverb-power')
    expect(power).toHaveProperty('ariaChecked', 'true')

    fireEvent.click(power)
    expect(onChange).toHaveBeenLastCalledWith('mix', 0)
    expect(screen.getByTestId('device-reverb').getAttribute('data-powered')).toBe('false')
    expect(slider('reverb-mix').disabled).toBe(true)
    expect(slider('reverb-decay').disabled).toBe(true)
    expect(valueOf('reverb-mix')).toBe(0)

    fireEvent.click(power)
    expect(onChange).toHaveBeenLastCalledWith('mix', 0.6)
    expect(slider('reverb-mix').disabled).toBe(false)
    expect(valueOf('reverb-mix')).toBe(0.6)
  })

  it('is on again when the mix comes back from somewhere else: an undo, a mapped knob, another piece', () => {
    const { rerender } = render(
      <ReverbControls enabled settings={{ ...DEFAULT_REVERB_SETTINGS, mix: 0.6 }} onChange={() => {}} />,
    )
    const show = (mix: number, onChange = vi.fn()) => {
      rerender(<ReverbControls enabled settings={{ ...DEFAULT_REVERB_SETTINGS, mix }} onChange={onChange} />)
      return onChange
    }
    fireEvent.click(screen.getByTestId('device-reverb-power'))
    show(0)
    expect(screen.getByTestId('device-reverb').getAttribute('data-powered')).toBe('false')
    expect(slider('reverb-mix').disabled).toBe(true)

    // The switch-off is undone: the reverb is in the mix, so it shows as on and its knobs turn.
    show(0.6)
    expect(screen.getByTestId('device-reverb').getAttribute('data-powered')).toBe('true')
    expect(slider('reverb-mix').disabled).toBe(false)
    expect(slider('reverb-decay').disabled).toBe(false)

    // A mix turned down to nothing by its knob is not a reverb switched off.
    show(0)
    expect(screen.getByTestId('device-reverb').getAttribute('data-powered')).toBe('true')
    expect(slider('reverb-mix').disabled).toBe(false)

    // Off and on again remembers the mix it has now, not the one from before.
    const onChange = show(0.4)
    fireEvent.click(screen.getByTestId('device-reverb-power'))
    expect(onChange).toHaveBeenLastCalledWith('mix', 0)
    show(0, onChange)
    fireEvent.click(screen.getByTestId('device-reverb-power'))
    expect(onChange).toHaveBeenLastCalledWith('mix', 0.4)
  })

  it('says in the info view what every control does, on, bypassed and before audio has started', () => {
    const { container } = render(<Harness />)
    expect(undescribedControls(container)).toEqual([])
    // Bypassed: the knobs are locked, and still say what they are.
    fireEvent.click(screen.getByTestId('device-reverb-power'))
    expect(slider('reverb-mix').disabled).toBe(true)
    expect(undescribedControls(container)).toEqual([])
    cleanup()

    const idle = render(<Harness enabled={false} />)
    expect(undescribedControls(idle.container)).toEqual([])
  })
})

describe('MasterControls (kit Fader)', () => {
  it('is a horizontal fader over the master.gain target that steps and drags along its axis', () => {
    const onChange = vi.fn()
    render(<Harness master onChange={onChange} />)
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

  it('says in the info view what every control does, with audio and before it has started', () => {
    const { container } = render(<Harness master />)
    expect(undescribedControls(container)).toEqual([])
    cleanup()

    const idle = render(<Harness master enabled={false} />)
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
    expect(screen.getByTestId('live-input-level').textContent).toBe('Level1.00')
    expect(screen.getByTestId('live-input-pan').textContent).toBe('Pan0')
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

describe('reverbSettingsFrom', () => {
  it('projects the control values the page keeps onto the panel settings', () => {
    const values = { ...defaultLiveControls(), 'reverb.mix': 0.5, 'master.gain': 1.2 }
    expect(reverbSettingsFrom(values)).toEqual({ ...DEFAULT_REVERB_SETTINGS, mix: 0.5, masterGain: 1.2 })
  })
})
