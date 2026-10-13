// @vitest-environment jsdom
//
// The Made tab of the browser's samples: the sounds made in the app, which
// can be painted with, heard and deleted, and the tab the page can show for
// the agent.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState, type ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { findInfo } from '@kieranklaassen/live-mix/react'

import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import SampleBrowser, {
  formatLength,
  type BrowserView,
  type FactorySampleItem,
  type GenerateControls,
} from '@/pages/live/sample-browser'
import { SAMPLE_DRAG_MIME, readSampleDragData } from '@/pages/live/sample-drag'

import { undescribedControls } from './info-coverage'
import { addedFolder, localPane } from './local-folders-pane'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

const made = (offset: number, name: string, overrides: Partial<FactorySampleItem> = {}): FactorySampleItem => ({
  id: MADE_SAMPLE_ID_BASE + offset,
  name,
  url: madeSoundUrl(MADE_SAMPLE_ID_BASE + offset),
  kind: 'pad',
  durationSec: 24,
  description: `${name}, made here.`,
  ...overrides,
})

const GLASS = made(0, 'Glass pad', { description: 'A slow glassy pad in D minor.' })
const RAIN = made(1, 'Rain on tin', { kind: 'texture', durationSec: 75 })
const BELL = made(2, 'Night bell', { kind: 'oneshot', durationSec: 6 })
const MADE = [GLASS, RAIN, BELL]

const FACTORY: FactorySampleItem[] = [
  {
    id: 1_000_000_000,
    name: 'Shipped drone',
    url: '/shipped-drone',
    kind: 'drone',
    durationSec: 30,
    description: 'Ships with the app.',
  },
]

type Props = ComponentProps<typeof SampleBrowser>

/** The row of kinds, as far as the browser needs it to draw one. */
const GENERATE: GenerateControls = {
  keyName: 'C major',
  chords: ['C', 'Dm', 'Em', 'F', 'G', 'Am', 'B°'],
  busy: null,
  error: null,
  onGenerate: () => {},
  generated: new Set(),
  onAnother: () => {},
}

function show(overrides: Partial<Props> = {}) {
  const props = {
    samples: [],
    factorySamples: FACTORY,
    madeSamples: MADE,
    onDeleteMade: vi.fn<NonNullable<Props['onDeleteMade']>>(),
    localSamples: [],
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    brushSampleId: null,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
    ...overrides,
  } satisfies Props
  const view = render(<SampleBrowser {...props} />)
  return { props, ...view }
}

const tab = (id: BrowserView['tab']) => screen.getByTestId(`browser-tab-${id}`)
const selected = (id: BrowserView['tab']) => tab(id).getAttribute('aria-pressed') === 'true'
const rows = () => screen.queryAllByTestId('sample-row')
const row = (name: string) => rows().find((item) => item.textContent!.includes(name))!

