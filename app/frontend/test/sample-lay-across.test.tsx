// @vitest-environment jsdom
//
// Return on the picked row of the browser's Samples list: that sound is to
// lie across the whole piece. The list asks for it once; the page lays the
// stroke (`strokeAcross`).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { resetPickPrefs } from '@/pages/live/pick-prefs'
import SampleBrowser, { type BrowserView } from '@/pages/live/sample-browser'
import type { SampleItem } from '@/pages/live/sample-library'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  // Recent picks are kept in the browser, in one store the page shares.
  localStorage.clear()
  resetPickPrefs()
})

type Props = ComponentProps<typeof SampleBrowser>

const local = (id: number, name: string): SampleItem => ({ id, name, url: `blob:${name}` })
const AIR = local(-1, 'Air.aif')
const BROKEN = local(-2, 'Broken.m4a')
const RAIN = local(-3, 'Rain.mp3')
const LOCAL_VIEW: BrowserView = { mode: 'samples', tab: 'local' }

function show(overrides: Partial<Props> = {}) {
  const props = {
    samples: [],
    localSamples: [AIR, BROKEN, RAIN],
    localFolderName: 'Sounds',
    view: LOCAL_VIEW,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    onLocalSamplesChange: vi.fn<Props['onLocalSamplesChange']>(),
    brushSampleId: RAIN.id,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    onOpenChain: vi.fn<NonNullable<Props['onOpenChain']>>(),
    onLayAcross: vi.fn<NonNullable<Props['onLayAcross']>>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
    sampleFaults: new Map([[BROKEN.id, 'Not audio the app can decode.']]),
    ...overrides,
  } satisfies Props
  const view = render(<SampleBrowser {...props} />)
  return { props, ...view }
}

const list = () => screen.getByTestId('sample-keys')
const row = (name: string) => screen.getAllByTestId('sample-row').find((item) => item.textContent!.includes(name))!

describe('Return in the Samples list', () => {
  it('asks for the picked sample to be laid across the piece, once', () => {
    const { props } = show()
    // Taken by the list: nothing behind it hears the key.
    expect(fireEvent.keyDown(list(), { key: 'Enter' })).toBe(false)
    expect(props.onLayAcross).toHaveBeenCalledExactlyOnceWith(RAIN)
    // It is not the double-click: the effects stay where they are.
    expect(props.onOpenChain).not.toHaveBeenCalled()
    expect(props.onPickBrush).not.toHaveBeenCalled()
  })

  it('lays one for a key held down, not one for every repeat', () => {
    const { props } = show()
    fireEvent.keyDown(list(), { key: 'Enter' })
    fireEvent.keyDown(list(), { key: 'Enter', repeat: true })
    fireEvent.keyDown(list(), { key: 'Enter', repeat: true })
    expect(props.onLayAcross).toHaveBeenCalledTimes(1)
  })

  it('counts as picking it to paint with: it is in Recent', () => {
    show()
    expect(screen.getByTestId('sample-scope-recent').textContent).toBe('Recent0')
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(screen.getByTestId('sample-scope-recent').textContent).toBe('Recent1')
  })

  it('lays nothing while no row is picked', () => {
    const { props } = show({ brushSampleId: null })
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(props.onLayAcross).not.toHaveBeenCalled()
  })

  it('lays nothing for a sound that could not be read', () => {
    const { props } = show({ brushSampleId: BROKEN.id })
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(props.onLayAcross).not.toHaveBeenCalled()
  })

  it('leaves Return on a cell of the row to that cell, and Return with a modifier alone', () => {
    const { props } = show()
    expect(fireEvent.keyDown(within(row('Rain.mp3')).getByTestId('sample-play'), { key: 'Enter' })).toBe(true)
    expect(fireEvent.keyDown(list(), { key: 'Enter', metaKey: true })).toBe(true)
    expect(fireEvent.keyDown(list(), { key: 'Enter', shiftKey: true })).toBe(true)
    expect(props.onLayAcross).not.toHaveBeenCalled()
  })

  it('does nothing where the page gives it nothing to do', () => {
    show({ onLayAcross: undefined })
    // Not taken: the key goes on to whoever is behind the list.
    expect(fireEvent.keyDown(list(), { key: 'Enter' })).toBe(true)
  })

  it('is said by the list, by each row and by the info view', () => {
    const view = show()
    expect(list().getAttribute('aria-label')).toContain('Return lays the picked one across the piece')
    expect(resolveInfo(list())!.text).toContain('Return lays it across the whole piece')
    expect(resolveInfo(row('Air.aif'))!.text).toContain('Return lays it across the whole piece, on the first rows free the whole way; with none free it lays nothing.')
    // A row that cannot be read says why instead.
    expect(resolveInfo(row('Broken.m4a'))!.text).not.toContain('Return')
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('says in the footer why nothing was laid when the room is full, in place of the line on the brush', () => {
    const note = 'Nothing laid: no 2 rows together are free across the whole piece. Erase a stroke, or pick a smaller brush.'
    const view = show({ layNote: note })
    const said = screen.getByTestId('sample-lay-note')
    expect(said.textContent).toBe(note)
    expect(said.getAttribute('role')).toBe('status')
    expect(screen.getByTestId('sample-footer').contains(said)).toBe(true)
    expect(resolveInfo(screen.getByTestId('sample-footer'))!.text).toContain('When Return finds no rows free across the whole piece it lays nothing')
    expect(undescribedControls(view.container)).toEqual([])
    view.unmount()
    // No note, no line.
    show()
    expect(screen.queryByTestId('sample-lay-note')).toBeNull()
  })

  it('is not promised where it does nothing', () => {
    show({ onLayAcross: undefined })
    expect(list().getAttribute('aria-label')).not.toContain('Return')
    expect(resolveInfo(list())!.text).not.toContain('Return')
    expect(resolveInfo(row('Air.aif'))!.text).not.toContain('Return')
  })
})
