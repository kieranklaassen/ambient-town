// @vitest-environment jsdom
//
// The browser's Presets and Chains lists, the Factory tab of its samples, and
// the hooks behind them: a click on a row loads, Play is heard first and
// loads nothing.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, renderHook, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { Patch, PlanarAudio } from '@kieranklaassen/live-mix'
import { FACTORY_CHAIN_CATEGORIES, FACTORY_PRESET_CATEGORIES } from '@kieranklaassen/live-mix/dsp'

import { CHAINS, PRESETS, SINE_PRESETS, instrumentName, type ChainPatch, type PresetPatch } from '@/audio/factory'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import type { ActiveSound, DeviceChannel } from '@/pages/live/device-strip'
import { ChainBrowser, FACTORY_SAMPLE_ITEMS, PresetBrowser } from '@/pages/live/factory-browser'
import PatchBrowser, { groupPatches, matchesPatch, type PatchRow } from '@/pages/live/patch-browser'
import SampleBrowser from '@/pages/live/sample-browser'
import { chainTargetKey, useFactory } from '@/pages/live/use-factory'
import { useFactoryPreview, type FactoryPreview } from '@/pages/live/use-factory-preview'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const patch = (id: string, category: string, name = id, description = `${name} described.`): Patch => ({
  id,
  name,
  category,
  description,
  effects: [],
})

const CATEGORIES = [
  { id: 'pad', label: 'Pads' },
  { id: 'keys', label: 'Keys' },
]

const ROWS: PatchRow<Patch>[] = [
  { patch: patch('felt', 'keys', 'Felt upright', 'A soft piano with the felt down.'), detail: 'Felt Piano' },
  { patch: patch('warm', 'pad', 'Warm pad'), detail: 'Ember' },
  { patch: patch('glass', 'pad', 'Glass pad'), detail: 'Wavetable' },
]

const IDLE_PREVIEW: FactoryPreview = {
  previewingId: null,
  renderingId: null,
  error: null,
  play: async () => {},
  stop: () => {},
}

describe('groupPatches and matchesPatch', () => {
  it('puts rows under their category in the bank\u2019s order and leaves empty ones out', () => {
    const groups = groupPatches(ROWS, [...CATEGORIES, { id: 'bell', label: 'Bells' }])
    expect(groups.map((group) => group.label)).toEqual(['Pads', 'Keys'])
    expect(groups[0].rows.map((row) => row.patch.id)).toEqual(['warm', 'glass'])
  })

  it('still lists a row whose category the bank does not name', () => {
    const groups = groupPatches([...ROWS, { patch: patch('odd', 'user') }], CATEGORIES)
    expect(groups.map((group) => group.label)).toEqual(['Pads', 'Keys', 'user'])
  })

  it('matches every word against the name, the detail, the category and the description', () => {
    const [felt, warm] = ROWS
    expect(matchesPatch(felt, 'Keys', '')).toBe(true)
    expect(matchesPatch(felt, 'Keys', 'FELT')).toBe(true)
    expect(matchesPatch(felt, 'Keys', 'keys piano')).toBe(true)
    expect(matchesPatch(felt, 'Keys', 'soft felt')).toBe(true)
    expect(matchesPatch(warm, 'Pads', 'ember')).toBe(true)
    expect(matchesPatch(warm, 'Pads', 'ember piano')).toBe(false)
  })
})

