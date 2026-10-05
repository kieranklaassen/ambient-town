// @vitest-environment jsdom
//
// The Chains list when the packs' chains did not arrive: the line under its
// Pack bar says what mends it, as the Presets list's does for the packs'
// presets. A press fetches again; a press made with the page online that
// fetched nothing leaves only the reload, since a browser that failed to load
// a script once fails the same one again without asking the network.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { findInfo } from '@kieranklaassen/live-mix/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { CHAINS } from '@/audio/factory'
import { CHAIN_PACKS, loadPackChains } from '@/audio/factory-packs'
import { ALL_PACKS, CHAIN_PACK_STORAGE_KEY, ChainBrowser, FACTORY_ONLY } from '@/pages/live/factory-browser'
import { ROWS_AT_A_TIME } from '@/pages/live/patch-browser'
import type { FactoryPreview } from '@/pages/live/use-factory-preview'

import { undescribedControls } from './info-coverage'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))
// The packs' chains never arrive here: every fetch fails, as the script's does.
vi.mock('@/audio/factory-packs', async (original) => ({
  ...(await original<typeof import('@/audio/factory-packs')>()),
  loadPackChains: vi.fn(() => Promise.reject(new Error('Failed to fetch dynamically imported module'))),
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
  window.localStorage.setItem(CHAIN_PACK_STORAGE_KEY, ALL_PACKS)
  vi.mocked(loadPackChains).mockClear()
})

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  window.localStorage.clear()
})

const browser = (
  <ChainBrowser
    enabled
    channel="instrument"
    onChannelChange={() => {}}
    sound={null}
    loadedOn={{}}
    loadingId={null}
    preview={IDLE_PREVIEW}
    error={null}
    onLoad={() => {}}
    onPreview={() => {}}
  />
)

async function draw() {
  render(browser)
  // The list asks for the packs' chains as it opens, and that fetch fails.
  await waitFor(() => expect(screen.getByTestId('chain-packs-retry')).toBeTruthy())
}

describe('the Chains list when the packs’ chains did not arrive', () => {
  it('offers a press first, and after a press that fetched nothing with the page online says to reload', async () => {
    online(true)
    await draw()
    expect(loadPackChains).toHaveBeenCalledTimes(1)
    const retry = screen.getByTestId('chain-packs-retry')
    expect(retry.textContent).toBe('The packs did not arrive. Press to fetch them again.')
    expect(findInfo(retry)?.entry.text).toContain('The factory chains are here meanwhile.')
    await act(async () => fireEvent.click(retry))
    expect(loadPackChains).toHaveBeenCalledTimes(2)
    // No press is offered that would fetch nothing again.
    await waitFor(() => expect(screen.getByTestId('chain-packs-reload')).toBeTruthy())
    expect(screen.queryByTestId('chain-packs-retry')).toBeNull()
    const line = screen.getByTestId('chain-packs-reload')
    expect(line.textContent).toBe('The packs did not arrive. Reload the page to fetch them.')
    expect(line.closest('button')).toBeNull()
    expect(findInfo(line)?.entry.text).toContain('Reload the page')
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('stays a press while the page is offline: the network may come back', async () => {
    online(false)
    await draw()
    await act(async () => fireEvent.click(screen.getByTestId('chain-packs-retry')))
    expect(loadPackChains).toHaveBeenCalledTimes(2)
    await waitFor(() => expect(screen.getByTestId('chain-packs-retry')).toBeTruthy())
    expect(screen.queryByTestId('chain-packs-reload')).toBeNull()
  })

  it('lists the factory chains meanwhile, and none for a pack whose chains are not here', async () => {
    online(true)
    await draw()
    expect(screen.getAllByTestId('chain-row')).toHaveLength(Math.min(CHAINS.length, ROWS_AT_A_TIME))
    expect((screen.getByTestId('patch-filter') as HTMLInputElement).placeholder).toBe(`Search ${CHAINS.length} chains`)
    // The first pack that has chains: its description is known before its chains are.
    const pack = CHAIN_PACKS[0]
    fireEvent.change(screen.getByTestId('chain-pack'), { target: { value: pack.id } })
    expect(screen.queryAllByTestId('chain-row')).toHaveLength(0)
    expect(screen.getByTestId('chain-pack-note').textContent).toBe(pack.description)
    expect(screen.getByTestId('chain-packs-waiting')).toBeTruthy()
    expect(undescribedControls(document.body)).toEqual([])
  })

  it('says nothing of the packs while the list holds the factory chains alone', async () => {
    online(true)
    window.localStorage.setItem(CHAIN_PACK_STORAGE_KEY, FACTORY_ONLY)
    render(browser)
    await waitFor(() => expect(loadPackChains).toHaveBeenCalledTimes(1))
    expect(screen.queryByTestId('chain-packs-waiting')).toBeNull()
  })
})
