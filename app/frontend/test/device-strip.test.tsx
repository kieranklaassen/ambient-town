// @vitest-environment jsdom
//
// The device strip: one channel at a time (the keys' instrument, a painted
// sound, the live input, the master), drawn left to right as a signal chain
// from its source to where it goes, with a connector between every two
// blocks. Runs on the library's recording mocks with the real committed
// engine.wasm and dattorro.wasm, like the engine's own tests.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { useEffect, useState } from 'react'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import type { DeviceDescriptor } from '@kieranklaassen/live-mix'
import { missingNativeDescriptor } from '@kieranklaassen/live-mix/native'
import { STOCK_WASM_DEVICES, type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { LiveMixProvider } from '@kieranklaassen/live-mix/react'
import {
  FAKE_REVERB,
  FAKE_SYNTH,
  asAudioContext,
  createMockContext,
  type MockAnalyserNode,
  type MockAudioContext,
  type MockAudioNode,
} from '@kieranklaassen/live-mix/testing'

import { DEFAULT_CHORDS, chordParameters, withChord, type ChordSetup } from '@/audio/chords'
import { voiceChords } from '@/audio/lilt/music'
import { soundOps } from '@/audio/arrangement-score'
import { createLiveControlSurface } from '@/audio/live-controls'
import { BUILT_IN_INSTRUMENT, type LiveEngine } from '@/audio/live-engine'
import { DEFAULT_SCALE_LOCK, NoteRouter, type ScaleLock } from '@/audio/play-tools'
import type { PluginHostState } from '@/audio/plugin-host'
import DeviceStrip, {
  DEVICE_CHANNELS,
  knobRows,
  type ActiveSound,
  type DeviceChannel,
  type LiveInputPanelProps,
  type PluginsProps,
} from '@/pages/live/device-strip'
import { instrumentChoices } from '@/pages/live/instrument-rack'
import { DEFAULT_REVERB_SETTINGS } from '@/pages/live/reverb-controls'
import { useChords } from '@/pages/live/use-chords'
import { DEFAULT_DEVICE_ROWS, MIN_DEVICE_ROWS } from '@/pages/live/workstation-layout'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

afterEach(cleanup)

const here = dirname(fileURLToPath(import.meta.url))
let engineModule: WebAssembly.Module
let dattorroModule: WebAssembly.Module

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(
    name,
    options,
  ) as unknown as AudioWorkletNode

beforeAll(async () => {
  engineModule = await WebAssembly.compile(await readFile(join(here, '../audio/engine.wasm')))
  dattorroModule = await WebAssembly.compile(
    await readFile(
      join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/dattorro.wasm'),
    ),
  )
})

async function buildEngine() {
  const { LiveEngine } = await import('@/audio/live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const live = await LiveEngine.create(asAudioContext(ctx) as AudioContext, {
    instrument: { wasm: engineModule, createNode: mockNodeFactory },
    plate: { wasm: dattorroModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
  })
  return { ctx, live }
}

/** A registry device that needs no module: a gain node with one parameter. */
function registerFake(
  live: LiveEngine,
  ctx: MockAudioContext,
  id: string,
  name: string,
  category: DeviceDescriptor['category'],
) {
  if (live.engine.devices.has(id)) live.engine.devices.unregister(id)
  live.engine.devices.register({
    id,
    name,
    kind: 'wasm',
    category,
    version: 1,
    params: {
      amount: { id: 0, name: 'Amount', min: 0, max: 1, default: 0.5, taper: 'linear', unit: '' },
    },
    create: async () => {
      const node = ctx.createGain() as unknown as AudioNode
      let amount = 0.5
      return {
        id,
        input: node,
        output: node,
        params: {
          amount: { id: 0, name: 'Amount', min: 0, max: 1, default: 0.5, taper: 'linear', unit: '' },
        },
        setParam: (_name: string, value: number) => {
          amount = value
        },
        getParam: () => amount,
        bypass: false,
        latencySec: 0,
        dispose: vi.fn(),
        noteOn: vi.fn(),
        noteOff: vi.fn(),
      }
    },
  })
}

const liveInput: LiveInputPanelProps = {
  input: {
    enabled: false,
    busy: false,
    error: null,
    monitor: true,
    level: 1,
    pan: 0,
    deviceLabel: null,
    trackLatencySec: null,
  },
  latency: null,
  measurement: null,
  measuring: false,
  measureError: null,
  onInputEnabledChange: () => {},
  onMonitorChange: () => {},
  onLevelChange: () => {},
  onPanChange: () => {},
  onMeasure: () => {},
}

function Strip({
  live = null,
  instrumentId = BUILT_IN_INSTRUMENT,
  loadingId = null,
  error = null,
  sound = null,
  rows = DEFAULT_DEVICE_ROWS,
  onInstrumentChange = () => {},
  enabled = live !== null,
  notes = [],
  clock = { now: 0, tick: () => {} },
  edits = [],
  random,
  plugins = null,
  channel,
  onChannelChange,
}: {
  /** The channel the page keeps, when it does; left out, the strip keeps its own. */
  channel?: DeviceChannel
  onChannelChange?: (channel: DeviceChannel) => void
  /** The desktop app's plug-in host, as the page hands it over; null in a browser tab. */
  plugins?: PluginsProps | null
  live?: LiveEngine | null
  instrumentId?: string
  loadingId?: string | null
  error?: string | null
  sound?: ActiveSound | null
  rows?: number
  onInstrumentChange?: (id: string) => void
  enabled?: boolean
  /** Collects what reaches the instrument, as the page's router sends it. */
  notes?: string[]
  /** The chord player's clock, in seconds, and its timer: a test moves the one and calls the other. */
  clock?: { now: number; tick: () => void }
  /** Collects what the chord control writes back: each change's label, and whether undo sees it. */
  edits?: string[]
  random?: () => number
}) {
  const surface = createLiveControlSurface(() => live, { storage: null })
  // The page's wiring of the playing tools, with a recording sink.
  const [router] = useState(
    () =>
      new NoteRouter({
        noteOn: (noteId) => notes.push(`on ${noteId}`),
        noteOff: (noteId) => notes.push(`off ${noteId}`),
      }),
  )
  const [latch, setLatch] = useState(false)
  const [scaleOn, setScaleOn] = useState(false)
  const [scale, setScale] = useState<ScaleLock>(DEFAULT_SCALE_LOCK)
  const [latched, setLatched] = useState<readonly number[]>([])
  useEffect(() => router.onLatchedChange(() => setLatched(router.latched)), [router])
  useEffect(() => {
    router.lock = scaleOn ? scale : null
  }, [router, scaleOn, scale])
  useEffect(() => {
    router.latch = latch
  }, [router, latch])
  // And of the chord control, off the timeline, on the test's clock. The
  // page keeps the loop in the arrangement; here it is plain state.
  const [setup, setSetup] = useState<ChordSetup>(DEFAULT_CHORDS)
  const chords = useChords({
    setup,
    scale,
    onSetupChange: (next, label, options) => {
      edits.push(options?.history === false ? `${label} (no undo)` : label)
      setSetup(next)
    },
    canPlay: () => enabled,
    now: () => clock.now,
    timeline: () => null,
    noteOn: (note) => router.start(note, 0.5),
    noteOff: (note) => router.stop(note),
    timer: {
      set: (callback) => {
        clock.tick = callback
        return clock
      },
      clear: () => {
        clock.tick = () => {}
      },
    },
    random,
  })
  return (
    <LiveMixProvider engine={live?.engine ?? null} arbiter={live?.arbiter ?? null}>
      <DeviceStrip
        enabled={enabled}
        live={live}
        onSoundNeeded={(needed) => {
          // The page's wiring: the arrangement gives the sound its track.
          if (!live) return
          const ops = soundOps(live.document.score, {
            sampleId: needed.sampleId,
            name: needed.name,
          })
          if (ops.length > 0) live.document.apply({ type: 'batch', ops }, { history: false })
        }}
        rows={rows}
        settings={DEFAULT_REVERB_SETTINGS}
        onChange={() => {}}
        onNoteOn={(noteId) => router.press('keys', noteId, null)}
        onMidiNoteOn={(noteId, _frequency, gain) => router.press('midi', noteId, gain)}
        onNoteOff={(noteId) => router.release('keys', noteId)}
        onMidiNoteOff={(noteId) => router.release('midi', noteId)}
        play={{
          latch,
          onLatchChange: setLatch,
          scaleOn,
          onScaleOnChange: setScaleOn,
          scale,
          onScaleChange: setScale,
          latched,
        }}
        chords={chords.tools}
        surface={surface}
        liveInput={liveInput}
        instrumentId={instrumentId}
        instrumentLoadingId={loadingId}
        instrumentError={error}
        onInstrumentChange={onInstrumentChange}
        sound={sound}
        plugins={plugins}
        channel={channel}
        onChannelChange={onChannelChange}
      />
    </LiveMixProvider>
  )
}

const tab = (id: string) => screen.getByTestId(`device-tab-${id}`)
const headings = () => screen.queryAllByRole('heading').map((heading) => heading.textContent)
/** The connectors of the shown channel, left to right, by what travels in each. */
const flows = () =>
  [...screen.getByTestId('device-chain').querySelectorAll('[data-testid^="flow-notes"], [data-testid^="flow-audio"]')].map(
    (flow) => flow.getAttribute('data-testid')!.replace('flow-', ''),
  )
/** The blocks and connectors of the shown channel in the order they are drawn. */
const chainOrder = () =>
  [
    ...screen
      .getByTestId('device-chain')
      .querySelectorAll('[data-testid="flow-notes"], [data-testid="flow-audio"], section.lm-device, [role="list"]'),
  ]
    .filter((element) => !element.closest('[hidden]') && !element.parentElement!.closest('[role="list"]'))
    .map((element) => element.getAttribute('data-testid'))

describe('knobRows', () => {
  it('gives a knob three cells of height under the one-row title bar', () => {
    expect(knobRows(DEFAULT_DEVICE_ROWS)).toBe(2)
    expect(knobRows(MIN_DEVICE_ROWS)).toBe(1)
    expect(knobRows(6)).toBe(1)
    expect(knobRows(10)).toBe(3)
  })
})

describe('instrumentChoices', () => {
  it('lists the sine core first, then every instrument the library ships, by name', () => {
    const choices = instrumentChoices()
    expect(choices[0]).toMatchObject({ id: BUILT_IN_INSTRUMENT, name: 'Sine' })
    const shipped = STOCK_WASM_DEVICES.filter((descriptor) => descriptor.category === 'instrument')
    expect(choices.slice(1).map((choice) => choice.id).sort()).toEqual(
      shipped.map((descriptor) => descriptor.id).sort(),
    )
    const names = choices.slice(1).map((choice) => choice.name)
    expect(names).toEqual([...names].sort((a, b) => a.localeCompare(b)))
    expect(choices.every((choice) => choice.description.length > 0)).toBe(true)
    expect(choices.map((choice) => choice.id)).not.toContain('tape-echo')
  })
})

describe('instrumentChoices with plug-ins', () => {
  const hosted: DeviceDescriptor = {
    id: `native:${FAKE_SYNTH.id}`,
    name: FAKE_SYNTH.name,
    kind: 'native',
    category: 'instrument',
    description: 'AudioUnit plug-in by Fakes.',
    version: 1,
    params: {},
    dynamicParams: true,
    create: () => Promise.reject(new Error('not loaded in this test')),
  }

  it('lists a plug-in instrument among the others, by name', () => {
    const choices = instrumentChoices([...STOCK_WASM_DEVICES, hosted])
    const names = choices.slice(1).map((choice) => choice.name)
    expect(names).toContain('Fake Synth')
    expect(names).toEqual([...names].sort((a, b) => a.localeCompare(b)))
    expect(choices.find((choice) => choice.id === hosted.id)?.description).toBe(
      'AudioUnit plug-in by Fakes.',
    )
  })

  it('leaves out a plug-in that cannot be loaded here', () => {
    const gone = { ...missingNativeDescriptor('native:VST3-Gone-1-2'), category: 'instrument' as const }
    expect(instrumentChoices([hosted, gone]).map((choice) => choice.id)).toEqual([
      BUILT_IN_INSTRUMENT,
      hosted.id,
    ])
  })
})

const HOST_READY: PluginHostState = {
  status: 'ready',
  info: {
    protocol: 1,
    name: 'live-mix-plugin-host',
    version: '0.1.0',
    juce: '9.0.2',
    formats: ['VST3', 'AudioUnit'],
    platform: 'mac',
  },
  plugins: [FAKE_SYNTH, FAKE_REVERB],
  failed: [],
  scanning: null,
  error: null,
  buffer: 'auto',
}

function hostProps(state: Partial<PluginHostState> = {}) {
  const onScan = vi.fn()
  const onBufferChange = vi.fn()
  const plugins: PluginsProps = { state: { ...HOST_READY, ...state }, onScan, onBufferChange }
  return { plugins, onScan, onBufferChange }
}

describe('Plug-ins in the desktop app', () => {
  it('has no Plug-ins tab in a browser tab', () => {
    render(<Strip />)
    expect(screen.queryByTestId('device-tab-plugins')).toBeNull()
    expect(screen.getAllByRole('tab')).toHaveLength(DEVICE_CHANNELS.length)
  })

  it('adds a Plug-ins tab after the channels, listing what the host found', () => {
    const { plugins } = hostProps()
    render(<Strip plugins={plugins} />)
    const tabs = screen.getAllByRole('tab').map((entry) => entry.textContent)
    expect(tabs.at(-1)).toBe('Plug-ins')
    expect(tabs).toHaveLength(DEVICE_CHANNELS.length + 1)
    fireEvent.click(tab('plugins'))
    expect(tab('plugins').getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId('plugin-host-status').textContent).toBe(
      'Ready · 1 effect, 1 instrument',
    )
    expect(screen.getByTestId('plugin-host-formats').textContent).toBe('VST3 and AudioUnit')
    const rows = screen.getAllByTestId('plugin-row')
    expect(rows.map((row) => row.textContent)).toEqual([
      'Fake SynthFakesInstrument · AU',
      'Fake VerbFakesEffect · VST3',
    ])
    expect(rows[1].getAttribute('title')).toBe('/plugins/FakeVerb.vst3')
    // The keyboard and MIDI stay mounted, out of sight, as on every tab but Keys.
    expect(screen.getByTestId('device-keyboard').closest('[hidden]')).toBeTruthy()
    expect(flows()).toEqual([])
  })

  it('scans again, or from scratch, and takes the buffer choice', () => {
    const { plugins, onScan, onBufferChange } = hostProps()
    render(<Strip plugins={plugins} />)
    fireEvent.click(tab('plugins'))
    fireEvent.click(screen.getByTestId('plugin-host-scan'))
    expect(onScan).toHaveBeenLastCalledWith(false)
    fireEvent.click(screen.getByTestId('plugin-host-rescan'))
    expect(onScan).toHaveBeenLastCalledWith(true)
    const buffer = screen.getByTestId('plugin-host-buffer') as HTMLSelectElement
    expect(buffer.value).toBe('auto')
    expect(within(buffer).getAllByRole('option').map((option) => option.textContent)).toEqual([
      'Auto',
      '256',
      '512',
      '1024',
      '2048',
    ])
    fireEvent.change(buffer, { target: { value: '1024' } })
    expect(onBufferChange).toHaveBeenCalledWith(1024)
  })

  it('shows a scan under way, the files that failed and a host that stopped', () => {
    const scanning = hostProps({
      status: 'scanning',
      scanning: '/Library/Audio/Plug-Ins/VST3/ValhallaVintageVerb.vst3',
      plugins: [],
    })
    const { rerender } = render(<Strip plugins={scanning.plugins} />)
    fireEvent.click(tab('plugins'))
    expect(screen.getByTestId('plugin-host-status').textContent).toBe(
      'Scanning ValhallaVintageVerb.vst3',
    )
    expect((screen.getByTestId('plugin-host-scan') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('plugin-list').textContent).toContain(
      'Looking through the plug-in folders.',
    )

    rerender(<Strip plugins={hostProps({ failed: ['/plugins/Broken.vst3'] }).plugins} />)
    expect(screen.getByTestId('plugin-host-failed').textContent).toContain('1 could not be loaded')
    expect(screen.getByTestId('plugin-host-failed').textContent).toContain('Broken.vst3')

    rerender(
      <Strip
        plugins={
          hostProps({
            status: 'lost',
            error: 'The plug-in host stopped. Restart the app to use plug-ins again.',
          }).plugins
        }
      />,
    )
    expect(screen.getByTestId('plugin-host-status').getAttribute('data-status')).toBe('lost')
    expect(screen.getByRole('alert').textContent).toContain('Restart the app')
    expect((screen.getByTestId('plugin-host-rescan') as HTMLButtonElement).disabled).toBe(true)
  })

  it('says so when no plug-in was found', () => {
    render(<Strip plugins={hostProps({ plugins: [] }).plugins} />)
    fireEvent.click(tab('plugins'))
    expect(screen.getByTestId('plugin-list').textContent).toContain('No plug-ins found')
    expect(screen.getByTestId('plugin-host-status').textContent).toBe(
      'Ready · 0 effects, 0 instruments',
    )
  })

  it('offers a plug-in instrument in the list and a plug-in effect in every picker, once there is audio', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, `native:${FAKE_SYNTH.id}`, 'Fake Synth', 'instrument')
    registerFake(live, ctx, `native:${FAKE_REVERB.id}`, 'Fake Verb', 'plugin')
    render(<Strip live={live} plugins={hostProps().plugins} />)
    const list = within(screen.getByTestId('instrument-list'))
    expect(list.getAllByRole('option').map((option) => option.textContent)).toContain('Fake Synth')
    const picker = screen.getByTestId('instrument-chain-add')
    const group = within(picker).getByRole('group', { name: 'Plug-ins' })
    expect(within(group).getAllByRole('option').map((option) => option.textContent)).toEqual([
      'Fake Verb',
    ])
    await act(async () => {
      fireEvent.change(picker, { target: { value: `native:${FAKE_REVERB.id}` } })
    })
    await waitFor(() =>
      expect(live.synth.strip.inserts.map((d) => d.id)).toEqual([`native:${FAKE_REVERB.id}`]),
    )
    expect(screen.getByRole('heading', { name: 'Fake Verb' })).toBeTruthy()
  })
})

