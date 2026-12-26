// @vitest-environment jsdom
//
// The device strip: one channel at a time (the keys' instrument, a painted
// sound, the live input, the master), drawn left to right as a signal chain
// from its source to where it goes, block beside block. Runs on the library's recording mocks with the real committed
// engine.wasm and plate-reverb.wasm, like the engine's own tests.

import { readFileSync } from 'node:fs'
import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { useEffect, useState } from 'react'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import { AGENT_AUTHOR, findStripHost, type DeviceDescriptor, type ModulatedDevice } from '@kieranklaassen/live-mix'
import { missingNativeDescriptor } from '@kieranklaassen/live-mix/native'
import type { ProKnob } from '@kieranklaassen/live-mix/pro-ui'
import { KEY_TUNING_NOTES, KIT_INSTRUMENTS, STOCK_WASM_DEVICES, isKitInstrument, type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { DEVICE_SKINS, findInfo, infoProps, LiveMixProvider, type FrameScheduler } from '@kieranklaassen/live-mix/react'
import {
  FAKE_REVERB,
  FAKE_SYNTH,
  asAudioContext,
  createMockContext,
  type MockAnalyserNode,
  type MockAudioContext,
  type MockAudioNode,
  type MockAudioWorkletNode,
} from '@kieranklaassen/live-mix/testing'

import { DEFAULT_CHORDS, chordParameters, withChord, withColour, type ChordSetup } from '@/audio/chords'
import { noteName, voiceChords } from '@/audio/lilt/music'
import { standIn, standInFor } from '@/agent/testing-engine'
import {
  MASTER_LIMITER,
  MASTER_REVERB,
  MASTER_REVERB_DEVICE,
  PLATE_DEFAULTS,
  masterReverbOf,
  soundOps,
} from '@/audio/arrangement-score'
import { setKnobLfoOp } from '@/audio/knob-lfo'
import { REVERB_PARAMS, STRIP_LEVEL_MAX, createLiveControlSurface, reverbOf } from '@/audio/live-controls'
import { BRUSH_PINNED_INSERTS, BUILT_IN_INSTRUMENT, type LiveEngine } from '@/audio/live-engine'
import { DEFAULT_SCALE_LOCK, NoteRouter, type ScaleLock } from '@/audio/play-tools'
import { PERFORM_SPACE_REST, PERFORM_SPACE_WET, performedMix } from '@/audio/space-dial'
import { STRIP_TOOLS } from '@/audio/strip-tools'
import type { PluginHostState } from '@/audio/plugin-host'
import DeviceStrip, {
  DEVICE_CHANNELS,
  SQUARE_RANDOMIZE_ROWS,
  bringIntoBar,
  knobRows,
  type ActiveSound,
  type DeviceChannel,
  type LiveInputPanelProps,
  type PluginsProps,
} from '@/pages/live/device-strip'
import { CARRY_HOLD_MS } from '@/pages/live/channel-carry'
import { mergeOps } from '@/pages/live/channel-merge'
import { HEAD_PX, NOTE_PX, ROW_PX, chainText } from '@/pages/live/channel-panels'
import { instrumentChoices } from '@/pages/live/instrument-rack'
import { mapTargetFor } from '@/pages/live/map-targets'
import { DEFAULT_MASTER_SETTINGS } from '@/pages/live/master-controls'
import type { MidiMapLink } from '@/pages/live/midi-map-cell'
import { deviceKey, pickPrefs, resetPickPrefs } from '@/pages/live/pick-prefs'
import { VOICE_TAKES, type PlayVoice } from '@/pages/live/play-tools-bar'
import { halfCardWidth } from '@/pages/live/sound-pick'
import {
  effectsText,
  levelText,
  nameEnd,
  nameLines,
  strokesText,
  type MixChannel,
  type MixMerging,
  type MixProps,
} from '@/pages/live/mixer'
import type { RandomizeTools } from '@/pages/live/randomize'
import { TOOL_BAR_DB } from '@/pages/live/strip-tool-cells'
import { useChords } from '@/pages/live/use-chords'
import { UPRIGHT_PLATE_ROWS } from '@/pages/live/upright-plates'
import { SwitchedOffContext } from '@/pages/live/use-station-notes'
import {
  DEFAULT_DEVICE_ROWS,
  DEFAULT_MIX_ROWS,
  MIN_DEVICE_ROWS,
  type StripView,
} from '@/pages/live/workstation-layout'

import type { TuningChoice, TuningPick } from '@/pages/live/tuning-picker'

import { undescribedControls } from './info-coverage'
import { pieceTuningChoice } from './tuning-choice'
import { doubleClicks, drawn, handSets, pulls, sliderPart } from './pro-hand'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

afterEach(() => {
  cleanup()
  // Stars and recent picks are the page's own store, kept in the browser.
  window.localStorage.clear()
  resetPickPrefs()
})

const here = dirname(fileURLToPath(import.meta.url))
/** What the bar looks like: the sheet its rules are in. */
const BAR_CSS = readFileSync(join(here, '../pro/look/bar.css'), 'utf8')
let engineModule: WebAssembly.Module
let plateModule: WebAssembly.Module

const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(
    name,
    options,
  ) as unknown as AudioWorkletNode

beforeAll(async () => {
  engineModule = await WebAssembly.compile(await readFile(join(here, '../audio/engine.wasm')))
  plateModule = await WebAssembly.compile(
    await readFile(
      join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm'),
    ),
  )
})

async function buildEngine() {
  const { LiveEngine } = await import('@/audio/live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const live = await LiveEngine.create(asAudioContext(ctx) as AudioContext, {
    instrument: { wasm: engineModule, createNode: mockNodeFactory },
    plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
    // Every arrangement has the master's limiter, and node cannot load its module.
    register: (devices) => standInFor(devices, MASTER_LIMITER),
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

/** Frames that come only when a test calls `flush`: what is sampled on frames is read then. */
class ManualFrames implements FrameScheduler {
  private readonly pending = new Map<number, (timeMs: number) => void>()
  private next = 1

  request(callback: (timeMs: number) => void): unknown {
    this.pending.set(this.next, callback)
    return this.next++
  }

  cancel(handle: unknown): void {
    this.pending.delete(handle as number)
  }

  flush(timeMs: number): void {
    const callbacks = [...this.pending.values()]
    this.pending.clear()
    for (const callback of callbacks) callback(timeMs)
  }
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
  playable,
  notes = [],
  clock = { now: 0, tick: () => {} },
  edits = [],
  random,
  seed = 1,
  timeline = () => null,
  plugins = null,
  channel,
  onChannelChange,
  chainAsked,
  view,
  onViewChange,
  own = false,
  mix = {},
  samples,
  input = liveInput,
  masterGain = DEFAULT_MASTER_SETTINGS.masterGain,
  onMasterGain = () => {},
  frames,
  randomize,
  midiMap,
  open,
  onOpenChange,
  narrow,
  mixShown,
  voice,
  onTuningChange = () => {},
  keysTuning,
  soundTuning,
}: {
  /** Collects what the tuning picker sets, as the page hands it to the arrangement. */
  onTuningChange?: (next: TuningPick) => void
  /** The tunings of the Keys' instrument and of the painted sound alone, as the page hands them over; left out, their chains have none to choose. */
  keysTuning?: TuningChoice
  soundTuning?: TuningChoice
  /** The voice as a thing that plays the Keys, as the page hands it over; left out, a page with no Sing to offer. */
  voice?: PlayVoice
  /** What is left to chance about a stroke, as the page hands it over; left out, a painted sound's chain starts at its effects. */
  randomize?: RandomizeTools
  /** Whether the bar is open and what its fold cell calls, as the page hands them over; left out, a bar with no fold. */
  open?: boolean
  onOpenChange?: (open: boolean) => void
  /** Whether the Mix is on screen, as the page knows it; left out, whenever the bar is open on it. */
  mixShown?: boolean
  /** A narrow shell: the bar's side lies across its first row. */
  narrow?: boolean
  /** The way into MIDI Map mode, as the page hands it over. */
  midiMap?: MidiMapLink
  /** The frames meters are sampled on, when a test drives them; left out, the browser's. */
  frames?: FrameScheduler
  /** The channel the page keeps, when it does; left out, the strip keeps its own. */
  channel?: DeviceChannel
  onChannelChange?: (channel: DeviceChannel) => void
  /** How many times the page has asked for a chain itself. */
  chainAsked?: number
  /** The view the page keeps, when it does; left out, a page that starts in the chain, which most of these tests are about. */
  view?: StripView
  /** Leaves the view to the strip itself, which starts in the Mix. */
  own?: boolean
  onViewChange?: (view: StripView) => void
  /** What the page hands the Mix view; what is left out is an empty mix with the keys at unity. */
  mix?: Partial<MixProps>
  /** The browser's Samples list, as the page hands it to the Sound place; left out, a page with no browser to show. */
  samples?: { beside: boolean; onShow: () => void }
  /** The live input as the page has it. */
  input?: LiveInputPanelProps
  masterGain?: number
  onMasterGain?: (gain: number) => void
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
  /** The notes have an instrument to play though this page has no audio: a remote, which plays the main station's. */
  playable?: boolean
  /** Collects what reaches the instrument, as the page's router sends it. */
  notes?: string[]
  /** The chord player's clock, in seconds, and its timer: a test moves the one and calls the other. */
  clock?: { now: number; tick: () => void }
  /** Collects what the chord control writes back: each change's label. */
  edits?: string[]
  random?: () => number
  /** The piece's seed, which the drift is drawn from. */
  seed?: number
  /** Where the timeline is, in seconds since the piece began; null (as left out) while it does not play. */
  timeline?: (clock: number) => number | null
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
  const [tuning, setTuning] = useState<TuningPick>({ tuning: 'equal', root: null })
  const [latched, setLatched] = useState<readonly number[]>([])
  const [computerKeys, setComputerKeys] = useState(true)
  useEffect(() => router.onLatchedChange(() => setLatched(router.latched)), [router])
  useEffect(() => {
    // As the page does: a kit's keys are drums, and the lock leaves them alone.
    router.lock = scaleOn && !isKitInstrument(instrumentId) ? scale : null
  }, [router, scaleOn, scale, instrumentId])
  useEffect(() => {
    router.latch = latch
  }, [router, latch])
  const [pageView, setPageView] = useState<StripView>('chain')
  // And of the chord control, off the timeline, on the test's clock. The
  // page keeps the loop in the arrangement; here it is plain state.
  const [setup, setSetup] = useState<ChordSetup>(DEFAULT_CHORDS)
  const chords = useChords({
    setup,
    scale,
    seed,
    onSetupChange: (next, label) => {
      edits.push(label)
      setSetup(next)
    },
    canPlay: () => enabled,
    now: () => clock.now,
    timeline,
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
    <LiveMixProvider engine={live?.engine ?? null} arbiter={live?.arbiter ?? null} frame={frames}>
      {/* The switch is the top bar's: this one stands in for it. */}
      <button
        type="button"
        aria-pressed={computerKeys}
        onClick={() => setComputerKeys(!computerKeys)}
        data-testid="computer-keys-toggle"
        {...infoProps('Computer keys', 'Whether the letters play notes.')}
      />
      <DeviceStrip
        midiMap={midiMap}
        enabled={enabled}
        playable={playable}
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
        randomize={randomize}
        rows={rows}
        open={open}
        onOpenChange={onOpenChange}
        mixShown={mixShown}
        narrow={narrow}
        settings={{ ...DEFAULT_MASTER_SETTINGS, masterGain }}
        onChange={(field, value) => {
          if (field === 'masterGain') onMasterGain(value)
        }}
        onNoteOn={(noteId) => router.press('keys', noteId, null)}
        onMidiNoteOn={(noteId, _frequency, gain) => router.press('midi', noteId, gain)}
        onNoteOff={(noteId) => router.release('keys', noteId)}
        onMidiNoteOff={(noteId) => router.release('midi', noteId)}
        play={{
          latch,
          onLatchChange: setLatch,
          scaleOn,
          onScaleOnChange: setScaleOn,
          unlocked: isKitInstrument(instrumentId),
          scale,
          onScaleChange: setScale,
          tuning: pieceTuningChoice(tuning.tuning, {
            root: tuning.root,
            scale,
            onPick: (next) => {
              setTuning(next)
              onTuningChange(next)
            },
          }),
          latched,
          computerKeys,
          voice,
        }}
        chords={chords.tools}
        surface={surface}
        liveInput={input}
        instrumentId={instrumentId}
        instrumentLoadingId={loadingId}
        instrumentError={error}
        keysTuning={keysTuning}
        soundTuning={soundTuning}
        onInstrumentChange={onInstrumentChange}
        sound={sound}
        plugins={plugins}
        channel={channel}
        onChannelChange={onChannelChange}
        chainAsked={chainAsked}
        view={own ? undefined : (view ?? pageView)}
        onViewChange={(next) => {
          setPageView(next)
          onViewChange?.(next)
        }}
        mix={{
          channels: [],
          activeSampleId: null,
          onSelect: () => {},
          keys: { level: 1, pan: 0, onLevelChange: () => {}, onPanChange: () => {} },
          maxLevel: STRIP_LEVEL_MAX,
          ...mix,
        }}
        samples={samples}
      />
    </LiveMixProvider>
  )
}

/** The chain's channel picker: the lit second row of the left column. */
const picker = () => screen.getByTestId<HTMLSelectElement>('device-channel')
/** A sound in the picker stands under its own id; every other row under its channel's. */
const channelOf = (value: string) => (value.startsWith('sound') ? 'sound' : value)
/** Opens a channel's chain the way a person does, from the picker; `sound` is the first sound in it. */
function openChain(id: string) {
  const option = [...picker().options].find((entry) => channelOf(entry.value) === id)
  if (!option) throw new Error(`No ${id} in the channel picker`)
  fireEvent.change(picker(), { target: { value: option.value } })
}
/** The title the info view shows for an element. */
const infoOf = (element: Element) => findInfo(element, document.body)?.entry.title ?? ''
/** The bar's tabs, left to right. */
const tabs = () => [...screen.getByTestId('bar-places').children].map((tab) => tab.getAttribute('data-testid'))
/** The tab that is underlined: the place in view, and none of a folded bar. */
const pressed = () => tabs().filter((id) => screen.getByTestId(id!).getAttribute('aria-pressed') === 'true')
/** The channel whose chain shows, as the picker names it. */
const shownChain = () => channelOf(picker().value)

/** A press of a key in a picker's search field, where the focus is while a picker is open. */
function press(field: 'pick-search' | 'sound-search', key: string, shiftKey = false) {
  return act(async () => {
    fireEvent.keyDown(screen.getByTestId(field), { key, shiftKey })
  })
}

/**
 * Adds an effect the way a person does: opens the chain's picker with its
 * Add effect cell, types the effect's name and presses return.
 */
async function addEffect(chain: 'instrument' | 'sound' | 'input' | 'master', name: string) {
  fireEvent.click(screen.getByTestId(`${chain}-chain-add`))
  fireEvent.change(screen.getByTestId('pick-search'), { target: { value: name } })
  await press('pick-search', 'Enter')
}

/** The effect picker's rows, top to bottom, by registry id. */
const pickRows = () =>
  [...screen.getByTestId('pick-list').querySelectorAll('[role="option"]')].map((row) =>
    row.getAttribute('data-testid')!.replace('pick-row-', ''),
  )
/** The rows of the channel picker, top to bottom. */
const channelTabs = () => [...picker().options]
const headings = () => screen.queryAllByRole('heading').map((heading) => heading.textContent)
/** The blocks of the shown channel in the order they are drawn. */
const chainOrder = () =>
  [
    ...screen
      .getByTestId('device-chain')
      .querySelectorAll(
        'section.lm-device, section.lm-plate, [role="list"], .al-add',
      ),
  ]
    .filter((element) => !element.closest('[hidden]') && !element.parentElement!.closest('[role="list"]'))
    .map((element) => element.getAttribute('data-testid'))

describe('knobRows', () => {
  it('gives a knob three cells of height under the one-row title bar', () => {
    expect(knobRows(DEFAULT_DEVICE_ROWS)).toBe(4)
    expect(knobRows(7)).toBe(2)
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
  crashed: [],
  names: {},
  reasons: {},
  scanning: null,
  stopped: false,
  error: null,
  buffer: 'auto',
}

function hostProps(state: Partial<PluginHostState> = {}) {
  const onScan = vi.fn()
  const onRetry = vi.fn()
  const onStop = vi.fn()
  const onBufferChange = vi.fn()
  const plugins: PluginsProps = {
    state: { ...HOST_READY, ...state },
    onScan,
    onRetry,
    onStop,
    onBufferChange,
  }
  return { plugins, onScan, onRetry, onStop, onBufferChange }
}

describe('Plug-ins in the desktop app', () => {
  it('has no Plug-ins tab in a browser tab', () => {
    render(<Strip />)
    expect(channelTabs().map((entry) => entry.value)).not.toContain('plugins')
    expect(channelTabs()).toHaveLength(DEVICE_CHANNELS.length)
  })

  it('goes from the Mix to the plug-ins by a row of its own, and back with Mix', () => {
    const { rerender } = render(<Strip own />)
    // A browser tab has no host, so the Mix has no such row.
    expect(screen.queryByTestId('mix-open-plugins')).toBeNull()
    rerender(<Strip own plugins={hostProps().plugins} />)
    const door = screen.getByTestId('mix-open-plugins')
    expect(door.textContent).toBe('Plug-ins2')
    expect(infoOf(door)).toBe('Plug-ins')
    fireEvent.click(door)
    expect(shownChain()).toBe('plugins')
    expect(screen.getByTestId('plugin-host-status')).toBeTruthy()
    fireEvent.click(screen.getByTestId('strip-view-mix'))
    expect(screen.getByTestId('mixer')).toBeTruthy()
    expect(screen.getByTestId('mix-open-plugins')).toBeTruthy()
  })

  it('leaves the plug-ins for a chain the page asks for, the one it showed before them too', () => {
    const { plugins } = hostProps()
    const { rerender } = render(<Strip plugins={plugins} channel="sound" chainAsked={0} />)
    openChain('plugins')
    expect(shownChain()).toBe('plugins')
    // The page's channel has not changed: it only asked again, as a stroke double-clicked does.
    rerender(<Strip plugins={plugins} channel="sound" chainAsked={1} />)
    expect(shownChain()).toBe('sound')
    expect(screen.queryByTestId('plugin-host-status')).toBeNull()
    // Anything else the page renders the strip for leaves the plug-ins where they are.
    openChain('plugins')
    rerender(<Strip plugins={plugins} channel="sound" chainAsked={1} rows={DEFAULT_DEVICE_ROWS + 1} />)
    expect(shownChain()).toBe('plugins')
  })

  it('adds a Plug-ins tab after the channels, listing what the host found', () => {
    const { plugins } = hostProps()
    render(<Strip plugins={plugins} />)
    const tabs = channelTabs().map((entry) => entry.textContent)
    expect(tabs.at(-1)).toBe('Plug-ins')
    expect(tabs).toHaveLength(DEVICE_CHANNELS.length + 1)
    openChain('plugins')
    expect(shownChain()).toBe('plugins')
    // Not a channel: it has no strip to lay beside it.
    expect(screen.queryByTestId('mixer-strip-keys')).toBeNull()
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
  })

  it('scans again, or from scratch, and takes the buffer choice', () => {
    const { plugins, onScan, onBufferChange } = hostProps()
    render(<Strip plugins={plugins} />)
    openChain('plugins')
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
    openChain('plugins')
    expect(screen.getByTestId('plugin-host-status').textContent).toBe(
      'Scanning ValhallaVintageVerb.vst3',
    )
    expect((screen.getByTestId('plugin-host-scan') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('plugin-list').textContent).toContain(
      'Looking through the plug-in folders.',
    )
    // While it runs, Stop stands where Rescan all does, and ends it.
    expect(screen.queryByTestId('plugin-host-rescan')).toBeNull()
    expect(screen.queryByTestId('plugin-host-stopped')).toBeNull()
    const stop = screen.getByTestId('plugin-host-stop')
    expect(infoOf(stop)).toBe('Stop scan')
    fireEvent.click(stop)
    expect(scanning.onStop).toHaveBeenCalledTimes(1)

    // A scan that was stopped says so, and how to carry on.
    rerender(<Strip plugins={hostProps({ stopped: true }).plugins} />)
    expect(screen.queryByTestId('plugin-host-stop')).toBeNull()
    expect(screen.getByTestId('plugin-host-rescan')).toBeTruthy()
    expect(screen.getByTestId('plugin-host-stopped').textContent).toBe(
      'The scan was stopped. Scan carries on from there.',
    )

    rerender(<Strip plugins={hostProps({ failed: ['/plugins/Broken.vst3'] }).plugins} />)
    expect(screen.getByTestId('plugin-host-failed').textContent).toContain('1 could not be loaded')
    expect(screen.getByTestId('plugin-host-failed').textContent).toContain('Broken.vst3')
    expect(screen.queryByTestId('plugin-host-crashed')).toBeNull()
    // Nothing is said about why when the scan could not tell,
    expect(screen.queryByTestId('plugin-host-reason')).toBeNull()
    // and what it found wrong stands under the name when it could.
    const intel = 'It is built for Intel only, and this app runs as Apple silicon.'
    rerender(
      <Strip
        plugins={
          hostProps({
            failed: ['/plugins/Broken.vst3', '/plugins/Old.vst3'],
            reasons: { '/plugins/Old.vst3': intel },
          }).plugins
        }
      />,
    )
    const reason = screen.getByTestId('plugin-host-reason')
    expect(reason.textContent).toBe(intel)
    expect(infoOf(reason)).toBe('Why not')
    expect(reason.closest('li')?.textContent).toContain('Old.vst3')

    // What a scan left out is listed by the name the host gave it: an Audio
    // Unit is known by a code, not a file.
    const unit = 'AudioUnit:Effects/aufx,UAD1,UADx'
    const out = hostProps({
      failed: ['/plugins/Broken.vst3'],
      crashed: [unit, '/plugins/Stuck.vst3'],
      names: { [unit]: 'UAD Pure Plate' },
    })
    rerender(<Strip plugins={out.plugins} />)
    const leftOut = screen.getByTestId('plugin-host-crashed').textContent
    expect(leftOut).toContain('2 left out: crashed or never answered')
    expect(leftOut).toContain('UAD Pure Plate')
    expect(leftOut).toContain('Stuck.vst3')
    expect(leftOut).not.toContain('aufx')

    // Each has a Try again of its own, which asks for that one by its file.
    const again = screen.getAllByTestId('plugin-host-retry') as HTMLButtonElement[]
    expect(again.map((button) => button.getAttribute('aria-label'))).toEqual([
      'Try Broken.vst3 again',
      'Try UAD Pure Plate again',
      'Try Stuck.vst3 again',
    ])
    expect(infoOf(again[1])).toBe('Try again')
    fireEvent.click(again[1])
    expect(out.onRetry.mock.calls).toEqual([[unit]])

    // Not while a scan runs.
    rerender(
      <Strip
        plugins={hostProps({ status: 'scanning', crashed: [unit], names: { [unit]: 'UAD Pure Plate' } }).plugins}
      />,
    )
    expect((screen.getByTestId('plugin-host-retry') as HTMLButtonElement).disabled).toBe(true)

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
    // The status names the state and the line under it says the sentence, once.
    expect(screen.getByTestId('plugin-host-status').textContent).toBe('Stopped')
    expect(screen.getByRole('alert').textContent).toBe(
      'The plug-in host stopped. Restart the app to use plug-ins again.',
    )
    expect(screen.getByTestId('plugin-host').textContent?.split('The plug-in host stopped.')).toHaveLength(2)
    expect((screen.getByTestId('plugin-host-rescan') as HTMLButtonElement).disabled).toBe(true)
  })

  it('says so when no plug-in was found', () => {
    render(<Strip plugins={hostProps({ plugins: [] }).plugins} />)
    openChain('plugins')
    expect(screen.getByTestId('plugin-list').textContent).toContain('No plug-ins found')
    expect(screen.getByTestId('plugin-host-status').textContent).toBe(
      'Ready · 0 effects, 0 instruments',
    )
  })

  // The host says a plug-in's name where it can tell, and a name is not a
  // path: one with a slash in it was cut down to what came after the slash.
  it('names the plug-in a scan is on whole, though its name has a slash in it', () => {
    const { rerender } = render(
      <Strip plugins={hostProps({ status: 'scanning', scanning: 'Left/Right Swap', plugins: [] }).plugins} />,
    )
    openChain('plugins')
    expect(screen.getByTestId('plugin-host-status').textContent).toBe('Scanning Left/Right Swap')
    // A file is still named by the last part of its path, on either kind of machine.
    rerender(
      <Strip
        plugins={hostProps({ status: 'scanning', scanning: 'C:\\Plug-ins\\VST3\\Fake Verb.vst3', plugins: [] }).plugins}
      />,
    )
    expect(screen.getByTestId('plugin-host-status').textContent).toBe('Scanning Fake Verb.vst3')
    // An Audio Unit whose name the host could not tell is still named by its code.
    rerender(
      <Strip
        plugins={hostProps({ status: 'scanning', scanning: 'AudioUnit:Effects/aufx,Fake,Verb', plugins: [] }).plugins}
      />,
    )
    expect(screen.getByTestId('plugin-host-status').textContent).toBe('Scanning aufx,Fake,Verb')
  })

  // No folder was looked in when the host never started, or stopped: the
  // list said none was found in them all the same.
  it('does not say the folders had no plug-ins when the host is not running', () => {
    const problem = 'The plug-in host did not start: it was not built.'
    const { rerender } = render(
      <Strip plugins={hostProps({ status: 'failed', info: null, plugins: [], error: problem }).plugins} />,
    )
    openChain('plugins')
    expect(screen.getByTestId('plugin-list').textContent).not.toContain('No plug-ins found')
    expect(screen.getByTestId('plugin-list').textContent).toContain(
      'Nothing is listed: the plug-in host is not running.',
    )
    rerender(<Strip plugins={hostProps({ status: 'lost', plugins: [] }).plugins} />)
    expect(screen.getByTestId('plugin-list').textContent).not.toContain('No plug-ins found')
  })

  // A host that connected and then did not answer was called one that did not
  // start, over a line that said it did not answer.
  it('does not say a host that did not answer did not start', () => {
    const problem = 'The plug-in host did not answer: connection refused'
    render(<Strip plugins={hostProps({ status: 'failed', info: null, plugins: [], error: problem }).plugins} />)
    openChain('plugins')
    expect(screen.getByTestId('plugin-host-status').textContent).toBe('Not running')
    expect(screen.getByTestId('plugin-host-error').textContent).toBe(problem)
    expect(screen.getByTestId('plugin-host').textContent).not.toContain('did not start')
  })

  // Nothing looks through a folder while the page is only connecting: the
  // list and the Scan cell both spoke of a scan.
  it('speaks of no scan while the host is only connecting', () => {
    const { rerender } = render(
      <Strip plugins={hostProps({ status: 'connecting', info: null, plugins: [] }).plugins} />,
    )
    openChain('plugins')
    expect(screen.getByTestId('plugin-host-status').textContent).toBe('Starting the plug-in host…')
    expect(screen.getByTestId('plugin-list').textContent).toBe(
      'Plug-insNothing is listed yet: the plug-in host is starting.',
    )
    const scan = screen.getByTestId('plugin-host-scan') as HTMLButtonElement
    expect(scan.textContent).toBe('Scan')
    expect(scan.disabled).toBe(true)
    // A scan under way still says so in both.
    rerender(<Strip plugins={hostProps({ status: 'scanning', plugins: [] }).plugins} />)
    expect(screen.getByTestId('plugin-list').textContent).toContain('Looking through the plug-in folders.')
    expect(screen.getByTestId('plugin-host-scan').textContent).toBe('Scanning…')
  })

  it('offers a plug-in instrument in the list and a plug-in effect in every picker, once there is audio', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, `native:${FAKE_SYNTH.id}`, 'Fake Synth', 'instrument')
    registerFake(live, ctx, `native:${FAKE_REVERB.id}`, 'Fake Verb', 'plugin')
    render(<Strip live={live} plugins={hostProps().plugins} />)
    // The instrument picker lists it, and has the plug-ins as a family of their own.
    fireEvent.click(screen.getByTestId('instrument-name'))
    expect(screen.getByTestId(`instrument-native:${FAKE_SYNTH.id}`).textContent).toContain('Fake Synth')
    fireEvent.click(screen.getByTestId('sound-filter-plugins'))
    expect(within(screen.getByTestId('instrument-list')).getAllByRole('option')).toHaveLength(1)
    await press('sound-search', 'Escape')
    // The effect picker has it under Plug-ins, and chips for the built-in ones and the plug-ins.
    fireEvent.click(screen.getByTestId('instrument-chain-add'))
    expect(screen.getByTestId('instrument-chain-add-context-builtin')).toBeTruthy()
    fireEvent.click(screen.getByTestId('instrument-chain-add-context-format:Plug-ins'))
    expect(pickRows()).toEqual([`native:${FAKE_REVERB.id}`])
    expect(screen.getByTestId('pick-detail').textContent).toContain('Fake Verb')
    await press('pick-search', 'Enter')
    await waitFor(() =>
      expect(live.synth.strip.inserts.map((d) => d.id)).toEqual([`native:${FAKE_REVERB.id}`]),
    )
    expect(screen.getByRole('heading', { name: 'Fake Verb' })).toBeTruthy()
  })

  it('says in the info view what the Plug-ins tab is', () => {
    const { container } = render(<Strip plugins={hostProps().plugins} />)
    openChain('plugins')
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('DeviceStrip before audio starts', () => {
  it('shows the Keys channel with its instrument locked, and the keyboard and MIDI', () => {
    render(<Strip />)
    expect(DEVICE_CHANNELS.map((channel) => channel.id)).toEqual([
      'instrument',
      'sound',
      'input',
      'master',
    ])
    expect(shownChain()).toBe('instrument')
    // The Instrument block names the sine; there is nothing to pick from until there is an engine.
    const block = within(screen.getByTestId('device-instrument'))
    expect(screen.getByTestId('instrument-name').textContent).toBe('Sine')
    expect(block.getAllByRole('button').every((button) => (button as HTMLButtonElement).disabled)).toBe(true)
    fireEvent.click(screen.getByTestId('instrument-name'))
    expect(screen.queryByTestId('sound-picker')).toBeNull()
    expect(screen.queryByTestId('instrument-panel')).toBeNull()
    expect(screen.queryByTestId('instrument-chain')).toBeNull()
    expect(screen.getByTestId('device-keyboard')).toBeTruthy()
    expect(screen.getByTestId('device-midi')).toBeTruthy()
    expect(screen.getByTestId('note-sources').hidden).toBe(false)
  })

  it('names the chain it shows at the end of the tabs, and lists the channels the way the Mix orders them', () => {
    render(<Strip />)
    expect(picker().getAttribute('aria-label')).toBe('Channel whose chain shows')
    expect(within(screen.getByTestId('bar-tabs')).getByTestId('device-channel')).toBe(picker())
    expect(picker().closest('label')!.textContent).toContain('Chain of')
    // No sound in hand: the painted sounds stand as Sound, whose chain asks for one.
    expect(channelTabs().map((entry) => [entry.value, entry.textContent])).toEqual([
      ['sound', 'Sound'],
      ['instrument', 'Keys'],
      ['input', 'Mic'],
      ['master', 'Master'],
    ])
    expect(shownChain()).toBe('instrument')
    const chain = screen.getByRole('region', { name: 'Keys chain' })
    expect(chain).toBe(screen.getByTestId('device-chain'))
    openChain('master')
    expect(screen.getByRole('region', { name: 'Master chain' })).toBe(chain)
  })

  it('stands the strip of the channel at the left of its chain', () => {
    render(<Strip />)
    const side = within(screen.getByTestId('chain-side'))
    const keys = side.getByTestId('mixer-strip-keys')
    expect(keys.hasAttribute('data-side')).toBe(true)
    expect(sliderPart(within(keys).getByTestId('mixer-strip-keys-fader')).getAttribute('aria-label')).toBe('Keys level')
    expect(sliderPart(within(keys).getByTestId('mixer-strip-keys-pan')).getAttribute('aria-label')).toBe('Keys pan')
    // The tab over it says whose it is: the strip has no name of its own here.
    expect(within(keys).queryByTestId('mixer-strip-keys-name')).toBeNull()
    // The way into the chain is for the Mix: here the chain is already open.
    expect(side.queryByTestId('mix-open-chain-keys')).toBeNull()
    openChain('input')
    expect(side.queryByTestId('mixer-strip-keys')).toBeNull()
    expect(side.getByTestId('mixer-strip-mic')).toBeTruthy()
    openChain('master')
    expect(side.getByTestId('mixer-strip-master')).toBeTruthy()
    // Strokes with no sound in hand has no strip to show, and leaves no empty place for one.
    openChain('sound')
    expect(screen.queryByTestId('chain-side')).toBeNull()
  })

  it('draws the Keys channel left to right: sources, play, chords, instrument, out', () => {
    render(<Strip />)
    expect(headings()).toEqual(['Play', 'Chords', 'Instrument', 'Out'])
    // Notes travel as far as the instrument, audio from there on. The keyboard
    // and MIDI are two sources side by side, with nothing between them.
    expect(chainOrder()).toEqual([
      'device-play',
      'device-chords',
      'device-instrument',
      'device-out',
    ])
    // Latch and Scale are their own block now, not part of the keyboard.
    expect(within(screen.getByTestId('device-play')).getByTestId('play-tools')).toBeTruthy()
    expect(within(screen.getByTestId('device-keyboard')).queryByTestId('play-tools')).toBeNull()
  })

  it('ends a channel in an Out block that leads to the Master', () => {
    render(<Strip />)
    const out = screen.getByTestId('device-out')
    // Under the way on: the level that leaves on its scale, and the highest peak as a number.
    expect(out.textContent).toBe('OutTo Master0−12−24−36−48−60−∞ dB')
    expect(within(out).getByRole('meter', { name: 'Keys output level' })).toBeTruthy()
    expect(within(out).getByTestId('out-peak-instrument').textContent).toBe('−∞ dB')
    fireEvent.click(within(out).getByTestId('flow-to-master'))
    expect(shownChain()).toBe('master')
    expect(screen.getByTestId('device-chain').getAttribute('data-channel')).toBe('master')
    // The Master goes nowhere else: its Out says where the sound leaves.
    expect(screen.queryByTestId('flow-to-master')).toBeNull()
    expect(screen.getByTestId('device-out').textContent).toBe('OutSpeakers0−12−24−36−48−60−∞ dB')
  })

  it('starts the Master with what arrives there, each a way back to its channel', () => {
    render(<Strip />)
    openChain('master')
    const arriving = within(screen.getByTestId('device-in')).getAllByRole('button')
    // Every painted sound arrives there; the press shows the chain of the one in hand.
    expect(arriving.map((entry) => entry.textContent)).toEqual(['Keys', 'Sounds', 'Mic'])
    expect(arriving.map((entry) => entry.title)).toEqual(['Show the Keys channel', 'Show the chain of the sound in hand', 'Show the Mic channel'])
    expect(arriving.map((entry) => entry.getAttribute('data-testid'))).toEqual(['flow-in-instrument', 'flow-in-sound', 'flow-in-input'])
    expect(chainOrder()).toEqual([
      'device-in',
      'device-master',
      'device-out',
    ])
    fireEvent.click(screen.getByTestId('flow-in-input'))
    expect(shownChain()).toBe('input')
    expect(chainOrder()).toEqual(['device-live-input', 'device-out'])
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
    expect(shownChain()).toBe('instrument')
  })

  it('draws no arrow between the blocks of a chain, and no legend of arrows under the strip', () => {
    const { rerender } = render(<Strip rows={8} />)
    for (const channel of ['instrument', 'input', 'master'] as const) {
      openChain(channel)
      const chain = screen.getByTestId('device-chain')
      expect(chain.querySelector('.al-arrow')).toBeNull()
      // Where the sound comes from and goes is said in the first block and the last, and nowhere between them.
      const ways = [...chain.querySelectorAll('.al-flow')]
      expect(ways.map((way) => way.getAttribute('data-testid'))).toEqual(
        channel === 'master' ? ['flow-in-instrument', 'flow-in-sound', 'flow-in-input', 'flow-to-speakers'] : ['flow-to-master'],
      )
      expect(ways.every((way) => way.closest('[data-testid="device-in"], [data-testid="device-out"]'))).toBe(true)
    }
    expect(screen.queryByTestId('flow-legend')).toBeNull()
    rerender(<Strip rows={DEFAULT_DEVICE_ROWS} />)
    expect(screen.queryByTestId('flow-legend')).toBeNull()
  })

  it('switches channel and keeps the keyboard and MIDI mounted, out of sight', () => {
    render(<Strip />)
    const keyboard = screen.getByTestId('device-keyboard')
    const midi = screen.getByTestId('device-midi')
    openChain('master')
    expect(shownChain()).toBe('master')
    expect(screen.getByTestId('device-chain').getAttribute('data-channel')).toBe('master')
    // The keyboard is the Keys channel's source: no other channel shows it.
    expect(headings()).toEqual(['In', 'Master gain', 'Out'])
    expect(within(screen.getByTestId('device-chain')).queryByTestId('note-sources')).toBeNull()
    expect(screen.queryByTestId('master-chain')).toBeNull()
    openChain('input')
    expect(screen.getByTestId('device-live-input')).toBeTruthy()
    expect(headings()).toEqual(['Live input', 'Out'])
    openChain('sound')
    expect(screen.getByTestId('device-chain').textContent).toContain('Pick a sound to give it its own effects')
    expect(headings()).toEqual([])
    expect(screen.getByTestId('device-keyboard')).toBe(keyboard)
    expect(screen.getByTestId('device-midi')).toBe(midi)
    openChain('instrument')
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

  it('has no fold cell until the page hands it a way to fold', () => {
    render(<Strip />)
    expect(screen.queryByTestId('bar-fold')).toBeNull()
    expect(screen.getByTestId('bar-tabs').hasAttribute('data-folded')).toBe(false)
  })

  it('folds to the row of its tabs, and keeps everything in it mounted', () => {
    const onOpenChange = vi.fn()
    const { rerender, container } = render(<Strip open onOpenChange={onOpenChange} />)
    const keyboard = screen.getByTestId('device-keyboard')
    const fold = screen.getByTestId('bar-fold')
    expect(fold.getAttribute('aria-expanded')).toBe('true')
    expect(fold.getAttribute('aria-controls')).toBe('device-body')
    fireEvent.click(fold)
    expect(onOpenChange).toHaveBeenLastCalledWith(false)

    rerender(<Strip open={false} onOpenChange={onOpenChange} />)
    const row = screen.getByTestId('bar-tabs')
    expect(row.hasAttribute('data-folded')).toBe(true)
    // The four tabs stay, with what stands beside each. None is underlined, since none shows, and what acts on a view goes with the view.
    expect(tabs()).toEqual(['strip-view-mix', 'bar-place-sound', 'bar-place-instrument', 'bar-place-input'])
    expect(screen.getByTestId('bar-place-instrument').textContent).toBe('KeysSine')
    expect(pressed()).toEqual([])
    for (const id of ['device-channel', 'mix-reset-peaks', 'mix-soloed']) expect(within(row).queryByTestId(id), id).toBeNull()
    // The body is out of sight and out of the tab order, and nothing in it was thrown away.
    expect(container.querySelector<HTMLElement>('#device-body')?.hidden).toBe(true)
    expect(screen.getByTestId('device-keyboard')).toBe(keyboard)
    // The cell at the end of the row opens the bar where it was.
    const unfold = within(row).getByTestId('bar-fold')
    expect(unfold.getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(unfold)
    expect(onOpenChange).toHaveBeenLastCalledWith(true)
    expect(undescribedControls(container)).toEqual([])
  })

  it('opens from its folded row at the tab that is pressed', () => {
    const onOpenChange = vi.fn()
    const { rerender } = render(<Strip open={false} onOpenChange={onOpenChange} />)
    fireEvent.click(screen.getByTestId('bar-place-input'))
    expect(onOpenChange).toHaveBeenCalledTimes(1)
    expect(onOpenChange).toHaveBeenLastCalledWith(true)
    rerender(<Strip open onOpenChange={onOpenChange} />)
    expect(shownChain()).toBe('input')
    expect(pressed()).toEqual(['bar-place-input'])
    // The Mix the same way, and a tab of an open bar folds nothing.
    rerender(<Strip open={false} onOpenChange={onOpenChange} />)
    fireEvent.click(screen.getByTestId('strip-view-mix'))
    expect(onOpenChange).toHaveBeenCalledTimes(2)
    rerender(<Strip open onOpenChange={onOpenChange} />)
    expect(screen.getByTestId('mixer')).toBeTruthy()
    expect(pressed()).toEqual(['strip-view-mix'])
    fireEvent.click(screen.getByTestId('bar-place-instrument'))
    expect(onOpenChange).toHaveBeenCalledTimes(2)
  })

  it('leaves the chain the whole width in a narrow shell, with its strip left to the Mix', () => {
    const { container, rerender } = render(<Strip narrow open onOpenChange={() => {}} rows={8} />)
    // The four places, whose chain it is and the fold are in the one row over it, as in a wide shell,
    const row = within(screen.getByTestId('bar-tabs'))
    expect(tabs()).toEqual(['strip-view-mix', 'bar-place-sound', 'bar-place-instrument', 'bar-place-input'])
    expect(row.getByTestId('device-channel')).toBe(picker())
    expect(row.getByTestId('bar-fold')).toBeTruthy()
    // the strip is left to the Mix, and the label no longer speaks of it,
    expect(screen.queryByTestId('chain-side')).toBeNull()
    const said = () => findInfo(picker(), container)?.entry.text
    expect(said()).not.toContain('its strip from the Mix')
    // and the row takes nothing from the knobs: the rows handed over are the view's own, in either shell.
    expect(screen.getByTestId('device-chain').style.getPropertyValue('--lm-rack-rows')).toBe('2')
    expect(undescribedControls(container)).toEqual([])
    rerender(<Strip open onOpenChange={() => {}} rows={8} />)
    expect(screen.getByTestId('chain-side')).toBeTruthy()
    expect(said()).toContain('its strip from the Mix')
    expect(screen.getByTestId('device-chain').style.getPropertyValue('--lm-rack-rows')).toBe('2')
  })

  it('has what acts on every strip at the end of the row of tabs while the Mix shows', () => {
    const { container } = render(<Strip narrow view="mix" open onOpenChange={() => {}} />)
    const row = screen.getByTestId('bar-tabs')
    // The Mix is the underlined one of the four tabs: the row has no title besides.
    expect(pressed()).toEqual(['strip-view-mix'])
    expect(screen.queryAllByRole('heading')).toEqual([])
    // Nothing is soloed, so nothing is said of it; the reset is there, a sign where the row is a phone's, with its name said.
    expect(within(row).queryByTestId('mix-soloed')).toBeNull()
    expect(within(row).queryByTestId('mix-clear-solo')).toBeNull()
    const reset = within(row).getByTestId('mix-reset-peaks')
    expect(reset.querySelector('svg')).not.toBeNull()
    expect(reset.getAttribute('aria-label')).toBe('Reset the peak of every strip')
    expect(findInfo(reset, container)?.entry.text).toContain('Resets the peak number of every strip at once')
    // The fold is the last thing in the row.
    expect([...row.querySelectorAll('button')].at(-1)).toBe(within(row).getByTestId('bar-fold'))
    expect(undescribedControls(container)).toEqual([])
  })

  it.each(DEVICE_CHANNELS.map(({ id }) => id))(
    'says in the info view what every control of the %s chain does, before audio',
    (id) => {
      const { container } = render(<Strip />)
      openChain(id)
      expect(undescribedControls(container)).toEqual([])
    },
  )
})

describe('DeviceStrip where the instrument is another station\'s', () => {
  it('plays the keys and the chords with no audio of its own, and leaves the rest locked', () => {
    const notes: string[] = []
    render(<Strip playable notes={notes} />)
    fireEvent.keyDown(window, { key: 'k' })
    fireEvent.keyUp(window, { key: 'k' })
    expect(notes).toEqual(['on 60', 'off 60'])
    // A key on screen is pressed with the pointer too, and the chords can be set playing.
    expect(screen.getByRole<HTMLButtonElement>('button', { name: 'k', hidden: true }).disabled).toBe(false)
    expect(screen.getByTestId<HTMLButtonElement>('chords-play').disabled).toBe(false)
    // The instrument is not this page's to pick: its block stays locked, as before audio starts.
    const block = within(screen.getByTestId('device-instrument'))
    expect(block.getAllByRole('button').every((button) => (button as HTMLButtonElement).disabled)).toBe(true)
  })
})

describe('Playing tools on the keyboard', () => {
  // The keys are in the sheet of what plays the Keys, which is closed: they are there all the same.
  const key = (letter: string) => screen.getByRole('button', { name: letter, hidden: true })
  const tap = (letter: string) => {
    fireEvent.keyDown(window, { key: letter })
    fireEvent.keyUp(window, { key: letter })
  }

  it('lays the letters out A to L, with O and P above', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} />)
    for (const letter of ['k', 'o', 'l', 'p']) tap(letter)
    expect(notes).toEqual(['on 60', 'off 60', 'on 61', 'off 61', 'on 62', 'off 62', 'on 63', 'off 63'])
    // Each has a key on screen too, named for the note it plays.
    expect(key('l').getAttribute('data-note')).toBe('62')
    expect(key('p').getAttribute('data-note')).toBe('63')
  })

  it('stops playing the letters while the computer keyboard is off, and plays them again once it is on', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} />)
    const toggle = screen.getByTestId('computer-keys-toggle')
    expect(toggle.getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(toggle)
    expect(toggle.getAttribute('aria-pressed')).toBe('false')
    tap('a')
    tap('l')
    expect(notes).toEqual([])
    // The keys on screen stay there to be played by hand, and the sheet says where the letters are switched on again.
    expect(key('a').hasAttribute('disabled')).toBe(false)
    expect(screen.getByTestId('device-keyboard').textContent).toContain('Computer keys off')
    expect(screen.getByTestId('device-keyboard').textContent).toContain('The cell left of Key Map lets the letters play.')
    fireEvent.click(toggle)
    tap('a')
    expect(notes).toEqual(['on 48', 'off 48'])
  })

  it('lets go of a letter that is held when the computer keyboard is turned off', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} />)
    fireEvent.keyDown(window, { key: 'd' })
    expect(notes).toEqual(['on 52'])
    fireEvent.click(screen.getByTestId('computer-keys-toggle'))
    expect(notes).toEqual(['on 52', 'off 52'])
    // Its key-up, when it comes, has nothing left to end.
    fireEvent.keyUp(window, { key: 'd' })
    expect(notes).toEqual(['on 52', 'off 52'])
  })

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

  it('leaves the keys of a kit as they are with the scale lock on: none is dimmed, and each plays its own drum', () => {
    expect(KIT_INSTRUMENTS.length).toBeGreaterThan(0)
    for (const kit of KIT_INSTRUMENTS) {
      const notes: string[] = []
      const { rerender, unmount } = render(<Strip enabled notes={notes} instrumentId={kit} />)
      fireEvent.click(screen.getByTestId('scale-toggle'))
      // The lock is on, for whatever instrument comes after the kit.
      expect(screen.getByTestId('scale-toggle').getAttribute('aria-pressed'), kit).toBe('true')
      // C sharp is not in C major: on a kit it is a drum of its own, and its key says so.
      expect(key('w').className, kit).not.toContain('opacity-60')
      expect(key('w').getAttribute('data-note'), kit).toBe('49')
      tap('w')
      expect(notes, kit).toEqual(['on 49', 'off 49'])

      // An instrument with pitches for keys is locked again as soon as it is under them.
      rerender(<Strip enabled notes={notes} instrumentId={BUILT_IN_INSTRUMENT} />)
      expect(key('w').className, kit).toContain('opacity-60')
      expect(key('w').getAttribute('data-note'), kit).toBe('48')
      notes.length = 0
      tap('w')
      expect(notes, kit).toEqual(['on 48', 'off 48'])
      unmount()
    }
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
      openChain(id)
      // The keys are in a sheet of their own, closed here: no channel shows them, and every one is played.
      expect(screen.getByTestId('inputs-sheet').parentElement!.hidden).toBe(true)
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
    openChain('master')
    // The Play block belongs to the Keys channel; what it set goes on applying.
    expect(screen.queryByTestId('play-tools')).toBeNull()
    // An octave up, C sharp locked to C, and held.
    tap('w')
    expect(notes).toEqual(['on 60'])
    openChain('instrument')
    expect(screen.getByTestId('latch-toggle').getAttribute('aria-pressed')).toBe('true')
    expect(key('a').hasAttribute('data-latched')).toBe(true)
    openChain('input')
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
        fireEvent.click(within(screen.getByTestId('device-midi')).getByRole('button', { name: 'Connect MIDI', hidden: true }))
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
        openChain(id)
        expect(screen.getByTestId('device-midi').closest('[hidden]')).toBeTruthy()
        notes.length = 0
        send(0x90, 64, 100)
        send(0x80, 64, 0)
        expect(notes).toEqual(['on 64', 'off 64'])
      }
      // Back on Keys the same port is still the one picked.
      openChain('instrument')
      expect((screen.getByTestId('midi-input-select') as HTMLSelectElement).value).toBe(port.id)
      expect(requestMIDIAccess).toHaveBeenCalledTimes(1)
    } finally {
      delete (navigator as { requestMIDIAccess?: unknown }).requestMIDIAccess
    }
  })

  it('keeps what plays the Keys in a sheet that Set up inputs opens, and Close, Escape and a press beside it close', () => {
    render(<Strip enabled />)
    const sheet = screen.getByTestId('inputs-sheet')
    const ground = sheet.parentElement!
    // Out of the chain, and there all the same while it is closed.
    expect(within(screen.getByTestId('device-chain')).queryByTestId('device-keyboard')).toBeNull()
    expect(within(sheet).getByTestId('device-keyboard')).toBeTruthy()
    expect(within(sheet).getByTestId('device-midi')).toBeTruthy()
    expect(ground.hidden).toBe(true)
    const open = screen.getByTestId('inputs-open')
    expect(open.getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(open)
    expect(ground.hidden).toBe(false)
    expect(open.getAttribute('aria-expanded')).toBe('true')
    expect(screen.getByRole('dialog', { name: 'What plays the Keys' })).toBe(sheet)
    expect(document.activeElement).toBe(screen.getByTestId('inputs-close'))
    // A window as Settings is: a cross, which is read out as Close, one kind of button, and nothing at the foot.
    const close = within(sheet).getByRole('button', { name: 'Close' })
    expect(close).toBe(screen.getByTestId('inputs-close'))
    expect(close.classList.contains('al-panel__close')).toBe(true)
    expect(sheet.classList.contains('al-panel')).toBe(true)
    expect(sheet.querySelector('.lm-kept-sheet__foot')).toBeNull()
    expect(sheet.querySelector('.lm-button, .lm-plain-action')).toBeNull()
    expect(undescribedControls(sheet)).toEqual([])
    fireEvent.click(screen.getByTestId('inputs-close'))
    expect(ground.hidden).toBe(true)
    fireEvent.click(open)
    fireEvent.keyDown(window, { key: 'Escape' })
    expect(ground.hidden).toBe(true)
    fireEvent.click(open)
    // A press inside the sheet leaves it open; one on the ground beside it closes it.
    fireEvent.mouseDown(sheet)
    expect(ground.hidden).toBe(false)
    fireEvent.mouseDown(ground)
    expect(ground.hidden).toBe(true)
  })

  it('makes Play a little wider in the two lowest bars, where the key, the scale and the tuning stand on one row', () => {
    const { rerender } = render(<Strip enabled rows={8} />)
    const wide = () => /w-\[(\d+)px\]/.exec(screen.getByTestId('device-play').className)?.[1]
    expect(wide()).toBe('240')
    rerender(<Strip enabled rows={7} />)
    expect(wide()).toBe('260')
    rerender(<Strip enabled rows={MIN_DEVICE_ROWS} />)
    expect(wide()).toBe('260')
  })

  it('picks the tuning beside the key and scale, from all there are, and says what one hears in the one picked', () => {
    const onTuningChange = vi.fn()
    const { container } = render(<Strip enabled onTuningChange={onTuningChange} />)
    const cell = screen.getByTestId('scale-tuning')
    const text = () => findInfo(cell, document.body)?.entry.text ?? ''
    // On the line under the key and the scale.
    const rows = screen.getByTestId('scale-name').closest('.al-play__rows')!
    expect(rows.contains(cell)).toBe(true)
    expect(screen.getByTestId('scale-name').compareDocumentPosition(cell)).toBe(Node.DOCUMENT_POSITION_FOLLOWING)
    expect(cell.textContent).toContain('Equal')
    expect(infoOf(cell)).toBe('Tuning')
    expect(undescribedControls(container)).toEqual([])

    const take = (tuning: string) => {
      fireEvent.click(cell)
      fireEvent.click(screen.getByTestId(`scale-tuning-row-${tuning}`))
      expect(undescribedControls(document.body)).toEqual([])
      fireEvent.click(screen.getByTestId('scale-tuning-take'))
    }
    take('just')
    expect(onTuningChange).toHaveBeenLastCalledWith({ tuning: 'just', root: null })
    expect(cell.textContent).toContain('Just')
    expect(text()).toContain(KEY_TUNING_NOTES.just.about)
    take('slendro')
    expect(onTuningChange).toHaveBeenLastCalledWith({ tuning: 'slendro', root: null })
    expect(text()).toContain(KEY_TUNING_NOTES.slendro.about)
    expect(undescribedControls(container)).toEqual([])
  })

  it('has the tuning of the instrument alone in its block, under the presets', () => {
    const onPick = vi.fn()
    const own: TuningChoice = { ...pieceTuningChoice('just'), of: 'Sine', picked: null, onPick }
    const { container } = render(<Strip enabled keysTuning={own} />)
    const cell = screen.getByTestId('keys-tuning')
    expect(cell.closest('[data-testid="device-instrument"]')).not.toBeNull()
    expect(cell.textContent).toContain('As the piece')
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(cell)
    fireEvent.doubleClick(screen.getByTestId('keys-tuning-row-rast'))
    expect(onPick).toHaveBeenCalledExactlyOnceWith({ tuning: 'rast', root: null })
  })

  it('names in the Play block what plays the Keys now: the computer keys lit while they play', () => {
    render(<Strip enabled />)
    expect(screen.getByTestId('played-from-keys').hasAttribute('data-on')).toBe(true)
    expect(screen.getByTestId('played-from-keys').textContent).toBe('Computer keys')
    // What does not play says so in words: it is not there, or it is off.
    expect(screen.getByTestId('played-from-midi').hasAttribute('data-on')).toBe(false)
    expect(screen.getByTestId('played-from-midi').textContent).toBe('No MIDI')
    // No Push on offer here: it is not named.
    expect(screen.queryByTestId('played-from-push')).toBeNull()
    fireEvent.click(screen.getByTestId('computer-keys-toggle'))
    expect(screen.getByTestId('played-from-keys').hasAttribute('data-on')).toBe(false)
    expect(screen.getByTestId('played-from-keys').textContent).toBe('Computer keys off')
  })

  it('has Voice among what plays the Keys as the one that is switched there, on Sing\'s own switch', () => {
    const onChange = vi.fn()
    const onSetUp = vi.fn()
    const voice = (over: Partial<PlayVoice> = {}): PlayVoice => ({ on: false, busy: false, takes: 'keys', onChange, onSetUp, ...over })
    const infoText = (element: Element) => findInfo(element, document.body)?.entry.text ?? ''
    // A page with no Sing to offer, as a remote is: no Voice, in the block or in the sheet.
    const { rerender, container } = render(<Strip enabled />)
    expect(screen.queryByTestId('played-from-voice')).toBeNull()
    expect(screen.queryByTestId('device-voice')).toBeNull()

    rerender(<Strip enabled voice={voice()} />)
    const tick = () => screen.getByTestId<HTMLButtonElement>('played-from-voice')
    // Under the three that are lit by what is plugged in, which nobody presses: a tick beside the way to set all of them up.
    expect(screen.getByTestId('played-from').contains(tick())).toBe(false)
    expect(tick().nextElementSibling).toBe(screen.getByTestId('inputs-open'))
    expect(tick().textContent).toBe('Voice')
    expect(tick().getAttribute('aria-pressed')).toBe('false')
    expect(infoOf(tick())).toBe('Voice')
    expect(infoText(tick())).toContain('This is Sing, in the Record panel of the Mic: the same switch')
    // The microphone itself is in no take while it plays the Keys.
    expect(infoText(tick())).toContain(VOICE_TAKES.keys)
    fireEvent.click(tick())
    expect(onChange).toHaveBeenLastCalledWith(true)

    rerender(<Strip enabled voice={voice({ on: true })} />)
    expect(tick().getAttribute('aria-pressed')).toBe('true')
    expect(infoText(tick())).toContain('On: your voice plays the Keys.')
    fireEvent.click(tick())
    expect(onChange).toHaveBeenLastCalledWith(false)
    // The voice asked for too, or sung into a second device: what Keep and Record take is said as it stands.
    rerender(<Strip enabled voice={voice({ on: true, takes: 'voice' })} />)
    expect(infoText(tick())).toContain(VOICE_TAKES.voice)
    rerender(<Strip enabled voice={voice({ on: true, takes: 'first' })} />)
    expect(infoText(tick())).toContain(VOICE_TAKES.first)

    // While the input is opened for it, and before audio has started, there is nothing to press.
    rerender(<Strip enabled voice={voice({ busy: true })} />)
    expect(tick().disabled).toBe(true)
    expect(tick().getAttribute('aria-busy')).toBe('true')
    rerender(<Strip enabled voice={voice({ disabled: true })} />)
    expect(tick().disabled).toBe(true)
    expect(infoText(tick())).toContain('Waits for the audio engine')

    // In the sheet of what plays the Keys it is a part like the others, with the same switch and the way to Sing.
    rerender(<Strip enabled voice={voice({ on: true })} />)
    fireEvent.click(screen.getByTestId('inputs-open'))
    const part = screen.getByTestId('device-voice')
    expect(within(screen.getByTestId('note-sources')).getByTestId('device-voice')).toBe(part)
    expect(within(part).getByRole('heading', { name: 'Voice' })).toBeTruthy()
    expect(within(part).getByText('Playing the Keys').hasAttribute('data-on')).toBe(true)
    expect(part.textContent).toContain(VOICE_TAKES.keys)
    const inSheet = screen.getByTestId('device-voice-on')
    expect(inSheet.getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(inSheet)
    expect(onChange).toHaveBeenCalledTimes(3)
    expect(onChange).toHaveBeenLastCalledWith(false)
    expect(undescribedControls(container)).toEqual([])
    // Sing is set up in the Record panel of the Mic, under the sheet: it gets out of the way.
    fireEvent.click(screen.getByTestId('device-voice-set-up'))
    expect(onSetUp).toHaveBeenCalledTimes(1)
    expect(screen.getByTestId('inputs-sheet').parentElement!.hidden).toBe(true)
    rerender(<Strip enabled voice={voice()} />)
    expect(within(screen.getByTestId('device-voice')).getByText('Off').hasAttribute('data-on')).toBe(false)
    // Off, it says what it does; what Keep and Record take of it is said while it plays.
    expect(screen.getByTestId('device-voice').textContent).toContain('Hum, sing or whistle, and each note plays the instrument.')
    expect(screen.getByTestId('device-voice').textContent).not.toContain(VOICE_TAKES.keys)
  })

  it('says in the info view what the playing tools and the keys do, latched and locked', () => {
    const { container } = render(<Strip enabled />)
    fireEvent.click(screen.getByTestId('scale-toggle'))
    fireEvent.click(screen.getByTestId('latch-toggle'))
    tap('a')
    expect(key('a').hasAttribute('data-latched')).toBe(true)
    expect(undescribedControls(container)).toEqual([])
  })

  it('has one cell in the MIDI block that opens MIDI Map mode, and says in the info view what it does', async () => {
    const port = {
      id: 'pads',
      name: 'Pads',
      manufacturer: 'Fakes',
      state: 'connected',
      type: 'input',
      onmidimessage: null as ((event: { data: Uint8Array }) => void) | null,
    }
    const access = { inputs: new Map([[port.id, port]]), outputs: new Map(), onstatechange: null }
    Object.defineProperty(navigator, 'requestMIDIAccess', { value: async () => access, configurable: true })
    try {
      const onToggle = vi.fn()
      const { rerender } = render(<Strip enabled midiMap={{ count: 0, on: false, onToggle }} />)
      const midi = screen.getByTestId('device-midi')
      await act(async () => {
        fireEvent.click(within(midi).getByRole('button', { name: 'Connect MIDI', hidden: true }))
      })
      await waitFor(() => expect(screen.getByTestId('midi-map')).toBeTruthy())
      const cell = screen.getByTestId('midi-map')
      expect(cell.textContent).toBe('Map')
      expect(cell.getAttribute('aria-pressed')).toBe('false')
      expect(undescribedControls(midi)).toEqual([])
      // Map mode is worked on the page: the sheet gets out of its way.
      expect(screen.getByTestId('device-strip').hasAttribute('data-sheet')).toBe(false)
      fireEvent.click(screen.getByTestId('inputs-open'))
      expect(screen.getByTestId('inputs-sheet').parentElement!.hidden).toBe(false)
      // The sheet lies over the whole page, so the bar it is in says that it is open: the sheet of styles brings it to the front.
      expect(screen.getByTestId('device-strip').hasAttribute('data-sheet')).toBe(true)
      fireEvent.click(cell)
      expect(onToggle).toHaveBeenCalledTimes(1)
      expect(screen.getByTestId('inputs-sheet').parentElement!.hidden).toBe(true)
      expect(screen.getByTestId('device-strip').hasAttribute('data-sheet')).toBe(false)
      // With the mode on and two controls mapped, the cell says so.
      rerender(<Strip enabled midiMap={{ count: 2, on: true, onToggle }} />)
      await waitFor(() => expect(screen.getByTestId('midi-map').textContent).toBe('Map · 2'))
      expect(screen.getByTestId('midi-map').getAttribute('aria-pressed')).toBe('true')
      expect(undescribedControls(screen.getByTestId('device-midi'))).toEqual([])
      // The table of rows the block used to hold is gone: the whole page is the map now.
      expect(screen.queryByTestId('midi-map-reverb.mix-learn')).toBeNull()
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

    // The instrument's presets are picked in the Instrument block, not on its panel.
    expect(within(panel).queryByRole('combobox')).toBeNull()

    fireEvent.click(screen.getByTestId('instrument-name'))
    fireEvent.doubleClick(screen.getByTestId('instrument-string-machine'))
    expect(onInstrumentChange).toHaveBeenCalledWith('string-machine')
    expect(screen.queryByTestId('sound-picker')).toBeNull()
  })

  it('draws the instrument as a plate: its knobs, its display, standing as the effects after it do', async () => {
    const { live } = await buildEngine()
    const { container, rerender } = render(<Strip live={live} />)
    const panel = () => screen.getByTestId('instrument-panel')
    expect(panel().matches('section.lm-plate.lm-plate--spread.lm-plate--upright')).toBe(true)
    // Every knob is on the plate: there is no cell to open the rest, and no lamp to switch an instrument off.
    expect(screen.getByTestId('instrument-panel-gain')).toBeTruthy()
    expect(screen.queryByTestId('instrument-panel-more')).toBeNull()
    expect(screen.queryByTestId('instrument-panel-power')).toBeNull()
    // The Sine is the app's own core, so its display is the app's, and it says what it draws.
    const display = screen.getByTestId('instrument-panel-display')
    expect(display.getAttribute('data-lm-display')).toBe(live.synth.device.id)
    expect(display.getAttribute('data-lm-info')).toContain('what the Sine makes')
    expect(undescribedControls(container)).toEqual([])
    // In a bar too low for an upright plate it lies flat, as an effect does.
    rerender(<Strip live={live} rows={DEFAULT_DEVICE_ROWS - 1} />)
    expect(panel().classList.contains('lm-plate--upright')).toBe(false)
    expect(undescribedControls(container)).toEqual([])
  })

  it('locks the Instrument block while an instrument loads and reports a failure', async () => {
    const { live } = await buildEngine()
    render(<Strip live={live} loadingId="string-machine" error="Could not load String Machine" />)
    const block = within(screen.getByTestId('device-instrument'))
    expect(block.getAllByRole('button').every((button) => (button as HTMLButtonElement).disabled)).toBe(true)
    expect(screen.getByTestId('preset-position').textContent).toBe('loading…')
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
    registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
    render(<Strip live={live} />)
    const cell = screen.getByTestId('instrument-chain-add')
    expect(cell.textContent).toBe('Add effect')
    expect(cell.getAttribute('aria-haspopup')).toBe('dialog')
    expect(cell.getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(cell)
    expect(cell.getAttribute('aria-expanded')).toBe('true')
    expect(screen.getByRole('dialog', { name: 'Add an effect to Keys' })).toBeTruthy()
    // An instrument is a source, not an effect: the picker does not know it.
    fireEvent.change(screen.getByTestId('pick-search'), { target: { value: 'String Machine' } })
    expect(pickRows()).toEqual([])
    expect(screen.getByTestId('pick-empty').textContent).toContain('No effect answers')
    fireEvent.change(screen.getByTestId('pick-search'), { target: { value: 'repeat' } })
    expect(pickRows()[0]).toBe('repeat')
    expect(screen.getByTestId('pick-action').textContent).toBe('Add after Sine')
    await press('pick-search', 'Enter')
    expect(screen.queryByTestId('instrument-chain-add-panel')).toBeNull()
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['repeat']))
    expect(screen.getByRole('heading', { name: 'Repeat' })).toBeTruthy()
    // The effect is in the arrangement, beside the instrument it is on.
    const saved = () => live.document.score.tracks.find((track) => track.id === 'synth')!.strip.inserts
    expect(saved().map((device) => device.deviceId)).toEqual(['repeat'])
    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Remove Repeat' }))
    })
    await waitFor(() => expect(live.synth.strip.inserts).toEqual([]))
    expect(saved()).toEqual([])
    // And one undo puts it back.
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['repeat'])
  })

  it('names the sound in hand where an effect or a chain goes onto its chain', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
    const { container } = render(<Strip live={live} sound={{ sampleId: 7, name: 'Low drone D', colour: 2 }} />)
    openChain('sound')
    await waitFor(() => expect(screen.getByTestId('sound-chain')).toBeTruthy())
    fireEvent.click(screen.getByTestId('sound-chain-add'))
    fireEvent.click(screen.getByTestId('pick-row-repeat'))
    expect(screen.getByTestId('pick-action').textContent).toBe('Add to Low drone D')
    // What the list is sorted for is any sound, and not this one alone.
    expect(screen.getByTestId('sound-chain-add-for').textContent).toBe('Fits a sound first')
    expect(undescribedControls(container)).toEqual([])
    await press('pick-search', 'Escape')
    // The channel is called what its tab over the bar is called, wherever it is named.
    expect(container.textContent).not.toContain('Strokes')
  })

  it('starts a painted sound\'s chain with Randomize where the page hands it over, and no other chain', async () => {
    const { live } = await buildEngine()
    const randomize: RandomizeTools = {
      amounts: { chords: 40, speed: 25, pattern: 50, touch: 50 },
      onChange: vi.fn(),
      onAgain: vi.fn(),
      sound: { name: 'Rain on tin', varies: false },
      stroke: null,
      onChance: vi.fn(),
    }
    render(<Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} rows={12} randomize={randomize} />)
    openChain('sound')
    await waitFor(() => expect(screen.getByTestId('sound-chain')).toBeTruthy())
    // Left of the effects, with the audio going on from it into them.
    expect(chainOrder()).toEqual([
      'device-randomize',
      'sound-chain',
      'sound-chain-add-block',
      'device-out',
    ])
    expect(within(screen.getByTestId('device-randomize')).getByRole('heading').textContent).toBe('Randomize')
    fireEvent.click(screen.getByTestId('randomize-again'))
    expect(randomize.onAgain).toHaveBeenCalledTimes(1)
    expect(undescribedControls(screen.getByTestId('device-randomize'))).toEqual([])
    // It is about strokes: the chains of the Keys, the live input and the master have none.
    for (const id of ['instrument', 'input', 'master']) {
      openChain(id)
      expect(screen.queryByTestId('device-randomize'), id).toBeNull()
    }
  })

  it('keeps Randomize where no engine runs, as on a remote: a sound has no chain there, and its strokes still have Again', () => {
    const randomize: RandomizeTools = {
      amounts: { chords: 40, speed: 25, pattern: 50, touch: 50 },
      onChange: vi.fn(),
      onAgain: vi.fn(),
      sound: { name: 'Low drone', varies: true },
      stroke: null,
      onChance: vi.fn(),
    }
    render(<Strip sound={{ sampleId: 7, name: 'Low drone', colour: 2 }} channel="sound" randomize={randomize} />)
    expect(screen.queryByTestId('sound-chain')).toBeNull()
    fireEvent.click(within(screen.getByTestId('device-randomize')).getByTestId('randomize-again'))
    expect(randomize.onAgain).toHaveBeenCalledTimes(1)
    // With no sound in hand there is nothing for it to be about.
    cleanup()
    render(<Strip channel="sound" randomize={{ ...randomize, sound: null }} />)
    expect(screen.queryByTestId('device-randomize')).toBeNull()
  })

  it('stands the knobs of Randomize two by two from the rows that have the height for it, and four across under them', () => {
    const randomize: RandomizeTools = {
      amounts: { chords: 40, speed: 25, pattern: 50, touch: 50 },
      onChange: vi.fn(),
      onAgain: vi.fn(),
      sound: { name: 'Low drone', varies: true },
      stroke: { name: 'Low drone', varies: true, chance: 1 },
      onChance: vi.fn(),
    }
    const sound = { sampleId: 7, name: 'Low drone', colour: 2 }
    const square = () => screen.getByTestId('device-randomize').querySelector('.al-randomize')!.hasAttribute('data-square')
    // The bar's usual height is over the turn, so the usual chain has the narrow block.
    expect(DEFAULT_DEVICE_ROWS).toBeGreaterThanOrEqual(SQUARE_RANDOMIZE_ROWS)
    for (const [rows, stands] of [
      [DEFAULT_DEVICE_ROWS, true],
      [SQUARE_RANDOMIZE_ROWS, true],
      [SQUARE_RANDOMIZE_ROWS - 1, false],
      [MIN_DEVICE_ROWS, false],
    ] as const) {
      render(<Strip sound={sound} channel="sound" rows={rows} randomize={randomize} />)
      expect(square(), `${rows} rows`).toBe(stands)
      expect(screen.getByTestId('device-randomize').className, `${rows} rows`).toContain(stands ? 'w-[132px]' : 'w-[240px]')
      cleanup()
    }
    // The rows are the view's own: the tabs over it take none of them, in a narrow shell either.
    render(<Strip sound={sound} channel="sound" rows={SQUARE_RANDOMIZE_ROWS} narrow randomize={randomize} />)
    expect(square()).toBe(true)
    cleanup()
    render(<Strip sound={sound} channel="sound" rows={SQUARE_RANDOMIZE_ROWS - 1} narrow randomize={randomize} />)
    expect(square()).toBe(false)
  })

  it('keeps Randomize at the head of the chain as a spine while it is folded, and opens it from there', async () => {
    const { live } = await buildEngine()
    const onOpenChange = vi.fn()
    const randomize: RandomizeTools = {
      amounts: { chords: 40, speed: 25, pattern: 50, touch: 50 },
      onChange: vi.fn(),
      onAgain: vi.fn(),
      sound: { name: 'Rain on tin', varies: false },
      stroke: null,
      onChance: vi.fn(),
      open: false,
      onOpenChange,
    }
    render(<Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} rows={DEFAULT_DEVICE_ROWS} randomize={randomize} />)
    openChain('sound')
    await waitFor(() => expect(screen.getByTestId('sound-chain')).toBeTruthy())
    expect(chainOrder()).toEqual([
      'device-randomize',
      'sound-chain',
      'sound-chain-add-block',
      'device-out',
    ])
    expect(screen.getByTestId('device-randomize').hasAttribute('data-folded')).toBe(true)
    expect(screen.queryByTestId('randomize-again')).toBeNull()
    expect(undescribedControls(screen.getByTestId('device-randomize'))).toEqual([])
    fireEvent.click(screen.getByTestId('randomize-spine'))
    expect(onOpenChange).toHaveBeenCalledWith(true)
  })

  it('names the effects added lately at the end of a chain, a press each', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
    render(<Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} />)
    openChain('sound')
    await waitFor(() => expect(screen.getByTestId('sound-chain')).toBeTruthy())
    const track = live.brushTrack(7)!.track
    // Picked in the list, it is the newest of the recent ones: the end of the chain names it.
    await addEffect('sound', 'Repeat')
    await waitFor(() => expect(track.strip.inserts.map((d) => d.id)).toEqual(['utility', 'repeat']))
    const cell = await screen.findByTestId('sound-chain-add-quick-repeat')
    expect(cell.textContent).toBe('Repeat')
    expect(within(screen.getByTestId('sound-chain-add-recent')).getAllByRole('button')[0]).toBe(cell)
    // Nothing has a star yet: the place names no starred ones.
    expect(screen.queryByTestId('sound-chain-add-starred')).toBeNull()
    fireEvent.click(cell)
    await waitFor(() => expect(track.strip.inserts.map((d) => d.id)).toEqual(['utility', 'repeat', 'repeat']))
    // The list is not opened for it.
    expect(screen.queryByTestId('pick-search')).toBeNull()
  })

  it('names the starred effects there too, over the recent ones, and not twice', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
    registerFake(live, ctx, 'haze', 'Haze', 'reverb')
    render(<Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} />)
    openChain('sound')
    await waitFor(() => expect(screen.getByTestId('sound-chain')).toBeTruthy())
    const track = live.brushTrack(7)!.track
    await addEffect('sound', 'Repeat')
    await addEffect('sound', 'Haze')
    await waitFor(() => expect(track.strip.inserts.map((d) => d.id)).toEqual(['utility', 'repeat', 'haze']))
    // A star given in the list puts the effect in a row of its own, over the recent ones, and takes it out of theirs.
    act(() => pickPrefs().setStarred(deviceKey('repeat'), true))
    const starred = within(await screen.findByTestId('sound-chain-add-starred')).getAllByRole('button')
    expect(starred.map((cell) => cell.textContent)).toEqual(['Repeat'])
    expect(within(screen.getByTestId('sound-chain-add-recent')).getAllByRole('button').map((cell) => cell.textContent)).toEqual(['Haze'])
    expect(undescribedControls(screen.getByTestId('sound-chain-add-quick'))).toEqual([])
    fireEvent.click(screen.getByTestId('sound-chain-add-starred-repeat'))
    await waitFor(() => expect(track.strip.inserts.map((d) => d.id)).toEqual(['utility', 'repeat', 'haze', 'repeat']))
    expect(screen.queryByTestId('pick-search')).toBeNull()
    act(() => pickPrefs().setStarred(deviceKey('repeat'), false))
    expect(screen.queryByTestId('sound-chain-add-starred')).toBeNull()
  })

  it('has at a chain\'s left the strip of the Mix, whole in a bar of any height', async () => {
    const { live } = await buildEngine()
    const { rerender } = render(<Strip live={live} rows={18} />)
    const strip = () => within(screen.getByTestId('chain-side')).getByTestId('mixer-strip-keys')
    const inStrip = (name: string) => within(strip()).getByTestId(`mixer-strip-keys-${name}`)
    // What a low bar leaves out of a strip is the stylesheet's: the strip is drawn the same down to eight rows.
    for (const rows of [18, 13, 12, 8]) {
      rerender(<Strip live={live} rows={rows} />)
      expect(strip().getAttribute('data-side'), `${rows} rows`).toBe('')
      const level = sliderPart(inStrip('fader'))
      expect(level.getAttribute('aria-label')).toBe('Keys level')
      expect(level.getAttribute('aria-orientation')).toBe('vertical')
      // Its meter is the Mix's: two bars inside the fader, on the fader's own scale, and a click that resets the peak under it.
      const meter = inStrip('meter')
      expect(inStrip('fader').contains(meter)).toBe(true)
      expect([...meter.querySelectorAll('.lm-meter__bar')].map((bar) => bar.getAttribute('data-kind'))).toEqual(['peak', 'rms'])
      expect(inStrip('peak')).toBeTruthy()
      // Under eleven rows the pan has no room for its figure, and says it beside the hand that turns it.
      expect((inStrip('pan') as ProKnob).hideValue, `${rows} rows`).toBe(rows < 11)
      expect(findInfo(meter, document.body)?.entry.text).toContain('A click on the meter resets the peak number')
      expect(strip().getAttribute('data-flat')).toBeNull()
    }
    // Lower than that a fader has no height to be moved in: it lies flat, its number after it, and no meter stands beside it.
    rerender(<Strip live={live} rows={7} />)
    expect(strip().getAttribute('data-flat')).toBe('')
    await waitFor(() => expect(sliderPart(inStrip('fader')).getAttribute('aria-orientation')).toBe('horizontal'))
    expect(within(strip()).queryByTestId('mixer-strip-keys-meter')).toBeNull()
    // The pan is there to be turned: a smaller dial, whose figure shows beside the hand.
    expect(sliderPart(inStrip('pan')).getAttribute('aria-label')).toBe('Keys pan')
    expect((inStrip('pan') as ProKnob).hideValue).toBe(true)
    expect(undescribedControls(strip())).toEqual([])
    // The way into the chain and the name are the Mix's alone: here the chain is open under its tab.
    expect(within(strip()).queryByTestId('mix-open-chain-keys')).toBeNull()
    expect(within(strip()).queryByTestId('mixer-strip-keys-name')).toBeNull()
    // In a narrow shell the chain has the whole width.
    rerender(<Strip live={live} rows={15} narrow />)
    expect(screen.queryByTestId('chain-side')).toBeNull()
  })

  it('says whose chain a sound\'s is over it, and the whole of a name that is cut', async () => {
    const { live } = await buildEngine()
    render(<Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} rows={12} />)
    openChain('sound')
    expect(picker().selectedOptions[0].textContent).toBe('Rain on tin')
    expect(screen.getByTestId('bar-place-sound-note').textContent).toBe('Rain on tin')
    // A long name is cut by the list and by the tab: both say it whole in their title, and the info view first.
    expect(picker().title).toBe('Rain on tin: the channel whose chain shows')
    expect(screen.getByTestId('bar-place-sound').title).toBe('The chain of the sound in hand: Rain on tin')
    expect(findInfo(picker(), document.body)?.entry.text.startsWith('Rain on tin. ')).toBe(true)
    // And what a chain of a sound is for is said there, with nothing standing under the strip.
    expect(findInfo(screen.getByTestId('bar-place-sound'), document.body)?.entry.text).toContain(
      'Every stroke of it on the field runs through the effects there',
    )
  })

  it('gives the active sound its own chain behind the stroke level trim', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
    render(<Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} rows={12} />)
    openChain('sound')
    // The strip asked the arrangement for the sound's track; the chain shows once the engine has it.
    await waitFor(() => expect(screen.getByTestId('sound-chain')).toBeTruthy())
    const track = live.brushTrack(7)!.track
    expect(track.strip.inserts).toHaveLength(1)
    expect(within(screen.getByTestId('sound-chain')).queryAllByRole('heading')).toEqual([])
    expect(chainOrder()).toEqual([
      'sound-chain',
      'sound-chain-add-block',
      'device-out',
    ])
    expect(within(screen.getByTestId('device-out')).getByTestId('flow-to-master')).toBeTruthy()
    await addEffect('sound', 'Repeat')
    await waitFor(() => expect(track.strip.inserts.map((d) => d.id)).toEqual(['utility', 'repeat']))
    expect((screen.getByRole('button', { name: 'Move repeat earlier' }) as HTMLButtonElement).disabled).toBe(true)
    // The effect is in the arrangement, so it is saved and one undo takes it off again.
    const saved = live.document.score.tracks.find((item) => item.id === 'brush-7')!
    expect(saved.strip.inserts.map((device) => device.deviceId)).toEqual(['utility', 'repeat'])
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(track.strip.inserts.map((d) => d.id)).toEqual(['utility'])
  })

  describe('the Sound place with no sound in hand', () => {
    const SOUNDS = [
      { sampleId: 7, name: 'Rain on tin' },
      { sampleId: 9, name: 'Choir pad' },
    ]

    /** An engine with a track for each sound, and the channels the page would list for them. */
    async function pieceOf(...sounds: { sampleId: number; name: string }[]) {
      const { live, ctx } = await buildEngine()
      for (const sound of sounds) {
        live.document.apply({ type: 'batch', ops: soundOps(live.document.score, sound) }, { history: false })
      }
      await live.whenRendered()
      const channels: MixChannel[] = sounds.map((sound, index) => ({
        ...sound,
        colour: index + 2,
        kind: index === 0 ? 'texture' : null,
        strokes: index === 0 ? 2 : 1,
        strip: live.brushTrack(sound.sampleId)!.track.strip,
        pinned: BRUSH_PINNED_INSERTS,
      }))
      return { live, ctx, channels }
    }

    const cards = () =>
      [...screen.getByTestId('sound-cards').children].map((card) => card.getAttribute('data-testid'))
    const cardText = (id: number, part: string) => screen.getByTestId(`sound-card-${id}-${part}`).textContent

    it('says the three steps to a first sound in a piece with none, as words', async () => {
      const { live } = await buildEngine()
      const { container } = render(<Strip live={live} channel="sound" samples={{ beside: true, onShow: () => {} }} />)
      expect(screen.getByTestId('sound-pick-state').textContent).toBe('No sounds in the piece yet')
      const steps = screen.getByTestId('sound-steps')
      expect([...steps.children].map((step) => step.querySelector('.lm-step__name')!.textContent)).toEqual([
        'Pick a sound in the browser',
        'Lay it on the field',
        'Or record one',
      ])
      expect(screen.getByTestId('sound-step-1').textContent).toContain('The browser is the column at the left')
      // The steps are read, not pressed, and there is no card to pick.
      expect(within(steps).queryAllByRole('button')).toEqual([])
      expect(screen.queryByTestId('sound-cards')).toBeNull()
      expect(live.brushTracks()).toEqual([])
      expect(screen.getByTestId('bar-place-sound-note').textContent).toBe('None yet')
      expect(undescribedControls(container)).toEqual([])
    })

    it('says where the browser is by where it is: put away, it opens from the top bar', async () => {
      const { live } = await buildEngine()
      const { rerender } = render(<Strip live={live} channel="sound" samples={{ beside: false, onShow: () => {} }} />)
      expect(screen.getByTestId('sound-step-1').textContent).toContain('The browser opens from the top bar')
      // With no browser to show (focus mode) the step does not point to one.
      rerender(<Strip live={live} channel="sound" />)
      expect(screen.getByTestId('sound-step-1').querySelector('.lm-step__foot')).toBeNull()
    })

    it('comes up from a press on the Sound place with none in hand: no sound is picked for the person', async () => {
      const { live, ctx, channels } = await pieceOf(...SOUNDS)
      const onSelect = vi.fn()
      render(<Strip live={live} mix={{ channels, onSelect }} samples={{ beside: true, onShow: () => {} }} />)
      expect(screen.getByTestId('bar-place-sound-note').textContent).toBe('None picked')
      fireEvent.click(screen.getByTestId('bar-place-sound'))
      expect(onSelect).not.toHaveBeenCalled()
      expect(cards()).toEqual(['sound-card-7', 'sound-card-9', 'sound-card-yet'])
      await ctx.close()
    })

    it('shows a card for each sound of the piece in the order of the Mix, and a last one for a sound not in it', async () => {
      const { live, ctx, channels } = await pieceOf(...SOUNDS)
      const { container } = render(
        <Strip live={live} channel="sound" mix={{ channels }} samples={{ beside: true, onShow: () => {} }} />,
      )
      expect(screen.getByTestId('sound-pick-state').textContent).toBe('2 sounds in the piece, none in hand')
      expect(cards()).toEqual(['sound-card-7', 'sound-card-9', 'sound-card-yet'])
      // Its name, the kind of sound it is where that is known, its strokes and its effects.
      expect(cardText(7, 'name')).toBe('Rain on tin')
      expect(cardText(7, 'kind')).toBe('Texture')
      expect(cardText(7, 'strokes')).toBe('2 strokes')
      expect(cardText(7, 'effects')).toBe('No effects')
      expect(cardText(9, 'kind')).toBe('Sound')
      expect(cardText(9, 'strokes')).toBe('1 stroke')
      // Its level is a meter at the card's edge, as a strip's is in the Mix.
      expect(screen.getByTestId('sound-card-7').querySelector('.lm-card__level .lm-meter')).toBeTruthy()
      // A card goes into a chain: it is not one of a few that is picked.
      expect(screen.getByTestId('sound-card-7').hasAttribute('aria-pressed')).toBe(false)
      expect(screen.queryByTestId('sound-steps')).toBeNull()
      expect(screen.queryByTestId('sound-chain')).toBeNull()
      expect(undescribedControls(container)).toEqual([])
      await ctx.close()
    })

    it('marks a row of cards at the end it goes on past, as it is scrolled', async () => {
      const { live, ctx, channels } = await pieceOf(...SOUNDS)
      render(<Strip live={live} channel="sound" mix={{ channels }} samples={{ beside: true, onShow: () => {} }} />)
      const row = screen.getByTestId('sound-cards')
      // Cards that fit: nothing says there is more. (Nothing is laid out here, so every width reads as none.)
      expect(row.hasAttribute('data-more')).toBe(false)
      expect(row.hasAttribute('data-half')).toBe(false)
      Object.defineProperty(row, 'clientWidth', { configurable: true, value: 500 })
      Object.defineProperty(row, 'scrollWidth', { configurable: true, value: 900 })
      fireEvent.scroll(row)
      expect(row.getAttribute('data-more')).toBe('end')
      row.scrollLeft = 200
      fireEvent.scroll(row)
      expect(row.getAttribute('data-more')).toBe('start end')
      row.scrollLeft = 400
      fireEvent.scroll(row)
      expect(row.getAttribute('data-more')).toBe('start')
      await ctx.close()
    })

    it('sizes the cards of a row too long for its room so that the last one in view is half in view', () => {
      // 563 px of room, cards of 176 at the least, 8 between: two whole and half of the third.
      const wide = halfCardWidth(563, 176, 8)
      expect(wide).toBeCloseTo(218.8, 1)
      expect(2 * (wide + 8) + wide / 2).toBeCloseTo(563, 5)
      // Five whole and a half in 1136.
      expect(5 * (halfCardWidth(1136, 176, 8) + 8) + halfCardWidth(1136, 176, 8) / 2).toBeCloseTo(1136, 5)
      // A room narrower than a card and a half: a card keeps its least width.
      expect(halfCardWidth(200, 176, 8)).toBe(176)
    })

    it('counts the effects of a sound on its card, without the strokes’ level trim', async () => {
      const { live, ctx, channels } = await pieceOf(...SOUNDS)
      registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
      render(<Strip live={live} channel="sound" mix={{ channels }} />)
      expect(cardText(9, 'effects')).toBe('No effects')
      await act(async () => {
        await live.addEffect('sound', { deviceId: 'repeat', params: {} }, 9)
        await live.whenRendered()
      })
      await waitFor(() => expect(cardText(9, 'effects')).toBe('1 effect'))
      expect(cardText(7, 'effects')).toBe('No effects')
      await ctx.close()
    })

    it('opens the chain of the sound whose card is pressed, as Chain on its strip in the Mix does', async () => {
      const { live, ctx, channels } = await pieceOf(...SOUNDS)
      const picked: number[] = []
      const seen: StripView[] = []
      function Page() {
        const [active, setActive] = useState<number | null>(null)
        const sound = SOUNDS.find((entry) => entry.sampleId === active)
        return (
          <Strip
            live={live}
            channel="sound"
            onViewChange={(next) => seen.push(next)}
            sound={sound ? { ...sound, colour: 3 } : null}
            mix={{
              channels,
              activeSampleId: active,
              onSelect: (id) => {
                picked.push(id)
                setActive(id)
              },
            }}
          />
        )
      }
      render(<Page />)
      expect(screen.getByTestId('bar-place-sound-note').textContent).toBe('None picked')
      fireEvent.click(screen.getByTestId('sound-card-9'))
      // The sound is selected and the bar is in its chain: the cards give way to it.
      expect(picked).toEqual([9])
      expect(seen).toEqual(['chain'])
      expect(shownChain()).toBe('sound')
      expect(picker().value).toBe('sound:9')
      expect(screen.getByRole('region', { name: 'Choir pad chain' })).toBeTruthy()
      expect(screen.getByTestId('bar-place-sound-note').textContent).toBe('Choir pad')
      expect(screen.queryByTestId('sound-pick')).toBeNull()
      await waitFor(() => expect(screen.getByTestId('sound-chain')).toBeTruthy())
      await ctx.close()
    })

    it('shows a merged channel as one card that says how many sounds it carries', async () => {
      const KEYS_PAD = { sampleId: 11, name: 'Felt keys' }
      const { live, ctx, channels } = await pieceOf(...SOUNDS, KEYS_PAD)
      // The choir and the felt keys were merged into the rain: one channel is left, and so one card.
      const merged = [
        { ...SOUNDS[1], colour: 3, strokes: 1 },
        { ...KEYS_PAD, colour: 4, strokes: 3 },
      ]
      const picked: number[] = []
      render(
        <Strip
          live={live}
          channel="sound"
          mix={{ channels: [{ ...channels[0], strokes: 6, merged }], onSelect: (id) => picked.push(id) }}
        />,
      )
      expect(cards()).toEqual(['sound-card-7', 'sound-card-yet'])
      expect(screen.getByTestId('sound-pick-state').textContent).toBe('3 sounds in the piece, none in hand')
      expect(cardText(7, 'name')).toBe('Rain on tin')
      expect(cardText(7, 'kind')).toBe('3 sounds on one channel')
      // Every stroke that plays through the channel, those of the sounds merged into it too.
      expect(cardText(7, 'strokes')).toBe('6 strokes')
      expect(findInfo(screen.getByTestId('sound-card-7'), document.body)?.entry.text).toContain(
        'Rain on tin, Choir pad and Felt keys',
      )
      // A press opens the channel by the sound it is named after.
      fireEvent.click(screen.getByTestId('sound-card-7'))
      expect(picked).toEqual([7])
      await ctx.close()
    })

    it('brings the Samples list of the browser into view from the last card, which is words where there is no browser', async () => {
      const { live, ctx, channels } = await pieceOf(SOUNDS[0])
      const onShow = vi.fn()
      const { rerender } = render(
        <Strip live={live} channel="sound" mix={{ channels }} samples={{ beside: true, onShow }} />,
      )
      const yet = screen.getByTestId('sound-card-yet')
      expect(yet.tagName).toBe('BUTTON')
      expect(yet.textContent).toContain('A sound not in the piece yet')
      expect(infoOf(yet)).toBe('A sound not in the piece yet')
      fireEvent.click(yet)
      expect(onShow).toHaveBeenCalledTimes(1)
      rerender(<Strip live={live} channel="sound" mix={{ channels }} />)
      expect(screen.getByTestId('sound-card-yet').tagName).toBe('DIV')
      expect(screen.getByTestId('sound-card-yet').textContent).toContain('A sound not in the piece yet')
      expect(infoOf(screen.getByTestId('sound-card-yet'))).toBe('A sound not in the piece yet')
      await ctx.close()
    })
  })

  it('adds effects to the live input and, after the plate, to the master', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
    render(<Strip live={live} />)
    openChain('input')
    await addEffect('input', 'Repeat')
    await waitFor(() => expect(live.input.strip.inserts.map((d) => d.id)).toEqual(['repeat']))

    openChain('master')
    expect(headings().slice(0, 3)).toEqual(['In', 'Master gain', 'Plate Reverb'])
    // The master's own chain starts with its plate and ends in its limiter, and an effect goes in front of that.
    const chained = () =>
      within(screen.getByTestId('master-chain'))
        .getAllByRole('heading')
        .map((heading) => heading.textContent)
    expect(chained()).toEqual(['Plate Reverb', 'Ambient Limiter'])
    await addEffect('master', 'Repeat')
    await waitFor(() => expect(live.effectIds('master')).toEqual(['plate-reverb', 'repeat', MASTER_LIMITER]))
    // In the arrangement it stands between the two: `repeat-1` is the one on the live input.
    expect(live.document.score.master.inserts.map((device) => device.id)).toEqual([
      MASTER_REVERB,
      'repeat-2',
      'ambient-limiter-1',
    ])
    // On the bus the plate is first, with the two stages the engine keeps there right behind it.
    expect(live.engine.master.inserts[0]).toBe(live.masterPlate())
    expect(live.engine.master.inserts.map((d) => d.id)).toEqual([
      'plate-reverb',
      'vibe-stage',
      'tone-stage',
      'repeat',
      MASTER_LIMITER,
    ])
    expect(chained()).toEqual(['Plate Reverb', 'Repeat', 'Ambient Limiter'])
    // The plate is an effect like the others: nothing is held in front of the chain, so only the first one has no earlier place.
    expect((screen.getByRole('button', { name: 'Move plate-reverb earlier' }) as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByRole('button', { name: 'Move repeat earlier' }) as HTMLButtonElement).disabled).toBe(false)
    // In, the gain, then the chain with the plate at its head, the Add effect cell and out to the speakers.
    expect(chainOrder()).toEqual([
      'device-in',
      'device-master',
      'master-chain',
      'master-chain-add-block',
      'device-out',
    ])
    expect(within(screen.getByTestId('device-out')).getByRole('meter', { name: 'Master output level' })).toBeTruthy()
    openChain('input')
    expect(chainOrder()).toEqual([
      'device-live-input',
      'input-chain',
      'input-chain-add-block',
      'device-out',
    ])
  })

  it('draws the master’s plate as the first effect of its chain, in the frame and with the tools of the limiter after it', async () => {
    const { ctx, live } = await buildEngine()
    render(<Strip live={live} />)
    openChain('master')
    // The block the plate had to itself in front of the chain is gone, and its knobs and its switch with it.
    expect(screen.queryByTestId('device-reverb')).toBeNull()
    expect(screen.queryByTestId('device-reverb-power')).toBeNull()
    for (const knob of REVERB_PARAMS) expect(screen.queryByTestId(`reverb-${knob}`)).toBeNull()
    expect(headings()).toEqual(['In', 'Master gain', 'Plate Reverb', 'Ambient Limiter', 'Out'])
    const devices = [...screen.getByTestId('master-chain').querySelectorAll<HTMLElement>('[data-lm-device]')]
    expect(devices.map((device) => device.getAttribute('data-lm-device'))).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])
    const [plate, limiter] = devices
    expect(plate).toBe(screen.getByTestId('master-chain-device-0'))
    // One frame for both: the kit's plate, as every effect of a chain is drawn.
    expect(plate.matches('section.lm-plate')).toBe(true)
    expect(plate.className).toBe(limiter.className)
    // And the same tools on each: the two move cells, the swap cell, the cross, the presets and the lamp.
    const tools = (device: HTMLElement, index: number) =>
      [
        `master-chain-earlier-${index}`,
        `master-chain-later-${index}`,
        `master-chain-swap-${index}`,
        `master-chain-device-${index}-remove`,
        `master-chain-device-${index}-presets-name`,
        `master-chain-device-${index}-power`,
      ].map((id) => within(device).getByTestId(id).getAttribute('aria-label')!.replace(/ preset: .*$/, ' preset'))
    expect(tools(plate, 0)).toEqual([
      'Move plate-reverb earlier',
      'Move plate-reverb later',
      'Swap Plate Reverb for another effect',
      'Remove Plate Reverb',
      'Plate Reverb preset',
      'Plate Reverb power',
    ])
    expect(tools(limiter, 1)).toEqual([
      'Move ambient-limiter earlier',
      'Move ambient-limiter later',
      'Swap Ambient Limiter for another effect',
      'Remove Ambient Limiter',
      'Ambient Limiter preset',
      'Ambient Limiter power',
    ])
    expect(within(plate).getByTestId('master-chain-device-0-power').getAttribute('aria-checked')).toBe('true')
    // Its four knobs are on its box, where the piece has them.
    for (const knob of REVERB_PARAMS) {
      const slider = within(plate).getByTestId(`master-chain-device-0-${knob}`).querySelector('[role="slider"]')!
      expect(Number(slider.getAttribute('aria-valuenow'))).toBe(PLATE_DEFAULTS[knob])
    }
    expect(undescribedControls(screen.getByTestId('device-chain'))).toEqual([])
    await ctx.close()
  })

  it('takes the master’s plate out of the piece at its own cross, and one undo brings it back', async () => {
    const { ctx, live } = await buildEngine()
    render(<Strip live={live} />)
    openChain('master')
    const scored = () => live.document.score.master.inserts.map((device) => device.id)
    const onBus = () => live.engine.master.inserts.map((device) => device.id)
    const chained = () =>
      within(screen.getByTestId('master-chain'))
        .getAllByRole('heading')
        .map((heading) => heading.textContent)
    expect(scored()).toEqual([MASTER_REVERB, 'ambient-limiter-1'])
    expect(onBus()).toEqual([MASTER_REVERB_DEVICE, 'vibe-stage', 'tone-stage', MASTER_LIMITER])
    const plate = live.document.score.master.inserts[0]
    expect(live.document.canUndo).toBe(false)
    await act(async () => {
      fireEvent.click(screen.getByRole('button', { name: 'Remove Plate Reverb' }))
    })
    await waitFor(() => expect(live.effectIds('master')).toEqual([MASTER_LIMITER]))
    // It is out of the arrangement, not only out of the sound: nothing of the piece has its id.
    expect(scored()).toEqual(['ambient-limiter-1'])
    expect(live.masterPlate()).toBeNull()
    // With no plate the two stages the engine keeps on the master come first.
    await waitFor(() => expect(onBus()).toEqual(['vibe-stage', 'tone-stage', MASTER_LIMITER]))
    expect(chained()).toEqual(['Ambient Limiter'])
    // And one undo puts it back: first in the chain, as it was, with the stages behind it again.
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(scored()).toEqual([MASTER_REVERB, 'ambient-limiter-1'])
    expect(live.document.score.master.inserts[0]).toEqual(plate)
    await waitFor(() => expect(onBus()).toEqual([MASTER_REVERB_DEVICE, 'vibe-stage', 'tone-stage', MASTER_LIMITER]))
    expect(live.engine.master.inserts[0]).toBe(live.masterPlate())
    expect(chained()).toEqual(['Plate Reverb', 'Ambient Limiter'])
    // The cross was one step: there is nothing more to undo.
    expect(live.document.canUndo).toBe(false)
    await ctx.close()
  })

  it('turns and switches the master’s plate on its own box: the piece keeps the knob and the lamp, a step of undo each', async () => {
    const { ctx, live } = await buildEngine()
    render(<Strip live={live} />)
    openChain('master')
    const scored = () => masterReverbOf(live.document.score)!
    const mix = within(screen.getByTestId('master-chain-device-0-mix')).getByRole('slider')
    expect(Number(mix.getAttribute('aria-valuenow'))).toBe(PLATE_DEFAULTS.mix)
    await act(async () => {
      fireEvent.keyDown(mix, { key: 'End' })
      fireEvent.keyUp(mix, { key: 'End' })
      await live.whenRendered()
    })
    // The knob is the piece's: the arrangement has it, the Reverb controls read it, and the plate in the graph follows.
    expect(scored().params).toEqual({ ...PLATE_DEFAULTS, mix: 1 })
    expect(reverbOf(live.document.score).mix).toBe(1)
    expect(live.masterPlate()!.getParam('mix')).toBe(1)
    expect(Number(mix.getAttribute('aria-valuenow'))).toBe(1)

    // The lamp switches the plate off as it does any effect: Mix stays where it is, and nothing is locked.
    const lamp = screen.getByTestId('master-chain-device-0-power')
    await act(async () => {
      fireEvent.click(lamp)
      await live.whenRendered()
    })
    expect(scored()).toMatchObject({ bypass: true, params: { mix: 1 } })
    expect(live.masterPlate()!.bypass).toBe(true)
    expect(lamp.getAttribute('aria-checked')).toBe('false')
    expect(screen.getByTestId('master-chain-device-0').getAttribute('data-powered')).toBe('false')
    expect((mix as HTMLButtonElement).disabled).toBe(false)
    // Off, it is still one of the master's effects, first in the chain.
    expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, MASTER_LIMITER])

    // Two steps: the lamp, then the knob.
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(scored()).toMatchObject({ bypass: false, params: { mix: 1 } })
    expect(live.masterPlate()!.bypass).toBe(false)
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(scored().params).toEqual(PLATE_DEFAULTS)
    expect(live.masterPlate()!.getParam('mix')).toBe(PLATE_DEFAULTS.mix)
    expect(live.document.canUndo).toBe(false)
    await ctx.close()
  })

  it('leaves the plate’s Mix the piece’s under the Space dial: the knob reads it and steps from it, and the plate sounds at the dial’s', async () => {
    const { ctx, live } = await buildEngine()
    render(<Strip live={live} />)
    openChain('master')
    const scored = () => masterReverbOf(live.document.score)!.params.mix
    const plate = () => live.masterPlate() as ModulatedDevice
    /** The mix the plate sounds at: what it works out now, and the last one its node was told. */
    const sounding = () => {
      const told = (plate().output as unknown as MockAudioWorkletNode).port.posted.calls
        .map((call) => call[0] as { type: string; paramId: number; value: number })
        .filter((message) => message.type === 'set-param' && message.paramId === plate().params.mix.id)
      return { now: plate().paramAt('mix'), told: told[told.length - 1]?.value }
    }
    const turnSpace = (space: number) =>
      act(async () => {
        live.setPerformSpace(space)
        await live.whenRendered()
      })
    const box = screen.getByTestId('master-chain-device-0-mix')
    const mix = within(box).getByRole('slider')
    const preset = screen.getByTestId('master-chain-device-0-presets-name')
    expect(preset.textContent).toBe('Medium plate')

    // All the way up, the dial has the plate at its wettest. That is the performance's: the
    // piece has the mix it had, and its box reads that one, the preset it is on with it.
    await turnSpace(1)
    expect(sounding()).toEqual({ now: PERFORM_SPACE_WET, told: PERFORM_SPACE_WET })
    expect(scored()).toBe(PLATE_DEFAULTS.mix)
    expect(plate().getParam('mix')).toBe(PLATE_DEFAULTS.mix)
    expect(Number(mix.getAttribute('aria-valuenow'))).toBe(PLATE_DEFAULTS.mix)
    expect(box.textContent).toBe('Mix0.35')
    expect(preset.textContent).toBe('Medium plate')
    expect(live.document.canUndo).toBe(false)

    // A step of the knob starts from the piece's mix and not from the one that sounds: a
    // thousandth up from 0.35, where a step from the sounding mix would write 0.901.
    const stepped = 0.351
    await act(async () => {
      fireEvent.keyDown(mix, { key: 'ArrowUp' })
      fireEvent.keyUp(mix, { key: 'ArrowUp' })
      await live.whenRendered()
    })
    expect(scored()).toBe(stepped)
    expect(masterReverbOf(live.document.score)!.params).toEqual({ ...PLATE_DEFAULTS, mix: stepped })
    expect(plate().getParam('mix')).toBe(stepped)
    expect(Number(mix.getAttribute('aria-valuenow'))).toBe(stepped)
    expect(preset.textContent).toBe('No preset')
    expect(sounding().now).toBe(performedMix(stepped, 1))
    // Under the middle the dial dries the new mix out: halfway down it sounds at half of it.
    await turnSpace(0.25)
    expect(sounding()).toEqual({ now: performedMix(stepped, 0.25), told: performedMix(stepped, 0.25) })
    expect(sounding().now).toBeCloseTo(stepped / 2, 10)
    expect(scored()).toBe(stepped)
    expect(Number(mix.getAttribute('aria-valuenow'))).toBe(stepped)

    // At rest the two are one number again: the piece has the step, and the plate sounds at it.
    await turnSpace(PERFORM_SPACE_REST)
    expect(scored()).toBe(stepped)
    expect(sounding()).toEqual({ now: stepped, told: stepped })
    // The step is all there is to undo: the dial wrote nothing.
    await act(async () => {
      live.document.undo()
      await live.whenRendered()
    })
    expect(scored()).toBe(PLATE_DEFAULTS.mix)
    expect(Number(mix.getAttribute('aria-valuenow'))).toBe(PLATE_DEFAULTS.mix)
    expect(sounding()).toEqual({ now: PLATE_DEFAULTS.mix, told: PLATE_DEFAULTS.mix })
    expect(preset.textContent).toBe('Medium plate')
    expect(live.document.canUndo).toBe(false)
    await ctx.close()
  })

  it('moves the master’s plate behind the limiter with its own cell: the two stages stay in front of the limiter, and two undos put it back', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
    render(<Strip live={live} />)
    openChain('master')
    await addEffect('master', 'Repeat')
    await waitFor(() => expect(live.effectIds('master')).toEqual([MASTER_REVERB_DEVICE, 'repeat', MASTER_LIMITER]))
    const scored = () => live.document.score.master.inserts.map((device) => device.id)
    const onBus = () => live.engine.master.inserts.map((device) => device.id)
    const later = () => screen.getByRole('button', { name: 'Move plate-reverb later' }) as HTMLButtonElement
    const click = (cell: HTMLElement) =>
      act(async () => {
        fireEvent.click(cell)
        await live.whenRendered()
      })
    const undo = () =>
      act(async () => {
        live.document.undo()
        await live.whenRendered()
      })
    expect(scored()).toEqual([MASTER_REVERB, 'repeat-1', 'ambient-limiter-1'])
    expect(onBus()).toEqual([MASTER_REVERB_DEVICE, 'vibe-stage', 'tone-stage', 'repeat', MASTER_LIMITER])
    const plate = live.masterPlate()!

    // One place later the stages go with it: they stand right behind the plate.
    await click(later())
    expect(scored()).toEqual(['repeat-1', MASTER_REVERB, 'ambient-limiter-1'])
    await waitFor(() => expect(onBus()).toEqual(['repeat', MASTER_REVERB_DEVICE, 'vibe-stage', 'tone-stage', MASTER_LIMITER]))

    // Behind the limiter they do not: nothing of the engine's own comes after the limiter, only the plate the piece put there.
    await click(later())
    expect(scored()).toEqual(['repeat-1', 'ambient-limiter-1', MASTER_REVERB])
    await waitFor(() => expect(onBus()).toEqual(['repeat', 'vibe-stage', 'tone-stage', MASTER_LIMITER, MASTER_REVERB_DEVICE]))
    expect(live.effectIds('master')).toEqual(['repeat', MASTER_LIMITER, MASTER_REVERB_DEVICE])
    // It is the same plate, last in its chain now, with no place later to go to.
    expect(live.masterPlate()).toBe(plate)
    expect(live.engine.master.inserts[4]).toBe(plate)
    expect(screen.getByTestId('master-chain-device-2').getAttribute('data-lm-device')).toBe(MASTER_REVERB_DEVICE)
    expect(later().disabled).toBe(true)

    // Each press was a step. Two undos: the plate first again, and the stages behind it.
    await undo()
    expect(scored()).toEqual(['repeat-1', MASTER_REVERB, 'ambient-limiter-1'])
    await waitFor(() => expect(onBus()).toEqual(['repeat', MASTER_REVERB_DEVICE, 'vibe-stage', 'tone-stage', MASTER_LIMITER]))
    await undo()
    expect(scored()).toEqual([MASTER_REVERB, 'repeat-1', 'ambient-limiter-1'])
    await waitFor(() => expect(onBus()).toEqual([MASTER_REVERB_DEVICE, 'vibe-stage', 'tone-stage', 'repeat', MASTER_LIMITER]))
    expect(live.masterPlate()).toBe(plate)
    expect(screen.getByTestId('master-chain-device-0').getAttribute('data-lm-device')).toBe(MASTER_REVERB_DEVICE)
    await ctx.close()
  })

  it('draws the master’s chain on the frames of the page around it: a knob of the plate that an LFO moves follows them', async () => {
    const { ctx, live } = await buildEngine()
    const frames = new ManualFrames()
    render(<Strip live={live} frames={frames} />)
    openChain('master')
    await act(async () => {
      live.arbiter.apply(setKnobLfoOp(live.arbiter.score, MASTER_REVERB, 'decay')!, { label: 'Add LFO' })
      live.arbiter.endGesture()
      await live.whenRendered()
    })
    // The bright arc on the knob runs from where it is set to where the LFO has the value now.
    const now = () => screen.getByTestId('master-chain-device-0-decay').querySelector('.lm-knob__modulation-now')!
    // At the start of its turn the LFO has the knob where it is set: there is no arc to draw.
    expect(now().getAttribute('d')).toBeNull()
    // A quarter of its four seconds on it is at the top of its swing, and nothing is drawn of that until a frame comes.
    ctx.advanceClock(1)
    expect((live.masterPlate() as ModulatedDevice).paramAt('decay')).toBeCloseTo(PLATE_DEFAULTS.decay + 0.15, 10)
    expect(now().getAttribute('d')).toBeNull()
    act(() => frames.flush(1000))
    expect(now().getAttribute('d')).toMatch(/^M /)
    await ctx.close()
  })

  it('draws the Keys channel with audio: the instrument, its effects, the Add effect cell, out', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
    render(<Strip live={live} />)
    await addEffect('instrument', 'Repeat')
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['repeat']))
    expect(headings()).toEqual(['Play', 'Chords', 'Instrument', 'Sine', 'Repeat', 'Out'])
    expect(chainOrder()).toEqual([
      'device-play',
      'device-chords',
      'device-instrument',
      'instrument-panel',
      'instrument-chain',
      'instrument-chain-add-block',
      'device-out',
    ])
    // The effects are the chain's own children, in signal order. The kit's
    // own drop-down is gone; the Add effect cell stands after the chain.
    const chain = screen.getByTestId('instrument-chain')
    expect([...chain.children].map((child) => child.className.split(' ')[0])).toEqual(['lm-chain__item'])
    expect(screen.getByTestId('device-chain').classList.contains('al-chain')).toBe(true)
  })

  it('reads each channel’s level off its own strip, and the Master’s off the master', async () => {
    const { live } = await buildEngine()
    render(<Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} />)
    // The sound gets its track when its channel is first shown.
    openChain('sound')
    await waitFor(() => expect(live.brushTrack(7)).not.toBeNull())
    openChain('instrument')
    // One tap per channel: the Out block of its chain reads it, whichever chain shows.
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
    const db = (id: string) => {
      openChain(id)
      return Number(screen.getByTestId(`out-level-${id}`).getAttribute('aria-valuenow'))
    }
    expect(DEVICE_CHANNELS.map(({ id }) => db(id))).toEqual([-60, -60, -60, -60])

    // A channel goes on being read while another chain shows.
    keys.level = 0.5
    strokes.level = 0.25
    mic.level = 1
    await waitFor(() => expect(db('instrument')).toBeCloseTo(-6.02, 1))
    await waitFor(() => expect(db('sound')).toBeCloseTo(-12.04, 1))
    await waitFor(() => expect(db('input')).toBeCloseTo(0, 1))
    expect(screen.getByRole('meter', { name: 'Mic output level' })).toBeTruthy()
  })

  it.each(DEVICE_CHANNELS.map(({ id }) => id))(
    'says in the info view what every control of the %s chain does, with audio',
    async (id) => {
      const { ctx, live } = await buildEngine()
      registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
      const { container } = render(
        <Strip live={live} sound={{ sampleId: 7, name: 'Rain on tin', colour: 2 }} />,
      )
      // An effect on the instrument, so its chain has a device as well as its picker.
      fireEvent.click(screen.getByTestId('instrument-chain-add'))
      // The picker hangs in the page, outside the strip: every cell, chip and row of it has its entry too.
      expect(undescribedControls(document.body)).toEqual([])
      fireEvent.change(screen.getByTestId('pick-search'), { target: { value: 'repeat' } })
      expect(undescribedControls(document.body)).toEqual([])
      await press('pick-search', 'Enter')
      await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['repeat']))
      openChain(id)
      if (id === 'sound') await waitFor(() => expect(screen.getByTestId('sound-chain')).toBeTruthy())
      expect(undescribedControls(container)).toEqual([])
      // Each chain's own picker, open.
      fireEvent.click(screen.getByTestId(`${id}-chain-add`))
      expect(undescribedControls(document.body)).toEqual([])
    },
  )

  it('says on the chain that its effects stand upright where the bar has fifteen rows for them', () => {
    // Fifteen rows are what an upright plate takes as the kit draws it, and the least a tall view comes down to.
    expect(DEFAULT_DEVICE_ROWS).toBe(UPRIGHT_PLATE_ROWS)
    const { rerender } = render(<Strip rows={DEFAULT_DEVICE_ROWS} />)
    const upright = () => screen.getByTestId('device-chain').hasAttribute('data-upright')
    expect(upright()).toBe(true)
    // The height a chain starts with, the mix's.
    rerender(<Strip rows={DEFAULT_MIX_ROWS} />)
    expect(upright()).toBe(true)
    // A bar dragged a row lower, and any lower one, lays them flat.
    rerender(<Strip rows={DEFAULT_DEVICE_ROWS - 1} />)
    expect(upright()).toBe(false)
    rerender(<Strip rows={MIN_DEVICE_ROWS} />)
    expect(upright()).toBe(false)
    // A narrow shell turns at the same rows: the tabs are over the view and take none of its own.
    rerender(<Strip rows={DEFAULT_DEVICE_ROWS} narrow />)
    expect(upright()).toBe(true)
    rerender(<Strip rows={DEFAULT_DEVICE_ROWS - 1} narrow />)
    expect(upright()).toBe(false)
  })

  it('says on the chain how much larger its upright effects are drawn, so they are as tall as the bar', () => {
    const chain = () => screen.getByTestId('device-chain')
    const zoom = () => chain().style.getPropertyValue('--al-plate-zoom')
    // In the eighteen rows a chain shares with the mix a plate 300 px high is drawn a fifth larger: 360 px, the bar's.
    const { rerender } = render(<Strip rows={DEFAULT_MIX_ROWS} />)
    expect(DEFAULT_MIX_ROWS).toBe(18)
    expect(chain().hasAttribute('data-upright')).toBe(true)
    expect(zoom()).toBe('1.2')
    // In fifteen rows it stands at its own size.
    rerender(<Strip rows={DEFAULT_DEVICE_ROWS} />)
    expect(chain().hasAttribute('data-upright')).toBe(true)
    expect(zoom()).toBe('1')
    // A row lower the effects lie flat, as the kit draws them.
    rerender(<Strip rows={DEFAULT_DEVICE_ROWS - 1} />)
    expect(chain().hasAttribute('data-upright')).toBe(false)
    expect(zoom()).toBe('1')
  })

  it('draws an effect upright in a bar of fifteen rows, and flat in a lower bar', async () => {
    const { ctx, live } = await buildEngine()
    registerFake(live, ctx, 'repeat', 'Repeat', 'delay')
    const { rerender } = render(<Strip live={live} rows={DEFAULT_DEVICE_ROWS} />)
    await addEffect('instrument', 'Repeat')
    await waitFor(() => expect(live.synth.strip.inserts.map((d) => d.id)).toEqual(['repeat']))
    const plates = () => [...screen.getByTestId('instrument-chain').querySelectorAll('.lm-plate')]
    expect(plates()).toHaveLength(1)
    expect(plates()[0].classList.contains('lm-plate--upright')).toBe(true)
    // The same effect in a bar of fourteen rows lies flat, and stands again when the bar is dragged back up.
    rerender(<Strip live={live} rows={DEFAULT_DEVICE_ROWS - 1} />)
    expect(plates()).toHaveLength(1)
    expect(plates()[0].classList.contains('lm-plate--upright')).toBe(false)
    rerender(<Strip live={live} rows={DEFAULT_DEVICE_ROWS} />)
    expect(plates()[0].classList.contains('lm-plate--upright')).toBe(true)
  })

  it('says of an effect’s knob what the library says of its parameter', async () => {
    const { ctx, live } = await buildEngine()
    // One of the library's effects with its own parameters, on a node that needs no module.
    const descriptor = STOCK_WASM_DEVICES.find((device) => device.id === 'echo-memory')!
    const values = new Map(Object.entries(descriptor.params).map(([name, spec]) => [name, spec.default]))
    live.engine.devices.unregister(descriptor.id)
    live.engine.devices.register({
      ...descriptor,
      create: async () => {
        const node = ctx.createGain() as unknown as AudioNode
        return {
          id: descriptor.id,
          input: node,
          output: node,
          params: descriptor.params,
          setParam: (name: string, value: number) => void values.set(name, value),
          getParam: (name: string) => values.get(name) ?? 0,
          bypass: false,
          latencySec: 0,
          dispose: vi.fn(),
        }
      },
    })
    const { container } = render(<Strip live={live} />)
    await act(async () => {
      live.synth.strip.addInsert(await live.engine.devices.create(descriptor.id, live.context))
    })
    await waitFor(() => expect(screen.getByRole('heading', { name: descriptor.name })).toBeTruthy())
    // The knobs that fit, and then the ones behind the cell that shows the rest.
    fireEvent.click(screen.getByRole('button', { name: /more controls of Echo Memory/ }))
    const knobs = within(screen.getByTestId('instrument-chain')).getAllByRole('slider')
    expect(knobs.length).toBeGreaterThan(8)
    for (const knob of knobs) {
      const name = knob.getAttribute('aria-label')!
      const spec = Object.values(descriptor.params).find((entry) => entry.name === name)!
      expect(spec.description, name).toBeTruthy()
      expect(findInfo(knob, document.body)?.entry.text, name).toContain(spec.description)
    }
    expect(undescribedControls(container)).toEqual([])
  })

  it('says in the info view what the instrument list does while one loads and after one failed', async () => {
    const { live } = await buildEngine()
    const { container } = render(
      <Strip live={live} loadingId="string-machine" error="Could not load String Machine" />,
    )
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('Chords in front of the instrument', () => {
  const chord = (index: number) => screen.getByTestId(`chord-${index}`)
  const cell = (slot: number, degree: number) => screen.getByTestId(`chord-cell-${slot}-${degree}`)
  const labels = () => [0, 1, 2, 3].map((index) => screen.getByTestId(`chord-name-${index}`).textContent)
  const spelled = () => [0, 1, 2, 3].map((index) => screen.getByTestId(`chord-notes-${index}`).textContent)
  /** A chord of the key and its numeral, as its swap shows the two. */
  const head = (degree: number) =>
    [...screen.getByTestId(`chord-head-${degree}`).children].map((part) => part.textContent)
  /** Where each of the four chords stands in the key, as its card says it. */
  const numerals = () => [0, 1, 2, 3].map((index) => screen.getByTestId(`chord-numeral-${index}`).textContent)
  /** How far along its lower edge a card is filled; empty on a card that does not sound. */
  const filled = (index: number) => chord(index).style.getPropertyValue('--lm-card-progress')
  /** How many dots a swap has, a dot a note it shares; null where shared notes are not counted. */
  const pips = (slot: number, degree: number) =>
    cell(slot, degree).querySelector('.al-pips') ? cell(slot, degree).querySelectorAll('.al-pip').length : null
  /** What the info view says of the row of swaps, its dots among it. */
  const ringSays = () => findInfo(screen.getByTestId('chords-ring'), document.body)?.entry.text ?? ''
  /** The chord the row under the cards is about, as it names itself. */
  const inHand = () => screen.getByRole('group', { name: /^Chord \d$/ })
  const select = (id: string) => screen.getByTestId(id) as HTMLSelectElement
  const options = (id: string) => [...select(id).options].map((option) => option.textContent)
  /** The degrees lit in the row of swaps, which is the picked card's. */
  const lit = (slot: number) =>
    [0, 1, 2, 3, 4, 5, 6].filter((degree) => cell(slot, degree).getAttribute('aria-pressed') === 'true')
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
    expect(headings().slice(0, 3)).toEqual(['Play', 'Chords', 'Instrument'])
    expect(labels()).toEqual(['C', 'Em', 'Am', 'F'])
    expect(screen.getByTestId('chords-key').textContent).toBe('In C major')
    expect((screen.getByTestId('chords-play') as HTMLButtonElement).disabled).toBe(true)
    expect(options('chords-feel')).toEqual(['House', 'Open', 'Steps'])
    // A name tells the card how long it is, and its degree, so the card can set it to fit.
    const name = screen.getByTestId('chord-name-1')
    expect(['--al-name-chars', '--al-name-part', '--al-numeral-chars'].map((key) => name.style.getPropertyValue(key))).toEqual(['2', '2', '3'])
    // In seconds, at the tempo as it is: a bar is two of them at 120.
    expect(options('chords-length')).toEqual(['2 s', '4 s', '8 s', '16 s'])
    expect(select('chords-length').value).toBe('2')
    expect(options('chords-octave')).toEqual(['2', '3', '4', '5'])
    // Another channel's devices take its place; the chords belong to the instrument.
    openChain('master')
    expect(screen.queryByTestId('device-chords')).toBeNull()
  })

  it('shows the loop as cards left to right, and the swaps for the picked card in a ring of thirds', () => {
    render(<Strip />)
    // Each card names its chord, where that stands in the key and its notes. How long it lasts is said once, under the cards.
    expect(labels()).toEqual(['C', 'Em', 'Am', 'F'])
    expect(numerals()).toEqual(['I', 'iii', 'vi', 'IV'])
    expect(spelled()).toEqual(['C E G', 'E G B', 'A C E', 'F A C'])
    expect(screen.getByTestId('chord-state-2').textContent).toBe('')
    expect(select('chords-length').selectedOptions[0].textContent).toBe('8 s')
    // The keys that sound are lit on a card's picture, each where it is played: from the F under the lowest note of the four to the B over the highest.
    const keys = [0, 1, 2, 3].map((index) => [...chord(index).querySelectorAll('.al-chord-keys rect')])
    for (const drawn of keys) expect(drawn).toHaveLength(43)
    const played = keys.map((drawn) => {
      const at = (key: Element) => Number(key.getAttribute('x')) + Number(key.getAttribute('width')) / 2
      const rising = [...drawn].sort((a, b) => at(a) - at(b))
      return rising.flatMap((key, index) => (key.classList.contains('al-chord-keys__lit') ? [29 + index] : []))
    })
    expect(played).toEqual(C_MAJOR_LOOP)
    // One row of swaps, for the picked card: each swap names its chord and where that stands in the key.
    expect(inHand()).toBe(screen.getByRole('group', { name: 'Chord 1' }))
    expect([3, 5, 0, 2, 4, 6, 1].map(head)).toEqual([
      ['F', 'IV'],
      ['Am', 'vi'],
      ['C', 'I'],
      ['Em', 'iii'],
      ['G', 'V'],
      ['Bdim', 'vii°'],
      ['Dm', 'ii'],
    ])
    expect([...screen.getByTestId('chords-ring').querySelectorAll('[data-testid^="chord-cell-"]')].map((swap) => swap.getAttribute('data-testid'))).toEqual(
      [3, 5, 0, 2, 4, 6, 1].map((degree) => `chord-cell-0-${degree}`),
    )
    expect(cell(0, 6).getAttribute('aria-label')).toBe('Chord 1: Bdim')
    expect(lit(0)).toEqual([0])
    // A press on a card picks it: the row is that card's.
    fireEvent.click(chord(1))
    expect(inHand()).toBe(screen.getByRole('group', { name: 'Chord 2' }))
    expect(screen.queryByTestId('chord-cell-0-0')).toBeNull()
    expect(lit(1)).toEqual([2])
    // Each swap knows how smooth it would be after the chord before its place,
    // and draws it: a dot for each note the two share. The chord that is there has its dots too.
    expect(cell(1, 5).dataset.shared).toBe('2')
    expect(pips(1, 5)).toBe(2)
    expect(pips(1, 6)).toBe(0)
    expect(pips(1, 0)).toBe(3)
    expect(pips(1, 2)).toBe(2)
    expect(screen.getByTestId('chords-swap-title').textContent).toBe('Swap for')
    expect(screen.getByTestId('chords-legend').textContent).toBe(' shared note')
    expect(ringSays()).toContain('Each dot is a note it shares with the chord before')
    expect(cell(1, 5).title).toBe('Am (vi): A C E. Shares 2 notes with C before it.')
    expect(cell(1, 6).title).toBe('Bdim (vii°): B D F. Shares 0 notes with C before it.')
  })

  it('plays the loop on the instrument, lights the chord that sounds, and stops', async () => {
    const notes: string[] = []
    const clock = { now: 50, tick: () => {} }
    render(<Strip enabled notes={notes} clock={clock} />)
    const play = screen.getByTestId('chords-play')
    // Filled only while it runs: with nothing playing it has an edge.
    expect(play.dataset.tone).toBe('line')
    fireEvent.click(play)
    expect(play.getAttribute('aria-pressed')).toBe('true')
    expect(play.dataset.tone).not.toBe('line')
    // Open strums: the first note is there at once, the others within its 32 ms.
    expect(notes).toEqual([`on ${C_MAJOR_LOOP[0][0]}`])
    advance(clock, 0.05)
    expect(notes).toEqual(C_MAJOR_LOOP[0].map((note) => `on ${note}`))
    expect(play.textContent).toBe('Stop')
    expect(chord(0).getAttribute('aria-current')).toBe('step')
    expect(chord(1).getAttribute('aria-current')).toBeNull()
    expect(chord(0).dataset.active).toBe('true')
    expect(screen.getByTestId('chord-state-0').textContent).toBe('sounding')
    expect(screen.getByTestId('chord-state-1').textContent).toBe('')
    // The card that sounds fills along its lower edge: two seconds of its eight are a quarter.
    advance(clock, 1.95)
    await waitFor(() => expect(filled(0)).toBe('0.250'))
    // Eight seconds a chord: the second one follows the first.
    notes.length = 0
    advance(clock, 6.05)
    expect(notes.slice(0, 3)).toEqual(C_MAJOR_LOOP[0].map((note) => `off ${note}`))
    expect(notes).toContain(`on ${C_MAJOR_LOOP[1][0]}`)
    expect(chord(1).getAttribute('aria-current')).toBe('step')
    expect(chord(0).dataset.active).toBeUndefined()
    expect(filled(0)).toBe('')
    await waitFor(() => expect(filled(1)).not.toBe(''))
    advance(clock, 0.05)
    notes.length = 0
    fireEvent.click(play)
    expect(notes).toEqual(C_MAJOR_LOOP[1].map((note) => `off ${note}`))
    expect(play.getAttribute('aria-pressed')).toBe('false')
    expect(play.textContent).toBe('Play the loop')
    expect(chord(1).getAttribute('aria-current')).toBeNull()
    expect(filled(1)).toBe('')
  })

  it('swaps the picked chord where a swap is pressed, heard at once on the chord that sounds', () => {
    const notes: string[] = []
    const edits: string[] = []
    const clock = { now: 50, tick: () => {} }
    render(<Strip enabled notes={notes} clock={clock} edits={edits} />)
    fireEvent.click(screen.getByTestId('chords-play'))
    advance(clock, 1)
    notes.length = 0
    // The second place, picked and not sounding yet: nothing is struck, the loop is another.
    fireEvent.click(chord(1))
    fireEvent.click(cell(1, 4))
    advance(clock, 0.05)
    expect(labels()).toEqual(['C', 'G', 'Am', 'F'])
    expect(numerals()).toEqual(['I', 'V', 'vi', 'IV'])
    expect(lit(1)).toEqual([4])
    expect(notes).toEqual([])
    // The first place, sounding now: C gives way to Am there and then.
    const swapped = withChord(withChord(DEFAULT_CHORDS, 1, 4), 0, 5)
    fireEvent.click(chord(0))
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
    // The row of swaps is the held chord's: a swap lands on it.
    notes.length = 0
    fireEvent.click(cell(2, 3))
    advance(clock, 0.05)
    expect(labels()).toEqual(['C', 'Em', 'F', 'F'])
    expect(notes.filter((note) => note.startsWith('on'))).toEqual(
      voiced(withChord(DEFAULT_CHORDS, 2, 3), 2)[0].map((note) => `on ${note}`),
    )
    // Another of the four is changed without leaving the held one: the swaps are sent there, and the loop stays.
    expect(screen.getByTestId('chords-aim-2').getAttribute('aria-pressed')).toBe('true')
    notes.length = 0
    fireEvent.click(screen.getByTestId('chords-aim-0'))
    expect(inHand()).toBe(screen.getByRole('group', { name: 'Chord 1' }))
    fireEvent.click(cell(0, 4))
    advance(clock, 0.05)
    expect(labels()).toEqual(['G', 'Em', 'F', 'F'])
    expect(notes).toEqual([])
    expect(chord(2).getAttribute('aria-current')).toBe('step')
    // A press on a card moves the loop, and the swaps go with it again.
    fireEvent.click(chord(2))
    expect(screen.getByTestId('chords-aim-2').getAttribute('aria-pressed')).toBe('true')
    // Letting go picks the loop up where the bars are: nine seconds in, the second chord.
    notes.length = 0
    fireEvent.click(hold)
    expect(screen.queryByTestId('chords-aim-0')).toBeNull()
    advance(clock, 0.05)
    expect(hold.getAttribute('aria-pressed')).toBe('false')
    expect(chord(1).getAttribute('aria-current')).toBe('step')
    expect(notes.filter((note) => note.startsWith('on'))).toEqual(
      voiced(withChord(DEFAULT_CHORDS, 2, 3))[1].map((note) => `on ${note}`),
    )
  })

  it('says of a held chord the notes it sounds with, which are not the ones it has in the loop', () => {
    const notes: string[] = []
    const clock = { now: 50, tick: () => {} }
    render(<Strip enabled notes={notes} clock={clock} />)
    fireEvent.change(select('chords-colour'), { target: { value: '2' } })
    // In the loop Em7 is led to from Cmaj7 and sits on its seventh.
    expect(chord(1).title).toContain('Em7/D: D2 E3 G4 B4.')
    fireEvent.click(chord(1))
    fireEvent.click(screen.getByTestId('chords-play'))
    advance(clock, 1)
    notes.length = 0
    fireEvent.click(screen.getByTestId('chords-hold'))
    advance(clock, 0.05)
    advance(clock, 0.05)
    // Held, it sits on its fifth: what is struck is what its name and its info text say.
    const struck = notes.filter((note) => note.startsWith('on')).map((note) => noteName(Number(note.slice(3))))
    expect(struck).toEqual(['B1', 'E3', 'G4', 'D5'])
    expect(chord(1).title).toContain(`Em7/B: ${struck.join(' ')}.`)
    expect(findInfo(chord(1), document.body)?.entry.text).toContain(`Em7/B: ${struck.join(' ')}. It sounds now`)
    // The others say how they would sit once the loop is moved to them.
    expect(chord(0).title).toContain(
      `: ${voiced(withColour(DEFAULT_CHORDS, null, 2), 0)[0].map(noteName).join(' ')}.`,
    )
    // Hold off, the four are led from one to the next again.
    fireEvent.click(screen.getByTestId('chords-hold'))
    expect(chord(1).title).toContain('Em7/D: D2 E3 G4 B4.')
  })

  it('points the steps and Any at the chord that was clicked', () => {
    const edits: string[] = []
    render(<Strip enabled edits={edits} />)
    // Nothing plays and nothing was clicked: the first chord is the one.
    expect(chord(0).getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('chords-another').textContent).toBe('Any')
    expect(screen.getByTestId('chords-another').getAttribute('aria-label')).toBe('New chord 1')
    fireEvent.click(chord(1))
    expect(chord(1).getAttribute('aria-pressed')).toBe('true')
    expect(chord(0).getAttribute('aria-pressed')).toBe('false')
    expect(screen.getByTestId('chords-another').getAttribute('aria-label')).toBe('New chord 2')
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

  /** Plays the chords with Drift on for `rounds` times round, and says what each round had. */
  const drifted = (seed: number, rounds: number): string[][] => {
    const clock = { now: 50, tick: () => {} }
    const view = render(<Strip enabled clock={clock} seed={seed} />)
    fireEvent.click(screen.getByTestId('chords-play'))
    fireEvent.click(screen.getByTestId('chords-drift'))
    const heard = [labels()]
    for (let round = 1; round < rounds; round += 1) {
      for (let bar = 0; bar < 4; bar += 1) advance(clock, 8)
      heard.push(labels())
    }
    view.unmount()
    return heard
  }

  it('drifts: each time round one chord moves on, and nothing is written as it does', () => {
    const edits: string[] = []
    const clock = { now: 50, tick: () => {} }
    render(<Strip enabled clock={clock} edits={edits} seed={7} />)
    fireEvent.click(screen.getByTestId('chords-play'))
    const drift = screen.getByTestId('chords-drift')
    fireEvent.click(drift)
    expect(drift.getAttribute('aria-pressed')).toBe('true')
    // Turning it on is the edit, kept with the piece; the drifting itself is worked out, not saved.
    expect(edits).toEqual(['Drift on'])
    for (let bar = 0; bar < 3; bar += 1) advance(clock, 8)
    expect(labels()).toEqual(['C', 'Em', 'Am', 'F'])
    // Round to the first chord again: the third has moved, the others have not.
    advance(clock, 8)
    const once = labels()
    expect([once[0], once[1], once[3]]).toEqual(['C', 'Em', 'F'])
    expect(once[2]).not.toBe('Am')
    // And the fourth the time after; home stays.
    for (let bar = 0; bar < 4; bar += 1) advance(clock, 8)
    const twice = labels()
    expect(twice.slice(0, 3)).toEqual(once.slice(0, 3))
    expect(twice[3]).not.toBe('F')
    expect(edits).toEqual(['Drift on'])
    // Longer chords have come round fewer times; the drift goes on from the chords as they stand.
    for (let bar = 0; bar < 3; bar += 1) advance(clock, 8)
    expect(chord(3).getAttribute('aria-current')).toBe('step')
    fireEvent.change(select('chords-length'), { target: { value: '3' } })
    expect(labels()).toEqual(twice)
    advance(clock, 0.05)
    expect(chord(1).getAttribute('aria-current')).toBe('step')
    expect(labels()).toEqual(twice)
    fireEvent.change(select('chords-length'), { target: { value: '2' } })
    advance(clock, 0.05)
    expect(labels()).toEqual(twice)
    expect(edits).toEqual(['Drift on', 'Chord settings', 'Chord settings'])
    // Off, the loop is left as it stands.
    fireEvent.click(drift)
    expect(drift.getAttribute('aria-pressed')).toBe('false')
    expect(edits).toEqual(['Drift on', 'Chord settings', 'Chord settings', 'Drift off'])
    for (let bar = 0; bar < 4; bar += 1) advance(clock, 8)
    expect(labels()).toEqual(twice)
    expect(edits).toHaveLength(4)
  })

  it('says of Drift what the piece keeps: the switch and the chords it starts from, not where they have got to', () => {
    render(<Strip enabled seed={7} />)
    const drift = screen.getByTestId('chords-drift')
    const said = () => findInfo(drift, document.body)?.entry.text ?? ''
    expect(said()).not.toContain('is saved with the arrangement')
    fireEvent.click(drift)
    expect(said()).not.toContain('is saved with the arrangement')
    expect(said()).toContain('worked out from the seed of the piece each time and not saved')
  })

  it('drifts the same way every time for one seed, and another way for another', () => {
    const first = drifted(7, 6)
    expect(drifted(7, 6)).toEqual(first)
    expect(new Set(first.map((round) => round.join(' '))).size).toBe(6)
    expect(drifted(8, 6)).not.toEqual(first)
  })

  it('goes back into the drift with the piece: a round has the chords it had', () => {
    // The timeline plays, and the test says where it is: seconds since the piece began.
    const clock = { now: 0, tick: () => {} }
    const place = { sec: 0 }
    render(<Strip enabled clock={clock} seed={7} timeline={() => place.sec} />)
    fireEvent.click(screen.getByTestId('chords-drift'))
    fireEvent.click(screen.getByTestId('chords-play'))
    const at = (seconds: number) => {
      place.sec = seconds
      advance(clock, 0.05)
      return labels()
    }
    const rounds = [at(1), at(33), at(65), at(97)]
    expect(new Set(rounds.map((round) => round.join(' '))).size).toBe(4)
    // Back to the second time round, then on past where it was: the same chords as before.
    expect(at(40)).toEqual(rounds[1])
    expect(at(100)).toEqual(rounds[3])
    expect(at(2)).toEqual(['C', 'Em', 'Am', 'F'])
  })

  it('takes an edit by hand as where the drift goes on from, until the piece is gone back in', () => {
    const edits: string[] = []
    const clock = { now: 0, tick: () => {} }
    const place = { sec: 0 }
    render(<Strip enabled clock={clock} edits={edits} seed={7} timeline={() => place.sec} />)
    fireEvent.click(screen.getByTestId('chords-drift'))
    fireEvent.click(screen.getByTestId('chords-play'))
    const at = (seconds: number) => {
      place.sec = seconds
      advance(clock, 0.05)
      return labels()
    }
    at(1)
    const drifted2 = at(65)
    // The first chord, nudged while the loop has drifted: the others stay as they sound.
    fireEvent.click(chord(0))
    fireEvent.click(screen.getByTestId('chords-nudge-up'))
    const edited = labels()
    expect(edited.slice(1)).toEqual(drifted2.slice(1))
    expect(edited[0]).not.toBe('C')
    expect(edits).toEqual(['Drift on', 'Swap chord'])
    // The same round still has them, and the next one moves on from them.
    expect(at(70)).toEqual(edited)
    const next = at(97)
    expect(next).not.toEqual(edited)
    expect(next[0]).toBe(edited[0])
    // From the start again, the edited chords are the ones the piece begins with.
    expect(at(2)).toEqual(edited)
    expect(edits).toEqual(['Drift on', 'Swap chord'])
  })

  it("follows the scale bar's key, whether or not the keys are locked to it", () => {
    render(<Strip enabled />)
    fireEvent.change(screen.getByTestId('scale-root'), { target: { value: '2' } })
    fireEvent.change(screen.getByTestId('scale-name'), { target: { value: 'minor-pentatonic' } })
    expect(screen.getByTestId('scale-toggle').getAttribute('aria-pressed')).toBe('false')
    expect(screen.getByTestId('chords-key').textContent).toContain('D minor')
    expect(labels()).toEqual(['Dm', 'F', 'B♭', 'Gm'])
    expect(spelled()).toEqual(['D F A', 'F A C', 'B♭ D F', 'G B♭ D'])
    expect(head(0)).toEqual(['Dm', 'i'])
  })

  it('colours one chord or all four', () => {
    render(<Strip enabled />)
    expect(options('chords-colour')).toEqual(['Triad', 'Sus 2', '6th', '7th', 'Add 9', '9th'])
    expect(select('chords-colour').closest('[role="group"]')).toBe(screen.getByRole('group', { name: 'All four' }))
    // One picker sets the chord that edits go to, and says which: the first, then the one clicked.
    expect(select('chord-colour-0').closest('[role="group"]')).toBe(screen.getByRole('group', { name: 'Chord 1' }))
    fireEvent.click(chord(1))
    expect(screen.queryByTestId('chord-colour-0')).toBeNull()
    expect(select('chord-colour-1').closest('[role="group"]')).toBe(screen.getByRole('group', { name: 'Chord 2' }))
    fireEvent.change(select('chord-colour-1'), { target: { value: '2' } })
    expect(labels()).toEqual(['C', 'Em7', 'Am', 'F'])
    expect(spelled()[1]).toBe('E G B D')
    // The four differ: the shared choice says so until it is used.
    expect(options('chords-colour')[0]).toBe('Mixed')
    expect(select('chords-colour').value).toBe('')
    fireEvent.change(select('chords-colour'), { target: { value: '2' } })
    expect(labels()).toEqual(['Cmaj7', 'Em7', 'Am7', 'Fmaj7'])
    expect(options('chords-colour')).toHaveLength(6)
    expect(select('chords-colour').value).toBe('2')
    expect(select('chord-colour-1').value).toBe('2')
    // A chord of four notes can share more than three dots show; the info view says so.
    fireEvent.click(chord(2))
    expect(cell(2, 2).dataset.shared).toBe('4')
    expect(pips(2, 2)).toBe(3)
    expect(ringSays()).toContain('Three dots stand for three or more.')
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
    // The Steps feel is named by its two notes: the moving one and the triad note under it.
    expect(labels()).toEqual(['C · G', 'E · C', 'A · G', 'F · E'])
    // Its swaps are the scale, a swap a note with the step it is.
    expect([0, 1, 2, 3, 4, 5, 6].map((degree) => head(degree)[0])).toEqual([
      'C',
      'D',
      'E',
      'F',
      'G',
      'A',
      'B',
    ])
    expect(head(5)).toEqual(['A', '6'])
    fireEvent.click(chord(2))
    expect(lit(2)).toEqual([5])
    expect(cell(2, 5).textContent).toBe('A6')
    // It counts no shared notes: no dots, and no word of them.
    expect(pips(2, 0)).toBeNull()
    expect(screen.queryByTestId('chords-legend')).toBeNull()
    expect(ringSays()).not.toContain('dot')
    fireEvent.change(select('chords-octave'), { target: { value: '4' } })
    expect(chord(0).title).toContain('C5')
  })

  it('says in the info view what every control of the chords does', async () => {
    const { live } = await buildEngine()
    const { container } = render(<Strip live={live} />)
    expect(undescribedControls(container)).toEqual([])
    // Playing and held on a chord, with Drift on: the same controls, saying what they do now.
    fireEvent.click(screen.getByTestId('chords-play'))
    fireEvent.click(chord(2))
    fireEvent.click(screen.getByTestId('chords-hold'))
    fireEvent.click(screen.getByTestId('chords-drift'))
    expect(undescribedControls(container)).toEqual([])
    // The Steps feel has swaps of its own, without dots.
    fireEvent.change(select('chords-feel'), { target: { value: '2' } })
    expect(ringSays()).not.toContain('dot')
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('Mix first', () => {
  it('starts in the Mix, named by the first tab, with no chain drawn', () => {
    render(<Strip own />)
    // Mix is the underlined one of the tabs over the view, and the view is named by it: it has no title besides.
    expect(pressed()).toEqual(['strip-view-mix'])
    expect(screen.queryAllByRole('heading')).toEqual([])
    expect(screen.getByRole('region', { name: /^Mix/ })).toBe(screen.getByTestId('mixer'))
    expect(screen.getByTestId('device-chain').hidden).toBe(true)
    expect(screen.queryByTestId('device-channel')).toBeNull()
    expect(screen.queryByTestId('chain-side')).toBeNull()
  })

  it('goes into a chain from a strip and comes back with Mix, telling the page', () => {
    const seen: StripView[] = []
    render(<Strip own onViewChange={(next) => seen.push(next)} />)
    const keyboard = screen.getByTestId('device-keyboard')
    // Nothing of a channel is drawn in the Mix, and the keyboard and MIDI
    // stay mounted under it, so the keys go on playing.
    expect(screen.queryByTestId('device-play')).toBeNull()
    expect(screen.getByTestId('device-midi')).toBeTruthy()

    fireEvent.click(screen.getByTestId('mix-open-chain-keys'))
    expect(seen).toEqual(['chain'])
    expect(screen.queryByTestId('mixer')).toBeNull()
    expect(screen.getByTestId('device-chain').hidden).toBe(false)
    expect(screen.getByTestId('note-sources').hidden).toBe(false)
    expect(shownChain()).toBe('instrument')
    expect(screen.getByTestId('device-keyboard')).toBe(keyboard)

    // Keys is the lit one of the four places now, and Mix is the way back.
    expect(screen.getByTestId('bar-place-instrument').getAttribute('aria-pressed')).toBe('true')
    const back = screen.getByTestId('strip-view-mix')
    expect(back.getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(back)
    expect(seen).toEqual(['chain', 'mix'])
    expect(screen.getByTestId('mixer')).toBeTruthy()
    expect(screen.getByTestId('device-chain').hidden).toBe(true)
  })

  it('keeps the four tabs over every view, the one in view underlined, and the Master\'s while it shows', () => {
    const seen: StripView[] = []
    render(<Strip own onViewChange={(next) => seen.push(next)} />)
    const FOUR = ['strip-view-mix', 'bar-place-sound', 'bar-place-instrument', 'bar-place-input']
    expect(tabs()).toEqual(FOUR)
    expect(pressed()).toEqual(['strip-view-mix'])
    // Beside each word is what the place holds now.
    expect(screen.getByTestId('bar-place-mix-note').textContent).toBe('No sounds yet')
    expect(screen.getByTestId('bar-place-sound-note').textContent).toBe('None yet')
    expect(screen.getByTestId('bar-place-input-note').textContent).toBe('Off')

    fireEvent.click(screen.getByTestId('bar-place-input'))
    expect(seen).toEqual(['chain'])
    expect(shownChain()).toBe('input')
    expect(pressed()).toEqual(['bar-place-input'])
    // From one chain straight into another, with no stop in the Mix.
    fireEvent.click(screen.getByTestId('bar-place-instrument'))
    expect(shownChain()).toBe('instrument')
    expect(pressed()).toEqual(['bar-place-instrument'])
    expect(tabs()).toEqual(FOUR)
    // The Master is none of the four: it has a tab of its own for as long as its chain shows, so something is always underlined.
    openChain('master')
    expect(tabs()).toEqual([...FOUR, 'bar-place-master'])
    expect(pressed()).toEqual(['bar-place-master'])
    fireEvent.click(screen.getByTestId('strip-view-mix'))
    expect(tabs()).toEqual(FOUR)
    expect(pressed()).toEqual(['strip-view-mix'])
  })

  it('starts a chain from its left when another one shows, and leaves the one in view where it stands', () => {
    render(<Strip own />)
    fireEvent.click(screen.getByTestId('bar-place-instrument'))
    const chain = screen.getByTestId('device-chain')
    chain.scrollLeft = 300
    // Another place: its chain opens at its start, not where the last one was left.
    fireEvent.click(screen.getByTestId('bar-place-input'))
    expect(chain.scrollLeft).toBe(0)
    // The same chain keeps its place over a look at the Mix,
    chain.scrollLeft = 120
    fireEvent.click(screen.getByTestId('strip-view-mix'))
    fireEvent.click(screen.getByTestId('bar-place-input'))
    expect(chain.scrollLeft).toBe(120)
    // and the picker over the strip starts a chain from its left as a place does.
    openChain('master')
    expect(chain.scrollLeft).toBe(0)
  })

  it('picks a sound in the chain by its name: the sound is selected and its chain shows', async () => {
    const { live, ctx } = await buildEngine()
    const sounds = [
      { sampleId: 7, name: 'Rain on tin' },
      { sampleId: 9, name: 'Choir pad' },
    ]
    for (const sound of sounds) {
      live.document.apply({ type: 'batch', ops: soundOps(live.document.score, sound) }, { history: false })
    }
    await live.whenRendered()
    const channels: MixChannel[] = sounds.map((sound, index) => ({
      ...sound,
      colour: index + 2,
      kind: null,
      strokes: 1,
      strip: live.brushTrack(sound.sampleId)!.track.strip,
      pinned: BRUSH_PINNED_INSERTS,
    }))
    const picked: number[] = []
    function Page() {
      const [active, setActive] = useState(7)
      const sound = sounds.find((entry) => entry.sampleId === active)!
      return (
        <Strip
          live={live}
          sound={{ ...sound, colour: 2 }}
          mix={{
            channels,
            activeSampleId: active,
            onSelect: (id) => {
              picked.push(id)
              setActive(id)
            },
          }}
        />
      )
    }
    render(<Page />)
    // Every sound by its name, in the order of the Mix, then the channels that are always there.
    expect(channelTabs().map((entry) => entry.textContent)).toEqual([
      'Rain on tin',
      'Choir pad',
      'Keys',
      'Mic',
      'Master',
    ])
    fireEvent.change(picker(), { target: { value: 'sound:9' } })
    expect(picked).toEqual([9])
    expect(shownChain()).toBe('sound')
    expect(picker().value).toBe('sound:9')
    expect(screen.getByRole('region', { name: 'Choir pad chain' })).toBeTruthy()
    expect(within(screen.getByTestId('chain-side')).getByTestId('mixer-strip-9')).toBeTruthy()
    await ctx.close()
  })

  it('shows the view the page keeps', () => {
    const { rerender } = render(<Strip view="mix" />)
    expect(screen.getByTestId('mixer')).toBeTruthy()
    rerender(<Strip view="chain" />)
    expect(screen.queryByTestId('mixer')).toBeNull()
  })

  it('plays the computer keys while the mix shows', () => {
    const notes: string[] = []
    render(<Strip enabled notes={notes} view="mix" />)
    fireEvent.keyDown(window, { key: 'a' })
    fireEvent.keyUp(window, { key: 'a' })
    expect(notes).toEqual(['on 48', 'off 48'])
  })

  it('says in the info view what the tabs and the list of channels do, in either view', () => {
    const { container } = render(<Strip own />)
    // Each tab says its own, and none the same as another's.
    const said = tabs().map((id) => findInfo(screen.getByTestId(id!), container)!.entry)
    expect(said.map((entry) => entry.title)).toEqual(['Mix', 'Sound chain', 'Keys chain', 'Mic chain'])
    for (const entry of said) expect(entry.text).toMatch(/ab of the bottom bar: /)
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(screen.getByTestId('mix-open-chain-keys'))
    expect(infoOf(picker())).toContain('Keys chain')
    expect(undescribedControls(container)).toEqual([])
  })
})

describe('The mix', () => {
  const RAIN = { sampleId: 7, name: 'Rain on tin' }
  const CHOIR = { sampleId: 9, name: 'Choir pad' }

  /** An engine with a track for each sound, and the channels the page would list for them. */
  async function mixOf(...sounds: { sampleId: number; name: string }[]) {
    const { live, ctx } = await buildEngine()
    for (const sound of sounds) {
      const ops = soundOps(live.document.score, sound)
      live.document.apply({ type: 'batch', ops }, { history: false })
    }
    await live.whenRendered()
    const channels: MixChannel[] = sounds.map((sound, index) => ({
      ...sound,
      colour: index + 2,
      kind: index === 0 ? 'texture' : null,
      strokes: index === 0 ? 2 : 1,
      strip: live.brushTrack(sound.sampleId)!.track.strip,
      pinned: BRUSH_PINNED_INSERTS,
    }))
    return { live, ctx, channels }
  }

  const strip = (id: string | number) => screen.getByTestId(`mixer-strip-${id}`)
  const part = (id: string | number, name: string) => screen.getByTestId(`mixer-strip-${id}-${name}`)
  const text = (id: string | number, name: string) => part(id, name).textContent
  /** The slider inside the fader or the pan of a strip. */
  const fader = (id: string | number, name = 'fader') => sliderPart(part(id, name))
  /** The level as the number under the fader reads it. */
  const db = (id: string | number) => fader(id).getAttribute('aria-valuetext')
  const stripIds = () =>
    [...screen.getByTestId('mixer').querySelectorAll('section')].map((section) =>
      section.getAttribute('data-testid'),
    )

  it('writes a level, a count of effects and a count of strokes the way they are read', () => {
    expect([levelText(1), levelText(0.5), levelText(2), levelText(0)]).toEqual([
      '0.0 dB',
      '−6.0 dB',
      '+6.0 dB',
      '−∞ dB',
    ])
    expect([effectsText(0), effectsText(1), effectsText(3)]).toEqual(['No effects', '1 effect', '3 effects'])
    expect([strokesText(1), strokesText(2), strokesText(0)]).toEqual(['1 stroke', '2 strokes', '0 strokes'])
  })

  it('holds the peak of a painted sound at the head of its own strip, and lets it go with the sound', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    const frames = new ManualFrames()
    const { rerender } = render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} frames={frames} mix={{ channels }} />)
    const taps = () =>
      [...(channels[0].strip.output as unknown as MockAudioNode).outputs].filter((next) => next.kind === 'analyser') as MockAnalyserNode[]
    // Two taps on the sound's strip: its meter, and the watch that holds its peak.
    await waitFor(() => expect(taps()).toHaveLength(2))
    for (const tap of taps()) tap.level = 0.5
    act(() => frames.flush(1000))
    expect(text(7, 'peak')).toBe('−6.0')
    expect(part(7, 'peak').getAttribute('aria-label')).toBe('Reset the peak of Rain on tin')
    // Each sound has its own.
    expect(text(9, 'peak')).toBe('−∞')
    // A press on one lets go of that one.
    fireEvent.click(part(7, 'peak'))
    expect(text(7, 'peak')).toBe('−∞')
    act(() => frames.flush(1100))
    expect(text(7, 'peak')).toBe('−6.0')
    // The sound leaves the mix and comes back: what it held went with it.
    rerender(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} frames={frames} mix={{ channels: channels.slice(1) }} />)
    expect(screen.queryByTestId('mixer-strip-7')).toBeNull()
    rerender(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} frames={frames} mix={{ channels }} />)
    expect(text(7, 'peak')).toBe('−∞')
  })

  it('has a strip for each painted sound, then the keys and the mic, and the Master at the end', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
    expect(stripIds()).toEqual([
      'mixer-strip-7',
      'mixer-strip-9',
      'mixer-strip-keys',
      'mixer-strip-mic',
      'mixer-strip-master',
    ])
    // The Master is outside what scrolls, past the gap.
    const scroller = screen.getByTestId('mixer-strips')
    expect(scroller.contains(strip('mic'))).toBe(true)
    expect(scroller.contains(strip('master'))).toBe(false)
    expect(scroller.nextElementSibling).toBe(screen.getByTestId('mixer-gap'))
    expect(screen.getByTestId('mixer-gap').nextElementSibling).toBe(strip('master'))
    expect(screen.getByTestId('mixer-gap').textContent).toBe('')

    expect(['7', '9', 'keys', 'mic', 'master'].map((id) => text(id, 'name'))).toEqual([
      'Rain on tin',
      'Choir pad',
      'Keys',
      'Mic',
      'Master',
    ])
    expect(['7', '9', 'keys', 'mic', 'master'].map((id) => text(id, 'note'))).toEqual([
      '2 strokes',
      '1 stroke',
      'Sine',
      'Off',
      'To speakers',
    ])
    // The strip has the colour of its sound's brush, which the edge across its top and its meter are drawn in; the others have their channel's.
    expect(['7', '9', 'keys', 'mic', 'master'].map((id) => strip(id).style.getPropertyValue('--al-strip-hue'))).toEqual([
      'var(--lm-brush-2)',
      'var(--lm-brush-3)',
      'var(--al-ch-keys)',
      'var(--al-ch-mic)',
      'var(--al-ch-master)',
    ])
    // Its kind, when known, leads the head of the strip.
    expect(part(7, 'note').querySelector('.lm-sound-icon')).toBeTruthy()
    expect(part(9, 'note').querySelector('.lm-sound-icon')).toBeNull()
    expect(strip(7).firstElementChild!.contains(part(7, 'note'))).toBe(true)

    // Pan as a knob, M and S where the channel has them: not on the Master.
    for (const id of ['7', '9', 'keys', 'mic']) {
      expect(part(id, 'pan').tagName).toBe('PRO-KNOB')
      expect(fader(id, 'pan').getAttribute('aria-valuetext')).toBe('C')
      expect(text(id, 'mute')).toBe('M')
      expect(text(id, 'solo')).toBe('S')
    }
    // The numbers at the head count the strips as F1 to F8 do: the sounds, then the keys. The mic's head is its switch, and its M says the key.
    const places = ['7', '9', 'keys'].map((id) => strip(id).querySelector('.al-strip__place')!)
    expect(places.map((place) => [place.textContent, place.getAttribute('title')])).toEqual([
      ['1', 'Channel 1: F1 mutes it'],
      ['2', 'Channel 2: F2 mutes it'],
      ['3', 'Channel 3: F3 mutes it'],
    ])
    expect(strip('mic').querySelector('.al-strip__place')).toBeNull()
    expect(findInfo(part('mic', 'mute'), document.body)?.entry.text).toContain('Key: F4.')
    for (const control of ['pan', 'mute', 'solo']) {
      expect(screen.queryByTestId(`mixer-strip-master-${control}`)).toBeNull()
    }
    // Every strip has an upright fader in dB with its meter and its level read out.
    for (const id of ['7', '9', 'keys', 'mic', 'master']) {
      expect(fader(id).getAttribute('aria-orientation')).toBe('vertical')
      expect(fader(id).getAttribute('aria-valuemin')).toBe('-60')
      expect(part(id, 'meter').getAttribute('role')).toBe('meter')
    }
    // They have one scale, though the Keys', the Mic's and the Master's stop short of its top.
    expect(['7', '9', 'keys', 'mic', 'master'].map((id) => fader(id).getAttribute('aria-valuemax'))).toEqual(Array(5).fill('6'))
    expect(['7', '9', 'keys', 'mic'].map(db)).toEqual(Array(4).fill('0.0 dB'))
    expect(db('master')).toBe(levelText(DEFAULT_MASTER_SETTINGS.masterGain))
    // Every meter has two bars, the peak and the average level; nothing reaches the Master yet.
    for (const id of ['7', 'keys', 'master']) {
      expect([...part(id, 'meter').querySelectorAll('.lm-meter__bar')].map((bar) => bar.getAttribute('data-kind'))).toEqual(['peak', 'rms'])
    }
    expect(screen.getByTestId('mixer-master-peak').textContent).toBe('−∞')
    expect(screen.getByTestId('mixer-master-rms').textContent).toBe('−∞')
  })

  it('names the Keys strip after the instrument and says whether the mic is on', async () => {
    const { live } = await buildEngine()
    const bells = instrumentChoices()[1]
    const { rerender } = render(<Strip live={live} view="mix" instrumentId={bells.id} />)
    expect(text('keys', 'note')).toBe(bells.name)
    expect(strip('mic').classList.contains('al-strip--off')).toBe(true)
    rerender(
      <Strip
        live={live}
        view="mix"
        input={{ ...liveInput, input: { ...liveInput.input, enabled: true } }}
      />,
    )
    expect(text('mic', 'note')).toBe('On')
    expect(strip('mic').classList.contains('al-strip--off')).toBe(false)
  })

  it('switches the live input on and off from the Mic strip, as the power switch in its chain does', async () => {
    const { live } = await buildEngine()
    const asked: boolean[] = []
    const withInput = (state: Partial<LiveInputPanelProps['input']>): LiveInputPanelProps => ({
      ...liveInput,
      input: { ...liveInput.input, ...state },
      onInputEnabledChange: (on) => asked.push(on),
    })
    const power = () => part('mic', 'power') as HTMLButtonElement
    const { rerender, container } = render(<Strip live={live} view="mix" input={withInput({})} />)
    // Off: the line under the name is the switch, unlit, and a press asks for the input.
    expect(power().contains(part('mic', 'note'))).toBe(true)
    expect(power().getAttribute('aria-label')).toBe('Mic input: Off')
    expect(power().getAttribute('aria-pressed')).toBe('false')
    expect(infoOf(power())).toBe('Input')
    expect(findInfo(power(), document.body)?.entry.text).toContain('A press opens the input device')
    fireEvent.click(power())
    expect(asked).toEqual([true])

    // While the browser is asked for the device there is nothing to press.
    rerender(<Strip live={live} view="mix" input={withInput({ busy: true })} />)
    expect(text('mic', 'note')).toBe('Opening')
    expect(power().disabled).toBe(true)

    // On: lit, and a press closes the input.
    rerender(<Strip live={live} view="mix" input={withInput({ enabled: true })} />)
    expect(text('mic', 'note')).toBe('On')
    expect(power().getAttribute('aria-pressed')).toBe('true')
    expect(power().disabled).toBe(false)
    expect(findInfo(power(), document.body)?.entry.text).toContain('A press closes it')
    fireEvent.click(power())
    expect(asked).toEqual([true, false])

    // A Link channel that is waited for is switched on, and a press lets go of it.
    rerender(<Strip live={live} view="mix" input={withInput({ kind: 'link', waiting: true })} />)
    expect(text('mic', 'note')).toBe('Waiting')
    expect(power().getAttribute('aria-pressed')).toBe('true')
    expect(strip('mic').classList.contains('al-strip--off')).toBe(true)
    fireEvent.click(power())
    expect(asked).toEqual([true, false, false])
    // A Link channel that is being opened is waited for too: it can be let go of meanwhile.
    rerender(<Strip live={live} view="mix" input={withInput({ kind: 'link', waiting: true, busy: true })} />)
    expect(text('mic', 'note')).toBe('Opening')
    expect(power().disabled).toBe(false)
    // Set to a Link channel and off, the switch says no microphone is asked for.
    rerender(<Strip live={live} view="mix" input={withInput({ kind: 'link' })} />)
    expect(findInfo(power(), document.body)?.entry.text).toContain('no microphone is asked for')
    expect(undescribedControls(container)).toEqual([])
  })

  it('has nothing to press on the Mic strip’s switch before audio starts', () => {
    const asked: boolean[] = []
    render(<Strip view="mix" input={{ ...liveInput, onInputEnabledChange: (on) => asked.push(on) }} />)
    const power = part('mic', 'power') as HTMLButtonElement
    expect(power.disabled).toBe(true)
    expect(findInfo(power, document.body)?.entry.text).toContain('Works once audio has started.')
    fireEvent.click(power)
    expect(asked).toEqual([])
  })

  it('turns to the chain of the Mic when the input could not be opened from the mix', async () => {
    const { live } = await buildEngine()
    const refused = 'The microphone is not allowed on this page.'
    const withInput = (state: Partial<LiveInputPanelProps['input']>): LiveInputPanelProps => ({
      ...liveInput,
      input: { ...liveInput.input, ...state },
    })
    const views: StripView[] = []
    const onViewChange = (view: StripView) => void views.push(view)
    const { rerender } = render(<Strip live={live} input={withInput({})} onViewChange={onViewChange} />)
    fireEvent.click(screen.getByTestId('strip-view-mix'))
    views.length = 0
    // A refusal that was there before the press (Record met it, say) turns nothing.
    rerender(<Strip live={live} input={withInput({ error: refused })} onViewChange={onViewChange} />)
    expect(views).toEqual([])
    expect(findInfo(part('mic', 'power'), document.body)?.entry.text).toContain(refused)
    expect(part('mic', 'power').title).toBe(refused)

    fireEvent.click(part('mic', 'power'))
    rerender(<Strip live={live} input={withInput({ busy: true })} onViewChange={onViewChange} />)
    expect(views).toEqual([])
    rerender(<Strip live={live} input={withInput({ error: refused })} onViewChange={onViewChange} />)
    // The chain of the Mic says why, in its Live input block.
    expect(views).toEqual(['chain'])
    expect(shownChain()).toBe('input')
    expect(screen.getByTestId('live-input-error').textContent).toBe(refused)

    // An input that opens leaves the mix where it is, and so does a refusal met later some other way.
    fireEvent.click(screen.getByTestId('strip-view-mix'))
    views.length = 0
    fireEvent.click(part('mic', 'power'))
    rerender(<Strip live={live} input={withInput({ busy: true })} onViewChange={onViewChange} />)
    rerender(<Strip live={live} input={withInput({ enabled: true })} onViewChange={onViewChange} />)
    rerender(<Strip live={live} input={withInput({ error: refused })} onViewChange={onViewChange} />)
    expect(views).toEqual([])
    expect(screen.getByTestId('mixer')).toBeTruthy()
  })

  it('leaves the bar alone when the Mix was left before the input was refused', async () => {
    const { live } = await buildEngine()
    const refused = 'The microphone is not allowed on this page.'
    const withInput = (state: Partial<LiveInputPanelProps['input']>): LiveInputPanelProps => ({
      ...liveInput,
      input: { ...liveInput.input, ...state },
    })
    const views: StripView[] = []
    const onViewChange = (view: StripView) => void views.push(view)
    /** A press on the switch in the Mix, with the browser still asking. */
    const pressInTheMix = (rerender: (ui: React.ReactElement) => void, props: Partial<Parameters<typeof Strip>[0]> = {}) => {
      fireEvent.click(screen.getByTestId('strip-view-mix'))
      fireEvent.click(part('mic', 'power'))
      rerender(<Strip live={live} input={withInput({ busy: true })} onViewChange={onViewChange} {...props} />)
      views.length = 0
    }
    const { rerender } = render(<Strip live={live} input={withInput({})} onViewChange={onViewChange} />)

    // To the chain of the Keys while the browser asks: it stays the Keys' chain.
    pressInTheMix(rerender)
    fireEvent.click(screen.getByTestId('mix-open-chain-keys'))
    views.length = 0
    rerender(<Strip live={live} input={withInput({ error: refused })} onViewChange={onViewChange} />)
    expect(views).toEqual([])
    expect(shownChain()).toBe('instrument')

    // Under the perform deck the bar is put away on the Mix it showed last: the page says it is not on screen.
    pressInTheMix(rerender)
    rerender(<Strip live={live} input={withInput({ busy: true })} onViewChange={onViewChange} mixShown={false} />)
    rerender(<Strip live={live} input={withInput({ error: refused })} onViewChange={onViewChange} mixShown={false} />)
    expect(views).toEqual([])

    // Folded while the browser asks: the folded row goes on naming the Mix.
    pressInTheMix(rerender, { open: true, onOpenChange: () => {} })
    rerender(<Strip live={live} input={withInput({ busy: true })} onViewChange={onViewChange} open={false} onOpenChange={() => {}} />)
    rerender(<Strip live={live} input={withInput({ error: refused })} onViewChange={onViewChange} open={false} onOpenChange={() => {}} />)
    expect(views).toEqual([])
  })

  it('names the Keys strip after a plug-in that is not here, as the instrument’s panel does', async () => {
    const { live } = await buildEngine()
    // An arrangement can name a plug-in this machine does not have: the registry keeps its name.
    const gone = missingNativeDescriptor('native:VST3-Gone-1-2', 'Gone')
    if (!live.engine.devices.has(gone.id)) live.engine.devices.register(gone)
    render(<Strip live={live} view="mix" instrumentId={gone.id} />)
    expect(text('keys', 'note')).toBe('Gone (not available)')
  })

  it('with nothing painted says so in the gap and still shows the keys, the mic and the Master', async () => {
    const { live } = await buildEngine()
    render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} />)
    expect(screen.getByTestId('mixer-gap').textContent).toBe('Each sound you paint adds a strip')
    expect(stripIds()).toEqual(['mixer-strip-keys', 'mixer-strip-mic', 'mixer-strip-master'])
    expect(screen.getByTestId('bar-place-mix-note').textContent).toBe('No sounds yet')
  })

  it('before audio starts shows the three fixed strips with nothing to turn', () => {
    render(<Strip view="mix" />)
    expect(stripIds()).toEqual(['mixer-strip-keys', 'mixer-strip-mic', 'mixer-strip-master'])
    for (const id of ['keys', 'mic', 'master']) {
      expect(fader(id).getAttribute('aria-disabled')).toBe('true')
      expect(fader(id).tabIndex).toBe(-1)
      expect(Number(part(id, 'meter').getAttribute('aria-valuenow'))).toBe(-60)
    }
    expect((part('keys', 'mute') as HTMLButtonElement).disabled).toBe(true)
  })

  describe('merging two channels', () => {
    const MOUSE = { pointerType: 'mouse', pointerId: 1, button: 0, buttons: 1 }
    const FINGER = { pointerType: 'touch', pointerId: 7, button: 0, buttons: 1 }

    /** What the page hands the mix to merge with, each call kept. */
    const mergingOf = (ask: MixMerging['ask'] = null) => ({
      ask,
      onRequest: vi.fn<MixMerging['onRequest']>(),
      onKeep: vi.fn<MixMerging['onKeep']>(),
      onCancel: vi.fn<MixMerging['onCancel']>(),
      onSplit: vi.fn<MixMerging['onSplit']>(),
    })

    let stood: { mockRestore: () => void } | null = null
    afterEach(() => {
      stood?.mockRestore()
      stood = null
    })

    /** Stands each sound's strip 80 wide, in order from the left, in strips 400 wide and 300 high: jsdom lays nothing out. */
    function standStrips(...sampleIds: number[]) {
      stood = vi.spyOn(HTMLElement.prototype, 'getBoundingClientRect').mockImplementation(function (this: HTMLElement) {
        const at = sampleIds.indexOf(Number(this.dataset.channel))
        return at >= 0 ? new DOMRect(at * 80, 0, 80, 300) : new DOMRect(0, 0, 400, 300)
      })
    }

    const at = (x: number, y = 50) => ({ clientX: x, clientY: y })

    it('carries a sound’s name onto another strip, marks both on the way, and asks the page to merge them', async () => {
      const { live, channels } = await mixOf(RAIN, CHOIR)
      const merging = mergingOf()
      const onSelect = vi.fn()
      const { container } = render(
        <Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels, merging, onSelect }} />,
      )
      standStrips(7, 9)
      expect(strip(7).getAttribute('data-channel')).toBe('7')
      expect(findInfo(part(7, 'name'), document.body)?.entry.text).toContain('Dragged onto the name of another sound it merges the two channels')

      // A press that has hardly moved is still the click that picks the sound.
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(22) })
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      expect(screen.queryByTestId('mixer-carried')).toBeNull()

      // Past that the name is in hand: it rides with the pointer and its strip is dimmed where it stands.
      fireEvent.pointerMove(window, { ...MOUSE, ...at(40) })
      expect(strip(7).getAttribute('data-carried')).toBe('true')
      expect(screen.getByTestId('mixer-strips').classList.contains('al-mix__strips--carrying')).toBe(true)
      expect(screen.getByTestId('mixer-carried').textContent).toBe('Rain on tin')
      expect(strip(9).hasAttribute('data-drop')).toBe(false)

      // Over another sound's strip, that strip is lit and the name says where it would go.
      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      expect(strip(9).getAttribute('data-drop')).toBe('true')
      expect(screen.getByTestId('mixer-carried').textContent).toBe('Rain on tininto Choir pad')
      expect(screen.getByTestId('mixer-carried').style.transform).toBe('translate(130px, 40px)')
      // The name in hand is the mix's own picture of the carry, with nothing to press.
      expect(undescribedControls(container)).toEqual([])

      // Past the sounds' strips (the keys, the mic) there is nothing to go into.
      fireEvent.pointerMove(window, { ...MOUSE, ...at(200) })
      expect(strip(9).hasAttribute('data-drop')).toBe(false)
      expect(screen.getByTestId('mixer-carried').textContent).toBe('Rain on tin')

      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      fireEvent.pointerUp(window, { ...MOUSE, ...at(120) })
      expect(merging.onRequest).toHaveBeenCalledExactlyOnceWith(7, 9)
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      expect(strip(9).hasAttribute('data-drop')).toBe(false)
      expect(screen.queryByTestId('mixer-carried')).toBeNull()
      // The click the button sends as it goes up is the carry's: no sound is picked by it, and where the
      // press was the second of two quick ones, no chain is opened by the double-click that follows.
      fireEvent.click(part(9, 'name'))
      fireEvent.doubleClick(part(9, 'name'))
      expect(onSelect).not.toHaveBeenCalled()
      // The one after is a click again.
      await act(async () => {
        await new Promise((done) => setTimeout(done, 0))
      })
      fireEvent.click(part(9, 'name'))
      expect(onSelect).toHaveBeenCalledExactlyOnceWith(9)
    })

    it('merges nothing when the name is let go off the strips, on its own strip, or after Escape', async () => {
      const { live, channels } = await mixOf(RAIN, CHOIR)
      const merging = mergingOf()
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels, merging }} />)
      standStrips(7, 9)

      // Let go between the strips and the Master.
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(300) })
      expect(strip(7).getAttribute('data-carried')).toBe('true')
      fireEvent.pointerUp(window, { ...MOUSE, ...at(300) })
      expect(strip(7).hasAttribute('data-carried')).toBe(false)

      // Let go on the strip it came from.
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(60) })
      expect(strip(7).hasAttribute('data-drop')).toBe(false)
      fireEvent.pointerUp(window, { ...MOUSE, ...at(60) })

      // Far above the strips the pointer is over none of them.
      fireEvent.pointerDown(part(9, 'name'), { ...MOUSE, ...at(100, 290) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(20, 290) })
      expect(strip(7).getAttribute('data-drop')).toBe('true')
      fireEvent.pointerMove(window, { ...MOUSE, ...at(20, 400) })
      expect(strip(7).hasAttribute('data-drop')).toBe(false)
      fireEvent.pointerUp(window, { ...MOUSE, ...at(20, 400) })

      // Escape with the name over a strip puts it back, and the key goes no further.
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      expect(strip(9).getAttribute('data-drop')).toBe('true')
      const behind = vi.fn()
      document.body.addEventListener('keydown', behind)
      fireEvent.keyDown(document.body, { key: 'Escape' })
      document.body.removeEventListener('keydown', behind)
      expect(behind).not.toHaveBeenCalled()
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      expect(strip(9).hasAttribute('data-drop')).toBe(false)
      fireEvent.pointerUp(window, { ...MOUSE, ...at(120) })

      // A pointer the system took away (a call, a gesture) merges nothing either.
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      fireEvent.pointerCancel(window, { ...MOUSE, ...at(120) })
      expect(strip(9).hasAttribute('data-drop')).toBe(false)

      // A press whose button went up unseen (over a menu the press opened) is over: the pointer passing
      // by later takes no name, and the click after it merges nothing.
      const hover = { ...MOUSE, buttons: 0 }
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...hover, ...at(120) })
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      fireEvent.pointerMove(window, { ...MOUSE, ...at(130) })
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      fireEvent.pointerUp(window, { ...MOUSE, ...at(130) })
      // The menu itself ends it too, and a name already in hand is put back.
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      expect(strip(9).getAttribute('data-drop')).toBe('true')
      fireEvent.contextMenu(part(7, 'name'))
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      fireEvent.pointerUp(window, { ...MOUSE, ...at(120) })

      expect(merging.onRequest).not.toHaveBeenCalled()
    })

    it('scrolls the strips at an end only once the pointer has been clear of it, and reads the strip again as they scroll', async () => {
      const { live, channels } = await mixOf(RAIN, CHOIR)
      const merging = mergingOf()
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels, merging }} />)
      standStrips(7, 9)
      const scroller = screen.getByTestId('mixer-strips')
      const frames = () =>
        act(async () => {
          await new Promise((done) => setTimeout(done, 80))
        })

      // Taken beside the left end of strips that are scrolled, the name stays under the pointer.
      scroller.scrollLeft = 100
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(8) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(14) })
      expect(strip(7).getAttribute('data-carried')).toBe('true')
      await frames()
      expect(scroller.scrollLeft).toBe(100)
      // Carried clear of the end and back to it, the strips scroll that way.
      fireEvent.pointerMove(window, { ...MOUSE, ...at(200) })
      await frames()
      expect(scroller.scrollLeft).toBe(100)
      fireEvent.pointerMove(window, { ...MOUSE, ...at(8) })
      await frames()
      expect(scroller.scrollLeft).toBeLessThan(100)
      fireEvent.pointerUp(window, { ...MOUSE, ...at(200, 500) })

      // A wheel scrolls the strips under a pointer that is still: the strip it is over is the one now under it.
      scroller.scrollLeft = 0
      fireEvent.pointerDown(part(9, 'name'), { ...MOUSE, ...at(100) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(200) })
      expect(strip(7).hasAttribute('data-drop')).toBe(false)
      scroller.scrollLeft = -160
      fireEvent.scroll(scroller)
      expect(strip(7).getAttribute('data-drop')).toBe('true')
      fireEvent.pointerUp(window, { ...MOUSE, ...at(200) })
      expect(merging.onRequest).toHaveBeenCalledExactlyOnceWith(9, 7)
      scroller.scrollLeft = 0
    })

    it('reads where the strips stand again when one leaves the mix under a carried name, and lets go of a name whose own strip has left', async () => {
      const HUM = { sampleId: 11, name: 'Low hum' }
      const { live, channels } = await mixOf(RAIN, CHOIR, HUM)
      const merging = mergingOf()
      const mixWith = (...left: MixChannel[]) => (
        <Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: left, merging }} />
      )
      const { rerender } = render(mixWith(...channels))
      standStrips(7, 9, 11)
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(200) })
      expect(strip(11).getAttribute('data-drop')).toBe('true')

      // The channel between the two goes while the name is in hand (an undo by key, an agent): the third
      // strip stands where the second stood, and the pointer is over the keys now.
      stood?.mockRestore()
      standStrips(7, 11)
      await act(async () => rerender(mixWith(channels[0], channels[2])))
      expect(strip(11).hasAttribute('data-drop')).toBe(false)
      expect(screen.getByTestId('mixer-carried').textContent).toBe('Rain on tin')
      // Over the strip where it stands now, it is the one the name would go into.
      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      expect(strip(11).getAttribute('data-drop')).toBe('true')
      expect(screen.getByTestId('mixer-carried').textContent).toBe('Rain on tininto Low hum')
      fireEvent.pointerUp(window, { ...MOUSE, ...at(120) })
      expect(merging.onRequest).toHaveBeenCalledExactlyOnceWith(7, 11)
      await act(async () => {
        await new Promise((done) => setTimeout(done, 0))
      })

      // The strip of the name in hand goes: there is nothing to carry any more, and nothing is lit for it.
      merging.onRequest.mockClear()
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      expect(strip(11).getAttribute('data-drop')).toBe('true')
      stood?.mockRestore()
      standStrips(11)
      await act(async () => rerender(mixWith(channels[2])))
      expect(screen.getByTestId('mixer-strips').classList.contains('al-mix__strips--carrying')).toBe(false)
      fireEvent.pointerMove(window, { ...MOUSE, ...at(40) })
      expect(strip(11).hasAttribute('data-drop')).toBe(false)
      fireEvent.pointerUp(window, { ...MOUSE, ...at(40) })
      expect(merging.onRequest).not.toHaveBeenCalled()
    })

    it('takes a name under a finger only once it has been held, so a swipe still scrolls the strips', async () => {
      const { live, channels } = await mixOf(RAIN, CHOIR)
      const merging = mergingOf()
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels, merging }} />)
      standStrips(7, 9)
      const held = () =>
        act(async () => {
          await new Promise((done) => setTimeout(done, CARRY_HOLD_MS + 40))
        })

      // A finger that moves first is scrolling: nothing is taken, then or later.
      fireEvent.pointerDown(part(7, 'name'), { ...FINGER, ...at(20) })
      fireEvent.pointerMove(window, { ...FINGER, ...at(60) })
      await held()
      fireEvent.pointerMove(window, { ...FINGER, ...at(120) })
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      fireEvent.pointerUp(window, { ...FINGER, ...at(120) })
      expect(merging.onRequest).not.toHaveBeenCalled()

      // Held a moment, the name comes up under the finger, and from then a move carries it.
      fireEvent.pointerDown(part(7, 'name'), { ...FINGER, ...at(20) })
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      await held()
      expect(strip(7).getAttribute('data-carried')).toBe('true')
      // The page under a carrying finger does not scroll.
      const scroll = new Event('touchmove', { bubbles: true, cancelable: true })
      window.dispatchEvent(scroll)
      expect(scroll.defaultPrevented).toBe(true)
      fireEvent.pointerMove(window, { ...FINGER, ...at(120) })
      expect(strip(9).getAttribute('data-drop')).toBe('true')
      // The name hangs clear above the finger.
      expect(screen.getByTestId('mixer-carried').style.transform).toBe('translate(130px, 14px)')
      fireEvent.pointerUp(window, { ...FINGER, ...at(120) })
      expect(merging.onRequest).toHaveBeenCalledExactlyOnceWith(7, 9)
    })

    it('carries nothing where the page merges nothing, or with one sound alone in the mix', async () => {
      const { live, channels } = await mixOf(RAIN, CHOIR)
      const { unmount } = render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
      standStrips(7, 9)
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      expect(findInfo(part(7, 'name'), document.body)?.entry.text).not.toContain('merges the two channels')
      fireEvent.pointerUp(window, { ...MOUSE, ...at(120) })
      unmount()

      const merging = mergingOf()
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: channels.slice(0, 1), merging }} />)
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      fireEvent.pointerUp(window, { ...MOUSE, ...at(120) })
      expect(merging.onRequest).not.toHaveBeenCalled()
    })

    it('carries nothing on a remote, where the mix is worked on the main station, and puts an open question away', async () => {
      const { live, channels } = await mixOf(RAIN, CHOIR)
      const merging = mergingOf({ from: 7, into: 9 })
      render(
        <SwitchedOffContext value={{ main: 'Mac app' }}>
          <Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels, merging }} />
        </SwitchedOffContext>,
      )
      standStrips(7, 9)
      await waitFor(() => expect(merging.onCancel).toHaveBeenCalled())
      expect(screen.queryByTestId('merge-ask')).toBeNull()
      expect(findInfo(part(7, 'name'), document.body)?.entry.text).not.toContain('merges the two channels')
      fireEvent.pointerDown(part(7, 'name'), { ...MOUSE, ...at(20) })
      fireEvent.pointerMove(window, { ...MOUSE, ...at(120) })
      expect(strip(7).hasAttribute('data-carried')).toBe(false)
      fireEvent.pointerUp(window, { ...MOUSE, ...at(120) })
      expect(merging.onRequest).not.toHaveBeenCalled()
      expect(undescribedControls(document.body)).toEqual([])
    })

    it('names a long chain by its first two effects and counts the rest', () => {
      expect(chainText(['Chorus'])).toBe('Chorus')
      expect(chainText(['Chorus', 'Tape echo'])).toBe('Chorus, Tape echo')
      expect(chainText(['Chorus', 'Tape echo', 'Hall'])).toBe('Chorus, Tape echo +1')
      expect(chainText(['Chorus', 'Tape echo', 'Hall', 'EQ'])).toBe('Chorus, Tape echo +2')
    })

    it('draws the parts of its panels as high as it places a panel by', () => {
      const rule = (selectors: string) => {
        const at = BAR_CSS.indexOf(`\n${selectors} {`)
        expect(at, selectors).toBeGreaterThan(0)
        return BAR_CSS.slice(at, BAR_CSS.indexOf('}', at))
      }
      const shell = '.workstation-shell.sg-grid'
      expect(rule(`${shell} .al-channel-panel__head`)).toContain(`flex: 0 0 ${HEAD_PX}px;`)
      expect(rule(`${shell} .al-channel-panel__note`)).toContain(`flex: 0 0 ${NOTE_PX}px;`)
      const rows = rule(`${shell} .al-channel-panel > .al-channel-panel__row,\n${shell} .al-channel-panel > .al-pick__action`)
      expect(rows).toContain(`flex: 0 0 ${ROW_PX}px;`)
    })

    it('asks which chain to keep when both have effects, with the channel that stays as the row in hand', async () => {
      const { live, ctx, channels } = await mixOf(RAIN, CHOIR)
      registerFake(live, ctx, 'tape-echo', 'Tape echo', 'delay')
      registerFake(live, ctx, 'ambient-chorus', 'Chorus', 'modulation')
      await act(async () => {
        channels[0].strip.addInsert(await live.engine.devices.create('tape-echo', live.context))
        channels[1].strip.addInsert(await live.engine.devices.create('ambient-chorus', live.context))
        channels[1].strip.addInsert(await live.engine.devices.create('tape-echo', live.context))
      })
      const merging = mergingOf({ from: 7, into: 9 })
      const { rerender } = render(
        <Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels, merging }} />,
      )
      const panel = await screen.findByTestId('merge-ask')
      expect(panel.getAttribute('role')).toBe('dialog')
      expect(panel.getAttribute('aria-label')).toBe('Merge Rain on tin into Choir pad')
      expect(screen.getByTestId('merge-ask-head').textContent).toBe('Merge Rain on tin into Choir padesc')
      expect(panel.textContent).toContain('Both have effects. Keep which chain?')
      // The channel that stays comes first and has the keys; each row names the effects of its chain, in signal order.
      const rows = [...panel.querySelectorAll('button[data-row]')]
      expect(rows.map((row) => row.getAttribute('data-testid'))).toEqual(['merge-keep-into', 'merge-keep-from'])
      expect(rows.map((row) => row.textContent)).toEqual(['Choir padChorus, Tape echo', 'Rain on tinTape echo'])
      expect(screen.getByTestId('merge-keep-into-chain').textContent).toBe('Chorus, Tape echo')
      expect(screen.getByTestId('merge-keep-from-chain').textContent).toBe('Tape echo')
      expect(rows.map((row) => row.getAttribute('title'))).toEqual([
        'Keep the effects of Choir pad: Chorus, Tape echo',
        'Keep the effects of Rain on tin: Tape echo',
      ])
      expect(document.activeElement).toBe(rows[0])
      expect(undescribedControls(document.body)).toEqual([])
      expect(findInfo(rows[1], document.body)?.entry.text).toContain('moved onto Choir pad')

      // Up and Down go between the two and stop at the ends, Tab goes round; a key in the panel is not the page's.
      const page = vi.fn()
      window.addEventListener('keydown', page)
      fireEvent.keyDown(rows[0], { key: 'ArrowDown' })
      expect(document.activeElement).toBe(rows[1])
      fireEvent.keyDown(rows[1], { key: 'ArrowDown' })
      expect(document.activeElement).toBe(rows[1])
      fireEvent.keyDown(rows[1], { key: 'ArrowUp' })
      expect(document.activeElement).toBe(rows[0])
      fireEvent.keyDown(rows[0], { key: 'Tab', shiftKey: true })
      expect(document.activeElement).toBe(rows[1])
      fireEvent.keyDown(rows[1], { key: 'Tab' })
      expect(document.activeElement).toBe(rows[0])
      fireEvent.keyDown(rows[0], { key: ' ' })
      window.removeEventListener('keydown', page)
      expect(page).not.toHaveBeenCalled()

      fireEvent.click(rows[1])
      expect(merging.onKeep).toHaveBeenCalledExactlyOnceWith(7, 9, 'from')
      fireEvent.click(rows[0])
      expect(merging.onKeep).toHaveBeenLastCalledWith(7, 9, 'into')

      // Escape and a press outside leave the channels as they are.
      fireEvent.keyDown(rows[0], { key: 'Escape' })
      expect(merging.onCancel).toHaveBeenCalledTimes(1)
      fireEvent.pointerDown(strip('keys'), MOUSE)
      expect(merging.onCancel).toHaveBeenCalledTimes(2)
      fireEvent.pointerDown(rows[0], MOUSE)
      expect(merging.onCancel).toHaveBeenCalledTimes(2)

      // Answered, the panel goes and the keys are the strip's name again.
      rerender(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels, merging: mergingOf() }} />)
      expect(screen.queryByTestId('merge-ask')).toBeNull()
      expect(document.activeElement).toBe(part(9, 'name'))
    })

    it('drops a question about a channel that has left the mix', async () => {
      const { live, channels } = await mixOf(RAIN, CHOIR)
      const merging = mergingOf({ from: 7, into: 9 })
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: channels.slice(1), merging }} />)
      await waitFor(() => expect(merging.onCancel).toHaveBeenCalled())
      expect(screen.queryByTestId('merge-ask')).toBeNull()
    })

    it('draws a merged channel on the bus its sounds share: the fader, mute, solo and effects are the bus’s', async () => {
      const KEYS_PAD = { sampleId: 11, name: 'Felt keys' }
      const { live, ctx, channels } = await mixOf(RAIN, CHOIR, KEYS_PAD)
      registerFake(live, ctx, 'tape-echo', 'Tape echo', 'delay')
      // The choir goes into the rain, as the page merges them.
      await act(async () => {
        live.document.apply({ type: 'batch', ops: mergeOps(live.document.score, 9, 7, 'into'), label: 'Merge' })
        await live.whenRendered()
      })
      const channel = live.channelStrip(7)!
      expect([channel.owner, channel.pinned, channel.shared]).toEqual(['channel-7', 0, true])
      expect(live.channelStrip(9)!.strip).toBe(channel.strip)
      expect(live.channelStrip(11)).toMatchObject({ owner: 'brush-11', pinned: BRUSH_PINNED_INSERTS, shared: false })
      const bus = channel.strip
      const rain = live.brushTrack(7)!.track.strip
      const choir = live.brushTrack(9)!.track.strip
      const one: MixChannel[] = [
        { ...channels[0], strip: bus, pinned: 0, strokes: 3, merged: [{ ...CHOIR, colour: 3, strokes: 1 }] },
        channels[2],
      ]
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: one, merging: mergingOf() }} />)
      expect(stripIds()).toEqual([
        'mixer-strip-7',
        'mixer-strip-11',
        'mixer-strip-keys',
        'mixer-strip-mic',
        'mixer-strip-master',
      ])
      expect(text(7, 'note')).toBe('2 sounds')

      // The fader is the bus's: both sounds follow it, and their own tracks stay where they were.
      fireEvent.keyDown(fader(7), { key: 'ArrowDown' })
      await waitFor(() => expect(bus.level).toBeCloseTo(10 ** (-0.1 / 20), 4))
      expect(findStripHost(live.document.score, 'channel-7')?.strip.level).toBeCloseTo(10 ** (-0.1 / 20), 4)
      expect([rain.level, choir.level]).toEqual([1, 1])

      fireEvent.click(part(7, 'mute'))
      await waitFor(() => expect(bus.mute).toBe(true))
      expect(strip(7).getAttribute('data-quiet')).toBe('true')
      expect([rain.mute, choir.mute]).toEqual([false, false])
      fireEvent.click(part(7, 'mute'))
      await waitFor(() => expect(bus.mute).toBe(false))

      // A solo on the channel keeps its sounds open and silences the strips that are not in it.
      fireEvent.click(part(7, 'solo'))
      await waitFor(() => expect(bus.solo).toBe(true))
      await waitFor(() => expect(strip(11).getAttribute('data-quiet')).toBe('true'))
      expect(live.brushTrack(11)!.track.strip.implicitlyMuted).toBe(true)
      expect([rain.implicitlyMuted, choir.implicitlyMuted, bus.implicitlyMuted]).toEqual([false, false, false])
      expect(strip(7).getAttribute('data-quiet')).toBeNull()
      expect(screen.getByTestId('mix-soloed').textContent).toBe('1 soloed')

      // An effect given to either sound goes on the bus, where nothing is pinned in front of it.
      const row = (id: string | number) => screen.getByTestId(`mix-open-chain-${id}`)
      expect(row(7).getAttribute('aria-label')).toBe('Open the chain of Rain on tin: no effects')
      await act(async () => {
        await live.addEffect('sound', { deviceId: 'tape-echo', params: {} }, 9)
      })
      await waitFor(() => expect(part(7, 'effects').textContent).toBe('1'))
      expect(bus.inserts.map((device) => device.id)).toEqual(['tape-echo'])
      expect(live.effectIds('sound', 7)).toEqual(['tape-echo'])
      expect(rain.inserts.map((device) => device.id)).toEqual(['utility'])

      // Map mode finds a knob of that effect on the bus, by the id the arrangement has for it.
      const chain = document.createElement('div')
      chain.setAttribute('data-lm-strip', 'channel-7')
      chain.innerHTML =
        '<div data-lm-insert="0"><div data-lm-device aria-label="Tape echo"><div data-lm-param="time"><span role="slider" aria-label="Time"></span></div></div></div>'
      const [echo] = findStripHost(live.document.score, 'channel-7')!.strip.inserts
      expect(mapTargetFor(chain.querySelector('[data-lm-param]')!, live)).toEqual({
        target: { kind: 'device', device: echo.id, param: 'time' },
        label: 'Tape echo Time',
      })
    })

    it('counts and clears the solo of a merged channel whose strokes are gone, which has no strip to show it', async () => {
      const { live, channels } = await mixOf(RAIN, CHOIR)
      // The choir went into the rain, the channel was soloed, and then the last stroke of both was removed.
      await act(async () => {
        live.document.apply({ type: 'batch', ops: mergeOps(live.document.score, 9, 7, 'into'), label: 'Merge' })
        live.arbiter.apply({ type: 'strip.solo', owner: 'channel-7', solo: true })
        await live.whenRendered()
      })
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: [], merging: mergingOf() }} />)
      expect(channels.length).toBe(2)
      expect(screen.queryByTestId('mixer-strip-7')).toBeNull()
      expect(strip('keys').getAttribute('data-quiet')).toBe('true')
      expect(screen.getByTestId('mix-soloed').textContent).toBe('1 soloed')
      fireEvent.click(screen.getByTestId('mix-clear-solo'))
      await waitFor(() => expect(live.channelBus(7)!.strip.solo).toBe(false))
      expect(findStripHost(live.document.score, 'channel-7')?.strip.solo).toBe(false)
      await waitFor(() => expect(strip('keys').getAttribute('data-quiet')).toBeNull())
      expect(screen.queryByTestId('mix-soloed')).toBeNull()
    })

    it('holds the chain out of reach until the engine has built the strip a merge gave the channel', async () => {
      const { live } = await mixOf(RAIN, CHOIR)
      const sound = { ...RAIN, colour: 2 }
      const { rerender } = render(<Strip live={live} sound={sound} />)
      openChain('sound')
      const zone = () => screen.getByTestId('sound-chain-zone')
      await waitFor(() => expect(zone().hasAttribute('inert')).toBe(false))
      // The arrangement has the merge at once; the chain drawn is the rain's own track's until the engine has the bus.
      act(() => {
        live.document.apply({ type: 'batch', ops: mergeOps(live.document.score, 9, 7, 'into'), label: 'Merge' })
      })
      rerender(<Strip live={live} sound={{ ...sound }} />)
      expect(live.channelBus(7)).toBeNull()
      expect(zone().hasAttribute('inert')).toBe(true)
      await act(async () => {
        await live.whenRendered()
      })
      await waitFor(() => expect(zone().hasAttribute('inert')).toBe(false))
      expect(live.channelBus(7)).not.toBeNull()
    })

    it('holds a strip out of reach while the engine has not built the channel a merge gave it', async () => {
      const { live, channels } = await mixOf(RAIN, CHOIR)
      const { rerender } = render(
        <Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels, merging: mergingOf() }} />,
      )
      expect(strip(7).hasAttribute('inert')).toBe(false)
      // The arrangement has the merge, the engine not yet: the strip drawn is still the rain's own track's.
      const behind: MixChannel[] = [{ ...channels[0], behind: true }]
      rerender(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: behind, merging: mergingOf() }} />)
      expect(strip(7).hasAttribute('inert')).toBe(true)
      expect(strip('keys').hasAttribute('inert')).toBe(false)
    })

    it('counts the sounds of a merged channel, lists them from that line, and splits one off or all', async () => {
      const KEYS_PAD = { sampleId: 11, name: 'Felt keys' }
      const { live, channels } = await mixOf(RAIN, CHOIR, KEYS_PAD)
      // The choir and the felt keys were merged into the rain: one strip is left.
      const merged = [
        { ...CHOIR, colour: 3, strokes: 1 },
        { ...KEYS_PAD, colour: 4, strokes: 3 },
      ]
      const one: MixChannel[] = [{ ...channels[0], strokes: 6, merged }]
      const merging = mergingOf()
      const { rerender } = render(
        <Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: one, merging }} />,
      )
      expect(stripIds()).toEqual(['mixer-strip-7', 'mixer-strip-keys', 'mixer-strip-mic', 'mixer-strip-master'])
      expect(text(7, 'note')).toBe('3 sounds')
      const note = part(7, 'note')
      expect(note.tagName).toBe('BUTTON')
      expect(note.getAttribute('aria-haspopup')).toBe('dialog')
      expect(findInfo(note, document.body)?.entry.title).toBe('Merged sounds')
      expect(findInfo(note, document.body)?.entry.text).toContain('Rain on tin, Choir pad and Felt keys, 6 strokes in all')
      // Alone in the mix its name has nothing to be carried onto.
      expect(findInfo(part(7, 'name'), document.body)?.entry.text).not.toContain('merges the two channels')
      expect(screen.queryByTestId('merged-sounds')).toBeNull()

      fireEvent.click(note)
      const panel = await screen.findByTestId('merged-sounds')
      expect(panel.getAttribute('aria-label')).toBe('Sounds merged into Rain on tin')
      expect(screen.getByTestId('merged-sounds-head').textContent).toBe('Rain on tin also plays 2 soundsesc')
      const rows = [...panel.querySelectorAll('button[data-row]')]
      expect(rows.map((row) => row.getAttribute('data-testid'))).toEqual(['split-9', 'split-11', 'split-all'])
      expect(rows.map((row) => row.textContent)).toEqual(['Choir pad1 strokeSplit', 'Felt keys3 strokesSplit', 'Split all'])
      expect(document.activeElement).toBe(rows[0])
      expect(undescribedControls(document.body)).toEqual([])

      // Return held on the line that opened the list comes again on the first row: it splits nothing.
      expect(fireEvent.keyDown(rows[0], { key: 'Enter', repeat: true })).toBe(false)
      expect(fireEvent.keyDown(rows[0], { key: 'Enter' })).toBe(true)

      // A row splits its sound off, and the list closes on it. The keys go to the strip's name: the line
      // that opened the list is no list's once the last sound is split off.
      fireEvent.click(rows[1])
      expect(merging.onSplit).toHaveBeenCalledExactlyOnceWith(11)
      expect(screen.queryByTestId('merged-sounds')).toBeNull()
      expect(document.activeElement).toBe(part(7, 'name'))

      // Split all names the channel itself: every sound merged into it.
      fireEvent.click(part(7, 'note'))
      fireEvent.click(await screen.findByTestId('split-all'))
      expect(merging.onSplit).toHaveBeenLastCalledWith(7)
      expect(screen.queryByTestId('merged-sounds')).toBeNull()

      // Escape closes the list and changes nothing.
      fireEvent.click(part(7, 'note'))
      fireEvent.keyDown(await screen.findByTestId('split-9'), { key: 'Escape' })
      expect(screen.queryByTestId('merged-sounds')).toBeNull()
      expect(merging.onSplit).toHaveBeenCalledTimes(2)
      expect(document.activeElement).toBe(part(7, 'note'))

      // With one sound merged there is no Split all, and the line is a count of two.
      rerender(
        <Strip
          live={live}
          view="mix"
          rows={DEFAULT_MIX_ROWS}
          mix={{ channels: [{ ...one[0], merged: merged.slice(0, 1) }, channels[2]], merging }}
        />,
      )
      expect(text(7, 'note')).toBe('2 sounds')
      expect(text(11, 'note')).toBe('1 stroke')
      expect(part(11, 'note').tagName).toBe('P')
      fireEvent.click(part(7, 'note'))
      await screen.findByTestId('split-9')
      expect(screen.queryByTestId('split-all')).toBeNull()

      // A list whose channel is split from elsewhere (an undo, the agent) goes with it.
      rerender(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels, merging }} />)
      expect(screen.queryByTestId('merged-sounds')).toBeNull()
      expect(text(7, 'note')).toBe('2 strokes')
    })
  })

  describe('the strips’ own tools', () => {
    /** The mix, with the three tools swapped for devices that need no module. */
    async function mixWithTools(...sounds: { sampleId: number; name: string }[]) {
      const made = await mixOf(...sounds)
      const standIns = Object.fromEntries(
        STRIP_TOOLS.map((tool) => [tool.id, standIn(made.live, made.ctx, tool.deviceId)]),
      )
      return { ...made, standIns }
    }
    const cells = (id: string | number) =>
      [...part(id, 'tools').querySelectorAll('button')].map((cell) => cell.textContent)
    const state = (id: string | number, tool: string) => part(id, tool).getAttribute('data-state')

    it('are EQ and Comp on every strip, and Limit on the Master as well', async () => {
      const { live, channels } = await mixWithTools(RAIN)
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
      expect(['7', 'keys', 'mic'].map(cells)).toEqual([
        ['EQ', 'Comp'],
        ['EQ', 'Comp'],
        ['EQ', 'Comp'],
      ])
      expect(cells('master')).toEqual(['EQ', 'Comp'])
      expect(part('master', 'limit').textContent).toBe('Limit')
      // It stands before what it takes off, on one line.
      expect(part('master', 'limit').closest('.al-strip__limit')?.contains(screen.getByTestId('mixer-master-limit'))).toBe(true)
      // Nothing is on a channel until it is asked for, but the Master's limiter: a piece starts with that on.
      for (const id of ['7', 'keys', 'mic', 'master']) {
        expect([state(id, 'eq'), state(id, 'comp')]).toEqual(['none', 'none'])
        expect(part(id, 'eq').getAttribute('aria-pressed')).toBe('false')
      }
      expect(state('master', 'limit')).toBe('on')
      expect(part('master', 'limit').getAttribute('aria-pressed')).toBe('true')
      expect(part('master', 'limit').title).toBe(
        'Ambient Limiter: on. Click to switch it off; its knobs are in the chain.',
      )
      // They stand before the way into the chain, on one line under the fader.
      expect(part(7, 'tools').nextElementSibling).toBe(screen.getByTestId('mix-open-chain-7'))
      // A sound's EQ says what it will be set for: this one is a texture.
      expect(part(7, 'eq').title).toBe(
        'Ambient EQ: Broad tone, and Clear turns down whatever rings on above the rest as layers stack. Click to add it, set for Texture.',
      )
      expect(part('master', 'limit').getAttribute('aria-label')).toBe('Ambient Limiter on Master')
    })

    it('show before audio has started, switched off', () => {
      render(<Strip view="mix" rows={DEFAULT_MIX_ROWS} />)
      expect(cells('keys')).toEqual(['EQ', 'Comp'])
      expect(cells('master')).toEqual(['EQ', 'Comp'])
      expect((part('master', 'limit') as HTMLButtonElement).disabled).toBe(true)
    })

    it('add the tool to a sound on the first click, as one step of the arrangement', async () => {
      const { live, channels, standIns } = await mixWithTools(RAIN)
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
      expect(screen.getByTestId('mix-open-chain-7').textContent).toBe('Effects')

      fireEvent.click(part(7, 'eq'))
      await waitFor(() => expect(state(7, 'eq')).toBe('on'))
      expect(part(7, 'eq').getAttribute('aria-pressed')).toBe('true')
      expect(part(7, 'eq').classList.contains('al-cell--on')).toBe(true)
      expect(live.effectIds('sound', 7)).toEqual(['ambient-eq'])
      // It is one of the sound's effects: the chain row counts it.
      expect(screen.getByTestId('mixer-strip-7-effects').textContent).toBe('1')
      // A tool has a plate of its own, so the row shows its colour.
      expect(screen.getByTestId('mixer-strip-7-plates').children).toHaveLength(1)
      // Set for a texture: its rumble comes off.
      expect(standIns.eq.at(-1)!.device.getParam('lowCut')).toBeGreaterThan(100)
      expect(part(7, 'eq').title).toBe(
        'Ambient EQ: on. Click to switch it off; its knobs are in the chain.',
      )

      fireEvent.click(part(7, 'comp'))
      await waitFor(() => expect(state(7, 'comp')).toBe('on'))
      expect(live.effectIds('sound', 7)).toEqual(['ambient-eq', 'ambient-comp'])
      expect(state('keys', 'eq')).toBe('none')

      live.document.undo()
      await waitFor(() => expect(state(7, 'comp')).toBe('none'))
      expect(state(7, 'eq')).toBe('on')
    })

    // A press that failed was told only in the console: the cell went back to how it was and said nothing.
    it('say on the cell that a press failed, until a press of it goes through', async () => {
      const { live, ctx, channels } = await mixWithTools(RAIN)
      const comp = STRIP_TOOLS.find((tool) => tool.id === 'comp')!
      live.engine.devices.register(
        { ...live.engine.devices.describe(comp.deviceId), create: () => Promise.reject(new Error('the module did not load')) },
        { replace: true },
      )
      const logged = vi.spyOn(console, 'error').mockImplementation(() => {})
      try {
        const { container } = render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
        expect(part('master', 'comp').getAttribute('data-fault')).toBeNull()
        fireEvent.click(part('master', 'comp'))
        const sentence = `${comp.name} could not be loaded here, so it makes no sound. Undo takes it out of the piece.`
        await waitFor(() => expect(part('master', 'comp').getAttribute('data-fault')).toBe(sentence))
        // The cell is as it was, and says why in its title and in the info view.
        expect(state('master', 'comp')).toBe('none')
        expect((part('master', 'comp') as HTMLButtonElement).disabled).toBe(false)
        expect(part('master', 'comp').title).toBe(sentence)
        expect(part('master', 'comp').classList.contains('text-al-danger')).toBe(true)
        expect(findInfo(part('master', 'comp'), container)?.entry.text).toContain(
          `The last press on this cell did not go through: ${sentence}`,
        )
        // The console still has it, and no other cell is marked.
        expect(logged.mock.calls.some(([line]) => String(line).includes(`${comp.name} could not be switched`))).toBe(true)
        expect(part('master', 'eq').getAttribute('data-fault')).toBeNull()
        expect(part('keys', 'comp').getAttribute('data-fault')).toBeNull()
        expect(undescribedControls(container)).toEqual([])

        // Undo takes the tool out of the piece, as the sentence says; with a device that can be made the
        // next press goes through, and the cell says what it is again.
        live.document.undo()
        await live.whenRendered()
        standIn(live, ctx, comp.deviceId)
        fireEvent.click(part('master', 'comp'))
        await waitFor(() => expect(state('master', 'comp')).toBe('on'))
        await waitFor(() => expect(part('master', 'comp').getAttribute('data-fault')).toBeNull())
        expect(part('master', 'comp').title).toBe(`${comp.name}: on. Click to switch it off; its knobs are in the chain.`)
        expect(part('master', 'comp').classList.contains('text-al-danger')).toBe(false)
      } finally {
        logged.mockRestore()
      }
    })

    it('switch a tool that is there off and on again without losing it', async () => {
      const { live, channels, standIns } = await mixWithTools(RAIN)
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
      fireEvent.click(part(7, 'comp'))
      await waitFor(() => expect(state(7, 'comp')).toBe('on'))
      const device = standIns.comp.at(-1)!.device

      fireEvent.click(part(7, 'comp'))
      await waitFor(() => expect(state(7, 'comp')).toBe('off'))
      expect(device.bypass).toBe(true)
      expect(part(7, 'comp').getAttribute('aria-pressed')).toBe('false')
      expect(part(7, 'comp').classList.contains('al-tool--kept')).toBe(true)
      expect(part(7, 'comp').title).toBe('Ambient Compressor: off, its settings kept. Click to switch it on.')
      expect(live.effectIds('sound', 7)).toEqual(['ambient-comp'])

      fireEvent.click(part(7, 'comp'))
      await waitFor(() => expect(state(7, 'comp')).toBe('on'))
      expect(device.bypass).toBe(false)
      expect(standIns.comp).toHaveLength(1)
    })

    it('work on the keys, the mic and the Master, where the limiter is on from the start and stays last', async () => {
      const { live, channels } = await mixWithTools()
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
      expect(state('master', 'limit')).toBe('on')
      fireEvent.click(part('keys', 'comp'))
      fireEvent.click(part('mic', 'eq'))
      await waitFor(() => expect([state('keys', 'comp'), state('mic', 'eq')]).toEqual(['on', 'on']))
      fireEvent.click(part('master', 'eq'))
      await waitFor(() => expect(state('master', 'eq')).toBe('on'))
      expect(live.effectIds('instrument')).toEqual(['ambient-comp'])
      expect(live.effectIds('input')).toEqual(['ambient-eq'])
      expect(live.effectIds('master')).toEqual(['plate-reverb', 'ambient-eq', 'ambient-limiter'])

      // A click switches the limiter off and keeps it; one more, or an undo, has it on again.
      const limiter = live.masterEffects.inserts[2]
      fireEvent.click(part('master', 'limit'))
      await waitFor(() => expect(state('master', 'limit')).toBe('off'))
      expect(limiter.bypass).toBe(true)
      expect(live.effectIds('master')).toEqual(['plate-reverb', 'ambient-eq', 'ambient-limiter'])
      live.document.undo()
      await waitFor(() => expect(state('master', 'limit')).toBe('on'))
      expect(limiter.bypass).toBe(false)

      fireEvent.click(part('keys', 'comp'))
      await waitFor(() => expect(state('keys', 'comp')).toBe('off'))
      expect(live.effectIds('instrument')).toEqual(['ambient-comp'])
    })

    it('draw what a tool is taking off as a bar along its foot, and say it', async () => {
      const { live, channels, standIns } = await mixWithTools()
      // The limiter the piece started with is taken off, so the cell makes the one below, which reports.
      live.document.apply({ type: 'device.remove', id: 'ambient-limiter-1' }, { history: false })
      await live.whenRendered()
      // This limiter reports, as the real one does.
      let reduction = 0
      let watching = 0
      const report = {
        meters: { reduction: { id: 0, name: 'Gain reduction', unit: 'dB' } },
        meter: () => reduction,
        watchMeters: () => {
          watching += 1
          return () => {
            watching -= 1
          }
        },
      }
      const descriptor = live.engine.devices.describe('ambient-limiter')
      live.engine.devices.register(
        {
          ...descriptor,
          create: async (context, options) => Object.assign(await descriptor.create(context, options), report),
        },
        { replace: true },
      )
      const frames = new ManualFrames()
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} frames={frames} />)
      fireEvent.click(part('master', 'limit'))
      await waitFor(() => expect(state('master', 'limit')).toBe('on'))
      expect(standIns.limit).toHaveLength(1)
      // The cell, the meter in the well and the number at the foot each read it.
      expect(watching).toBe(3)
      const meter = screen.getByTestId('mixer-strip-master-reduction')
      const number = screen.getByTestId('mixer-master-limit')
      // At rest there is nothing to draw.
      expect(part('master', 'limit').querySelector('.al-tool__bar')).toBeNull()
      expect(part('master', 'limit').getAttribute('data-reduction')).toBeNull()
      expect(meter.dataset.state).toBe('on')
      expect(meter.querySelector('i')).toBeNull()
      expect(number.textContent).toBe('GR 0.0 dB')

      reduction = -3
      act(() => frames.flush(1000))
      const bar = part('master', 'limit').querySelector<HTMLElement>('.al-tool__bar')!
      expect(bar.style.inlineSize).toBe(`${(3 / TOOL_BAR_DB) * 100}%`)
      expect(part('master', 'limit').getAttribute('data-reduction')).toBe('-3.0')
      expect(part('master', 'limit').title).toBe(
        'Ambient Limiter: on. Turning down 3.0 dB. Click to switch it off; its knobs are in the chain.',
      )
      // The Master says it twice more, as a console does: a meter that fills from the top, and the dB as a number.
      expect(part('master', 'limit').classList.contains('al-tool--working')).toBe(true)
      expect(meter.querySelector<HTMLElement>('i')!.style.blockSize).toBe(`${(3 / TOOL_BAR_DB) * 100}%`)
      expect(meter.getAttribute('aria-valuenow')).toBe('3')
      expect(meter.getAttribute('aria-valuetext')).toBe('3.0 dB taken off')
      expect(number.textContent).toBe('GR −3.0 dB')
      expect(number.hasAttribute('data-working')).toBe(true)
      // The bar is full at its top reading and stays there past it.
      reduction = -20
      act(() => frames.flush(2000))
      expect(part('master', 'limit').querySelector<HTMLElement>('.al-tool__bar')!.style.inlineSize).toBe('100%')

      // Switched off, nobody listens to it and nothing is drawn.
      fireEvent.click(part('master', 'limit'))
      await waitFor(() => expect(state('master', 'limit')).toBe('off'))
      expect(watching).toBe(0)
      expect(part('master', 'limit').querySelector('.al-tool__bar')).toBeNull()
      expect(meter.dataset.state).toBe('off')
      expect(meter.querySelector('i')).toBeNull()
      expect(number.textContent).toBe('GR off')
    })

    it('let go of the number a tool took off two seconds after it has come to rest', async () => {
      const { live, channels } = await mixWithTools()
      // As above: the cell makes a limiter that reports what it takes off.
      live.document.apply({ type: 'device.remove', id: 'ambient-limiter-1' }, { history: false })
      await live.whenRendered()
      let reduction = 0
      const report = {
        meters: { reduction: { id: 0, name: 'Gain reduction', unit: 'dB' } },
        meter: () => reduction,
        watchMeters: () => () => {},
      }
      const descriptor = live.engine.devices.describe('ambient-limiter')
      live.engine.devices.register(
        {
          ...descriptor,
          create: async (context, options) => Object.assign(await descriptor.create(context, options), report),
        },
        { replace: true },
      )
      const frames = new ManualFrames()
      render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} frames={frames} />)
      fireEvent.click(part('master', 'limit'))
      await waitFor(() => expect(state('master', 'limit')).toBe('on'))
      const number = screen.getByTestId('mixer-master-limit')
      // The number's clock, and the frames the tool is read on, are the test's from here.
      vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout', 'performance'] })
      try {
        reduction = -3
        act(() => frames.flush(1000))
        expect(number.textContent).toBe('GR −3.0 dB')
        // The swell is over: the number holds the most that was taken off.
        reduction = 0
        act(() => {
          vi.advanceTimersByTime(500)
          frames.flush(1500)
        })
        expect(number.textContent).toBe('GR −3.0 dB')
        // A tool at rest reads the same on every frame from here on: the number lets go by its own clock.
        act(() => {
          vi.advanceTimersByTime(2000)
          frames.flush(3500)
        })
        expect(number.textContent).toBe('GR 0.0 dB')
        expect(number.hasAttribute('data-working')).toBe(false)
      } finally {
        vi.useRealTimers()
      }
    })
  })

  it('picks a sound by its strip’s name and marks the strip of the one picked', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    const picked: number[] = []
    const { rerender } = render(
      <Strip live={live} view="mix" mix={{ channels, onSelect: (id) => picked.push(id) }} />,
    )
    expect(strip(7).getAttribute('data-selected')).toBeNull()
    fireEvent.click(part(9, 'name'))
    expect(picked).toEqual([9])
    rerender(
      <Strip
        live={live}
        view="mix"
        mix={{ channels, activeSampleId: 9, onSelect: (id) => picked.push(id) }}
      />,
    )
    expect(strip(9).getAttribute('data-selected')).toBe('true')
    expect(part(9, 'name').getAttribute('aria-pressed')).toBe('true')
    expect(strip(7).getAttribute('data-selected')).toBeNull()
    // The fixed strips are not sounds: their names are not buttons.
    expect(part('keys', 'name').tagName).toBe('SPAN')
  })

  it('mutes and solos a sound on its track, and dims what is not heard', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
    const rain = live.brushTrack(7)!.track.strip
    const choir = live.brushTrack(9)!.track.strip

    fireEvent.click(part(7, 'mute'))
    await waitFor(() => expect(rain.mute).toBe(true))
    expect(part(7, 'mute').getAttribute('aria-pressed')).toBe('true')
    expect(strip(7).getAttribute('data-quiet')).toBe('true')
    expect(strip(9).getAttribute('data-quiet')).toBeNull()
    // It went through the arrangement: saved with it, and one step back.
    expect(live.document.canUndo).toBe(true)
    fireEvent.click(part(7, 'mute'))
    await waitFor(() => expect(rain.mute).toBe(false))
    expect(strip(7).getAttribute('data-quiet')).toBeNull()

    // Nothing is soloed: the row of tabs says nothing of it, and has nothing to clear.
    expect(screen.queryByTestId('mix-soloed')).toBeNull()
    expect(screen.queryByTestId('mix-clear-solo')).toBeNull()
    fireEvent.click(part(9, 'solo'))
    await waitFor(() => expect(choir.solo).toBe(true))
    expect(part(9, 'solo').getAttribute('aria-pressed')).toBe('true')
    // Solo is in place: the other sound and the keys fall silent, and show it.
    await waitFor(() => expect(strip(7).getAttribute('data-quiet')).toBe('true'))
    expect(rain.implicitlyMuted).toBe(true)
    expect(strip('keys').getAttribute('data-quiet')).toBe('true')
    expect(strip(9).getAttribute('data-quiet')).toBeNull()
    expect(screen.getByTestId('mix-soloed').textContent).toBe('1 soloed')
  })

  it('clears every solo from the row of tabs, a sound’s and the keys’ alike', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
    fireEvent.click(part(7, 'solo'))
    fireEvent.click(part(9, 'solo'))
    fireEvent.click(part('keys', 'solo'))
    await waitFor(() => expect(screen.getByTestId('mix-soloed').textContent).toBe('3 soloed'))
    expect(live.synth.strip.solo).toBe(true)
    expect(part('keys', 'solo').getAttribute('aria-pressed')).toBe('true')

    fireEvent.click(screen.getByTestId('mix-clear-solo'))
    await waitFor(() => expect(screen.queryByTestId('mix-soloed')).toBeNull())
    expect(live.brushTrack(7)!.track.strip.solo).toBe(false)
    expect(live.brushTrack(9)!.track.strip.solo).toBe(false)
    expect(live.synth.strip.solo).toBe(false)
    expect(['7', '9', 'keys'].map((id) => part(id, 'solo').getAttribute('aria-pressed'))).toEqual([
      'false',
      'false',
      'false',
    ])
    // The sounds' solos and the keys' came off as one step of the arrangement's history.
    live.document.undo()
    await waitFor(() => expect(screen.getByTestId('mix-soloed').textContent).toBe('3 soloed'))
    expect(live.synth.strip.solo).toBe(true)
  })

  it('counts and clears the solo of a sound whose strokes are gone, which silences the rest with no strip to show it', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    // The rain was soloed and then its last stroke removed: its track stays, its strip leaves the mix.
    live.arbiter.apply({ type: 'strip.solo', owner: 'brush-7', solo: true })
    await live.whenRendered()
    render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: channels.slice(1) }} />)
    expect(screen.queryByTestId('mixer-strip-7')).toBeNull()
    // The choir and the keys are silenced by it.
    expect(strip(9).getAttribute('data-quiet')).toBe('true')
    expect(strip('keys').getAttribute('data-quiet')).toBe('true')

    expect(screen.getByTestId('mix-soloed').textContent).toBe('1 soloed')
    fireEvent.click(screen.getByTestId('mix-clear-solo'))
    await waitFor(() => expect(live.brushTrack(7)!.track.strip.solo).toBe(false))
    await waitFor(() => expect(strip(9).getAttribute('data-quiet')).toBeNull())
    expect(screen.queryByTestId('mix-soloed')).toBeNull()
  })

  it('moves a sound’s fader and pan on its track; a double-click is 0 dB', async () => {
    const { live, channels } = await mixOf(RAIN)
    render(<Strip live={live} view="mix" mix={{ channels }} />)
    const track = live.brushTrack(7)!.track.strip
    expect(track.level).toBe(1)

    fireEvent.keyDown(fader(7), { key: 'ArrowDown' })
    await waitFor(() => expect(track.level).toBeLessThan(1))
    expect(track.level).toBeCloseTo(10 ** (-0.1 / 20), 4)
    await waitFor(() => expect(db(7)).toBe('−0.1 dB'))
    fireEvent.keyDown(fader(7), { key: 'End' })
    await waitFor(() => expect(track.level).toBeCloseTo(10 ** (6 / 20), 4))
    await waitFor(() => expect(db(7)).toBe('+6.0 dB'))
    fireEvent.keyDown(fader(7), { key: 'Home' })
    await waitFor(() => expect(track.level).toBe(0))
    await waitFor(() => expect(db(7)).toBe('−∞ dB'))
    await doubleClicks(part(7, 'fader'))
    await waitFor(() => expect(track.level).toBe(1))
    await waitFor(() => expect(db(7)).toBe('0.0 dB'))
    // A hand on it: down the page is down in dB, and up is up.
    pulls(part(7, 'fader'), { y: 40 })
    fireEvent.pointerUp(window, { pointerId: 1 })
    await waitFor(() => expect(track.level).toBeLessThan(1))
    // A sound's fader runs the whole scale. The Keys' stops short of it, and its info says where.
    expect(findInfo(part(7, 'fader'), document.body)?.entry.text).toContain('What is over the 0 is the 6 dB it can add.')
    expect(findInfo(part('keys', 'fader'), document.body)?.entry.text).toContain('It stops at +3.5 dB, the most this channel takes.')

    fireEvent.keyDown(fader(7, 'pan'), { key: 'ArrowLeft' })
    await waitFor(() => expect(track.pan).toBeCloseTo(-0.01, 5))
    // Which side it leans to is a letter, and how far a number out of fifty.
    await waitFor(() => expect(fader(7, 'pan').getAttribute('aria-valuetext')).toBe('L1'))
    await handSets(part(7, 'pan'), 0.36)
    await waitFor(() => expect(track.pan).toBeCloseTo(0.36, 5))
    await waitFor(() => expect(fader(7, 'pan').getAttribute('aria-valuetext')).toBe('R18'))
  })

  it('has the very level it had when a move of its fader is called off, one between two of its tenths too', async () => {
    const { live, channels } = await mixOf(RAIN)
    live.arbiter.apply({ type: 'strip.set', owner: 'brush-7', param: 'level', value: 0.8 })
    await live.whenRendered()
    render(<Strip live={live} view="mix" mix={{ channels }} />)
    const { strip } = live.brushTrack(7)!.track
    const { score } = live.arbiter
    await waitFor(() => expect(db(7)).toBe('−1.9 dB'))
    pulls(part(7, 'fader'), { y: 40 })
    await waitFor(() => expect(strip.level).toBeLessThan(0.8))
    act(() => fader(7).focus())
    fireEvent.keyDown(fader(7), { key: 'Escape' })
    fireEvent.pointerUp(window, { pointerId: 1 })
    await waitFor(() => expect(strip.level).toBe(0.8))
    expect(live.arbiter.score).toEqual(score)
  })

  it('tells the page of a hand on the faders and pans it keeps, for as long as the hand holds one, in the chain too', async () => {
    const { live, channels } = await mixOf(RAIN)
    const told: string[] = []
    const onHeld = (id: string, held: boolean) => told.push(`${id} ${held ? 'taken' : 'let go'}`)
    const input = { ...liveInput, input: { ...liveInput.input, enabled: true } }
    const held = async (control: HTMLElement, letsGo: () => void) => {
      told.length = 0
      await drawn()
      pulls(control, { x: 20, y: 20 })
      const taken = [...told]
      letsGo()
      return [taken, told.slice(taken.length)]
    }
    const up = () => fireEvent.pointerUp(window, { pointerId: 1 })
    const holds = (id: string) => [[`${id} taken`], [`${id} let go`]]

    const { rerender } = render(<Strip live={live} view="mix" mix={{ channels, onHeld }} input={input} />)
    for (const [id, name, control] of [
      ['keys', 'pan', 'synth.pan'],
      ['keys', 'fader', 'synth.level'],
      ['mic', 'pan', 'input.pan'],
      ['mic', 'fader', 'input.level'],
      ['master', 'fader', 'master.gain'],
    ]) {
      expect(await held(part(id, name), up)).toEqual(holds(control))
      // Called off is let go of too, once, and the pointer that comes up after it is nothing more.
      const escape = () => {
        fireEvent.keyDown(fader(id, name), { key: 'Escape' })
        up()
      }
      expect(await held(part(id, name), escape)).toEqual(holds(control))
    }
    // A sound's strip is no control of the page: its own strip hears of the hand.
    expect(await held(part(7, 'fader'), up)).toEqual([[], []])

    for (const [channel, control, id] of [
      ['input', 'live-input-level', 'input.level'],
      ['input', 'live-input-pan', 'input.pan'],
      ['master', 'master-gain', 'master.gain'],
    ] as const) {
      rerender(<Strip live={live} view="chain" channel={channel} mix={{ channels, onHeld }} input={input} />)
      expect(await held(screen.getByTestId(control), up)).toEqual(holds(id))
    }
  })

  it('lets go of a fader that leaves the page in the middle of a move, so nothing holds it for good', async () => {
    const { live, channels } = await mixOf(RAIN)
    const { rerender } = render(<Strip live={live} view="mix" mix={{ channels }} />)
    const inHand = () =>
      live.arbiter
        .holds()
        .filter((hold) => hold.touching)
        .map((hold) => hold.target)

    for (const [id, name, param] of [['fader', 'the fader', 'level'], ['pan', 'the pan', 'pan']] as const) {
      // Pressed, moved and not let go of: it is in hand.
      pulls(part(7, id), { y: 30 })
      expect(inHand(), name).toEqual([`strip:brush-7:${param}`])
      // While it is, the chain opens (a strip's door, the mixer's key, an agent), and the strip is gone.
      rerender(<Strip live={live} view="chain" mix={{ channels }} />)
      expect(screen.queryByTestId('mixer-strip-7')).toBeNull()
      expect(inHand(), name).toEqual([])
      // The pointer comes up over what stands there instead, and moves nothing.
      fireEvent.pointerUp(window, { pointerId: 1 })
      expect(inHand(), name).toEqual([])
      rerender(<Strip live={live} view="mix" mix={{ channels }} />)
    }
    // So once the hold has run out an agent's edit of the fader is made.
    const edit = live.arbiter.apply(
      { type: 'strip.set', owner: 'brush-7', param: 'level', value: 0.5 },
      { author: AGENT_AUTHOR, atMs: Date.now() + 10_000 },
    )
    expect(edit.outcome).toBe('applied')
  })

  it('hands the keys’, the mic’s and the Master’s level and pan to the page, which keeps them', async () => {
    const { live } = await buildEngine()
    const calls: string[] = []
    const say = (name: string) => (value: number | boolean) =>
      calls.push(`${name} ${typeof value === 'number' ? value.toFixed(3) : value}`)
    render(
      <Strip
        live={live}
        view="mix"
        masterGain={0.5}
        onMasterGain={say('master')}
        mix={{
          keys: { level: 1, pan: 0.25, onLevelChange: say('keys'), onPanChange: say('keys pan') },
        }}
        input={{
          ...liveInput,
          input: { ...liveInput.input, enabled: true, level: 0.5, pan: -0.5, monitor: true },
          onLevelChange: say('mic'),
          onPanChange: say('mic pan'),
          onMonitorChange: say('mic monitor'),
        }}
      />,
    )
    // What the page keeps is what the strips show.
    expect(db('master')).toBe('−6.0 dB')
    expect(db('mic')).toBe('−6.0 dB')
    expect(fader('keys', 'pan').getAttribute('aria-valuenow')).toBe('0.25')
    expect(fader('keys', 'pan').getAttribute('aria-valuetext')).toBe('R13')
    expect(fader('mic', 'pan').getAttribute('aria-valuetext')).toBe('L25')

    await doubleClicks(part('master', 'fader'))
    await doubleClicks(part('mic', 'fader'))
    fireEvent.keyDown(fader('keys'), { key: 'ArrowDown' })
    await doubleClicks(part('keys', 'pan'))
    await doubleClicks(part('mic', 'pan'))
    expect(calls).toEqual(['master 1.000', 'mic 1.000', 'keys 0.989', 'keys pan 0.000', 'mic pan 0.000'])

    // The mic's M is its monitor switch turned round.
    expect(part('mic', 'mute').getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(part('mic', 'mute'))
    expect(calls.at(-1)).toBe('mic monitor false')
    // The keys' mute and solo are the arrangement's, with the instrument's track.
    fireEvent.click(part('keys', 'mute'))
    await waitFor(() => expect(live.synth.strip.mute).toBe(true))
    expect(strip('keys').getAttribute('data-quiet')).toBe('true')
    expect(live.document.score.tracks.find((track) => track.id === 'synth')!.strip.mute).toBe(true)
    // The mic's solo is the engine's own.
    fireEvent.click(part('mic', 'solo'))
    await waitFor(() => expect(live.input.strip.solo).toBe(true))

    // These faders stop where the page's controls do, short of the top of the scale: what is over it is asked for as the
    // most there is. Nothing is drawn at the stop, which the cap at 0 dB stands on in a bar of the usual height.
    calls.length = 0
    for (const id of ['keys', 'mic', 'master']) fireEvent.keyDown(fader(id), { key: 'End' })
    expect(calls).toEqual(['keys', 'mic', 'master'].map((id) => `${id} ${STRIP_LEVEL_MAX.toFixed(3)}`))
    for (const id of ['keys', 'mic', 'master']) expect(part(id, 'fader').shadowRoot!.querySelector<HTMLElement>('.limit')!.hidden, id).toBe(true)
  })

  it('dims the mic while it is off or not monitored', async () => {
    const { live } = await buildEngine()
    const on = { ...liveInput, input: { ...liveInput.input, enabled: true } }
    const { rerender } = render(<Strip live={live} view="mix" input={on} />)
    expect(strip('mic').getAttribute('data-quiet')).toBeNull()
    rerender(
      <Strip live={live} view="mix" input={{ ...on, input: { ...on.input, monitor: false } }} />,
    )
    expect(strip('mic').getAttribute('data-quiet')).toBe('true')
    expect(part('mic', 'mute').getAttribute('aria-pressed')).toBe('true')
    rerender(<Strip live={live} view="mix" />)
    expect(strip('mic').getAttribute('data-quiet')).toBe('true')
  })

  it('marks a value that stands where it usually does, which is then said quietly', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />)
    const usual = (id: string) => ['pan', 'fader'].map((control) => part(id, control).hasAttribute('data-usual'))
    expect(usual('7')).toEqual([true, true])
    for (const control of ['pan', 'fader']) fireEvent.keyDown(sliderPart(part('7', control)), { key: control === 'pan' ? 'ArrowLeft' : 'ArrowDown' })
    await waitFor(() => expect(usual('7')).toEqual([false, false]))
    expect(usual('9')).toEqual([true, true])
  })

  it('says the Master’s level quietly where a new piece has it, as Master gain beside it does, and nowhere else', async () => {
    const { live } = await mixOf(RAIN)
    const quiet = (masterGain: number, view: 'mix' | 'chain') => {
      const { unmount } = render(<Strip live={live} view={view} channel="master" masterGain={masterGain} />)
      const says = [part('master', 'fader'), screen.queryByTestId('master-gain')].map((level) => level?.hasAttribute('data-usual'))
      unmount()
      return says
    }
    expect(quiet(0.8, 'mix')).toEqual([true, undefined])
    expect(quiet(0.8, 'chain')).toEqual([true, true])
    for (const level of [1, 0.5]) expect(quiet(level, 'chain')).toEqual([false, false])
  })

  it('counts each strip’s effects, the Master’s reverb among them', async () => {
    const { live, ctx, channels } = await mixOf(RAIN)
    registerFake(live, ctx, 'tape-echo', 'Tape echo', 'delay')
    render(<Strip live={live} view="mix" mix={{ channels }} />)
    const row = (id: string | number) => screen.getByTestId(`mix-open-chain-${id}`)
    // A sound's own level trim is not an effect; the plate on the master is, and so is the limiter it starts with.
    // The cell says what is behind its arrow, with a chip for each effect and how many they are, once there is one.
    const count = (id: string | number) => screen.queryByTestId(`mixer-strip-${id}-effects`)?.textContent ?? null
    const quiet = (id: string | number) => row(id).hasAttribute('data-usual')
    expect(['7', 'keys', 'mic', 'master'].every((id) => row(id).textContent!.startsWith('Effects'))).toBe(true)
    expect(['7', 'keys', 'mic', 'master'].map(count)).toEqual([null, null, null, '2'])
    expect(['7', 'keys', 'mic', 'master'].map(quiet)).toEqual([true, true, true, false])
    expect(['7', 'keys', 'mic', 'master'].every((id) => row(id).querySelector('.al-arrow') !== null)).toBe(true)
    expect(row('master').getAttribute('aria-label')).toBe('Open the chain of Master: 2 effects')
    expect(row(7).getAttribute('aria-label')).toBe('Open the chain of Rain on tin: no effects')
    // The plate has a colour of its own on the row, as the limiter after it has: neither square is a plain one.
    const painted = (colour: string) => {
      const square = document.createElement('i')
      square.style.background = colour
      return square.style.background
    }
    const squares = [...screen.getByTestId('mixer-strip-master-plates').children] as HTMLElement[]
    expect(squares.map((square) => square.style.background)).toEqual([
      painted(DEVICE_SKINS[MASTER_REVERB_DEVICE].plate),
      painted(DEVICE_SKINS[MASTER_LIMITER].plate),
    ])
    await act(async () => {
      live.synth.strip.addInsert(await live.engine.devices.create('tape-echo', live.context))
    })
    await waitFor(() => expect(count('keys')).toBe('1'))
    expect(row('keys').getAttribute('aria-label')).toBe('Open the chain of Keys: 1 effect')
    expect([quiet('keys'), quiet(7), count(7)]).toEqual([false, true, null])

    // Past the room beside the word the number stands in its place, and past six there are no more chips.
    const many = () => row('keys').getAttribute('data-many')
    const chips = () => screen.getByTestId('mixer-strip-keys-plates').children.length
    const add = (more: number) =>
      act(async () => {
        for (let n = 0; n < more; n++) live.synth.strip.addInsert(await live.engine.devices.create('tape-echo', live.context))
      })
    await add(3)
    await waitFor(() => expect([count('keys'), chips(), many()]).toEqual(['4', 4, null]))
    await add(1)
    await waitFor(() => expect([count('keys'), chips(), many()]).toEqual(['5', 5, 'narrow']))
    await add(2)
    await waitFor(() => expect([count('keys'), chips(), many()]).toEqual(['7', 6, 'always']))
  })

  it('hands the one line of a low bar what comes before the last word of a name in one piece', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    render(<Strip live={live} view="mix" mix={{ channels }} />)
    const last = (id: string) => screen.getByTestId(`mixer-strip-${id}-name`).querySelector('.al-strip__name-part--last')!
    expect(screen.getByTestId('mixer-strip-7-name').textContent).toBe('Rain on tin')
    expect([last('7').getAttribute('data-begin'), last('7').querySelector('.al-strip__name-end')?.textContent]).toEqual(['Rain on', 'tin'])
    // Of two words the last one stays whole too, where it is a short one.
    expect([last('9').getAttribute('data-begin'), last('9').querySelector('.al-strip__name-end')?.textContent]).toEqual(['Choir', 'pad'])
  })

  it('opens a strip’s chain from its last row: the channel, and for a sound that sound', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    const picked: number[] = []
    const shown: DeviceChannel[] = []
    const views: StripView[] = []
    render(
      <Strip
        live={live}
        mix={{ channels, onSelect: (id) => picked.push(id) }}
        sound={{ sampleId: 9, name: 'Choir pad', colour: 3 }}
        onChannelChange={(next) => shown.push(next)}
        onViewChange={(next) => views.push(next)}
      />,
    )
    const chain = () => screen.getByTestId('device-chain')
    const open = (id: string | number) => {
      fireEvent.click(screen.getByTestId('strip-view-mix'))
      expect(chain().hidden).toBe(true)
      fireEvent.click(screen.getByTestId(`mix-open-chain-${id}`))
    }

    open(9)
    // The sound is picked the way its name picks it, and the bar shows Strokes as a chain.
    expect(picked).toEqual([9])
    expect(screen.queryByTestId('mixer')).toBeNull()
    expect(chain().hidden).toBe(false)
    expect(chain().getAttribute('data-channel')).toBe('sound')
    expect(shownChain()).toBe('sound')
    expect(screen.getByTestId<HTMLSelectElement>('device-channel').selectedOptions[0].textContent).toBe('Choir pad')

    open('keys')
    expect(chain().getAttribute('data-channel')).toBe('instrument')
    expect(screen.getByTestId('note-sources').hidden).toBe(false)
    open('mic')
    expect(chain().getAttribute('data-channel')).toBe('input')
    expect(screen.getByTestId('device-live-input')).toBeTruthy()
    open('master')
    expect(chain().getAttribute('data-channel')).toBe('master')
    expect(screen.getByTestId('device-master')).toBeTruthy()

    expect(picked).toEqual([9])
    expect(shown).toEqual(['sound', 'instrument', 'input', 'master'])
    expect(views).toEqual(['mix', 'chain', 'mix', 'chain', 'mix', 'chain', 'mix', 'chain'])
  })

  it('opens a sound’s chain from a double-click on its name, too', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    const picked: number[] = []
    const { container } = render(
      <Strip
        live={live}
        mix={{ channels, onSelect: (id) => picked.push(id) }}
        sound={{ sampleId: 9, name: 'Choir pad', colour: 3 }}
      />,
    )
    fireEvent.click(screen.getByTestId('strip-view-mix'))
    const name = screen.getByTestId('mixer-strip-9-name')
    expect(findInfo(name, document.body)?.entry.text).toContain('A double-click opens its chain.')
    fireEvent.doubleClick(name)
    expect(picked).toEqual([9])
    expect(screen.queryByTestId('mixer')).toBeNull()
    expect(screen.getByTestId('device-chain').getAttribute('data-channel')).toBe('sound')
    expect(screen.getByTestId<HTMLSelectElement>('device-channel').selectedOptions[0].textContent).toBe('Choir pad')
    expect(undescribedControls(container)).toEqual([])
  })

  it('says beside the word Mix how many sounds there are, and what a strip does on the strip itself', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    const { rerender } = render(
      <Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels }} />,
    )
    const count = () => screen.getByTestId('bar-place-mix-note').textContent
    expect(count()).toBe('2 sounds')
    // No line of help stands beside the strips: each control of a strip says what it does where the info view looks.
    expect(screen.queryByTestId('mix-hints')).toBeNull()
    const said = (id: string) => findInfo(part(7, id), document.body)?.entry.text ?? ''
    expect(said('name')).toContain('Makes this sound the brush')
    expect(findInfo(screen.getByTestId('mix-open-chain-7'), document.body)?.entry.text).toContain('The door into the chain of this channel')
    expect(said('fader')).toContain('Its number can be typed.')
    // The reset is in the row of tabs, so a bar dragged low has it as a high one does.
    rerender(<Strip live={live} view="mix" rows={MIN_DEVICE_ROWS} mix={{ channels }} />)
    expect(screen.getByTestId('mix-reset-peaks').textContent).toBe('Reset peaks')
    expect(count()).toBe('2 sounds')
    rerender(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: channels.slice(0, 1) }} />)
    expect(count()).toBe('1 sound')
  })

  it('counts the sounds and not the strips: two sounds merged into one channel are two sounds', async () => {
    const { live, channels } = await mixOf(RAIN, CHOIR)
    const merged = [{ ...channels[0], strokes: 2, merged: [{ ...CHOIR, colour: 3, strokes: 1 }] }]
    render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} mix={{ channels: merged }} />)
    expect(screen.getAllByTestId(/^mixer-strip-\d+$/)).toHaveLength(1)
    expect(screen.getByTestId('bar-place-mix-note').textContent).toBe('2 sounds')
    expect(findInfo(screen.getByTestId('strip-view-mix'), document.body)?.entry.text).toContain(
      'Sounds merged into one channel share a strip',
    )
  })
})

