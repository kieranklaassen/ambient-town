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

import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import SampleBrowser, {
  formatLength,
  type BrowserView,
  type FactorySampleItem,
} from '@/pages/live/sample-browser'
import { SAMPLE_DRAG_MIME, readSampleDragData } from '@/pages/live/sample-drag'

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

function show(overrides: Partial<Props> = {}) {
  const props = {
    samples: [],
    factorySamples: FACTORY,
    madeSamples: MADE,
    onDeleteMade: vi.fn<NonNullable<Props['onDeleteMade']>>(),
    localSamples: [],
    localFolderName: null,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    onLocalSamplesChange: vi.fn<Props['onLocalSamplesChange']>(),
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
const selected = (id: BrowserView['tab']) => tab(id).getAttribute('aria-selected') === 'true'
const rows = () => screen.queryAllByTestId('sample-row')
const row = (name: string) => rows().find((item) => item.textContent!.includes(name))!

describe('SampleBrowser Made tab', () => {
  it('is there once the page hands it the made sounds, even before any is made', () => {
    const without = show({ madeSamples: undefined })
    expect(screen.queryByTestId('browser-tab-made')).toBeNull()
    without.unmount()

    show({ madeSamples: [] })
    expect(tab('made').textContent).toBe('Made')
    // It sits between Factory and Library, and is not where the pane opens.
    expect(screen.getAllByRole('tab').map((item) => item.textContent)).toEqual([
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
      `Glass pad${formatLength(24)}×Play`,
      `Rain on tin${formatLength(75)}×Play`,
      `Night bell${formatLength(6)}×Play`,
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

  it('paints with a made sound on a click and plays it on Play, like any other', () => {
    const { props } = show({ brushSampleId: RAIN.id, playingSampleId: BELL.id })
    fireEvent.click(tab('made'))
    expect(row('Rain on tin').getAttribute('aria-current')).toBe('true')
    expect(row('Glass pad').getAttribute('aria-current')).toBeNull()

    fireEvent.click(row('Glass pad'))
    expect(props.onPickBrush).toHaveBeenCalledTimes(1)
    expect(props.onPickBrush).toHaveBeenCalledWith(GLASS)

    fireEvent.click(within(row('Glass pad')).getByLabelText('Play'))
    expect(props.onPlay).toHaveBeenCalledWith(GLASS)
    fireEvent.click(within(row('Night bell')).getByLabelText('Stop'))
    expect(props.onStop).toHaveBeenCalledTimes(1)
    // Play and Stop are their own gestures: the brush stays what it was.
    expect(props.onPickBrush).toHaveBeenCalledTimes(1)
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

  it('says how to get a sound made while there is none', () => {
    show({ madeSamples: [] })
    fireEvent.click(tab('made'))
    expect(screen.queryByTestId('sample-list')).toBeNull()
    expect(screen.getByTestId('sample-browser').textContent).toContain(
      'Nothing made yet. Ask the agent for a sound: “a slow glassy pad in D”.',
    )
  })

  it('filters the made sounds by name and says when none match', () => {
    show()
    fireEvent.click(tab('made'))
    fireEvent.change(screen.getByTestId('sample-filter'), { target: { value: 'RAIN' } })
    expect(rows().map((item) => item.textContent)).toEqual([`Rain on tin${formatLength(75)}×Play`])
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
          localFolderName={null}
          enabled
          playingSampleId={null}
          onPlay={() => {}}
          onStop={() => {}}
          onLocalSamplesChange={() => {}}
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
})
