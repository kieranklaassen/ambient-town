// @vitest-environment jsdom
//
// The Presets list when the packs' presets did not arrive: the line under its
// Pack bar says what mends it. A press fetches again; a press made with the
// page online that fetched nothing leaves only the reload, since a browser
// that failed to load a script once fails the same one again without asking
// the network.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { findInfo } from '@kieranklaassen/live-mix/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { PRESETS } from '@/audio/factory'
import { PACKS, PACK_PRESET_COUNT, loadPacks } from '@/audio/factory-packs'
import { ALL_PACKS, FACTORY_ONLY, PACK_CHOICE_STORAGE_KEY, PresetBrowser } from '@/pages/live/factory-browser'
import type { FactoryPreview } from '@/pages/live/use-factory-preview'

import { undescribedControls } from './info-coverage'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))
// The packs never arrive here: every fetch fails, as the script's does.
vi.mock('@/audio/factory-packs', async (original) => ({
  ...(await original<typeof import('@/audio/factory-packs')>()),
  loadPacks: vi.fn(() => Promise.reject(new Error('Failed to fetch dynamically imported module'))),
}))

const IDLE_PREVIEW: FactoryPreview = {
  previewingId: null,
  renderingId: null,
  durationSec: null,
  error: null,
  play: async () => {},
  stop: () => {},
}

const online = (is: boolean) => vi.spyOn(window.navigator, 'onLine', 'get').mockReturnValue(is)

beforeEach(() => {
  window.localStorage.setItem(PACK_CHOICE_STORAGE_KEY, ALL_PACKS)
  vi.mocked(loadPacks).mockClear()
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  window.localStorage.clear()
})

async function draw() {
  render(<PresetBrowser enabled loadedId={null} loadingId={null} preview={IDLE_PREVIEW} error={null} onLoad={() => {}} onPreview={() => {}} />)
  // The list asks for the packs as it opens, and that fetch fails.
  await waitFor(() => expect(screen.getByTestId('preset-packs-retry')).toBeTruthy())
}

describe('the Presets list when the packs did not arrive', () => {
  it('offers a press first, and after a press that fetched nothing with the page online says to reload', async () => {
    online(true)
    await draw()
    expect(loadPacks).toHaveBeenCalledTimes(1)
    const retry = screen.getByTestId('preset-packs-retry')
    expect(retry.textContent).toBe('The packs did not arrive. Press to fetch them again.')
    await act(async () => fireEvent.click(retry))
    expect(loadPacks).toHaveBeenCalledTimes(2)
    // No press is offered that would fetch nothing again.
    await waitFor(() => expect(screen.getByTestId('preset-packs-reload')).toBeTruthy())
    expect(screen.queryByTestId('preset-packs-retry')).toBeNull()
    const line = screen.getByTestId('preset-packs-reload')
    expect(line.textContent).toBe('The packs did not arrive. Reload the page to fetch them.')
    expect(line.closest('button')).toBeNull()
    expect(findInfo(line)?.entry.text).toContain('Reload the page')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('stays a press while the page is offline: the network may come back', async () => {
    online(false)
    await draw()
    await act(async () => fireEvent.click(screen.getByTestId('preset-packs-retry')))
    expect(loadPacks).toHaveBeenCalledTimes(2)
    await waitFor(() => expect(screen.getByTestId('preset-packs-retry')).toBeTruthy())
    expect(screen.queryByTestId('preset-packs-reload')).toBeNull()
  })

  it('counts in its Pack field the presets that are here, and gives a pack no count until its presets are', async () => {
    online(true)
    await draw()
    const field = screen.getByTestId('preset-pack') as HTMLSelectElement
    // As the Samples' Pack field: every pack's list is the factory presets alone, which is what the search under it counts.
    expect([...field.options].map((option) => option.textContent)).toEqual([
      `All packs · ${PRESETS.length}`,
      `Factory · ${PRESETS.length}`,
      ...PACKS.map((pack) => pack.name),
    ])
    expect((screen.getByTestId('patch-filter') as HTMLInputElement).placeholder).toBe(`Search ${PRESETS.length} sounds`)
    expect(findInfo(field)?.entry.text).toContain(
      `They have not arrived yet, so the list holds the ${PRESETS.length} factory presets; with them it holds ${PRESETS.length + PACK_PRESET_COUNT}.`,
    )
    fireEvent.change(field, { target: { value: PACKS[0].id } })
    expect(findInfo(field)?.entry.text).toContain(
      `The list will hold the ${PACKS[0].count} presets of ${PACKS[0].name} once the packs have arrived: `,
    )
  })

  it('says nothing of the packs while the list holds the factory presets alone', async () => {
    online(true)
    window.localStorage.setItem(PACK_CHOICE_STORAGE_KEY, FACTORY_ONLY)
    render(<PresetBrowser enabled loadedId={null} loadingId={null} preview={IDLE_PREVIEW} error={null} onLoad={() => {}} onPreview={() => {}} />)
    await waitFor(() => expect(loadPacks).toHaveBeenCalledTimes(1))
    expect(screen.queryByTestId('preset-packs-waiting')).toBeNull()
  })
})