describe('SampleBrowser Made tab', () => {
  it('folds the ways to make a sound behind a press under Factory, and never under Made or over what went wrong', () => {
    const { rerender, props } = show({ generate: GENERATE })
    const offer = () => screen.getByTestId('generate')
    // Where the head is folded the stylesheet shows the frame alone while it says shut: every way stays in the page.
    expect(offer().dataset.folds).toBe('shut')
    expect(within(offer()).getByTestId('generate-drone')).toBeTruthy()
    const unfold = () => screen.getByTestId('generate-unfold')
    expect(unfold().getAttribute('aria-expanded')).toBe('false')
    expect(unfold().getAttribute('data-lm-info')).toContain('Shows the chord and the kinds')
    fireEvent.click(unfold())
    expect(offer().dataset.folds).toBe('open')
    expect(unfold().getAttribute('aria-expanded')).toBe('true')
    fireEvent.click(unfold())
    expect(offer().dataset.folds).toBe('shut')

    // Why the last sound was not made is inside the frame, so the frame is open while it is said.
    rerender(<SampleBrowser {...props} generate={{ ...GENERATE, error: 'The sound could not be rendered.' }} />)
    expect(offer().dataset.folds).toBe('open')
    expect(screen.getByTestId('generate-error')).toBeTruthy()
    rerender(<SampleBrowser {...props} generate={GENERATE} />)

    // Under Made making is what the source is for: nothing folds, and there is no cell to fold it with.
    fireEvent.click(tab('made'))
    expect(offer().dataset.folds).toBeUndefined()
    expect(screen.queryByTestId('generate-unfold')).toBeNull()
  })

  it('reads from the top: the search, From with what the picked source holds, Show only, and Make a new sound in a frame of its own', () => {
    const pad: FactorySampleItem = { ...FACTORY[0], id: FACTORY[0].id + 1, name: 'Shipped pad', url: '/shipped-pad', kind: 'pad' }
    show({ factorySamples: [...FACTORY, pad], generate: GENERATE, onPreviewModeChange: () => {} })
    const head = screen.getByTestId('sample-head')
    const order = ['sample-filter', 'preview-mode', 'browser-tab-factory', 'sample-scope', 'generate'].map((id) => within(head).getByTestId(id))
    for (let index = 1; index < order.length; index++) {
      expect(order[index - 1].compareDocumentPosition(order[index]) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    }
    // The source is one choice in a group that says what the picked one holds.
    const from = within(head).getByRole('group', { name: 'From' })
    expect(within(from).getByRole('group', { name: 'Browser source' })).toBeTruthy()
    expect(screen.getByTestId('source-holds').textContent).toBe('The sounds that ship with the app')
    fireEvent.click(tab('made'))
    expect(screen.getByTestId('source-holds').textContent).toBe('Sounds made here, kept in this browser')
    // What narrows the list is a group of its own, All first, and the kinds of the factory sounds are in it.
    const only = within(head).getByRole('group', { name: 'Show only' })
    expect(within(only).getByTestId('sample-scope').firstElementChild).toBe(screen.getByTestId('sample-scope-all'))
    fireEvent.click(tab('factory'))
    expect(within(only).getByTestId('sample-kinds')).toBeTruthy()
    expect(only.textContent).toContain('Press a kind to see it alone')
    // Making is not narrowing: it stands after both, named, with one sentence and the chord beside its name.
    const offer = within(head).getByRole('group', { name: 'Make a new sound' })
    expect(offer).toBe(screen.getByTestId('generate'))
    expect(within(offer).getByTestId('generate-key').textContent).toBe('Press a kind for a new one in C major, the key of the piece, kept under Made.')
    expect(within(offer).getByTestId('generate-chord')).toBeTruthy()
    expect(only.contains(offer)).toBe(false)
  })

  it('is there once the page hands it the made sounds, even before any is made', () => {
    const without = show({ madeSamples: undefined })
    expect(screen.queryByTestId('browser-tab-made')).toBeNull()
    without.unmount()

    show({ madeSamples: [] })
    expect(tab('made').textContent).toBe('Made')
    // It sits between Factory and Library, and is not where the pane opens.
    expect(within(screen.getByRole('group', { name: 'Browser source' })).getAllByRole('button').map((item) => item.textContent)).toEqual([
      'Factory',
      'Made',
      'Library',
      'Local',
    ])
    expect(selected('made')).toBe(false)
    expect(selected('factory')).toBe(true)
  })

  it('lists the made sounds with the kind and length their recipes give', () => {
    show()
    fireEvent.click(tab('made'))
    expect(selected('made')).toBe(true)
    expect(rows().map((item) => item.textContent)).toEqual([
      `Glass pad${formatLength(24)}×`,
      `Rain on tin${formatLength(75)}×`,
      `Night bell${formatLength(6)}×`,
    ])
    expect(row('Rain on tin').textContent).toContain('1:15')
    expect(row('Glass pad').querySelector('svg')).not.toBeNull()
    expect(row('Glass pad').title).toBe(
      'A slow glassy pad in D minor. Click to paint with it, or drag it onto the field.',
    )
    // Nothing to upload or open under Made.
    expect(screen.queryByTestId('sample-upload-form')).toBeNull()
    expect(screen.queryByTestId('local-folder-controls')).toBeNull()
  })

  it('prefers what the decoded sound turned out to be over what its recipe said', () => {
    show({ sampleInfo: new Map([[BELL.id, { peaks: null, analysis: null, durationSec: 9 }]]) })
    fireEvent.click(tab('made'))
    expect(row('Night bell').textContent).toContain(formatLength(9))
    expect(row('Glass pad').textContent).toContain(formatLength(24))
  })

  it('keeps the kind a sound was made as on its row, whatever is heard in it once it is read', () => {
    const kindOf = (name: string) => row(name).querySelector('svg[aria-label]')?.getAttribute('aria-label')
    show()
    expect(kindOf('Shipped drone')).toBe('Drone')
    cleanup()
    // Read, the drone is heard as a pad: its row still stands under Drone, and says Drone.
    const heard = { kind: 'pad' } as NonNullable<NonNullable<ReturnType<Props['sampleInfo']['get']>>['analysis']>
    show({ sampleInfo: new Map([[FACTORY[0].id, { peaks: null, analysis: heard, durationSec: 30 }]]) })
    expect(kindOf('Shipped drone')).toBe('Drone')
  })

  it('finds a sound by the kind its row says, whatever is heard in it once it is read', () => {
    const tanpura: FactorySampleItem = { ...FACTORY[0], name: 'Tanpura', url: '/tanpura', description: 'Four strings, plucked in turn.' }
    const heard = { kind: 'pad' } as NonNullable<NonNullable<ReturnType<Props['sampleInfo']['get']>>['analysis']>
    show({ factorySamples: [tanpura], sampleInfo: new Map([[tanpura.id, { peaks: null, analysis: heard, durationSec: 30 }]]) })
    const names = () => rows().map((item) => item.textContent)
    // Read, it is heard as a pad: it is still found as the drone its row and its group say it is, and not as a pad.
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'drone' } })
    expect(names()).toHaveLength(1)
    expect(names()[0]).toContain('Tanpura')
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'pad' } })
    expect(names()).toHaveLength(0)
  })

  it('asks for a sound’s effects on a double-click on its row, and not on one of the row’s buttons', () => {
    const onOpenChain = vi.fn<NonNullable<Props['onOpenChain']>>()
    const { container } = show({ onOpenChain })
    fireEvent.click(tab('made'))
    fireEvent.doubleClick(row('Glass pad'))
    expect(onOpenChain).toHaveBeenCalledTimes(1)
    expect(onOpenChain).toHaveBeenCalledWith(GLASS)
    fireEvent.doubleClick(within(row('Glass pad')).getByLabelText('Play'))
    fireEvent.doubleClick(within(row('Glass pad')).getByTestId('made-delete'))
    expect(onOpenChain).toHaveBeenCalledTimes(1)
    expect(findInfo(row('Glass pad'), document.body)?.entry.text).toContain(
      'A double-click opens its effects in the bottom bar.',
    )
    expect(undescribedControls(container)).toEqual([])
  })

  it('takes a double press as the row its first press was on, though the foot has opened over it by the second', () => {
    const onOpenChain = vi.fn<NonNullable<Props['onOpenChain']>>()
    const { props, rerender } = show({ onOpenChain })
    fireEvent.click(tab('made'))
    fireEvent.click(row('Glass pad'), { detail: 1 })
    expect(props.onPickBrush).toHaveBeenLastCalledWith(GLASS)
    // The page makes it the brush, and the foot opens: over the row, where it is among the last in sight.
    rerender(<SampleBrowser {...props} brushSampleId={GLASS.id} />)
    const foot = screen.getByTestId('sample-footer')
    fireEvent.click(foot, { detail: 2 })
    fireEvent.doubleClick(foot, { detail: 2 })
    expect(onOpenChain).toHaveBeenCalledTimes(1)
    expect(onOpenChain).toHaveBeenCalledWith(GLASS)

    // On another row, as when the rows moved: that row is not made the brush, and the first one's effects open.
    fireEvent.click(row('Rain on tin'), { detail: 1 })
    fireEvent.click(row('Night bell'), { detail: 2 })
    fireEvent.doubleClick(row('Night bell'), { detail: 2 })
    expect(onOpenChain).toHaveBeenCalledTimes(2)
    expect(onOpenChain).toHaveBeenLastCalledWith(RAIN)
    expect(props.onPickBrush).not.toHaveBeenCalledWith(BELL)

    // A press of one of a row's cells in between: no double press of a row is under way.
    fireEvent.click(row('Glass pad'), { detail: 1 })
    fireEvent.click(within(row('Glass pad')).getByLabelText('Play'), { detail: 1 })
    fireEvent.click(foot, { detail: 2 })
    fireEvent.doubleClick(foot, { detail: 2 })
    expect(onOpenChain).toHaveBeenCalledTimes(2)
  })

  it('says nothing of a double-click where the page gives it nothing to open', () => {
    show()
    fireEvent.click(tab('made'))
    fireEvent.doubleClick(row('Glass pad'))
    expect(findInfo(row('Glass pad'), document.body)?.entry.text).not.toContain('double-click')
  })

  it('paints with a made sound on a click and plays it on Play, like any other', () => {
    const { props } = show({ brushSampleId: RAIN.id, playingSampleId: BELL.id })
    fireEvent.click(tab('made'))
    expect(row('Rain on tin').getAttribute('aria-current')).toBe('true')
    expect(row('Glass pad').getAttribute('aria-current')).toBeNull()

    fireEvent.click(row('Glass pad'))
    expect(props.onPickBrush).toHaveBeenCalledTimes(1)
    expect(props.onPickBrush).toHaveBeenCalledWith(GLASS)

    // Play picks its row as a click on it does: the brush here is still Rain, so Glass pad is picked again.
    fireEvent.click(within(row('Glass pad')).getByLabelText('Play'))
    expect(props.onPlay).toHaveBeenCalledWith(GLASS)
    expect(props.onPickBrush).toHaveBeenCalledTimes(2)
    expect(props.onPickBrush).toHaveBeenLastCalledWith(GLASS)
    // Stop is its own gesture: the brush stays what it was.
    fireEvent.click(within(row('Night bell')).getByLabelText('Stop'))
    expect(props.onStop).toHaveBeenCalledTimes(1)
    expect(props.onPickBrush).toHaveBeenCalledTimes(2)
  })

  it('drags a made sound by its made: url, which the field accepts', () => {
    show()
    fireEvent.click(tab('made'))
    const carried = new Map<string, string>()
    const dataTransfer = {
      setData: (type: string, value: string) => void carried.set(type, value),
      getData: (type: string) => carried.get(type) ?? '',
      effectAllowed: 'none',
    }
    fireEvent.dragStart(row('Rain on tin'), { dataTransfer })
    expect(JSON.parse(carried.get(SAMPLE_DRAG_MIME)!)).toEqual({
      sampleId: RAIN.id,
      name: 'Rain on tin',
      url: `made:${RAIN.id}`,
    })
    expect(readSampleDragData(dataTransfer as unknown as DataTransfer)).toEqual({
      sampleId: RAIN.id,
      name: 'Rain on tin',
      url: RAIN.url,
    })
  })

  it('deletes a made sound with its × without picking it as the brush', () => {
    const { props } = show()
    fireEvent.click(tab('made'))
    expect(screen.getAllByTestId('made-delete')).toHaveLength(MADE.length)

    const remove = within(row('Rain on tin')).getByTestId('made-delete') as HTMLButtonElement
    expect(remove.getAttribute('aria-label')).toBe('Delete Rain on tin')
    expect(remove.title).toBe('Delete this sound')
    expect(remove.disabled).toBe(false)
    fireEvent.click(remove)
    expect(props.onDeleteMade).toHaveBeenCalledTimes(1)
    expect(props.onDeleteMade).toHaveBeenCalledWith(RAIN)
    expect(props.onPickBrush).not.toHaveBeenCalled()
  })

  it('holds the × of a sound that is in use and says what to do first', () => {
    const { props } = show({ madeInUse: new Set([GLASS.id]) })
    fireEvent.click(tab('made'))
    const held = within(row('Glass pad')).getByTestId('made-delete') as HTMLButtonElement
    expect(held.disabled).toBe(true)
    expect(held.title).toBe('In use: remove its strokes, and any sound made from it, first')
    fireEvent.click(held)
    expect(props.onDeleteMade).not.toHaveBeenCalled()

    const free = within(row('Night bell')).getByTestId('made-delete') as HTMLButtonElement
    expect(free.disabled).toBe(false)
    expect(free.title).toBe('Delete this sound')
    // A sound in use can still be painted with and heard.
    fireEvent.click(row('Glass pad'))
    expect(props.onPickBrush).toHaveBeenCalledWith(GLASS)
    expect((within(row('Glass pad')).getByLabelText('Play') as HTMLButtonElement).disabled).toBe(false)
  })

  it('has no × where made sounds cannot be deleted, nor on the sounds that ship', () => {
    const listed = show({ onDeleteMade: undefined })
    fireEvent.click(tab('made'))
    expect(rows()).toHaveLength(MADE.length)
    expect(screen.queryAllByTestId('made-delete')).toHaveLength(0)
    listed.unmount()

    show()
    expect(selected('factory')).toBe(true)
    expect(rows()).toHaveLength(FACTORY.length)
    expect(screen.queryAllByTestId('made-delete')).toHaveLength(0)
    expect(within(rows()[0]).queryByLabelText('Delete Shipped drone')).toBeNull()
  })

  it('says how to get a sound made while there is none, by what can be used to make one', () => {
    const MAKE = <p data-testid="make-row">make</p>
    const hint = (overrides: Partial<Props>) => {
      const view = show({ madeSamples: [], ...overrides })
      fireEvent.click(tab('made'))
      expect(screen.queryByTestId('sample-list')).toBeNull()
      const said = screen.getByText(/^Nothing made yet\./)
      const told = { text: said.textContent, info: findInfo(said, view.container)!.entry }
      expect(undescribedControls(view.container)).toEqual([])
      view.unmount()
      return told
    }

    // Make with the agent behind it, and the row of kinds: both.
    const both = hint({ make: MAKE, makeReady: true, generate: GENERATE })
    expect(both.text).toBe(
      'Nothing made yet. Say what you want in New sound, above, or press a kind for a new sound in the key of the piece.',
    )
    expect(both.info.text).toContain('Say what you want in New sound, above, such as a slow glassy pad in D, or press a kind')

    // Make is drawn but held (no agent here): the list does not point at what cannot be used.
    const held = hint({ make: MAKE, generate: GENERATE })
    expect(held.text).toBe('Nothing made yet. Press a kind above for a new sound in the key of the piece.')
    expect(held.info.text).toBe(
      'No sound has been made here yet. Press a kind in the row above for a new one in the key of the piece. It is listed here to paint with.',
    )
    expect(`${held.text} ${held.info.text}`).not.toMatch(/Make|New sound/)
    expect(hint({ make: MAKE, makeReady: false, generate: GENERATE }).text).toBe(held.text)

    // Ready without a row drawn is no Make either.
    expect(hint({ makeReady: true, generate: GENERATE }).text).toBe(held.text)

    const makeOnly = hint({ make: MAKE, makeReady: true })
    expect(makeOnly.text).toBe('Nothing made yet. Say what you want in New sound, above.')
    expect(makeOnly.info.text).not.toContain('press a kind')

    const neither = hint({ make: MAKE })
    expect(neither.text).toBe('Nothing made yet.')
    expect(neither.info.text).toBe('No sound has been made here yet. What an agent makes is listed here to paint with.')
  })

  it('heads the made sounds with Make, and leaves the presets and the chains to head their own lists with theirs', () => {
    const order = () =>
      [...screen.getByTestId('sample-browser').querySelectorAll('[data-testid]')]
        .map((item) => (item as HTMLElement).dataset.testid!)
        .filter((id) => ['make-row', 'sample-list', 'presets-panel', 'chains-panel', 'browser-tab-made'].includes(id))
    show({
      make: <p data-testid="make-row">make</p>,
      presets: <p data-testid="presets-panel">presets</p>,
      chains: <p data-testid="chains-panel">chains</p>,
    })
    // Factory, where the pane opens: no Make.
    expect(screen.queryByTestId('make-row')).toBeNull()
    fireEvent.click(tab('made'))
    expect(order()).toEqual(['browser-tab-made', 'make-row', 'sample-list'])
    fireEvent.click(tab('library'))
    expect(screen.queryByTestId('make-row')).toBeNull()

    // Nothing stands between the tabs and a list's own search: its Make row is inside it, under the search.
    fireEvent.click(screen.getByTestId('browser-mode-presets'))
    expect(order()).toEqual(['presets-panel'])
    fireEvent.click(screen.getByTestId('browser-mode-chains'))
    expect(order()).toEqual(['chains-panel'])
  })

  it('has no Make where the page hands it none', () => {
    show()
    fireEvent.click(tab('made'))
    expect(screen.queryByTestId('make')).toBeNull()
    expect(rows()).toHaveLength(MADE.length)
  })

  it('filters the made sounds by name and says when none match', () => {
    show()
    fireEvent.click(tab('made'))
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'RAIN' } })
    expect(rows().map((item) => item.textContent)).toEqual([`Rain on tin${formatLength(75)}×`])
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'tuba' } })
    expect(rows()).toHaveLength(0)
    expect(screen.getByTestId('sample-browser').textContent).toContain('No match.')
    expect(screen.getByTestId('sample-browser').textContent).not.toContain('Nothing made yet')
  })

  it('shows a sound that was just made without being reopened', () => {
    const { props, rerender } = show({ madeSamples: [GLASS] })
    fireEvent.click(tab('made'))
    expect(rows()).toHaveLength(1)
    rerender(<SampleBrowser {...props} madeSamples={[GLASS, RAIN]} />)
    expect(selected('made')).toBe(true)
    expect(rows()).toHaveLength(2)
    expect(row('Rain on tin').textContent).toContain(formatLength(75))
  })

  it('says in the info view what every control of the Made tab does', () => {
    // Made sounds: one in use, one the brush with its colour, one sounding.
    const listed = show({
      madeInUse: new Set([GLASS.id]),
      brushSampleId: RAIN.id,
      brushColours: new Map([[RAIN.id, 2]]),
      playingSampleId: BELL.id,
      previewMode: true,
      onPreviewModeChange: vi.fn(),
    })
    fireEvent.click(tab('made'))
    expect(screen.getAllByTestId('made-delete')).toHaveLength(MADE.length)
    expect(undescribedControls(listed.container)).toEqual([])
    // A filter that nothing matches.
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'tuba' } })
    expect(undescribedControls(listed.container)).toEqual([])
    listed.unmount()

    // Nothing made yet.
    const empty = show({ madeSamples: [] })
    fireEvent.click(tab('made'))
    expect(undescribedControls(empty.container)).toEqual([])
  })
})

