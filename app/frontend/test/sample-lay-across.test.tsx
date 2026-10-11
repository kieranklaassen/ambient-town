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
    expect(screen.getByTestId('sample-scope-recent').textContent).toBe('Recent 0')
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(screen.getByTestId('sample-scope-recent').textContent).toBe('Recent 1')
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

  it('leaves Return on the star to the star, and Return with a modifier alone', () => {
    const { props } = show()
    expect(fireEvent.keyDown(within(row('Rain.mp3')).getByTestId('sample-star'), { key: 'Enter' })).toBe(true)
    expect(fireEvent.keyDown(within(row('Rain.mp3')).getByTestId('sample-star'), { key: 'Enter', shiftKey: true })).toBe(true)
    expect(fireEvent.keyDown(list(), { key: 'Enter', metaKey: true })).toBe(true)
    expect(fireEvent.keyDown(list(), { key: 'Enter', altKey: true, shiftKey: true })).toBe(true)
    expect(props.onLayAcross).not.toHaveBeenCalled()
  })

  it('hears the brush on Shift+Return, Live’s key for it, and lays nothing', () => {
    const { props } = show()
    // The list keeps the key, as it keeps Space.
    expect(fireEvent.keyDown(list(), { key: 'Enter', shiftKey: true })).toBe(false)
    expect(props.onPlay).toHaveBeenCalledExactlyOnceWith(RAIN)
    fireEvent.keyDown(list(), { key: 'Enter', shiftKey: true, repeat: true })
    expect(props.onPlay).toHaveBeenCalledTimes(1)
    expect(props.onLayAcross).not.toHaveBeenCalled()
  })

  it('lays the row of a play cell the focus is on: Space is the key that plays, Return the one that uses', () => {
    const { props } = show()
    const play = within(row('Air.aif')).getByTestId('sample-play')
    // Taken: Return does not press the cell, so nothing starts or stops.
    expect(fireEvent.keyDown(play, { key: 'Enter' })).toBe(false)
    expect(props.onLayAcross).toHaveBeenCalledExactlyOnceWith(AIR)
    expect(props.onPlay).not.toHaveBeenCalled()
    // Space on it is still the cell's own, and goes no further than the list.
    expect(fireEvent.keyDown(play, { key: ' ', code: 'Space' })).toBe(true)
    expect(props.onLayAcross).toHaveBeenCalledTimes(1)
  })

  it('lays the sound heard from its play cell: the cell picks its row, so Return is for it', () => {
    const { props, rerender } = show()
    fireEvent.click(within(row('Air.aif')).getByTestId('sample-play'))
    // What is heard is what is picked, picked before it sounds, and the click leaves the keys with the list.
    expect(props.onPickBrush).toHaveBeenCalledExactlyOnceWith(AIR)
    expect(props.onPlay).toHaveBeenCalledExactlyOnceWith(AIR)
    expect(props.onPickBrush.mock.invocationCallOrder[0]).toBeLessThan(props.onPlay.mock.invocationCallOrder[0])
    expect(document.activeElement).toBe(list())
    // The page makes it the brush.
    rerender(<SampleBrowser {...props} brushSampleId={AIR.id} />)
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(props.onLayAcross).toHaveBeenCalledExactlyOnceWith(AIR)
  })

  it('goes on from the row that was heard with the arrow keys', () => {
    const { props, rerender } = show()
    fireEvent.click(within(row('Air.aif')).getByTestId('sample-play'))
    rerender(<SampleBrowser {...props} brushSampleId={AIR.id} />)
    props.onPickBrush.mockClear()
    // Air is the first row: Down from it is Broken, not the row after the brush that was picked before.
    fireEvent.keyDown(list(), { key: 'ArrowDown' })
    expect(props.onPickBrush).toHaveBeenCalledExactlyOnceWith(BROKEN)
  })

  it('leaves the pick where it is when a play cell stops its sound, or is pressed on the brush', () => {
    const { props } = show({ playingSampleId: AIR.id })
    fireEvent.click(within(row('Air.aif')).getByTestId('sample-play'))
    expect(props.onStop).toHaveBeenCalledTimes(1)
    fireEvent.click(within(row('Rain.mp3')).getByTestId('sample-play'))
    expect(props.onPlay).toHaveBeenCalledExactlyOnceWith(RAIN)
    expect(props.onPickBrush).not.toHaveBeenCalled()
  })

  it('lays nothing for a heard sound that cannot be read', () => {
    const { props, rerender } = show()
    // Its play cell picks it as any row's does: the page tries to read it again.
    fireEvent.click(within(row('Broken.m4a')).getByTestId('sample-play'))
    expect(props.onPickBrush).toHaveBeenCalledExactlyOnceWith(BROKEN)
    rerender(<SampleBrowser {...props} brushSampleId={BROKEN.id} />)
    fireEvent.keyDown(list(), { key: 'Enter' })
    expect(props.onLayAcross).not.toHaveBeenCalled()
  })

  it('goes from the search into the list with Return or Down: onto the brush where the search left it, else onto the best match', () => {
    const { props } = show()
    const search = screen.getByTestId('sample-filter')
    search.focus()
    // The brush is still listed: the keys go to the list and nothing else changes.
    expect(fireEvent.keyDown(search, { key: 'Enter' })).toBe(false)
    expect(document.activeElement).toBe(list())
    expect(props.onPickBrush).not.toHaveBeenCalled()
    expect(props.onLayAcross).not.toHaveBeenCalled()
    // A search that leaves the brush out: the first row found becomes the brush.
    fireEvent.change(search, { target: { value: 'air' } })
    search.focus()
    expect(fireEvent.keyDown(search, { key: 'ArrowDown' })).toBe(false)
    expect(document.activeElement).toBe(list())
    expect(props.onPickBrush).toHaveBeenCalledExactlyOnceWith(AIR)
    // Nothing is laid by going in: that is the next Return.
    expect(props.onLayAcross).not.toHaveBeenCalled()
    expect(resolveInfo(search)!.text).toContain('Return or Down goes on into the list')
  })

  it('stays in the search with a modifier held: Shift+Down there selects what was typed to its end', () => {
    const { props } = show()
    const search = screen.getByTestId('sample-filter')
    fireEvent.change(search, { target: { value: 'air' } })
    search.focus()
    for (const held of [{ shiftKey: true }, { altKey: true }, { ctrlKey: true }, { metaKey: true }]) {
      // Not kept from the field, and the keys stay in it.
      expect(fireEvent.keyDown(search, { key: 'ArrowDown', ...held }), JSON.stringify(held)).toBe(true)
      expect(fireEvent.keyDown(search, { key: 'Enter', ...held }), JSON.stringify(held)).toBe(true)
    }
    expect(document.activeElement).toBe(search)
    expect(props.onPickBrush).not.toHaveBeenCalled()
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
    // Shift+Return hears a row there, as Space does; it is the Return that lays which is not said.
    expect(list().getAttribute('aria-label')).not.toContain('Return lays')
    expect(resolveInfo(list())!.text).not.toContain('Return lays')
    expect(resolveInfo(row('Air.aif'))!.text).not.toContain('Return')
  })
})
