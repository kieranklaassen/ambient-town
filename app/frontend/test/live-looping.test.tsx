// @vitest-environment jsdom
//
// Recording the live input as the page sees it: the input panel's device,
// channel and recording choices, the record button, the Takes list, and the
// hook that turns recorded layers into strokes.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, renderHook, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { EMPTY_PEAKS, type Operation } from '@kieranklaassen/live-mix'
import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { brushTrackName } from '@/audio/arrangement-score'
import type { LiveEngine } from '@/audio/live-engine'
import type { LoopRecordingHandlers } from '@/audio/live-engine'
import { setPlayedLoop } from '@/audio/loop-brace'
import type { RecordedLayer, TakeBridge } from '@/audio/loop-recorder'
import { takeSampleId, takeUrl } from '@/audio/takes'
import type { Arrangement } from '@/pages/live/arrangement'
import LiveInputControls, {
  INPUT_MODE_LABELS,
  METER_FLOOR_DB,
  meterPosition,
  type LiveInputSource,
  type LiveInputState,
} from '@/pages/live/live-input-controls'
import { shortcutLabel } from '@/pages/live/keymap'
import { strokePlace } from '@/pages/live/paint-depth'
import { regionToClip } from '@/pages/live/regions-to-clips'
import SampleBrowser from '@/pages/live/sample-browser'
import { TAKE_ROWS } from '@/pages/live/take-rows'
import { LOOP_LENGTH_SEC, createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'
import { createPlayheadStore } from '@/pages/live/playhead-store'
import Transport, { RECORD_TITLES, type TransportState } from '@/pages/live/transport'
import { inputDevices } from '@/pages/live/use-live-input'
import {
  MIN_TAKE_SEC,
  SILENT_TAKE_PEAK,
  takePeak,
  useLiveRecording,
  worthKeeping,
} from '@/pages/live/use-live-recording'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const RATE = 48000

describe('the input panel: device, channels and how takes are recorded', () => {
  const on: LiveInputState = {
    enabled: true,
    busy: false,
    error: null,
    monitor: true,
    level: 1,
    pan: 0,
    deviceLabel: 'Scarlett 2i2',
    trackLatencySec: 0.004,
  }

  function renderPanel(source: Partial<LiveInputSource> = {}, input: Partial<LiveInputState> = {}) {
    const handlers = {
      onDeviceChange: vi.fn(),
      onModeChange: vi.fn(),
      onRecordWetChange: vi.fn(),
      onLayerFadeChange: vi.fn(),
    }
    render(
      <LiveInputControls
        enabled
        input={{ ...on, ...input }}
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
          devices: [
            { id: 'built-in', label: 'MacBook microphone' },
            { id: 'scarlett', label: 'Scarlett 2i2' },
          ],
          deviceId: 'scarlett',
          mode: 'stereo',
          channelCount: 2,
          recordWet: true,
          layerFadeDb: 0,
          compensation: { sec: 0.0184, source: 'measured' },
          readLevel: () => 0,
          ...handlers,
          ...source,
        }}
      />,
    )
    return handlers
  }

  it('lists the devices with the one in use picked, and hands a choice on', () => {
    const { onDeviceChange } = renderPanel()
    const select = screen.getByTestId('live-input-device-select') as HTMLSelectElement
    expect([...select.options].map((option) => option.textContent)).toEqual([
      'Default input',
      'MacBook microphone',
      'Scarlett 2i2',
    ])
    expect(select.value).toBe('scarlett')
    fireEvent.change(select, { target: { value: 'built-in' } })
    expect(onDeviceChange).toHaveBeenLastCalledWith('built-in')
    fireEvent.change(select, { target: { value: '' } })
    expect(onDeviceChange).toHaveBeenLastCalledWith(null)
  })

  it('keeps a line for the device in use when the browser does not list it', () => {
    renderPanel({ devices: [], deviceId: 'gone' })
    const select = screen.getByTestId('live-input-device-select') as HTMLSelectElement
    expect([...select.options].map((option) => option.textContent)).toEqual([
      'Default input',
      'Scarlett 2i2',
    ])
    expect(select.value).toBe('gone')
  })

  it('offers stereo, mono and each input on its own', () => {
    const { onModeChange } = renderPanel({ mode: 'left' })
    for (const mode of ['stereo', 'mono', 'left', 'right'] as const) {
      const cell = screen.getByTestId(`live-input-mode-${mode}`)
      expect(cell.textContent).toBe(INPUT_MODE_LABELS[mode].label)
      expect(cell.getAttribute('aria-pressed')).toBe(String(mode === 'left'))
    }
    fireEvent.click(screen.getByTestId('live-input-mode-mono'))
    expect(onModeChange).toHaveBeenCalledWith('mono')
  })

  it('says whether takes carry the effects, and flips it', () => {
    const { onRecordWetChange } = renderPanel({ recordWet: false })
    const wet = screen.getByTestId('live-input-record-wet')
    const dry = screen.getByTestId('live-input-record-dry')
    expect([wet.textContent, dry.textContent]).toEqual(['With effects', 'Dry'])
    expect([wet.getAttribute('aria-pressed'), dry.getAttribute('aria-pressed')]).toEqual(['false', 'true'])
    fireEvent.click(wet)
    expect(onRecordWetChange).toHaveBeenLastCalledWith(true)
    fireEvent.click(dry)
    expect(onRecordWetChange).toHaveBeenLastCalledWith(false)
  })

  it('sets how far the layers of a recording sink back each pass', () => {
    const { onLayerFadeChange } = renderPanel({ layerFadeDb: 3 })
    expect(screen.getByTestId('live-input-layer-fade-0').textContent).toBe('Keep')
    expect(screen.getByTestId('live-input-layer-fade-3').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('live-input-layer-fade-0').getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(screen.getByTestId('live-input-layer-fade-6'))
    expect(onLayerFadeChange).toHaveBeenCalledWith(6)
  })

  it('reads out how far takes are moved earlier, and whether that was measured', () => {
    renderPanel()
    const takes = screen.getByTestId('latency-takes')
    expect(Number(takes.getAttribute('data-seconds'))).toBeCloseTo(0.0184, 9)
    expect(takes.getAttribute('data-source')).toBe('measured')
    expect(takes.textContent).toContain('18.4')
  })

  it('says the timing in words along the foot, and every figure in the info view of the line', () => {
    renderPanel({ compensation: { sec: 0.0219, source: 'estimated' } })
    expect(screen.getByTestId('latency-takes').textContent).toBe('Takes move 21.9 ms earlier, an estimate')
    cleanup()
    renderPanel()
    expect(screen.getByTestId('latency-takes').textContent).toBe('Takes move 18.4 ms earlier, measured')
    // The line shows as many figures as it has room for: the info view has them all.
    expect(resolveInfo(screen.getByTestId('latency-readout'))?.text).toContain(
      'Now: input 4.0 ms, output —, base —, round trip not measured.',
    )
    for (const figure of ['input', 'output', 'base', 'round-trip']) {
      expect(screen.getByTestId(`latency-${figure}`)).toBeTruthy()
    }
  })

  it('says in the head whether the input is on and what it hears, and off what the switch does', () => {
    renderPanel()
    expect(screen.getByTestId('live-input-state').textContent).toBe('On, hearing Scarlett 2i2')
    cleanup()
    renderPanel({}, { enabled: false, deviceLabel: null })
    expect(screen.getByTestId('live-input-state').textContent).toBe('Off. The switch opens the input, and so does Record.')
    expect(screen.getByTestId('live-input-device').textContent).toBe('Off')
  })

  it('stands in groups named for the input, where it goes and what a take keeps, and says what a choice means in its info entry', () => {
    renderPanel({ mode: 'left', layerFadeDb: 3 })
    const group = (name: string) => within(screen.getByRole('group', { name }))
    const means = (testId: string) => resolveInfo(screen.getByTestId(testId))?.text ?? ''
    expect(group('Input').getByTestId('live-input-meter')).toBeTruthy()
    expect(means('live-input-mode-left')).toContain('Takes input 1 alone')
    expect(group('In the mix').getByTestId('live-input-monitor')).toBeTruthy()
    expect(screen.getByRole('group', { name: 'In the mix' }).textContent).toContain('Use headphones')
    expect(group('A take keeps').getByTestId('live-input-record-wet')).toBeTruthy()
    // The unit of the four choices is said once, beside the group's name.
    expect(screen.getByRole('group', { name: 'Earlier layers' }).textContent).toContain('dB a pass')
    expect(means('live-input-layer-fade-3')).toMatch(/3 dB/)
    // One name for it, on the page and in the info view.
    for (const db of [0, 3]) expect(resolveInfo(screen.getByTestId(`live-input-layer-fade-${db}`))?.title).toMatch(/^Earlier layers: /)
  })

  it('stands quietly where nothing was touched, and fills a choice that was made', () => {
    renderPanel()
    for (const id of ['live-input-mode-stereo', 'live-input-record-wet', 'live-input-layer-fade-0']) expect(screen.getByTestId(id).hasAttribute('data-neutral'), id).toBe(true)
    for (const id of ['live-input-mode-left', 'live-input-record-dry', 'live-input-layer-fade-3']) expect(screen.getByTestId(id).hasAttribute('data-neutral'), id).toBe(false)
  })

  it('says at which end its groups go on, where the bar is too low for all of them', () => {
    const height = vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(54)
    const needs = vi.spyOn(HTMLElement.prototype, 'scrollHeight', 'get').mockReturnValue(90)
    try {
      renderPanel()
      const groups = screen.getByTestId('live-input-level').closest<HTMLElement>('.al-input__groups')!
      expect(groups.dataset.cut).toBe('end')
      groups.scrollTop = 36
      fireEvent.scroll(groups)
      expect(groups.dataset.cut).toBe('start')
    } finally {
      height.mockRestore()
      needs.mockRestore()
    }
  })

  it('writes the held peak beside the meter as a number, outside React', () => {
    const frames: FrameRequestCallback[] = []
    vi.stubGlobal('requestAnimationFrame', (frame: FrameRequestCallback) => frames.push(frame))
    vi.stubGlobal('cancelAnimationFrame', () => {})
    try {
      let level = 0.5
      renderPanel({ readLevel: () => level })
      const peak = screen.getByTestId('live-input-meter-peak')
      const mark = screen.getByTestId('live-input-meter').querySelector<HTMLElement>('.al-input-meter__mark')!
      expect(peak.textContent).toBe('−∞ dB')
      frames.shift()?.(1000)
      expect(peak.textContent).toBe('−6.0 dB')
      expect(mark.hidden).toBe(false)
      expect(mark.style.insetInlineStart).toBe('90%')
      // A lower level does not take the held one's place until it has stood two seconds.
      level = 0.1
      frames.shift()?.(1500)
      expect(peak.textContent).toBe('−6.0 dB')
      frames.shift()?.(3200)
      expect(peak.textContent).toBe('−20.0 dB')
    } finally {
      vi.unstubAllGlobals()
    }
  })

  it('shows the meter on a decibel scale', () => {
    expect(meterPosition(0)).toBe(0)
    expect(meterPosition(1)).toBe(1)
    expect(meterPosition(2)).toBe(1)
    expect(meterPosition(10 ** (METER_FLOOR_DB / 20))).toBeCloseTo(0, 9)
    expect(meterPosition(10 ** (METER_FLOOR_DB / 40))).toBeCloseTo(0.5, 9)
    renderPanel()
    expect(screen.getByTestId('live-input-meter').getAttribute('role')).toBe('meter')
  })
})

