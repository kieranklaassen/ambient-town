// @vitest-environment jsdom
//
// The top bar's note that says a newer build of the desktop app once: when
// the update first stands where there is something to get or to restart for,
// and not again at every start. With it, the hook that decides when.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, renderHook, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { APP_UPDATE_SAID_KEY, appUpdateNews, type AppUpdateStatus } from '@/pages/live/app-update'
import { AppUpdateNote, useAppUpdateNote } from '@/pages/live/app-update-note'

import { undescribedControls } from './info-coverage'

afterEach(() => {
  cleanup()
  window.localStorage.clear()
})

const NEWEST: AppUpdateStatus = {
  current: { version: '0.1.0', commit: '975fef5', builtAt: '2026-10-12T12:00:00.000Z' },
  canInstall: true,
  automatic: true,
  state: 'current',
  update: null,
  error: null,
  checkedAt: '2026-10-14T12:30:00.000Z',
}
const NEWER = { version: '0.1.0', commit: 'a1b2c3d', publishedAt: '2026-10-14T12:00:00.000Z', page: 'https://ambient.town/download', needed: false }
const NEWER_STILL = { ...NEWER, commit: 'e4f5a6b', publishedAt: '2026-10-16T12:00:00.000Z' }
const LOOKING: AppUpdateStatus = { ...NEWEST, state: 'checking' }
const TO_GET: AppUpdateStatus = { ...NEWEST, canInstall: false, state: 'available', update: NEWER }
const ON_ITS_WAY: AppUpdateStatus = { ...NEWEST, state: 'downloading', update: NEWER }
const READY: AppUpdateStatus = { ...NEWEST, state: 'ready', update: NEWER }

/** The hook over a status the test changes, as one start of the app. */
function start(first: AppUpdateStatus | null = null, waits = false) {
  return renderHook(({ status, waits }) => useAppUpdateNote(status, window.localStorage, waits), {
    initialProps: { status: first, waits },
  })
}

describe('useAppUpdateNote', () => {
  it('says nothing while there is nothing newer, the site is asked, or a newer build is on its way', () => {
    const { result, rerender } = start()
    for (const status of [null, NEWEST, LOOKING, ON_ITS_WAY]) {
      rerender({ status, waits: false })
      expect(result.current.showing, status?.state).toBeNull()
    }
    expect(window.localStorage.getItem(APP_UPDATE_SAID_KEY)).toBeNull()
  })

  it('says a newer build when the update comes to stand at one to get, and remembers that it did', () => {
    const { result, rerender } = start(NEWEST)
    rerender({ status: TO_GET, waits: false })
    expect(result.current.showing).toBe(TO_GET)
    expect(window.localStorage.getItem(APP_UPDATE_SAID_KEY)).toBe(appUpdateNews(TO_GET))
  })

  it('says one that is ready the same way', () => {
    const { result, rerender } = start(NEWEST)
    rerender({ status: ON_ITS_WAY, waits: false })
    expect(result.current.showing).toBeNull()
    rerender({ status: READY, waits: false })
    expect(result.current.showing).toBe(READY)
  })

  it('does not say the same build again at the next start', () => {
    const first = start(NEWEST)
    first.rerender({ status: READY, waits: false })
    expect(first.result.current.showing).toBe(READY)
    first.unmount()

    // The app was quit without the newer build going in, and starts again: it finds the same one.
    const second = start()
    for (const status of [NEWEST, LOOKING, READY, TO_GET]) {
      second.rerender({ status, waits: false })
      expect(second.result.current.showing, status.state).toBeNull()
    }
  })

  it('says a build newer still by itself', () => {
    const first = start(TO_GET)
    expect(first.result.current.showing).toBe(TO_GET)
    first.unmount()

    const second = start()
    const newerStill: AppUpdateStatus = { ...TO_GET, update: NEWER_STILL }
    second.rerender({ status: newerStill, waits: false })
    expect(second.result.current.showing).toBe(newerStill)
    expect(window.localStorage.getItem(APP_UPDATE_SAID_KEY)).toBe(appUpdateNews(newerStill))
  })

  it('stays put away once it is put away, however often the app looks again', () => {
    const { result, rerender } = start(TO_GET)
    act(() => result.current.dismiss())
    expect(result.current.showing).toBeNull()
    for (const status of [LOOKING, TO_GET, LOOKING, ON_ITS_WAY, READY]) {
      rerender({ status, waits: false })
      expect(result.current.showing, status.state).toBeNull()
    }
  })

  it('is back with the same build after the app has looked again, while it was not put away', () => {
    const { result, rerender } = start(TO_GET)
    rerender({ status: LOOKING, waits: false })
    expect(result.current.showing).toBeNull()
    rerender({ status: TO_GET, waits: false })
    expect(result.current.showing).toBe(TO_GET)
    // The same build downloaded after all: the note says so, and it is still the one said.
    rerender({ status: READY, waits: false })
    expect(result.current.showing).toBe(READY)
  })

  it('waits for a note that asks something, and is said, and remembered as said, once that has gone', () => {
    const { result, rerender } = start(NEWEST, true)
    rerender({ status: TO_GET, waits: true })
    expect(result.current.showing).toBeNull()
    expect(window.localStorage.getItem(APP_UPDATE_SAID_KEY)).toBeNull()
    rerender({ status: TO_GET, waits: false })
    expect(result.current.showing).toBe(TO_GET)
    expect(window.localStorage.getItem(APP_UPDATE_SAID_KEY)).toBe(appUpdateNews(TO_GET))
    // Another note comes up beside it: it gives way, and is back after.
    rerender({ status: TO_GET, waits: true })
    expect(result.current.showing).toBeNull()
    rerender({ status: TO_GET, waits: false })
    expect(result.current.showing).toBe(TO_GET)
  })

  it('says a build once a start where the browser keeps nothing', () => {
    const { result, rerender } = renderHook(({ status }) => useAppUpdateNote(status, null), {
      initialProps: { status: TO_GET as AppUpdateStatus | null },
    })
    expect(result.current.showing).toBe(TO_GET)
    act(() => result.current.dismiss())
    for (const status of [LOOKING, TO_GET]) rerender({ status })
    expect(result.current.showing).toBeNull()
  })
})

