// @vitest-environment jsdom
//
// Generating sounds from the browser pane and the key of the piece in the
// header: the Generate row under the Factory and Made tabs, Another on a
// generated row, the header's Key fields and its tuning, the factory sounds listed in the
// key, and the hook that has generated and factory sounds follow the key,
// and the factory sounds that keep time follow the tempo.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, renderHook, screen, waitFor, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { KEY_TUNINGS, KEY_TUNING_LABELS, KEY_TUNING_NOTES, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { findInfo } from '@kieranklaassen/live-mix/react'

import { runTool } from '@/agent/run'
import { createTestHost } from '@/agent/testing'
import { createAudioTestHost } from '@/agent/testing-engine'
import { PRESETS } from '@/audio/factory'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { soundTuned, tuningsOf, type OwnTuning } from '@/audio/own-tuning'
import type { ScaleLock } from '@/audio/play-tools'
import { renderJobKey, soundJob } from '@/audio/render-jobs'
import { FACTORY_SAMPLE_ITEMS, factorySampleItems } from '@/pages/live/factory-browser'
import KeyControl from '@/pages/live/key-control'
import SampleBrowser, {
  emptyMadeHint,
  type FactorySampleItem,
  type GenerateControls,
} from '@/pages/live/sample-browser'
import { FOLLOWED_WAIT_MS, TEMPO_SETTLE_MS, useGenerate, type FactoryRenderer } from '@/pages/live/use-generate'

import { undescribedControls } from './info-coverage'
import { pieceTuningChoice } from './tuning-choice'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const FIRST = MADE_SAMPLE_ID_BASE
const C_MAJOR: ScaleLock = { root: 0, scale: 'major' }
const E_MINOR: ScaleLock = { root: 4, scale: 'minor' }