describe('A strip of the Mix as a channel of a console', () => {
  it('keeps the last word of a name whole where it is a short one, so two pitches of one sound are told apart', () => {
    expect(nameEnd('Low drone A♭')).toBe('A♭')
    expect(nameEnd('Strings E♭m7')).toBe('E♭m7')
    expect(nameEnd('Take 12')).toBe('12')
    expect(nameEnd('Hill waterfall')).toBe('')
    expect(nameEnd('Birds')).toBe('')
  })

  it('has a name on two lines as even as its words allow, and one word on one', () => {
    expect(nameLines('Felt piano phrase Am')).toEqual(['Felt piano', 'phrase Am'])
    expect(nameLines('Reversed piano C')).toEqual(['Reversed', 'piano C'])
    expect(nameLines('Birds')).toEqual(['Birds', ''])
  })

  const strip = (id: string) => screen.getByTestId(`mixer-strip-${id}`)

  const part = (id: string, name: string) => screen.getByTestId(`mixer-strip-${id}-${name}`)

  it('has a fader with a cap and a meter lit in segments, in one', () => {
    render(<Strip view="mix" rows={DEFAULT_MIX_ROWS} />)
    for (const id of ['keys', 'master']) {
      const fader = part(id, 'fader')
      expect(fader.tagName).toBe('PRO-FADER')
      expect(fader.shadowRoot!.querySelector('.cap')).not.toBeNull()
      // The meter stands in the fader's own slot for one, beside its travel.
      const meter = part(id, 'meter')
      expect(meter.closest('[slot="meter"]')?.parentElement).toBe(fader)
      expect(meter.classList.contains('lm-meter--segments')).toBe(true)
    }
  })

  it('reads its meter and its fader against one scale: dB, 6 at the top, 0 under it and 60 at the foot', () => {
    render(<Strip view="mix" rows={DEFAULT_MIX_ROWS} />)
    // The figures stand once, on the Master; a strip has the marks alone, at the same heights.
    expect(['keys', 'mic', 'master'].map((id) => (part(id, 'fader') as HTMLElement & { marks: string }).marks)).toEqual(['', '', '6 0 -6 -12 -24 -36 -48 -60'])
    expect(['keys', 'mic', 'master'].map((id) => strip(id).querySelectorAll('.al-strip__scale').length)).toEqual([1, 1, 0])
    for (const id of ['keys', 'master']) {
      const fader = part(id, 'fader') as HTMLElement & { min: number; max: number }
      // One scale for the two: none of the meter's own stands beside it.
      expect(strip(id).querySelector('.lm-meter-scale')).toBeNull()
      expect([fader.min, fader.max]).toEqual([-60, 6])
    }
    // The fader goes straight in dB, as the bars are drawn: of its 66 dB of travel 60 are under 0 dB, so its cap at
    // 0 dB stands ten elevenths of the way up,
    const cap = part('keys', 'fader').shadowRoot!.querySelector<HTMLElement>('.cap')!
    expect(1 - Number(cap.style.getPropertyValue('--p'))).toBeCloseTo(60 / 66, 3)
    // and the strip says how much of the travel is over 0 dB: the meter starts that far under the fader's top, so a cap
    // level with the "12" is a fader at −12 dB.
    expect(Number(strip('keys').style.getPropertyValue('--al-fader-over'))).toBeCloseTo(6 / 66, 6)
    expect(findInfo(part('keys', 'fader'), document.body)?.entry.text).toContain('a long mark at each 12 dB below 0')
    // Where it stands is also a number under it, which can be typed.
    expect(part('master', 'fader').shadowRoot!.querySelector('.typed.number')!.textContent).toBe(levelText(DEFAULT_MASTER_SETTINGS.masterGain))
  })

  it('has the marks of the strip beside the meter in Out, at the other end of the chain', () => {
    render(<Strip view="mix" rows={DEFAULT_MIX_ROWS} />)
    // The meter's part of the scale: what is over 0 is the fader's alone, and so is the 6 under it, where a level is set.
    const marks = (part('master', 'fader') as HTMLElement & { marks: string }).marks.split(' ').map(Number).filter((mark) => mark <= 0 && mark !== -6)
    cleanup()
    render(<Strip />)
    const scale = screen.getByTestId('device-out').querySelector('.al-out__scale')!
    const out = [...scale.querySelectorAll<HTMLElement>('span')]
    // Written as the strip writes them, with their minus signs.
    expect(out.map((mark) => Number(mark.textContent!.replace('\u2212', '-')))).toEqual(marks)
    // At the same heights of the meter: 0 at its top, 60 at its foot, 12 dB a fifth of the way down.
    expect(out.map((mark) => mark.style.bottom)).toEqual(['100%', '80%', '60%', '40%', '20%', '0%'])
    // Where the bar is low every other mark goes, and the ends of the scale stay.
    expect(out.filter((mark) => mark.dataset.fine !== undefined).map((mark) => mark.textContent)).toEqual(['\u221212', '\u221236'])
    expect(findInfo(scale, document.body)?.entry.text).toContain('as beside the meter of the strip')
  })

  it('says a level without its unit on a strip, and with it on the Master and to a screen reader', async () => {
    render(<Strip view="mix" rows={DEFAULT_MIX_ROWS} />)
    const figure = (id: string) => part(id, 'fader').shadowRoot!.querySelector('.typed.number')!.textContent
    await waitFor(() => expect(figure('keys')).toBe('0.0'))
    expect(figure('master')).toContain(' dB')
    expect(part('keys', 'fader').shadowRoot!.querySelector('[aria-valuetext]')!.getAttribute('aria-valuetext')).toBe('0.0 dB')
  })

  it('has the peak under its meter as a button, with nothing held before any sound', () => {
    render(<Strip view="mix" rows={DEFAULT_MIX_ROWS} />)
    const peak = screen.getByTestId('mixer-strip-keys-peak')
    expect(peak.tagName).toBe('BUTTON')
    expect(peak.textContent).toBe('−∞')
    expect(peak.hasAttribute('data-hot')).toBe(false)
    // Its name is what it does, and stays the same; what it reads is said after it.
    expect([peak.getAttribute('aria-label'), peak.getAttribute('aria-description')]).toEqual(['Reset the peak of Keys', '−∞ dBFS'])
    // It stands with the fader and the meter it reads, after both.
    expect(peak.parentElement).toBe(part('keys', 'fader').parentElement)
    expect(peak.previousElementSibling).toBe(part('keys', 'fader'))
    // The Master's has the name its peak always had. It stands with its word at the head of the strip, the first of its readings.
    expect(screen.queryByTestId('mixer-strip-master-peak')).toBeNull()
    expect(screen.getByTestId('mixer-master-peak').parentElement!.textContent).toBe('Peak−∞')
    expect(screen.getByTestId('mixer-master-peak').closest('.al-strip__head')).toBe(strip('master').firstElementChild)
    expect(screen.getByTestId('mixer-master-peak').tagName).toBe('BUTTON')
  })

  /** The keys' strip with a meter the test feeds, and the frames it is read on. */
  async function meteredKeys(props: { view?: 'mix' | 'chain' } = {}) {
    const { live } = await buildEngine()
    const frames = new ManualFrames()
    const view = render(<Strip live={live} view={props.view ?? 'mix'} rows={DEFAULT_MIX_ROWS} frames={frames} />)
    const output = live.synth.strip.output as unknown as MockAudioNode
    await waitFor(() => expect([...output.outputs].some((next) => next.kind === 'analyser')).toBe(true))
    const keys = [...output.outputs].find((next) => next.kind === 'analyser') as MockAnalyserNode
    return { live, frames, keys, ...view }
  }

  it('holds the highest peak until a press on it, however long the channel has been quiet', async () => {
    const { frames, keys } = await meteredKeys()
    const peak = screen.getByTestId('mixer-strip-keys-peak')
    // The clock and the frames the meter is read on are the test's from here.
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout', 'performance'] })
    try {
      keys.level = 0.25
      act(() => frames.flush(1000))
      expect(peak.textContent).toBe('−12.0')
      expect(peak.hasAttribute('data-hot')).toBe(false)
      // Louder: the number follows up, and is hot from −6.
      keys.level = 0.6
      act(() => frames.flush(1100))
      expect(peak.textContent).toBe('−4.4')
      expect(peak.hasAttribute('data-hot')).toBe(true)
      // Quieter, then silent for a minute: it keeps the highest it has read.
      keys.level = 0.1
      act(() => frames.flush(1200))
      keys.level = 0
      act(() => {
        vi.advanceTimersByTime(60_000)
        frames.flush(61_200)
      })
      expect(peak.textContent).toBe('−4.4')
      expect([peak.getAttribute('aria-label'), peak.getAttribute('aria-description')]).toEqual(['Reset the peak of Keys', '−4.4 dBFS'])
      // A press lets it go, and it starts again from what comes next.
      fireEvent.click(peak)
      expect(peak.textContent).toBe('−∞')
      expect(peak.hasAttribute('data-hot')).toBe(false)
      keys.level = 0.1
      act(() => frames.flush(61_300))
      expect(peak.textContent).toBe('−20.0')
    } finally {
      vi.useRealTimers()
    }
  })

  it('keeps the Master\'s peak out of the hot colour while its limiter holds the mix under 0', async () => {
    const { live, frames, keys } = await meteredKeys()
    const master = live.engine.master.meter!.node as unknown as MockAnalyserNode
    const peak = screen.getByTestId('mixer-master-peak')
    // A piece resting on its limiter, at the ceiling of an older piece: a channel at this level is hot, the Master is not.
    keys.level = 0.9
    master.level = 0.9
    act(() => frames.flush(1000))
    expect(screen.getByTestId('mixer-strip-keys-peak').hasAttribute('data-hot')).toBe(true)
    expect([peak.textContent, peak.hasAttribute('data-hot')]).toEqual(['−0.9', false])
    // At the ceiling of a new piece too.
    master.level = 10 ** (-0.3 / 20)
    act(() => frames.flush(1100))
    expect([peak.textContent, peak.hasAttribute('data-hot')]).toEqual(['−0.3', false])
    // Within a tenth of a dB of full scale it is hot, and at 0 it is filled as any channel's is.
    master.level = 0.995
    act(() => frames.flush(1200))
    expect([peak.textContent, peak.hasAttribute('data-hot'), peak.hasAttribute('data-clipped')]).toEqual(['−0.0', true, false])
    master.level = 1
    act(() => frames.flush(1300))
    expect(peak.hasAttribute('data-clipped')).toBe(true)
    expect(findInfo(peak, document.body)?.entry.text).toContain('only within a tenth of a dB of 0')
    expect(findInfo(screen.getByTestId('mixer-strip-keys-peak'), document.body)?.entry.text).toContain('from −6')
  })

  it('has the same rule for the number under Out in a chain: the Master\'s is hot only close to 0, a channel\'s from −6', async () => {
    const { live, frames, keys } = await meteredKeys({ view: 'chain' })
    const master = live.engine.master.meter!.node as unknown as MockAnalyserNode
    keys.level = 0.9
    master.level = 0.9
    act(() => frames.flush(1000))
    const ofKeys = screen.getByTestId('out-peak-instrument')
    expect([ofKeys.textContent, ofKeys.hasAttribute('data-hot')]).toEqual(['−0.9 dB', true])
    expect(findInfo(ofKeys, document.body)?.entry.text).toContain('from −6')
    openChain('master')
    act(() => frames.flush(1100))
    const ofMaster = screen.getByTestId('out-peak-master')
    expect([ofMaster.textContent, ofMaster.hasAttribute('data-hot')]).toEqual(['−0.9 dB', false])
    expect(findInfo(ofMaster, document.body)?.entry.text).toContain('only within a tenth of a dB of 0')
    // The number is read eight times a second: the next reading is a moment on.
    master.level = 0.995
    act(() => frames.flush(1500))
    expect([ofMaster.textContent, ofMaster.hasAttribute('data-hot')]).toEqual(['−0.0 dB', true])
  })

  it('fills the peak once the channel has clipped, and puts the lamp out with it on a press or a click on the meter', async () => {
    const { frames, keys } = await meteredKeys()
    const peak = screen.getByTestId('mixer-strip-keys-peak')
    const lamp = () => screen.getByTestId('mixer-strip-keys-meter-clip')
    keys.level = 1
    act(() => frames.flush(1000))
    expect(peak.textContent).toBe('0.0')
    expect(peak.hasAttribute('data-clipped')).toBe(true)
    expect(lamp().hasAttribute('data-on')).toBe(true)
    keys.level = 0.1
    act(() => frames.flush(1100))
    expect(peak.hasAttribute('data-clipped')).toBe(true)
    expect(lamp().hasAttribute('data-on')).toBe(true)
    // The number: the meter is drawn anew, its lamp out.
    fireEvent.click(peak)
    expect(peak.hasAttribute('data-clipped')).toBe(false)
    expect(lamp().hasAttribute('data-on')).toBe(false)
    // And the other way round: a click on the meter lets go of the number too.
    keys.level = 1
    act(() => frames.flush(1200))
    expect(peak.hasAttribute('data-clipped')).toBe(true)
    keys.level = 0
    fireEvent.click(screen.getByTestId('mixer-strip-keys-meter'))
    expect(peak.textContent).toBe('−∞')
    expect(lamp().hasAttribute('data-on')).toBe(false)
  })

  it('goes on holding peaks while the bar shows a chain, and resets every strip from the row of tabs', async () => {
    const { live, frames, keys, rerender } = await meteredKeys({ view: 'chain' })
    expect(screen.queryByTestId('mixer')).toBeNull()
    keys.level = 0.5
    act(() => frames.flush(1000))
    for (const analyser of [live.engine.master.meter!.node as unknown as MockAnalyserNode]) analyser.level = 0.25
    act(() => frames.flush(1100))
    // Back on the Mix the numbers are there, though no strip was drawn while they were read.
    rerender(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} frames={frames} />)
    expect(screen.getByTestId('mixer-strip-keys-peak').textContent).toBe('−6.0')
    expect(screen.getByTestId('mixer-master-peak').textContent).toBe('−12.0')
    fireEvent.click(screen.getByTestId('mix-reset-peaks'))
    expect(screen.getByTestId('mixer-strip-keys-peak').textContent).toBe('−∞')
    expect(screen.getByTestId('mixer-master-peak').textContent).toBe('−∞')
  })

  it('lights M while the channel is muted and S while it is soloed, each in a colour of its own', async () => {
    const { live } = await buildEngine()
    render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} />)
    const mute = part('keys', 'mute')
    const solo = part('keys', 'solo')
    expect([mute, solo].map((cell) => [cell.textContent, cell.getAttribute('aria-label'), cell.dataset.tone])).toEqual([
      ['M', 'Mute Keys', 'mute'],
      ['S', 'Solo Keys', 'solo'],
    ])
    const lit = () => [mute, solo].map((cell) => cell.getAttribute('aria-pressed'))
    expect(lit()).toEqual(['false', 'false'])
    fireEvent.click(mute)
    await waitFor(() => expect(live.synth.strip.mute).toBe(true))
    expect(lit()).toEqual(['true', 'false'])
    expect(mute.title).toBe('Muted: a press brings it back')
    fireEvent.click(mute)
    await waitFor(() => expect(live.synth.strip.mute).toBe(false))
    fireEvent.click(solo)
    await waitFor(() => expect(live.synth.strip.solo).toBe(true))
    expect(lit()).toEqual(['false', 'true'])
    // What is lit is what is pressed, in the sheet as here, and the solo's colour is not the mute's.
    const ground = (selector: string) => {
      const at = BAR_CSS.indexOf(`.workstation-shell.sg-grid .al-strip__switch${selector} {`)
      expect(at, selector).toBeGreaterThan(0)
      return /background: ([^;]+);/.exec(BAR_CSS.slice(at, BAR_CSS.indexOf('}', at)))?.[1]
    }
    expect(ground("[aria-pressed='true']")).toBeTruthy()
    expect(ground("[data-tone='solo'][aria-pressed='true']")).toBeTruthy()
    expect(ground("[data-tone='solo'][aria-pressed='true']")).not.toBe(ground("[aria-pressed='true']"))
    // M says the key that does the same, for the first eight strips, and so does the number at the head.
    expect(findInfo(mute, document.body)?.entry.text).toContain('Key: F1.')
    expect(strip('keys').querySelector('.al-strip__place')!.getAttribute('title')).toBe('Channel 1: F1 mutes it')
  })

  it('describes every control of the redrawn strip', async () => {
    const { live } = await buildEngine()
    const { container } = render(<Strip live={live} view="mix" rows={DEFAULT_MIX_ROWS} />)
    expect(undescribedControls(container)).toEqual([])
    for (const id of ['mixer-strip-keys-peak', 'mixer-strip-keys-pan', 'mixer-strip-keys-mute', 'mixer-strip-keys-fader', 'mix-reset-peaks']) {
      const text = findInfo(screen.getByTestId(id), document.body)?.entry.text ?? ''
      expect(text.length, id).toBeGreaterThan(40)
    }
  })

  it('gives the Master a meter and a number for what its limiter takes off', () => {
    render(<Strip view="mix" rows={DEFAULT_MIX_ROWS} />)
    const meter = screen.getByTestId('mixer-strip-master-reduction')
    expect(meter.getAttribute('role')).toBe('meter')
    expect(meter.getAttribute('aria-label')).toBe('Ambient Limiter gain reduction')
    // Before audio there is no limiter to read: nothing lit, and the number says so.
    expect(meter.dataset.state).toBe('none')
    expect(meter.querySelector('i')).toBeNull()
    // It stands beside the level meter, inside the fader.
    expect(meter.closest('[slot="meter"]')).toBe(part('master', 'meter').closest('[slot="meter"]'))
    const number = screen.getByTestId('mixer-master-limit')
    expect(number.textContent).toBe('GR off')
    expect(number.hasAttribute('data-working')).toBe(false)
    // Only the Master has a limiter of its own.
    expect(screen.queryByTestId('mixer-strip-keys-reduction')).toBeNull()
  })
})