describe('inputDevices', () => {
  const device = (kind: MediaDeviceKind, deviceId: string, label: string) =>
    ({ kind, deviceId, label }) as MediaDeviceInfo

  it('keeps the audio inputs and numbers the ones the browser will not name yet', () => {
    expect(
      inputDevices([
        device('audiooutput', 'out', 'Speakers'),
        device('audioinput', 'a', 'Scarlett 2i2'),
        device('videoinput', 'cam', 'Camera'),
        device('audioinput', 'b', ''),
        device('audioinput', '', ''),
      ]),
    ).toEqual([
      { id: 'a', label: 'Scarlett 2i2' },
      { id: 'b', label: 'Input 2' },
    ])
  })
})

describe('the record button', () => {
  function renderTransport(props: Partial<Parameters<typeof Transport>[0]> = {}) {
    const onRecordToggle = vi.fn()
    render(
      <Transport
        transport="stopped"
        playhead={createPlayheadStore()}
        loopEnabled
        onTransportChange={vi.fn()}
        onLoopEnabledChange={vi.fn()}
        recording="idle"
        recordEnabled
        onRecordToggle={onRecordToggle}
        {...props}
      />,
    )
    return onRecordToggle
  }

  describe('after a press that could not record', () => {
    const WHY = 'Record needs the live input. No microphone was found. Plug an input in or switch it on, then pick it under Device on the Mic tab.'

    function renderRefused(props: Partial<Parameters<typeof Transport>[0]> = {}) {
      const onShowInput = vi.fn()
      const onRecordErrorDismiss = vi.fn()
      const base = {
        transport: 'playing' as TransportState,
        playhead: createPlayheadStore(),
        loopEnabled: true,
        onTransportChange: vi.fn(),
        onLoopEnabledChange: vi.fn(),
        recording: 'idle' as const,
        recordEnabled: true,
        onRecordToggle: vi.fn(),
        recordFault: 'input' as const,
        onShowInput,
        onRecordErrorDismiss,
      }
      const shell = (extra: Partial<Parameters<typeof Transport>[0]>) => (
        <div data-lm-theme="graphite">
          <div className="al-bar">
            <Transport {...base} recordError={WHY} {...props} {...extra} />
          </div>
          <button type="button" data-testid="elsewhere">
            Elsewhere
          </button>
        </div>
      )
      const view = render(shell({}))
      return { onShowInput, onRecordErrorDismiss, rerender: (extra: Partial<Parameters<typeof Transport>[0]>) => view.rerender(shell(extra)) }
    }

    it('says why under the button, in full, and rings the button', () => {
      renderRefused()
      const record = screen.getByTestId('transport-record') as HTMLButtonElement
      expect(record.hasAttribute('data-refused')).toBe(true)
      expect(record.className).toContain('al-record--refused')
      expect(record.title).toBe(`Recording did not start: ${WHY}`)
      expect(record.getAttribute('data-lm-info')).toContain(WHY)
      const note = screen.getByTestId('record-note')
      expect(note.getAttribute('aria-label')).toBe('Recording did not start')
      const text = screen.getByTestId('record-note-text')
      expect(text.textContent).toBe(WHY)
      expect(text.getAttribute('role')).toBe('alert')
      // The whole reason shows: it wraps, it is not cut to a line.
      expect(text.className).not.toContain('truncate')
    })

    it('takes no focus: the hands are on an instrument', () => {
      renderRefused()
      expect(screen.getByTestId('record-note').contains(document.activeElement)).toBe(false)
    })

    it('goes to the Mic tab from there, and shuts', () => {
      const { onShowInput, onRecordErrorDismiss } = renderRefused()
      const show = screen.getByTestId('record-note-input')
      expect(show.getAttribute('data-lm-info')).toContain('Mic tab')
      fireEvent.click(show)
      expect(onShowInput).toHaveBeenCalledTimes(1)
      expect(screen.queryByTestId('record-note')).toBeNull()
      // Shut is read: the page is told to let the reason go, and nothing stays ringed.
      expect(onRecordErrorDismiss).toHaveBeenCalledTimes(1)
      const record = screen.getByTestId('transport-record') as HTMLButtonElement
      expect(record.hasAttribute('data-refused')).toBe(false)
      expect(record.title).toBe(RECORD_TITLES.idle)
    })

    it('shuts on Close, on Escape from inside it and on a press anywhere else', () => {
      const { rerender, onRecordErrorDismiss } = renderRefused()
      fireEvent.click(screen.getByTestId('record-note-close'))
      expect(screen.queryByTestId('record-note')).toBeNull()
      expect(screen.getByTestId('transport-record').hasAttribute('data-refused')).toBe(false)
      expect(onRecordErrorDismiss).toHaveBeenCalledTimes(1)

      // The next press on Record clears the reason; a second refusal says it again.
      rerender({ recordError: null })
      expect(screen.getByTestId('transport-record').hasAttribute('data-refused')).toBe(false)
      rerender({ recordError: WHY })
      fireEvent.keyDown(screen.getByTestId('record-note-close'), { key: 'Escape' })
      expect(screen.queryByTestId('record-note')).toBeNull()

      rerender({ recordError: null })
      rerender({ recordError: WHY })
      fireEvent.pointerDown(screen.getByTestId('elsewhere'))
      expect(screen.queryByTestId('record-note')).toBeNull()
      expect(onRecordErrorDismiss).toHaveBeenCalledTimes(3)
    })

    it('stays for a press on the record button itself, which is the next try', () => {
      renderRefused()
      fireEvent.pointerDown(screen.getByTestId('transport-record'))
      expect(screen.getByTestId('record-note')).toBeTruthy()
    })

    it('is not there while a take is being recorded, or with nothing to say', () => {
      renderRefused({ recording: 'recording' })
      expect(screen.queryByTestId('record-note')).toBeNull()
      expect(screen.getByTestId('transport-record').hasAttribute('data-refused')).toBe(false)
      cleanup()
      renderRefused({ recordError: null })
      expect(screen.queryByTestId('record-note')).toBeNull()
    })

    it('has only Close where the page has no Mic tab to show', () => {
      renderRefused({ onShowInput: undefined })
      expect(screen.queryByTestId('record-note-input')).toBeNull()
      expect(screen.getByTestId('record-note-close')).toBeTruthy()
    })

    it('says a take was cut short when one did start, and sends nobody to the Mic tab for it', () => {
      const WHY_CUT = 'The take could not be laid on the field.'
      renderRefused({ recordError: WHY_CUT, recordFault: 'take' })
      const record = screen.getByTestId('transport-record') as HTMLButtonElement
      expect(record.title).toBe(`Recording was cut short: ${WHY_CUT}`)
      expect(record.getAttribute('data-lm-info')).toContain('The last take was cut short.')
      expect(screen.getByTestId('record-note').getAttribute('aria-label')).toBe('Recording was cut short')
      expect(screen.queryByTestId('record-note-input')).toBeNull()
    })

    it('says a take did not start without pointing at the input when the input was not the trouble', () => {
      renderRefused({ recordError: 'Recording could not start: the loop is not running.', recordFault: 'start' })
      expect(screen.getByTestId('record-note').getAttribute('aria-label')).toBe('Recording did not start')
      expect(screen.queryByTestId('record-note-input')).toBeNull()
    })
  })

  it('is there when the page records, and toggles the recording', () => {
    const onRecordToggle = renderTransport()
    const record = screen.getByTestId('transport-record') as HTMLButtonElement
    expect(record.getAttribute('data-recording')).toBe('idle')
    expect(record.getAttribute('aria-pressed')).toBe('false')
    expect(record.title).toBe(RECORD_TITLES.idle)
    fireEvent.click(record)
    expect(onRecordToggle).toHaveBeenCalledTimes(1)
  })

  it('lights while a take is being recorded and waits while one starts or finishes', () => {
    renderTransport({ recording: 'recording' })
    const record = screen.getByTestId('transport-record') as HTMLButtonElement
    expect(record.getAttribute('aria-pressed')).toBe('true')
    expect(record.className).toContain('al-record--on')
    expect(record.disabled).toBe(false)
    cleanup()
    for (const recording of ['arming', 'finishing'] as const) {
      renderTransport({ recording })
      expect((screen.getByTestId('transport-record') as HTMLButtonElement).disabled).toBe(true)
      cleanup()
    }
  })

  it('is locked before audio has started, and left out where nothing records', () => {
    renderTransport({ recordEnabled: false })
    expect((screen.getByTestId('transport-record') as HTMLButtonElement).disabled).toBe(true)
    cleanup()
    render(
      <Transport
        transport="stopped"
        playhead={createPlayheadStore()}
        loopEnabled
        onTransportChange={vi.fn()}
        onLoopEnabledChange={vi.fn()}
      />,
    )
    expect(screen.queryByTestId('transport-record')).toBeNull()
  })
})

