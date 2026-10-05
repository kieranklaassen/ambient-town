// @vitest-environment jsdom
//
// The sound browser on a remote: its tabs list what the main station can
// play, sounds are made, uploaded and opened there and not here, and an
// empty tab says that the piece has no such sound.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { findInfo } from '@kieranklaassen/live-mix/react'

import { MADE_SAMPLE_ID_BASE, madeSoundUrl } from '@/audio/made-sounds'
import { takeSampleId, takeUrl } from '@/audio/takes'
import SampleBrowser, {
  formatLength,
  type BrowserView,
  type FactorySampleItem,
  type GenerateControls,
} from '@/pages/live/sample-browser'
import { emptyRemoteTab, soundRefusedLine, switchedOffInfo, switchedOffLine } from '@/pages/live/station-words'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

type Props = ComponentProps<typeof SampleBrowser>

const MAIN = 'Studio Mac'

const GENERATE: GenerateControls = {
  keyName: 'C major',
  chords: ['C', 'Dm', 'Em', 'F', 'G', 'Am', 'B°'],
  busy: null,
  error: null,
  onGenerate: () => {},
  generated: new Set(),
  onAnother: () => {},
}

const SHIPPED: FactorySampleItem = {
  id: 1_000_000_000,
  name: 'Shipped drone',
  url: '/shipped-drone',
  kind: 'drone',
  durationSec: 30,
  description: 'Ships with the app.',
}

function show(overrides: Partial<Props> = {}) {
  const props = {
    remote: { main: MAIN, library: true },
    samples: [],
    factorySamples: [],
    madeSamples: [],
    takes: [],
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

const open = (id: BrowserView['tab']) => fireEvent.click(screen.getByTestId(`browser-tab-${id}`))
const rows = () => screen.queryAllByTestId('sample-row')

describe('SampleBrowser on a remote', () => {
  it('says of an empty Made, Local or Takes tab that the piece has no such sound', () => {
    const view = show()
    for (const tab of ['made', 'local', 'takes'] as const) {
      open(tab)
      const words = emptyRemoteTab(tab, MAIN)
      const said = screen.getByText(words.text)
      expect(findInfo(said, view.container)!.entry).toMatchObject({ title: words.heading, text: words.info })
    }
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('makes, uploads and opens no sound: the row for it says where sounds are kept', () => {
    // The page hands over nothing to make with; a row handed over all the same is not drawn.
    const view = show({ factorySamples: [SHIPPED], generate: GENERATE, make: <div data-testid="make-row" /> })
    for (const tab of ['factory', 'made', 'library', 'local'] as const) {
      open(tab)
      expect(screen.queryByTestId('make-row')).toBeNull()
      expect(screen.queryByTestId('generate')).toBeNull()
      expect(screen.queryByTestId('sample-upload-form')).toBeNull()
      expect(screen.queryByTestId('local-folder-controls')).toBeNull()
      const said = screen.getByTestId('sounds-on-main')
      expect(said.textContent).toBe(switchedOffLine('sounds', MAIN))
      expect(findInfo(said, view.container)!.entry.text).toBe(switchedOffInfo('sounds', MAIN))
    }
    // The Takes tab had no such row, and what it says of this browser's storage is not about the piece's takes.
    open('takes')
    expect(screen.queryByTestId('sounds-on-main')).toBeNull()
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('says of an empty Library tab that the main station cannot play Library sounds, when it cannot', () => {
    show({ remote: { main: MAIN, library: false } })
    open('library')
    expect(screen.getByText(soundRefusedLine('library', MAIN))).toBeTruthy()
  })

  it('lists a made sound and a take of the piece before the main station has said what they look like', () => {
    // Neither has a kind or a length until its look arrives: the row is its name alone.
    const made = { id: MADE_SAMPLE_ID_BASE + 3, name: 'Their pad', url: madeSoundUrl(MADE_SAMPLE_ID_BASE + 3), description: '' }
    const take = { id: takeSampleId(2), name: 'Take 2', url: takeUrl(takeSampleId(2)) }
    const view = show({ madeSamples: [made], takes: [take] })
    open('made')
    expect(rows().map((row) => row.textContent)).toEqual([expect.stringContaining('Their pad')])
    open('takes')
    expect(rows()).toHaveLength(1)
    expect(rows()[0].textContent).toContain('Take 2')
    expect(rows()[0].textContent).not.toContain(formatLength(0))
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('is as it was where the station plays: its own rows, and its own words for an empty list', () => {
    show({ remote: null, generate: GENERATE })
    open('library')
    expect(screen.getByTestId('sample-upload-form')).toBeTruthy()
    expect(screen.queryByTestId('sounds-on-main')).toBeNull()
    open('made')
    expect(screen.getByTestId('generate')).toBeTruthy()
    expect(screen.queryByText(emptyRemoteTab('made', null).text)).toBeNull()
  })
})