describe('The mix under a swipe', () => {
  it('leaves a fader where it is when the wheel passes over it, so the strips can scroll', async () => {
    const { live } = await buildEngine()
    const calls: number[] = []
    render(
      <Strip
        live={live}
        view="mix"
        mix={{ keys: { level: 1, pan: 0, onLevelChange: (level) => calls.push(level), onPanChange: (pan) => calls.push(pan) } }}
      />,
    )
    for (const name of ['fader', 'pan']) {
      const control = screen.getByTestId(`mixer-strip-keys-${name}`)
      const wheel = new WheelEvent('wheel', { deltaX: 40, deltaY: 12, bubbles: true, cancelable: true, composed: true })
      sliderPart(control).dispatchEvent(wheel)
      expect(wheel.defaultPrevented, name).toBe(false)
    }
    await drawn()
    expect(calls).toEqual([])
  })
})

describe('bringIntoBar, a control the keys put the focus on', () => {
  const box = (left: number, right: number) => () =>
    ({ left, right, top: 0, bottom: 20, width: right - left, height: 20, x: left, y: 0 }) as DOMRect
  /** A bar from 364 to 1440 with one control in it, focused by the keys or by a press. */
  function control(left: number, right: number, byKeys = true) {
    const bar = document.createElement('div')
    const knob = document.createElement('button')
    bar.append(knob)
    bar.getBoundingClientRect = box(364, 1440)
    knob.getBoundingClientRect = box(left, right)
    knob.matches = (selector: string) => selector === ':focus-visible' && byKeys
    const scrolled = vi.fn()
    knob.scrollIntoView = scrolled
    bringIntoBar(bar, knob)
    return scrolled
  }

  it('is scrolled into the bar when its edge cuts it, at either end, and by no more than that takes', () => {
    // One of thirty px inside the bar's right edge, and five of thirty inside its left.
    expect(control(1439, 1469)).toHaveBeenCalledWith({ block: 'nearest', inline: 'nearest' })
    expect(control(339, 369)).toHaveBeenCalledWith({ block: 'nearest', inline: 'nearest' })
    expect(control(2000, 2030)).toHaveBeenCalledTimes(1)
  })

  it('stays where it is when it stands whole in the bar, when a press focused it, and when it is not drawn', () => {
    expect(control(400, 430)).not.toHaveBeenCalled()
    expect(control(364, 1440)).not.toHaveBeenCalled()
    // Pressed with the pointer: the bar does not move under the pointer.
    expect(control(1439, 1469, false)).not.toHaveBeenCalled()
    expect(control(0, 0)).not.toHaveBeenCalled()
  })
})

