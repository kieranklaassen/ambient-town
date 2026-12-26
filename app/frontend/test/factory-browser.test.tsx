// @vitest-environment jsdom
//
// The browser's Presets and Chains lists, the Factory tab of its samples, and
// the hooks behind them: the play cell that leads a row is heard first and
// loads nothing, a click picks the row, and the footer's one action loads it.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { act, cleanup, fireEvent, render, renderHook, screen, within } from '@testing-library/react'
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest'

import { AGENT_AUTHOR, type Patch, type PlanarAudio } from '@kieranklaassen/live-mix'
import { resolveInfo } from '@kieranklaassen/live-mix/react'
import { FACTORY_CHAIN_CATEGORIES, FACTORY_PRESET_CATEGORIES } from '@kieranklaassen/live-mix/dsp'

import { MASTER_LIMITER } from '@/audio/arrangement-score'
import { CHAINS, PRESETS, SINE_PRESETS, chainById, instrumentName, type ChainPatch, type PresetPatch } from '@/audio/factory'
import { CHAIN_PACKS, PACKS, PACK_CHAIN_COUNT, PACK_PRESET_COUNT, loadPackChains, loadPacks, packChains, packPresets } from '@/audio/factory-packs'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { soundFamily } from '@/audio/families'
import type { LiveEngine } from '@/audio/live-engine'
import type { ActiveSound, DeviceChannel } from '@/pages/live/device-strip'
import {
  ALL_PACKS,
  CHAIN_GROUPS_FOR,
  CHAIN_PACK_STORAGE_KEY,
  ChainBrowser,
  FACTORY_ONLY,
  FACTORY_SAMPLE_ITEMS,
  PACK_CHOICE_STORAGE_KEY,
  PresetBrowser,
  chainSteps,
} from '@/pages/live/factory-browser'
import PatchBrowser, { ROWS_AT_A_TIME, ROWS_FOUND_AT_FIRST, groupPatches, patchSearchable, type PatchRow } from '@/pages/live/patch-browser'
import { RECENT_STORAGE_KEY, STARRED_STORAGE_KEY, chainKey, resetPickPrefs, sampleKey, soundKey } from '@/pages/live/pick-prefs'
import { searchScore } from '@/pages/live/pick-search'
import SampleBrowser, { formatLength, groupByKind, sampleGroupOf } from '@/pages/live/sample-browser'
import type { Renders } from '@/audio/renders'
import { chainTargetKey, useFactory } from '@/pages/live/use-factory'
import { useFactoryPreview, type FactoryPreview } from '@/pages/live/use-factory-preview'

import { undescribedControls } from './info-coverage'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

/** The browser's own sheet. */
const look = readFileSync(join(dirname(fileURLToPath(import.meta.url)), '../pro/look/browser.css'), 'utf8')

/** Rows a list of `count` shows before it is scrolled: it draws its first rows and the rest as they are reached. */
const drawnAtFirst = (count: number) => Math.min(count, ROWS_AT_A_TIME)

// The packs' presets and their chains are scripts of their own, each fetched once: here before any list is drawn.
beforeAll(async () => {
  await loadPacks()
  await loadPackChains()
})

// A list starts on the factory presets or the factory chains alone unless a test chooses otherwise: what most of these are about.
beforeEach(() => {
  window.localStorage.setItem(PACK_CHOICE_STORAGE_KEY, FACTORY_ONLY)
  window.localStorage.setItem(CHAIN_PACK_STORAGE_KEY, FACTORY_ONLY)
})

afterEach(async () => {
  cleanup()
  // Stars and recent picks are the page's own: each test starts with none.
  window.localStorage.clear()
  resetPickPrefs()
  // Most tests here draw and read with no wait, so the file ran as one turn
  // of the event loop: about a minute on a busy machine, in which the test
  // runner's own messages went unread, and its call back to the runner then
  // timed out ("Timeout calling onTaskUpdate") with every test passed. A turn
  // of the loop after each test lets them through.
  await new Promise((resolve) => setTimeout(resolve, 0))
})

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

