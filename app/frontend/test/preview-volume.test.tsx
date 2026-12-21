// @vitest-environment jsdom
//
// The foot of the browser's pane: how loud its previews are. The slider is Pro
// UI's; the page keeps the level and gives it to the engine.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { resetPickPrefs } from '@/pages/live/pick-prefs'
import SampleBrowser, { type BrowserView } from '@/pages/live/sample-browser'
import type { SampleItem } from '@/pages/live/sample-library'

import { undescribedControls } from './info-coverage'
import { drawn, handSets, numberHost, sliderPart } from './pro-hand'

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
    view: LOCAL_VIEW,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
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
const fader = () => screen.getByTestId('preview-volume-fader')
/** What a screen reader is told of it: a level in words. */
const level = () => sliderPart(fader()).getAttribute('aria-valuetext')

describe('the preview volume at the foot of the browser', () => {
  it('stands under the list, as one group that says its level', async () => {
    show()
    await drawn()
    expect(volume().getAttribute('role')).toBe('group')
    expect(volume().getAttribute('aria-label')).toBe('Preview volume')
    // After the list in the pane: the foot, where the search is the head.
    expect(screen.getByTestId('sample-keys').compareDocumentPosition(volume()) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(screen.getByTestId('sample-filter').compareDocumentPosition(volume()) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(volume().contains(fader())).toBe(true)
    expect(sliderPart(fader()).getAttribute('aria-label')).toBe('Preview volume')
    expect(level()).toBe('−12.0 dB')
  })

  it('has the headphones of Play on click at its start, under every list a row is heard from', () => {
    const onPreviewModeChange = vi.fn()
    show()
    expect(screen.queryByTestId('preview-mode')).toBeNull()
    for (const mode of ['samples', 'presets', 'chains', 'effects'] as const) {
      cleanup()
      show({ view: { mode, tab: 'local' }, previewMode: true, onPreviewModeChange })
      const cell = screen.getByTestId('preview-mode')
      expect(volume().firstElementChild).toBe(cell)
      expect(cell.getAttribute('aria-pressed')).toBe('true')
      expect(resolveInfo(cell)!.title).toBe('Play on click')
      expect(undescribedControls(volume())).toEqual([])
    }
    fireEvent.click(screen.getByTestId('preview-mode'))
    expect(onPreviewModeChange).toHaveBeenCalledWith(false)
  })

  it('reads as a strip does at its rest, over it and at its foot', async () => {
    const { props, rerender } = show({ previewVolume: 0 })
    const reads = async (previewVolume: number) => {
      rerender(<SampleBrowser {...props} previewVolume={previewVolume} />)
      await drawn()
      return level()
    }
    expect(await reads(0)).toBe('0.0 dB')
    expect(await reads(3)).toBe('+3.0 dB')
    expect(volume().hasAttribute('data-off')).toBe(false)
    expect(await reads(-60)).toBe('−∞ dB')
    // Silent, the speaker is dimmed.
    expect(volume().hasAttribute('data-off')).toBe(true)
    // A level from outside the slider's travel is shown at its end.
    expect(await reads(40)).toBe('+6.0 dB')
  })

  it('is turned with the arrow keys, half a dB at a time, and tells the page', async () => {
    const { props } = show()
    await drawn()
    act(() => sliderPart(fader()).focus())
    fireEvent.keyDown(sliderPart(fader()), { key: 'ArrowUp' })
    await drawn()
    expect(props.onPreviewVolumeChange).toHaveBeenLastCalledWith(-11.5)
    fireEvent.keyDown(sliderPart(fader()), { key: 'ArrowDown' })
    await drawn()
    expect(props.onPreviewVolumeChange).toHaveBeenLastCalledWith(-12.5)
    // The keys are the slider's: the list does not walk on them, and nothing is picked or played.
    expect(props.onPickBrush).not.toHaveBeenCalled()
    expect(props.onPlay).not.toHaveBeenCalled()
  })

  it('takes what a hand leaves it at, and goes back to where it rests by a double-click', async () => {
    const { props } = show()
    await drawn()
    await handSets(fader(), -20)
    expect(props.onPreviewVolumeChange).toHaveBeenLastCalledWith(-20)
    await act(async () => numberHost(fader()).reset())
    expect(props.onPreviewVolumeChange).toHaveBeenLastCalledWith(0)
  })

  it('is not there where the page keeps no preview volume', () => {
    show({ onPreviewVolumeChange: undefined })
    expect(screen.queryByTestId('preview-volume')).toBeNull()
  })

  it('is held on a remote, which has no sound of its own, and says where the row is heard', async () => {
    const { props } = show({ remote: { main: 'Studio', library: true } })
    await drawn()
    expect(sliderPart(fader()).getAttribute('aria-disabled')).toBe('true')
    fireEvent.keyDown(sliderPart(fader()), { key: 'ArrowUp' })
    await drawn()
    expect(props.onPreviewVolumeChange).not.toHaveBeenCalled()
    for (const part of [volume(), fader()]) {
      expect(resolveInfo(part)!.text).toBe('Held on a remote: a row played from here is heard on Studio, at the preview volume set there.')
    }
  })

  it('says in the info view what it is, what it leaves alone and where it is kept', async () => {
    const view = show()
    await drawn()
    for (const part of [volume(), fader()]) {
      expect(resolveInfo(part)!.title).toBe('Preview volume')
      expect(resolveInfo(part)!.text).toContain('How loud a row is heard before you use it, here and in the pickers.')
      expect(resolveInfo(part)!.text).toContain('Nothing in the piece changes.')
      expect(resolveInfo(part)!.text).toContain('Kept in this browser, not with a piece.')
    }
    expect(resolveInfo(fader())!.text).toContain('0.0 is as loud as it was made, −∞ is silent. Double-click puts it back; the number can be typed.')
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('says of a play cell that it picks its row, but not on the row that is the brush already', () => {
    show()
    const play = (name: string) => within(screen.getAllByTestId('sample-row').find((item) => item.textContent!.includes(name))!).getByTestId('sample-play')
    expect(resolveInfo(play('Air.aif'))!.text).toContain('Plays this sound once and picks its row, so it is the brush and the arrow keys go on from it.')
    expect(resolveInfo(play('Rain.mp3'))!.text).toContain('Plays this sound once.')
  })
})