describe('PatchBrowser', () => {
  function setup(overrides: Partial<Parameters<typeof PatchBrowser<Patch>>[0]> = {}) {
    const onLoad = vi.fn()
    const onPreview = vi.fn()
    const onStopPreview = vi.fn()
    const view = render(
      <PatchBrowser
        noun="preset"
        rows={ROWS}
        categories={CATEGORIES}
        enabled
        loadedId={null}
        loadingId={null}
        previewingId={null}
        renderingId={null}
        onLoad={onLoad}
        onPreview={onPreview}
        onStopPreview={onStopPreview}
        loadHint="Click to load"
        {...overrides}
      />,
    )
    const row = (id: string) =>
      view.container.querySelector<HTMLElement>(`[data-patch-id="${id}"]`)!
    return { onLoad, onPreview, onStopPreview, row, ...view }
  }

  it('lists the rows by category with what each is played on', () => {
    const { row } = setup()
    expect(screen.getAllByRole('heading').map((heading) => heading.textContent)).toEqual([
      'Pads',
      'Keys',
    ])
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual([
      'warm',
      'glass',
      'felt',
    ])
    expect(row('felt').textContent).toContain('Felt upright')
    expect(row('felt').textContent).toContain('Felt Piano')
    expect(within(row('felt')).getByTestId('preset-load').title).toBe(
      'Click to load. A soft piano with the felt down.',
    )
  })

  it('loads on a click on the row and previews on Play, each its own gesture', () => {
    const { onLoad, onPreview, onStopPreview, row } = setup()
    fireEvent.click(within(row('glass')).getByTestId('preset-play'))
    expect(onPreview).toHaveBeenCalledWith(ROWS[2].patch)
    expect(onLoad).not.toHaveBeenCalled()

    fireEvent.click(within(row('glass')).getByTestId('preset-load'))
    expect(onLoad).toHaveBeenCalledWith(ROWS[2].patch)
    expect(onPreview).toHaveBeenCalledTimes(1)
    expect(onStopPreview).not.toHaveBeenCalled()
  })

  it('turns Play into Stop for the row that sounds or is still rendering', () => {
    const { onPreview, onStopPreview, row } = setup({ previewingId: 'warm', renderingId: 'felt' })
    const warmPlay = within(row('warm')).getByTestId('preset-play')
    expect(warmPlay.textContent).toBe('Stop')
    expect(warmPlay.getAttribute('aria-pressed')).toBe('true')
    expect(within(row('felt')).getByTestId('preset-play').textContent).toBe('\u2026')
    expect(within(row('glass')).getByTestId('preset-play').textContent).toBe('Play')

    fireEvent.click(warmPlay)
    fireEvent.click(within(row('felt')).getByTestId('preset-play'))
    expect(onStopPreview).toHaveBeenCalledTimes(2)
    expect(onPreview).not.toHaveBeenCalled()
  })

  it('marks the loaded row and holds the others while one loads', () => {
    const { row } = setup({ loadedId: 'warm', loadingId: 'glass' })
    expect(row('warm').getAttribute('aria-current')).toBe('true')
    expect(row('glass').getAttribute('aria-current')).toBeNull()
    for (const button of screen.getAllByTestId('preset-load')) {
      expect((button as HTMLButtonElement).disabled).toBe(true)
    }
    // A preview is still one click away while something loads.
    expect((within(row('felt')).getByTestId('preset-play') as HTMLButtonElement).disabled).toBe(false)
  })

  it('reads before audio starts but loads and plays nothing', () => {
    const { onLoad, onPreview, row } = setup({ enabled: false })
    expect(screen.getAllByTestId('preset-row')).toHaveLength(3)
    fireEvent.click(within(row('warm')).getByTestId('preset-load'))
    fireEvent.click(within(row('warm')).getByTestId('preset-play'))
    expect(onLoad).not.toHaveBeenCalled()
    expect(onPreview).not.toHaveBeenCalled()
  })

  it('keeps Play when there is nowhere to load to', () => {
    const { row } = setup({ canLoad: false })
    expect((within(row('warm')).getByTestId('preset-load') as HTMLButtonElement).disabled).toBe(true)
    expect((within(row('warm')).getByTestId('preset-play') as HTMLButtonElement).disabled).toBe(false)
  })

  it('filters the list and says when nothing matches', () => {
    setup({ error: 'It would not load' })
    expect(screen.getByTestId('patch-error').textContent).toBe('It would not load')
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'pad wavetable' } })
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['glass'])
    expect(screen.getAllByRole('heading').map((heading) => heading.textContent)).toEqual(['Pads'])
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'tuba' } })
    expect(screen.queryAllByTestId('preset-row')).toHaveLength(0)
    expect(screen.getByTestId('preset-list').textContent).toBe('No match.')
  })

  const MADE: PatchRow<Patch>[] = [
    { patch: patch('made-tape-pad', 'pad', 'Tape pad', 'A pad through worn tape.'), detail: 'Ember' },
    { patch: patch('made-night-bell', 'user', 'Night bell') },
  ]

  const headings = () => screen.getAllByRole('heading').map((heading) => heading.textContent)
  const rowIds = (list: HTMLElement = screen.getByTestId('preset-list')) =>
    within(list)
      .queryAllByTestId('preset-row')
      .map((item) => item.dataset.patchId)

  it('has no Made group until something has been made', () => {
    setup({ onDelete: vi.fn() })
    expect(screen.queryByTestId('preset-made')).toBeNull()
    expect(headings()).toEqual(['Pads', 'Keys'])
    expect(screen.queryAllByTestId('preset-delete')).toHaveLength(0)
  })

  it('lists what was made first, under Made, apart from the bank\u2019s categories', () => {
    setup({ made: MADE, onDelete: vi.fn() })
    expect(headings()).toEqual(['Made', 'Pads', 'Keys'])
    const made = screen.getByTestId('preset-made')
    expect(made.getAttribute('aria-label')).toBe('Made')
    // A made patch is listed once, under Made, whatever category it names.
    expect(rowIds(made)).toEqual(['made-tape-pad', 'made-night-bell'])
    expect(rowIds()).toEqual(['made-tape-pad', 'made-night-bell', 'warm', 'glass', 'felt'])
    expect(made.textContent).toContain('Tape pad')
    expect(made.textContent).toContain('Ember')
  })

  it('deletes a made row with its \u00d7, which the bank\u2019s rows do not have', () => {
    const onDelete = vi.fn()
    const { onLoad, onPreview, row } = setup({ made: MADE, onDelete })
    expect(screen.getAllByTestId('preset-delete')).toHaveLength(MADE.length)
    expect(within(row('warm')).queryByTestId('preset-delete')).toBeNull()

    const remove = within(row('made-night-bell')).getByTestId('preset-delete')
    expect(remove.getAttribute('aria-label')).toBe('Delete Night bell')
    expect(remove.title).toBe('Delete this preset')
    fireEvent.click(remove)
    expect(onDelete).toHaveBeenCalledTimes(1)
    expect(onDelete).toHaveBeenCalledWith(MADE[1].patch)
    // Deleting is its own gesture: nothing loads or sounds.
    expect(onLoad).not.toHaveBeenCalled()
    expect(onPreview).not.toHaveBeenCalled()
  })

  it('offers no \u00d7 where made rows cannot be deleted, and keeps it before audio starts', () => {
    const listed = setup({ made: MADE })
    expect(screen.getByTestId('preset-made')).toBeTruthy()
    expect(screen.queryAllByTestId('preset-delete')).toHaveLength(0)
    listed.unmount()

    const onDelete = vi.fn()
    const { row } = setup({ made: MADE, onDelete, enabled: false })
    expect((within(row('made-tape-pad')).getByTestId('preset-load') as HTMLButtonElement).disabled).toBe(true)
    fireEvent.click(within(row('made-tape-pad')).getByTestId('preset-delete'))
    expect(onDelete).toHaveBeenCalledWith(MADE[0].patch)
  })

  it('loads and previews a made row like any other, and marks it the same way', () => {
    const { onLoad, onPreview, row, rerender } = setup({ made: MADE, onDelete: vi.fn() })
    const made = row('made-tape-pad')
    expect(within(made).getByTestId('preset-load').title).toBe('Click to load. A pad through worn tape.')
    fireEvent.click(within(made).getByTestId('preset-play'))
    expect(onPreview).toHaveBeenCalledWith(MADE[0].patch)
    expect(onLoad).not.toHaveBeenCalled()
    fireEvent.click(within(made).getByTestId('preset-load'))
    expect(onLoad).toHaveBeenCalledWith(MADE[0].patch)
    expect(onPreview).toHaveBeenCalledTimes(1)

    const onStopPreview = vi.fn()
    rerender(
      <PatchBrowser
        noun="preset"
        rows={ROWS}
        made={MADE}
        categories={CATEGORIES}
        enabled
        loadedId="made-tape-pad"
        loadingId={null}
        previewingId="made-tape-pad"
        renderingId={null}
        onLoad={onLoad}
        onPreview={onPreview}
        onStopPreview={onStopPreview}
        loadHint="Click to load"
      />,
    )
    expect(row('made-tape-pad').getAttribute('aria-current')).toBe('true')
    const play = within(row('made-tape-pad')).getByTestId('preset-play')
    expect(play.textContent).toBe('Stop')
    fireEvent.click(play)
    expect(onStopPreview).toHaveBeenCalledTimes(1)
  })

  it('filters made rows with the rest, and finds them all by the word Made', () => {
    setup({ made: MADE, onDelete: vi.fn() })
    const filter = (value: string) =>
      fireEvent.change(screen.getByTestId('patch-filter'), { target: { value } })

    filter('made')
    expect(headings()).toEqual(['Made'])
    expect(rowIds()).toEqual(['made-tape-pad', 'made-night-bell'])
    filter('worn tape')
    expect(rowIds()).toEqual(['made-tape-pad'])
    // Nothing made matches: the group goes, as an empty category does.
    filter('glass')
    expect(screen.queryByTestId('preset-made')).toBeNull()
    expect(headings()).toEqual(['Pads'])
    filter('pad')
    expect(rowIds()).toEqual(['made-tape-pad', 'warm', 'glass'])
  })

  it('says there are none only when neither the bank nor Made has any', () => {
    const empty = setup({ rows: [] })
    expect(screen.getByTestId('preset-list').textContent).toBe('No presets.')
    empty.unmount()

    setup({ rows: [], made: MADE })
    expect(headings()).toEqual(['Made'])
    expect(rowIds()).toEqual(['made-tape-pad', 'made-night-bell'])
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'tuba' } })
    expect(screen.getByTestId('preset-list').textContent).toBe('No match.')
  })
})

