// @vitest-environment jsdom
//
// The device strip: one channel's devices at a time (the instrument, a
// painted sound, the live input, the master), with the keyboard and MIDI
// always there. Runs on the library's recording mocks with the real committed
// engine.wasm and dattorro.wasm, like the engine's own tests.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import { useEffect, useState } from 'react'
import { afterEach, beforeAll, describe, expect, it, vi } from 'vitest'

import type { DeviceDescriptor } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES, type WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'
import { LiveMixProvider } from '@kieranklaassen/live-mix/react'
import {
  asAudioContext,
  createMockContext,
  type MockAudioContext,
} from '@kieranklaassen/live-mix/testing'

import { createLiveControlSurface } from '@/audio/live-controls'
import { BUILT_IN_INSTRUMENT, type LiveEngine } from '@/audio/live-engine'
import { DEFAULT_SCALE_LOCK, NoteRouter, type ScaleLock } from '@/audio/play-tools'
import DeviceStrip, {
  DEVICE_CHANNELS,
  knobRows,
  type ActiveSound,
  type LiveInputPanelProps,
} from '@/pages/live/device-strip'
import { instrumentChoices } from '@/pages/live/instrument-rack'
import { DEFAULT_REVERB_SETTINGS } from '@/pages/live/reverb-controls'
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
}: {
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
  return (
    <LiveMixProvider engine={live?.engine ?? null}>
      <DeviceStrip
        enabled={enabled}
        live={live}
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
        surface={surface}
        liveInput={liveInput}
        instrumentId={instrumentId}
        instrumentLoadingId={loadingId}
        instrumentError={error}
        onInstrumentChange={onInstrumentChange}
        sound={sound}
      />
    </LiveMixProvider>
  )
}

const tab = (id: string) => screen.getByTestId(`device-tab-${id}`)
const headings = () => screen.getAllByRole('heading').map((heading) => heading.textContent)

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

describe('DeviceStrip before audio starts', () => {
  it('shows the instrument channel with its list locked, and the keyboard and MIDI', () => {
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
  })

  it('switches channel and keeps the keyboard and MIDI mounted', () => {
    render(<Strip />)
    const keyboard = screen.getByTestId('device-keyboard')
    fireEvent.click(tab('master'))
    expect(tab('master').getAttribute('aria-selected')).toBe('true')
    expect(tab('instrument').getAttribute('aria-selected')).toBe('false')
    expect(screen.getByTestId('device-chain').getAttribute('data-channel')).toBe('master')
    expect(headings()).toEqual(['Master', 'Reverb', 'Keyboard', 'MIDI'])
    expect(screen.queryByTestId('master-chain')).toBeNull()
    fireEvent.click(tab('input'))
    expect(screen.getByTestId('device-live-input')).toBeTruthy()
    fireEvent.click(tab('sound'))
    expect(screen.getByTestId('device-chain').textContent).toContain('Start audio, then pick a sound')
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

  it('keeps the tools on screen whichever channel is shown', () => {
    render(<Strip />)
    for (const { id } of DEVICE_CHANNELS) {
      fireEvent.click(tab(id))
      expect(within(screen.getByTestId('device-keyboard')).getByTestId('play-tools')).toBeTruthy()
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
    const { track } = live.brushTrack(7)
    expect(track.strip.inserts).toHaveLength(1)
    expect(within(screen.getByTestId('sound-chain')).queryAllByRole('heading')).toEqual([])
    await act(async () => {
      fireEvent.change(screen.getByTestId('sound-chain-add'), { target: { value: 'echo' } })
    })
    await waitFor(() => expect(track.strip.inserts.map((d) => d.id)).toEqual(['utility', 'echo']))
    expect((screen.getByRole('button', { name: 'Move echo earlier' }) as HTMLButtonElement).disabled).toBe(true)
  })

  it('asks for a sound when none is active', async () => {
    const { live } = await buildEngine()
    render(<Strip live={live} />)
    fireEvent.click(tab('sound'))
    expect(screen.getByTestId('device-chain').textContent).toContain('Pick a sound in the browser')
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
    expect(headings().slice(0, 2)).toEqual(['Master', 'Reverb'])
    await act(async () => {
      fireEvent.change(screen.getByTestId('master-chain-add'), { target: { value: 'echo' } })
    })
    await waitFor(() => expect(live.engine.master.inserts).toHaveLength(2))
    expect(live.engine.master.inserts[0]).toBe(live.plate)
    expect(within(screen.getByTestId('master-chain')).getAllByRole('heading')).toHaveLength(1)
    expect((screen.getByRole('button', { name: 'Move echo earlier' }) as HTMLButtonElement).disabled).toBe(true)
  })
})