describe('the Takes list', () => {
  const base = {
    samples: [],
    localSamples: [],
    enabled: true,
    playingSampleId: null,
    onPlay: () => {},
    onStop: () => {},
    brushSampleId: null,
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
  }
  const takes = [1, 2].map((number) => ({
    id: takeSampleId(number),
    name: `Take ${number}`,
    url: takeUrl(takeSampleId(number)),
    durationSec: 32,
  }))

  it('lists the takes under their own tab, each a brush', () => {
    const onPickBrush = vi.fn()
    render(<SampleBrowser {...base} takes={takes} onPickBrush={onPickBrush} />)
    const tab = screen.getByTestId('browser-tab-takes')
    expect(tab.textContent).toBe('Takes 2')
    fireEvent.click(tab)
    const rows = screen.getAllByTestId('sample-row')
    expect(rows.map((row) => row.textContent)).toEqual([
      expect.stringContaining('Take 1'),
      expect.stringContaining('Take 2'),
    ])
    expect(rows[0].textContent).toContain('0:32')
    fireEvent.click(rows[1])
    expect(onPickBrush).toHaveBeenCalledWith(takes[1])
    expect(screen.queryByTestId('sample-upload-form')).toBeNull()
    expect(screen.queryByTestId('takes-not-kept')).toBeNull()
  })

  it('saves a take, and deletes one only once its strokes are off the field', () => {
    const onDeleteTake = vi.fn()
    const onSaveTake = vi.fn()
    const onPickBrush = vi.fn()
    render(
      <SampleBrowser
        {...base}
        takes={takes}
        takesInUse={new Set([takes[0].id])}
        onDeleteTake={onDeleteTake}
        onSaveTake={onSaveTake}
        onPickBrush={onPickBrush}
      />,
    )
    fireEvent.click(screen.getByTestId('browser-tab-takes'))
    const [first, second] = screen.getAllByTestId('sample-row')
    expect((within(first).getByTestId('take-delete') as HTMLButtonElement).disabled).toBe(true)
    fireEvent.click(within(second).getByTestId('take-delete'))
    expect(onDeleteTake).toHaveBeenCalledWith(takes[1])
    fireEvent.click(within(first).getByTestId('take-save'))
    expect(onSaveTake).toHaveBeenCalledWith(takes[0])
    // Neither picks the take as the brush.
    expect(onPickBrush).not.toHaveBeenCalled()
  })

  it('says so when the browser will not keep takes, and has no tab where nothing records', () => {
    const view = render(
      <SampleBrowser {...base} takes={[]} takesPersistent={false} onPickBrush={() => {}} />,
    )
    expect(screen.getByTestId('browser-tab-takes').textContent).toBe('Takes')
    fireEvent.click(screen.getByTestId('browser-tab-takes'))
    expect(screen.getByTestId('takes-not-kept')).toBeTruthy()
    view.unmount()
    render(<SampleBrowser {...base} onPickBrush={() => {}} />)
    expect(screen.queryByTestId('browser-tab-takes')).toBeNull()
  })

  it('names the key that records in the empty list, on the line and in the info view alike', () => {
    render(<SampleBrowser {...base} takes={[]} onPickBrush={() => {}} />)
    fireEvent.click(screen.getByTestId('browser-tab-takes'))
    const line = screen.getByText(/^Nothing recorded yet\./)
    const key = shortcutLabel('transport.record', false)
    expect(key).toBe('F9')
    expect(line.textContent).toContain(`press Record (${key})`)
    // R is another key: it plays the selected stroke backwards.
    expect(resolveInfo(line)!.text).toContain(`press Record (${key})`)
  })
})