describe('groupPatches and patchSearchable', () => {
  it('puts rows under their category in the bank\u2019s order and leaves empty ones out', () => {
    const groups = groupPatches(ROWS, [...CATEGORIES, { id: 'bell', label: 'Bells' }])
    expect(groups.map((group) => group.label)).toEqual(['Pads', 'Keys'])
    expect(groups[0].rows.map((row) => row.patch.id)).toEqual(['warm', 'glass'])
  })

  it('still lists a row whose category the bank does not name', () => {
    const groups = groupPatches([...ROWS, { patch: patch('odd', 'user') }], CATEGORIES)
    expect(groups.map((group) => group.label)).toEqual(['Pads', 'Keys', 'user'])
  })

  it('is found by every word in its name, its detail, its category and its description, the name first', () => {
    const [felt, warm] = ROWS
    const score = (row: PatchRow<Patch>, label: string, query: string) => searchScore(patchSearchable(row, label), query)
    expect(score(felt, 'Keys', '')).toBe(0)
    expect(score(felt, 'Keys', 'FELT')).toBe(0)
    expect(score(felt, 'Keys', 'upright')).toBe(1)
    expect(score(felt, 'Keys', 'keys piano')).toBe(2)
    expect(score(felt, 'Keys', 'soft felt')).toBe(2)
    expect(score(warm, 'Pads', 'ember')).toBe(2)
    expect(score(warm, 'Pads', 'ember piano')).toBeNull()
  })

  it('is found by the effects a chain is made of', () => {
    const chain: PatchRow<Patch> = { patch: patch('wash', 'echo', 'Tape echo wash'), steps: ['Tape Echo', 'Tides FDN Reverb'] }
    expect(searchScore(patchSearchable(chain, 'Echo'), 'tides')).toBe(2)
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
        pickKey={soundKey}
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
    // Nothing is picked to begin with: there is no footer, and the list says in the info view how a row is picked and loaded.
    expect(screen.queryByTestId('preset-footer')).toBeNull()
    expect(resolveInfo(screen.getByTestId('preset-list'))?.text).toContain('A click on a row picks it and opens it at the foot of the list; a double-click loads it outright.')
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
        pickKey={soundKey}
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

  it('says what a click and a double-click do at the foot until a row is picked, and only what they do now', () => {
    const hint = () => screen.queryByTestId('preset-footer-hint')?.textContent
    const { pick, container } = setup({ previewMode: true })
    expect(hint()).toBe('A click plays it, a double-click loads it.')
    expect(undescribedControls(container)).toEqual([])
    pick('felt')
    expect(hint()).toBeUndefined()
    cleanup()
    setup()
    expect(hint()).toBe('A click picks it, a double-click loads it.')
    // With no row to press there is nothing to say of one.
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'no such preset' } })
    expect(hint()).toBeUndefined()
    cleanup()
    setup({ previewMode: true, canLoad: false })
    expect(hint()).toBe('A click plays it.')
    cleanup()
    setup({ previewMode: true, enabled: false })
    expect(hint()).toBe('A click picks it.')
  })

  it('says what a run of rows have in common on the first of them and on every eighth after it, and keeps it on each for the hand', () => {
    const names = Array.from({ length: 10 }, (_, at) => `Pad ${at}`)
    const rows: PatchRow<Patch>[] = [...names.map((name) => ({ patch: patch(name, 'pad', name), detail: 'Ember' })), { patch: patch('other', 'pad', 'Other'), detail: 'Wavetable' }]
    setup({ rows })
    const details = screen.getAllByTestId('preset-row').map((item) => item.querySelector<HTMLElement>('.al-row__detail')!)
    expect(details.map((detail) => detail.textContent)).toEqual(rows.map((row) => row.detail))
    expect(details.map((detail) => !detail.hasAttribute('data-said'))).toEqual([true, false, false, false, false, false, false, false, true, false, true])
    expect(look).toMatch(/\.al-row:not\(:hover, :focus-within, \.al-row--chosen\) \.al-row__detail\[data-said\] \{\s*opacity: 0;/)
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

  it('counts the rows of each group in its header, and what a search found beside the field', () => {
    setup()
    const search = screen.getByTestId('patch-filter') as HTMLInputElement
    // At rest the field says how many there are to search, and there is no count yet.
    expect(search.placeholder).toBe('Search 3 presets')
    expect(search.getAttribute('aria-label')).toBe('Search presets')
    expect(screen.queryByTestId('patch-count')).toBeNull()
    expect(screen.getAllByTestId('group-count').map((count) => count.textContent)).toEqual(['2', '1'])
    fireEvent.change(search, { target: { value: 'glass' } })
    expect(screen.getByTestId('patch-count').textContent).toBe('1 of 3')
    fireEvent.change(search, { target: { value: 'pad' } })
    expect(screen.getByTestId('patch-count').textContent).toBe('2 of 3')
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

  it('shows every match as one flat list while a search is typed, folded or not, best match first', () => {
    setup()
    const [pads] = screen.getAllByTestId('preset-group')
    fireEvent.click(pads)
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'glass' } })
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['glass'])
    // The group heads drop away while something is typed.
    expect(screen.queryByTestId('preset-group')).toBeNull()
    expect(screen.queryAllByRole('heading')).toHaveLength(0)
    // A name that starts with the word leads, then names that hold it, then rows found by something else.
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'felt' } })
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['felt'])
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'pad' } })
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['warm', 'glass'])
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'wa' } })
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['warm', 'glass'])
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: '' } })
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['felt'])
  })

  it('draws the letters a search found in a name in the accent', () => {
    const { row } = setup()
    expect(row('warm').querySelector('mark')).toBeNull()
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'PAD' } })
    expect([...row('warm').querySelectorAll('mark')].map((mark) => mark.textContent)).toEqual(['pad'])
    expect(row('warm').textContent).toContain('Warm pad')
    // Found by its instrument, not its name: nothing in the name is lit.
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'wavetable' } })
    expect(row('glass').querySelector('mark')).toBeNull()
  })

  it('keeps the search on an Escape that only calls off a word being composed in it', () => {
    setup()
    const search = screen.getByTestId('patch-filter') as HTMLInputElement
    fireEvent.change(search, { target: { value: 'glass' } })
    // What a browser sends while an input method is putting a word together.
    fireEvent.keyDown(search, { key: 'Escape', isComposing: true })
    expect(search.value).toBe('glass')
    expect(screen.getAllByTestId('preset-row')).toHaveLength(1)
  })

  it('clears the search with Escape in the field, and with the cell that shows once something is typed', () => {
    setup()
    const search = screen.getByTestId('patch-filter') as HTMLInputElement
    expect(screen.queryByTestId('patch-filter-clear')).toBeNull()
    fireEvent.change(search, { target: { value: 'glass' } })
    expect(screen.getAllByTestId('preset-row')).toHaveLength(1)
    fireEvent.keyDown(search, { key: 'Escape' })
    expect(search.value).toBe('')
    expect(screen.getAllByTestId('preset-row')).toHaveLength(3)

    fireEvent.change(search, { target: { value: 'glass' } })
    const clear = screen.getByTestId('patch-filter-clear')
    expect(clear.title).toContain('Clear the search')
    fireEvent.click(clear)
    expect(search.value).toBe('')
    expect(screen.queryByTestId('patch-filter-clear')).toBeNull()
  })

  const kindCells = () => within(screen.getByTestId('preset-jump')).getAllByRole('button') as HTMLButtonElement[]
  const kindCounts = () => kindCells().map((cell) => `${cell.firstChild!.textContent} ${within(cell).getByTestId('kind-count').textContent}`)
  const chip = (id: string) => screen.getByTestId(`preset-scope-${id}`) as HTMLButtonElement
  const chipCount = (id: string) => within(chip(id)).getByTestId('chip-count').textContent
  const ids = () => screen.queryAllByTestId('preset-row').map((item) => item.dataset.patchId)

  it('lists every kind at the end of the line of kinds, for the ones the line has no room to show', () => {
    setup()
    const menu = screen.getByTestId('preset-jump-menu') as HTMLSelectElement
    expect([...menu.options].map((option) => option.textContent)).toEqual(['Every kind', 'Pads · 2', 'Keys · 1'])
    expect(menu.value).toBe('')
    expect(menu.getAttribute('data-lm-info-title')).toBe('Every kind')

    // A pick there is a press on that kind's chip.
    fireEvent.change(menu, { target: { value: 'bank-keys' } })
    expect(screen.getByTestId('preset-jump-bank-keys').getAttribute('aria-pressed')).toBe('true')
    expect(ids()).toEqual(['felt'])
    expect(menu.value).toBe('bank-keys')

    fireEvent.change(menu, { target: { value: '' } })
    expect(kindCells().every((cell) => cell.getAttribute('aria-pressed') === 'false')).toBe(true)
    expect(ids()).toEqual(['warm', 'glass', 'felt'])

    // The search, the pack, what narrows the list and the kinds are one head, as the Samples list has.
    const head = screen.getByTestId('preset-head')
    for (const id of ['patch-filter', 'preset-scope', 'preset-jump']) expect(within(head).getByTestId(id)).toBeTruthy()
    // A press on a chip that is on shows every kind again: the info view says so, and the head has no sentence for it.
    expect(screen.getByTestId('preset-jump-bank-keys').getAttribute('data-lm-info')).toContain('another press shows every kind again')
  })

  it('has a cell per kind with its count: a click shows that kind alone, another click all again', () => {
    setup()
    expect(kindCounts()).toEqual(['Pads 2', 'Keys 1'])
    const lit = () => kindCells().filter((cell) => cell.getAttribute('aria-pressed') === 'true').map((cell) => cell.firstChild!.textContent)
    expect(lit()).toEqual([])
    for (const cell of kindCells()) expect(cell.title).not.toBe('')

    fireEvent.click(screen.getByTestId('preset-jump-bank-keys'))
    expect(lit()).toEqual(['Keys'])
    expect(ids()).toEqual(['felt'])
    expect(headings()).toEqual(['Keys'])

    fireEvent.click(screen.getByTestId('preset-jump-bank-pad'))
    expect(lit()).toEqual(['Pads'])
    expect(ids()).toEqual(['warm', 'glass'])

    fireEvent.click(screen.getByTestId('preset-jump-bank-pad'))
    expect(lit()).toEqual([])
    expect(ids()).toEqual(['warm', 'glass', 'felt'])
  })

  it('counts each kind for what is typed, and dims a kind with nothing in it', () => {
    setup()
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'glass' } })
    expect(kindCounts()).toEqual(['Pads 1', 'Keys 0'])
    const keys = screen.getByTestId('preset-jump-bank-keys') as HTMLButtonElement
    expect(keys.disabled).toBe(true)
    fireEvent.click(keys)
    expect(ids()).toEqual(['glass'])
    // A kind that is lit can always be let go, even once the search empties it.
    fireEvent.click(screen.getByTestId('preset-jump-bank-pad'))
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'felt' } })
    expect(kindCounts()).toEqual(['Pads 0', 'Keys 1'])
    expect(ids()).toEqual([])
    expect((screen.getByTestId('preset-jump-bank-pad') as HTMLButtonElement).disabled).toBe(false)
    fireEvent.click(screen.getByTestId('preset-jump-bank-pad'))
    expect(ids()).toEqual(['felt'])
  })

  const EMBER = {
    label: 'Ember',
    title: 'The sounds made for Ember',
    has: (row: PatchRow<Patch>) => row.detail === 'Ember',
    rest: 'in other instruments',
  }

  it('starts on All where there is no context chip, and counts each chip', () => {
    setup()
    expect(screen.queryByTestId('preset-scope-context')).toBeNull()
    expect(chip('all').getAttribute('aria-pressed')).toBe('true')
    expect(chipCount('all')).toBe('3')
    // Nothing starred or loaded yet: those chips are dim.
    expect(chip('recent').disabled).toBe(true)
    expect(chip('starred').disabled).toBe(true)
    expect(screen.queryByTestId('preset-more')).toBeNull()
  })

  it('starts on All beside a context chip that narrows; the chip on, the last row offers what it leaves out', () => {
    setup({ context: EMBER })
    expect(chip('context').textContent).toBe('Ember 1')
    expect(chip('context').getAttribute('aria-pressed')).toBe('false')
    expect(chip('all').getAttribute('aria-pressed')).toBe('true')
    expect(screen.queryByTestId('preset-more')).toBeNull()
    fireEvent.click(chip('context'))
    expect(chip('context').getAttribute('aria-pressed')).toBe('true')
    expect(chip('all').getAttribute('aria-pressed')).toBe('false')
    expect(chipCount('all')).toBe('3')
    expect(ids()).toEqual(['warm'])
    expect(kindCounts()).toEqual(['Pads 1', 'Keys 0'])
    const more = screen.getByTestId('preset-more')
    expect(more.textContent).toBe('2 in other instrumentsshow all')
    // It is the last thing in the list.
    expect(screen.getByTestId('preset-list').lastElementChild).toBe(more)

    // The counts follow the search, and the last row counts what the chip hides of it.
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'pad' } })
    expect(chipCount('context')).toBe('1')
    expect(chipCount('all')).toBe('2')
    expect(screen.getByTestId('patch-count').textContent).toBe('1 of 3')
    expect(screen.getByTestId('preset-more').textContent).toContain('1 in other instruments')

    // Show all switches to All and keeps what is typed.
    fireEvent.click(screen.getByTestId('preset-more'))
    expect(chip('all').getAttribute('aria-pressed')).toBe('true')
    expect((screen.getByTestId('patch-filter') as HTMLInputElement).value).toBe('pad')
    expect(ids()).toEqual(['warm', 'glass'])
    expect(screen.queryByTestId('preset-more')).toBeNull()
  })

  it('still offers the rest when the context chip holds no match for what is typed', () => {
    setup({ context: EMBER })
    fireEvent.click(chip('context'))
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'felt' } })
    expect(ids()).toEqual([])
    expect(chipCount('context')).toBe('0')
    expect(chip('context').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('preset-more').textContent).toContain('1 in other instruments')
  })

  it('dims the context chip and turns All on where the context holds nothing', () => {
    setup({ context: { ...EMBER, label: 'Drone', has: () => false } })
    expect(chip('context').disabled).toBe(true)
    expect(chipCount('context')).toBe('0')
    expect(chip('all').getAttribute('aria-pressed')).toBe('true')
    expect(ids()).toEqual(['warm', 'glass', 'felt'])
    expect(screen.queryByTestId('preset-more')).toBeNull()
  })

  it('puts the context\u2019s groups first where the chip leads rather than narrows', () => {
    setup({ context: { label: 'For Keys', title: 'Keys first', has: (row) => row.patch.category === 'keys', lead: ['keys'] } })
    expect(chip('context').getAttribute('aria-pressed')).toBe('true')
    expect(chipCount('context')).toBe('1')
    expect(headings()).toEqual(['Keys', 'Pads'])
    expect(ids()).toEqual(['felt', 'warm', 'glass'])
    // Nothing is hidden, so there is nothing to offer.
    expect(screen.queryByTestId('preset-more')).toBeNull()
    fireEvent.click(chip('all'))
    expect(headings()).toEqual(['Pads', 'Keys'])
  })

  it('stars a row from its star cell without picking or playing it, and keeps the star over a remount', () => {
    const first = setup({ previewMode: true })
    const star = () => within(first.row('glass')).getByTestId('preset-star')
    expect(star().getAttribute('aria-pressed')).toBe('false')
    expect(star().title).toContain('Star it')
    fireEvent.click(star())
    expect(star().getAttribute('aria-pressed')).toBe('true')
    expect(first.onPreview).not.toHaveBeenCalled()
    expect(first.row('glass').dataset.picked).toBeUndefined()
    fireEvent.doubleClick(star())
    expect(first.onLoad).not.toHaveBeenCalled()
    expect(chipCount('starred')).toBe('1')
    fireEvent.click(chip('starred'))
    expect(ids()).toEqual(['glass'])
    first.unmount()

    // A new page reads the stars back from the browser's storage.
    resetPickPrefs()
    const second = setup()
    expect(within(second.row('glass')).getByTestId('preset-star').getAttribute('aria-pressed')).toBe('true')
    expect(within(second.row('warm')).getByTestId('preset-star').getAttribute('aria-pressed')).toBe('false')
    expect(chipCount('starred')).toBe('1')
    // Taking the last star off while Starred is on says so.
    fireEvent.click(chip('starred'))
    fireEvent.click(within(second.row('glass')).getByTestId('preset-star'))
    expect(within(screen.getByTestId('preset-list')).getByText('Nothing starred yet. The star at the end of a row puts it here.')).toBeTruthy()
    // The one thing to do about it brings the rows back.
    fireEvent.click(screen.getByTestId('empty-list-way'))
    expect(chip('all').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getAllByTestId('preset-row').length).toBeGreaterThan(0)
  })

  it('fills Recent with what is loaded, newest first, from the footer or a double-click', () => {
    const { pick, row, onLoad } = setup()
    // Picking alone is not loading.
    const load = pick('warm')
    expect(chip('recent').disabled).toBe(true)
    fireEvent.click(load)
    expect(onLoad).toHaveBeenCalledTimes(1)
    expect(chipCount('recent')).toBe('1')
    fireEvent.doubleClick(within(row('felt')).getByTestId('preset-pick'))
    expect(chipCount('recent')).toBe('2')
    fireEvent.click(chip('recent'))
    // One list, newest first, with no group heads.
    expect(ids()).toEqual(['felt', 'warm'])
    expect(screen.queryAllByRole('heading')).toHaveLength(0)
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

  it('walks the rows with up and down, each picked and, with Preview on, heard as it is landed on', () => {
    const { onPreview, onLoad } = setup({ previewMode: true })
    const list = screen.getByTestId('preset-list')
    const order = screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId!)
    const picked = () => screen.getAllByTestId('preset-row').find((item) => item.dataset.picked)?.dataset.patchId
    expect(list.tabIndex).toBe(0)
    // Nothing picked yet: down starts at the top.
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    expect(picked()).toBe(order[0])
    expect(onPreview).toHaveBeenLastCalledWith(expect.objectContaining({ id: order[0] }))
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    expect(picked()).toBe(order[1])
    expect(onPreview).toHaveBeenLastCalledWith(expect.objectContaining({ id: order[1] }))
    fireEvent.keyDown(list, { key: 'ArrowUp' })
    expect(picked()).toBe(order[0])
    // The top is the top: up stays there and asks for nothing again.
    fireEvent.keyDown(list, { key: 'ArrowUp' })
    expect(picked()).toBe(order[0])
    expect(onPreview).toHaveBeenCalledTimes(3)
    expect(onLoad).not.toHaveBeenCalled()
  })

  it('passes over the rows of a folded group, and only picks while Preview is off', () => {
    const { onPreview } = setup({ previewMode: false })
    const list = screen.getByTestId('preset-list')
    const all = screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId!)
    fireEvent.click(screen.getAllByTestId('preset-group')[0])
    const left = screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId!)
    expect(left.length).toBeLessThan(all.length)
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    expect(screen.getAllByTestId('preset-row').find((item) => item.dataset.picked)?.dataset.patchId).toBe(left[0])
    expect(onPreview).not.toHaveBeenCalled()
  })

  it('hears the picked row on Shift+Return, as Space does, and loads nothing', () => {
    const page = vi.fn()
    window.addEventListener('keydown', page)
    try {
      const { onPreview, onLoad, row } = setup({ previewMode: false })
      const list = screen.getByTestId('preset-list')
      fireEvent.click(within(row('glass')).getByTestId('preset-pick'))
      fireEvent.keyDown(list, { key: 'Enter', shiftKey: true })
      expect(onPreview).toHaveBeenCalledTimes(1)
      expect(onPreview).toHaveBeenLastCalledWith(expect.objectContaining({ id: 'glass' }))
      // Held down, it is one press; and the page hears neither.
      fireEvent.keyDown(list, { key: 'Enter', shiftKey: true, repeat: true })
      expect(onPreview).toHaveBeenCalledTimes(1)
      expect(onLoad).not.toHaveBeenCalled()
      expect(page).not.toHaveBeenCalled()
      // Every other shifted key is someone else's: Shift+Space is the transport's, and goes on to the page.
      fireEvent.keyDown(list, { key: ' ', code: 'Space', shiftKey: true })
      expect(onPreview).toHaveBeenCalledTimes(1)
      expect(page).toHaveBeenCalledTimes(1)
      // On a cell reached with Tab the shifted Return is the cell's own, as its Space is.
      fireEvent.keyDown(within(row('glass')).getByTestId('preset-star'), { key: 'Enter', shiftKey: true })
      expect(onPreview).toHaveBeenCalledTimes(1)
      expect(onLoad).not.toHaveBeenCalled()
    } finally {
      window.removeEventListener('keydown', page)
    }
  })

  it('plays and stops the picked row with Space in the list, loads it with Return, and keeps both from the page', () => {
    const page = vi.fn()
    window.addEventListener('keydown', page)
    try {
      const { onPreview, onStopPreview, onLoad, row } = setup({ previewMode: false })
      const list = screen.getByTestId('preset-list')
      fireEvent.click(within(row('glass')).getByTestId('preset-pick'))
      fireEvent.keyDown(list, { key: ' ', code: 'Space' })
      expect(onPreview).toHaveBeenCalledTimes(1)
      expect(onPreview).toHaveBeenLastCalledWith(expect.objectContaining({ id: 'glass' }))
      // Held down, it does not start over and over.
      fireEvent.keyDown(list, { key: ' ', code: 'Space', repeat: true })
      expect(onPreview).toHaveBeenCalledTimes(1)
      fireEvent.keyDown(list, { key: 'Enter' })
      expect(onLoad).toHaveBeenCalledTimes(1)
      expect(onLoad).toHaveBeenLastCalledWith(expect.objectContaining({ id: 'glass' }))
      // The transport's Space and the stroke's arrows never hear of these.
      fireEvent.keyDown(list, { key: 'ArrowDown' })
      expect(page).not.toHaveBeenCalled()
      // A key the list has no use for goes on to the page.
      fireEvent.keyDown(list, { key: 'b' })
      expect(page).toHaveBeenCalledTimes(1)
      // Space on a cell reached with Tab is that cell's own: not the list's, and not the transport's.
      fireEvent.keyDown(within(row('glass')).getByTestId('preset-star'), { key: ' ', code: 'Space' })
      expect(onPreview).toHaveBeenCalledTimes(1)
      expect(onStopPreview).not.toHaveBeenCalled()
      expect(page).toHaveBeenCalledTimes(1)
      // A click on the play cell or the star leaves the keys with the list, though neither click reaches the row.
      for (const cell of ['preset-play', 'preset-star']) {
        within(row('glass')).getByTestId(cell).focus()
        fireEvent.click(within(row('glass')).getByTestId(cell))
        expect(document.activeElement).toBe(list)
      }
    } finally {
      window.removeEventListener('keydown', page)
    }
  })

  it('leaves Left and Right to the page in a list whose rows hold no rows: there they nudge a stroke', () => {
    const page = vi.fn()
    window.addEventListener('keydown', page)
    try {
      const { row } = setup({ previewMode: false })
      const list = screen.getByTestId('preset-list')
      fireEvent.click(within(row('glass')).getByTestId('preset-pick'))
      expect(fireEvent.keyDown(list, { key: 'ArrowRight' })).toBe(true)
      expect(fireEvent.keyDown(list, { key: 'ArrowLeft' })).toBe(true)
      expect(page).toHaveBeenCalledTimes(2)
    } finally {
      window.removeEventListener('keydown', page)
    }
  })

  it('loads with Return from the row\u2019s own name too, where a click or Tab leaves the focus', () => {
    const { onLoad, onPreview, row } = setup({ previewMode: false })
    const name = within(row('glass')).getByTestId('preset-pick')
    fireEvent.click(name)
    // Not cancelled, Return on a button would click it: pick again, load nothing.
    expect(fireEvent.keyDown(name, { key: 'Enter' })).toBe(false)
    expect(onLoad).toHaveBeenCalledTimes(1)
    expect(onLoad).toHaveBeenLastCalledWith(expect.objectContaining({ id: 'glass' }))
    expect(fireEvent.keyDown(name, { key: ' ', code: 'Space' })).toBe(false)
    expect(onPreview).toHaveBeenCalledTimes(1)
  })

  it('picks the row whose play cell is pressed, so Return loads what is being heard', () => {
    const { onLoad, onPreview, row } = setup({ previewMode: false })
    const list = screen.getByTestId('preset-list')
    // Another row was picked before.
    fireEvent.click(within(row('warm')).getByTestId('preset-pick'))
    fireEvent.click(within(row('glass')).getByTestId('preset-play'))
    expect(onPreview).toHaveBeenCalledExactlyOnceWith(ROWS[2].patch)
    expect(row('glass').dataset.picked).toBe('true')
    expect(row('warm').dataset.picked).toBeUndefined()
    // The footer is the heard row's, and the keys are the list's.
    expect(screen.getByTestId('preset-footer').textContent).toContain('Glass pad')
    expect(document.activeElement).toBe(list)
    expect(fireEvent.keyDown(list, { key: 'Enter' })).toBe(false)
    expect(onLoad).toHaveBeenCalledExactlyOnceWith(ROWS[2].patch)
    expect(resolveInfo(within(row('glass')).getByTestId('preset-play'))!.text).toContain('Return then loads what you are hearing')
  })

  it('loads the row of a play cell reached with Tab on Return, and leaves Space to the cell', () => {
    const { onLoad, onPreview, row } = setup({ previewMode: false })
    const play = within(row('felt')).getByTestId('preset-play')
    // Not cancelled, Return on the cell would press it: play, load nothing.
    expect(fireEvent.keyDown(play, { key: 'Enter' })).toBe(false)
    expect(onLoad).toHaveBeenCalledExactlyOnceWith(ROWS[0].patch)
    expect(onPreview).not.toHaveBeenCalled()
    expect(row('felt').dataset.picked).toBe('true')
    expect(fireEvent.keyDown(play, { key: ' ', code: 'Space' })).toBe(true)
    expect(onLoad).toHaveBeenCalledTimes(1)
    // The star keeps its own Return.
    expect(fireEvent.keyDown(within(row('felt')).getByTestId('preset-star'), { key: 'Enter' })).toBe(true)
    expect(onLoad).toHaveBeenCalledTimes(1)
  })

  it('hands the keys back to the list from Audition, so Return loads and does not press Audition again', () => {
    const { onLoad, onPreview, onStopPreview, pick } = setup({ previewMode: false })
    pick('glass')
    const audition = screen.getByTestId('preset-audition')
    audition.focus()
    fireEvent.click(audition)
    expect(onPreview).toHaveBeenCalledExactlyOnceWith(ROWS[2].patch)
    const list = screen.getByTestId('preset-list')
    expect(document.activeElement).toBe(list)
    fireEvent.keyDown(list, { key: 'Enter' })
    expect(onLoad).toHaveBeenCalledExactlyOnceWith(ROWS[2].patch)
    expect(onPreview).toHaveBeenCalledTimes(1)
    expect(onStopPreview).not.toHaveBeenCalled()
  })

  it('loads the picked row on Return though its group is folded under its header', () => {
    const { onLoad, pick } = setup({ previewMode: false })
    pick('glass')
    fireEvent.click(screen.getAllByTestId('preset-group')[0])
    expect(screen.queryAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['felt'])
    // The footer still has it, and so has Return.
    fireEvent.keyDown(screen.getByTestId('preset-list'), { key: 'Enter' })
    expect(onLoad).toHaveBeenCalledExactlyOnceWith(ROWS[2].patch)
  })

  it('loads nothing on Return where the picked row has nowhere to load', () => {
    const { onLoad, row } = setup({ canLoad: false })
    fireEvent.click(within(row('glass')).getByTestId('preset-play'))
    fireEvent.keyDown(screen.getByTestId('preset-list'), { key: 'Enter' })
    expect(onLoad).not.toHaveBeenCalled()
    // And the play cell does not promise it.
    expect(resolveInfo(within(row('glass')).getByTestId('preset-play'))!.text).not.toContain('Return')
  })

  it('goes from the search into the list with Return or Down, onto the best match, and loads on the next Return', () => {
    const page = vi.fn()
    window.addEventListener('keydown', page)
    try {
      const { onLoad, onPreview, row } = setup({ previewMode: true })
      const search = screen.getByTestId('patch-filter')
      const list = screen.getByTestId('preset-list')
      fireEvent.change(search, { target: { value: 'pad' } })
      search.focus()
      expect(fireEvent.keyDown(search, { key: 'Enter' })).toBe(false)
      expect(document.activeElement).toBe(list)
      // The first row found is picked and, with Preview on, heard; nothing is loaded yet.
      const first = screen.getAllByTestId('preset-row')[0].dataset.patchId!
      expect(row(first).dataset.picked).toBe('true')
      expect(onPreview).toHaveBeenCalledExactlyOnceWith(expect.objectContaining({ id: first }))
      expect(onLoad).not.toHaveBeenCalled()
      fireEvent.keyDown(list, { key: 'Enter' })
      expect(onLoad).toHaveBeenCalledExactlyOnceWith(expect.objectContaining({ id: first }))
      // A row already picked and still listed stays picked: Down only hands the keys over.
      search.focus()
      expect(fireEvent.keyDown(search, { key: 'ArrowDown' })).toBe(false)
      expect(document.activeElement).toBe(list)
      expect(row(first).dataset.picked).toBe('true')
      expect(onPreview).toHaveBeenCalledTimes(1)
      // Neither key reached the page: Down nudges no stroke behind the field.
      expect(page).not.toHaveBeenCalled()
      expect(resolveInfo(search)!.text).toContain('Return or Down goes on into the list')
    } finally {
      window.removeEventListener('keydown', page)
    }
  })

  it('stops with Space a row started from its own play cell, though another is the picked one', () => {
    const { onPreview, onStopPreview, row } = setup({ previewingId: 'warm' })
    fireEvent.click(within(row('glass')).getByTestId('preset-pick'))
    onPreview.mockClear()
    fireEvent.keyDown(screen.getByTestId('preset-list'), { key: ' ', code: 'Space' })
    expect(onStopPreview).toHaveBeenCalledTimes(1)
    expect(onPreview).not.toHaveBeenCalled()
  })

  it('keeps its keys when a search leaves it empty: Space still stops what sounds and nothing reaches the page', () => {
    const page = vi.fn()
    window.addEventListener('keydown', page)
    try {
      const { onStopPreview, onPreview } = setup({ previewingId: 'warm' })
      fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'no such sound' } })
      expect(screen.queryAllByTestId('preset-row')).toHaveLength(0)
      const list = screen.getByTestId('preset-list')
      fireEvent.keyDown(list, { key: ' ', code: 'Space' })
      expect(onStopPreview).toHaveBeenCalledTimes(1)
      fireEvent.keyDown(list, { key: 'ArrowDown' })
      expect(onPreview).not.toHaveBeenCalled()
      expect(page).not.toHaveBeenCalled()
      // Shift+Space is the transport's Continue wherever the focus is.
      fireEvent.keyDown(list, { key: ' ', code: 'Space', shiftKey: true })
      expect(page).toHaveBeenCalledTimes(1)
    } finally {
      window.removeEventListener('keydown', page)
    }
  })

  it('stops with Space the row that sounds', () => {
    const { onPreview, onStopPreview, row } = setup({ previewingId: 'glass' })
    fireEvent.click(within(row('glass')).getByTestId('preset-pick'))
    onPreview.mockClear()
    fireEvent.keyDown(screen.getByTestId('preset-list'), { key: ' ', code: 'Space' })
    expect(onStopPreview).toHaveBeenCalledTimes(1)
    expect(onPreview).not.toHaveBeenCalled()
  })

  it('with Preview off, a click on a row only picks; the play cell still sounds it', () => {
    const { onPreview, row } = setup({ previewMode: false })
    fireEvent.click(within(row('warm')).getByTestId('preset-pick'))
    expect(row('warm').dataset.picked).toBe('true')
    expect(onPreview).not.toHaveBeenCalled()
    fireEvent.click(within(row('warm')).getByTestId('preset-play'))
    expect(onPreview).toHaveBeenCalledWith(ROWS[1].patch)
  })

  it('searches the list and says when nothing matches', () => {
    setup({ error: 'It would not load' })
    expect(screen.getByTestId('patch-error').textContent).toBe('It would not load')
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'pad wavetable' } })
    expect(screen.getAllByTestId('preset-row').map((item) => item.dataset.patchId)).toEqual(['glass'])
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'tuba' } })
    expect(screen.queryAllByTestId('preset-row')).toHaveLength(0)
    expect(within(screen.getByTestId('preset-list')).getByText('No “tuba” in the presets.')).toBeTruthy()
    expect(screen.getByTestId('empty-list-way').textContent).toBe('Clear the search')
    fireEvent.click(screen.getByTestId('empty-list-way'))
    expect((screen.getByTestId('patch-filter') as HTMLInputElement).value).toBe('')
    expect(screen.getAllByTestId('preset-row').length).toBeGreaterThan(1)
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
        pickKey={soundKey}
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

  it('picks what was just made in words, as a click on its row would, without loading or sounding it', () => {
    const { onLoad, onPreview, row } = setup({ made: MADE, onDelete: vi.fn(), reveal: 'made-night-bell' })
    expect(row('made-night-bell').dataset.picked).toBe('true')
    expect(row('made-tape-pad').dataset.picked).toBeUndefined()
    // The footer has it open, with its one action.
    expect(screen.getByTestId('preset-load').textContent).toBe('Load onto Keys')
    expect(onLoad).not.toHaveBeenCalled()
    expect(onPreview).not.toHaveBeenCalled()
    // Another row picked by hand after that is the one picked.
    fireEvent.click(within(row('warm')).getByTestId('preset-pick'))
    expect(row('warm').dataset.picked).toBe('true')
    expect(row('made-night-bell').dataset.picked).toBeUndefined()
  })

  it('filters made rows with the rest, and finds them all by the word Made', () => {
    setup({ made: MADE, onDelete: vi.fn() })
    const filter = (value: string) =>
      fireEvent.change(screen.getByTestId('patch-filter'), { target: { value } })

    const kinds = () =>
      within(screen.getByTestId('preset-jump'))
        .getAllByRole('button')
        .map((cell) => cell.textContent)
    expect(kinds()).toEqual(['Made2', 'Pads2', 'Keys1'])
    filter('made')
    expect(rowIds()).toEqual(['made-tape-pad', 'made-night-bell'])
    expect(kinds()).toEqual(['Made2', 'Pads0', 'Keys0'])
    filter('worn tape')
    expect(rowIds()).toEqual(['made-tape-pad'])
    // Nothing made matches: its kind cell counts none.
    filter('glass')
    expect(rowIds()).toEqual(['glass'])
    expect(kinds()).toEqual(['Made0', 'Pads1', 'Keys0'])
    filter('pad')
    expect(rowIds()).toEqual(['made-tape-pad', 'warm', 'glass'])
    // Made is a kind like the others: its cell shows what was made alone.
    filter('')
    fireEvent.click(screen.getByTestId('preset-jump-made'))
    expect(headings()).toEqual(['Made'])
    expect(rowIds()).toEqual(['made-tape-pad', 'made-night-bell'])
  })

  it('says there are none only when neither the bank nor Made has any', () => {
    const empty = setup({ rows: [] })
    expect(screen.getByTestId('preset-list').textContent).toBe('No presets here yet.')
    empty.unmount()

    setup({ rows: [], made: MADE })
    expect(headings()).toEqual(['Made'])
    expect(rowIds()).toEqual(['made-tape-pad', 'made-night-bell'])
    fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'tuba' } })
    expect(within(screen.getByTestId('preset-list')).getByText('No “tuba” in the presets.')).toBeTruthy()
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

  describe('with more rows than it draws at first', () => {
    // A first group that fills the first lot of rows exactly, then two small groups.
    const BROAD = [
      { id: 'pad', label: 'Pads' },
      { id: 'keys', label: 'Keys' },
      { id: 'bell', label: 'Bells' },
    ]
    const many = (): PatchRow<Patch>[] => [
      ...Array.from({ length: ROWS_AT_A_TIME }, (_, at) => ({ patch: patch(`pad-${at}`, 'pad', `Pad ${at}`) })),
      ...Array.from({ length: 3 }, (_, at) => ({ patch: patch(`key-${at}`, 'keys', `Key ${at}`) })),
      ...Array.from({ length: 2 }, (_, at) => ({ patch: patch(`bell-${at}`, 'bell', `Bell ${at}`) })),
    ]
    const groupsShown = (container: HTMLElement) =>
      [...container.querySelectorAll<HTMLElement>('section[data-group]')].map((section) => section.dataset.group)
    const header = (container: HTMLElement, group: string) =>
      within(container.querySelector<HTMLElement>(`section[data-group="${group}"]`)!).getByTestId('preset-group')

    it('draws the first lot, counts what waits, and a press on the last row draws the next lot', () => {
      const { container } = setup({ rows: many(), categories: BROAD })
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME)
      // Nothing of Pads waits, so the header of Keys is there already, with its rows still to come.
      expect(groupsShown(container)).toEqual(['bank-pad', 'bank-keys'])
      expect(screen.getByTestId('preset-rest').textContent).toContain('5 more below')

      fireEvent.click(screen.getByTestId('preset-rest'))
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME + 5)
      expect(groupsShown(container)).toEqual(['bank-pad', 'bank-keys', 'bank-bell'])
      expect(screen.queryByTestId('preset-rest')).toBeNull()
    })

    it('draws fewer rows at first for what a search found, and a press on the last row a whole lot more', () => {
      const { container } = setup({ rows: many(), categories: BROAD })
      fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'pad' } })
      // One list in place of the groups: every row of it is made anew, so fewer are drawn before the first frame.
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_FOUND_AT_FIRST)
      expect(screen.getByTestId('preset-rest').textContent).toContain(`${ROWS_AT_A_TIME - ROWS_FOUND_AT_FIRST} more below`)
      expect(undescribedControls(container)).toEqual([])
      fireEvent.click(screen.getByTestId('preset-rest'))
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME)
      expect(screen.queryByTestId('preset-rest')).toBeNull()
      // The field emptied, the groups are back with their own first lot.
      fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: '' } })
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME)
      // Another word is another list: it starts from the first rows found again.
      fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'pad 1' } })
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_FOUND_AT_FIRST)
    })

    it('goes to the last row there is on End, the rows that waited drawn first, and back to the first on Home', () => {
      setup({ rows: many(), categories: BROAD })
      const list = screen.getByTestId('preset-list')
      const picked = () => screen.getAllByTestId('preset-row').find((item) => item.dataset.picked)?.dataset.patchId
      expect(fireEvent.keyDown(list, { key: 'End' })).toBe(false)
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME + 5)
      expect(screen.queryByTestId('preset-rest')).toBeNull()
      expect(picked()).toBe('bell-1')
      expect(fireEvent.keyDown(list, { key: 'Home' })).toBe(false)
      expect(picked()).toBe('pad-0')
      // A page is ten rows where the list cannot be measured.
      expect(fireEvent.keyDown(list, { key: 'PageDown' })).toBe(false)
      expect(picked()).toBe('pad-10')
      expect(fireEvent.keyDown(list, { key: 'PageUp' })).toBe(false)
      expect(picked()).toBe('pad-0')
    })

    it('walks on past the last row that is drawn with Down, with no word from the view that its end is near', () => {
      setup({ rows: many(), categories: BROAD })
      const list = screen.getByTestId('preset-list')
      const picked = () => screen.getAllByTestId('preset-row').find((item) => item.dataset.picked)?.dataset.patchId
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME)
      // The first press lands on the first row. Nothing here says the end of what is drawn is in view: the key asks itself.
      for (let step = 0; step < ROWS_AT_A_TIME + 3; step++) fireEvent.keyDown(list, { key: 'ArrowDown' })
      expect(picked()).toBe('key-2')
      expect(screen.queryByTestId('preset-rest')).toBeNull()
    })

    it('passes over a folded group on End, and in a search goes to the last match', () => {
      const { container } = setup({ rows: many(), categories: BROAD })
      const list = screen.getByTestId('preset-list')
      const picked = () => screen.getAllByTestId('preset-row').find((item) => item.dataset.picked)?.dataset.patchId
      fireEvent.click(screen.getByTestId('preset-rest'))
      fireEvent.click(header(container, 'bank-bell'))
      fireEvent.keyDown(list, { key: 'End' })
      expect(picked()).toBe('key-2')
      fireEvent.change(screen.getByTestId('patch-filter'), { target: { value: 'pad' } })
      fireEvent.keyDown(list, { key: 'End' })
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME)
      expect(picked()).toBe(screen.getAllByTestId('preset-row')[ROWS_AT_A_TIME - 1].dataset.patchId)
    })

    it('still shows a folded group that comes right after the rows that are drawn', () => {
      const rows = many()
      const { container, rerender } = setup({ rows, categories: BROAD })
      fireEvent.click(screen.getByTestId('preset-rest'))
      fireEvent.click(header(container, 'bank-keys'))
      expect(header(container, 'bank-keys').getAttribute('aria-expanded')).toBe('false')

      // The same rows handed over anew: the list starts from its first lot again, with Keys still folded.
      const again = (next: PatchRow<Patch>[]) =>
        rerender(
          <PatchBrowser
            noun="preset"
            pickKey={soundKey}
            rows={next}
            categories={BROAD}
            enabled
            loadedOn={NOWHERE}
            loadingId={null}
            previewingId={null}
            renderingId={null}
            onLoad={() => {}}
            onPreview={() => {}}
            onStopPreview={() => {}}
            loadLabel="Load onto Keys"
            loadHint="Puts it on Keys"
          />,
        )
      again([...rows])
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME)
      // Keys draws no rows of its own, so its header is there, and so is the header of Bells; the two bells still wait.
      expect(groupsShown(container)).toEqual(['bank-pad', 'bank-keys', 'bank-bell'])
      expect(screen.getByTestId('preset-rest').textContent).toContain('2 more below')

      fireEvent.click(screen.getByTestId('preset-rest'))
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME + 2)
      fireEvent.click(header(container, 'bank-bell'))

      // With both folded nothing waits, and neither header is lost.
      again([...rows])
      expect(groupsShown(container)).toEqual(['bank-pad', 'bank-keys', 'bank-bell'])
      expect(screen.queryByTestId('preset-rest')).toBeNull()
    })

    it('keeps the header of a group unfolded right after the rows that are drawn', () => {
      const { container } = setup({ rows: many(), categories: BROAD })
      fireEvent.click(header(container, 'bank-keys'))
      expect(header(container, 'bank-keys').getAttribute('aria-expanded')).toBe('false')
      expect(screen.getByTestId('preset-rest').textContent).toContain('2 more below')

      // Unfolded with no room left for its rows: the header that was pressed stays, and its rows wait.
      fireEvent.click(header(container, 'bank-keys'))
      expect(header(container, 'bank-keys').getAttribute('aria-expanded')).toBe('true')
      expect(groupsShown(container)).toEqual(['bank-pad', 'bank-keys'])
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME)
      expect(screen.getByTestId('preset-rest').textContent).toContain('5 more below')

      fireEvent.click(screen.getByTestId('preset-rest'))
      expect(groupsShown(container)).toEqual(['bank-pad', 'bank-keys', 'bank-bell'])
      expect(screen.getAllByTestId('preset-row')).toHaveLength(ROWS_AT_A_TIME + 5)
    })

    it('does not draw a row again when another row is picked', () => {
      const { container, pick } = setup({ rows: many(), categories: BROAD })
      const first = container.querySelector<HTMLElement>('[data-patch-id="pad-0"]')!
      const far = container.querySelector<HTMLElement>('[data-patch-id="pad-150"]')!
      first.dataset.mark = 'kept'
      far.dataset.mark = 'kept'
      pick('pad-150')
      // The same elements, not new ones, and only the picked one says so.
      expect(container.querySelector('[data-patch-id="pad-0"]')).toBe(first)
      expect(first.dataset.mark).toBe('kept')
      expect(first.dataset.picked).toBeUndefined()
      expect(container.querySelector<HTMLElement>('[data-patch-id="pad-150"]')!.dataset.picked).toBe('true')
    })
  })
})