describe('DeviceStrip before audio starts', () => {
  it('shows the Keys channel with its list locked, and the keyboard and MIDI', () => {
    render(<Strip />)
    expect(DEVICE_CHANNELS.map((channel) => channel.id)).toEqual([
      'instrument',
      'sound',
      'input',
      'master',
    ])
    expect(tab('instrument').getAttribute('aria-selected')).toBe('true')
    const options = within(screen.getByTestId('instrument-list')).getAllByRole('option')
    expect(options[0].textContent).toContain('Sine')
    expect(options[0].getAttribute('aria-selected')).toBe('true')
    expect(options.every((option) => (option as HTMLButtonElement).disabled)).toBe(true)
    expect(screen.queryByTestId('instrument-panel')).toBeNull()
    expect(screen.queryByTestId('instrument-chain')).toBeNull()
    expect(screen.getByTestId('device-keyboard')).toBeTruthy()
    expect(screen.getByTestId('device-midi')).toBeTruthy()
    expect(screen.getByTestId('note-sources').hidden).toBe(false)
  })

  it('names the channels for what they are and keeps their ids', () => {
    render(<Strip />)
    const list = screen.getByRole('tablist', { name: 'Channel' })
    expect(list.getAttribute('aria-orientation')).toBe('vertical')
    const tabs = within(list).getAllByRole('tab')
    expect(tabs.map((entry) => entry.textContent)).toEqual(['Keys', 'Strokes', 'Mic', 'Master'])
    expect(tabs.map((entry) => entry.id)).toEqual([
      'device-tab-instrument',
      'device-tab-sound',
      'device-tab-input',
      'device-tab-master',
    ])
    expect(tabs.every((entry) => entry.getAttribute('aria-controls') === 'device-chain')).toBe(true)
    // Each channel has a level in its row: an empty bar until there is audio.
    for (const { id } of DEVICE_CHANNELS) {
      const level = within(tab(id)).getByTestId(`channel-level-${id}`)
      expect(level.getAttribute('aria-valuetext')).toBe('-∞ dBFS')
    }
  })

  it('draws the Keys channel left to right: sources, play, chords, instrument, out', () => {
    render(<Strip />)
    expect(headings()).toEqual(['Keyboard', 'MIDI', 'Play', 'Chords', 'Instrument', 'Out'])
    // Notes travel as far as the instrument, audio from there on. The keyboard
    // and MIDI are two sources side by side, with nothing between them.
    expect(chainOrder()).toEqual([
      'device-keyboard',
      'device-midi',
      'flow-notes',
      'device-play',
      'flow-notes',
      'device-chords',
      'flow-notes',
      'device-instrument',
      'flow-audio',
      'device-out',
    ])
    for (const flow of screen.getByTestId('device-chain').querySelectorAll('.al-flow')) {
      expect(flow.getAttribute('aria-hidden')).toBe('true')
    }
    // Latch and Scale are their own block now, not part of the keyboard.
    expect(within(screen.getByTestId('device-play')).getByTestId('play-tools')).toBeTruthy()
    expect(within(screen.getByTestId('device-keyboard')).queryByTestId('play-tools')).toBeNull()
  })

  it('ends a channel in an Out block that leads to the Master', () => {
    render(<Strip />)
    const out = screen.getByTestId('device-out')
    expect(out.textContent).toBe('OutTo Master')
    expect(within(out).getByRole('meter', { name: 'Keys output level' })).toBeTruthy()
    fireEvent.click(within(out).getByTestId('flow-to-master'))
    expect(tab('master').getAttribute('aria-selected')).toBe('true')
    expect(screen.getByTestId('device-chain').getAttribute('data-channel')).toBe('master')
    // The Master goes nowhere else: its Out says where the sound leaves.
    expect(screen.queryByTestId('flow-to-master')).toBeNull()
    expect(screen.getByTestId('device-out').textContent).toBe('OutSpeakers')
  })

  it('starts the Master with what arrives there, each a way back to its channel', () => {
    render(<Strip />)
    fireEvent.click(tab('master'))
    const arriving = within(screen.getByTestId('device-in')).getAllByRole('button')
    expect(arriving.map((entry) => entry.textContent)).toEqual(['Keys', 'Strokes', 'Mic'])
    expect(chainOrder()).toEqual([
      'device-in',
      'flow-audio',
      'device-master',
      'flow-audio',
      'device-reverb',
      'flow-audio',
      'device-out',
    ])
    fireEvent.click(screen.getByTestId('flow-in-input'))
    expect(tab('input').getAttribute('aria-selected')).toBe('true')
    expect(chainOrder()).toEqual(['device-live-input', 'flow-audio', 'device-out'])
  })

  it('tells the page which channel a block led to', () => {
    const shown: string[] = []
    function Page() {
      const [channel, setChannel] = useState<DeviceChannel>('input')
      return (
        <Strip
          channel={channel}
          onChannelChange={(next) => {
            shown.push(next)
            setChannel(next)
          }}
        />
      )
    }
    render(<Page />)
    fireEvent.click(screen.getByTestId('flow-to-master'))
    expect(shown).toEqual(['master'])
    fireEvent.click(screen.getByTestId('flow-in-instrument'))
    expect(shown).toEqual(['master', 'instrument'])
    expect(tab('instrument').getAttribute('aria-selected')).toBe('true')
  })

  it('shows the legend of the two arrows while the list leaves room for it', () => {
    const { rerender } = render(<Strip rows={DEFAULT_DEVICE_ROWS} />)
    expect(screen.getByTestId('flow-legend').textContent).toBe('notesaudio')
    rerender(<Strip rows={5} />)
    expect(screen.queryByTestId('flow-legend')).toBeNull()
    rerender(<Strip rows={MIN_DEVICE_ROWS} />)
    expect(screen.queryByTestId('flow-legend')).toBeNull()
    expect(screen.getAllByRole('tab')).toHaveLength(DEVICE_CHANNELS.length)
    // The desktop app's fifth tab still leaves two rows at the default height.
    rerender(<Strip rows={DEFAULT_DEVICE_ROWS} plugins={hostProps().plugins} />)
    expect(screen.getByTestId('flow-legend')).toBeTruthy()
  })

  it('switches channel and keeps the keyboard and MIDI mounted, out of sight', () => {
    render(<Strip />)
    const keyboard = screen.getByTestId('device-keyboard')
    const midi = screen.getByTestId('device-midi')
    fireEvent.click(tab('master'))
    expect(tab('master').getAttribute('aria-selected')).toBe('true')
    expect(tab('instrument').getAttribute('aria-selected')).toBe('false')
    expect(screen.getByTestId('device-chain').getAttribute('data-channel')).toBe('master')
    // The keyboard is the Keys channel's source: no other channel shows it.
    expect(headings()).toEqual(['In', 'Master', 'Reverb', 'Out'])
    expect(screen.getByTestId('note-sources').hidden).toBe(true)
    expect(screen.queryByTestId('master-chain')).toBeNull()
    fireEvent.click(tab('input'))
    expect(screen.getByTestId('device-live-input')).toBeTruthy()
    expect(headings()).toEqual(['Live input', 'Out'])
    fireEvent.click(tab('sound'))
    expect(screen.getByTestId('device-chain').textContent).toContain('Pick a sound to give it its own effects')
    expect(headings()).toEqual([])
    expect(flows()).toEqual([])
    expect(screen.getByTestId('device-keyboard')).toBe(keyboard)
    expect(screen.getByTestId('device-midi')).toBe(midi)
    fireEvent.click(tab('instrument'))
    expect(screen.getByTestId('note-sources').hidden).toBe(false)
    expect(screen.getByTestId('device-keyboard')).toBe(keyboard)
  })

  it('tells the rack how many rows of knobs fit', () => {
    const { rerender } = render(<Strip rows={7} />)
    const rack = screen.getByTestId('device-chain')
    expect(rack.style.getPropertyValue('--lm-rack-rows')).toBe('2')
    rerender(<Strip rows={4} />)
    expect(rack.style.getPropertyValue('--lm-rack-rows')).toBe('1')
  })
})

