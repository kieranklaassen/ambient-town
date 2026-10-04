// @vitest-environment jsdom
//
// Generating sounds from the browser pane and the key of the piece in the
// header: the Generate row under the Factory and Made tabs, Another on a
// generated row, the header's Key fields, the factory sounds listed in the
// key, and the hook that has generated and factory sounds follow the key.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, renderHook, screen, waitFor, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { runTool } from '@/agent/run'
import { createTestHost } from '@/agent/testing'
import { createAudioTestHost } from '@/agent/testing-engine'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import type { ScaleLock } from '@/audio/play-tools'
import { FACTORY_SAMPLE_ITEMS, factorySampleItems } from '@/pages/live/factory-browser'
import KeyControl from '@/pages/live/key-control'
import SampleBrowser, {
  emptyMadeHint,
  type FactorySampleItem,
  type GenerateControls,
} from '@/pages/live/sample-browser'
import { useGenerate, type FactoryRenderer } from '@/pages/live/use-generate'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const FIRST = MADE_SAMPLE_ID_BASE
const C_MAJOR: ScaleLock = { root: 0, scale: 'major' }
const E_MINOR: ScaleLock = { root: 4, scale: 'minor' }

describe('KeyControl', () => {
  const select = (testId: string) => screen.getByTestId(testId) as HTMLSelectElement

  it('shows the key of the piece and sets its root and its scale, each leaving the other', () => {
    const onScaleChange = vi.fn()
    const { container } = render(<KeyControl scale={E_MINOR} onScaleChange={onScaleChange} />)
    expect(undescribedControls(container)).toEqual([])
    expect(screen.getByTestId('master-key').textContent).toContain('Key')
    expect(select('master-key-root').value).toBe('4')
    expect(select('master-key-scale').value).toBe('minor')
    expect(select('master-key-root').options).toHaveLength(12)

    fireEvent.change(select('master-key-root'), { target: { value: '9' } })
    expect(onScaleChange).toHaveBeenLastCalledWith({ root: 9, scale: 'minor' })
    fireEvent.change(select('master-key-scale'), { target: { value: 'dorian' } })
    expect(onScaleChange).toHaveBeenLastCalledWith({ root: 4, scale: 'dorian' })
    // What the key reaches is said where the pointer rests.
    expect(screen.getByTestId('master-key').title).toContain('generated sounds are made in it')
    expect(select('master-key-root').getAttribute('data-lm-info')).not.toBeNull()
  })
})

describe('the factory sounds in the key of the piece', () => {
  it('are the bank as written on the white keys, and named where the key puts them elsewhere', () => {
    expect(factorySampleItems(0)).toEqual(FACTORY_SAMPLE_ITEMS)
    const home = factorySampleItems(0)
    const moved = factorySampleItems(-5)
    expect(moved.map((item) => item.id)).toEqual(home.map((item) => item.id))
    expect(moved.map((item) => item.url)).toEqual(home.map((item) => item.url))
    expect(home.find((item) => item.name === 'Low drone D')).toBeDefined()
    expect(moved.find((item) => item.id === home.find((entry) => entry.name === 'Low drone D')!.id)!.name).toBe(
      'Low drone A',
    )
    // A note said in a description moves too; rain has none anywhere, and stays word for word.
    expect(home.find((item) => item.name === 'Hill wind')!.description).toContain('a faint pitch on D')
    expect(moved.find((item) => item.name === 'Hill wind')!.description).toContain('a faint pitch on A')
    const rain = home.find((item) => item.name === 'Rain on the window')!
    expect(moved.find((item) => item.id === rain.id)).toEqual(rain)
    expect(moved).toHaveLength(FACTORY_SAMPLES.length)
  })
})

