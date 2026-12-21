// @vitest-environment jsdom
//
// The preview position, over the preview volume at the foot of the browser's
// pane: the waveform of the sound being heard, where the play stands in it,
// and a press or a drag that puts the play anywhere, so a long sound is heard
// part by part.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { act, cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react'
import type { ComponentProps } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { resolveInfo } from '@kieranklaassen/live-mix/react'

import { resetPickPrefs } from '@/pages/live/pick-prefs'
import { SCRUB_JUMP_EVERY_MS, positionText } from '@/pages/live/preview-scrub'
import SampleBrowser, { type BrowserView } from '@/pages/live/sample-browser'
import type { SampleItem } from '@/pages/live/sample-library'
import type { SampleInfo } from '@/pages/live/timeline'

import { undescribedControls } from './info-coverage'

vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

afterEach(() => {
  cleanup()
  vi.useRealTimers()
  localStorage.clear()
  resetPickPrefs()
})

type Props = ComponentProps<typeof SampleBrowser>

const local = (id: number, name: string): SampleItem => ({ id, name, url: `blob:${name}` })
const AIR = local(-1, 'Air.aif')
const RAIN = local(-3, 'Rain.mp3')
const SHORE: SampleItem = { id: 41, name: 'Shore', url: '/samples/41' }
const LOCAL_VIEW: BrowserView = { mode: 'samples', tab: 'local' }

/** A sound that has been read: two minutes of rain, with a waveform. */
const read = (durationSec: number): SampleInfo => ({
  durationSec,
  analysis: null,
  peaks: { min: new Float32Array(8).fill(-0.5), max: new Float32Array(8).fill(0.5) } as SampleInfo['peaks'],
})
const RAIN_SEC = 120

function show(overrides: Partial<Props> = {}) {
  const props = {
    samples: [SHORE],
    localSamples: [AIR, RAIN],
    localFolderName: 'Sounds',
    view: LOCAL_VIEW,
    enabled: true,
    playingSampleId: null,
    onPlay: vi.fn<Props['onPlay']>(),
    onStop: vi.fn<Props['onStop']>(),
    onPlayFrom: vi.fn<NonNullable<Props['onPlayFrom']>>(),
    onLocalSamplesChange: vi.fn<Props['onLocalSamplesChange']>(),
    brushSampleId: RAIN.id,
    onPickBrush: vi.fn<Props['onPickBrush']>(),
    brushColours: new Map<number, number>(),
    sampleInfo: new Map([[RAIN.id, read(RAIN_SEC)]]),
    previewVolume: 0,
    onPreviewVolumeChange: vi.fn<NonNullable<Props['onPreviewVolumeChange']>>(),
    ...overrides,
  } satisfies Props
  const view = render(<SampleBrowser {...props} />)
  return { props, ...view }
}

const scrub = () => screen.getByTestId('preview-scrub')
const track = () => screen.getByTestId('preview-scrub-track')
const head = () => screen.getByTestId('preview-scrub-head')
const at = () => screen.getByTestId('preview-scrub-at')
const playCell = () => screen.getByTestId('preview-scrub-play')

/** The waveform as it would be laid out: 200 px wide, from 100 px in. */
function laidOut() {
  const element = track()
  element.getBoundingClientRect = () => ({ left: 100, top: 0, width: 200, height: 20, right: 300, bottom: 20, x: 100, y: 0, toJSON: () => ({}) })
  return element
}