describe('SampleBrowser shown by the page', () => {
  it('shows the list and tab the page names, and asks the page to change them', () => {
    const onViewChange = vi.fn()
    const { props, rerender } = show({ view: { mode: 'samples', tab: 'made' }, onViewChange })
    expect(selected('made')).toBe(true)
    expect(rows()).toHaveLength(MADE.length)

    // The page holds the view: a click asks, and nothing moves until the page says so.
    fireEvent.click(tab('library'))
    expect(onViewChange).toHaveBeenCalledTimes(1)
    expect(onViewChange).toHaveBeenLastCalledWith({ mode: 'samples', tab: 'library' })
    expect(selected('made')).toBe(true)

    rerender(<SampleBrowser {...props} view={{ mode: 'samples', tab: 'library' }} />)
    expect(selected('library')).toBe(true)
    expect(selected('made')).toBe(false)
    expect(screen.getByTestId('sample-upload-form')).toBeTruthy()

    // The agent shows the person where what it made is.
    rerender(<SampleBrowser {...props} view={{ mode: 'samples', tab: 'made' }} />)
    expect(selected('made')).toBe(true)
    expect(rows()).toHaveLength(MADE.length)
  })

  it('keeps the tab when the page is asked for another list, and the list when asked for another tab', () => {
    const onViewChange = vi.fn()
    show({
      view: { mode: 'samples', tab: 'made' },
      onViewChange,
      presets: <p data-testid="presets-panel">presets</p>,
      chains: <p data-testid="chains-panel">chains</p>,
    })
    fireEvent.click(screen.getByTestId('browser-mode-presets'))
    expect(onViewChange).toHaveBeenLastCalledWith({ mode: 'presets', tab: 'made' })
    fireEvent.click(tab('factory'))
    expect(onViewChange).toHaveBeenLastCalledWith({ mode: 'samples', tab: 'factory' })
    expect(screen.queryByTestId('presets-panel')).toBeNull()
  })

  it('shows the presets or chains when the page names that list', () => {
    const { props, rerender } = show({
      view: { mode: 'chains', tab: 'made' },
      presets: <p data-testid="presets-panel">presets</p>,
      chains: <p data-testid="chains-panel">chains</p>,
    })
    expect(screen.getByTestId('sample-browser').dataset.mode).toBe('chains')
    expect(screen.getByTestId('chains-panel')).toBeTruthy()
    expect(screen.queryByTestId('browser-tab-made')).toBeNull()

    rerender(<SampleBrowser {...props} view={{ mode: 'samples', tab: 'made' }} />)
    expect(screen.queryByTestId('chains-panel')).toBeNull()
    expect(selected('made')).toBe(true)
  })

  it('follows a page that keeps the view in its own state', () => {
    const seen: BrowserView[] = []
    function Page() {
      const [view, setView] = useState<BrowserView>({ mode: 'samples', tab: 'factory' })
      return (
        <SampleBrowser
          samples={[]}
          factorySamples={FACTORY}
          madeSamples={MADE}
          view={view}
          onViewChange={(next) => {
            seen.push(next)
            setView(next)
          }}
          localSamples={[]}
          enabled
          playingSampleId={null}
          onPlay={() => {}}
          onStop={() => {}}
          brushSampleId={null}
          onPickBrush={() => {}}
          brushColours={new Map()}
          sampleInfo={new Map()}
        />
      )
    }
    render(<Page />)
    expect(selected('factory')).toBe(true)
    fireEvent.click(tab('made'))
    expect(selected('made')).toBe(true)
    expect(rows()).toHaveLength(MADE.length)
    fireEvent.click(tab('local'))
    expect(selected('local')).toBe(true)
    expect(seen).toEqual([
      { mode: 'samples', tab: 'made' },
      { mode: 'samples', tab: 'local' },
    ])
  })

  it('holds its own view when the page does not, and still says where it went', () => {
    const onViewChange = vi.fn()
    show({ onViewChange })
    expect(selected('factory')).toBe(true)
    fireEvent.click(tab('made'))
    expect(selected('made')).toBe(true)
    expect(onViewChange).toHaveBeenCalledWith({ mode: 'samples', tab: 'made' })
  })

  it('says in the info view what every control of the other tabs does', () => {
    const MINE = { id: 1, name: 'Mine', url: '/mine.wav' }
    const TAKES = [
      { id: 21, name: 'Take 1', url: 'take:21', durationSec: 12 },
      { id: 22, name: 'Take 2', url: 'take:22', durationSec: 40 },
    ]
    const panels = {
      presets: <p data-testid="presets-panel">presets</p>,
      chains: <p data-testid="chains-panel">chains</p>,
    }
    const at = (tab: BrowserView['tab'], overrides: Partial<Props> = {}) => {
      const shown = show({ view: { mode: 'samples', tab }, takes: [], ...panels, ...overrides })
      expect(selected(tab)).toBe(true)
      return shown
    }

    // Library: the upload row before and after a file is chosen, and a sample with its ×.
    const library = at('library', { samples: [MINE] })
    expect(rows()).toHaveLength(1)
    expect(undescribedControls(library.container)).toEqual([])
    const file = screen.getByTestId('sample-upload-form').querySelector('input[type="file"]')!
    fireEvent.change(file, { target: { files: [new File(['a'], 'rain.wav', { type: 'audio/wav' })] } })
    expect(screen.getByTestId('sample-upload-form').textContent).toContain('rain.wav')
    expect(undescribedControls(library.container)).toEqual([])
    library.unmount()
    const noUploads = at('library')
    expect(undescribedControls(noUploads.container)).toEqual([])
    noUploads.unmount()

    // Local: a folder added, with a file and its ×, and no folder yet.
    const kick = { id: -1, name: 'kick.wav', url: 'blob:kick' }
    const local = at('local', { localSamples: [kick], localFolders: localPane([addedFolder('drums', 'Drums', [kick])]) })
    expect(screen.getByTestId('local-folder-remove')).toBeTruthy()
    expect(undescribedControls(local.container)).toEqual([])
    local.unmount()
    const noFolder = at('local', { localFolders: localPane([]) })
    expect(screen.getByTestId('add-local-folder')).toBeTruthy()
    expect(screen.queryByTestId('local-folder-remove')).toBeNull()
    expect(undescribedControls(noFolder.container)).toEqual([])
    noFolder.unmount()

    // Takes: one in use, each with its ↓ and ×, in a browser that is not keeping them; and none recorded.
    const takes = at('takes', {
      takes: TAKES,
      takesInUse: new Set([21]),
      takesPersistent: false,
      onSaveTake: vi.fn(),
      onDeleteTake: vi.fn(),
    })
    expect(screen.getAllByTestId('take-save')).toHaveLength(TAKES.length)
    expect(screen.getAllByTestId('take-delete')).toHaveLength(TAKES.length)
    expect(screen.getByTestId('takes-not-kept')).toBeTruthy()
    expect(undescribedControls(takes.container)).toEqual([])
    takes.unmount()
    const noTakes = at('takes')
    expect(undescribedControls(noTakes.container)).toEqual([])
  })
})