describe('the packs in the Presets list', () => {
  const browser = (
    <PresetBrowser enabled loadedId={null} loadingId={null} preview={IDLE_PREVIEW} error={null} onLoad={() => {}} onPreview={() => {}} />
  )
  const chosen = () => screen.getByTestId('preset-pack') as HTMLSelectElement
  const choose = (pack: string) => fireEvent.change(chosen(), { target: { value: pack } })
  const drawnRows = () => screen.queryAllByTestId('preset-row')
  const searchBox = () => screen.getByTestId('patch-filter') as HTMLInputElement

  it('fetched every pack the library names, with as many presets as it says, apart from the factory presets', () => {
    expect(PACKS.length).toBeGreaterThan(0)
    expect(packPresets()).toHaveLength(PACK_PRESET_COUNT)
    for (const pack of PACKS) expect(packPresets().filter((preset) => preset.pack === pack.id)).toHaveLength(pack.count)
    const bank = new Set(PRESETS.map((preset) => preset.id))
    expect(packPresets().some((preset) => bank.has(preset.id))).toBe(false)
  })

  it('starts on every pack, counts them all, and draws only the first rows until more are asked for', () => {
    window.localStorage.removeItem(PACK_CHOICE_STORAGE_KEY)
    render(browser)
    const everything = PRESETS.length + PACK_PRESET_COUNT
    expect(chosen().value).toBe(ALL_PACKS)
    expect([...chosen().options].map((option) => option.textContent)).toEqual([
      'All packs',
      'Factory',
      ...PACKS.map((pack) => pack.name),
    ])
    // How many a pack holds is said of the one that is chosen; the search says it of the list.
    expect(resolveInfo(chosen())?.text).toContain(`${everything} in all`)
    expect(searchBox().placeholder).toBe(`Search ${everything} presets`)
    // The cells count every preset of a kind, drawn or not.
    const pads = [...PRESETS, ...packPresets()].filter((preset) => preset.category === 'pad').length
    expect(within(screen.getByTestId('preset-jump')).getAllByRole('button')[0].textContent).toBe(`Pads${pads}`)

    expect(drawnRows()).toHaveLength(ROWS_AT_A_TIME)
    const rest = screen.getByTestId('preset-rest')
    expect(rest.textContent).toContain(`${everything - ROWS_AT_A_TIME} more below`)
    fireEvent.click(rest)
    expect(drawnRows()).toHaveLength(ROWS_AT_A_TIME * 2)
    expect(screen.getByTestId('preset-rest').textContent).toContain(`${everything - ROWS_AT_A_TIME * 2} more below`)
    // No note while no one pack is chosen.
    expect(screen.queryByTestId('preset-pack-note')).toBeNull()
    expect(screen.queryByTestId('preset-packs-waiting')).toBeNull()
    // jsdom takes a second or two for each few hundred rows it draws.
  }, 30_000)

  it('narrows to one pack, says what the pack is, and keeps the choice for the next visit', () => {
    window.localStorage.removeItem(PACK_CHOICE_STORAGE_KEY)
    const view = render(browser)
    const pack = PACKS.filter((each) => !each.instrument).at(-1)!
    const own = packPresets().filter((preset) => preset.pack === pack.id)
    choose(pack.id)
    expect(drawnRows()).toHaveLength(own.length)
    expect(new Set(drawnRows().map((row) => row.dataset.patchId))).toEqual(new Set(own.map((preset) => preset.id)))
    expect(screen.getByTestId('preset-pack-note').textContent).toBe(pack.description)
    expect(searchBox().placeholder).toBe(`Search ${own.length} presets`)
    expect(screen.queryByTestId('preset-rest')).toBeNull()
    expect(screen.getByTestId('preset-packs').dataset.pack).toBe(pack.id)
    expect(window.localStorage.getItem(PACK_CHOICE_STORAGE_KEY)).toBe(pack.id)

    view.unmount()
    render(browser)
    expect(chosen().value).toBe(pack.id)
    expect(drawnRows()).toHaveLength(own.length)

    choose(FACTORY_ONLY)
    expect(drawnRows()).toHaveLength(drawnAtFirst(PRESETS.length))
    expect(screen.queryByTestId('preset-pack-note')).toBeNull()
    expect(window.localStorage.getItem(PACK_CHOICE_STORAGE_KEY)).toBe(FACTORY_ONLY)
  })

  it('lists an instrument\u2019s own pack by its directions, in their order', () => {
    window.localStorage.removeItem(PACK_CHOICE_STORAGE_KEY)
    const { container } = render(browser)
    const pack = PACKS.find((each) => each.instrument)!
    const own = packPresets().filter((preset) => preset.pack === pack.id)
    choose(pack.id)
    expect(searchBox().placeholder).toBe(`Search ${own.length} presets`)
    expect(drawnRows().map((row) => row.dataset.patchId)).toEqual(own.slice(0, drawnRows().length).map((preset) => preset.id))
    const headings = [...container.querySelectorAll('[data-testid="preset-group"]')].map((each) => each.textContent)
    // A direction the drawn rows have not reached waits with them.
    const reached = [...new Set(own.slice(0, drawnRows().length).map((preset) => preset.direction!))]
    expect(reached.length).toBeGreaterThan(1)
    expect(headings.length).toBeLessThanOrEqual(reached.length + 1)
    reached.forEach((name, index) => expect(headings[index]).toContain(name))
    expect(reached).toEqual(pack.directions!.slice(0, reached.length).map(({ name }) => name))
    expect(undescribedControls(container)).toEqual([])
    // Every row is the instrument's, though none says so: its name finds them all.
    fireEvent.change(searchBox(), { target: { value: pack.name } })
    expect(drawnRows().length).toBeGreaterThan(reached.length)
    expect(undescribedControls(container)).toEqual([])
    fireEvent.change(searchBox(), { target: { value: '' } })
    // A direction's name finds its presets among all of them.
    choose(ALL_PACKS)
    fireEvent.change(searchBox(), { target: { value: pack.directions![4].name } })
    const found = new Set(drawnRows().map((row) => row.dataset.patchId))
    expect(own.filter((preset) => preset.direction === pack.directions![4].name && found.has(preset.id)).length).toBeGreaterThan(0)
  }, 30_000)

  it('offers every preset again in one press while the list is on one pack or on the factory ones', () => {
    window.localStorage.removeItem(PACK_CHOICE_STORAGE_KEY)
    render(browser)
    const every = PRESETS.length + packPresets().length
    expect(screen.queryByTestId('preset-pack-all')).toBeNull()

    choose(PACKS[0].id)
    expect(screen.getByTestId('preset-pack-all').textContent).toBe(`All ${every}`)
    fireEvent.click(screen.getByTestId('preset-pack-all'))
    expect(chosen().value).toBe(ALL_PACKS)
    expect(searchBox().placeholder).toBe(`Search ${every} presets`)
    expect(window.localStorage.getItem(PACK_CHOICE_STORAGE_KEY)).toBe(ALL_PACKS)
    expect(screen.queryByTestId('preset-pack-all')).toBeNull()

    choose(FACTORY_ONLY)
    expect(resolveInfo(screen.getByTestId('preset-pack-all'))?.text).toContain(`${every} in all`)
  })

  it('goes back to every pack when the stored choice is a pack the library no longer has', () => {
    window.localStorage.setItem(PACK_CHOICE_STORAGE_KEY, 'a-pack-that-was')
    render(browser)
    expect(chosen().value).toBe(ALL_PACKS)
  })

  it('finds a preset of any pack by its name, by its pack\u2019s name, and says in the footer which pack it is of', () => {
    window.localStorage.removeItem(PACK_CHOICE_STORAGE_KEY)
    const onLoad = vi.fn()
    render(
      <PresetBrowser enabled loadedId={null} loadingId={null} preview={IDLE_PREVIEW} error={null} onLoad={onLoad} onPreview={() => {}} />,
    )
    const pack = PACKS[PACKS.length - 1]
    // The last preset of the last pack: far below what is drawn at first.
    const preset = packPresets()[packPresets().length - 1]
    expect(preset.pack).toBe(pack.id)
    expect(drawnRows().some((row) => row.dataset.patchId === preset.id)).toBe(false)

    fireEvent.change(searchBox(), { target: { value: preset.name } })
    const found = drawnRows().find((row) => row.dataset.patchId === preset.id)!
    expect(found).toBeDefined()
    fireEvent.click(within(found).getByTestId('preset-pick'))
    expect(screen.getByTestId('preset-source').textContent).toBe(`Pack: ${pack.name} · ${preset.direction}`)
    fireEvent.click(screen.getByTestId('preset-load'))
    expect(onLoad).toHaveBeenCalledWith(expect.objectContaining({ id: preset.id }))

    // A pack's name finds its presets.
    fireEvent.change(searchBox(), { target: { value: pack.name } })
    const named = new Set(drawnRows().map((row) => row.dataset.patchId))
    const ofPack = packPresets().filter((entry) => entry.pack === pack.id)
    expect(ofPack.filter((one) => named.has(one.id)).length).toBeGreaterThan(named.size / 2)
    expect(Number(screen.getByTestId('patch-count').textContent?.match(/\d+/)?.[0])).toBeGreaterThanOrEqual(ofPack.length)

    // Inside the one pack every row is of it, and the footer does not repeat it.
    fireEvent.change(searchBox(), { target: { value: '' } })
    choose(pack.id)
    fireEvent.click(within(drawnRows()[0]).getByTestId('preset-pick'))
    expect(screen.queryByTestId('preset-source')).toBeNull()
  }, 30_000)

  it('counts the instrument on Keys across the packs, and says something about every control of the Pack bar', () => {
    window.localStorage.removeItem(PACK_CHOICE_STORAGE_KEY)
    const deviceId = packPresets()[0].instrument.deviceId
    const view = render(
      <PresetBrowser
        enabled
        loadedId={null}
        instrumentId={deviceId}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={() => {}}
        onPreview={() => {}}
      />,
    )
    const own = [...PRESETS, ...packPresets()].filter((preset) => preset.instrument.deviceId === deviceId)
    expect(own.length).toBeGreaterThan(PRESETS.filter((preset) => preset.instrument.deviceId === deviceId).length)
    expect(screen.getByTestId('preset-scope-context').textContent).toBe(`For ${instrumentName(deviceId)} ${own.length}`)
    expect(undescribedControls(view.container)).toEqual([])
    choose(PACKS[0].id)
    expect(undescribedControls(view.container)).toEqual([])
    expect(screen.getByTestId('preset-pack-note').getAttribute('data-lm-info-title')).toBe(PACKS[0].name)
  }, 30_000)
})