describe('AppUpdateNote', () => {
  function setup(showing: AppUpdateStatus | null) {
    const onShow = vi.fn()
    const onDismiss = vi.fn()
    const { container } = render(<AppUpdateNote showing={showing} onShow={onShow} onDismiss={onDismiss} />)
    return { container, onShow, onDismiss }
  }

  it('is not there while there is nothing to say', () => {
    const { container } = setup(null)
    expect(container.firstChild).toBeNull()
    cleanup()
    // Handed a status that says nothing of a newer build, it draws nothing either.
    expect(setup({ ...NEWEST, state: 'idle' }).container.firstChild).toBeNull()
  })

  it('says where the newer version is, in the settings’ own sentence', () => {
    const { container } = setup(TO_GET)
    const note = screen.getByTestId('app-update-note')
    expect(note.getAttribute('role')).toBe('status')
    expect(note.dataset.state).toBe('available')
    // The bar has room for a word: the settings' own sentence is the press's title.
    expect(screen.getByTestId('app-update-note-show').textContent).toBe('Update')
    expect(screen.getByTestId('app-update-note-show').getAttribute('title')).toBe('A newer version is on ambient.town.')
    expect(note.getAttribute('data-lm-info')).toContain('Get it opens the page it is downloaded from')
    expect(undescribedControls(container)).toEqual([])
  })

  it('says a newer version is ready, and when it goes in', () => {
    const { container } = setup(READY)
    const note = screen.getByTestId('app-update-note')
    expect(screen.getByTestId('app-update-note-show').textContent).toBe('Update ready')
    expect(screen.getByTestId('app-update-note-show').getAttribute('title')).toBe('A newer version is ready. It goes in when you quit.')
    expect(note.getAttribute('data-lm-info')).toContain('Restart now does that at once')
    // It restarts nothing itself: the press that does is in the settings, under its own text.
    expect(note.querySelectorAll('button')).toHaveLength(2)
    expect(note.textContent).not.toContain('Restart')
    expect(undescribedControls(container)).toEqual([])
  })

  it('is a note among the top bar’s others: a press that shows, and one that puts it away', () => {
    setup(TO_GET)
    const note = screen.getByTestId('app-update-note')
    expect(note.className).toContain('al-note-cells')
    expect(note.querySelectorAll('button')).toHaveLength(2)
    expect(screen.getByTestId('app-update-note-dismiss').getAttribute('aria-label')).toBe('Not now')
    // It takes no focus when it comes up.
    expect(note.contains(document.activeElement)).toBe(false)
  })

  it('a press opens the settings and puts the note away; Not now only puts it away', () => {
    const { onShow, onDismiss } = setup(TO_GET)
    fireEvent.click(screen.getByTestId('app-update-note-dismiss'))
    expect(onDismiss).toHaveBeenCalledTimes(1)
    expect(onShow).not.toHaveBeenCalled()
    fireEvent.click(screen.getByTestId('app-update-note-show'))
    expect(onDismiss).toHaveBeenCalledTimes(2)
    expect(onShow).toHaveBeenCalledTimes(1)
  })
})
