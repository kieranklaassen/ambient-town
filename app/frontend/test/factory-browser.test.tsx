// @vitest-environment jsdom
//
// The browser's Presets and Chains lists, the Factory tab of its samples, and
// the hooks behind them: the play cell that leads a row is heard first and
// loads nothing, a click picks the row, and the footer's one action loads it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, renderHook, screen, within } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { AGENT_AUTHOR, type Patch, type PlanarAudio } from '@kieranklaassen/live-mix'
import { FACTORY_CHAIN_CATEGORIES, FACTORY_PRESET_CATEGORIES } from '@kieranklaassen/live-mix/dsp'

import { CHAINS, PRESETS, SINE_PRESETS, instrumentName, type ChainPatch, type PresetPatch } from '@/audio/factory'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import type { ActiveSound, DeviceChannel } from '@/pages/live/device-strip'
import { ChainBrowser, FACTORY_SAMPLE_ITEMS, PresetBrowser, chainSteps } from '@/pages/live/factory-browser'
import PatchBrowser, { groupPatches, litJump, matchesPatch, type PatchRow } from '@/pages/live/patch-browser'
import SampleBrowser, { formatLength, groupByKind } from '@/pages/live/sample-browser'
import { chainTargetKey, useFactory } from '@/pages/live/use-factory'
import { useFactoryPreview, type FactoryPreview } from '@/pages/live/use-factory-preview'

import { undescribedControls } from './info-coverage'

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
  durationSec: null,
  error: null,
  play: async () => {},
  stop: () => {},
}