describe('the preview position at the foot of the browser', () => {
  it('stands over the preview volume, as one group of the sound being heard: the brush while nothing sounds', () => {
    show()
    expect(scrub().getAttribute('role')).toBe('group')
    expect(scrub().getAttribute('aria-label')).toBe('Preview position')
    expect(scrub().dataset.state).toBe('idle')
    // After the list and before the volume: the two rows of the pane's foot.
    expect(screen.getByTestId('sample-keys').compareDocumentPosition(scrub()) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(scrub().compareDocumentPosition(screen.getByTestId('preview-volume')) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
    expect(track().getAttribute('role')).toBe('slider')
    expect(track().getAttribute('aria-valuemax')).toBe('120')
    expect(track().getAttribute('aria-valuenow')).toBe('0')
    expect(track().getAttribute('aria-valuetext')).toBe('0:00 of 2:00')
    expect(within(track()).getByTestId('preview-scrub-wave')).toBeTruthy()
    // Silent, it says how long the sound is.
    expect(at().textContent).toBe('2:00')
    expect(playCell().getAttribute('aria-label')).toBe('Play Rain.mp3')
  })

  it('says when it has no sound to show, which its row is left out for', () => {
    show()
    expect(scrub().hasAttribute('data-empty')).toBe(false)
    cleanup()
    show({ brushSampleId: null })
    expect(scrub().hasAttribute('data-empty')).toBe(true)
  })

  it('is not there where the page gives no way to play from a place, nor under the other lists', () => {
    const { props, rerender } = show({ onPlayFrom: undefined })
    expect(screen.queryByTestId('preview-scrub')).toBeNull()
    rerender(<SampleBrowser {...props} onPlayFrom={vi.fn()} presets={<p>presets</p>} view={{ mode: 'presets', tab: 'local' }} />)
    expect(screen.queryByTestId('preview-scrub')).toBeNull()
    // The volume is there for every list.
    expect(screen.getByTestId('preview-volume')).toBeTruthy()
  })

  it('plays the sound from where the waveform is pressed, silent or sounding', () => {
    const { props } = show()
    const bar = laidOut()
    fireEvent.pointerDown(bar, { pointerId: 1, button: 0, clientX: 150 })
    expect(props.onPlayFrom).toHaveBeenCalledTimes(1)
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 30)
    // The play is drawn under the pointer at once, ahead of the sound.
    expect(head().style.transform).toBe('translateX(25%)')
    expect(at().textContent).toBe('0:30')
    fireEvent.pointerUp(bar, { pointerId: 1, button: 0, clientX: 150 })
    // Letting go where it was pressed asks nothing more.
    expect(props.onPlayFrom).toHaveBeenCalledTimes(1)
    // Past either end is that end.
    fireEvent.pointerDown(bar, { pointerId: 2, button: 0, clientX: 20 })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 0)
    fireEvent.pointerUp(bar, { pointerId: 2, button: 0, clientX: 20 })
    fireEvent.pointerDown(bar, { pointerId: 3, button: 0, clientX: 900 })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, RAIN_SEC)
    // The other button is not a press on it.
    fireEvent.pointerUp(bar, { pointerId: 3, button: 0, clientX: 900 })
    fireEvent.pointerDown(bar, { pointerId: 4, button: 2, clientX: 200 })
    expect(props.onPlayFrom).toHaveBeenCalledTimes(3)
    // Nothing is picked and no row's own play is pressed: the bar only moves the play.
    expect(props.onPickBrush).not.toHaveBeenCalled()
    expect(props.onPlay).not.toHaveBeenCalled()
  })

  it('carries the play along a drag, the sound following a few times a second, and goes on from where the hand lets go', () => {
    vi.useFakeTimers({ toFake: ['setTimeout', 'clearTimeout', 'performance'] })
    const { props } = show()
    const bar = laidOut()
    fireEvent.pointerDown(bar, { pointerId: 1, button: 0, clientX: 100 })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 0)
    // Moves that come faster than the sound can be heard draw the play and do not each start it again.
    fireEvent.pointerMove(bar, { pointerId: 1, clientX: 120 })
    fireEvent.pointerMove(bar, { pointerId: 1, clientX: 140 })
    fireEvent.pointerMove(bar, { pointerId: 1, clientX: 160 })
    expect(props.onPlayFrom).toHaveBeenCalledTimes(1)
    expect(head().style.transform).toBe('translateX(30%)')
    expect(at().textContent).toBe('0:36')
    // Then the sound catches up with where the pointer is by then.
    act(() => void vi.advanceTimersByTime(SCRUB_JUMP_EVERY_MS))
    expect(props.onPlayFrom).toHaveBeenCalledTimes(2)
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 36)
    // A move long after the last start is heard at once.
    act(() => void vi.advanceTimersByTime(SCRUB_JUMP_EVERY_MS * 2))
    fireEvent.pointerMove(bar, { pointerId: 1, clientX: 200 })
    expect(props.onPlayFrom).toHaveBeenCalledTimes(3)
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 60)
    // Another pointer on it is not the one that carries the play.
    fireEvent.pointerMove(bar, { pointerId: 9, clientX: 290 })
    expect(props.onPlayFrom).toHaveBeenCalledTimes(3)
    // Let go before the sound caught up: it goes on from where the hand was, once.
    fireEvent.pointerMove(bar, { pointerId: 1, clientX: 250 })
    expect(props.onPlayFrom).toHaveBeenCalledTimes(3)
    fireEvent.pointerUp(bar, { pointerId: 1, clientX: 250 })
    expect(props.onPlayFrom).toHaveBeenCalledTimes(4)
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 90)
    act(() => void vi.advanceTimersByTime(SCRUB_JUMP_EVERY_MS * 3))
    expect(props.onPlayFrom).toHaveBeenCalledTimes(4)
    // After the hand let go a move is no drag.
    fireEvent.pointerMove(bar, { pointerId: 1, clientX: 120 })
    expect(props.onPlayFrom).toHaveBeenCalledTimes(4)
  })

  it('follows the play while the sound is heard, and is back at the start when it falls silent', async () => {
    let sec: number | null = 30
    const { props, rerender } = show({ playingSampleId: RAIN.id, previewPosition: () => sec })
    expect(scrub().dataset.state).toBe('playing')
    await waitFor(() => expect(head().style.transform).toBe('translateX(25%)'))
    expect(at().textContent).toBe('0:30')
    expect(track().getAttribute('aria-valuenow')).toBe('30')
    expect(track().getAttribute('aria-valuetext')).toBe('0:30 of 2:00')
    sec = 61.9
    await waitFor(() => expect(at().textContent).toBe('1:01'))
    // A play that is not known (the brush heard while a stroke is painted) is drawn at the start.
    sec = null
    await waitFor(() => expect(at().textContent).toBe('0:00'))
    sec = 90
    await waitFor(() => expect(at().textContent).toBe('1:30'))
    rerender(<SampleBrowser {...props} playingSampleId={null} />)
    expect(scrub().dataset.state).toBe('idle')
    expect(head().style.transform).toBe('translateX(0%)')
    expect(at().textContent).toBe('2:00')
  })

  it('is of the sound that sounds, whichever source lists it, and of the brush again after', () => {
    const { props, rerender } = show({ playingSampleId: SHORE.id, sampleInfo: new Map([[RAIN.id, read(RAIN_SEC)], [SHORE.id, read(600)]]) })
    // Shore is in the library, and the pane shows Local: the bar is of what is heard all the same.
    expect(playCell().getAttribute('aria-label')).toBe('Stop Shore')
    expect(track().getAttribute('aria-valuemax')).toBe('600')
    fireEvent.pointerDown(laidOut(), { pointerId: 1, button: 0, clientX: 200 })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(SHORE, 300)
    fireEvent.pointerUp(track(), { pointerId: 1, clientX: 200 })
    rerender(<SampleBrowser {...props} playingSampleId={null} />)
    expect(playCell().getAttribute('aria-label')).toBe('Play Rain.mp3')
    // One being read is the bar's as soon as it is asked for.
    rerender(<SampleBrowser {...props} playingSampleId={null} readingSampleId={AIR.id} />)
    expect(scrub().dataset.state).toBe('reading')
    expect(playCell().getAttribute('aria-label')).toBe('Stop Air.aif')
  })

  it('moves the play with the arrow keys and Home, from where it stands', () => {
    const { props } = show({ playingSampleId: RAIN.id, previewPosition: () => 40 })
    track().focus()
    fireEvent.keyDown(track(), { key: 'ArrowRight' })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 45)
    fireEvent.keyDown(track(), { key: 'ArrowLeft' })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 35)
    fireEvent.keyDown(track(), { key: 'ArrowRight', shiftKey: true })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 41)
    fireEvent.keyDown(track(), { key: 'ArrowLeft', shiftKey: true })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 39)
    fireEvent.keyDown(track(), { key: 'Home' })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 0)
    // Any other key is not the bar's, and a key with a modifier is a shortcut's.
    fireEvent.keyDown(track(), { key: 'a' })
    fireEvent.keyDown(track(), { key: 'ArrowRight', metaKey: true })
    expect(props.onPlayFrom).toHaveBeenCalledTimes(5)
    // The keys are the bar's: the list does not walk on them.
    expect(props.onPickBrush).not.toHaveBeenCalled()
  })

  it('keeps to the sound with the keys: no further than its end, no earlier than its start, and from the start while it is silent', () => {
    const { props, rerender } = show({ playingSampleId: RAIN.id, previewPosition: () => 118 })
    fireEvent.keyDown(track(), { key: 'ArrowRight' })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, RAIN_SEC)
    rerender(<SampleBrowser {...props} playingSampleId={RAIN.id} previewPosition={() => 2} />)
    fireEvent.keyDown(track(), { key: 'ArrowLeft' })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 0)
    rerender(<SampleBrowser {...props} playingSampleId={null} previewPosition={() => 77} />)
    fireEvent.keyDown(track(), { key: 'ArrowRight' })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 5)
  })

  it('has a play cell of its own: from the start while it is silent, stop while it sounds or is being read', () => {
    const { props, rerender } = show()
    fireEvent.click(playCell())
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 0)
    expect(props.onStop).not.toHaveBeenCalled()
    rerender(<SampleBrowser {...props} playingSampleId={RAIN.id} />)
    expect(playCell().getAttribute('aria-pressed')).toBe('true')
    fireEvent.click(playCell())
    expect(props.onStop).toHaveBeenCalledTimes(1)
    rerender(<SampleBrowser {...props} readingSampleId={RAIN.id} />)
    expect(playCell().dataset.state).toBe('rendering')
    fireEvent.click(playCell())
    expect(props.onStop).toHaveBeenCalledTimes(2)
    expect(props.onPlayFrom).toHaveBeenCalledTimes(1)
  })

  it('waits for a sound to be picked, for sound to be on and for the sound to have been read, and says which', () => {
    const { props, rerender } = show({ brushSampleId: null })
    expect(track().hasAttribute('disabled')).toBe(true)
    expect(playCell().hasAttribute('disabled')).toBe(true)
    expect(resolveInfo(track())!.text).toContain('No sound is picked.')
    expect(within(track()).queryByTestId('preview-scrub-wave')).toBeNull()

    // Picked, and not read yet: how long it is is not known, so there is nowhere to press. Its play cell reads it.
    rerender(<SampleBrowser {...props} brushSampleId={AIR.id} />)
    expect(track().hasAttribute('disabled')).toBe(true)
    expect(resolveInfo(track())!.text).toContain('has not been read yet')
    expect(playCell().hasAttribute('disabled')).toBe(false)
    fireEvent.pointerDown(laidOut(), { pointerId: 1, button: 0, clientX: 150 })
    fireEvent.keyDown(track(), { key: 'ArrowRight' })
    expect(props.onPlayFrom).not.toHaveBeenCalled()
    fireEvent.click(playCell())
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(AIR, 0)

    rerender(<SampleBrowser {...props} brushSampleId={RAIN.id} enabled={false} />)
    expect(track().hasAttribute('disabled')).toBe(true)
    expect(playCell().hasAttribute('disabled')).toBe(true)
    expect(resolveInfo(track())!.text).toContain('Waits for sound')
  })

  it('is held on a remote, where a row is heard on the main station from its start', () => {
    const { props } = show({ remote: { main: 'Studio', library: true } })
    expect(track().getAttribute('aria-disabled')).toBe('true')
    expect(playCell().hasAttribute('disabled')).toBe(true)
    fireEvent.pointerDown(laidOut(), { pointerId: 1, button: 0, clientX: 150 })
    expect(props.onPlayFrom).not.toHaveBeenCalled()
    for (const part of [scrub(), track(), playCell()]) {
      expect(resolveInfo(part)!.text).toContain('Held on a remote: a row played from here is heard on Studio, from its start.')
    }
  })

  it('stays at rest for a sound this station does not say the play of: the main station of a remote, the brush heard while painting', () => {
    // Heard on the main station: the row is marked, and where its play stands is not known here.
    const { props, rerender } = show({ remote: { main: 'Studio', library: true }, playingSampleId: RAIN.id, playingFrom: { sec: 0, turn: 1, here: false } })
    expect(scrub().dataset.state).toBe('idle')
    expect(at().textContent).toBe('2:00')
    expect(screen.getAllByTestId('sample-play').some((cell) => cell.dataset.state === 'playing')).toBe(true)

    // The brush heard while a stroke is painted is the audition voice's: the bar can be pressed, and plays the row from there.
    rerender(<SampleBrowser {...props} remote={null} />)
    expect(scrub().dataset.state).toBe('idle')
    expect(playCell().getAttribute('aria-label')).toBe('Play Rain.mp3')
    fireEvent.pointerDown(laidOut(), { pointerId: 1, button: 0, clientX: 200 })
    expect(props.onPlayFrom).toHaveBeenLastCalledWith(RAIN, 60)
  })

  it('says in the info view what it is, how it is worked and how long the sound is', () => {
    const view = show()
    for (const part of [scrub(), track(), at()]) expect(resolveInfo(part)!.title).toBe('Preview position')
    const text = resolveInfo(track())!.text
    expect(text).toContain('Where the play stands in the sound being heard, over its waveform.')
    expect(text).toContain('Click or drag to put it anywhere: the sound goes on from there, and starts if it was silent.')
    expect(text).toContain('Left and Right move it 5 seconds, with Shift 1, and Home is its start.')
    expect(text).toContain('Rain.mp3 is 2:00 long.')
    expect(resolveInfo(at())!.text).toContain('How long the sound is, in minutes and seconds; while it plays, how far into it the play is.')
    expect(resolveInfo(playCell())!.title).toBe('Play')
    expect(resolveInfo(playCell())!.text).toContain('Plays Rain.mp3 from its start')
    expect(undescribedControls(view.container)).toEqual([])
  })

  it('has every control described while it sounds, while it is held and with nothing picked', () => {
    const sounding = show({ playingSampleId: RAIN.id })
    expect(resolveInfo(playCell())!.title).toBe('Stop')
    expect(undescribedControls(sounding.container)).toEqual([])
    cleanup()
    expect(undescribedControls(show({ remote: { main: null, library: false } }).container)).toEqual([])
    cleanup()
    expect(undescribedControls(show({ brushSampleId: null }).container)).toEqual([])
  })
})

