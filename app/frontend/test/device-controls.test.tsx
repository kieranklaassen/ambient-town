// @vitest-environment jsdom
//
// The device panels stand in the live-mix kit's frame (`DeviceFrame`), and
// their numbers are the sliders of Pro UI (`app/frontend/pro`). These pin the
// behaviour the page relies on: the control targets' ranges and defaults reach
// the controls, the readouts, keyboard and pointer semantics, and the
// live-input gating. The master's reverb has no panel here: it is an effect of
// the master's chain, drawn by the kit like any other (`device-strip.test.tsx`).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { faderDbToLevel, FADER_MIN_DB } from '@kieranklaassen/live-mix/react'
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
import { doubleClicks, drawn, handSets, pulls, sliderPart, types } from './pro-hand'

afterEach(cleanup)

const slider = (testId: string): HTMLElement => sliderPart(screen.getByTestId(testId))

const valueOf = (testId: string): number => Number(slider(testId).getAttribute('aria-valuenow'))

/** What is written beside the slider: its name where it draws one, and its value. */
const reading = (testId: string): string => screen.getByTestId(testId).shadowRoot!.textContent!.trim()

/** A key on the slider, and the element drawn again after it. */
async function keys(testId: string, key: string, more: { shiftKey?: boolean } = {}): Promise<void> {
  fireEvent.keyDown(slider(testId), { key, ...more })
  await drawn()
}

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