describe('Playing tools on the keyboard', () => {
  const key = (letter: string) => screen.getByRole('button', { name: letter })
  const tap = (letter: string) => {
    fireEvent.keyDown(window, { key: letter })
    fireEvent.keyUp(window, { key: letter })
  }

  it('plays the keys as they are until the scale lock is on', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} />)
    expect(screen.getByTestId('scale-toggle').getAttribute('aria-pressed')).toBe('false')
    tap('w')
    expect(notes).toEqual(['on 49', 'off 49'])
    expect(key('w').className).not.toContain('opacity-60')
  })

  it('locks the keys to the chosen key and scale and dims the ones that move', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} />)
    fireEvent.click(screen.getByTestId('scale-toggle'))
    expect(screen.getByTestId('scale-toggle').getAttribute('aria-pressed')).toBe('true')
    // C major: C sharp plays C, and its key shows it.
    tap('w')
    expect(notes).toEqual(['on 48', 'off 48'])
    expect(key('w').className).toContain('opacity-60')
    expect(key('w').getAttribute('data-note')).toBe('48')
    expect(key('a').className).not.toContain('opacity-60')

    // D minor pentatonic (D F G A C): E has F one above and D two below.
    fireEvent.change(screen.getByTestId('scale-root'), { target: { value: '2' } })
    fireEvent.change(screen.getByTestId('scale-name'), { target: { value: 'minor-pentatonic' } })
    notes.length = 0
    tap('d')
    expect(notes).toEqual(['on 53', 'off 53'])
    expect(key('s').className).not.toContain('opacity-60')

    fireEvent.click(screen.getByTestId('scale-toggle'))
    notes.length = 0
    tap('d')
    expect(notes).toEqual(['on 52', 'off 52'])
    // The key and scale stay chosen for the next time the lock goes on.
    expect((screen.getByTestId('scale-root') as HTMLSelectElement).value).toBe('2')
  })

  it('latches: a key holds its note and lights until it is pressed again', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} />)
    fireEvent.click(screen.getByTestId('latch-toggle'))
    tap('a')
    tap('g')
    expect(notes).toEqual(['on 48', 'on 55'])
    expect(key('a').hasAttribute('data-latched')).toBe(true)
    expect(key('g').hasAttribute('data-latched')).toBe(true)
    expect(key('s').hasAttribute('data-latched')).toBe(false)
    tap('a')
    expect(notes).toEqual(['on 48', 'on 55', 'off 48'])
    expect(key('a').hasAttribute('data-latched')).toBe(false)
    // With the lock on, a latched note lights its own key, not the key that was moved onto it.
    fireEvent.click(screen.getByTestId('scale-toggle'))
    tap('w')
    expect(notes).toEqual(['on 48', 'on 55', 'off 48', 'on 48'])
    expect(key('a').hasAttribute('data-latched')).toBe(true)
    expect(key('w').hasAttribute('data-latched')).toBe(false)
    tap('w')
    notes.length = 3
    // Turning the latch off lets go of the rest.
    fireEvent.click(screen.getByTestId('latch-toggle'))
    expect(notes).toEqual(['on 48', 'on 55', 'off 48', 'off 55'])
    expect(key('g').hasAttribute('data-latched')).toBe(false)
  })

  it('keeps a latched note on its own key when the scale moves away, so it can be let go', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} />)
    fireEvent.click(screen.getByTestId('scale-toggle'))
    fireEvent.click(screen.getByTestId('latch-toggle'))
    tap('d')
    expect(notes).toEqual(['on 52'])
    // C minor: the E key now plays E flat, but it still holds the E.
    fireEvent.change(screen.getByTestId('scale-name'), { target: { value: 'minor' } })
    expect(key('d').hasAttribute('data-latched')).toBe(true)
    expect(key('d').className).toContain('opacity-60')
    expect(key('e').hasAttribute('data-latched')).toBe(false)
    tap('d')
    expect(notes).toEqual(['on 52', 'off 52'])
    expect(key('d').hasAttribute('data-latched')).toBe(false)
    tap('d')
    expect(notes).toEqual(['on 52', 'off 52', 'on 51'])
    expect(key('e').hasAttribute('data-latched')).toBe(true)
    expect(key('d').hasAttribute('data-latched')).toBe(false)
  })

  it('plays the computer keys whichever channel is shown', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} plugins={hostProps().plugins} />)
    for (const id of ['sound', 'input', 'master', 'plugins', 'instrument']) {
      fireEvent.click(tab(id))
      expect(screen.getByTestId('note-sources').hidden).toBe(id !== 'instrument')
      notes.length = 0
      tap('a')
      expect(notes).toEqual(['on 48', 'off 48'])
    }
  })

  it('keeps the scale lock, the latch and the octave while another channel is shown', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} />)
    fireEvent.click(screen.getByTestId('scale-toggle'))
    fireEvent.click(screen.getByTestId('latch-toggle'))
    tap('x')
    fireEvent.click(tab('master'))
    // The Play block belongs to the Keys channel; what it set goes on applying.
    expect(screen.queryByTestId('play-tools')).toBeNull()
    // An octave up, C sharp locked to C, and held.
    tap('w')
    expect(notes).toEqual(['on 60'])
    fireEvent.click(tab('instrument'))
    expect(screen.getByTestId('latch-toggle').getAttribute('aria-pressed')).toBe('true')
    expect(key('a').hasAttribute('data-latched')).toBe(true)
    fireEvent.click(tab('input'))
    tap('a')
    expect(notes).toEqual(['on 60', 'off 60'])
  })

  it('keeps a MIDI input playing while another channel is shown', async () => {
    const port = {
      id: 'pads',
      name: 'Pads',
      manufacturer: 'Fakes',
      state: 'connected',
      type: 'input',
      onmidimessage: null as ((event: { data: Uint8Array }) => void) | null,
    }
    const access = { inputs: new Map([[port.id, port]]), outputs: new Map(), onstatechange: null }
    const requestMIDIAccess = vi.fn(async () => access)
    Object.defineProperty(navigator, 'requestMIDIAccess', { value: requestMIDIAccess, configurable: true })
    try {
      const notes: string[] = []
      render(<Strip enabled notes={notes} />)
      await act(async () => {
        fireEvent.click(within(screen.getByTestId('device-midi')).getByRole('button', { name: 'Connect MIDI' }))
      })
      await act(async () => {
        fireEvent.change(screen.getByTestId('midi-input-select'), { target: { value: port.id } })
      })
      await waitFor(() => expect(port.onmidimessage).not.toBeNull())
      const send = (...bytes: number[]) => act(() => port.onmidimessage!({ data: new Uint8Array(bytes) }))
      send(0x90, 60, 100)
      send(0x80, 60, 0)
      expect(notes).toEqual(['on 60', 'off 60'])

      for (const id of ['master', 'sound', 'input']) {
        fireEvent.click(tab(id))
        expect(screen.getByTestId('device-midi').closest('[hidden]')).toBeTruthy()
        notes.length = 0
        send(0x90, 64, 100)
        send(0x80, 64, 0)
        expect(notes).toEqual(['on 64', 'off 64'])
      }
      // Back on Keys the same port is still the one picked.
      fireEvent.click(tab('instrument'))
      expect((screen.getByTestId('midi-input-select') as HTMLSelectElement).value).toBe(port.id)
      expect(requestMIDIAccess).toHaveBeenCalledTimes(1)
    } finally {
      delete (navigator as { requestMIDIAccess?: unknown }).requestMIDIAccess
    }
  })
})