describe('PresetBrowser and ChainBrowser', () => {
  it('lists every preset under a category the bank names, with its instrument', () => {
    const onLoad = vi.fn()
    const onPreview = vi.fn()
    const view = render(
      <PresetBrowser
        enabled
        loadedId={SINE_PRESETS[0].id}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={onLoad}
        onPreview={onPreview}
      />,
    )
    const rows = screen.getAllByTestId('preset-row')
    expect(rows).toHaveLength(PRESETS.length)
    const known = new Set(FACTORY_PRESET_CATEGORIES.map((category) => category.label))
    for (const heading of screen.getAllByRole('heading')) expect(known.has(heading.textContent!)).toBe(true)

    const sine = view.container.querySelector<HTMLElement>(`[data-patch-id="${SINE_PRESETS[0].id}"]`)!
    expect(sine.getAttribute('aria-current')).toBe('true')
    expect(sine.textContent).toContain('Sine')
    const library = PRESETS[SINE_PRESETS.length]
    const libraryRow = view.container.querySelector<HTMLElement>(`[data-patch-id="${library.id}"]`)!
    expect(libraryRow.textContent).toContain(instrumentName(library.instrument.deviceId))

    fireEvent.click(within(libraryRow).getByTestId('preset-load'))
    fireEvent.click(within(libraryRow).getByTestId('preset-play'))
    expect(onLoad).toHaveBeenCalledWith(library)
    expect(onPreview).toHaveBeenCalledWith(library)
  })

  function chains(sound: ActiveSound | null, channel: 'instrument' | 'sound' = 'instrument') {
    const onChannelChange = vi.fn()
    const onLoad = vi.fn()
    render(
      <ChainBrowser
        enabled
        channel={channel}
        onChannelChange={onChannelChange}
        sound={sound}
        loadedId={null}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={onLoad}
        onPreview={() => {}}
      />,
    )
    return { onChannelChange, onLoad }
  }

  it('lists every chain and names the channel it goes onto', () => {
    const { onChannelChange, onLoad } = chains({ sampleId: 7, name: 'Rain', colour: 2 })
    expect(screen.getAllByTestId('chain-row')).toHaveLength(CHAINS.length)
    const known = new Set(FACTORY_CHAIN_CATEGORIES.map((category) => category.label))
    for (const heading of screen.getAllByRole('heading')) expect(known.has(heading.textContent!)).toBe(true)

    const target = screen.getByTestId('chain-target') as HTMLSelectElement
    expect(target.value).toBe('instrument')
    expect(Array.from(target.options).map((option) => option.textContent)).toEqual([
      'Instrument',
      'Sound: Rain',
      'Input',
      'Master',
    ])
    fireEvent.change(target, { target: { value: 'master' } })
    expect(onChannelChange).toHaveBeenCalledWith('master')

    fireEvent.click(screen.getAllByTestId('chain-load')[0])
    expect(onLoad).toHaveBeenCalledTimes(1)
  })

  it('asks for a sound before a chain can go onto the Sound channel', () => {
    const { onLoad } = chains(null, 'sound')
    expect(screen.getByTestId('chain-needs-sound').textContent).toContain('Pick a sound first')
    const [load] = screen.getAllByTestId('chain-load') as HTMLButtonElement[]
    expect(load.disabled).toBe(true)
    fireEvent.click(load)
    expect(onLoad).not.toHaveBeenCalled()
    expect((screen.getAllByTestId('chain-play')[0] as HTMLButtonElement).disabled).toBe(false)
  })

  it('lists made presets first with their instrument, and loads, previews and deletes them', () => {
    const source = PRESETS[SINE_PRESETS.length]
    const made: PresetPatch = { ...source, id: 'made-warm-tape-pad', name: 'Warm tape pad' }
    const onLoad = vi.fn()
    const onPreview = vi.fn()
    const onDelete = vi.fn()
    render(
      <PresetBrowser
        enabled
        loadedId={made.id}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={onLoad}
        onPreview={onPreview}
        made={[made]}
        onDelete={onDelete}
      />,
    )
    expect(screen.getAllByTestId('preset-row')).toHaveLength(PRESETS.length + 1)
    expect(screen.getAllByRole('heading')[0].textContent).toBe('Made')
    expect(screen.getAllByTestId('preset-row')[0].dataset.patchId).toBe(made.id)

    const row = within(screen.getByTestId('preset-made')).getByTestId('preset-row')
    expect(row.dataset.patchId).toBe(made.id)
    expect(row.getAttribute('aria-current')).toBe('true')
    expect(row.textContent).toContain('Warm tape pad')
    expect(row.textContent).toContain(instrumentName(made.instrument.deviceId))
    // Only what was made can be deleted.
    expect(screen.getAllByTestId('preset-delete')).toHaveLength(1)

    fireEvent.click(within(row).getByTestId('preset-load'))
    expect(onLoad).toHaveBeenCalledWith(made)
    fireEvent.click(within(row).getByTestId('preset-play'))
    expect(onPreview).toHaveBeenCalledWith(made)
    expect(onDelete).not.toHaveBeenCalled()
    fireEvent.click(within(row).getByTestId('preset-delete'))
    expect(onDelete).toHaveBeenCalledTimes(1)
    expect(onDelete).toHaveBeenCalledWith(made)
  })

  it('lists made chains first, and deletes one even while there is nowhere to load it', () => {
    const made: ChainPatch = { ...CHAINS[0], id: 'made-long-wash', name: 'Long wash' }
    const onLoad = vi.fn()
    const onPreview = vi.fn()
    const onDelete = vi.fn()
    const browser = (sound: ActiveSound | null) => (
      <ChainBrowser
        enabled
        channel="sound"
        onChannelChange={() => {}}
        sound={sound}
        loadedId={null}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={onLoad}
        onPreview={onPreview}
        made={[made]}
        onDelete={onDelete}
      />
    )
    const view = render(browser(null))
    expect(screen.getAllByTestId('chain-row')).toHaveLength(CHAINS.length + 1)
    expect(screen.getAllByRole('heading')[0].textContent).toBe('Made')
    const row = () => within(screen.getByTestId('chain-made')).getByTestId('chain-row')
    expect(row().dataset.patchId).toBe(made.id)
    expect(row().textContent).toContain('Long wash')
    expect(screen.getAllByTestId('chain-delete')).toHaveLength(1)

    // No sound picked: the made chain waits like the others, but can be heard and deleted.
    expect((within(row()).getByTestId('chain-load') as HTMLButtonElement).disabled).toBe(true)
    fireEvent.click(within(row()).getByTestId('chain-play'))
    expect(onPreview).toHaveBeenCalledWith(made)
    fireEvent.click(within(row()).getByTestId('chain-delete'))
    expect(onDelete).toHaveBeenCalledWith(made)
    expect(within(row()).getByTestId('chain-delete').title).toBe('Delete this chain')

    view.rerender(browser({ sampleId: 7, name: 'Rain', colour: 2 }))
    fireEvent.click(within(row()).getByTestId('chain-load'))
    expect(onLoad).toHaveBeenCalledWith(made)
  })

  it('has no Made group in either list when nothing was made', () => {
    const presets = render(
      <PresetBrowser
        enabled
        loadedId={null}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={() => {}}
        onPreview={() => {}}
        onDelete={() => {}}
      />,
    )
    expect(screen.queryByTestId('preset-made')).toBeNull()
    expect(screen.queryAllByTestId('preset-delete')).toHaveLength(0)
    expect(screen.getAllByTestId('preset-row')).toHaveLength(PRESETS.length)
    presets.unmount()

    chains({ sampleId: 7, name: 'Rain', colour: 2 })
    expect(screen.queryByTestId('chain-made')).toBeNull()
    expect(screen.queryAllByTestId('chain-delete')).toHaveLength(0)
  })

  it('remembers a chain per channel, and per sound on the Sound channel', () => {
    expect(chainTargetKey('master', null)).toBe('master')
    expect(chainTargetKey('instrument', { sampleId: 7, name: 'Rain', colour: null })).toBe('instrument')
    expect(chainTargetKey('sound', { sampleId: 7, name: 'Rain', colour: null })).toBe('sound:7')
    expect(chainTargetKey('sound', null)).toBe('sound:none')
  })
})