describe('the Generate row of the samples', () => {
  type Props = ComponentProps<typeof SampleBrowser>

  const made = (offset: number, name: string): FactorySampleItem => ({
    id: FIRST + offset,
    name,
    url: madeSoundUrl(FIRST + offset),
    kind: 'pad',
    durationSec: 16,
    description: `${name}, made here.`,
  })
  const GENERATED = made(0, 'Warm pad Cadd9')
  const BY_HAND = made(1, 'Two sines')

  function controls(overrides: Partial<GenerateControls> = {}): GenerateControls {
    return {
      keyName: 'C major',
      chords: ['C', 'Dm', 'Em', 'F', 'G', 'Am', 'B°'],
      busy: null,
      error: null,
      onGenerate: vi.fn(),
      generated: new Set([GENERATED.id]),
      onAnother: vi.fn(),
      ...overrides,
    }
  }

  function show(generate: GenerateControls | undefined, overrides: Partial<Props> = {}) {
    const props = {
      samples: [],
      factorySamples: FACTORY_SAMPLE_ITEMS.slice(0, 2),
      madeSamples: [GENERATED, BY_HAND],
      generate,
      onDeleteMade: vi.fn(),
      localSamples: [],
      localFolderName: null,
      enabled: true,
      playingSampleId: null,
      onPlay: vi.fn(),
      onStop: vi.fn(),
      onLocalSamplesChange: vi.fn(),
      brushSampleId: null,
      onPickBrush: vi.fn(),
      brushColours: new Map<number, number>(),
      sampleInfo: new Map(),
      ...overrides,
    } satisfies Props
    return { props, ...render(<SampleBrowser {...props} />) }
  }

  const tab = (id: string) => screen.getByTestId(`browser-tab-${id}`)
  const cell = (kind: string) => screen.getByTestId(`generate-${kind}`) as HTMLButtonElement
  const row = (name: string) =>
    screen.getAllByTestId('sample-row').find((item) => item.textContent!.includes(name))!

  it('sits under the Factory and Made tabs, names the key, and has a cell per kind', () => {
    const { container } = show(controls({ error: 'Not this time.' }))
    expect(undescribedControls(container)).toEqual([])
    expect(screen.getByTestId('generate').textContent).toContain('New in C major')
    expect(['drone', 'pad', 'texture', 'oneshot', 'melodic'].map((kind) => cell(kind).textContent)).toEqual([
      'Drone',
      'Pad',
      'Texture',
      'Hit',
      'Phrase',
    ])
    fireEvent.click(tab('made'))
    expect(screen.getByTestId('generate')).toBeTruthy()
    expect(undescribedControls(container)).toEqual([])
    fireEvent.click(tab('library'))
    expect(screen.queryByTestId('generate')).toBeNull()
    fireEvent.click(tab('local'))
    expect(screen.queryByTestId('generate')).toBeNull()
  })

  it('is not there where the page gives it nothing to generate with', () => {
    show(undefined)
    expect(screen.queryByTestId('generate')).toBeNull()
    fireEvent.click(tab('made'))
    expect(screen.queryByTestId('made-another')).toBeNull()
  })

  it('asks for a sound of the kind pressed, on any chord or the one chosen', () => {
    const generate = controls()
    show(generate)
    fireEvent.click(cell('drone'))
    expect(generate.onGenerate).toHaveBeenLastCalledWith('drone', null)

    const chord = screen.getByTestId('generate-chord') as HTMLSelectElement
    expect([...chord.options].map((option) => option.textContent)).toEqual([
      'Any chord',
      'C',
      'Dm',
      'Em',
      'F',
      'G',
      'Am',
      'B°',
    ])
    fireEvent.change(chord, { target: { value: '3' } })
    fireEvent.click(cell('melodic'))
    expect(generate.onGenerate).toHaveBeenLastCalledWith('melodic', 3)
    // The chord stays chosen on the other tab.
    fireEvent.click(tab('made'))
    fireEvent.click(cell('pad'))
    expect(generate.onGenerate).toHaveBeenLastCalledWith('pad', 3)
    fireEvent.change(screen.getByTestId('generate-chord'), { target: { value: '' } })
    fireEvent.click(cell('pad'))
    expect(generate.onGenerate).toHaveBeenLastCalledWith('pad', null)
  })

  it('holds every cell while one sound is being made, and lights the one that is', () => {
    const generate = controls({ busy: 'pad' })
    show(generate)
    for (const kind of ['drone', 'pad', 'texture', 'oneshot', 'melodic']) expect(cell(kind).disabled).toBe(true)
    expect(cell('pad').getAttribute('aria-busy')).toBe('true')
    expect(cell('pad').className).toContain('al-cell--on')
    expect(cell('drone').className).not.toContain('al-cell--on')
    fireEvent.click(cell('drone'))
    expect(generate.onGenerate).not.toHaveBeenCalled()
  })

  it('says what went wrong when a sound could not be made', () => {
    show(controls({ error: 'The render is silent, so nothing was kept.' }))
    expect(screen.getByTestId('generate-error').textContent).toBe('The render is silent, so nothing was kept.')
    expect(screen.getByRole('alert')).toBe(screen.getByTestId('generate-error'))
  })

  it('offers Another on a generated row only, without picking it as the brush', () => {
    const generate = controls()
    const { props } = show(generate)
    fireEvent.click(tab('made'))
    expect(screen.getAllByTestId('made-another')).toHaveLength(1)
    expect(within(row('Two sines')).queryByTestId('made-another')).toBeNull()

    const another = within(row('Warm pad Cadd9')).getByTestId('made-another') as HTMLButtonElement
    expect(another.getAttribute('aria-label')).toBe('Another in place of Warm pad Cadd9')
    fireEvent.click(another)
    expect(generate.onAnother).toHaveBeenCalledWith(GENERATED)
    expect(props.onPickBrush).not.toHaveBeenCalled()
    // The factory sounds are not generated: none of their rows has it.
    fireEvent.click(tab('factory'))
    expect(screen.queryByTestId('made-another')).toBeNull()
  })

  it('holds Another while a sound is being made, and lights the row that is being replaced', () => {
    show(controls({ busy: GENERATED.id }))
    fireEvent.click(tab('made'))
    const another = screen.getByTestId('made-another') as HTMLButtonElement
    expect(another.disabled).toBe(true)
    expect(another.className).toContain('al-cell--on')
  })

  it('points at the row when nothing has been made yet', () => {
    show(controls({ generated: new Set() }), { madeSamples: [] })
    fireEvent.click(tab('made'))
    // With the row of kinds and no Make, the row is all it points at.
    expect(screen.getByText('Nothing made yet. Press a kind above for a new sound in the key of the piece.')).toBeTruthy()
    expect(emptyMadeHint({ make: false, generate: true })).toBe(
      'Nothing made yet. Press a kind above for a new sound in the key of the piece.',
    )
  })
})

