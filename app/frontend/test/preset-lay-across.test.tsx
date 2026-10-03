// @vitest-environment jsdom
//
// Return on the picked row of the browser's Presets list: the preset is
// loaded onto Keys, as before, and is to lie across the whole piece as well,
// rendered playing the piece's chords. The list hands the preset to the page,
// once; the page loads it, then renders and lays the stroke (`layPreset`).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { SINE_PRESETS } from '@/audio/factory'
import { ChainBrowser, FACTORY_ONLY, PACK_CHOICE_STORAGE_KEY, PresetBrowser } from '@/pages/live/factory-browser'
import { resetPickPrefs } from '@/pages/live/pick-prefs'
import type { FactoryPreview } from '@/pages/live/use-factory-preview'

import { undescribedControls } from './info-coverage'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

beforeEach(() => {
  window.localStorage.clear()
  resetPickPrefs()
  // The list is the factory presets alone: the packs are another script, and not what this is about.
  window.localStorage.setItem(PACK_CHOICE_STORAGE_KEY, FACTORY_ONLY)
})

afterEach(cleanup)

type Props = ComponentProps<typeof PresetBrowser>

const IDLE_PREVIEW: FactoryPreview = {
  previewingId: null,
  renderingId: null,
  durationSec: null,
  error: null,
  play: async () => {},
  stop: () => {},
}

const [HALL, ECHOES] = SINE_PRESETS

function show(overrides: Partial<Props> = {}) {
  const props = {
    enabled: true,
    loadedId: null,
    loadingId: null,
    preview: IDLE_PREVIEW,
    error: null,
    onLoad: vi.fn<Props['onLoad']>(),
    onLayAcross: vi.fn<NonNullable<Props['onLayAcross']>>(),
    onPreview: vi.fn<Props['onPreview']>(),
    ...overrides,
  } satisfies Props
  const view = render(<PresetBrowser {...props} />)
  const row = (id: string) => view.container.querySelector<HTMLElement>(`[data-patch-id="${id}"]`)!
  const pick = (id: string) => fireEvent.click(within(row(id)).getByTestId('preset-pick'))
  return { props, row, pick, ...view }
}

const list = () => screen.getByTestId('preset-list')

describe('Return in the Presets list', () => {
  it('hands the picked preset to the page to load and lay, once, and loads nothing by itself', () => {
    const { props, pick } = show()
    pick(HALL.id)
    expect(fireEvent.keyDown(list(), { key: 'Enter' })).toBe(false)
    expect(props.onLayAcross).toHaveBeenCalledExactlyOnceWith(HALL)
    // The page loads it before it lays it, so the stroke is the last step to undo.
    expect(props.onLoad).not.toHaveBeenCalled()
  })

  it('lays one for a key held down', () => {
    const { props, pick } = show()
    pick(HALL.id)
    fireEvent.keyDown(list(), { key: 'Enter' })
    fireEvent.keyDown(list(), { key: 'Enter', repeat: true })
    expect(props.onLayAcross).toHaveBeenCalledTimes(1)
  })

  it('leaves the footer\'s Load and a double-click as they were: the preset goes onto Keys and nothing is laid', () => {
    const { props, row, pick } = show()
    pick(HALL.id)
    fireEvent.click(screen.getByTestId('preset-load'))
    fireEvent.doubleClick(within(row(ECHOES.id)).getByTestId('preset-pick'))
    expect(props.onLoad).toHaveBeenCalledTimes(2)
    expect(props.onLayAcross).not.toHaveBeenCalled()
  })

  it('holds everything while a preset is being rendered for the field, and shows which', () => {
    const { props, pick } = show({ layingId: HALL.id })
    pick(HALL.id)
    const load = screen.getByTestId('preset-load') as HTMLButtonElement
    expect(load.disabled).toBe(true)
    expect(load.textContent).toBe('Loading…')
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(props.onLoad).not.toHaveBeenCalled()
    expect(props.onLayAcross).not.toHaveBeenCalled()
  })

  it('lays nothing while nothing can load: audio off, or another instrument on its way', () => {
    const off = show({ enabled: false })
    off.pick(HALL.id)
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(off.props.onLayAcross).not.toHaveBeenCalled()
    off.unmount()
    const busy = show({ canLoad: false })
    busy.pick(HALL.id)
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(busy.props.onLayAcross).not.toHaveBeenCalled()
    expect(busy.props.onLoad).not.toHaveBeenCalled()
  })

  it('only loads where the page gives it nothing more to do', () => {
    const { props, pick } = show({ onLayAcross: undefined })
    pick(HALL.id)
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(props.onLoad).toHaveBeenCalledExactlyOnceWith(HALL)
    expect(list().getAttribute('aria-label')).toBe('The sounds: up and down pick, Space plays and stops, Return loads')
    expect(resolveInfo(list())!.text).toContain('It loads the picked preset.')
  })

  it('is said by the list and the info view, and no control is left without a text', () => {
    const view = show()
    expect(list().getAttribute('aria-label')).toContain('Return loads the picked preset onto Keys and lays it as one stroke across the whole piece')
    const info = resolveInfo(list())!.text
    expect(info).toContain('It loads the picked preset onto Keys and lays it as one stroke across the whole piece, playing the piece\'s chords.')
    expect(undescribedControls(view.container)).toEqual([])
  })
})

describe('Return in the Chains list', () => {
  it('loads the picked chain and says no more than that', () => {
    render(
      <ChainBrowser
        enabled
        channel="master"
        onChannelChange={() => {}}
        sound={null}
        loadedOn={new Map()}
        loadingId={null}
        preview={IDLE_PREVIEW}
        error={null}
        onLoad={() => {}}
        onPreview={() => {}}
      />,
    )
    expect(screen.getByTestId('chain-list').getAttribute('aria-label')).toBe('The chains: up and down pick, Space plays and stops, Return loads')
  })
})