describe('SampleBrowser with the factory bank', () => {
  const base = {
    localSamples: [],
    localFolderName: null,
    enabled: true,
    playingSampleId: null,
    onPlay: () => {},
    onStop: () => {},
    onLocalSamplesChange: () => {},
    brushSampleId: null,
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
  }

  it('opens on the factory sounds when the library is empty, with kind and length before any is rendered', () => {
    const onPickBrush = vi.fn()
    render(
      <SampleBrowser {...base} samples={[]} factorySamples={FACTORY_SAMPLE_ITEMS} onPickBrush={onPickBrush} />,
    )
    expect(screen.getByTestId('browser-tab-factory').getAttribute('aria-selected')).toBe('true')
    const rows = screen.getAllByTestId('sample-row')
    expect(rows).toHaveLength(FACTORY_SAMPLES.length)
    const [first] = FACTORY_SAMPLE_ITEMS
    expect(rows[0].textContent).toContain(first.name)
    expect(rows[0].title).toContain(first.description)
    // The recipe says how long it is and what kind of sound it makes.
    expect(rows[0].querySelector('svg')).not.toBeNull()
    expect(rows[0].textContent).toMatch(/\d:\d\d/)
    // No delete on a sound that ships with the app.
    expect(within(rows[0]).queryByLabelText(`Delete ${first.name}`)).toBeNull()

    fireEvent.click(rows[0])
    expect(onPickBrush).toHaveBeenCalledWith(first)
    // Nothing to upload to under Factory.
    expect(screen.queryByTestId('sample-upload-form')).toBeNull()
    fireEvent.click(screen.getByTestId('browser-tab-library'))
    expect(screen.getByTestId('sample-upload-form')).toBeTruthy()
  })

  it('opens on the library when it has samples, and has no Factory tab without a bank', () => {
    const view = render(
      <SampleBrowser {...base} samples={[{ id: 1, name: 'Mine', url: '/a.wav' }]} factorySamples={FACTORY_SAMPLE_ITEMS} onPickBrush={() => {}} />,
    )
    expect(screen.getByTestId('browser-tab-library').getAttribute('aria-selected')).toBe('true')
    expect(screen.getAllByTestId('sample-row')).toHaveLength(1)
    view.unmount()

    render(<SampleBrowser {...base} samples={[]} onPickBrush={() => {}} />)
    expect(screen.queryByTestId('browser-tab-factory')).toBeNull()
    expect(screen.queryByTestId('browser-mode-presets')).toBeNull()
    expect(screen.getByTestId('browser-tab-library').getAttribute('aria-selected')).toBe('true')
  })

  it('switches between samples, presets and chains', () => {
    render(
      <SampleBrowser
        {...base}
        samples={[]}
        factorySamples={FACTORY_SAMPLE_ITEMS}
        presets={<p data-testid="presets-panel">presets</p>}
        chains={<p data-testid="chains-panel">chains</p>}
        onPickBrush={() => {}}
      />,
    )
    expect(screen.getByTestId('browser-mode-samples').getAttribute('aria-selected')).toBe('true')
    expect(screen.queryByTestId('presets-panel')).toBeNull()

    fireEvent.click(screen.getByTestId('browser-mode-presets'))
    expect(screen.getByTestId('presets-panel')).toBeTruthy()
    expect(screen.queryByTestId('sample-list')).toBeNull()
    expect(screen.getByTestId('sample-browser').dataset.mode).toBe('presets')

    fireEvent.click(screen.getByTestId('browser-mode-chains'))
    expect(screen.getByTestId('chains-panel')).toBeTruthy()
    expect(screen.queryByTestId('presets-panel')).toBeNull()

    // Back on the samples, the source tab is where it was left.
    fireEvent.click(screen.getByTestId('browser-mode-samples'))
    expect(screen.getByTestId('browser-tab-factory').getAttribute('aria-selected')).toBe('true')
  })
})

