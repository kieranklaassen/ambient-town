// @vitest-environment jsdom
//
// The foot of the browser's pane: how loud its previews are. The fader is the
// kit's, as a mixer strip's is; the page keeps the level and gives it to the
// engine.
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
  localStorage.clear()
  resetPickPrefs()
})

type Props = ComponentProps<typeof SampleBrowser>

const local = (id: number, name: string): SampleItem => ({ id, name, url: `blob:${name}` })
const AIR = local(-1, 'Air.aif')
const RAIN = local(-3, 'Rain.mp3')
const LOCAL_VIEW: BrowserView = { mode: 'samples', tab: 'local' }

function show(overrides: Partial<Props> = {}) {
  const props = {
    samples: [],
    localSamples: [AIR, RAIN],
    localFolderName: 'Sounds',
    view: LOCAL_VIEW,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    onLocalSamplesChange: vi.fn<Props['onLocalSamplesChange']>(),
    brushSampleId: RAIN.id,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map(),
    previewVolume: -12,
    onPreviewVolumeChange: vi.fn<NonNullable<Props['onPreviewVolumeChange']>>(),
    ...overrides,
  } satisfies Props
  const view = render(<SampleBrowser {...props} />)
  return { props, ...view }
}

const volume = () => screen.getByTestId('preview-volume')
const slider = () => within(volume()).getByRole('slider')
const level = () => screen.getByTestId('preview-volume-db')

describe('the preview volume at the foot of the browser', () => {
  it('stands under the list, as one group that says its level', () => {
    show()
    expect(volume().getAttribute('role')).toBe('group')
    expect(volume().getAttribute('aria-label')).toBe('Preview volume')
    // After the list in the pane: the foot, where the search is the head.
    expect(screen.getByTestId('sample-keys').compareDocumentPosition(volume()) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(screen.getByTestId('sample-filter').compareDocumentPosition(volume()) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(slider().getAttribute('aria-label')).toBe('Preview volume')
    expect(slider().getAttribute('aria-valuetext')).toBe('−12.0 dB')
    expect(level().textContent).toBe('−12.0 dB')
  })

  it('reads as a strip does at its rest, over it and at its foot', () => {
    const { props, rerender } = show({ previewVolume: 0 })
    expect(level().textContent).toBe('0.0 dB')
    rerender(<SampleBrowser {...props} previewVolume={3} />)
    expect(level().textContent).toBe('+3.0 dB')
    rerender(<SampleBrowser {...props} previewVolume={-60} />)
    expect(level().textContent).toBe('−∞ dB')
    expect(slider().getAttribute('aria-valuetext')).toBe('−∞ dB')
    // A level from outside the fader's travel is shown at its end.
    rerender(<SampleBrowser {...props} previewVolume={40} />)
    expect(level().textContent).toBe('+6.0 dB')
  })

  it('is turned with the arrow keys, a tenth of a dB at a time, and tells the page', () => {
    const { props } = show()
    slider().focus()
    fireEvent.keyDown(slider(), { key: 'ArrowUp' })
    expect(props.onPreviewVolumeChange).toHaveBeenLastCalledWith(-11.9)
    fireEvent.keyDown(slider(), { key: 'ArrowDown' })
    expect(props.onPreviewVolumeChange).toHaveBeenLastCalledWith(-12.1)
    // The keys are the fader's: the list does not walk on them, and nothing is picked or played.
    expect(props.onPickBrush).not.toHaveBeenCalled()
    expect(props.onPlay).not.toHaveBeenCalled()
  })

  it('goes back to where it rests on a double-click', () => {
    const { props } = show()
    fireEvent.doubleClick(slider())
    expect(props.onPreviewVolumeChange).toHaveBeenLastCalledWith(0)
  })

  it('is not there where the page keeps no preview volume', () => {
    show({ onPreviewVolumeChange: undefined })
    expect(screen.queryByTestId('preview-volume')).toBeNull()
  })

  it('is held on a remote, which has no sound of its own, and says where the row is heard', () => {
    const { props } = show({ remote: { main: 'Studio', library: true } })
    expect(slider().getAttribute('aria-disabled')).toBe('true')
    fireEvent.keyDown(slider(), { key: 'ArrowUp' })
    expect(props.onPreviewVolumeChange).not.toHaveBeenCalled()
    expect(resolveInfo(slider())!.text).toBe('Held on a remote: a row played from here is heard on Studio, at the preview volume set there.')
  })

  it('says in the info view what it is, what it leaves alone and where it is kept', () => {
    const view = show()
    for (const part of [volume(), slider(), level()]) {
      expect(resolveInfo(part)!.title).toBe('Preview volume')
    }
    const text = resolveInfo(slider())!.text
    expect(text).toContain('How loud a row is heard before you use it: a sample, a preset, a chain, an effect or an instrument, here and in the pickers.')
    expect(text).toContain('Nothing in the piece changes, and painting sounds as loud as the stroke will.')
    expect(text).toContain('remembered in this browser and not saved with a piece')
    expect(resolveInfo(level())!.text).toContain('0.0 is a preview as loud as it was made, −∞ is silent')
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('says of a play cell that it picks its row, but not on the row that is the brush already', () => {
    show()
    const play = (name: string) => within(screen.getAllByTestId('sample-row').find((item) => item.textContent!.includes(name))!).getByTestId('sample-play')
    expect(resolveInfo(play('Air.aif'))!.text).toContain('Plays this sound once and picks its row, so it is the brush and the arrow keys go on from it.')
    expect(resolveInfo(play('Rain.mp3'))!.text).toContain('Plays this sound once.')
  })
})