describe('useGenerate', () => {
  const LOW_DRONE = FACTORY_SAMPLES.find((sample) => sample.name === 'Low drone D')!

  function mount(scale: ScaleLock = C_MAJOR) {
    const host = createTestHost()
    const hook = renderHook(
      ({ lock }) => {
        // The page hands the hook the made sounds as they are at each render.
        return useGenerate(lock, host.made.snapshot.sounds, () => host)
      },
      { initialProps: { lock: scale } },
    )
    const setKey = (lock: ScaleLock) => {
      act(() => host.arrangement.setKey(lock))
      hook.rerender({ lock })
    }
    return { host, hook, setKey }
  }

  it('names the key and its seven chords for the row, and says how far the factory sounds are moved', () => {
    const { hook, setKey } = mount()
    expect(hook.result.current.controls).toMatchObject({
      keyName: 'C major',
      chords: ['C', 'Dm', 'Em', 'F', 'G', 'Am', 'B°'],
      busy: null,
      error: null,
    })
    expect(hook.result.current.shift()).toBe(0)
    // The bank's sounds head the list; the packs' follow once they have arrived (sample-browser-packs.test.tsx).
    expect(hook.result.current.bankItems).toEqual(FACTORY_SAMPLE_ITEMS)
    expect(hook.result.current.factoryItems.slice(0, FACTORY_SAMPLE_ITEMS.length)).toEqual(FACTORY_SAMPLE_ITEMS)
    expect(hook.result.current.factoryItems.slice(FACTORY_SAMPLE_ITEMS.length).every((item) => item.pack !== undefined)).toBe(true)

    setKey(E_MINOR)
    expect(hook.result.current.controls.keyName).toBe('E minor')
    expect(hook.result.current.controls.chords).toEqual(['Em', 'F♯°', 'G', 'Am', 'Bm', 'C', 'D'])
    expect(hook.result.current.shift()).toBe(-5)
    expect(hook.result.current.factoryItems.find((item) => item.id === LOW_DRONE.id)!.name).toBe('Low drone A')
  })

  it('generates what the row asks for through the agent\'s tool, as the brush', async () => {
    const { host, hook } = mount()
    act(() => hook.result.current.controls.onGenerate('oneshot', 3))
    expect(hook.result.current.controls.busy).toBe('oneshot')
    await waitFor(() => expect(hook.result.current.controls.busy).toBeNull())

    const [sound] = host.made.snapshot.sounds
    expect(sound.generated).toMatchObject({ kind: 'oneshot', degree: 3, key: { root: 0, mode: 'major' }, chord: 'F' })
    expect(host.state().brush).toMatchObject({ id: FIRST })
    hook.rerender({ lock: C_MAJOR })
    expect([...hook.result.current.controls.generated]).toEqual([FIRST])

    // Another puts a new one in its place: the same id, another seed.
    act(() => hook.result.current.controls.onAnother({ id: FIRST, name: sound.name, url: madeSoundUrl(FIRST) }))
    expect(hook.result.current.controls.busy).toBe(FIRST)
    await waitFor(() => expect(hook.result.current.controls.busy).toBeNull())
    expect(host.made.snapshot.sounds).toHaveLength(1)
    expect(host.made.sound(FIRST)!.generated).toMatchObject({ kind: 'oneshot', degree: 3 })
    expect(host.made.sound(FIRST)!.generated!.seed).not.toBe(sound.generated!.seed)
    expect(hook.result.current.controls.error).toBeNull()
  })

  it('says why when a sound could not be made, and is ready for the next', async () => {
    const { host, hook } = mount()
    act(() => hook.result.current.controls.onAnother({ id: FIRST + 9, name: 'Gone', url: madeSoundUrl(FIRST + 9) }))
    await waitFor(() => expect(hook.result.current.controls.busy).toBeNull())
    expect(hook.result.current.controls.error).toContain('is not a made sound')
    act(() => hook.result.current.controls.onGenerate('oneshot', null))
    await waitFor(() => expect(hook.result.current.controls.busy).toBeNull())
    expect(hook.result.current.controls.error).toBeNull()
    expect(host.made.snapshot.sounds).toHaveLength(1)
  })

  it('renders again a factory sound that finished loading after the key had moved on', async () => {
    const { host, engine } = await createAudioTestHost()
    try {
      const hook = renderHook(({ lock }) => useGenerate(lock, host.made.snapshot.sounds, () => host), {
        initialProps: { lock: C_MAJOR },
      })
      act(() => host.arrangement.setKey(E_MINOR))
      hook.rerender({ lock: E_MINOR })
      // The page rendered it for C major while that change went by, and adopts it only now.
      const stale = await engine.adoptSample(LOW_DRONE.id, {
        sampleRate: 48_000,
        channels: [new Float32Array(4800).fill(0.1)],
      })
      act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, 0))
      await waitFor(() => expect(engine.sample(LOW_DRONE.id)?.durationSec).toBe(LOW_DRONE.sound.durationSec), {
        timeout: 10_000,
      })
      expect(engine.sample(LOW_DRONE.id)).not.toBe(stale)

      // One rendered where the key is has nothing more to do.
      const settled = engine.sample(LOW_DRONE.id)
      act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, hook.result.current.shift()))
      await act(async () => {
        await new Promise((done) => setTimeout(done, 50))
      })
      expect(engine.sample(LOW_DRONE.id)).toBe(settled)
    } finally {
      await engine.close()
    }
  })

  it('has a factory sound that follows the key rendered where the page says, and renders it itself where the page cannot', async () => {
    const { host, engine } = await createAudioTestHost()
    try {
      const elsewhere = { sampleRate: 48_000, channels: [new Float32Array(2400).fill(0.2)] }
      const renderer = vi.fn<FactoryRenderer>(async () => elsewhere)
      const hook = renderHook(({ lock }) => useGenerate(lock, host.made.snapshot.sounds, () => host, renderer), {
        initialProps: { lock: C_MAJOR },
      })
      await engine.adoptSample(LOW_DRONE.id, { sampleRate: 48_000, channels: [new Float32Array(4800).fill(0.1)] })
      act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, 0))
      expect(hook.result.current.renderedShift(LOW_DRONE.id)).toBe(0)

      act(() => host.arrangement.setKey(E_MINOR))
      hook.rerender({ lock: E_MINOR })
      const shift = hook.result.current.shift()
      await waitFor(() => expect(engine.sample(LOW_DRONE.id)?.durationSec).toBe(0.05))
      // Asked for once, in the key of now: the render started ahead is the one that is adopted.
      expect(renderer.mock.calls.map(([sound, at]) => [sound.id, at])).toEqual([[LOW_DRONE.sound.id, shift]])
      expect(hook.result.current.renderedShift(LOW_DRONE.id)).toBe(shift)

      // Audio that cannot be rendered elsewhere (no workers yet) is rendered here as before.
      renderer.mockImplementation(() => null)
      act(() => host.arrangement.setKey(C_MAJOR))
      hook.rerender({ lock: C_MAJOR })
      await waitFor(() => expect(engine.sample(LOW_DRONE.id)?.durationSec).toBe(LOW_DRONE.sound.durationSec), {
        timeout: 10_000,
      })
    } finally {
      await engine.close()
    }
  })

  it('stops waiting for the renders of a key the piece has already left', async () => {
    const { host, engine } = await createAudioTestHost()
    try {
      const asks: Array<{ shift: number; signal: AbortSignal; land: () => void }> = []
      const renderer: FactoryRenderer = (_sound, shift, signal) =>
        new Promise((resolve, reject) => {
          asks.push({
            shift,
            signal,
            land: () => resolve({ sampleRate: 48_000, channels: [new Float32Array(2400).fill(0.2)] }),
          })
          signal.addEventListener('abort', () => reject(signal.reason), { once: true })
        })
      const hook = renderHook(({ lock }) => useGenerate(lock, host.made.snapshot.sounds, () => host, renderer), {
        initialProps: { lock: C_MAJOR },
      })
      await engine.adoptSample(LOW_DRONE.id, { sampleRate: 48_000, channels: [new Float32Array(4800).fill(0.1)] })
      act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, 0))

      act(() => host.arrangement.setKey(E_MINOR))
      hook.rerender({ lock: E_MINOR })
      await waitFor(() => expect(asks).toHaveLength(1))
      const inE = asks[0].shift
      expect(asks[0].signal.aborted).toBe(false)

      // The key moves again while that one renders: it is left at once, and the new key asked for.
      const D_MAJOR: ScaleLock = { root: 2, scale: 'major' }
      act(() => host.arrangement.setKey(D_MAJOR))
      hook.rerender({ lock: D_MAJOR })
      expect(asks[0].signal.aborted).toBe(true)
      await waitFor(() => expect(asks).toHaveLength(2))
      expect(asks[1].shift).not.toBe(inE)
      expect(asks[1].shift).toBe(hook.result.current.shift())
      asks[1].land()
      await waitFor(() => expect(hook.result.current.renderedShift(LOW_DRONE.id)).toBe(asks[1].shift))
      expect(engine.sample(LOW_DRONE.id)?.durationSec).toBe(0.05)
    } finally {
      await engine.close()
    }
  })

  it('brings the generated sounds and the names of factory strokes along when the key changes', async () => {
    const { host, hook, setKey } = mount()
    act(() => hook.result.current.controls.onGenerate('oneshot', 0))
    await waitFor(() => expect(hook.result.current.controls.busy).toBeNull())
    const bell = host.made.sound(FIRST)!
    await act(async () => {
      const painted = await runTool(
        host,
        'add_strokes',
        { strokes: [{ soundId: LOW_DRONE.id, startSec: 0 }, { soundId: FIRST, startSec: 4 }] },
        'script',
      )
      expect(painted.ok).toBe(true)
    })
    expect(host.arrangement.strokes.map((stroke) => stroke.name)).toEqual(['Low drone D', bell.name])

    setKey(E_MINOR)
    await waitFor(() => expect(host.made.sound(FIRST)!.generated!.key).toEqual({ root: 4, mode: 'minor' }))
    await waitFor(() =>
      expect(host.arrangement.strokes.map((stroke) => stroke.name)).toEqual([
        'Low drone A',
        bell.name.replace(/ C$/, ' E'),
      ]),
    )

    // Undo of the key change is a key change like any other: everything goes back with it.
    act(() => host.arrangement.undo())
    hook.rerender({ lock: host.arrangement.snapshot.key })
    await waitFor(() =>
      expect(host.arrangement.strokes.map((stroke) => stroke.name)).toEqual(['Low drone D', bell.name]),
    )
    expect(host.made.sound(FIRST)).toEqual(bell)
  })
})