describe('the packs in the Chains list', () => {
  const browser = (channel: DeviceChannel = 'instrument', onLoad: (chain: ChainPatch) => void = () => {}) => (
    <ChainBrowser
      enabled
      channel={channel}
      onChannelChange={() => {}}
      sound={null}
      loadedOn={{}}
      loadingId={null}
      preview={IDLE_PREVIEW}
      error={null}
      onLoad={onLoad}
      onPreview={() => {}}
    />
  )
  const chosen = () => screen.getByTestId('chain-pack') as HTMLSelectElement
  const choose = (pack: string) => fireEvent.change(chosen(), { target: { value: pack } })
  const drawnRows = () => screen.queryAllByTestId('chain-row')
  const searchBox = () => screen.getByTestId('patch-filter') as HTMLInputElement
  // The first pack that has chains: which packs have them, and how many, is the library's to change.
  const pack = CHAIN_PACKS[0]
  const ofPack = () => packChains().filter((chain) => chain.pack === pack.id)

  it('fetched the chains of every pack that has them, apart from the factory chains, each found by its id', () => {
    expect(CHAIN_PACKS.length).toBeGreaterThan(0)
    expect(CHAIN_PACKS).toEqual(PACKS.filter((one) => one.chains > 0))
    expect(packChains()).toHaveLength(PACK_CHAIN_COUNT)
    for (const one of PACKS) expect(packChains().filter((chain) => chain.pack === one.id)).toHaveLength(one.chains)
    const bank = new Set(CHAINS.map((chain) => chain.id))
    expect(packChains().some((chain) => bank.has(chain.id))).toBe(false)
    for (const chain of packChains()) expect(chainById(chain.id)).toBe(chain)
    expect(chainById(CHAINS[0].id)).toBe(CHAINS[0])
  })

  it('starts on every pack, offers the packs that have chains, counts them all, and draws only the first rows until more are asked for', () => {
    window.localStorage.removeItem(CHAIN_PACK_STORAGE_KEY)
    render(browser())
    const everything = CHAINS.length + PACK_CHAIN_COUNT
    expect(chosen().value).toBe(ALL_PACKS)
    // A pack with no chains is not offered.
    expect([...chosen().options].map((option) => [option.value, option.textContent])).toEqual([
      [ALL_PACKS, 'All packs'],
      [FACTORY_ONLY, 'Factory'],
      ...CHAIN_PACKS.map((one) => [one.id, one.name]),
    ])
    expect(searchBox().placeholder).toBe(`Search ${everything} chains`)
    // The cells count every chain of a kind, drawn or not.
    const { id, label } = FACTORY_CHAIN_CATEGORIES[0]
    const ofKind = [...CHAINS, ...packChains()].filter((chain) => chain.category === id).length
    expect(screen.getByTestId(`chain-jump-bank-${id}`).textContent).toBe(`${label}${ofKind}`)

    expect(drawnRows()).toHaveLength(drawnAtFirst(everything))
    const rest = screen.getByTestId('chain-rest')
    expect(rest.textContent).toContain(`${everything - ROWS_AT_A_TIME} more below`)
    fireEvent.click(rest)
    expect(drawnRows()).toHaveLength(Math.min(everything, ROWS_AT_A_TIME * 2))
    // No note while no one pack is chosen.
    expect(screen.queryByTestId('chain-pack-note')).toBeNull()
    expect(screen.queryByTestId('chain-packs-waiting')).toBeNull()
    // The Presets list's choice is its own.
    expect(screen.getByTestId('chain-packs').dataset.pack).toBe(ALL_PACKS)
    // jsdom takes a second or two for each few hundred rows it draws.
  }, 30_000)

  it('narrows to one pack, says what the pack is, and keeps the choice for the next visit under its own key', () => {
    window.localStorage.removeItem(CHAIN_PACK_STORAGE_KEY)
    const view = render(browser())
    const own = ofPack()
    expect(own).toHaveLength(pack.chains)
    choose(pack.id)
    expect(drawnRows()).toHaveLength(drawnAtFirst(own.length))
    const listed = new Set(own.map((chain) => chain.id))
    for (const row of drawnRows()) expect(listed.has(row.dataset.patchId!)).toBe(true)
    expect(screen.getByTestId('chain-pack-note').textContent).toBe(pack.description)
    expect(searchBox().placeholder).toBe(`Search ${own.length} chains`)
    expect(screen.getByTestId('chain-packs').dataset.pack).toBe(pack.id)
    expect(window.localStorage.getItem(CHAIN_PACK_STORAGE_KEY)).toBe(pack.id)
    // The Presets list keeps the pack it was on.
    expect(window.localStorage.getItem(PACK_CHOICE_STORAGE_KEY)).toBe(FACTORY_ONLY)

    view.unmount()
    render(browser())
    expect(chosen().value).toBe(pack.id)
    expect(drawnRows()).toHaveLength(drawnAtFirst(own.length))

    choose(FACTORY_ONLY)
    expect(drawnRows()).toHaveLength(drawnAtFirst(CHAINS.length))
    expect(searchBox().placeholder).toBe(`Search ${CHAINS.length} chains`)
    expect(screen.queryByTestId('chain-pack-note')).toBeNull()
    expect(window.localStorage.getItem(CHAIN_PACK_STORAGE_KEY)).toBe(FACTORY_ONLY)
  })

  it('goes back to every pack when the stored choice is no pack of the library, or one with no chains', () => {
    window.localStorage.setItem(CHAIN_PACK_STORAGE_KEY, 'a-pack-that-was')
    const view = render(browser())
    expect(chosen().value).toBe(ALL_PACKS)
    view.unmount()
    // A pack that has presets and no chains, where the library has one, is no choice here either.
    const without = PACKS.find((one) => one.chains === 0)
    if (!without) return
    window.localStorage.setItem(CHAIN_PACK_STORAGE_KEY, without.id)
    render(browser())
    expect(chosen().value).toBe(ALL_PACKS)
    expect([...chosen().options].some((option) => option.value === without.id)).toBe(false)
  })

  it('finds a chain of any pack by its name, by its pack’s name, and says in the footer which pack it is of', () => {
    window.localStorage.removeItem(CHAIN_PACK_STORAGE_KEY)
    const onLoad = vi.fn()
    render(browser('instrument', onLoad))
    const chain = ofPack()[ofPack().length - 1]

    fireEvent.change(searchBox(), { target: { value: chain.name } })
    const found = drawnRows().find((row) => row.dataset.patchId === chain.id)!
    expect(found).toBeDefined()
    fireEvent.click(within(found).getByTestId('chain-pick'))
    expect(screen.getByTestId('chain-source').textContent).toBe(`Pack: ${pack.name}`)
    // Its effects are spelt out at the foot like those of a factory chain.
    expect(within(screen.getByTestId('chain-steps')).getAllByText(/./).map((step) => step.textContent)).toEqual(chainSteps(chain))
    fireEvent.click(screen.getByTestId('chain-load'))
    expect(onLoad).toHaveBeenCalledWith(chain)

    // A pack's name finds its chains.
    fireEvent.change(searchBox(), { target: { value: pack.name } })
    const named = new Set(drawnRows().map((row) => row.dataset.patchId))
    for (const one of ofPack().slice(0, ROWS_AT_A_TIME)) expect(named.has(one.id)).toBe(true)

    // Inside the one pack every row is of it, and the footer does not repeat it.
    fireEvent.change(searchBox(), { target: { value: '' } })
    choose(pack.id)
    fireEvent.click(within(drawnRows()[0]).getByTestId('chain-pick'))
    expect(screen.queryByTestId('chain-source')).toBeNull()
  }, 30_000)

  it('counts the chains that suit the channel across the packs, and says something about every control of the Pack bar', () => {
    window.localStorage.removeItem(CHAIN_PACK_STORAGE_KEY)
    const view = render(browser('master'))
    const everything = CHAINS.length + PACK_CHAIN_COUNT
    const suits = [...CHAINS, ...packChains()].filter((chain) => CHAIN_GROUPS_FOR.master.includes(chain.category))
    expect(screen.getByTestId('chain-scope-context').textContent).toBe(`For Master ${suits.length}`)
    expect(chosen().getAttribute('data-lm-info')).toContain(`${everything} in all`)
    expect(undescribedControls(view.container)).toEqual([])
    choose(pack.id)
    expect(chosen().getAttribute('data-lm-info')).toContain(`the ${pack.chains} chains of ${pack.name}`)
    expect(screen.getByTestId('chain-pack-note').getAttribute('data-lm-info-title')).toBe(pack.name)
    expect(undescribedControls(view.container)).toEqual([])
    choose(FACTORY_ONLY)
    expect(chosen().getAttribute('data-lm-info')).toContain(`the ${CHAINS.length} factory chains alone`)
    expect(undescribedControls(view.container)).toEqual([])
  }, 30_000)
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
    expect(rows).toHaveLength(drawnAtFirst(PRESETS.length))
    const known = new Set(FACTORY_PRESET_CATEGORIES.map((category) => category.label))
    for (const heading of screen.getAllByRole('heading')) expect(known.has(heading.textContent!)).toBe(true)

    // The list draws its first rows and the rest as they are reached. The pads alone are more than
    // those, and the sine's first preset is among the keys: the rows below are drawn until it is there.
    const reached = (id: string): HTMLElement => {
      for (;;) {
        const row = view.container.querySelector<HTMLElement>(`[data-patch-id="${id}"]`)
        const rest = screen.queryByTestId('preset-rest')
        if (row || !rest) return row!
        fireEvent.click(rest)
      }
    }
    const sine = reached(SINE_PRESETS[0].id)
    expect(sine.getAttribute('aria-current')).toBe('true')
    expect(sine.textContent).toContain('Sine')
    const library = PRESETS[SINE_PRESETS.length]
    const libraryRow = reached(library.id)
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
    // Each kind has its cell, with how many sounds are in it.
    const pads = PRESETS.filter((preset) => preset.category === 'pad').length
    expect(within(screen.getByTestId('preset-jump')).getAllByRole('button')[0].textContent).toBe(`Pads${pads}`)
    expect((screen.getByTestId('patch-filter') as HTMLInputElement).placeholder).toBe(`Search ${PRESETS.length} presets`)
    // Without an instrument to go by, the chips start at All.
    expect(screen.queryByTestId('preset-scope-context')).toBeNull()
    // Loading it put it under Recent.
    expect(within(screen.getByTestId('preset-scope-recent')).getByTestId('chip-count').textContent).toBe('1')
  })

  it('has the search first, with the plus at its end and what the plus shows under it, then what narrows the list', () => {
    const order = (container: HTMLElement, wanted: string[]) =>
      [...container.querySelectorAll<HTMLElement>('[data-testid]')]
        .map((item) => item.dataset.testid!)
        .filter((id) => wanted.includes(id))
    const presets = render(
      <PresetBrowser
        enabled
        loadedId={null}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error="Could not load it."
        onLoad={vi.fn()}
        onPreview={vi.fn()}
        make={<p data-testid="make-row">New preset</p>}
      />,
    )
    // Search, what adds to the list, what narrows it, then the list. What went wrong stands under the list,
    // over its foot: it comes and goes with a press, and no row moves from under the pointer for it.
    const parts = ['patch-filter', 'preset-unfold', 'preset-adds', 'make-row', 'preset-scope', 'preset-jump', 'preset-list', 'patch-error', 'preset-footer']
    // The foot is there once a row is picked.
    fireEvent.click(screen.getAllByTestId('preset-pick')[0])
    expect(order(presets.container, parts)).toEqual(parts)
    // What adds to the list is folded away until its plus is pressed, and is in the page all the while.
    const adds = screen.getByTestId('preset-adds')
    expect(adds.dataset.folds).toBe('shut')
    expect(screen.getByTestId('preset-unfold').getAttribute('aria-expanded')).toBe('false')
    fireEvent.click(screen.getByTestId('preset-unfold'))
    expect(adds.dataset.folds).toBe('open')
    expect(screen.getByTestId('preset-unfold').getAttribute('aria-expanded')).toBe('true')
    expect(undescribedControls(presets.container)).toEqual([])
    presets.unmount()

    const chains = render(
      <ChainBrowser
        enabled
        channel="instrument"
        onChannelChange={vi.fn()}
        sound={null}
        loadedOn={{}}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={vi.fn()}
        onPreview={vi.fn()}
        make={<p data-testid="make-row">New chain</p>}
      />,
    )
    expect(
      order(chains.container, ['patch-filter', 'make-row', 'chain-target', 'chain-scope', 'chain-jump', 'chain-list']),
    ).toEqual(['patch-filter', 'make-row', 'chain-target', 'chain-scope', 'chain-jump', 'chain-list'])
    chains.unmount()

    // Left out, a list is as it was.
    render(
      <PresetBrowser enabled loadedId={null} loadingId={null} preview={IDLE_PREVIEW} error={null} onLoad={vi.fn()} onPreview={vi.fn()} />,
    )
    expect(screen.queryByTestId('make-row')).toBeNull()
    expect(screen.queryByTestId('preset-unfold')).toBeNull()
  })

  it('leads the chips with the instrument on Keys: a click shows its sounds, and the last row offers the rest', () => {
    const library = PRESETS[SINE_PRESETS.length]
    const deviceId = library.instrument.deviceId
    const own = PRESETS.filter((preset) => preset.instrument.deviceId === deviceId)
    const browser = (instrumentId: string) => (
      <PresetBrowser
        enabled
        loadedId={null}
        instrumentId={instrumentId}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={() => {}}
        onPreview={() => {}}
      />
    )
    const view = render(browser(deviceId))
    const chip = screen.getByTestId('preset-scope-context')
    expect(chip.textContent).toBe(`For ${instrumentName(deviceId)} ${own.length}`)
    // All is on until the chip is asked for: the list opens on every sound.
    expect(chip.getAttribute('aria-pressed')).toBe('false')
    expect(screen.getAllByTestId('preset-row')).toHaveLength(drawnAtFirst(PRESETS.length))
    fireEvent.click(chip)
    expect(chip.getAttribute('aria-pressed')).toBe('true')
    expect(chip.title).toContain(instrumentName(deviceId))
    // Its sounds are under their kinds, in the order the bank names the kinds.
    const kinds = FACTORY_PRESET_CATEGORIES.map((category) => category.id)
    const underKinds = [...own].sort((a, b) => kinds.indexOf(a.category) - kinds.indexOf(b.category))
    expect(screen.getAllByTestId('preset-row').map((row) => row.dataset.patchId)).toEqual(underKinds.map((preset) => preset.id))
    expect(screen.getByTestId('preset-more').textContent).toBe(
      `${PRESETS.length - own.length} in other instrumentsshow all`,
    )
    expect(screen.getByTestId('preset-scope-all').textContent).toBe(`All ${PRESETS.length}`)

    // The chip follows the instrument; one with no sounds of its own dims it and shows all.
    view.rerender(browser('a-plug-in'))
    expect((screen.getByTestId('preset-scope-context') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('preset-scope-all').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getAllByTestId('preset-row')).toHaveLength(drawnAtFirst(PRESETS.length))
    expect(screen.queryByTestId('preset-more')).toBeNull()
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
    expect(screen.getAllByTestId('chain-row')).toHaveLength(drawnAtFirst(CHAINS.length))
    const known = new Set(FACTORY_CHAIN_CATEGORIES.map((category) => category.label))
    for (const heading of screen.getAllByRole('heading')) expect(known.has(heading.textContent!)).toBe(true)

    const target = screen.getByTestId('chain-target')
    expect(target.textContent).toBe('OntoKeysSoundMicMaster')
    // One choice of the kit's, as the source of the samples is: the lit option is the pressed one.
    const cells = within(within(target).getByRole('group', { name: 'Onto' })).getAllByRole('button')
    expect(cells.map((cell) => cell.textContent)).toEqual(['Keys', 'Sound', 'Mic', 'Master'])
    expect(cells.map((cell) => cell.getAttribute('aria-pressed'))).toEqual(['true', 'false', 'false', 'false'])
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
    // At its end the row says the first of them and how many more there are, and has all of them, in order, for a screen reader and a wide pane.
    const [short, all] = within(row).getByTestId('chain-row-steps').children
    expect(short.textContent).toBe(`${steps[0]} +${steps.length - 1}`)
    expect(short.getAttribute('aria-hidden')).toBe('true')
    expect([...all.children].map((one) => one.textContent)).toEqual(steps)
    // Before the name are their pedals, one behind the other: the first is drawn last, over the rest.
    const pedals = within(row).getByTestId('chain-pick').querySelector('.al-plate-mark')!
    expect([...pedals.querySelectorAll<SVGElement>('[data-plate]')].map((mark) => mark.dataset.plate).reverse()).toEqual(two.effects.map((effect) => effect.deviceId))
    expect(pedals.compareDocumentPosition(row.querySelector('.al-list__name')!) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    // The names are in its tooltip and in the info view, in the order the sound runs through them.
    expect(within(row).getByTestId('chain-pick').title).toContain(steps.join(' > '))
    expect(resolveInfo(within(row).getByTestId('chain-pick'))!.text).toContain(`It runs through ${steps.join(', then ')}.`)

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

  it('lets a long chain run on to another line in the footer, so no effect is cut short, and keeps its row one line high', () => {
    chains(null)
    const long = CHAINS.find((chain) => chain.effects.length > 3)!
    const row = screen.getAllByTestId('chain-row').find((item) => item.dataset.patchId === long.id)!
    // On the row the first stands for them with how many more there are, and every row is of one height.
    expect(within(row).getByTestId('chain-row-steps').firstChild!.textContent).toBe(`${chainSteps(long)[0]} +${long.effects.length - 1}`)
    // In the footer they are words, on as many lines as they need.
    expect(look).toMatch(/\.al-browser \.al-steps \{[^}]*flex-wrap: wrap;/)
    expect(look).toMatch(/\.al-browser \.al-row \{[^}]*min-block-size: 24px;/)

    fireEvent.click(within(row).getByTestId('chain-pick'))
    const foot = screen.getByTestId('chain-steps')
    expect(foot.children).toHaveLength(long.effects.length)
    expect(foot.classList.contains('al-steps')).toBe(true)
  })

  it('gives a row its name before what stands beside it, which goes where the list is too narrow for both', () => {
    chains(null)
    const nameOf = (row: HTMLElement) => row.querySelector<HTMLElement>('.al-list__name')!
    const one = CHAINS.find((chain) => chain.effects.length === 1)!
    const lone = screen.getAllByTestId('chain-row').find((item) => item.dataset.patchId === one.id)!
    // The one effect of a chain stands on the name's line, as a preset's instrument does.
    expect(within(lone).getByTestId('chain-row-steps').textContent).toBe(chainSteps(one)[0])
    expect(within(lone).getByTestId('chain-row-steps').parentElement).toBe(nameOf(lone).parentElement)
    // Each row says its chain's name.
    for (const row of screen.getAllByTestId('chain-row')) {
      expect(nameOf(row).textContent).toBe(CHAINS.find((chain) => chain.id === row.dataset.patchId)!.name)
    }

    // What is beside the name is whole or on a line under it that the row does not show: a count cut in half would read as another. In the narrowest list a sound's length goes.
    expect(look).toMatch(/\.al-row__line \{\s*display: flex;\s*flex-wrap: wrap;[^}]*overflow: hidden;/)
    expect(look).toMatch(/\.al-row__line > \.al-row__name \{\s*flex: 0 1 auto;\s*max-inline-size: 100%;/)
    expect(look).toMatch(/\.al-row \.al-row__detail \{\s*flex: 1 0 auto;/)
    expect(look).toMatch(/@container al-browser \(max-width: 205px\) \{\s*[^{]*\.al-row > \.al-row__length \{\s*display: none;/)
  })

  const chainHeadings = () => screen.getAllByRole('heading').map((heading) => heading.textContent)
  const labelOf = (id: string) => FACTORY_CHAIN_CATEGORIES.find((category) => category.id === id)!.label
  /** The bank holds more chains than a list draws at first: press for the rest until every row is drawn. */
  const drawEveryRow = () => {
    for (let rest = screen.queryByTestId('chain-rest'); rest; rest = screen.queryByTestId('chain-rest')) fireEvent.click(rest)
  }

  it('leads the chains with the groups that suit the channel lit in Onto, and hides none', () => {
    for (const channel of ['instrument', 'sound', 'input', 'master'] as const) {
      // Every group the rule names is one the bank has.
      for (const id of CHAIN_GROUPS_FOR[channel]) expect(FACTORY_CHAIN_CATEGORIES.some((category) => category.id === id)).toBe(true)
    }
    chains(null, 'master')
    const chip = screen.getByTestId('chain-scope-context')
    const master = CHAINS.filter((chain) => chain.category === 'master')
    expect(chip.textContent).toBe(`For Master ${master.length}`)
    expect(chip.getAttribute('aria-pressed')).toBe('true')
    expect(chainHeadings()[0]).toBe('Master')
    expect(screen.getAllByTestId('chain-row')).toHaveLength(drawnAtFirst(CHAINS.length))
    expect(screen.queryByTestId('chain-more')).toBeNull()
    // A group that begins past the rows drawn at first has its heading with them, further down.
    drawEveryRow()
    expect(screen.getAllByTestId('chain-row')).toHaveLength(CHAINS.length)
    expect(chainHeadings()).toHaveLength(FACTORY_CHAIN_CATEGORIES.length)
    expect(screen.getByTestId('chain-scope-all').textContent).toBe(`All ${CHAINS.length}`)
    expect((screen.getByTestId('patch-filter') as HTMLInputElement).placeholder).toBe(`Search ${CHAINS.length} chains`)
    // The kind cells keep the bank's order and count every group.
    expect(within(screen.getByTestId('chain-jump')).getAllByRole('button').map((cell) => cell.textContent)).toEqual(
      FACTORY_CHAIN_CATEGORIES.map(({ id, label }) => `${label}${CHAINS.filter((chain) => chain.category === id).length}`),
    )

    // All puts the list back in the bank's order.
    fireEvent.click(screen.getByTestId('chain-scope-all'))
    drawEveryRow()
    expect(chainHeadings()).toEqual(FACTORY_CHAIN_CATEGORIES.map((category) => category.label))
  })

  it('names the chip after the channel and follows the rule for it', () => {
    chains(null, 'sound')
    expect(screen.getByTestId('chain-scope-context').textContent).toMatch(/^For Sound \d+$/)
    const lead = CHAIN_GROUPS_FOR.sound.map(labelOf)
    expect(chainHeadings().slice(0, lead.length)).toEqual(lead)
  })

  it('stars a chain and puts a loaded one under Recent, under their own keys', () => {
    const { onLoad } = chains(null, 'master')
    const row = screen.getAllByTestId('chain-row')[0]
    const id = row.dataset.patchId!
    fireEvent.click(within(row).getByTestId('chain-star'))
    expect(JSON.parse(window.localStorage.getItem(STARRED_STORAGE_KEY)!)).toEqual([chainKey(id)])
    fireEvent.doubleClick(within(row).getByTestId('chain-pick'))
    expect(onLoad).toHaveBeenCalledTimes(1)
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toEqual([chainKey(id)])
  })

  it('names the action after the channel lit in Onto, and the sound a chain goes onto', () => {
    chains({ sampleId: 7, name: 'Rain', colour: 2 }, 'sound')
    expect(screen.getByTestId('chain-target-sound').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getByTestId('chain-onto-sound').textContent).toBe('Rain')
    fireEvent.click(screen.getAllByTestId('chain-pick')[0])
    expect(screen.getByTestId('chain-load').textContent).toBe('Load onto Sound')
    expect(screen.getByTestId('chain-load').title).toBe('Replaces the effects on Sound (Rain) with this chain')
  })

  it('marks a chain with every channel it is on, whichever one Onto shows', () => {
    // Three the list draws as it opens. It draws its first rows alone, and onto a sound the tapes and the textures
    // lead: how far down the bank's own first chains are goes by how many chains stand in front of them.
    chains({ sampleId: 7, name: 'Rain', colour: 2 }, 'sound')
    const drawn = screen.getAllByTestId('chain-row').map((item) => item.dataset.patchId!)
    const [first, second, third] = drawn.map((id) => CHAINS.find((chain) => chain.id === id)!)
    cleanup()
    chains({ sampleId: 7, name: 'Rain', colour: 2 }, 'sound', {
      instrument: first.id,
      master: first.id,
      sound: second.id,
    })
    const row = (id: string) => screen.getAllByTestId('chain-row').find((item) => item.dataset.patchId === id)!
    expect(within(row(first.id)).getByTestId('chain-where').textContent).toBe('on Keys, Master')
    expect(within(row(second.id)).getByTestId('chain-where').textContent).toBe('on Sound')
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
    expect(screen.getAllByTestId('preset-row')).toHaveLength(drawnAtFirst(PRESETS.length + 1))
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
    expect(screen.getAllByTestId('chain-row')).toHaveLength(drawnAtFirst(CHAINS.length + 1))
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
    expect(screen.getAllByTestId('preset-row')).toHaveLength(drawnAtFirst(PRESETS.length))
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

    // Onto Sound with the sound named, onto Mic, and onto Sound with no sound to go onto.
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
    enabled: true,
    playingSampleId: null,
    onPlay: () => {},
    onStop: () => {},
    brushSampleId: null,
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
  }

  it('opens on the factory sounds when the library is empty, with kind and length before any is rendered', () => {
    const onPickBrush = vi.fn()
    render(
      <SampleBrowser {...base} samples={[]} factorySamples={FACTORY_SAMPLE_ITEMS} onPickBrush={onPickBrush} />,
    )
    expect(screen.getByTestId('browser-tab-factory').getAttribute('aria-pressed')).toBe('true')
    const rows = screen.getAllByTestId('sample-row')
    // The bank is more than a list draws at first; the rest is drawn as the view nears it.
    expect(rows).toHaveLength(drawnAtFirst(FACTORY_SAMPLES.length))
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

  it('leads each row with its play cell, which picks its row and plays it', () => {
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
    // What is heard is what is picked: the arrow keys go on from that row.
    expect(onPickBrush).toHaveBeenCalledExactlyOnceWith(first)
    fireEvent.click(sounding)
    expect(onStop).toHaveBeenCalledTimes(1)
    // Stopping a sound picks nothing.
    expect(onPickBrush).toHaveBeenCalledTimes(1)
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

  it('walks the samples with up and down, each the brush and heard; Space stops and starts the one picked', () => {
    const onPlay = vi.fn()
    const onStop = vi.fn()
    const onPickBrush = vi.fn()
    const [first, second] = FACTORY_SAMPLE_ITEMS
    const props = { ...base, samples: [], factorySamples: FACTORY_SAMPLE_ITEMS, onPlay, onStop, onPickBrush, previewMode: true }
    const view = render(<SampleBrowser {...props} />)
    const list = screen.getByTestId('sample-keys')
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    expect(onPickBrush).toHaveBeenLastCalledWith(first)
    expect(onPlay).toHaveBeenLastCalledWith(first)
    view.rerender(<SampleBrowser {...props} brushSampleId={first.id} playingSampleId={first.id} />)
    fireEvent.keyDown(list, { key: 'ArrowDown' })
    expect(onPickBrush).toHaveBeenLastCalledWith(second)
    expect(onPlay).toHaveBeenLastCalledWith(second)
    // Walking the list is not painting with each: Recent stays empty.
    expect(screen.getByTestId('sample-scope-recent').textContent).toBe('Recent 0')
    view.rerender(<SampleBrowser {...props} brushSampleId={second.id} playingSampleId={second.id} />)
    fireEvent.keyDown(list, { key: ' ', code: 'Space' })
    expect(onStop).toHaveBeenCalledTimes(1)
    view.rerender(<SampleBrowser {...props} brushSampleId={second.id} playingSampleId={null} />)
    fireEvent.keyDown(list, { key: ' ', code: 'Space' })
    expect(onPlay).toHaveBeenCalledTimes(3)
    expect(onPlay).toHaveBeenLastCalledWith(second)
  })

  it('shows stop on a sample still being read, with no line yet, and Space or its cell stops it', () => {
    const onPlay = vi.fn()
    const onStop = vi.fn()
    const [first] = FACTORY_SAMPLE_ITEMS
    render(<SampleBrowser {...base} samples={[]} factorySamples={FACTORY_SAMPLE_ITEMS} onPlay={onPlay} onStop={onStop} onPickBrush={() => {}} brushSampleId={first.id} readingSampleId={first.id} />)
    const cell = within(sampleRows()[0]).getByTestId('sample-play')
    expect(cell.getAttribute('aria-label')).toBe('Stop')
    // The line runs with the sound, so it waits for it.
    expect(within(sampleRows()[0]).queryByTestId('row-progress')).toBeNull()
    fireEvent.keyDown(screen.getByTestId('sample-keys'), { key: ' ', code: 'Space' })
    fireEvent.click(cell)
    expect(onStop).toHaveBeenCalledTimes(2)
    expect(onPlay).not.toHaveBeenCalled()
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

  it('has the Play on click switch at the foot, beside the preview volume, lit while it is on', () => {
    const onPreviewModeChange = vi.fn()
    const view = factory({ previewMode: true, onPreviewModeChange, previewVolume: 0, onPreviewVolumeChange: () => {} })
    const cell = () => screen.getByTestId('preview-mode')
    expect(screen.getByTestId('preview-volume').contains(cell())).toBe(true)
    // A sign and no word: what it is is said to a screen reader, in its tooltip and in the info view.
    expect(cell().getAttribute('aria-label')).toBe('Play on click')
    expect(cell().getAttribute('data-lm-info-title')).toBe('Play on click')
    expect(cell().getAttribute('aria-pressed')).toBe('true')
    expect(cell().title).toContain('a click on a row plays it')
    fireEvent.click(cell())
    expect(onPreviewModeChange).toHaveBeenLastCalledWith(false)

    view.rerender(<SampleBrowser {...base} samples={[]} factorySamples={FACTORY_SAMPLE_ITEMS} onPickBrush={() => {}} previewMode={false} onPreviewModeChange={onPreviewModeChange} previewVolume={0} onPreviewVolumeChange={() => {}} />)
    expect(cell().getAttribute('aria-pressed')).toBe('false')
    expect(cell().title).toContain('only picks it')
    fireEvent.click(cell())
    expect(onPreviewModeChange).toHaveBeenLastCalledWith(true)
  })

  it('puts the factory sounds under their kind, each header counting its rows and folding', () => {
    factory()
    const groups = groupByKind(FACTORY_SAMPLE_ITEMS, (sample) => sampleGroupOf(sample, sample.kind))
    expect(groups.reduce((count, group) => count + group.rows.length, 0)).toBe(FACTORY_SAMPLE_ITEMS.length)
    // A head shows once every group before it is drawn whole: the list draws so many rows at first, and the last groups wait past them.
    const before = (index: number) => groups.slice(0, index).reduce((count, group) => count + group.rows.length, 0)
    const reached = groups.filter((_, index) => index === 0 || before(index) <= drawnAtFirst(FACTORY_SAMPLE_ITEMS.length))
    expect(reached.length).toBeGreaterThan(1)
    expect(screen.getAllByRole('heading').map((heading) => heading.textContent)).toEqual(reached.map((group) => group.label))
    expect(screen.getAllByTestId('group-count').map((count) => count.textContent)).toEqual(reached.map((group) => String(group.rows.length)))
    const search = screen.getByTestId('sample-filter') as HTMLInputElement
    expect(search.placeholder).toBe(`Search ${FACTORY_SAMPLE_ITEMS.length} samples`)
    expect(screen.queryByTestId('sample-count')).toBeNull()

    const [first] = screen.getAllByTestId('sample-group')
    // The first group's rows lead the list until it is folded, and then the next group's do. The count alone
    // cannot say so: a list draws so many rows at first, and the bank is more than that folded or not.
    expect(groups[1].rows[0].name).not.toBe(groups[0].rows[0].name)
    expect(sampleRows()[0].textContent).toContain(groups[0].rows[0].name)
    fireEvent.click(first)
    expect(first.getAttribute('aria-expanded')).toBe('false')
    expect(sampleRows()).toHaveLength(drawnAtFirst(FACTORY_SAMPLE_ITEMS.length - groups[0].rows.length))
    expect(sampleRows()[0].textContent).toContain(groups[1].rows[0].name)
    // A search shows every match, folded or not, as one list with no heads.
    const name = groups[0].rows[0].name
    fireEvent.change(search, { target: { value: name } })
    expect(sampleRows()[0].textContent).toContain(name)
    expect(sampleRows()[0].querySelector('mark')!.textContent).toBe(name.split(' ')[0])
    expect(screen.queryByTestId('sample-group')).toBeNull()
    expect(screen.getByTestId('sample-count').textContent).toBe(`${sampleRows().length} of ${FACTORY_SAMPLE_ITEMS.length}`)
    fireEvent.keyDown(search, { key: 'Escape' })
    expect(search.value).toBe('')
    expect(screen.getAllByTestId('sample-group')).toHaveLength(reached.length)
  })

  const sampleChip = (id: string) => screen.getByTestId(`sample-scope-${id}`) as HTMLButtonElement
  const sampleNames = () => screen.queryAllByTestId('sample-row').map((row) => row.querySelector('.al-row__name')!.textContent)

  it('has a cell per kind of factory sound with its count, dim at none, that narrows the list', () => {
    factory()
    const groups = groupByKind(FACTORY_SAMPLE_ITEMS, (sample) => sampleGroupOf(sample, sample.kind))
    const cells = within(screen.getByTestId('sample-kinds')).getAllByRole('button') as HTMLButtonElement[]
    expect(cells.map((cell) => cell.textContent)).toEqual(groups.map((group) => `${group.label}${group.rows.length}`))

    const [one, other] = groups
    fireEvent.click(screen.getByTestId(`sample-kind-${other.kind}`))
    expect(sampleNames()).toEqual(other.rows.map((sample) => sample.name))
    fireEvent.click(screen.getByTestId(`sample-kind-${other.kind}`))
    expect(sampleRows()).toHaveLength(drawnAtFirst(FACTORY_SAMPLE_ITEMS.length))

    // A name only one sound has leaves the other kinds with nothing: they dim.
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: one.rows[0].name } })
    const counted = new Map(cells.map((cell) => [cell.dataset.testid, cell]))
    expect(within(counted.get(`sample-kind-${one.kind}`)!).getByTestId('kind-count').textContent).not.toBe('0')
    const empty = cells.filter((cell) => within(cell).getByTestId('kind-count').textContent === '0')
    expect(empty.length).toBeGreaterThan(0)
    for (const cell of empty) expect(cell.disabled).toBe(true)
  })

  it('has the drums, the glitches and the basses each in a group and a cell of their own, ahead of their kind', () => {
    const drums = FACTORY_SAMPLE_ITEMS.filter((sample) => soundFamily(sample.id) === 'drums')
    const glitch = FACTORY_SAMPLE_ITEMS.filter((sample) => soundFamily(sample.id) === 'glitch')
    const bass = FACTORY_SAMPLE_ITEMS.filter((sample) => soundFamily(sample.id) === 'bass')
    // Under the kind alone all three were beat loops, one-shots and drones among the others.
    expect(drums.some((sample) => sample.kind === 'beat')).toBe(true)
    expect(bass.some((sample) => sample.kind === 'oneshot')).toBe(true)

    factory({ brushSampleId: drums[0].id })
    const cell = (kind: string) => screen.getByTestId(`sample-kind-${kind}`)
    expect(cell('drums').textContent).toBe(`Drums${drums.length}`)
    expect(cell('glitch').textContent).toBe(`Glitch${glitch.length}`)
    expect(cell('bass').textContent).toBe(`Bass${bass.length}`)
    // What is left under Beat loop is no drum, glitch or bass: the pulses.
    const pulses = FACTORY_SAMPLE_ITEMS.filter((sample) => sample.kind === 'beat' && soundFamily(sample.id) === undefined)
    expect(cell('beat').textContent).toBe(`Beat loop${pulses.length}`)
    // Each cell shows its family alone under one head of its name. (A head is drawn once the rows before it are, so the heads are not looked for in the whole list.)
    for (const [kind, label, rows] of [['glitch', 'Glitch', glitch], ['bass', 'Bass', bass]] as const) {
      fireEvent.click(cell(kind))
      expect(screen.getAllByRole('heading').map((heading) => heading.textContent)).toEqual([label])
      expect(sampleNames()).toEqual(rows.map((sample) => sample.name))
      fireEvent.click(cell(kind))
    }

    // The Drums cell shows the drum loops alone, and each row keeps the mark of its kind.
    fireEvent.click(cell('drums'))
    expect(sampleNames()).toEqual(drums.map((sample) => sample.name))
    expect(screen.getAllByRole('heading').map((heading) => heading.textContent)).toEqual(['Drums'])
    expect(screen.getAllByTestId('group-count').map((count) => count.textContent)).toEqual([String(drums.length)])
    expect(resolveInfo(screen.getAllByTestId('sample-group')[0])?.text).toContain('Drum Kit')
    // The brush is a drum loop: the foot names its group, as the head over it does.
    expect(screen.getByTestId('sample-footer').textContent).toContain('Drums ·')
    fireEvent.click(cell('drums'))

    // "drums" finds them, though no name says so of most; "glitch" and "bass" find theirs.
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'drums' } })
    expect(sampleNames()).toEqual(expect.arrayContaining(drums.map((sample) => sample.name)))
    expect(cell('drums').textContent).toBe(`Drums${drums.length}`)
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'glitch' } })
    expect(sampleNames()).toEqual(expect.arrayContaining(glitch.map((sample) => sample.name)))
  })

  it('stars a local file under its name, since its id is new on every visit', () => {
    const local = [{ id: -1, name: 'rain.wav', url: 'blob:rain' }]
    const view = render(<SampleBrowser {...base} samples={[]} localSamples={local} onPickBrush={() => {}} />)
    fireEvent.click(screen.getByTestId('browser-tab-local'))
    fireEvent.click(within(sampleRows()[0]).getByTestId('sample-star'))
    expect(JSON.parse(window.localStorage.getItem(STARRED_STORAGE_KEY)!)).toEqual(['sample:local:rain.wav'])
    view.unmount()

    // The folder opened again: the same file under another id still has its star.
    resetPickPrefs()
    render(<SampleBrowser {...base} samples={[]} localSamples={[{ id: -7, name: 'other.wav', url: 'blob:o' }, { id: -8, name: 'rain.wav', url: 'blob:r' }]} onPickBrush={() => {}} />)
    fireEvent.click(screen.getByTestId('browser-tab-local'))
    expect(sampleRows().map((row) => within(row).getByTestId('sample-star').getAttribute('aria-pressed'))).toEqual(['false', 'true'])
  })

  it('has no kind cells on the lists that are not grouped', () => {
    render(<SampleBrowser {...base} samples={[{ id: 1, name: 'Mine', url: '/a.wav' }]} factorySamples={FACTORY_SAMPLE_ITEMS} onPickBrush={() => {}} />)
    expect(screen.queryByTestId('sample-kinds')).toBeNull()
    expect((screen.getByTestId('sample-filter') as HTMLInputElement).placeholder).toBe('Search 1 sample')
  })

  it('stars a sample from its star cell without picking it, and keeps the star over a remount', () => {
    const onPickBrush = vi.fn()
    const onPlay = vi.fn()
    const view = factory({ onPickBrush, onPlay, previewMode: true })
    const [first, second] = FACTORY_SAMPLE_ITEMS
    expect(sampleChip('starred').disabled).toBe(true)
    const star = () => within(sampleRows()[1]).getByTestId('sample-star')
    fireEvent.click(star())
    expect(star().getAttribute('aria-pressed')).toBe('true')
    expect(onPickBrush).not.toHaveBeenCalled()
    expect(onPlay).not.toHaveBeenCalled()
    expect(JSON.parse(window.localStorage.getItem(STARRED_STORAGE_KEY)!)).toEqual([sampleKey(second.id)])
    view.unmount()

    resetPickPrefs()
    factory()
    expect(within(sampleRows()[1]).getByTestId('sample-star').getAttribute('aria-pressed')).toBe('true')
    expect(within(sampleRows()[0]).getByTestId('sample-star').getAttribute('aria-pressed')).toBe('false')
    fireEvent.click(sampleChip('starred'))
    expect(sampleNames()).toEqual([second.name])
    expect(sampleNames()).not.toContain(first.name)
  })

  it('fills Recent with the samples picked to paint with, newest first', () => {
    factory()
    const [first, second] = FACTORY_SAMPLE_ITEMS
    expect(sampleChip('recent').disabled).toBe(true)
    fireEvent.click(sampleRows()[0])
    fireEvent.click(sampleRows()[1])
    expect(JSON.parse(window.localStorage.getItem(RECENT_STORAGE_KEY)!)).toEqual([sampleKey(second.id), sampleKey(first.id)])
    fireEvent.click(sampleChip('recent'))
    expect(sampleNames()).toEqual([second.name, first.name])
    expect(screen.queryByTestId('sample-group')).toBeNull()
  })

  it('offers "In piece" where the page says which samples are painted, All staying on until it is clicked', () => {
    const [first, second, third] = FACTORY_SAMPLE_ITEMS
    const none = factory()
    expect(screen.queryByTestId('sample-scope-context')).toBeNull()
    none.unmount()

    const empty = factory({ inPiece: new Set() })
    expect(sampleChip('context').disabled).toBe(true)
    expect(sampleChip('all').getAttribute('aria-pressed')).toBe('true')
    empty.unmount()

    factory({ inPiece: new Set([first.id, third.id]) })
    expect(sampleChip('context').textContent).toBe('In piece 2')
    expect(sampleChip('all').getAttribute('aria-pressed')).toBe('true')
    expect(screen.queryByTestId('sample-more')).toBeNull()
    fireEvent.click(sampleChip('context'))
    expect(sampleNames()).toEqual([first.name, third.name])
    const more = screen.getByTestId('sample-more')
    expect(more.textContent).toBe(`${FACTORY_SAMPLE_ITEMS.length - 2} not in this pieceshow all`)

    // A search for one that is not in the piece finds nothing here, and the last row offers it.
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: second.name } })
    expect(sampleNames()).not.toContain(second.name)
    fireEvent.click(screen.getByTestId('sample-more'))
    expect(sampleChip('all').getAttribute('aria-pressed')).toBe('true')
    expect(sampleNames()).toContain(second.name)
    expect((screen.getByTestId('sample-filter') as HTMLInputElement).value).toBe(second.name)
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
    expect(dots[0].style.getPropertyValue('--al-dot')).toBe('var(--lm-brush-3)')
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
    expect(screen.getByTestId('browser-tab-library').getAttribute('aria-pressed')).toBe('true')
    expect(screen.getAllByTestId('sample-row')).toHaveLength(1)
    view.unmount()

    render(<SampleBrowser {...base} samples={[]} onPickBrush={() => {}} />)
    expect(screen.queryByTestId('browser-tab-factory')).toBeNull()
    expect(screen.queryByTestId('browser-mode-presets')).toBeNull()
    expect(screen.getByTestId('browser-tab-library').getAttribute('aria-pressed')).toBe('true')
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
    expect(screen.getByTestId('browser-tab-factory').getAttribute('aria-pressed')).toBe('true')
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
    // A row heard before it is used: at the preview volume, and it follows it.
    expect(engine.playPreview.mock.calls[0][2]).toEqual({ atPreviewVolume: true })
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
    hook.result.current.warm?.({ id: 'warm', cacheKey: 'a', render }, 'near')
    expect(render).not.toHaveBeenCalled()
    expect(hook.result.current.previewingId).toBeNull()
  })

  it('has a preview ready while the pointer is on its row, so Play sounds at once', async () => {
    const { engine, hook } = setup()
    const render = vi.fn(async () => audio)
    const request = { id: 'warm', cacheKey: 'preset:warm', render }
    await act(async () => {
      hook.result.current.warm?.(request, 'near')
      // The pointer stays on the row: it is rendered once.
      hook.result.current.warm?.(request, 'near')
    })
    expect(render).toHaveBeenCalledTimes(1)
    expect(render.mock.calls[0][0]).toMatchObject({ sampleRate: 44100, urgency: 'near' })
    // Readied, not played: nothing sounds and no row shows as rendering.
    expect(engine.playPreview).not.toHaveBeenCalled()
    expect(hook.result.current.renderingId).toBeNull()

    await act(() => hook.result.current.play(request))
    expect(render).toHaveBeenCalledTimes(1)
    expect(engine.playPreview.mock.calls[0][0]).toBe(audio)
    // Ready already: nothing more to do when the pointer comes back.
    hook.result.current.warm?.(request, 'near')
    expect(render).toHaveBeenCalledTimes(1)
  })

  it('only has a preview on screen rendered and kept, without holding its audio', async () => {
    const { hook } = setup()
    const render = vi.fn(async () => audio)
    const keep = vi.fn(async () => {})
    await act(async () => hook.result.current.warm?.({ id: 'warm', cacheKey: 'a', render, keep }, 'idle'))
    expect(keep).toHaveBeenCalledWith('idle')
    expect(render).not.toHaveBeenCalled()
    // Play still asks for it: it is read back from where it was kept.
    await act(() => hook.result.current.play({ id: 'warm', cacheKey: 'a', render, keep }))
    expect(render).toHaveBeenCalledTimes(1)
    expect(render.mock.calls[0][0].urgency).toBe('now')
  })

  it('keeps quiet about a preview that could not be readied until Play is pressed', async () => {
    const { hook } = setup()
    const render = vi.fn(async (): Promise<PlanarAudio> => {
      throw new Error('No such device')
    })
    const request = { id: 'broken', cacheKey: 'b', render }
    await act(async () => hook.result.current.warm?.(request, 'near'))
    expect(hook.result.current.error).toBeNull()
    await act(() => hook.result.current.play(request))
    expect(hook.result.current.error).toBe('No such device')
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
    // Each device as the piece names it: its kind and the first number no device on any channel has.
    // One put on a channel is a new one; an id is given again once its device is gone.
    const devices = new Map<string, string[]>()
    const fresh = (kind: string, taken: Set<string>) => {
      let n = 1
      while (taken.has(`${kind}-${n}`)) n += 1
      taken.add(`${kind}-${n}`)
      return `${kind}-${n}`
    }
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
      effectDeviceIds: (channel: string, sampleId: number | null = null) =>
        devices.get(key(channel, sampleId)) ?? [],
      /** What the device strip or a load does to a channel. */
      setEffects(channel: string, ids: string[], sampleId: number | null = null) {
        const taken = new Set([...devices.values()].flat())
        effects.set(key(channel, sampleId), ids)
        devices.set(key(channel, sampleId), ids.map((id) => fresh(id, taken)))
        for (const listener of [...listeners]) listener()
      },
      /** What a channel holds, for `putBack`. */
      held(channel: string, sampleId: number | null = null) {
        return { ids: effects.get(key(channel, sampleId)) ?? [], devices: devices.get(key(channel, sampleId)) ?? [] }
      },
      /** What an undo or a redo does to a channel: the devices it held come back, the same ones. */
      putBack(channel: string, was: { ids: string[]; devices: string[] }, sampleId: number | null = null) {
        effects.set(key(channel, sampleId), was.ids)
        devices.set(key(channel, sampleId), was.devices)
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

  function setup(
    initial: { channel?: DeviceChannel; sound?: ActiveSound | null } = {},
    more: Partial<Parameters<typeof useFactory>[0]> = {},
  ) {
    const engine = fakeEngine()
    const engineRef = { current: engine as unknown as LiveEngine }
    const instrumentLoaded = vi.fn()
    const calls = {
      onChannelChange: vi.fn(),
      onSoundNeeded: vi.fn(),
      onInstrumentLoading: vi.fn((_deviceId: string) => instrumentLoaded),
      instrumentLoaded,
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
          ...more,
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

    // The mark on Sound is the sound's own: another sound has no chain on it.
    hook.rerender({ channel: 'input', sound: { sampleId: 8, name: 'Bell', colour: null } })
    expect(hook.result.current.chainsOn).toEqual({ master: chain.id, instrument: chain.id })

    // Taken off a channel that is not shown, the mark goes from there alone.
    act(() => engine.setEffects('instrument', []))
    expect(hook.result.current.chainsOn).toEqual({ master: chain.id })
  })

  it('marks a chain on the Master, where the limiter of the piece stays after it', async () => {
    const { engine, hook } = setup()
    const own = chain.effects.map((effect) => effect.deviceId)
    expect(own).not.toContain(MASTER_LIMITER)
    // As the engine loads a chain there (`chainOps`): the chain, then the limiter the piece has.
    engine.loadChain.mockImplementationOnce(async (channel: string, loaded: Patch) => {
      engine.setEffects(channel, [...loaded.effects.map((effect) => effect.deviceId), MASTER_LIMITER])
      return true
    })
    await act(() => hook.result.current.loadChain(chain))
    expect(hook.result.current.chainsOn).toEqual({ master: chain.id })
    expect(hook.result.current.chainId).toBe(chain.id)

    // An effect put in front of the limiter by hand: the chain is no longer what comes before it.
    act(() => engine.setEffects('master', [...own, 'chorus', MASTER_LIMITER]))
    expect(hook.result.current.chainsOn).toEqual({})

    // On any other channel a limiter after the chain is an effect that was added to it.
    await act(() => hook.result.current.loadChain(chain, { channel: 'instrument', sound: null }))
    expect(hook.result.current.chainsOn).toEqual({ instrument: chain.id })
    act(() => engine.setEffects('instrument', [...own, MASTER_LIMITER]))
    expect(hook.result.current.chainsOn).toEqual({})
  })

  it('unmarks a chain whose load was undone, though the chain that comes back is made of the same effects', async () => {
    // Two chains of the same effects in the same order: among the packs' chains most have such a twin.
    const kinds = (patch: Patch) => patch.effects.map((effect) => effect.deviceId)
    const first = CHAINS.find((one) => CHAINS.some((other) => other !== one && kinds(other).join() === kinds(one).join()))!
    const second = CHAINS.find((other) => other !== first && kinds(other).join() === kinds(first).join())!
    const { engine, hook } = setup({ channel: 'input' })
    await act(() => hook.result.current.loadChain(first))
    const before = engine.held('input')
    await act(() => hook.result.current.loadChain(second))
    const after = engine.held('input')
    expect(hook.result.current.chainsOn).toEqual({ input: second.id })

    // Undo: the first chain's devices are on the channel again, and the second is not loaded anywhere.
    act(() => engine.putBack('input', before))
    expect(hook.result.current.chainsOn).toEqual({})
    // Redo: the second chain's own devices are back.
    act(() => engine.putBack('input', after))
    expect(hook.result.current.chainsOn).toEqual({ input: second.id })

    // A load undone while the graph was still catching up with it marks nothing new.
    engine.loadChain.mockImplementationOnce(async (channel: string, loaded: Patch) => {
      const was = engine.held(channel)
      engine.setEffects(channel, kinds(loaded))
      engine.putBack(channel, was)
      return true
    })
    await act(() => hook.result.current.loadChain(first))
    expect(hook.result.current.chainsOn).toEqual({ input: second.id })
  })

  it('unmarks a preset whose load was undone, though the preset that comes back is of the same instrument and effects', async () => {
    const kinds = (patch: Patch) => [patch.instrument!.deviceId, ...patch.effects.map((effect) => effect.deviceId)].join()
    const first = PRESETS.find(
      (one) => one.effects.length > 0 && PRESETS.some((other) => other !== one && kinds(other) === kinds(one)),
    )!
    const second = PRESETS.find((other) => other !== first && kinds(other) === kinds(first))!
    const { engine, hook } = setup({ channel: 'instrument' })
    await act(() => hook.result.current.loadPreset(first))
    const before = engine.held('instrument')
    await act(() => hook.result.current.loadPreset(second))
    const after = engine.held('instrument')
    expect(hook.result.current.presetId).toBe(second.id)

    // Undo: the first preset's effects are on Keys again, under the same instrument.
    act(() => engine.putBack('instrument', before))
    expect(hook.result.current.presetId).toBeNull()
    act(() => engine.putBack('instrument', after))
    expect(hook.result.current.presetId).toBe(second.id)
  })

  it('says the effects on a channel one id each, a plug-in whose id has its two-word name in it too', () => {
    const { engine, hook } = setup()
    act(() => engine.setEffects('master', ['native:VST3-Far Room-0a0b-0c0d', 'tape-echo']))
    expect(hook.result.current.effectsOn.master).toEqual(['native:VST3-Far Room-0a0b-0c0d', 'tape-echo'])
    expect(hook.result.current.effectsOn.input).toEqual([])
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

  it('loads one chain at a time, and says whether a load started', async () => {
    const { engine, hook } = setup()
    let land = (_loaded: boolean) => {}
    engine.loadChain.mockImplementationOnce(() => new Promise<boolean>((resolve) => (land = resolve)))
    let first: Promise<boolean> | undefined
    act(() => {
      first = hook.result.current.loadChain(chain)
    })
    // Asked for while the first is still loading: it does not start, and its caller is told so.
    let second: boolean | undefined
    await act(async () => {
      second = await hook.result.current.loadChain(otherChain, { channel: 'instrument', sound: null })
    })
    expect(second).toBe(false)
    expect(engine.loadChain).toHaveBeenCalledTimes(1)
    await act(async () => {
      land(true)
      expect(await first).toBe(true)
    })

    // A chain the engine refuses did start: what went wrong is in `error`.
    engine.loadChain.mockRejectedValueOnce(new Error('"Wash" cannot be loaded'))
    let failed: boolean | undefined
    await act(async () => {
      failed = await hook.result.current.loadChain(chain)
    })
    expect(failed).toBe(true)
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

  it('renders a preview as a job through the renders, and readies one ahead of Play the same way', async () => {
    const rendered: PlanarAudio = { sampleRate: 48000, channels: [new Float32Array(8)] }
    const renders = { audio: vi.fn(async () => rendered), keep: vi.fn(async () => {}) }
    const { engine, hook } = setup({}, { renders: () => renders as unknown as Renders })

    // The pointer is on a chain's row: rendered as a prediction, and held for Play.
    await act(async () => hook.result.current.warmChain(chain, 'near'))
    expect(renders.audio).toHaveBeenCalledTimes(1)
    expect(renders.audio.mock.calls[0].slice(0, 2)).toEqual([{ kind: 'chain', patch: chain }, 'near'])
    await act(async () => hook.result.current.previewChain(chain))
    expect(renders.audio).toHaveBeenCalledTimes(1)
    expect(engine.playPreview.mock.calls[0][0]).toBe(rendered)

    // A preset on screen: rendered and kept in the background, not held here.
    await act(async () => hook.result.current.warmPreset(preset, 'idle'))
    expect(renders.keep).toHaveBeenCalledWith({ kind: 'preset', patch: preset }, 'idle')
    expect(renders.audio).toHaveBeenCalledTimes(1)

    // Play on a row nothing was readied for: asked for now.
    await act(async () => hook.result.current.previewPreset(preset))
    expect(renders.audio.mock.calls[1].slice(0, 2)).toEqual([{ kind: 'preset', patch: preset }, 'now'])
  })

  it('holds a preview under what its sound is now: the sound made again in another key is another preview', async () => {
    const renders = {
      audio: vi.fn(async (): Promise<PlanarAudio> => ({ sampleRate: 48000, channels: [new Float32Array(8)] })),
      keep: vi.fn(async () => {}),
    }
    // The name the sound's audio goes by: it changes when the sound is rendered again for another key.
    let audioName = 'sound:rain:0'
    const { engine, hook } = setup(
      { channel: 'sound', sound: RAIN },
      { renders: () => renders as unknown as Renders, audioKey: () => audioName },
    )
    const buffer = { length: 8, sampleRate: 48000, numberOfChannels: 1, getChannelData: () => new Float32Array(8) }
    ;(engine as { sample: unknown }).sample = () => ({ buffer })

    await act(async () => hook.result.current.warmChain(chain, 'near'))
    await act(async () => hook.result.current.warmChain(chain, 'near'))
    expect(renders.audio).toHaveBeenCalledTimes(1)
    await act(async () => hook.result.current.previewChain(chain))
    expect(renders.audio).toHaveBeenCalledTimes(1)

    // The key moved and the sound was rendered again under the same id: the preview held is of the old audio.
    audioName = 'sound:rain:4'
    await act(async () => hook.result.current.previewChain(chain))
    expect(renders.audio).toHaveBeenCalledTimes(2)
    expect((renders.audio.mock.calls[1] as unknown as [{ input: { key: string } }])[0].input.key).toBe('sound:rain:4')
    await act(async () => hook.result.current.warmChain(chain, 'near'))
    expect(renders.audio).toHaveBeenCalledTimes(2)
  })

  it('loads a preset, shows the Instrument channel, and unmarks it when the instrument changes', async () => {
    const { engine, hook, onChannelChange, onInstrumentLoading, instrumentLoaded, onPresetLoaded } = setup()
    await act(() => hook.result.current.loadPreset(preset))
    expect(engine.loadPreset).toHaveBeenCalledWith(preset, undefined)
    // The load says which instrument it is loading, and ends the turn it was given.
    expect(onInstrumentLoading.mock.calls).toEqual([[preset.instrument.deviceId]])
    expect(instrumentLoaded).toHaveBeenCalledTimes(1)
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