describe('DeviceStrip with audio', () => {
  it('shows the instrument’s panel and asks for the instrument that was clicked', async () => {
    const { live } = await buildEngine()
    const onInstrumentChange = vi.fn()
    render(<Strip live={live} onInstrumentChange={onInstrumentChange} />)
    const panel = screen.getByTestId('instrument-panel')
    expect(within(panel).getByRole('heading').textContent).toContain('Sine')
    expect(within(panel).getByRole('slider', { name: 'Gain' })).toBeTruthy()
    expect(within(panel).queryByRole('button', { name: /power/ })).toBeNull()

    fireEvent.click(screen.getByTestId('instrument-string-machine'))
    expect(onInstrumentChange).toHaveBeenCalledWith('string-machine')
  })

  it('locks the list while an instrument loads and reports a failure', async () => {
    const { live } = await buildEngine()
    render(<Strip live={live} loadingId="string-machine" error="Could not load String Machine" />)
    const options = within(screen.getByTestId('instrument-list')).getAllByRole('option')
    expect(options.every((option) => (option as HTMLButtonElement).disabled)).toBe(true)
    expect(screen.getByTestId('instrument-string-machine').textContent).toContain('…')
    expect(screen.getByTestId('instrument-error').textContent).toContain('Could not load')
  })

  it('renders the picked instrument once the engine has it', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'pad', 'Pad', 'instrument')
    const { rerender } = render(<Strip live={live} />)
    await act(async () => {
      await live.setInstrument('pad')
    })
    rerender(<Strip live={live} instrumentId="pad" />)
    const panel = screen.getByTestId('instrument-panel')
    expect(within(panel).getByRole('slider', { name: 'Amount' })).toBeTruthy()
  })

  it('adds an effect after the instrument and keeps instruments out of the picker', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'echo', 'Echo', 'delay')
    render(<Strip live={live} />)
    const picker = screen.getByTestId('instrument-chain-add')
    expect(within(picker).getAllByRole('option')[0].textContent).toContain('Add effect…')
    expect(within(picker).queryByRole('option', { name: 'String Machine' })).toBeNull()
    await act(async () => {
      fireEvent.change(picker, { target: { value: 'echo' } })
    })
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['echo']))
    expect(screen.getByRole('heading', { name: 'Echo' })).toBeTruthy()
    fireEvent.click(screen.getByRole('button', { name: 'Remove Echo' }))
    expect(live.synth.strip.inserts).toEqual([])
  })

  it('gives the active sound its own chain behind the stroke level trim', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'echo', 'Echo', 'delay')
    render(<Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} />)
    fireEvent.click(tab('sound'))
    expect(screen.getByTestId('device-sound').textContent).toContain('Effects on every stroke')
    expect(within(screen.getByTestId('device-sound')).getByRole('heading').textContent).toContain('Rain on tin')
    // The strip asked the arrangement for the sound's track; the chain shows once the engine has it.
    await waitFor(() => expect(screen.getByTestId('sound-chain')).toBeTruthy())
    const track = live.brushTrack(7)!.track
    expect(track.strip.inserts).toHaveLength(1)
    expect(within(screen.getByTestId('sound-chain')).queryAllByRole('heading')).toEqual([])
    expect(chainOrder()).toEqual(['device-sound', 'flow-audio', 'sound-chain', 'flow-audio', 'device-out'])
    expect(within(screen.getByTestId('device-out')).getByTestId('flow-to-master')).toBeTruthy()
    await act(async () => {
      fireEvent.change(screen.getByTestId('sound-chain-add'), { target: { value: 'echo' } })
    })
    await waitFor(() => expect(track.strip.inserts.map((d) => d.id)).toEqual(['utility', 'echo']))
    expect((screen.getByRole('button', { name: 'Move echo earlier' }) as HTMLButtonElement).disabled).toBe(true)
    // The effect is in the arrangement, so it is saved and one undo takes it off again.
    const saved = live.document.score.tracks[0]
    expect(saved.strip.inserts.map((device) => device.deviceId)).toEqual(['utility', 'echo'])
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(track.strip.inserts.map((d) => d.id)).toEqual(['utility'])
  })

  it('asks for a sound when none is active', async () => {
    const { live } = await buildEngine()
    render(<Strip live={live} />)
    fireEvent.click(tab('sound'))
    expect(screen.getByTestId('device-chain').textContent).toContain('Pick a sound in the browser')
    expect(flows()).toEqual([])
    expect(live.brushTracks()).toEqual([])
  })

  it('adds effects to the live input and, after the plate, to the master', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'echo', 'Echo', 'delay')
    render(<Strip live={live} />)
    fireEvent.click(tab('input'))
    await act(async () => {
      fireEvent.change(screen.getByTestId('input-chain-add'), { target: { value: 'echo' } })
    })
    await waitFor(() => expect(live.input.strip.inserts.map((d) => d.id)).toEqual(['echo']))

    fireEvent.click(tab('master'))
    expect(headings().slice(0, 3)).toEqual(['In', 'Master', 'Reverb'])
    await act(async () => {
      fireEvent.change(screen.getByTestId('master-chain-add'), { target: { value: 'echo' } })
    })
    await waitFor(() => expect(live.engine.master.inserts).toHaveLength(2))
    expect(live.engine.master.inserts[0]).toBe(live.plate)
    expect(within(screen.getByTestId('master-chain')).getAllByRole('heading')).toHaveLength(1)
    expect((screen.getByRole('button', { name: 'Move echo earlier' }) as HTMLButtonElement).disabled).toBe(true)
    // In, the gain, the plate, then the chain (its effect and the picker) and out to the speakers.
    expect(chainOrder()).toEqual([
      'device-in',
      'flow-audio',
      'device-master',
      'flow-audio',
      'device-reverb',
      'flow-audio',
      'master-chain',
      'flow-audio',
      'device-out',
    ])
    expect(within(screen.getByTestId('device-out')).getByRole('meter', { name: 'Master output level' })).toBeTruthy()
    fireEvent.click(tab('input'))
    expect(chainOrder()).toEqual(['device-live-input', 'flow-audio', 'input-chain', 'flow-audio', 'device-out'])
  })

  it('draws the Keys channel with audio: the instrument, its effects, the picker, out', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'echo', 'Echo', 'delay')
    render(<Strip live={live} />)
    await act(async () => {
      fireEvent.change(screen.getByTestId('instrument-chain-add'), { target: { value: 'echo' } })
    })
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['echo']))
    expect(headings()).toEqual(['Keyboard', 'MIDI', 'Play', 'Chords', 'Instrument', 'Sine', 'Echo', 'Out'])
    expect(chainOrder()).toEqual([
      'device-keyboard',
      'device-midi',
      'flow-notes',
      'device-play',
      'flow-notes',
      'device-chords',
      'flow-notes',
      'device-instrument',
      'instrument-panel',
      'flow-audio',
      'instrument-chain',
      'flow-audio',
      'device-out',
    ])
    // The effects and the picker are the chain's own children, in signal
    // order: the stylesheet draws a connector in front of each after the first.
    const chain = screen.getByTestId('instrument-chain')
    expect([...chain.children].map((child) => child.className.split(' ')[0])).toEqual([
      'lm-chain__item',
      'lm-chain__add',
    ])
    expect(screen.getByTestId('device-chain').classList.contains('al-chain')).toBe(true)
  })

  it('reads each channel’s level off its own strip, and the Master’s off the master', async () => {
    const { live } = await buildEngine()
    render(<Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} />)
    // The sound gets its track when its channel is first shown.
    fireEvent.click(tab('sound'))
    await waitFor(() => expect(live.brushTrack(7)).not.toBeNull())
    fireEvent.click(tab('instrument'))
    // One tap per channel: the list's meter and the Out block's read the same one.
    const tapOf = async (output: AudioNode) => {
      const node = output as unknown as MockAudioNode
      await waitFor(() => expect([...node.outputs].some((next) => next.kind === 'analyser')).toBe(true))
      const taps = [...node.outputs].filter((next) => next.kind === 'analyser')
      expect(taps).toHaveLength(1)
      return taps[0] as MockAnalyserNode
    }
    const keys = await tapOf(live.synth.strip.output)
    const strokes = await tapOf(live.brushTrack(7)!.track.strip.output)
    const mic = await tapOf(live.input.strip.output)
    const db = (id: string) => Number(screen.getByTestId(`channel-level-${id}`).getAttribute('aria-valuenow'))
    expect(DEVICE_CHANNELS.map(({ id }) => db(id))).toEqual([-60, -60, -60, -60])

    keys.level = 0.5
    await waitFor(() => expect(db('instrument')).toBeCloseTo(-6.02, 1))
    await waitFor(() =>
      expect(Number(screen.getByTestId('out-level-instrument').getAttribute('aria-valuenow'))).toBeCloseTo(-6.02, 1),
    )
    expect([db('sound'), db('input')]).toEqual([-60, -60])
    strokes.level = 0.25
    mic.level = 1
    await waitFor(() => expect(db('sound')).toBeCloseTo(-12.04, 1))
    await waitFor(() => expect(db('input')).toBeCloseTo(0, 1))
    // The row's meter is for the eye; the one in the Out block is announced.
    expect(screen.getByTestId('channel-level-instrument').closest('[aria-hidden="true"]')).toBeTruthy()
    expect(screen.getByRole('meter', { name: 'Keys output level' })).toBeTruthy()
  })
})