describe('useFactoryPreview', () => {
  const audio: PlanarAudio = { sampleRate: 48000, channels: [new Float32Array(4)] }

  function fakeEngine() {
    const engine = {
      context: { sampleRate: 44100 },
      ended: null as (() => void) | null,
      playPreview: vi.fn((_audio: PlanarAudio, onEnded?: () => void) => {
        engine.ended = onEnded ?? null
      }),
      stopPreview: vi.fn(),
    }
    return engine
  }

  function setup() {
    const engine = fakeEngine()
    const engineRef = { current: engine as unknown as LiveEngine }
    const onStart = vi.fn()
    const hook = renderHook(() => useFactoryPreview({ engineRef, onStart }))
    return { engine, engineRef, onStart, hook }
  }

  it('renders at the engine\u2019s rate, plays into it, and clears when the preview has played out', async () => {
    const { engine, onStart, hook } = setup()
    const render = vi.fn(async () => audio)
    await act(() => hook.result.current.play({ id: 'warm', cacheKey: 'preset:warm', render }))
    expect(render).toHaveBeenCalledTimes(1)
    expect(render.mock.calls[0][0].sampleRate).toBe(44100)
    expect(engine.playPreview).toHaveBeenCalledTimes(1)
    expect(engine.playPreview.mock.calls[0][0]).toBe(audio)
    expect(onStart).toHaveBeenCalledTimes(1)
    expect(hook.result.current.previewingId).toBe('warm')
    expect(hook.result.current.renderingId).toBeNull()

    act(() => engine.ended?.())
    expect(hook.result.current.previewingId).toBeNull()

    // The second Play of the same thing is not rendered again.
    await act(() => hook.result.current.play({ id: 'warm', cacheKey: 'preset:warm', render }))
    expect(render).toHaveBeenCalledTimes(1)
    expect(engine.playPreview).toHaveBeenCalledTimes(2)
  })

  it('shows what is rendering, and lets a second Play take over from the first', async () => {
    const { engine, hook } = setup()
    let finishFirst: (value: PlanarAudio) => void = () => {}
    let firstSignal: AbortSignal | undefined
    const first = vi.fn(
      (context: { signal?: AbortSignal }) =>
        new Promise<PlanarAudio>((resolve) => {
          firstSignal = context.signal
          finishFirst = resolve
        }),
    )
    let firstDone: Promise<void> = Promise.resolve()
    act(() => {
      firstDone = hook.result.current.play({ id: 'slow', cacheKey: 'preset:slow', render: first })
    })
    expect(hook.result.current.renderingId).toBe('slow')

    await act(() => hook.result.current.play({ id: 'fast', cacheKey: 'preset:fast', render: async () => audio }))
    expect(firstSignal?.aborted).toBe(true)
    expect(hook.result.current.previewingId).toBe('fast')
    expect(hook.result.current.renderingId).toBeNull()

    // The first render coming back late plays nothing and is not kept.
    await act(async () => {
      finishFirst(audio)
      await firstDone
    })
    expect(engine.playPreview).toHaveBeenCalledTimes(1)
    expect(hook.result.current.previewingId).toBe('fast')
    const again = vi.fn(async () => audio)
    await act(() => hook.result.current.play({ id: 'slow', cacheKey: 'preset:slow', render: again }))
    expect(again).toHaveBeenCalledTimes(1)
  })

  it('stops what sounds, and reports a render that failed', async () => {
    const { engine, hook } = setup()
    await act(() => hook.result.current.play({ id: 'warm', cacheKey: 'a', render: async () => audio }))
    act(() => hook.result.current.stop())
    expect(engine.stopPreview).toHaveBeenCalled()
    expect(hook.result.current.previewingId).toBeNull()

    await act(() =>
      hook.result.current.play({
        id: 'broken',
        cacheKey: 'b',
        render: async () => {
          throw new Error('No such device')
        },
      }),
    )
    expect(hook.result.current.error).toBe('No such device')
    expect(hook.result.current.renderingId).toBeNull()
    expect(hook.result.current.previewingId).toBeNull()
    // The next Play clears the message.
    await act(() => hook.result.current.play({ id: 'warm', cacheKey: 'a', render: async () => audio }))
    expect(hook.result.current.error).toBeNull()
  })

  it('drops the message of a failed render on Stop, which is how a load begins', async () => {
    const { hook } = setup()
    await act(() =>
      hook.result.current.play({
        id: 'broken',
        cacheKey: 'b',
        render: async () => {
          throw new Error('No such device')
        },
      }),
    )
    expect(hook.result.current.error).toBe('No such device')
    act(() => hook.result.current.stop())
    expect(hook.result.current.error).toBeNull()
  })

  it('does nothing before audio has started', async () => {
    const engineRef = { current: null }
    const hook = renderHook(() => useFactoryPreview({ engineRef }))
    const render = vi.fn(async () => audio)
    await act(() => hook.result.current.play({ id: 'warm', cacheKey: 'a', render }))
    expect(render).not.toHaveBeenCalled()
    expect(hook.result.current.previewingId).toBeNull()
  })
})