describe('MasterControls', () => {
  it('is a slider over the master.gain target in dB, that goes by its step under a key, and back to its usual value', async () => {
    const onChange = vi.fn()
    render(<Harness onChange={onChange} />)
    await drawn()
    const spec = liveControl('master.gain')
    const fader = slider('master-gain')
    expect(fader.getAttribute('aria-label')).toBe(spec.label)
    expect(Number(fader.getAttribute('aria-valuemin'))).toBe(FADER_MIN_DB)
    expect(Number(fader.getAttribute('aria-valuemax'))).toBe(3.5)
    // The piece keeps the factor; what is read is the figure of the Master's strip.
    expect(spec.default).toBe(0.8)
    expect(valueOf('master-gain')).toBe(-1.9)
    expect(reading('master-gain')).toBe('Gain−1.9 dB')

    await keys('master-gain', 'ArrowRight')
    expect(onChange).toHaveBeenLastCalledWith('masterGain', faderDbToLevel(-1.6))
    // Back at the figure it stood at, it is the level that was there and not that figure turned into one.
    await keys('master-gain', 'ArrowDown')
    expect(onChange).toHaveBeenLastCalledWith('masterGain', 0.8)

    await handSets(screen.getByTestId('master-gain'), 1.5)
    expect(onChange).toHaveBeenLastCalledWith('masterGain', faderDbToLevel(1.5))
    expect(reading('master-gain')).toBe('Gain+1.5 dB')

    await doubleClicks(screen.getByTestId('master-gain'))
    expect(onChange).toHaveBeenLastCalledWith('masterGain', 0.8)
    expect(valueOf('master-gain')).toBe(-1.9)
  })

  it('goes by finer steps with Shift, jumps with Home, End and PageUp, and leaves Space and the letters to the page', async () => {
    const onChange = vi.fn()
    const outer = vi.fn()
    render(<Harness onChange={onChange} />)
    await drawn()
    const spec = liveControl('master.gain')

    // Each step is one, though the figure is read to a tenth: ten of them go somewhere.
    for (let step = 1; step <= 10; step++) await keys('master-gain', 'ArrowRight', { shiftKey: true })
    expect(new Set(onChange.mock.calls.map(([, level]) => level)).size).toBe(10)
    expect(valueOf('master-gain')).toBeGreaterThan(-1.8)
    expect(valueOf('master-gain')).toBeLessThan(-1.4)
    // The two ends are the target's own to the last digit, and the lower one is silence.
    await keys('master-gain', 'End')
    expect(onChange).toHaveBeenLastCalledWith('masterGain', spec.max)
    await keys('master-gain', 'Home')
    expect(onChange).toHaveBeenLastCalledWith('masterGain', spec.min)
    expect(reading('master-gain')).toBe('Gain−∞ dB')
    await keys('master-gain', 'PageUp')
    expect(valueOf('master-gain')).toBeGreaterThan(FADER_MIN_DB)

    // Space and letters belong to the page (transport, synth keys), and a stepping key does not reach its shortcuts.
    onChange.mockClear()
    document.addEventListener('keydown', outer)
    try {
      await keys('master-gain', 'Home')
      expect(outer).not.toHaveBeenCalled()
      await keys('master-gain', ' ')
      await keys('master-gain', 'a')
      expect(outer).toHaveBeenCalledTimes(2)
    } finally {
      document.removeEventListener('keydown', outer)
    }
    expect(onChange).toHaveBeenCalledTimes(1)
    expect(onChange).toHaveBeenLastCalledWith('masterGain', spec.min)
  })

  it('gives the piece its own level back when the browser takes a press that had moved the slider', async () => {
    const onChange = vi.fn()
    // Left between two of the slider's steps by another writer: a mapped controller, the agent, a piece opened.
    render(<Harness initial={{ masterGain: 0.8333 }} onChange={onChange} />)
    await drawn()
    expect(reading('master-gain')).toBe('Gain−1.6 dB')

    pulls(screen.getByTestId('master-gain'), { x: 20 })
    await drawn()
    expect(onChange).toHaveBeenCalled()
    expect(onChange.mock.lastCall![1]).toBeGreaterThan(0.8333)
    fireEvent.pointerCancel(window, { pointerId: 1 })
    await drawn()
    // Nothing was meant for the slider: the piece holds what it held, not that rounded to a step.
    expect(onChange).toHaveBeenLastCalledWith('masterGain', 0.8333)
    expect(reading('master-gain')).toBe('Gain−1.6 dB')
  })

  it('reads a number that is typed as dB, and says so quietly only at its usual level', async () => {
    const onChange = vi.fn()
    render(<Harness onChange={onChange} />)
    await drawn()
    const gain = screen.getByTestId('master-gain')
    expect(gain.hasAttribute('data-usual')).toBe(true)
    await types(gain, '-6')
    expect(onChange).toHaveBeenLastCalledWith('masterGain', faderDbToLevel(-6))
    expect(reading('master-gain')).toBe('Gain−6.0 dB')
    expect(gain.hasAttribute('data-usual')).toBe(false)
    await types(gain, '+2 dB')
    expect(onChange).toHaveBeenLastCalledWith('masterGain', faderDbToLevel(2))
    // Over the most the piece takes, it is that.
    await types(gain, '9')
    expect(onChange).toHaveBeenLastCalledWith('masterGain', liveControl('master.gain').max)
  })

  it('ignores every input while audio has not started', async () => {
    const onChange = vi.fn()
    render(<Harness enabled={false} onChange={onChange} />)
    await drawn()
    const fader = slider('master-gain')
    expect(fader.getAttribute('aria-disabled')).toBe('true')
    await keys('master-gain', 'ArrowUp')
    pulls(screen.getByTestId('master-gain'), { x: 20 })
    fireEvent.pointerUp(window, { pointerId: 1 })
    await doubleClicks(screen.getByTestId('master-gain'))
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

describe('LiveInputControls', () => {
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

  it('keeps level and pan locked until the input is on, and the power switch enables it', async () => {
    const onInputEnabledChange = vi.fn()
    renderInput({}, { onInputEnabledChange })
    await drawn()
    expect(slider('live-input-level').getAttribute('aria-disabled')).toBe('true')
    expect(slider('live-input-pan').getAttribute('aria-disabled')).toBe('true')
    expect(screen.getByTestId('device-live-input').getAttribute('data-powered')).toBe('false')
    fireEvent.click(screen.getByTestId('device-live-input-power'))
    expect(onInputEnabledChange).toHaveBeenCalledWith(true)
  })

  it('exposes level and pan with the control targets and a centred bipolar pan readout', async () => {
    const onLevelChange = vi.fn()
    const onPanChange = vi.fn()
    renderInput({ enabled: true, deviceLabel: 'USB Interface', level: 1 }, { onLevelChange, onPanChange })
    await drawn()
    const level = liveControl('input.level')
    const pan = liveControl('input.pan')
    expect(Number(slider('live-input-level').getAttribute('aria-valuemax'))).toBe(3.5)
    expect(Number(slider('live-input-pan').getAttribute('aria-valuemin'))).toBe(pan.min)
    // Their names stand beside them in the row, so neither draws its own.
    expect(slider('live-input-level').getAttribute('aria-label')).toBe('Level')
    expect(slider('live-input-pan').getAttribute('aria-label')).toBe('Pan')
    // As the Mic strip's fader says it.
    expect(slider('live-input-level').getAttribute('aria-valuetext')).toBe('0.0 dB')
    expect(slider('live-input-pan').getAttribute('aria-valuetext')).toBe('C')
    await keys('live-input-level', 'ArrowDown')
    expect(onLevelChange).toHaveBeenLastCalledWith(faderDbToLevel(-0.3))
    await keys('live-input-level', 'End')
    expect(onLevelChange).toHaveBeenLastCalledWith(level.max)
    await keys('live-input-pan', 'ArrowUp')
    expect(onPanChange).toHaveBeenLastCalledWith(0.01)
  })

  it('writes a pan as so far to the left or the right of fifty', async () => {
    renderInput({ enabled: true, deviceLabel: 'USB Interface', pan: -0.36 })
    await drawn()
    expect(slider('live-input-pan').getAttribute('aria-valuetext')).toBe('L18')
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