const NOWHERE: ReadonlyMap<string, string> = new Map()
const on = (id: string, where = 'Keys') => new Map([[id, where]])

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
        loadedOn={NOWHERE}
        loadingId={null}
        previewingId={null}
        renderingId={null}
        onLoad={onLoad}
        onPreview={onPreview}
        onStopPreview={onStopPreview}
        loadLabel="Load onto Keys"
        loadHint="Puts it on Keys"
        {...overrides}
      />,
    )
    const row = (id: string) =>
      view.container.querySelector<HTMLElement>(`[data-patch-id="${id}"]`)!
    /** Picks the row, as a click on it does: the footer's action is then its load. */
    const pick = (id: string) => {
      fireEvent.click(within(row(id)).getByTestId('preset-pick'))
      return screen.getByTestId('preset-load') as HTMLButtonElement
    }
    return { onLoad, onPreview, onStopPreview, row, pick, ...view }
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
    expect(within(row('felt')).getByTestId('preset-pick').title).toBe('A soft piano with the felt down.')
  })

  it('leads each row with its play cell, ahead of the name', () => {
    const { row } = setup()
    for (const item of screen.getAllByTestId('preset-row')) {
      expect((item.firstElementChild as HTMLElement).dataset.testid).toBe('preset-play')
    }
    const play = within(row('warm')).getByTestId('preset-play')
    expect(play.getAttribute('aria-label')).toBe('Play Warm pad')
    expect(play.dataset.state).toBe('idle')
    expect(play.querySelector('svg path')).not.toBeNull()
  })

  it('previews from the play cell, picks on a click on the row, and loads from the footer\u2019s one action', () => {
    const { onLoad, onPreview, onStopPreview, row, pick } = setup()
    // Nothing is picked to begin with: the footer says how to.
    expect(screen.getByTestId('preset-footer-hint').textContent).toContain('Pick a preset')
    expect(screen.queryByTestId('preset-load')).toBeNull()

    fireEvent.click(within(row('glass')).getByTestId('preset-play'))
    expect(onPreview).toHaveBeenCalledWith(ROWS[2].patch)
    expect(onLoad).not.toHaveBeenCalled()

    const load = pick('glass')
    // Picking loads nothing, and with Preview off sounds nothing.
    expect(onLoad).not.toHaveBeenCalled()
    expect(onPreview).toHaveBeenCalledTimes(1)
    expect(row('glass').dataset.picked).toBe('true')
    expect(row('warm').dataset.picked).toBeUndefined()
    expect(load.textContent).toBe('Load onto Keys')
    expect(load.title).toBe('Puts it on Keys')
    fireEvent.click(load)
    expect(onLoad).toHaveBeenCalledTimes(1)
    expect(onLoad).toHaveBeenCalledWith(ROWS[2].patch)
    expect(onPreview).toHaveBeenCalledTimes(1)
    expect(onStopPreview).not.toHaveBeenCalled()
    // One action: the only other cell in the footer hears the row.
    expect(screen.getAllByTestId('preset-load')).toHaveLength(1)
  })

  it('opens the picked row at the foot: its name, what it is and how it sounds', () => {
    const rows: PatchRow<Patch>[] = [{ ...ROWS[0], meta: 'Felt Piano \u00b7 Keys' }, ROWS[1]]
    const { pick, onPreview, onStopPreview, rerender } = setup({ rows })
    pick('felt')
    const footer = screen.getByTestId('preset-footer')
    expect(footer.textContent).toContain('Felt upright')
    expect(footer.textContent).toContain('Felt Piano \u00b7 Keys')
    expect(footer.textContent).toContain('A soft piano with the felt down.')
    // A preset has no chain of effects to draw.
    expect(screen.queryByTestId('preset-steps')).toBeNull()

    const audition = screen.getByTestId('preset-audition')
    expect(audition.textContent).toBe('Audition')
    fireEvent.click(audition)
    expect(onPreview).toHaveBeenCalledWith(rows[0].patch)

    rerender(
      <PatchBrowser
        noun="preset"
        rows={rows}
        categories={CATEGORIES}
        enabled
        loadedOn={NOWHERE}
        loadingId={null}
        previewingId="felt"
        renderingId={null}
        onLoad={() => {}}
        onPreview={onPreview}
        onStopPreview={onStopPreview}
        loadLabel="Load onto Keys"
        loadHint="Puts it on Keys"
      />,
    )
    expect(screen.getByTestId('preset-audition').textContent).toBe('Stop')
    fireEvent.click(screen.getByTestId('preset-audition'))
    expect(onStopPreview).toHaveBeenCalledTimes(1)
    expect(onPreview).toHaveBeenCalledTimes(1)
  })

  it('loads outright on a double-click on a row', () => {
    const { onLoad, row } = setup()
    fireEvent.doubleClick(within(row('warm')).getByTestId('preset-pick'))
    expect(onLoad).toHaveBeenCalledWith(ROWS[1].patch)
  })

  it('turns the play cell into stop for the row that sounds or is still rendering', () => {
    const { onPreview, onStopPreview, row } = setup({ previewingId: 'warm', renderingId: 'felt' })
    const warmPlay = within(row('warm')).getByTestId('preset-play')
    expect(warmPlay.dataset.state).toBe('playing')
    expect(warmPlay.getAttribute('aria-label')).toBe('Stop Warm pad')
    expect(warmPlay.getAttribute('aria-pressed')).toBe('true')
    expect(warmPlay.querySelector('svg rect')).not.toBeNull()
    const feltPlay = within(row('felt')).getByTestId('preset-play')
    expect(feltPlay.dataset.state).toBe('rendering')
    expect(feltPlay.textContent).toBe('\u2026')
    expect(within(row('glass')).getByTestId('preset-play').dataset.state).toBe('idle')

    fireEvent.click(warmPlay)
    fireEvent.click(feltPlay)
    expect(onStopPreview).toHaveBeenCalledTimes(2)
    expect(onPreview).not.toHaveBeenCalled()
  })

  it('runs a line along the row that sounds, as long as the preview is', () => {
    const { row } = setup({ previewingId: 'warm', renderingId: 'felt', previewSec: 6.5 })
    const lines = screen.getAllByTestId('row-progress')
    expect(lines).toHaveLength(1)
    expect(row('warm').contains(lines[0])).toBe(true)
    expect(lines[0].style.animationDuration).toBe('6.5s')
  })

  it('has no line for a preview whose length is not known', () => {
    setup({ previewingId: 'warm' })
    expect(screen.queryByTestId('row-progress')).toBeNull()
  })

  it('marks the loaded row with where it is loaded, and holds the action while one loads', () => {
    const { row, pick } = setup({ loadedOn: on('warm'), loadingId: 'glass' })
    expect(row('warm').getAttribute('aria-current')).toBe('true')
    expect(within(row('warm')).getByTestId('preset-where').textContent).toBe('on Keys')
    expect(row('glass').getAttribute('aria-current')).toBeNull()
    expect(within(row('glass')).queryByTestId('preset-where')).toBeNull()
    expect(pick('felt').disabled).toBe(true)
    expect(pick('glass').textContent).toBe('Loading\u2026')
    // A preview is still one click away while something loads.
    expect((within(row('felt')).getByTestId('preset-play') as HTMLButtonElement).disabled).toBe(false)
  })

  it('reads before audio starts but loads and plays nothing', () => {
    const { onLoad, onPreview, row, pick } = setup({ enabled: false, previewMode: true })
    expect(screen.getAllByTestId('preset-row')).toHaveLength(3)
    fireEvent.click(pick('warm'))
    fireEvent.doubleClick(within(row('warm')).getByTestId('preset-pick'))
    fireEvent.click(within(row('warm')).getByTestId('preset-play'))
    fireEvent.click(screen.getByTestId('preset-audition'))
    expect(onLoad).not.toHaveBeenCalled()
    expect(onPreview).not.toHaveBeenCalled()
  })

  it('keeps the play cell when there is nowhere to load to', () => {
    const { row, pick, onLoad } = setup({ canLoad: false })
    expect(pick('warm').disabled).toBe(true)
    fireEvent.doubleClick(within(row('warm')).getByTestId('preset-pick'))
    expect(onLoad).not.toHaveBeenCalled()
    expect((within(row('warm')).getByTestId('preset-play') as HTMLButtonElement).disabled).toBe(false)
  })

  it('counts the rows of each group in its header, and all that show beside the filter', () => {
    setup()
    expect(screen.getByTestId('patch-count').textContent).toBe('3')
    expect(screen.getAllByTestId('group-count').map((count) => count.textContent)).toEqual(['2', '1'])
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'glass' } })
    expect(screen.getByTestId('patch-count').textContent).toBe('1')
  })

  it('folds a group under its header and opens it again, the count staying', () => {
    const { row } = setup()
    const [pads, keys] = screen.getAllByTestId('preset-group')
    expect(pads.getAttribute('aria-expanded')).toBe('true')
    fireEvent.click(pads)
    expect(pads.getAttribute('aria-expanded')).toBe('false')
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['felt'])
    expect(screen.getAllByTestId('group-count').map((count) => count.textContent)).toEqual(['2', '1'])
    expect(keys.getAttribute('aria-expanded')).toBe('true')
    fireEvent.click(pads)
    expect(row('warm')).not.toBeNull()
    expect(screen.getAllByTestId('preset-row')).toHaveLength(3)
  })

  it('shows every match while a filter is typed, folded or not', () => {
    setup()
    const [pads] = screen.getAllByTestId('preset-group')
    fireEvent.click(pads)
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'glass' } })
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['glass'])
    // Nothing folds while the filter holds the groups open.
    expect((screen.getByTestId('preset-group') as HTMLButtonElement).disabled).toBe(true)
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: '' } })
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['felt'])
  })

  it('has a row of jump cells where asked for: one shows its group alone, All opens every group', () => {
    const none = setup()
    expect(screen.queryByTestId('preset-jump')).toBeNull()
    none.unmount()

    setup({ jump: true })
    const cells = within(screen.getByTestId('preset-jump')).getAllByRole('button')
    expect(cells.map((cell) => cell.textContent)).toEqual(['All', 'Pads', 'Keys'])
    const lit = () => cells.filter((cell) => cell.getAttribute('aria-pressed') === 'true').map((cell) => cell.textContent)
    const rowIds = () => screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)
    expect(lit()).toEqual(['All'])

    fireEvent.click(screen.getByTestId('preset-jump-bank-keys'))
    expect(lit()).toEqual(['Keys'])
    expect(rowIds()).toEqual(['felt'])
    // The other groups are folded, not gone.
    expect(headings()).toEqual(['Pads', 'Keys'])

    fireEvent.click(screen.getByTestId('preset-jump-bank-pad'))
    expect(lit()).toEqual(['Pads'])
    expect(rowIds()).toEqual(['warm', 'glass'])

    fireEvent.click(screen.getByTestId('preset-jump-all'))
    expect(lit()).toEqual(['All'])
    expect(rowIds()).toEqual(['warm', 'glass', 'felt'])
  })

  it('lights the jump cell the folds add up to', () => {
    const keys = ['made', 'bank-pad', 'bank-keys']
    expect(litJump(keys, new Set())).toBe('all')
    expect(litJump(keys, new Set(['made', 'bank-keys']))).toBe('bank-pad')
    expect(litJump(keys, new Set(['made']))).toBeNull()
    expect(litJump(keys, new Set(keys))).toBeNull()
  })

  it('with Preview on, a click on a row picks it and sounds it; a click on another switches', () => {
    const { onPreview, onLoad, onStopPreview, row } = setup({ previewMode: true })
    fireEvent.click(within(row('warm')).getByTestId('preset-pick'))
    expect(row('warm').dataset.picked).toBe('true')
    expect(onPreview).toHaveBeenLastCalledWith(ROWS[1].patch)
    // The page's preview plays one thing at a time: asking for another replaces the first.
    fireEvent.click(within(row('glass')).getByTestId('preset-pick'))
    expect(row('glass').dataset.picked).toBe('true')
    expect(onPreview).toHaveBeenCalledTimes(2)
    expect(onPreview).toHaveBeenLastCalledWith(ROWS[2].patch)
    expect(onLoad).not.toHaveBeenCalled()
    expect(onStopPreview).not.toHaveBeenCalled()
  })

  it('with Preview off, a click on a row only picks; the play cell still sounds it', () => {
    const { onPreview, row } = setup({ previewMode: false })
    fireEvent.click(within(row('warm')).getByTestId('preset-pick'))
    expect(row('warm').dataset.picked).toBe('true')
    expect(onPreview).not.toHaveBeenCalled()
    fireEvent.click(within(row('warm')).getByTestId('preset-play'))
    expect(onPreview).toHaveBeenCalledWith(ROWS[1].patch)
  })

  it('has the Preview cell beside the filter where the page holds the setting', () => {
    const without = setup()
    expect(screen.queryByTestId('preview-mode')).toBeNull()
    without.unmount()

    const onPreviewModeChange = vi.fn()
    setup({ previewMode: true, onPreviewModeChange })
    const cell = screen.getByTestId('preview-mode')
    expect(cell.getAttribute('aria-pressed')).toBe('true')
    expect(cell.title).toContain('a click on a row plays it')
    fireEvent.click(cell)
    expect(onPreviewModeChange).toHaveBeenCalledWith(false)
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
    const { row, pick } = setup({ made: MADE, onDelete, enabled: false })
    expect(pick('made-tape-pad').disabled).toBe(true)
    fireEvent.click(within(row('made-tape-pad')).getByTestId('preset-delete'))
    expect(onDelete).toHaveBeenCalledWith(MADE[0].patch)
  })

  it('loads and previews a made row like any other, and marks it the same way', () => {
    const { onLoad, onPreview, row, pick, rerender } = setup({ made: MADE, onDelete: vi.fn() })
    const made = row('made-tape-pad')
    expect(within(made).getByTestId('preset-pick').title).toBe('A pad through worn tape.')
    fireEvent.click(within(made).getByTestId('preset-play'))
    expect(onPreview).toHaveBeenCalledWith(MADE[0].patch)
    expect(onLoad).not.toHaveBeenCalled()
    fireEvent.click(pick('made-tape-pad'))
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
        loadedOn={on('made-tape-pad')}
        loadingId={null}
        previewingId="made-tape-pad"
        renderingId={null}
        onLoad={onLoad}
        onPreview={onPreview}
        onStopPreview={onStopPreview}
        loadLabel="Load onto Keys"
        loadHint="Puts it on Keys"
      />,
    )
    expect(row('made-tape-pad').getAttribute('aria-current')).toBe('true')
    const play = within(row('made-tape-pad')).getByTestId('preset-play')
    expect(play.dataset.state).toBe('playing')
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

  it('says in the info view what every control does', () => {
    // Nothing picked: the filter, the Preview cell, the jump cells, and a group folded.
    const idle = setup({ jump: true, onPreviewModeChange: vi.fn() })
    expect(undescribedControls(idle.container)).toEqual([])
    fireEvent.click(screen.getAllByTestId('preset-group')[0])
    expect(undescribedControls(idle.container)).toEqual([])
    idle.unmount()

    // A row picked while it is loaded and sounds, another rendering, made rows with their ×, a failed load.
    const busy = setup({
      made: MADE,
      onDelete: vi.fn(),
      jump: true,
      previewMode: true,
      onPreviewModeChange: vi.fn(),
      loadedOn: on('warm'),
      previewingId: 'warm',
      renderingId: 'glass',
      previewSec: 4,
      error: 'It would not load',
    })
    busy.pick('warm')
    expect(undescribedControls(busy.container)).toEqual([])
    busy.unmount()

    // One row loading, and nowhere to load to.
    const held = setup({ loadingId: 'felt', canLoad: false })
    held.pick('felt')
    expect(undescribedControls(held.container)).toEqual([])
    held.unmount()

    // Before audio has started, then a filter that nothing matches.
    const silent = setup({ enabled: false, jump: true })
    silent.pick('glass')
    expect(undescribedControls(silent.container)).toEqual([])
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'tuba' } })
    expect(undescribedControls(silent.container)).toEqual([])
    silent.unmount()

    // An empty bank.
    expect(undescribedControls(setup({ rows: [] }).container)).toEqual([])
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
    // A preset is on Keys, and the row says so.
    expect(within(sine).getByTestId('preset-where').textContent).toBe('on Keys')
    expect(screen.getAllByTestId('preset-where')).toHaveLength(1)

    fireEvent.click(within(libraryRow).getByTestId('preset-pick'))
    const load = screen.getByTestId('preset-load')
    expect(load.textContent).toBe('Load onto Keys')
    fireEvent.click(load)
    fireEvent.click(within(libraryRow).getByTestId('preset-play'))
    expect(onLoad).toHaveBeenCalledWith(library)
    expect(onPreview).toHaveBeenCalledWith(library)
    // The footer says what the picked preset is played on and which group it is of.
    const category = FACTORY_PRESET_CATEGORIES.find((entry) => entry.id === library.category)!.label
    expect(screen.getByTestId('preset-footer').textContent).toContain(
      `${instrumentName(library.instrument.deviceId)} \u00b7 ${category}`,
    )
    // The groups can be jumped between.
    expect(within(screen.getByTestId('preset-jump')).getAllByRole('button')[0].textContent).toBe('All')
  })

  function chains(
    sound: ActiveSound | null,
    channel: DeviceChannel = 'instrument',
    loadedOn: Partial<Record<DeviceChannel, string>> = {},
  ) {
    const onChannelChange = vi.fn()
    const onLoad = vi.fn()
    render(
      <ChainBrowser
        enabled
        channel={channel}
        onChannelChange={onChannelChange}
        sound={sound}
        loadedOn={loadedOn}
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

    const target = screen.getByTestId('chain-target')
    expect(target.textContent).toBe('OntoKeysStrokesMicMaster')
    const cells = within(target).getAllByRole('radio')
    expect(cells.map((cell) => cell.textContent)).toEqual(['Keys', 'Strokes', 'Mic', 'Master'])
    expect(cells.map((cell) => cell.getAttribute('aria-checked'))).toEqual(['true', 'false', 'false', 'false'])
    fireEvent.click(screen.getByTestId('chain-target-master'))
    expect(onChannelChange).toHaveBeenCalledWith('master')
    // Onto Keys, there is no sound to name.
    expect(screen.queryByTestId('chain-onto-sound')).toBeNull()

    fireEvent.click(screen.getAllByTestId('chain-pick')[0])
    const load = screen.getByTestId('chain-load')
    expect(load.textContent).toBe('Load onto Keys')
    expect(load.title).toBe('Replaces the effects on Keys with this chain')
    fireEvent.click(load)
    expect(onLoad).toHaveBeenCalledTimes(1)
    expect(onLoad).toHaveBeenCalledWith(CHAINS[0])
  })

  it('spells each chain out as its effects in order, on the row and in the footer', () => {
    chains(null)
    const two = CHAINS.find((chain) => chain.effects.length > 1)!
    const steps = chainSteps(two)
    expect(steps).toHaveLength(two.effects.length)
    const row = screen.getAllByTestId('chain-row').find((item) => item.dataset.patchId === two.id)!
    expect(row.textContent).toBe(`${two.name}${steps.join(' \u203a ')}`)

    fireEvent.click(within(row).getByTestId('chain-pick'))
    expect(screen.getByTestId('chain-steps').textContent).toBe(steps.join(''))
    const footer = screen.getByTestId('chain-footer')
    expect(footer.textContent).toContain(`${steps.length} effects`)
    expect(footer.textContent).toContain(two.description)

    const one = CHAINS.find((chain) => chain.effects.length === 1)!
    fireEvent.click(within(screen.getAllByTestId('chain-row').find((item) => item.dataset.patchId === one.id)!).getByTestId('chain-pick'))
    expect(screen.getByTestId('chain-footer').textContent).toContain('1 effect')
    expect(screen.getByTestId('chain-footer').textContent).not.toContain('1 effects')
  })

  it('names the action after the channel lit in Onto, and the sound a chain goes onto', () => {
    chains({ sampleId: 7, name: 'Rain', colour: 2 }, 'sound')
    expect(screen.getByTestId('chain-target-sound').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('chain-onto-sound').textContent).toBe('Rain')
    fireEvent.click(screen.getAllByTestId('chain-pick')[0])
    expect(screen.getByTestId('chain-load').textContent).toBe('Load onto Strokes')
    expect(screen.getByTestId('chain-load').title).toBe('Replaces the effects on Strokes (Rain) with this chain')
  })

  it('marks a chain with every channel it is on, whichever one Onto shows', () => {
    const [first, second, third] = CHAINS
    chains({ sampleId: 7, name: 'Rain', colour: 2 }, 'sound', {
      instrument: first.id,
      master: first.id,
      sound: second.id,
    })
    const row = (id: string) => screen.getAllByTestId('chain-row').find((item) => item.dataset.patchId === id)!
    expect(within(row(first.id)).getByTestId('chain-where').textContent).toBe('on Keys, Master')
    expect(within(row(second.id)).getByTestId('chain-where').textContent).toBe('on Strokes')
    expect(row(first.id).getAttribute('aria-current')).toBe('true')
    expect(within(row(third.id)).queryByTestId('chain-where')).toBeNull()
    expect(row(third.id).getAttribute('aria-current')).toBeNull()
  })

  it('asks for a sound before a chain can go onto the Sound channel', () => {
    const { onLoad } = chains(null, 'sound')
    expect(screen.getByTestId('chain-needs-sound').textContent).toContain('Pick a sound first')
    const [pick] = screen.getAllByTestId('chain-pick')
    fireEvent.click(pick)
    const load = screen.getByTestId('chain-load') as HTMLButtonElement
    expect(load.disabled).toBe(true)
    fireEvent.click(load)
    fireEvent.doubleClick(pick)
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

    fireEvent.click(within(row).getByTestId('preset-pick'))
    fireEvent.click(screen.getByTestId('preset-load'))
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
        loadedOn={{}}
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
    fireEvent.click(within(row()).getByTestId('chain-pick'))
    expect((screen.getByTestId('chain-load') as HTMLButtonElement).disabled).toBe(true)
    fireEvent.click(within(row()).getByTestId('chain-play'))
    expect(onPreview).toHaveBeenCalledWith(made)
    fireEvent.click(within(row()).getByTestId('chain-delete'))
    expect(onDelete).toHaveBeenCalledWith(made)
    expect(within(row()).getByTestId('chain-delete').title).toBe('Delete this chain')

    view.rerender(browser({ sampleId: 7, name: 'Rain', colour: 2 }))
    fireEvent.click(screen.getByTestId('chain-load'))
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

  it('says in the info view what every control of both lists does', () => {
    const made: PresetPatch = { ...PRESETS[SINE_PRESETS.length], id: 'made-warm-tape-pad', name: 'Warm tape pad' }
    const presets = render(
      <PresetBrowser
        enabled
        loadedId={PRESETS[0].id}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={() => {}}
        onPreview={() => {}}
        made={[made]}
        onDelete={() => {}}
        previewMode
        onPreviewModeChange={() => {}}
      />,
    )
    expect(undescribedControls(presets.container)).toEqual([])
    // A preset picked: the footer with Audition and Load onto Keys.
    fireEvent.click(screen.getAllByTestId('preset-pick')[0])
    expect(undescribedControls(presets.container)).toEqual([])
    presets.unmount()

    // A preset waiting for an instrument that is still loading.
    const waiting = render(
      <PresetBrowser
        enabled
        canLoad={false}
        loadedId={null}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error="It would not load"
        onLoad={() => {}}
        onPreview={() => {}}
      />,
    )
    fireEvent.click(screen.getAllByTestId('preset-pick')[0])
    expect(undescribedControls(waiting.container)).toEqual([])
    waiting.unmount()

    // Onto Keys with a chain loaded there and picked: the Onto bar, the rows, the footer with the chain's effects.
    const two = CHAINS.find((chain) => chain.effects.length > 1)!
    chains({ sampleId: 7, name: 'Rain', colour: 2 }, 'instrument', { instrument: two.id })
    expect(undescribedControls(document.body)).toEqual([])
    fireEvent.click(
      within(screen.getAllByTestId('chain-row').find((item) => item.dataset.patchId === two.id)!).getByTestId('chain-pick'),
    )
    expect(screen.getByTestId('chain-steps')).toBeTruthy()
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()

    // Onto Strokes with the sound named, onto Mic, and onto Strokes with no sound to go onto.
    chains({ sampleId: 7, name: 'Rain', colour: 2 }, 'sound')
    fireEvent.click(screen.getAllByTestId('chain-pick')[0])
    expect(screen.getByTestId('chain-onto-sound')).toBeTruthy()
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()

    chains(null, 'input')
    fireEvent.click(screen.getAllByTestId('chain-pick')[0])
    expect(undescribedControls(document.body)).toEqual([])
    cleanup()

    chains(null, 'sound')
    fireEvent.click(screen.getAllByTestId('chain-pick')[0])
    expect(screen.getByTestId('chain-needs-sound')).toBeTruthy()
    expect(undescribedControls(document.body)).toEqual([])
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

  const factory = (overrides: Partial<Parameters<typeof SampleBrowser>[0]> = {}) =>
    render(<SampleBrowser {...base} samples={[]} factorySamples={FACTORY_SAMPLE_ITEMS} onPickBrush={() => {}} {...overrides} />)
  const sampleRows = () => screen.getAllByTestId('sample-row')

  it('leads each row with its play cell, which plays without picking the brush', () => {
    const onPlay = vi.fn()
    const onStop = vi.fn()
    const onPickBrush = vi.fn()
    const [first, second] = FACTORY_SAMPLE_ITEMS
    factory({ onPlay, onStop, onPickBrush, playingSampleId: second.id })
    for (const item of sampleRows()) {
      expect((item.firstElementChild as HTMLElement).dataset.testid).toBe('sample-play')
    }
    const [idle, sounding] = screen.getAllByTestId('sample-play')
    expect(idle.dataset.state).toBe('idle')
    expect(sounding.dataset.state).toBe('playing')
    expect(sounding.getAttribute('aria-label')).toBe('Stop')
    fireEvent.click(idle)
    expect(onPlay).toHaveBeenCalledWith(first)
    fireEvent.click(sounding)
    expect(onStop).toHaveBeenCalledTimes(1)
    expect(onPickBrush).not.toHaveBeenCalled()
    // The row that sounds carries the line, as long as the sound is.
    const line = screen.getByTestId('row-progress')
    expect(sampleRows()[1].contains(line)).toBe(true)
    expect(line.style.animationDuration).toBe(`${second.durationSec}s`)
  })

  it('with Preview on, a click on a row picks the brush and plays it; a click on another switches', () => {
    const onPlay = vi.fn()
    const onStop = vi.fn()
    const onPickBrush = vi.fn()
    const [first, second] = FACTORY_SAMPLE_ITEMS
    const view = factory({ onPlay, onStop, onPickBrush, previewMode: true })
    fireEvent.click(sampleRows()[0])
    expect(onPickBrush).toHaveBeenLastCalledWith(first)
    expect(onPlay).toHaveBeenLastCalledWith(first)

    // The page plays one sample at a time: the next row takes the first one's place.
    view.rerender(<SampleBrowser {...base} samples={[]} factorySamples={FACTORY_SAMPLE_ITEMS} onPlay={onPlay} onStop={onStop} onPickBrush={onPickBrush} previewMode playingSampleId={first.id} brushSampleId={first.id} />)
    fireEvent.click(sampleRows()[1])
    expect(onPickBrush).toHaveBeenLastCalledWith(second)
    expect(onPlay).toHaveBeenCalledTimes(2)
    expect(onPlay).toHaveBeenLastCalledWith(second)
    expect(onStop).not.toHaveBeenCalled()
    // The sounding row's play cell stops it.
    fireEvent.click(within(sampleRows()[0]).getByTestId('sample-play'))
    expect(onStop).toHaveBeenCalledTimes(1)
    expect(onPlay).toHaveBeenCalledTimes(2)
  })

  it('with Preview off, a click on a row only picks; the play cell still plays', () => {
    const onPlay = vi.fn()
    const onPickBrush = vi.fn()
    const [first] = FACTORY_SAMPLE_ITEMS
    factory({ onPlay, onPickBrush, previewMode: false })
    fireEvent.click(sampleRows()[0])
    expect(onPickBrush).toHaveBeenCalledWith(first)
    expect(onPlay).not.toHaveBeenCalled()
    fireEvent.click(within(sampleRows()[0]).getByTestId('sample-play'))
    expect(onPlay).toHaveBeenCalledWith(first)
  })

  it('picks without playing while nothing can sound, Preview on or not', () => {
    const onPlay = vi.fn()
    const onPickBrush = vi.fn()
    factory({ onPlay, onPickBrush, previewMode: true, enabled: false })
    fireEvent.click(sampleRows()[0])
    expect(onPickBrush).toHaveBeenCalledTimes(1)
    expect(onPlay).not.toHaveBeenCalled()
  })

  it('has the Preview cell beside the filter, lit while it is on', () => {
    const onPreviewModeChange = vi.fn()
    const view = factory({ previewMode: true, onPreviewModeChange })
    const cell = () => screen.getByTestId('preview-mode')
    expect(cell().textContent).toBe('Preview')
    expect(cell().getAttribute('aria-pressed')).toBe('true')
    expect(cell().title).toContain('a click on a row plays it')
    fireEvent.click(cell())
    expect(onPreviewModeChange).toHaveBeenLastCalledWith(false)

    view.rerender(<SampleBrowser {...base} samples={[]} factorySamples={FACTORY_SAMPLE_ITEMS} onPickBrush={() => {}} previewMode={false} onPreviewModeChange={onPreviewModeChange} />)
    expect(cell().getAttribute('aria-pressed')).toBe('false')
    expect(cell().title).toContain('only picks it')
    fireEvent.click(cell())
    expect(onPreviewModeChange).toHaveBeenLastCalledWith(true)
  })

  it('puts the factory sounds under their kind, each header counting its rows and folding', () => {
    factory()
    const groups = groupByKind(FACTORY_SAMPLE_ITEMS, (sample) => sample.kind)
    expect(groups.reduce((count, group) => count + group.rows.length, 0)).toBe(FACTORY_SAMPLE_ITEMS.length)
    expect(screen.getAllByRole('heading').map((heading) => heading.textContent)).toEqual(groups.map((group) => group.label))
    expect(screen.getAllByTestId('group-count').map((count) => count.textContent)).toEqual(groups.map((group) => String(group.rows.length)))
    expect(screen.getByTestId('sample-count').textContent).toBe(String(FACTORY_SAMPLE_ITEMS.length))

    const [first] = screen.getAllByTestId('sample-group')
    fireEvent.click(first)
    expect(first.getAttribute('aria-expanded')).toBe('false')
    expect(sampleRows()).toHaveLength(FACTORY_SAMPLE_ITEMS.length - groups[0].rows.length)
    // A filter shows every match, folded or not.
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: groups[0].rows[0].name } })
    expect(sampleRows()[0].textContent).toContain(groups[0].rows[0].name)
  })

  it('lists the other tabs flat, with no headers', () => {
    render(<SampleBrowser {...base} samples={[{ id: 1, name: 'Mine', url: '/a.wav' }]} factorySamples={FACTORY_SAMPLE_ITEMS} onPickBrush={() => {}} />)
    expect(screen.queryByTestId('sample-group')).toBeNull()
    expect(sampleRows()).toHaveLength(1)
  })

  it('marks the brush row, shows its dot once it has a colour, and says what it is at the foot', () => {
    const [first, second] = FACTORY_SAMPLE_ITEMS
    const none = factory()
    expect(screen.queryByTestId('sample-footer')).toBeNull()
    expect(screen.queryByTestId('sample-dot')).toBeNull()
    none.unmount()

    factory({ brushSampleId: second.id, brushColours: new Map([[second.id, 3]]) })
    expect(sampleRows()[1].getAttribute('aria-current')).toBe('true')
    expect(sampleRows()[0].getAttribute('aria-current')).toBeNull()
    const dots = screen.getAllByTestId('sample-dot')
    expect(dots).toHaveLength(1)
    expect(sampleRows()[1].contains(dots[0])).toBe(true)
    expect(dots[0].style.background).toBe('var(--lm-brush-3)')
    const footer = screen.getByTestId('sample-footer')
    expect(footer.textContent).toContain(second.name)
    expect(footer.textContent).toContain(formatLength(second.durationSec))
    expect(footer.textContent).toContain(second.description)
    expect(footer.textContent).not.toContain(first.name)
    // What the sound is, not something to press.
    expect(within(footer).queryAllByRole('button')).toHaveLength(0)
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

  it('says in the info view what every control does', () => {
    const [first, second] = FACTORY_SAMPLE_ITEMS
    // The factory sounds under their kind: one the brush, one sounding, the Preview cell beside the filter.
    const view = factory({
      brushSampleId: second.id,
      brushColours: new Map([[second.id, 3]]),
      playingSampleId: first.id,
      previewMode: true,
      onPreviewModeChange: () => {},
    })
    expect(screen.getByTestId('sample-footer')).toBeTruthy()
    expect(undescribedControls(view.container)).toEqual([])
    // A group folded, then a filter typed, which holds the folds.
    fireEvent.click(screen.getAllByTestId('sample-group')[0])
    expect(undescribedControls(view.container)).toEqual([])
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: first.name } })
    expect(undescribedControls(view.container)).toEqual([])
    view.unmount()

    // Before audio has started.
    const silent = factory({ enabled: false })
    expect(undescribedControls(silent.container)).toEqual([])
    silent.unmount()

    // The three lists behind their tabs, with the preset and chain lists the page puts in the pane.
    const lists = factory({
      presets: (
        <PresetBrowser
          enabled
          loadedId={null}
          loadingId={null}
          preview={IDLE_PREVIEW}
          error={null}
          onLoad={() => {}}
          onPreview={() => {}}
        />
      ),
      chains: (
        <ChainBrowser
          enabled
          channel="master"
          onChannelChange={() => {}}
          sound={null}
          loadedOn={{}}
          loadingId={null}
          preview={IDLE_PREVIEW}
          error={null}
          onLoad={() => {}}
          onPreview={() => {}}
        />
      ),
    })
    expect(undescribedControls(lists.container)).toEqual([])
    fireEvent.click(screen.getByTestId('browser-mode-presets'))
    expect(screen.getAllByTestId('preset-row').length).toBeGreaterThan(0)
    expect(undescribedControls(lists.container)).toEqual([])
    fireEvent.click(screen.getByTestId('browser-mode-chains'))
    expect(screen.getAllByTestId('chain-row').length).toBeGreaterThan(0)
    expect(undescribedControls(lists.container)).toEqual([])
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

  it('says how long what sounds is, for the line along its row', async () => {
    const { hook } = setup()
    expect(hook.result.current.durationSec).toBeNull()
    const twoSeconds: PlanarAudio = { sampleRate: 48000, channels: [new Float32Array(96000)] }
    await act(() => hook.result.current.play({ id: 'warm', cacheKey: 'long', render: async () => twoSeconds }))
    expect(hook.result.current.previewingId).toBe('warm')
    expect(hook.result.current.durationSec).toBe(2)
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
    const renders = new Set<() => void>()
    const effects = new Map<string, string[]>()
    const key = (channel: string, sampleId: number | null = null) =>
      channel === 'sound' ? `sound:${sampleId}` : channel
    const engine = {
      context: { sampleRate: 48000 },
      renderCount: 0,
      onRendered: (listener: () => void) => {
        renders.add(listener)
        return () => renders.delete(listener)
      },
      instrumentId: 'sine',
      /** What a pick in the instrument list, a preset or an undo does. */
      setInstrumentId(id: string) {
        engine.instrumentId = id
        engine.renderCount += 1
        for (const listener of [...renders]) listener()
      },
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
        engine.setInstrumentId(loaded.instrument!.deviceId)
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
    expect(engine.loadChain).toHaveBeenCalledWith('master', chain, null, undefined)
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

  it('says which chain is on every channel, not only the one shown', async () => {
    const { engine, hook } = setup({ channel: 'master', sound: RAIN })
    expect(hook.result.current.chainsOn).toEqual({})
    await act(() => hook.result.current.loadChain(chain))
    await act(() => hook.result.current.loadChain(otherChain, { channel: 'sound', sound: RAIN }))
    await act(() => hook.result.current.loadChain(chain, { channel: 'instrument', sound: null }))
    expect(hook.result.current.chainsOn).toEqual({
      master: chain.id,
      sound: otherChain.id,
      instrument: chain.id,
    })

    // Showing another channel moves the one mark the strip follows, not the others.
    hook.rerender({ channel: 'input', sound: RAIN })
    expect(hook.result.current.chainId).toBeNull()
    expect(hook.result.current.chainsOn.master).toBe(chain.id)

    // The Strokes mark is the sound's own: another sound has no chain on it.
    hook.rerender({ channel: 'input', sound: { sampleId: 8, name: 'Bell', colour: null } })
    expect(hook.result.current.chainsOn).toEqual({ master: chain.id, instrument: chain.id })

    // Taken off a channel that is not shown, the mark goes from there alone.
    act(() => engine.setEffects('instrument', []))
    expect(hook.result.current.chainsOn).toEqual({ master: chain.id })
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
    expect(engine.loadChain).toHaveBeenCalledWith('sound', otherChain, 7, undefined)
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
    expect(engine.loadPreset).toHaveBeenCalledWith(preset, undefined)
    expect(onInstrumentLoading.mock.calls).toEqual([[preset.instrument.deviceId], [null]])
    expect(onPresetLoaded).toHaveBeenCalledWith()
    expect(onChannelChange).toHaveBeenCalledWith('instrument')
    expect(hook.result.current.presetId).toBe(preset.id)

    // Its effects taken off the channel: no longer the preset.
    act(() => engine.setEffects('instrument', []))
    expect(hook.result.current.presetId).toBeNull()
    act(() => engine.setEffects('instrument', preset.effects.map((effect) => effect.deviceId)))
    expect(hook.result.current.presetId).toBe(preset.id)

    // Another instrument under the keys, by an undo say: its effects alone are not the preset.
    act(() => engine.setInstrumentId('string-machine'))
    expect(hook.result.current.presetId).toBeNull()
    act(() => engine.setInstrumentId(preset.instrument.deviceId))
    expect(hook.result.current.presetId).toBe(preset.id)

    // Another instrument picked in the list.
    act(() => hook.result.current.clearPreset())
    expect(hook.result.current.presetId).toBeNull()
  })

  it('loads in the name of whoever asked, so an agent\'s load is the agent\'s edit', async () => {
    const { engine, hook } = setup()
    await act(() => hook.result.current.loadPreset(preset, AGENT_AUTHOR))
    expect(engine.loadPreset).toHaveBeenCalledWith(preset, AGENT_AUTHOR)
    await act(() => hook.result.current.loadChain(chain, { channel: 'master', sound: null }, AGENT_AUTHOR))
    expect(engine.loadChain).toHaveBeenCalledWith('master', chain, null, AGENT_AUTHOR)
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