describe('useFactory', () => {
  const RAIN: ActiveSound = { sampleId: 7, name: 'Rain', colour: 2 }
  const [chain, otherChain] = CHAINS
  const preset = PRESETS.find((candidate) => candidate.effects.length > 0)!

  /** An engine that keeps each channel's effects as registry ids and says when they change. */
  function fakeEngine() {
    const listeners = new Set<() => void>()
    const effects = new Map<string, string[]>()
    const key = (channel: string, sampleId: number | null = null) =>
      channel === 'sound' ? `sound:${sampleId}` : channel
    const engine = {
      context: { sampleRate: 48000 },
      renderCount: 0,
      onRendered: () => () => {},
      effectHost: () => ({
        pinned: 0,
        host: {
          onChange: (listener: () => void) => {
            listeners.add(listener)
            return () => listeners.delete(listener)
          },
        },
      }),
      effectIds: (channel: string, sampleId: number | null = null) =>
        effects.get(key(channel, sampleId)) ?? [],
      /** What the device strip, a load or an undo does to a channel. */
      setEffects(channel: string, ids: string[], sampleId: number | null = null) {
        effects.set(key(channel, sampleId), ids)
        for (const listener of [...listeners]) listener()
      },
      loadChain: vi.fn(async (channel: string, loaded: Patch, sampleId: number | null = null) => {
        engine.setEffects(channel, loaded.effects.map((effect) => effect.deviceId), sampleId)
        return true
      }),
      loadPreset: vi.fn(async (loaded: Patch) => {
        engine.setEffects('instrument', loaded.effects.map((effect) => effect.deviceId))
        return 'swapped' as const
      }),
      sample: () => undefined,
      playPreview: vi.fn(),
      stopPreview: vi.fn(),
    }
    return engine
  }

  function setup(initial: { channel?: DeviceChannel; sound?: ActiveSound | null } = {}) {
    const engine = fakeEngine()
    const engineRef = { current: engine as unknown as LiveEngine }
    const calls = {
      onChannelChange: vi.fn(),
      onSoundNeeded: vi.fn(),
      onInstrumentLoading: vi.fn(),
      onPresetLoaded: vi.fn(),
      onPreviewStart: vi.fn(),
    }
    const hook = renderHook(
      (props: { channel: DeviceChannel; sound: ActiveSound | null }) =>
        useFactory({
          engineRef,
          started: true,
          brushSampleId: null,
          instrumentBusy: false,
          ...props,
          ...calls,
        }),
      { initialProps: { channel: initial.channel ?? 'master', sound: initial.sound ?? null } },
    )
    return { engine, hook, ...calls }
  }

  it('loads a chain onto the channel shown and marks it while its effects are the ones there', async () => {
    const { engine, hook } = setup()
    await act(() => hook.result.current.loadChain(chain))
    expect(engine.loadChain).toHaveBeenCalledWith('master', chain, null)
    expect(hook.result.current.chainId).toBe(chain.id)

    // Another channel has its own chain, or none.
    hook.rerender({ channel: 'input', sound: null })
    expect(hook.result.current.chainId).toBeNull()
    hook.rerender({ channel: 'master', sound: null })
    expect(hook.result.current.chainId).toBe(chain.id)

    // An effect taken out by hand, or the load undone: the row is no longer what is loaded.
    act(() => engine.setEffects('master', []))
    expect(hook.result.current.chainId).toBeNull()
  })

  it('gives a sound its track before a chain goes onto it, and needs a sound to do so', async () => {
    const { engine, hook, onSoundNeeded } = setup({ channel: 'sound' })
    await act(() => hook.result.current.loadChain(chain))
    expect(engine.loadChain).not.toHaveBeenCalled()

    hook.rerender({ channel: 'sound', sound: RAIN })
    await act(() => hook.result.current.loadChain(otherChain))
    expect(onSoundNeeded).toHaveBeenCalledWith(RAIN)
    expect(onSoundNeeded.mock.invocationCallOrder[0]).toBeLessThan(
      engine.loadChain.mock.invocationCallOrder[0],
    )
    expect(engine.loadChain).toHaveBeenCalledWith('sound', otherChain, 7)
    expect(hook.result.current.chainId).toBe(otherChain.id)
  })

  it('reports a chain that would not load and marks nothing', async () => {
    const { engine, hook } = setup()
    engine.loadChain.mockRejectedValueOnce(new Error('"Wash" cannot be loaded'))
    await act(() => hook.result.current.loadChain(chain))
    expect(hook.result.current.error).toBe('"Wash" cannot be loaded')
    expect(hook.result.current.chainId).toBeNull()
    expect(hook.result.current.chainLoadingId).toBeNull()
  })

  it('drops the message of a failed load when a preview is asked for', async () => {
    const { engine, hook } = setup()
    engine.loadChain.mockRejectedValueOnce(new Error('"Wash" cannot be loaded'))
    await act(() => hook.result.current.loadChain(chain))
    expect(hook.result.current.error).toBe('"Wash" cannot be loaded')

    // Stopped at once: the message goes with the click, not with the render.
    act(() => {
      hook.result.current.previewChain(otherChain)
      hook.result.current.preview.stop()
    })
    expect(hook.result.current.error).toBeNull()

    engine.loadPreset.mockRejectedValueOnce(new Error('No such instrument'))
    await act(() => hook.result.current.loadPreset(preset))
    expect(hook.result.current.error).toBe('No such instrument')
    act(() => {
      hook.result.current.previewPreset(preset)
      hook.result.current.preview.stop()
    })
    expect(hook.result.current.error).toBeNull()
  })

  it('loads a preset, shows the Instrument channel, and unmarks it when the instrument changes', async () => {
    const { engine, hook, onChannelChange, onInstrumentLoading, onPresetLoaded } = setup()
    await act(() => hook.result.current.loadPreset(preset))
    expect(engine.loadPreset).toHaveBeenCalledWith(preset)
    expect(onInstrumentLoading.mock.calls).toEqual([[preset.instrument.deviceId], [null]])
    expect(onPresetLoaded).toHaveBeenCalledWith(true)
    expect(onChannelChange).toHaveBeenCalledWith('instrument')
    expect(hook.result.current.presetId).toBe(preset.id)

    // Its effects taken off the channel: no longer the preset.
    act(() => engine.setEffects('instrument', []))
    expect(hook.result.current.presetId).toBeNull()
    act(() => engine.setEffects('instrument', preset.effects.map((effect) => effect.deviceId)))
    expect(hook.result.current.presetId).toBe(preset.id)

    // Another instrument picked in the list.
    act(() => hook.result.current.clearPreset())
    expect(hook.result.current.presetId).toBeNull()
  })

  it('leaves the marks alone when a later pick took over a preset that was loading', async () => {
    const { engine, hook, onPresetLoaded, onChannelChange } = setup()
    engine.loadPreset.mockResolvedValueOnce('superseded' as never)
    await act(() => hook.result.current.loadPreset(preset))
    expect(hook.result.current.presetId).toBeNull()
    expect(onPresetLoaded).not.toHaveBeenCalled()
    expect(onChannelChange).not.toHaveBeenCalled()
  })
})