describe('SampleBrowser Pull instrument cell', () => {
  it('stands on a row under Made, opens that sound, and paints with nothing', () => {
    const onPull = vi.fn<NonNullable<Props['onPull']>>()
    const { props, container } = show({ onPull })
    // Factory sounds have no such cell: it is for what was made, opened from a folder, or recorded.
    expect(screen.queryByTestId('sample-pull')).toBeNull()
    fireEvent.click(tab('made'))
    const cell = within(row('Glass pad')).getByTestId('sample-pull')
    expect(cell.getAttribute('aria-label')).toBe('Pull instrument out of Glass pad')
    expect(findInfo(cell)?.entry.text).toContain('every note and hit in it marked and named')
    fireEvent.click(cell)
    expect(onPull).toHaveBeenCalledWith(GLASS)
    expect(props.onPickBrush).not.toHaveBeenCalled()
    expect(undescribedControls(container)).toEqual([])
  })

  it('is left out where the page hands no way to open one, and waits for audio', () => {
    const none = show()
    fireEvent.click(tab('made'))
    expect(screen.queryByTestId('sample-pull')).toBeNull()
    none.unmount()
    show({ onPull: vi.fn(), enabled: false })
    fireEvent.click(tab('made'))
    const cell = within(row('Glass pad')).getByTestId('sample-pull') as HTMLButtonElement
    expect(cell.disabled).toBe(true)
    expect(findInfo(cell)?.entry.text).toContain('audio engine')
  })
})
