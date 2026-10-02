// @vitest-environment jsdom
//
// A sound that could not be read, in the browser's lists: a file that is not
// audio the app decodes, or one that has gone from its folder. Its row stays
// where it is, says it cannot be read, and says why.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import SampleBrowser, { type BrowserView } from '@/pages/live/sample-browser'
import type { SampleItem } from '@/pages/live/sample-library'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(cleanup)

type Props = ComponentProps<typeof SampleBrowser>

const local = (id: number, name: string): SampleItem => ({ id, name, url: `blob:${name}` })
const AIR = local(-1, 'Air.aif')
const LOSSLESS = local(-2, 'Lossless.m4a')
const RAIN = local(-3, 'Rain.mp3')
const LOCAL = [AIR, LOSSLESS, RAIN]
const ALAC = 'Apple Lossless (ALAC) cannot be decoded here. AAC in an M4A file can, and so can FLAC.'
const LOCAL_VIEW: BrowserView = { mode: 'samples', tab: 'local' }

function show(overrides: Partial<Props> = {}) {
  const props = {
    samples: [],
    localSamples: LOCAL,
    localFolderName: 'Sounds',
    view: LOCAL_VIEW,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    onLocalSamplesChange: vi.fn<Props['onLocalSamplesChange']>(),
    brushSampleId: null,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map([[RAIN.id, { peaks: null, analysis: null, durationSec: 12 }]]),
    sampleFaults: new Map([[LOSSLESS.id, ALAC]]),
    ...overrides,
  } satisfies Props
  const view = render(<SampleBrowser {...props} />)
  return { props, ...view }
}

const rows = () => screen.getAllByTestId('sample-row')
const row = (name: string) => rows().find((item) => item.textContent!.includes(name))!

describe('a sound that cannot be read', () => {
  it('stays in the list where it was, marked, with the reason on it', () => {
    show()
    expect(rows().map((item) => within(item).getByText(/\.\w+$/).textContent)).toEqual(['Air.aif', 'Lossless.m4a', 'Rain.mp3'])
    const marked = row('Lossless.m4a')
    expect(marked.hasAttribute('data-unreadable')).toBe(true)
    expect(within(marked).getByTestId('sample-unreadable').textContent).toBe('unreadable')
    expect(marked.getAttribute('title')).toBe(ALAC)
    // The info view says why, in the file's own words, and what the play cell does about it.
    const info = resolveInfo(marked)!
    expect(info.title).toBe('Cannot be read')
    expect(info.text).toContain(ALAC)
    expect(info.text).toContain('tries to read it again')
    expect(resolveInfo(within(marked).getByTestId('sample-play'))!.text).toBe('Tries to read this sound again. It has no audio now, and the row says why.')
  })

  it('leaves every other row as it is', () => {
    show()
    for (const name of ['Air.aif', 'Rain.mp3']) {
      const plain = row(name)
      expect(plain.hasAttribute('data-unreadable')).toBe(false)
      expect(within(plain).queryByTestId('sample-unreadable')).toBeNull()
      expect(plain.getAttribute('title')).toBe('Click to paint with this sample, or drag it onto the field')
      expect(resolveInfo(plain)!.title).toBe('Local file')
    }
    expect(screen.getAllByTestId('sample-unreadable')).toHaveLength(1)
  })

  it('is tried again from its play cell', () => {
    const { props } = show()
    fireEvent.click(within(row('Lossless.m4a')).getByTestId('sample-play'))
    expect(props.onPlay).toHaveBeenCalledWith(LOSSLESS)
  })

  it('says why under the list when it is the brush', () => {
    show({ brushSampleId: LOSSLESS.id })
    expect(screen.getByTestId('sample-footer').textContent).toContain(ALAC)
  })

  it('is plain again once it reads', () => {
    const { rerender, props } = show()
    rerender(<SampleBrowser {...props} sampleFaults={new Map()} />)
    expect(screen.queryByTestId('sample-unreadable')).toBeNull()
    expect(row('Lossless.m4a').hasAttribute('data-unreadable')).toBe(false)
  })

  it('needs no faults to be handed over at all', () => {
    show({ sampleFaults: undefined })
    expect(screen.queryByTestId('sample-unreadable')).toBeNull()
  })

  it('leaves no control without its text in the info view', () => {
    const { container } = show({ brushSampleId: LOSSLESS.id })
    expect(undescribedControls(container)).toEqual([])
  })
})