describe('Chords in front of the instrument', () => {
  const chord = (index: number) => screen.getByTestId(`chord-${index}`)
  const cell = (slot: number, degree: number) => screen.getByTestId(`chord-cell-${slot}-${degree}`)
  const labels = () => [0, 1, 2, 3].map((index) => screen.getByTestId(`chord-name-${index}`).textContent)
  const select = (id: string) => screen.getByTestId(id) as HTMLSelectElement
  const options = (id: string) => [...select(id).options].map((option) => option.textContent)
  /** The degree lit in each of the four rows of the grid. */
  const lit = () =>
    [0, 1, 2, 3].map((slot) =>
      [0, 1, 2, 3, 4, 5, 6].filter((degree) => cell(slot, degree).getAttribute('aria-pressed') === 'true'),
    )
  const voiced = (setup: ChordSetup, hold: number | null = null) =>
    voiceChords(chordParameters(setup, DEFAULT_SCALE_LOCK, hold))
  const C_MAJOR_LOOP = voiced(DEFAULT_CHORDS)
  const advance = (clock: { now: number; tick: () => void }, seconds: number) =>
    act(() => {
      clock.now += seconds
      clock.tick()
    })

  it('sits between Play and the instrument on the Keys channel and waits for audio', () => {
    render(<Strip />)
    expect(headings().slice(2, 5)).toEqual(['Play', 'Chords', 'Instrument'])
    expect(labels()).toEqual(['C', 'Em', 'Am', 'F'])
    expect(screen.getByTestId('chords-key').textContent).toContain('C major')
    expect((screen.getByTestId('chords-play') as HTMLButtonElement).disabled).toBe(true)
    expect(options('chords-feel')).toEqual(['House', 'Open', 'Arvo Pärt'])
    expect(options('chords-length')).toEqual(['2 s', '4 s', '8 s', '16 s'])
    expect(select('chords-length').value).toBe('2')
    // Another channel's devices take its place; the chords belong to the instrument.
    fireEvent.click(tab('master'))
    expect(screen.queryByTestId('device-chords')).toBeNull()
  })

  it('shows the loop on a grid: the key in a ring of thirds across, the four places down', () => {
    render(<Strip />)
    const heads = [3, 5, 0, 2, 4, 6, 1].map((degree) => screen.getByTestId(`chord-head-${degree}`))
    expect(heads.map((head) => head.textContent)).toEqual(['F', 'Am', 'C', 'Em', 'G', 'Bdim', 'Dm'])
    expect(heads[5].title).toBe('Bdim (vii°)')
    expect(lit()).toEqual([[0], [2], [5], [3]])
    // A lit cell says where its chord stands in the key; the others are empty.
    expect(cell(0, 0).textContent).toBe('I')
    expect(cell(2, 5).textContent).toBe('vi')
    expect(cell(0, 5).textContent).toBe('')
    // Each cell knows how smooth it would be after the chord before its place.
    expect(cell(1, 5).dataset.shared).toBe('2')
    expect(cell(1, 5).title).toBe('Am (vi): A C E. Shares 2 notes with C before it.')
    expect(cell(1, 6).title).toBe('Bdim (vii°): B D F. Shares 0 notes with C before it.')
  })

  it('plays the loop on the instrument, lights the chord that sounds, and stops', () => {
    const notes: string[] = []
    const clock = { now: 50, tick: () => {} }
    render(<Strip enabled notes={notes} clock={clock} />)
    const play = screen.getByTestId('chords-play')
    fireEvent.click(play)
    expect(play.getAttribute('aria-pressed')).toBe('true')
    // Open strums: the first note is there at once, the others within its 32 ms.
    expect(notes).toEqual([`on ${C_MAJOR_LOOP[0][0]}`])
    advance(clock, 0.05)
    expect(notes).toEqual(C_MAJOR_LOOP[0].map((note) => `on ${note}`))
    expect(chord(0).getAttribute('aria-current')).toBe('step')
    expect(chord(1).getAttribute('aria-current')).toBeNull()
    expect(screen.getByTestId('chord-row-0').dataset.sounding).toBe('true')
    // Eight seconds a chord: the second one follows the first.
    notes.length = 0
    advance(clock, 8)
    expect(notes.slice(0, 3)).toEqual(C_MAJOR_LOOP[0].map((note) => `off ${note}`))
    expect(notes).toContain(`on ${C_MAJOR_LOOP[1][0]}`)
    expect(chord(1).getAttribute('aria-current')).toBe('step')
    expect(screen.getByTestId('chord-row-0').dataset.sounding).toBeUndefined()
    advance(clock, 0.05)
    notes.length = 0
    fireEvent.click(play)
    expect(notes).toEqual(C_MAJOR_LOOP[1].map((note) => `off ${note}`))
    expect(play.getAttribute('aria-pressed')).toBe('false')
    expect(chord(1).getAttribute('aria-current')).toBeNull()
  })

  it('swaps a chord where the grid is clicked, heard at once on the chord that sounds', () => {
    const notes: string[] = []
    const edits: string[] = []
    const clock = { now: 50, tick: () => {} }
    render(<Strip enabled notes={notes} clock={clock} edits={edits} />)
    fireEvent.click(screen.getByTestId('chords-play'))
    advance(clock, 1)
    notes.length = 0
    // The second place, not sounding yet: nothing is struck, the loop is another.
    fireEvent.click(cell(1, 4))
    advance(clock, 0.05)
    expect(labels()).toEqual(['C', 'G', 'Am', 'F'])
    expect(lit()).toEqual([[0], [4], [5], [3]])
    expect(notes).toEqual([])
    // The first place, sounding now: C gives way to Am there and then.
    const swapped = withChord(withChord(DEFAULT_CHORDS, 1, 4), 0, 5)
    fireEvent.click(cell(0, 5))
    advance(clock, 0.05)
    expect(labels()[0]).toBe('Am')
    expect(notes).toEqual([
      ...C_MAJOR_LOOP[0].map((note) => `off ${note}`),
      ...voiced(swapped)[0].map((note) => `on ${note}`),
    ])
    expect(edits).toEqual(['Swap chord', 'Swap chord'])
    // The chord that is there already is no edit.
    fireEvent.click(cell(0, 5))
    expect(edits).toHaveLength(2)
  })

  it('stays on a chord while Hold is on, and moves when another is clicked', () => {
    const notes: string[] = []
    const clock = { now: 50, tick: () => {} }
    render(<Strip enabled notes={notes} clock={clock} />)
    fireEvent.click(screen.getByTestId('chords-play'))
    advance(clock, 1)
    const hold = screen.getByTestId('chords-hold')
    fireEvent.click(hold)
    expect(hold.getAttribute('aria-pressed')).toBe('true')
    // Holding the chord that sounds already strikes nothing.
    notes.length = 0
    advance(clock, 0.05)
    expect(notes).toEqual([])
    // Where the loop would move on, the same chord is struck again.
    advance(clock, 8)
    advance(clock, 0.05)
    const held = voiced(DEFAULT_CHORDS, 0)[0]
    expect(notes.filter((note) => note.startsWith('on'))).toEqual(held.map((note) => `on ${note}`))
    expect(chord(0).getAttribute('aria-current')).toBe('step')
    expect(chord(1).getAttribute('aria-current')).toBeNull()
    // The four are pads now: a click on the third moves there at once.
    notes.length = 0
    fireEvent.click(chord(2))
    advance(clock, 0.05)
    expect(notes.filter((note) => note.startsWith('on'))).toEqual(
      voiced(DEFAULT_CHORDS, 2)[0].map((note) => `on ${note}`),
    )
    expect(chord(2).getAttribute('aria-current')).toBe('step')
    // A swap on the grid lands on the chord being held.
    notes.length = 0
    fireEvent.click(cell(2, 3))
    advance(clock, 0.05)
    expect(labels()).toEqual(['C', 'Em', 'F', 'F'])
    expect(notes.filter((note) => note.startsWith('on'))).toEqual(
      voiced(withChord(DEFAULT_CHORDS, 2, 3), 2)[0].map((note) => `on ${note}`),
    )
    // Letting go picks the loop up where the bars are: nine seconds in, the second chord.
    notes.length = 0
    fireEvent.click(hold)
    advance(clock, 0.05)
    expect(hold.getAttribute('aria-pressed')).toBe('false')
    expect(chord(1).getAttribute('aria-current')).toBe('step')
    expect(notes.filter((note) => note.startsWith('on'))).toEqual(
      voiced(withChord(DEFAULT_CHORDS, 2, 3))[1].map((note) => `on ${note}`),
    )
  })

  it('points the arrows and Another at the chord that was clicked', () => {
    const edits: string[] = []
    render(<Strip enabled edits={edits} />)
    // Nothing plays and nothing was clicked: the first chord is the one.
    expect(chord(0).getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(chord(1))
    expect(chord(1).getAttribute('aria-pressed')).toBe('true')
    expect(chord(0).getAttribute('aria-pressed')).toBe('false')
    // Em sits between C and G on the ring.
    fireEvent.click(screen.getByTestId('chords-nudge-up'))
    expect(labels()).toEqual(['C', 'G', 'Am', 'F'])
    fireEvent.click(screen.getByTestId('chords-nudge-down'))
    fireEvent.click(screen.getByTestId('chords-nudge-down'))
    expect(labels()).toEqual(['C', 'C', 'Am', 'F'])
    fireEvent.click(screen.getByTestId('chords-another'))
    const replaced = labels()
    expect(replaced[1]).not.toBe('C')
    expect([replaced[0], replaced[2], replaced[3]]).toEqual(['C', 'Am', 'F'])
    expect(edits).toEqual(['Swap chord', 'Swap chord', 'Swap chord', 'Another chord'])
    // A second click lets go of it.
    fireEvent.click(chord(1))
    expect(chord(0).getAttribute('aria-pressed')).toBe('true')
  })

  it('composes four new chords', () => {
    const edits: string[] = []
    render(<Strip enabled edits={edits} />)
    fireEvent.click(screen.getByTestId('chords-generate'))
    const generated = labels()
    ;['C', 'Em', 'Am', 'F'].forEach((before, index) => expect(generated[index]).not.toBe(before))
    expect(edits).toEqual(['New chords'])
  })

  it('drifts: each time round one chord moves on, saved but not an undo step', () => {
    const edits: string[] = []
    const clock = { now: 50, tick: () => {} }
    let state = 9
    const random = () => (state = (Math.imul(state, 1664525) + 1013904223) >>> 0) / 4294967296
    render(<Strip enabled clock={clock} edits={edits} random={random} />)
    fireEvent.click(screen.getByTestId('chords-play'))
    const drift = screen.getByTestId('chords-drift')
    fireEvent.click(drift)
    expect(drift.getAttribute('aria-pressed')).toBe('true')
    for (let bar = 0; bar < 3; bar += 1) advance(clock, 8)
    expect(labels()).toEqual(['C', 'Em', 'Am', 'F'])
    expect(edits).toEqual([])
    // Round to the first chord again: the third has moved, the others have not.
    advance(clock, 8)
    const once = labels()
    expect(edits).toEqual(['Drift (no undo)'])
    expect([once[0], once[1], once[3]]).toEqual(['C', 'Em', 'F'])
    expect(once[2]).not.toBe('Am')
    // And the fourth the time after; home stays.
    for (let bar = 0; bar < 4; bar += 1) advance(clock, 8)
    const twice = labels()
    expect(edits).toEqual(['Drift (no undo)', 'Drift (no undo)'])
    expect(twice.slice(0, 3)).toEqual(once.slice(0, 3))
    expect(twice[3]).not.toBe('F')
    // A longer chord moves the place back in the loop; nothing came round, nothing drifts.
    for (let bar = 0; bar < 3; bar += 1) advance(clock, 8)
    expect(chord(3).getAttribute('aria-current')).toBe('step')
    fireEvent.change(select('chords-length'), { target: { value: '3' } })
    advance(clock, 0.05)
    expect(chord(1).getAttribute('aria-current')).toBe('step')
    expect(labels()).toEqual(twice)
    fireEvent.change(select('chords-length'), { target: { value: '2' } })
    advance(clock, 0.05)
    expect(labels()).toEqual(twice)
    expect(edits).toEqual(['Drift (no undo)', 'Drift (no undo)', 'Chord settings', 'Chord settings'])
    // Off, the loop is left as it stands.
    fireEvent.click(drift)
    for (let bar = 0; bar < 4; bar += 1) advance(clock, 8)
    expect(labels()).toEqual(twice)
    expect(edits).toHaveLength(4)
  })

  it("follows the scale bar's key, whether or not the keys are locked to it", () => {
    render(<Strip enabled />)
    fireEvent.change(screen.getByTestId('scale-root'), { target: { value: '2' } })
    fireEvent.change(screen.getByTestId('scale-name'), { target: { value: 'minor-pentatonic' } })
    expect(screen.getByTestId('scale-toggle').getAttribute('aria-pressed')).toBe('false')
    expect(screen.getByTestId('chords-key').textContent).toContain('D minor')
    expect(labels()).toEqual(['Dm', 'F', 'B♭', 'Gm'])
    expect(screen.getByTestId('chord-head-0').textContent).toBe('Dm')
  })

  it('colours one chord or all four', () => {
    render(<Strip enabled />)
    expect(options('chords-colour')).toEqual(['Triad', 'Sus 2', '6th', '7th', 'Add 9', '9th'])
    fireEvent.change(select('chord-colour-1'), { target: { value: '2' } })
    expect(labels()).toEqual(['C', 'Em7', 'Am', 'F'])
    // The four differ: the shared choice says so until it is used.
    expect(options('chords-colour')[0]).toBe('Mixed')
    expect(select('chords-colour').value).toBe('')
    fireEvent.change(select('chords-colour'), { target: { value: '2' } })
    expect(labels()).toEqual(['Cmaj7', 'Em7', 'Am7', 'Fmaj7'])
    expect(options('chords-colour')).toHaveLength(6)
    expect([0, 1, 2, 3].map((slot) => select(`chord-colour-${slot}`).value)).toEqual(['2', '2', '2', '2'])
  })

  it("takes a feel's rhythm and colours with it", () => {
    render(<Strip enabled />)
    expect(select('chords-rhythm').value).toBe('0')
    fireEvent.change(select('chords-colour'), { target: { value: '2' } })
    fireEvent.change(select('chords-feel'), { target: { value: '0' } })
    expect(select('chords-rhythm').value).toBe('4')
    fireEvent.change(select('chords-feel'), { target: { value: '2' } })
    expect(select('chords-rhythm').value).toBe('0')
    expect(options('chords-colour')).toEqual(['Spare', 'Full', 'Bells'])
    expect(select('chords-colour').value).toBe('2')
    // The Pärt feel is named by its two notes: the moving one and the triad note under it.
    expect(labels()).toEqual(['C · G', 'E · C', 'A · G', 'F · E'])
    // Its grid is the scale, a column a note, and a lit cell says which step it is.
    expect(
      [0, 1, 2, 3, 4, 5, 6].map((degree) => screen.getByTestId(`chord-head-${degree}`).textContent),
    ).toEqual(['C', 'D', 'E', 'F', 'G', 'A', 'B'])
    expect(cell(2, 5).textContent).toBe('6')
    fireEvent.change(select('chords-octave'), { target: { value: '4' } })
    expect(chord(0).title).toContain('C5')
  })
})