describe('worthKeeping', () => {
  const audio = (peak: number, frames = RATE) => {
    const channel = new Float32Array(frames)
    channel[frames >> 1] = -peak
    return { sampleRate: RATE, channels: [new Float32Array(frames), channel] }
  }

  it('reads the loudest sample of either side', () => {
    expect(takePeak(audio(0.25))).toBeCloseTo(0.25, 6)
  })

  it('drops a slip of the button and a take with nothing in it', () => {
    expect(worthKeeping(1, audio(0.5))).toBe(true)
    expect(worthKeeping(MIN_TAKE_SEC / 2, audio(0.5))).toBe(false)
    expect(worthKeeping(1, audio(SILENT_TAKE_PEAK / 2))).toBe(false)
    expect(worthKeeping(1, audio(0))).toBe(false)
  })
})

/** What the depth of the field does to a stroke on these rows, as its clip names it. */
function strokePlaceOf(rows: { row: number; rows: number }) {
  const place = strokePlace(rows, 1)
  return {
    gainDb: place.levelDb,
    pan: place.pan,
    lowpassHz: place.lowpassHz ?? undefined,
    spaceDb: place.spaceDb ?? undefined,
  }
}

describe('useLiveRecording', () => {
  /** A stand-in for the engine and the arrangement: what the hook asks of each. */
  function setup(
    options: {
      layerFadeDb?: number
      input?: boolean
      transport?: TransportState
      depth?: number
      loopStarting?: () => boolean
      refusal?: string
      remote?: () => boolean
    } = {},
  ) {
    const order: string[] = []
    let handlers: LoopRecordingHandlers | null = null
    const looper = {
      start: vi.fn(() => true),
      stop: vi.fn(async () => {
        handlers?.onProgress?.(null)
        handlers?.onEnd?.(null)
      }),
    }
    const engine = {
      loopRecorder: vi.fn(async (given: LoopRecordingHandlers) => {
        handlers = given
        return looper
      }),
      adoptSample: vi.fn(async (_id: number, audio: { sampleRate: number; channels: Float32Array[] }) => ({
        durationSec: audio.channels[0].length / audio.sampleRate,
        peaks: null,
        buffer: {},
      })),
      whenRendered: vi.fn(async () => {}),
      standInFor: vi.fn(async () => void order.push('stand-in')),
      takeLaid: vi.fn(() => void order.push('laid')),
    }
    const levels = new Map<string, number>()
    const arrangement = {
      strokes: [] as readonly SampleRegion[],
      // The field is flat unless a test gives it depth.
      snapshot: { depth: options.depth ?? 0 },
      soundLevel: (sampleId: number) =>
        arrangement.strokes.some((stroke) => stroke.sampleId === sampleId)
          ? (levels.get(brushTrackName(sampleId)) ?? 1)
          : null,
      commit: vi.fn((next: readonly SampleRegion[], label: string, also: readonly Operation[] = []) => {
        arrangement.strokes = next
        for (const op of also) if (op.type === 'strip.set') levels.set(op.owner, op.value)
        order.push(`commit:${label}`)
      }),
    }
    const transportRef = { current: options.transport ?? ('stopped' as TransportState) }
    const changeTransport = vi.fn((next: TransportState) => {
      transportRef.current = next
    })
    const takeIds = { current: new Set<number>() }
    const onTake = vi.fn()
    const ensureSound = vi.fn()
    const ensureInput = vi.fn(async () => options.input ?? true)
    const fade = { db: options.layerFadeDb ?? 0 }
    const hook = renderHook(() =>
      useLiveRecording({
        engineRef: { current: engine as unknown as LiveEngine },
        arrangement: arrangement as unknown as Arrangement,
        ensureInput,
        inputRefusal: options.refusal === undefined ? undefined : () => options.refusal!,
        latencySec: () => 0.02,
        layerFadeDb: () => fade.db,
        transportRef,
        changeTransport,
        loopStarting: options.loopStarting,
        remote: options.remote,
        takeIds,
        takesReady: async () => {},
        colourSample: () => 1,
        ensureSound,
        onTake,
      }),
    )
    const layer = (pass: number, startSec: number, durationSec: number, peak = 0.5, bridge: TakeBridge | null = null) => {
      const channel = new Float32Array(Math.round(durationSec * RATE)).fill(peak)
      const recorded: RecordedLayer = {
        layer: { pass, fromFrame: 0, toFrame: channel.length, startSec, durationSec, wrapped: true },
        audio: { sampleRate: RATE, channels: [channel] },
        bridge,
        last: false,
      }
      return recorded
    }
    const land = async (recorded: RecordedLayer) => {
      await act(async () => {
        handlers!.onLayer(recorded)
        for (let turn = 0; turn < 12; turn += 1) await Promise.resolve()
      })
    }
    const placeOf = (pass: number, startSec = 0) => handlers!.placeOf!(pass, startSec)
    const progress = (pass: number, startSec: number, durationSec: number) =>
      act(() => handlers!.onProgress!({ pass, startSec, durationSec, peaks: EMPTY_PEAKS }))
    return { hook, engine, looper, arrangement, changeTransport, ensureInput, ensureSound, onTake, takeIds, order, layer, land, fade, placeOf, progress }
  }

  it('opens the input, runs the loop and records; stopping leaves the loop playing', async () => {
    const { hook, looper, changeTransport, ensureInput } = setup()
    await act(() => hook.result.current.start())
    expect(ensureInput).toHaveBeenCalledTimes(1)
    expect(changeTransport).toHaveBeenCalledWith('playing')
    expect(looper.start).toHaveBeenCalledTimes(1)
    expect(hook.result.current.state).toBe('recording')
    await act(() => hook.result.current.stop())
    expect(looper.stop).toHaveBeenCalledTimes(1)
    expect(hook.result.current.state).toBe('idle')
    expect(changeTransport).toHaveBeenCalledTimes(1)
  })

  it('drops a layer that starts past the end: the piece was made shorter under it', async () => {
    const { hook, arrangement, land, layer } = setup({ transport: 'playing' })
    await act(() => hook.result.current.start())
    await land(layer(0, LOOP_LENGTH_SEC + 2, 1))
    expect(arrangement.commit).not.toHaveBeenCalled()
    expect(hook.result.current.strokes).toEqual([])
    // One that starts inside it lands, cut at the end.
    await land(layer(1, LOOP_LENGTH_SEC - 1, 3))
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.strokes[0]!.durationSec).toBeCloseTo(1, 6)
  })

  it('leaves a loop that is already running as it is', async () => {
    const { hook, changeTransport } = setup({ transport: 'playing' })
    await act(() => hook.result.current.start())
    expect(changeTransport).not.toHaveBeenCalled()
    expect(hook.result.current.state).toBe('recording')
  })

  it('waits for a loop that Link is about to start, and records from there', async () => {
    // Play has asked the session for its place in the bar; the loop runs two looks later.
    const { hook, looper } = setup({ loopStarting: () => true })
    looper.start.mockReturnValueOnce(false).mockReturnValueOnce(false)
    await act(() => hook.result.current.start())
    expect(looper.start).toHaveBeenCalledTimes(3)
    expect(hook.result.current.state).toBe('recording')
    expect(hook.result.current.error).toBeNull()
  })

  it('says the loop is not running when nothing is about to start it', async () => {
    const { hook, looper } = setup()
    looper.start.mockReturnValue(false)
    await act(() => hook.result.current.start())
    expect(looper.start).toHaveBeenCalledTimes(1)
    expect(hook.result.current.state).toBe('idle')
    expect(hook.result.current.error).toMatch(/the loop is not running/)
    // Nothing to do with the input: the note under the button says so and sends nobody there.
    expect(hook.result.current.fault).toBe('start')
  })

  it('says the loop is not running when Play leaves a piece that does not loop standing at its end', async () => {
    const { hook, looper, changeTransport } = setup({ transport: 'paused' })
    // Started at its end the transport ends at once, and the page shows it paused as it was.
    changeTransport.mockImplementationOnce(() => {})
    // The recorder starts on a transport that plays, and on no other.
    looper.start.mockReturnValue(false)
    await act(() => hook.result.current.start())
    expect(changeTransport).toHaveBeenCalledWith('playing')
    expect(hook.result.current.state).toBe('idle')
    // Nobody stopped it: Record says why nothing was recorded.
    expect(hook.result.current.error).toBe('Recording could not start: the loop is not running.')
    expect(hook.result.current.fault).toBe('start')
  })

  it('goes back to idle without a word when the loop is stopped while it waits', async () => {
    const { hook, looper, changeTransport } = setup({ loopStarting: () => true })
    looper.start.mockImplementation(() => {
      // Stop is pressed before the session has answered.
      if (looper.start.mock.calls.length === 2) changeTransport('stopped')
      return false
    })
    await act(() => hook.result.current.start())
    expect(hook.result.current.state).toBe('idle')
    expect(hook.result.current.error).toBeNull()
  })

  it('says why when there is no input to record', async () => {
    const { hook, engine } = setup({ input: false })
    await act(() => hook.result.current.start())
    expect(hook.result.current.state).toBe('idle')
    expect(hook.result.current.error).toMatch(/input could not be opened/)
    expect(hook.result.current.fault).toBe('input')
    expect(engine.loopRecorder).not.toHaveBeenCalled()
  })

  it('says it in the page\'s words, which have the reason and what to do, and lets go of it on the next try', async () => {
    const refusal = 'Record needs the live input. No microphone was found. Plug an input in.'
    const { hook, ensureInput, changeTransport } = setup({ input: false, refusal })
    await act(() => hook.result.current.start())
    expect(hook.result.current.error).toBe(refusal)
    // The loop was not started for a recording that did not start.
    expect(changeTransport).not.toHaveBeenCalled()
    ensureInput.mockResolvedValueOnce(true)
    await act(() => hook.result.current.start())
    expect(hook.result.current.error).toBeNull()
    expect(hook.result.current.state).toBe('recording')
  })

  it('lets go of the reason when told the input is on after all, or that it has been read', async () => {
    const { hook } = setup({ input: false, refusal: 'No input.' })
    await act(() => hook.result.current.start())
    expect(hook.result.current.error).toBe('No input.')
    act(() => hook.result.current.clearInputFault())
    expect(hook.result.current.error).toBeNull()
    expect(hook.result.current.fault).toBeNull()
    await act(() => hook.result.current.start())
    expect(hook.result.current.error).toBe('No input.')
    act(() => hook.result.current.clearError())
    expect(hook.result.current.error).toBeNull()
    expect(hook.result.current.fault).toBeNull()
  })

  it('says in the input\'s own words what it waits for, and records nothing', async () => {
    const { hook, engine, ensureInput, changeTransport } = setup()
    ensureInput.mockRejectedValueOnce(new Error('Nothing to record yet. Waiting for 1-Audio from Studio on Link.'))
    await act(() => hook.result.current.start())
    expect(hook.result.current.state).toBe('idle')
    expect(hook.result.current.error).toBe('Nothing to record yet. Waiting for 1-Audio from Studio on Link.')
    expect(hook.result.current.fault).toBe('input')
    expect(engine.loopRecorder).not.toHaveBeenCalled()
    expect(changeTransport).not.toHaveBeenCalled()
  })

  it('lays a recorded layer on the field as a stroke of its own sound', async () => {
    const { hook, arrangement, ensureSound, onTake, layer, land } = setup()
    await act(() => hook.result.current.start())
    await land(layer(0, 4, 28))
    const id = takeSampleId(1)
    expect(ensureSound).toHaveBeenCalledWith(id, 'Take 1', takeUrl(id))
    expect(onTake.mock.calls[0][0]).toMatchObject({ id, name: 'Take 1', durationSec: 28, channelCount: 1 })
    expect(arrangement.commit).toHaveBeenCalledTimes(1)
    expect(arrangement.commit.mock.calls[0][1]).toBe('Record take')
    expect(arrangement.strokes).toHaveLength(1)
    expect(arrangement.strokes[0]).toMatchObject({
      sampleId: id,
      name: 'Take 1',
      url: takeUrl(id),
      startSec: 4,
      durationSec: 28,
      row: 0,
      rows: TAKE_ROWS,
      fixedLength: true,
      automation: [],
    })
    expect(hook.result.current.strokes).toEqual([])
  })

  it('puts each pass on rows of its own, as a take of its own', async () => {
    const { hook, arrangement, layer, land } = setup()
    await act(() => hook.result.current.start())
    await land(layer(0, 0, 32))
    await land(layer(1, 0, 32))
    expect(arrangement.strokes.map((stroke) => [stroke.name, stroke.row])).toEqual([
      ['Take 1', 0],
      ['Take 2', TAKE_ROWS],
    ])
  })

  it('finds a line again for a layer a tempo change moved along the loop', async () => {
    const { hook, arrangement, layer, land, progress } = setup()
    await act(() => hook.result.current.start())
    // A stroke painted clear of where the layer is being played, from 10 s on.
    arrangement.strokes = [
      createSampleRegion({ sampleId: 99, name: 'pad', url: 'pad.wav', startSec: 2, durationSec: 4, row: 0, rows: TAKE_ROWS }),
    ]
    await progress(0, 10, 2)
    expect(hook.result.current.strokes[0]!.row).toBe(0)
    // A faster tempo puts the beat it was played on at 3 s, where that stroke is: it goes a line down.
    await land(layer(0, 3, 2))
    expect(arrangement.strokes[1]).toMatchObject({ sampleId: takeSampleId(1), startSec: 3, row: TAKE_ROWS })
  })

  it('lets the earlier layers of a recording sink back as each new one lands', async () => {
    const { hook, arrangement, layer, land, fade } = setup({ layerFadeDb: 3 })
    await act(() => hook.result.current.start())
    await land(layer(0, 0, 32))
    await land(layer(1, 0, 32))
    await land(layer(2, 0, 32))
    const levels = () =>
      arrangement.strokes.map((stroke) => 20 * Math.log10(arrangement.soundLevel(stroke.sampleId)!))
    expect(levels()[0]).toBeCloseTo(-6, 9)
    expect(levels()[1]).toBeCloseTo(-3, 9)
    expect(levels()[2]).toBeCloseTo(0, 9)
    // The fade and the new layer are one step.
    expect(arrangement.commit).toHaveBeenCalledTimes(3)
    expect(arrangement.commit.mock.calls[2][2]).toHaveLength(2)
    // The strokes themselves are left as they were played.
    expect(arrangement.strokes.every((stroke) => stroke.automation.length === 0)).toBe(true)
    // The fade is read as each layer lands, so it can be changed mid-recording.
    fade.db = 6
    await land(layer(3, 0, 32))
    expect(levels()[0]).toBeCloseTo(-12, 9)
    expect(levels()[2]).toBeCloseTo(-6, 9)

    // A new recording leaves what earlier ones laid down where it is.
    await act(() => hook.result.current.stop())
    await act(() => hook.result.current.start())
    const before = levels()
    await land(layer(0, 0, 32))
    await land(layer(1, 0, 32))
    expect(levels().slice(0, 4)).toEqual(before)
    expect(levels()[4]).toBeCloseTo(-6, 9)
    expect(levels()[5]).toBeCloseTo(0, 9)
  })

  it('moves no fader with the fade off', async () => {
    const { hook, arrangement, layer, land } = setup()
    await act(() => hook.result.current.start())
    await land(layer(0, 0, 32))
    await land(layer(1, 0, 32))
    expect(arrangement.commit.mock.calls.map((call) => call[2])).toEqual([[], []])
  })

  it('drops a layer with nothing in it and gives its number back', async () => {
    const { hook, arrangement, engine, takeIds, layer, land } = setup()
    await act(() => hook.result.current.start())
    const stop = vi.fn()
    await land(layer(0, 0, 32, 0, { stop } as unknown as TakeBridge))
    expect(stop).toHaveBeenCalledTimes(1)
    expect(engine.adoptSample).not.toHaveBeenCalled()
    expect(arrangement.commit).not.toHaveBeenCalled()
    expect(takeIds.current.size).toBe(0)
    await land(layer(1, 0, 32))
    expect(arrangement.strokes.map((stroke) => stroke.name)).toEqual(['Take 1'])
  })

  it('gives the number back when a recording ends before its layer has a sound in it', async () => {
    const { hook, arrangement, takeIds, layer, land, progress } = setup()
    await act(() => hook.result.current.start())
    // The recorder tells of the layer it has begun, and Record is pressed off before a frame of it is in.
    await progress(0, 0, 0)
    expect(hook.result.current.strokes.map((stroke) => stroke.name)).toEqual(['Take 1'])
    await act(() => hook.result.current.stop())
    expect(hook.result.current.strokes).toEqual([])
    expect(takeIds.current.size).toBe(0)
    // The next recording's first take is the first.
    await act(() => hook.result.current.start())
    await progress(1, 0, 1)
    await land(layer(1, 0, 32))
    expect(arrangement.strokes.map((stroke) => stroke.name)).toEqual(['Take 1'])
  })

  it('gives the number back when no take could be made of the layer', async () => {
    const { hook, arrangement, engine, onTake, takeIds, layer, land } = setup()
    await act(() => hook.result.current.start())
    engine.adoptSample.mockRejectedValueOnce(new Error('Out of memory'))
    await land(layer(0, 0, 32))
    expect(onTake).not.toHaveBeenCalled()
    expect(takeIds.current.size).toBe(0)
    await land(layer(1, 0, 32))
    expect(arrangement.strokes.map((stroke) => stroke.name)).toEqual(['Take 1'])
  })

  it('hands the engine a layer as it is stored, so its stroke sounds in this session as it will after a reload', async () => {
    const { hook, engine, onTake, layer, land } = setup()
    await act(() => hook.result.current.start())
    // An input heard the same on both sides is stored as one channel, and a stroke off the
    // middle is panned by another law for one channel than for two.
    const recorded = layer(0, 4, 28)
    recorded.audio.channels.push(Float32Array.from(recorded.audio.channels[0]))
    await land(recorded)
    const held = engine.adoptSample.mock.calls[0][1]
    expect(held.channels).toHaveLength(1)
    expect(held).toBe(onTake.mock.calls[0][1])
  })

  it('keeps the number of a take that was made and could not be laid down', async () => {
    const { hook, arrangement, engine, onTake, takeIds, layer, land } = setup()
    await act(() => hook.result.current.start())
    engine.standInFor.mockRejectedValueOnce(new Error('No room'))
    await land(layer(0, 0, 32, 0.5, { stop: vi.fn() } as unknown as TakeBridge))
    // It is on the Takes list under that number, with no stroke.
    expect(onTake).toHaveBeenCalledTimes(1)
    expect(arrangement.strokes).toEqual([])
    expect([...takeIds.current]).toEqual([takeSampleId(1)])
    await land(layer(1, 0, 32))
    expect(arrangement.strokes.map((stroke) => stroke.name)).toEqual(['Take 2'])
  })

  it('hands a layer that is already playing to its stand-in before the stroke goes down', async () => {
    const { hook, engine, arrangement, order, layer, land } = setup()
    await act(() => hook.result.current.start())
    const bridge = { stop: vi.fn() } as unknown as TakeBridge
    await land(layer(0, 0, 32, 0.5, bridge))
    // On a flat field the stroke's clip names its level and no place, and so does the stand-in.
    expect(engine.standInFor).toHaveBeenCalledWith(takeSampleId(1), bridge, 32, { gainDb: 0 })
    expect(order).toEqual(['stand-in', 'commit:Record take', 'laid'])
    expect(engine.takeLaid).toHaveBeenCalledWith(takeSampleId(1), arrangement.strokes[0].id)
  })

  it('plays a stand-in from where its stroke lies on a field with depth', async () => {
    const { hook, engine, arrangement, layer, land, placeOf, progress } = setup({ depth: 1 })
    await act(() => hook.result.current.start())
    // The first layer takes the top rows: in front, at its own level, in the middle.
    await progress(0, 0, 1)
    const front = placeOf(0)
    expect(front).toEqual({ gainDb: 0, pan: 0 })
    const first = { stop: vi.fn() } as unknown as TakeBridge
    await land(layer(0, 0, 32, 0.5, first))
    expect(engine.standInFor.mock.calls[0]).toEqual([takeSampleId(1), first, 32, front])

    // The next one lies under it, so a little further back: what its head is
    // played with while it is still being recorded is what the rest gets, and
    // what the stroke's clip will say.
    await progress(1, 0, 1)
    const back = placeOf(1)
    expect(back).toEqual(strokePlaceOf({ row: TAKE_ROWS, rows: TAKE_ROWS }))
    expect(back.gainDb).toBeLessThan(0)
    expect(back.lowpassHz).toBeLessThan(24_000)
    const second = { stop: vi.fn() } as unknown as TakeBridge
    await land(layer(1, 0, 32, 0.5, second))
    expect(engine.standInFor.mock.calls[1]).toEqual([takeSampleId(2), second, 32, back])
    expect(regionToClip(arrangement.strokes[1], arrangement.strokes[1], 1)).toMatchObject(back)
  })

  it('gives a pass its rows when its stand-in asks before anything of it was drawn', async () => {
    const { hook, arrangement, layer, land, placeOf } = setup({ depth: 1 })
    await act(() => hook.result.current.start())
    await land(layer(0, 0, 32))
    // No progress has come for the next pass yet: it gets the rows under the first here.
    let back = {}
    act(() => {
      back = placeOf(1, 0)
    })
    expect(back).toEqual(strokePlaceOf({ row: TAKE_ROWS, rows: TAKE_ROWS }))
    expect(hook.result.current.strokes).toEqual([])
    await land(layer(1, 0, 32))
    expect(arrangement.strokes[1]).toMatchObject({ row: TAKE_ROWS, sampleId: takeSampleId(2) })
  })

  /** What the page does at New and Open (`swapArrangement`): refused while a take is recorded, and Keep and the recording are told. */
  function replaceSession(page: ReturnType<typeof setup>) {
    if (page.hook.result.current.state !== 'idle') throw new Error('A take is being recorded. Stop recording first.')
    act(() => {
      page.arrangement.strokes = []
      page.hook.result.current.clear()
    })
  }
  const turns = () =>
    act(async () => {
      for (let turn = 0; turn < 12; turn += 1) await Promise.resolve()
    })

  it('drops a layer that is still being read in when the session is replaced: it is no stroke of the one that came', async () => {
    const page = setup()
    const { hook, engine, arrangement, onTake, ensureSound, takeIds, layer, land } = page
    await act(() => hook.result.current.start())
    // The engine is still taking the last layer in when the recording ends.
    let read: (loaded: { durationSec: number; peaks: null; buffer: object }) => void = () => {}
    engine.adoptSample.mockImplementationOnce(() => new Promise((resolve) => (read = resolve)))
    const stop = vi.fn()
    await land(layer(0, 4, 28, 0.5, { stop } as unknown as TakeBridge))
    await act(() => hook.result.current.stop())
    expect(hook.result.current.state).toBe('idle')

    replaceSession(page)
    read({ durationSec: 28, peaks: null, buffer: {} })
    await turns()
    expect(arrangement.strokes).toEqual([])
    expect(arrangement.commit).not.toHaveBeenCalled()
    // No take is made for the session that left, as Keep makes none: its number goes back and its stand-in stops.
    expect(onTake).not.toHaveBeenCalled()
    expect(ensureSound).not.toHaveBeenCalled()
    expect(takeIds.current.size).toBe(0)
    expect(stop).toHaveBeenCalledTimes(1)
    expect(hook.result.current.strokes).toEqual([])
    expect(hook.result.current.error).toBeNull()
  })

  it('lays no stroke of a take whose stand-in was being handed over when the session was replaced', async () => {
    const page = setup()
    const { hook, engine, arrangement, onTake, takeIds, layer, land } = page
    await act(() => hook.result.current.start())
    let handed: () => void = () => {}
    engine.standInFor.mockImplementationOnce(() => new Promise<void>((resolve) => (handed = resolve)))
    const stop = vi.fn()
    await land(layer(0, 4, 28, 0.5, { stop } as unknown as TakeBridge))
    await act(() => hook.result.current.stop())

    replaceSession(page)
    handed()
    await turns()
    expect(arrangement.strokes).toEqual([])
    expect(arrangement.commit).not.toHaveBeenCalled()
    expect(engine.takeLaid).not.toHaveBeenCalled()
    expect(stop).toHaveBeenCalledTimes(1)
    // The take was made before the session left: it is on the Takes list under its number, with no stroke.
    expect(onTake).toHaveBeenCalledTimes(1)
    expect([...takeIds.current]).toEqual([takeSampleId(1)])
    expect(hook.result.current.strokes).toEqual([])
  })

  it('says nothing on the session that came of a layer of the one that left which could not be read in', async () => {
    const page = setup()
    const { hook, engine, arrangement, onTake, takeIds, layer, land } = page
    await act(() => hook.result.current.start())
    let refuse: (failure: Error) => void = () => {}
    engine.adoptSample.mockImplementationOnce(() => new Promise((_resolve, reject) => (refuse = reject)))
    const stop = vi.fn()
    await land(layer(0, 4, 28, 0.5, { stop } as unknown as TakeBridge))
    await act(() => hook.result.current.stop())

    replaceSession(page)
    // The old layer is off the field from the moment the new piece arrives.
    expect(hook.result.current.strokes).toEqual([])
    refuse(new Error('The take could not be read.'))
    await turns()
    // The layer is dropped as it would have been had it been read in: what went wrong with it is not this session's to hear.
    expect(hook.result.current.error).toBeNull()
    expect(arrangement.commit).not.toHaveBeenCalled()
    expect(onTake).not.toHaveBeenCalled()
    expect(takeIds.current.size).toBe(0)
    expect(stop).toHaveBeenCalledTimes(1)
    expect(hook.result.current.strokes).toEqual([])
  })

  it('hands no stand-in to the engine for a take whose session left while the engine was rendering', async () => {
    const page = setup()
    const { hook, engine, arrangement, layer, land } = page
    await act(() => hook.result.current.start())
    let rendered: () => void = () => {}
    engine.whenRendered.mockImplementationOnce(() => new Promise<void>((resolve) => (rendered = resolve)))
    const stop = vi.fn()
    await land(layer(0, 4, 28, 0.5, { stop } as unknown as TakeBridge))
    await act(() => hook.result.current.stop())

    replaceSession(page)
    rendered()
    await turns()
    // The take's track was in the piece that left: the stand-in has nowhere to play in this one.
    expect(engine.standInFor).not.toHaveBeenCalled()
    expect(arrangement.commit).not.toHaveBeenCalled()
    expect(stop).toHaveBeenCalledTimes(1)
    expect(hook.result.current.error).toBeNull()
  })

  it('stops the stand-in and says what went wrong when a take cannot be made', async () => {
    const { hook, engine, arrangement, layer, land } = setup()
    await act(() => hook.result.current.start())
    engine.adoptSample.mockRejectedValueOnce(new Error('Out of memory'))
    const stop = vi.fn()
    await land(layer(0, 0, 32, 0.5, { stop } as unknown as TakeBridge))
    expect(stop).toHaveBeenCalledTimes(1)
    expect(arrangement.commit).not.toHaveBeenCalled()
    expect(hook.result.current.error).toBe('Out of memory')
    // The take did start: it was cut short, not refused the input.
    expect(hook.result.current.fault).toBe('take')
    // The input coming on does not unsay it; the note being shut does.
    act(() => hook.result.current.clearInputFault())
    expect(hook.result.current.error).toBe('Out of memory')
    act(() => hook.result.current.clearError())
    expect(hook.result.current.error).toBeNull()
  })

  it('keeps a layer that lands once the station is a remote as a take here, and lays nothing in the main station\'s piece', async () => {
    // Control mode was chosen while the layer was on its way: the piece on the field is the main station's now.
    const station = { follows: false }
    const { hook, arrangement, ensureSound, onTake, takeIds, layer, land } = setup({ remote: () => station.follows })
    await act(() => hook.result.current.start())
    station.follows = true
    const stop = vi.fn()
    await land(layer(0, 4, 28, 0.5, { stop } as unknown as TakeBridge))
    // The take is this browser's, on its Takes list under its number.
    expect(onTake).toHaveBeenCalledTimes(1)
    expect([...takeIds.current]).toEqual([takeSampleId(1)])
    // It is no sound and no stroke of a piece the main station plays, which could not play it.
    expect(ensureSound).not.toHaveBeenCalled()
    expect(arrangement.commit).not.toHaveBeenCalled()
    expect(stop).toHaveBeenCalledTimes(1)
    expect(hook.result.current.strokes).toEqual([])
    expect(hook.result.current.error).toBeNull()
  })

  it('lays nothing either when the station became a remote while the layer was handed to its stand-in', async () => {
    const station = { follows: false }
    const { hook, arrangement, engine, layer, land } = setup({ remote: () => station.follows })
    await act(() => hook.result.current.start())
    engine.standInFor.mockImplementationOnce(async () => {
      station.follows = true
    })
    const stop = vi.fn()
    await land(layer(0, 4, 28, 0.5, { stop } as unknown as TakeBridge))
    expect(arrangement.commit).not.toHaveBeenCalled()
    expect(engine.takeLaid).not.toHaveBeenCalled()
    expect(stop).toHaveBeenCalledTimes(1)
    expect(hook.result.current.strokes).toEqual([])
  })

  // The recorder counts with the transport, from the start of the loop that plays: under a loop brace
  // (`audio/loop-brace.ts`) that is the brace's start, and a take comes onto the field that much further along.
  describe('under a loop brace', () => {
    afterEach(() => setPlayedLoop(null))

    it('lays a take on the piece\'s timeline: the brace\'s start further on than where the recorder heard it in the loop', async () => {
      setPlayedLoop({ startSec: 8, endSec: 16 })
      const { hook, arrangement, onTake, layer, land } = setup({ transport: 'playing' })
      await act(() => hook.result.current.start())
      // Three seconds, recorded from two seconds into the brace.
      await land(layer(0, 2, 3))
      expect(arrangement.commit).toHaveBeenCalledTimes(1)
      expect(arrangement.strokes).toHaveLength(1)
      expect(arrangement.strokes[0]).toMatchObject({ sampleId: takeSampleId(1), name: 'Take 1', startSec: 10, durationSec: 3, row: 0 })
      // The take itself is as long as it was played.
      expect(onTake.mock.calls[0][0]).toMatchObject({ name: 'Take 1', durationSec: 3 })
    })

    it('draws the take being recorded where it is on the piece, and lands it on the line it was drawn on', async () => {
      setPlayedLoop({ startSec: 8, endSec: 16 })
      const { hook, arrangement, layer, land, progress } = setup({ transport: 'playing' })
      await act(() => hook.result.current.start())
      // A stroke painted from 9 to 13 s on the piece, on the first line: where the take is being played.
      arrangement.strokes = [
        createSampleRegion({ sampleId: 99, name: 'Rain', url: '/rain.wav', startSec: 9, durationSec: 4, row: 0, rows: TAKE_ROWS }),
      ]
      await progress(0, 2, 1)
      expect(hook.result.current.strokes).toHaveLength(1)
      expect(hook.result.current.strokes[0]).toMatchObject({ startSec: 10, durationSec: 1, row: TAKE_ROWS })
      await land(layer(0, 2, 3))
      expect(arrangement.strokes[1]).toMatchObject({ sampleId: takeSampleId(1), startSec: 10, durationSec: 3, row: TAKE_ROWS })
    })

    it('cuts a take at the brace\'s end, where the loop comes round, and drops one that starts past it', async () => {
      setPlayedLoop({ startSec: 8, endSec: 16 })
      const { hook, arrangement, layer, land } = setup({ transport: 'playing' })
      await act(() => hook.result.current.start())
      // Seven seconds into the 8 s brace, and three long: one of them is before the brace's end.
      await land(layer(0, 7, 3))
      expect(arrangement.strokes).toHaveLength(1)
      expect(arrangement.strokes[0]!.startSec).toBe(15)
      expect(arrangement.strokes[0]!.durationSec).toBeCloseTo(1, 6)
      // The brace was made shorter under the next: it starts past the end of the loop that plays.
      setPlayedLoop({ startSec: 8, endSec: 12 })
      await land(layer(1, 5, 2))
      expect(arrangement.strokes).toHaveLength(1)
      expect(hook.result.current.strokes).toEqual([])
    })
  })
})