describe('the line along a row that sounds', () => {
  const line = () => within(screen.getAllByTestId('sample-row').find((item) => item.textContent!.includes('Rain.mp3'))!).getByTestId('row-progress')

  it('runs from the start of a sound played from its start', () => {
    show({ playingSampleId: RAIN.id })
    expect(line().style.animationDuration).toBe('120s')
    expect(line().style.animationDelay).toBe('')
  })

  it('begins where the play was put, and is drawn afresh each time the play is put somewhere', () => {
    const { props, rerender } = show({ playingSampleId: RAIN.id, playingFrom: { sec: 30, turn: 1, here: true } })
    const first = line()
    expect(first.style.animationDelay).toBe('-30s')
    // The same place again is another start: the line is a new one, so it runs again from there.
    rerender(<SampleBrowser {...props} playingFrom={{ sec: 30, turn: 2, here: true }} />)
    expect(line()).not.toBe(first)
    rerender(<SampleBrowser {...props} playingFrom={{ sec: 500, turn: 3, here: true }} />)
    // Past the end is the end: the line is whole.
    expect(line().style.animationDelay).toBe('-120s')
  })
})

describe('positionText', () => {
  it('reads as minutes and seconds, the second the play is in', () => {
    expect(positionText(0)).toBe('0:00')
    expect(positionText(59.99)).toBe('0:59')
    expect(positionText(60)).toBe('1:00')
    expect(positionText(754.2)).toBe('12:34')
    expect(positionText(-3)).toBe('0:00')
  })
})