describe('KeyControl', () => {
  const select = (testId: string) => screen.getByTestId(testId) as HTMLSelectElement

  it('shows the key of the piece and sets its root and its scale, each leaving the other', () => {
    const onScaleChange = vi.fn()
    const { container } = render(<KeyControl scale={E_MINOR} onScaleChange={onScaleChange} tuning={pieceTuningChoice()} />)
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

  it('picks the tuning of the piece after the scale, from all there are, and says what one hears in the one picked', () => {
    const onPick = vi.fn()
    const props = { scale: E_MINOR, onScaleChange: vi.fn() }
    const choice = (tuning: KeyTuningId, root: number | null = null) => pieceTuningChoice(tuning, { root, scale: E_MINOR, onPick })
    const { container, rerender } = render(<KeyControl {...props} tuning={choice('equal')} />)
    const cell = screen.getByTestId('master-key-tuning')
    const text = () => findInfo(cell, container)?.entry.text ?? ''
    // In a group of its own after the scale's: it goes behind the bar's More before the key does.
    expect(select('master-key-scale').compareDocumentPosition(cell) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(cell.closest('[data-rank]')).not.toBe(select('master-key-scale').closest('[data-rank]'))
    expect(cell.textContent).toContain('Equal')
    expect(findInfo(cell, container)?.entry.title).toBe('Tuning')
    expect(text()).toContain(KEY_TUNING_NOTES.equal.about)
    expect(undescribedControls(container)).toEqual([])

    fireEvent.click(cell)
    const list = screen.getByTestId('master-key-tuning-list')
    const listed = [...list.querySelectorAll('[role="option"] .al-pick__name')].map((name) => name.textContent)
    expect([...listed].sort()).toEqual(KEY_TUNINGS.map((id) => KEY_TUNING_LABELS[id]).sort())
    expect(undescribedControls(document.body)).toEqual([])
    fireEvent.doubleClick(screen.getByTestId('master-key-tuning-row-just'))
    expect(onPick).toHaveBeenLastCalledWith({ tuning: 'just', root: null })
    fireEvent.click(cell)
    fireEvent.doubleClick(screen.getByTestId('master-key-tuning-row-slendro'))
    expect(onPick).toHaveBeenLastCalledWith({ tuning: 'slendro', root: null })

    // The page hands the pick back: the cell and what its entry says follow it.
    rerender(<KeyControl {...props} tuning={choice('by-ear')} />)
    expect(cell.textContent).toContain('By ear')
    expect(text()).toContain(KEY_TUNING_NOTES['by-ear'].about)
    rerender(<KeyControl {...props} tuning={choice('pelog', 2)} />)
    expect(cell.textContent).toContain('Pelog on D')
    expect(undescribedControls(container)).toEqual([])
  })

  it('has the name that shows behind each list, which makes the list as wide as it, so its arrow stands beside its name and not beside the next', () => {
    const props = { onScaleChange: vi.fn() }
    const behind = (testId: string) => {
      const name = select(testId).previousElementSibling!
      // It is for the eye's room alone: the list itself says what is chosen.
      expect(name.getAttribute('aria-hidden')).toBe('true')
      return name.textContent
    }
    const letters = () => ['master-key-root', 'master-key-scale'].map(behind)
    const { rerender } = render(<KeyControl {...props} scale={E_MINOR} tuning={pieceTuningChoice()} />)
    expect(letters()).toEqual(['E', 'Minor'])
    rerender(<KeyControl {...props} scale={{ root: 4, scale: 'major-pentatonic' }} tuning={pieceTuningChoice('pythagorean')} />)
    expect(letters()).toEqual(['E', 'Major pentatonic'])
    // The tuning opens a list of its own and is as wide as its name by itself.
    expect(screen.getByTestId('master-key-tuning').textContent).toBe('Pythagorean')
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

describe('the factory sounds at the tempo of the piece', () => {
  // Found by what they are: the bank's sounds that keep time are still being written.
  const TIMED = FACTORY_SAMPLES.filter((sample) => sample.sound.bpm !== undefined)
  const home = (id: number) => FACTORY_SAMPLE_ITEMS.find((item) => item.id === id)!

  it('are the bank as written where no tempo is said, and each sound that keeps time as written at its own tempo', () => {
    expect(TIMED.length).toBeGreaterThan(0)
    // Nothing is timed: the list is the one that was made when the page opened, not a copy of it.
    expect(factorySampleItems(0, undefined)).toBe(FACTORY_SAMPLE_ITEMS)
    expect(factorySampleItems(0, Number.NaN)).toBe(FACTORY_SAMPLE_ITEMS)
    for (const written of new Set(TIMED.map((sample) => sample.sound.bpm!))) {
      const items = factorySampleItems(0, written)
      for (const sample of TIMED.filter((each) => each.sound.bpm === written)) {
        expect(items.find((item) => item.id === sample.id), sample.sound.id).toEqual(home(sample.id))
      }
    }
  })

  it('list a sound that keeps time as long as it is at that tempo, which is as many beats as it is written, and every other as before', () => {
    for (const bpm of [60, 90, 174]) {
      const items = factorySampleItems(0, bpm)
      expect(items.map((item) => item.id)).toEqual(FACTORY_SAMPLE_ITEMS.map((item) => item.id))
      for (const { id, sound } of FACTORY_SAMPLES) {
        const listed = items.find((item) => item.id === id)!
        if (sound.bpm === undefined || sound.bpm === bpm) {
          expect(listed, sound.id).toEqual(home(id))
          continue
        }
        const beats = (sound.durationSec * sound.bpm) / 60
        expect((listed.durationSec! * bpm) / 60, `${sound.id} at ${bpm}`).toBeCloseTo(beats, 9)
        expect(listed.durationSec, `${sound.id} at ${bpm}`).not.toBe(sound.durationSec)
        // Its length is all the tempo changes: it is the same sound to the list, under the same name.
        expect({ ...listed, durationSec: sound.durationSec }, sound.id).toEqual(home(id))
      }
    }
  })

  it('list it where the key puts it and as long as the tempo makes it, when the piece is in another key too', () => {
    const [timed] = TIMED
    const bpm = timed.sound.bpm! / 2
    const both = factorySampleItems(-5, bpm)
    const inKey = factorySampleItems(-5)
    const atTempo = factorySampleItems(0, bpm)
    expect(both.map((item) => ({ ...item, durationSec: 0 }))).toEqual(inKey.map((item) => ({ ...item, durationSec: 0 })))
    expect(both.map((item) => item.durationSec)).toEqual(atTempo.map((item) => item.durationSec))
    expect(both.find((item) => item.id === timed.id)!.durationSec).toBeCloseTo(2 * timed.sound.durationSec, 9)
    // The key alone moves no length.
    expect(inKey.map((item) => item.durationSec)).toEqual(FACTORY_SAMPLE_ITEMS.map((item) => item.durationSec))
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
      enabled: true,
      playingSampleId: null,
      onPlay: vi.fn(),
      onStop: vi.fn(),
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
    expect(screen.getByTestId('generate').textContent).toContain('a new one in C major, the key of the piece')
    expect(['drone', 'pad', 'texture', 'oneshot', 'melodic'].map((kind) => cell(kind).textContent)).toEqual([
      'Drone',
      'Pad',
      'Texture',
      'One-shot',
      'Melodic',
    ])
    // The kinds under the row have the same words and narrow the list: a name says which of the two a button does.
    expect(cell('oneshot').getAttribute('aria-label')).toBe('Make: One-shot')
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
    expect(cell('drone').getAttribute('aria-busy')).toBe('false')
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

  describe('the tuning of the piece', () => {
    const A_MINOR: ScaleLock = { root: 9, scale: 'minor' }
    const loaded = () => ({ sampleRate: 48_000, channels: [new Float32Array(4800).fill(0.1)] })
    const rendered = () => ({ sampleRate: 48_000, channels: [new Float32Array(1200).fill(0.2)] })
    /** A moment of real time, for what should not happen to have had its chance. */
    const moment = () =>
      act(async () => {
        await new Promise((done) => setTimeout(done, 50))
      })

    async function mounted(renderer?: FactoryRenderer) {
      const { host, engine } = await createAudioTestHost()
      const page = () => host
      const hook = renderHook(
        ({ lock }) => useGenerate(lock, host.made.snapshot.sounds, page, renderer, undefined, tuningsOf(host.arrangement.score)),
        { initialProps: { lock: C_MAJOR } },
      )
      /** The piece goes to another key, or another tuning, as the header sets them. */
      const set = (lock: ScaleLock, tuning: KeyTuningId) => {
        act(() => {
          host.arrangement.setKey(lock)
          host.arrangement.setTuning(tuning)
        })
        hook.rerender({ lock })
      }
      return { host, engine, hook, set }
    }

    it('renders a loaded factory sound again in a tuning, on the root of the key, and under Equal under the name it had', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { engine, hook, set } = await mounted(renderer)
      try {
        await engine.adoptSample(LOW_DRONE.id, loaded())
        act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, 0))
        const equalKey = renderJobKey(soundJob(LOW_DRONE.sound, 0))
        const keyOf = ([sound, shift, , tempo, keyTuning]: Parameters<FactoryRenderer>) =>
          renderJobKey(soundJob(sound, shift, tempo, keyTuning))

        // C major to A minor under Equal: the bank is not moved, and nothing is rendered, as before tunings.
        set(A_MINOR, 'equal')
        await moment()
        expect(renderer).not.toHaveBeenCalled()

        // Just: the drone is rendered again, on A.
        set(A_MINOR, 'just')
        await waitFor(() => expect(hook.result.current.renderedTuning(LOW_DRONE.id)).toEqual({ tuning: 'just', root: 9 }))
        expect(renderer.mock.calls.map((call) => call[4])).toEqual([{ tuning: 'just', root: 9 }])
        expect(engine.sample(LOW_DRONE.id)?.durationSec).toBe(0.025)

        // A minor to C major under Just: the bank stays where it is and the root moves, so it is rendered again.
        set(C_MAJOR, 'just')
        await waitFor(() => expect(hook.result.current.renderedTuning(LOW_DRONE.id)).toEqual({ tuning: 'just', root: 0 }))
        expect(renderer).toHaveBeenCalledTimes(2)

        // Back to Equal: asked for under the key it had before, which the page's renders keep.
        set(C_MAJOR, 'equal')
        await waitFor(() => expect(renderer).toHaveBeenCalledTimes(3))
        expect(renderer.mock.calls[2][4]).toBeUndefined()
        expect(keyOf(renderer.mock.calls[2])).toBe(equalKey)
        await waitFor(() => expect(hook.result.current.renderedTuning(LOW_DRONE.id)).toBeUndefined())
      } finally {
        hook.unmount()
        await engine.close()
      }
    })

    it('renders one factory sound again when it is given a tuning of its own, and leaves the others where they are', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { host, engine, hook, set } = await mounted(renderer)
      const own = (sampleId: number, tuning: OwnTuning | null) => {
        act(() => host.arrangement.setOwnTuning(soundTuned(sampleId), tuning))
        hook.rerender({ lock: host.arrangement.snapshot.key })
      }
      const other = FACTORY_SAMPLES.find((sample) => sample.id !== LOW_DRONE.id && !sample.sound.kit && sample.sound.bpm === undefined)!
      try {
        set(C_MAJOR, 'equal')
        await engine.adoptSample(LOW_DRONE.id, loaded())
        await engine.adoptSample(other.id, loaded())
        act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, 0))
        act(() => hook.result.current.noteFactoryRender(other.id, 0))
        own(LOW_DRONE.id, { tuning: 'overtones' })
        await waitFor(() => expect(hook.result.current.renderedTuning(LOW_DRONE.id)).toEqual({ tuning: 'overtones', root: 0 }))
        expect(renderer.mock.calls.map(([sound, , , , keyTuning]) => [sound.id, keyTuning])).toEqual([
          [LOW_DRONE.sound.id, { tuning: 'overtones', root: 0 }],
        ])
        // The piece moves to another tuning: the other sound follows it and this one stays in its own.
        set(C_MAJOR, 'just')
        await waitFor(() => expect(hook.result.current.renderedTuning(other.id)).toEqual({ tuning: 'just', root: 0 }))
        await moment()
        expect(renderer).toHaveBeenCalledTimes(2)
        // Its own taken away, it is in the piece's.
        own(LOW_DRONE.id, null)
        await waitFor(() => expect(hook.result.current.renderedTuning(LOW_DRONE.id)).toEqual({ tuning: 'just', root: 0 }))
        // A root of its own moves it alone.
        own(LOW_DRONE.id, { tuning: 'just', root: 7 })
        await waitFor(() => expect(hook.result.current.renderedTuning(LOW_DRONE.id)).toEqual({ tuning: 'just', root: 7 }))
        expect(renderer).toHaveBeenCalledTimes(4)
      } finally {
        hook.unmount()
        await engine.close()
      }
    })

    it('renders again a factory sound that finished loading in the tuning before', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { engine, hook, set } = await mounted(renderer)
      try {
        set(C_MAJOR, 'just')
        await moment()
        // The page rendered it under Equal while that change went by, and adopts it only now.
        await engine.adoptSample(LOW_DRONE.id, loaded())
        act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, 0))
        await waitFor(() => expect(renderer).toHaveBeenCalledTimes(1))
        expect(renderer.mock.calls[0][4]).toEqual({ tuning: 'just', root: 0 })
        // One rendered in the tuning of now has nothing more to do.
        act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, 0, undefined, { tuning: 'just', root: 0 }))
        await moment()
        expect(renderer).toHaveBeenCalledTimes(1)
      } finally {
        hook.unmount()
        await engine.close()
      }
    })

    it('renders a made sound in use that nobody generated again when the tuning changes, and swaps it under its strokes', async () => {
      const { host, engine, hook, set } = await mounted()
      try {
        const id = host.made.claimSampleId()
        const recipe: MadeSound = {
          sampleId: id,
          name: 'Hand pad',
          kind: 'pad',
          description: '',
          patch: PRESETS[0],
          notes: [{ atSec: 0, durSec: 0.4, note: 64 }],
          source: null,
          durationSec: 0.5,
          skipSec: 0,
          loopCrossfadeSec: 0,
          fadeOutSec: 0.05,
          peakDb: -6,
        }
        act(() => host.made.saveSound(recipe))
        const kept = host.made.sound(id)!
        await engine.adoptSample(id, loaded())
        // Where the page renders it: off its thread, in the tuning it has then.
        const renderMade = vi.fn(async () => rendered())
        Object.assign(host, { renderMade })

        // A change of root under Equal moves no render of it.
        set(A_MINOR, 'equal')
        await moment()
        expect(renderMade).not.toHaveBeenCalled()

        set(A_MINOR, 'just')
        await waitFor(() => expect(engine.sample(id)?.durationSec).toBe(0.025))
        expect(renderMade).toHaveBeenCalledTimes(1)
        expect(renderMade.mock.calls[0]).toEqual([kept, undefined])

        // Where the page cannot render it elsewhere it is rendered here, in the tuning, and still swapped.
        Object.assign(host, { renderMade: undefined })
        set(C_MAJOR, 'just')
        await waitFor(() => expect(engine.sample(id)?.durationSec).toBe(0.5), { timeout: 10_000 })
      } finally {
        hook.unmount()
        await engine.close()
      }
    })

    it('renders again the made sounds a change of tuning swapped in, when the tuning goes back before they are all done', async () => {
      const { host, engine, hook, set } = await mounted()
      try {
        const made = (name: string): MadeSound => ({
          sampleId: host.made.claimSampleId(),
          name,
          kind: 'pad',
          description: '',
          patch: PRESETS[0],
          notes: [{ atSec: 0, durSec: 0.4, note: 64 }],
          source: null,
          durationSec: 0.5,
          skipSec: 0,
          loopCrossfadeSec: 0,
          fadeOutSec: 0.05,
          peakDb: -6,
        })
        const first = made('First pad')
        const second = made('Second pad')
        act(() => {
          host.made.saveSound(first)
          host.made.saveSound(second)
        })
        await engine.adoptSample(first.sampleId, loaded())
        await engine.adoptSample(second.sampleId, loaded())
        // The second sound's render in Just takes until the tuning has gone back to Equal.
        let finish = () => {}
        const held = new Promise<void>((done) => (finish = done))
        const lengths = [1200, 2400, 3600]
        const renderMade = vi.fn(async (recipe: MadeSound) => {
          const call = renderMade.mock.calls.length
          if (recipe.sampleId === second.sampleId && call === 2) await held
          return { sampleRate: 48_000, channels: [new Float32Array(lengths[call - 1]).fill(0.2)] }
        })
        Object.assign(host, { renderMade })

        set(C_MAJOR, 'just')
        await waitFor(() => expect(engine.sample(first.sampleId)?.durationSec).toBe(0.025))
        await waitFor(() => expect(renderMade).toHaveBeenCalledTimes(2))
        set(C_MAJOR, 'equal')
        finish()
        // The first, swapped in Just, is rendered in Equal again; the second never left it.
        await waitFor(() => expect(engine.sample(first.sampleId)?.durationSec).toBe(0.075))
        expect(renderMade.mock.calls.map(([recipe]) => recipe.sampleId)).toEqual([first.sampleId, second.sampleId, first.sampleId])
        expect(engine.sample(second.sampleId)?.durationSec).toBe(0.1)
      } finally {
        hook.unmount()
        await engine.close()
      }
    })

    it('renders a made sound again when it is given a tuning of its own, and not when it stays in its patch\'s', async () => {
      const { host, engine, hook, set } = await mounted()
      try {
        const id = host.made.claimSampleId()
        const recipe: MadeSound = {
          sampleId: id,
          name: 'Hand pad',
          kind: 'pad',
          description: '',
          patch: { ...PRESETS[0], tuning: 'blue' },
          notes: [{ atSec: 0, durSec: 0.4, note: 64 }],
          source: null,
          durationSec: 0.5,
          skipSec: 0,
          loopCrossfadeSec: 0,
          fadeOutSec: 0.05,
          peakDb: -6,
        }
        act(() => host.made.saveSound(recipe))
        await engine.adoptSample(id, loaded())
        const renderMade = vi.fn(async () => rendered())
        Object.assign(host, { renderMade })
        // Its patch says Blue, so the piece's tuning is nothing to it.
        set(C_MAJOR, 'just')
        await moment()
        expect(renderMade).not.toHaveBeenCalled()
        expect(host.soundTuning(id)).toMatchObject({ tuning: 'blue', root: 0 })
        // What the piece says for this sound goes before its patch.
        act(() => host.arrangement.setOwnTuning(soundTuned(id), { tuning: 'equal' }))
        hook.rerender({ lock: C_MAJOR })
        await waitFor(() => expect(renderMade).toHaveBeenCalledTimes(1))
        expect(host.soundTuning(id)).toMatchObject({ tuning: 'equal' })
      } finally {
        hook.unmount()
        await engine.close()
      }
    })

    it('leaves a made sound alone that the tuning does not change: effects alone', async () => {
      const { host, engine, hook, set } = await mounted()
      try {
        const id = host.made.claimSampleId()
        act(() =>
          host.made.saveSound({
            sampleId: id,
            name: 'Hand chain',
            kind: 'texture',
            description: '',
            patch: { ...PRESETS[0], instrument: undefined },
            notes: [],
            source: LOW_DRONE.id,
            durationSec: 0.5,
            skipSec: 0,
            loopCrossfadeSec: 0,
            fadeOutSec: 0.05,
            peakDb: -6,
          }),
        )
        await engine.adoptSample(id, loaded())
        const before = engine.sample(id)
        const renderMade = vi.fn(async () => rendered())
        Object.assign(host, { renderMade })
        set(C_MAJOR, 'just')
        await moment()
        expect(renderMade).not.toHaveBeenCalled()
        expect(engine.sample(id)).toBe(before)
      } finally {
        hook.unmount()
        await engine.close()
      }
    })
  })

  describe('the tempo of the piece', () => {
    // Found by what it is: the bank's sounds that keep time are still being written.
    const PULSE = FACTORY_SAMPLES.find((sample) => sample.sound.bpm !== undefined)!
    /** The tempo the pulse is written at, which is the tempo a new piece has. */
    const WRITTEN = PULSE.sound.bpm!
    const loaded = () => ({ sampleRate: 48_000, channels: [new Float32Array(4800).fill(0.1)] })
    const rendered = () => ({ sampleRate: 48_000, channels: [new Float32Array(2400).fill(0.2)] })

    /**
     * The hook on a page whose audio runs, with the pulse and the drone loaded
     * as the page loaded them at the tempo it opened at.
     */
    async function mounted(renderer?: FactoryRenderer) {
      const { host, engine } = await createAudioTestHost()
      // The page gives the hook one way to reach it for as long as it is up: the hook follows a change, not a render.
      const page = () => host
      const hook = renderHook(
        ({ bpm }) => useGenerate(C_MAJOR, host.made.snapshot.sounds, page, renderer, bpm),
        { initialProps: { bpm: host.arrangement.bpm } },
      )
      await engine.adoptSample(PULSE.id, loaded())
      await engine.adoptSample(LOW_DRONE.id, loaded())
      act(() => {
        hook.result.current.noteFactoryRender(PULSE.id, 0)
        hook.result.current.noteFactoryRender(LOW_DRONE.id, 0)
      })
      /**
       * The piece goes to another tempo, as the header's field, the agent or a
       * Link session sets it. From here the clock the tempo settles by is the
       * test's to move; only that one, so the engine and React run as they do.
       */
      const setTempo = (bpm: number) => {
        if (!vi.isFakeTimers()) vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
        act(() => void host.arrangement.setTempo(bpm))
        hook.rerender({ bpm: host.arrangement.bpm })
      }
      /**
       * That much time passes. With `last` the clock is the real one again from
       * then on, before anything the hook starts gets a turn: a render and the
       * engine taking it in wait on timers of their own.
       */
      const pass = async (ms: number, last = false) => {
        await act(async () => {
          vi.advanceTimersByTime(ms)
          if (last) vi.useRealTimers()
          for (let turn = 0; turn < 20; turn += 1) await Promise.resolve()
        })
      }
      /** A moment of real time, for what should not happen to have had its chance. */
      const moment = () =>
        act(async () => {
          await new Promise((done) => setTimeout(done, 50))
        })
      const close = async () => {
        vi.useRealTimers()
        hook.unmount()
        await engine.close()
      }
      return { host, engine, hook, setTempo, pass, moment, close }
    }

    afterEach(() => {
      vi.useRealTimers()
    })

    it('is followed at once by a loaded sound that keeps time, when the tempo had stood still', async () => {
      expect(LOW_DRONE.sound.bpm).toBeUndefined()
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { engine, hook, setTempo, pass, close } = await mounted(renderer)
      try {
        expect(hook.result.current.tempo).toBe(WRITTEN)
        // Rendered at the tempo it is written at, its job named no tempo.
        expect(hook.result.current.renderedTempo(PULSE.id)).toBeUndefined()
        const droneBefore = engine.sample(LOW_DRONE.id)

        // One typed into Find, one the agent set, the tempo of a piece just opened: nothing is waited for.
        setTempo(90)
        expect(hook.result.current.tempo).toBe(90)
        await pass(0, true)
        await waitFor(() => expect(engine.sample(PULSE.id)?.durationSec).toBe(0.05))
        // Asked for once, at the tempo of now and in the key of now, and swapped under its strokes.
        expect(renderer.mock.calls.map(([sound, shift, , bpm]) => [sound.id, shift, bpm])).toEqual([
          [PULSE.sound.id, 0, 90],
        ])
        expect(hook.result.current.renderedTempo(PULSE.id)).toBe(90)
        expect(hook.result.current.renderedShift(PULSE.id)).toBe(0)
        // The drone has no beat to it: it is the same sound at 90, and is left as it is.
        expect(engine.sample(LOW_DRONE.id)).toBe(droneBefore)
        expect(hook.result.current.renderedTempo(LOW_DRONE.id)).toBeUndefined()
      } finally {
        await close()
      }
    })

    it('waits three tenths of a second', () => {
      // Long enough for a tempo dragged in a Link session to stop, short enough not to be heard as a wait.
      expect(TEMPO_SETTLE_MS).toBe(300)
    })

    it('renders at the first and at the last of a run of tempos a few milliseconds apart, and at none between', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { engine, hook, setTempo, pass, close } = await mounted(renderer)
      try {
        // A tempo dragged in a Link session: a value every twenty milliseconds, for longer than the wait.
        for (let step = 1; step <= 25; step += 1) {
          setTempo(WRITTEN - step)
          await pass(20)
          // The first is taken at once; while it keeps moving the rest are waited out.
          expect(hook.result.current.tempo).toBe(WRITTEN - 1)
        }
        await pass(TEMPO_SETTLE_MS - 21)
        expect(hook.result.current.tempo).toBe(WRITTEN - 1)
        await pass(1, true)
        expect(hook.result.current.tempo).toBe(WRITTEN - 25)
        await waitFor(() => expect(hook.result.current.renderedTempo(PULSE.id)).toBe(WRITTEN - 25))
        expect(engine.sample(PULSE.id)?.durationSec).toBe(0.05)
        expect(renderer.mock.calls.map(([sound, , , bpm]) => [sound.id, bpm])).toEqual([
          [PULSE.sound.id, WRITTEN - 1],
          [PULSE.sound.id, WRITTEN - 25],
        ])
      } finally {
        await close()
      }
    })

    it('comes back with a tempo that came back to where it stood before the wait was over', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { hook, setTempo, pass, close } = await mounted(renderer)
      try {
        setTempo(90)
        await pass(100)
        // The move back is one of a run: it is taken once the tempo has stood still.
        setTempo(WRITTEN)
        expect(hook.result.current.tempo).toBe(90)
        await pass(TEMPO_SETTLE_MS, true)
        expect(hook.result.current.tempo).toBe(WRITTEN)
        // The pulse went to 90 with the first move, so it is rendered again where the piece now is.
        await waitFor(() =>
          expect(renderer.mock.calls.map(([sound, , , bpm]) => [sound.id, bpm])).toEqual([
            [PULSE.sound.id, 90],
            [PULSE.sound.id, WRITTEN],
          ]),
        )
        await waitFor(() => expect(hook.result.current.renderedTempo(PULSE.id)).toBeUndefined())
      } finally {
        await close()
      }
    })

    it('does not render a sound with no beat to it again when only the tempo moved', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { engine, hook, setTempo, pass, moment, close } = await mounted(renderer)
      try {
        // Only the drone is loaded: nothing on the page keeps time.
        engine.forgetSample(PULSE.id)
        const droneBefore = engine.sample(LOW_DRONE.id)
        setTempo(90)
        await pass(TEMPO_SETTLE_MS, true)
        await moment()
        expect(hook.result.current.tempo).toBe(90)
        expect(renderer).not.toHaveBeenCalled()
        expect(engine.sample(LOW_DRONE.id)).toBe(droneBefore)
        expect(hook.result.current.renderedShift(LOW_DRONE.id)).toBe(0)
      } finally {
        await close()
      }
    })

    it('says no tempo for the render at the tempo the sound is written at, when the piece comes back to it', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { engine, hook, setTempo, pass, close } = await mounted(renderer)
      try {
        setTempo(90)
        await pass(TEMPO_SETTLE_MS, true)
        await waitFor(() => expect(hook.result.current.renderedTempo(PULSE.id)).toBe(90))
        renderer.mockImplementation(async () => loaded())
        setTempo(WRITTEN)
        await pass(TEMPO_SETTLE_MS, true)
        await waitFor(() => expect(engine.sample(PULSE.id)?.durationSec).toBe(0.1))
        expect(renderer.mock.calls.map(([sound, , , bpm]) => [sound.id, bpm])).toEqual([
          [PULSE.sound.id, 90],
          [PULSE.sound.id, WRITTEN],
        ])
        // As the loader's job names it (render-jobs.ts): nothing, at the tempo the sound is written at.
        expect(hook.result.current.renderedTempo(PULSE.id)).toBeUndefined()
      } finally {
        await close()
      }
    })

    it('renders the sound itself, at the tempo, where the page cannot render it elsewhere', async () => {
      const { engine, hook, setTempo, pass, close } = await mounted(() => null)
      try {
        setTempo(WRITTEN / 2)
        await pass(TEMPO_SETTLE_MS, true)
        // As many beats long as it was: twice the seconds at half the tempo.
        await waitFor(
          () => expect(engine.sample(PULSE.id)?.durationSec).toBeCloseTo(2 * PULSE.sound.durationSec, 2),
          { timeout: 10_000 },
        )
        expect(hook.result.current.renderedTempo(PULSE.id)).toBe(WRITTEN / 2)
      } finally {
        await close()
      }
    })

    it('renders again a sound that keeps time that finished loading after the tempo had moved on', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { engine, hook, setTempo, pass, moment, close } = await mounted(renderer)
      try {
        engine.forgetSample(PULSE.id)
        setTempo(90)
        await pass(TEMPO_SETTLE_MS, true)
        await moment()
        // It was not loaded when the change was followed, so nothing was rendered for it then.
        expect(renderer).not.toHaveBeenCalled()
        // The page rendered it at the tempo before while that change went by, and adopts it only now.
        const stale = await engine.adoptSample(PULSE.id, loaded())
        act(() => hook.result.current.noteFactoryRender(PULSE.id, 0))
        await waitFor(() => expect(engine.sample(PULSE.id)?.durationSec).toBe(0.05))
        expect(engine.sample(PULSE.id)).not.toBe(stale)
        expect(renderer.mock.calls.map(([sound, , , bpm]) => [sound.id, bpm])).toEqual([[PULSE.sound.id, 90]])

      } finally {
        await close()
      }
    })

    it('has nothing more to do for a sound rendered where the tempo is, nor for one with no beat to it', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { host, engine, hook, setTempo, pass, moment, close } = await mounted(renderer)
      try {
        engine.forgetSample(PULSE.id)
        setTempo(90)
        await pass(TEMPO_SETTLE_MS, true)
        await moment()
        // Following a change names every factory stroke again: none of that happens for a sound that is where it should be.
        const renamed = vi.spyOn(host.arrangement, 'soundRenamed')
        const settled = await engine.adoptSample(PULSE.id, rendered())
        act(() => hook.result.current.noteFactoryRender(PULSE.id, 0, 90))
        // The drone's job names no tempo at any tempo of the piece (render-jobs.ts).
        act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, 0))
        await moment()
        expect(renamed).not.toHaveBeenCalled()
        expect(renderer).not.toHaveBeenCalled()
        expect(engine.sample(PULSE.id)).toBe(settled)
        // What the page said is kept as it said it: the loader names the audio in the engine by it (sample-loader.ts).
        expect(hook.result.current.renderedTempo(PULSE.id)).toBe(90)
        expect(hook.result.current.renderedShift(PULSE.id)).toBe(0)
        expect(hook.result.current.renderedTempo(LOW_DRONE.id)).toBeUndefined()
      } finally {
        await close()
      }
    })

    it('stops waiting for the renders of a tempo the piece has already left, and does not take one that lands late', async () => {
      const asks: Array<{ bpm: number; signal: AbortSignal; land: (frames: number) => void }> = []
      const renderer: FactoryRenderer = (_sound, _shift, signal, bpm) =>
        new Promise((resolve) => {
          // This one is past stopping (a worker has it): it lands whatever the signal says.
          asks.push({
            bpm,
            signal,
            land: (frames) => resolve({ sampleRate: 48_000, channels: [new Float32Array(frames).fill(0.2)] }),
          })
        })
      const { engine, hook, setTempo, pass, moment, close } = await mounted(renderer)
      try {
        const pulseBefore = engine.sample(PULSE.id)
        setTempo(90)
        await pass(TEMPO_SETTLE_MS, true)
        await waitFor(() => expect(asks).toHaveLength(1))
        expect(asks[0].bpm).toBe(90)
        expect(asks[0].signal.aborted).toBe(false)

        // The tempo moves again while that one renders: it is left at once.
        setTempo(100)
        await pass(TEMPO_SETTLE_MS, true)
        expect(asks[0].signal.aborted).toBe(true)
        // It lands all the same, for a tempo the piece has left: the engine is not given it.
        asks[0].land(2400)
        await waitFor(() => expect(asks).toHaveLength(2))
        await moment()
        expect(engine.sample(PULSE.id)).toBe(pulseBefore)
        expect(asks[1].bpm).toBe(100)
        asks[1].land(1200)
        await waitFor(() => expect(hook.result.current.renderedTempo(PULSE.id)).toBe(100))
        expect(engine.sample(PULSE.id)?.durationSec).toBe(0.025)
      } finally {
        await close()
      }
    })

    it('lists a sound that keeps time as long as it is at the tempo the piece has, and a sound with no beat to it as it was', async () => {
      const renderer = vi.fn<FactoryRenderer>(async () => rendered())
      const { hook, setTempo, pass, close } = await mounted(renderer)
      try {
        const listed = (id: number) => hook.result.current.bankItems.find((item) => item.id === id)!
        const droneBefore = listed(LOW_DRONE.id)
        expect(listed(PULSE.id).durationSec).toBe(PULSE.sound.durationSec)

        // As many beats long as it was: twice the seconds at half the tempo.
        setTempo(WRITTEN / 2)
        expect(listed(PULSE.id).durationSec).toBeCloseTo(2 * PULSE.sound.durationSec, 9)
        expect(listed(PULSE.id)).toMatchObject({ id: PULSE.id, name: PULSE.name, url: PULSE.url })
        expect(listed(LOW_DRONE.id)).toEqual(droneBefore)
        // The whole list the browser shows starts with the bank's, and has it so too.
        expect(hook.result.current.factoryItems.find((item) => item.id === PULSE.id)).toEqual(listed(PULSE.id))

        // A stroke painted now is as long as the sound is about to be: the list goes by the tempo the piece has,
        // not by the one its sounds were last rendered at, which waits for the tempo to stand still.
        await pass(100)
        setTempo(WRITTEN / 1.5)
        expect(hook.result.current.tempo).toBe(WRITTEN / 2)
        expect(listed(PULSE.id).durationSec).toBeCloseTo(1.5 * PULSE.sound.durationSec, 9)
        expect(listed(LOW_DRONE.id)).toEqual(droneBefore)

        // Back at the tempo it is written at, it is listed as the bank has it.
        await pass(TEMPO_SETTLE_MS, true)
        setTempo(WRITTEN)
        expect(listed(PULSE.id).durationSec).toBe(PULSE.sound.durationSec)
        await pass(TEMPO_SETTLE_MS, true)
      } finally {
        await close()
      }
    })

    describe('and the wait for it to have been followed', () => {
      interface Ask {
        sound: string
        bpm: number
        signal: AbortSignal
        land: (frames: number) => void
      }
      /** Renders that land when the test says so, or never. */
      function slowly() {
        const asks: Ask[] = []
        const renderer: FactoryRenderer = (sound, _shift, signal, bpm) =>
          new Promise((resolve) => {
            asks.push({
              sound: sound.id,
              bpm,
              signal,
              land: (frames) => resolve({ sampleRate: 48_000, channels: [new Float32Array(frames).fill(0.2)] }),
            })
          })
        return { asks, renderer }
      }
      /** Whether a wait is over, read without waiting for it. */
      function watched(waiting: Promise<void>) {
        const watch = { over: false }
        void waiting.then(() => {
          watch.over = true
        })
        return watch
      }

      it('waits five seconds at most', () => {
        // Longer than a tempo is dragged without a pause, shorter than anyone waits for an export to begin.
        expect(FOLLOWED_WAIT_MS).toBe(5000)
      })

      it('is over at once where nothing is behind', async () => {
        const renderer = vi.fn<FactoryRenderer>(async () => rendered())
        const { hook, pass, close } = await mounted(renderer)
        try {
          vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout'] })
          const watch = watched(hook.result.current.followed())
          // No time at all has to pass: nothing settles, and nothing renders.
          await pass(0)
          expect(watch.over).toBe(true)
          expect(renderer).not.toHaveBeenCalled()
        } finally {
          await close()
        }
      })

      it('is over only once the loaded sound that keeps time has been swapped for the one at the new tempo', async () => {
        const { asks, renderer } = slowly()
        const { engine, hook, setTempo, pass, moment, close } = await mounted(renderer)
        try {
          const pulseBefore = engine.sample(PULSE.id)
          setTempo(90)
          const wait = hook.result.current.followed()
          const watch = watched(wait)
          await pass(0, true)
          await waitFor(() => expect(asks).toHaveLength(1))
          expect(asks[0].bpm).toBe(90)
          await moment()
          // The render is still on its way: what an export would read now is the pulse of the tempo before.
          expect(engine.sample(PULSE.id)).toBe(pulseBefore)
          expect(watch.over).toBe(false)

          asks[0].land(2400)
          await act(async () => {
            await wait
          })
          // Under its strokes by the time the wait is over, not a moment after.
          expect(engine.sample(PULSE.id)?.durationSec).toBe(0.05)
          expect(hook.result.current.renderedTempo(PULSE.id)).toBe(90)
        } finally {
          await close()
        }
      })

      it('waits for a change that joined the line while it waited, too', async () => {
        const { asks, renderer } = slowly()
        const { engine, hook, setTempo, pass, moment, close } = await mounted(renderer)
        try {
          setTempo(90)
          const wait = hook.result.current.followed()
          const watch = watched(wait)
          await pass(0, true)
          await waitFor(() => expect(asks).toHaveLength(1))
          // While the pulse renders, the page adopts a drone it rendered for another key: that is followed next in line.
          act(() => hook.result.current.noteFactoryRender(LOW_DRONE.id, 5))
          asks[0].land(2400)
          await waitFor(() => expect(asks).toHaveLength(2))
          expect(asks[1].sound).toBe(LOW_DRONE.sound.id)
          expect(hook.result.current.renderedTempo(PULSE.id)).toBe(90)
          await moment()
          // The first in line is done, and the piece is not yet as it should sound.
          expect(watch.over).toBe(false)
          asks[1].land(1200)
          await act(async () => {
            await wait
          })
          expect(engine.sample(LOW_DRONE.id)?.durationSec).toBe(0.025)
          expect(hook.result.current.renderedShift(LOW_DRONE.id)).toBe(0)
        } finally {
          await close()
        }
      })

      it('waits for a tempo that is still moving to stand still, and then for its renders', async () => {
        const { asks, renderer } = slowly()
        const { engine, hook, setTempo, pass, moment, close } = await mounted(renderer)
        try {
          // A run of two: the first is taken at once and rendered, the second is waited out.
          setTempo(90)
          for (let turn = 0; turn < 50 && asks.length === 0; turn += 1) await pass(1)
          expect(asks).toHaveLength(1)
          asks[0].land(2400)
          for (let turn = 0; turn < 50 && hook.result.current.renderedTempo(PULSE.id) !== 90; turn += 1) await pass(1)
          expect(hook.result.current.renderedTempo(PULSE.id)).toBe(90)
          setTempo(119)
          expect(hook.result.current.tempo).toBe(90)

          // Every render there is to wait for is in, and the piece is at a tempo no sound has been rendered at yet.
          const wait = hook.result.current.followed()
          const watch = watched(wait)
          await pass(TEMPO_SETTLE_MS - 1)
          expect(hook.result.current.tempo).toBe(90)
          expect(watch.over).toBe(false)
          expect(asks).toHaveLength(1)

          // It stands still: the tempo is taken up, and the wait goes on for the render at it.
          await pass(1)
          expect(hook.result.current.tempo).toBe(119)
          await pass(TEMPO_SETTLE_MS / 4, true)
          await waitFor(() => expect(asks).toHaveLength(2))
          expect(asks[1].bpm).toBe(119)
          await moment()
          expect(watch.over).toBe(false)
          asks[1].land(1200)
          await act(async () => {
            await wait
          })
          expect(engine.sample(PULSE.id)?.durationSec).toBe(0.025)
          expect(hook.result.current.renderedTempo(PULSE.id)).toBe(119)
        } finally {
          await close()
        }
      })

      it('gives up on a tempo that never stands still: a Link session dragged on and on', async () => {
        const renderer = vi.fn<FactoryRenderer>(async () => rendered())
        const { hook, setTempo, pass, close } = await mounted(renderer)
        try {
          // The clock the wait gives up by is the test's too.
          vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout', 'Date'] })
          setTempo(90)
          await pass(100)
          setTempo(91)
          const watch = watched(hook.result.current.followed())
          // A value every tenth of a second: never three tenths without one.
          const drag = async (steps: number) => {
            for (let step = 0; step < steps; step += 1) {
              await pass(100)
              setTempo(92 + (step % 2))
            }
          }
          await drag((FOLLOWED_WAIT_MS - 500) / 100)
          expect(watch.over).toBe(false)
          await drag(10)
          expect(watch.over).toBe(true)
          // The tempo the sounds are at is still the first of the run: the wait is over, the following is not.
          expect(hook.result.current.tempo).toBe(90)
        } finally {
          await close()
        }
      })

      it('gives up on a render that never ends, so an export or a tool that waits is not held for good', async () => {
        const { asks, renderer } = slowly()
        const { engine, hook, setTempo, pass, close } = await mounted(renderer)
        try {
          const pulseBefore = engine.sample(PULSE.id)
          // The clock the wait gives up by is the test's too.
          vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout', 'Date'] })
          setTempo(90)
          const wait = hook.result.current.followed()
          const watch = watched(wait)
          await pass(0)
          for (let turn = 0; turn < 50 && asks.length === 0; turn += 1) await pass(1)
          expect(asks).toHaveLength(1)
          await pass(FOLLOWED_WAIT_MS - 1000)
          expect(watch.over).toBe(false)
          await pass(1000)
          expect(watch.over).toBe(true)
          // Nothing was swapped: whoever waited goes on with the piece as it is.
          expect(engine.sample(PULSE.id)).toBe(pulseBefore)
        } finally {
          await close()
        }
      })
    })
  })
})
