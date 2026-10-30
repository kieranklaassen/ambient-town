// @vitest-environment jsdom
//
// The desktop app's update on the whole page, against a stand-in for the
// shell's `ambientLiveDesktop.update`: Check for Updates… in the app's menu
// opens the settings on General and has the site asked; a newer build is said
// once among the top bar's notes, and not again at the next start; the rows
// press the shell; and an agent reads how the update stands, has the site
// asked, and is handed nothing that restarts the app.
//
// The rows themselves are in settings-menu.test.tsx, the note and when it is
// said in app-update-note.test.tsx, the words in app-update.test.ts.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { APP_UPDATE_SAID_KEY, appUpdateNews, type AppUpdateStatus, type DesktopUpdate } from '@/pages/live/app-update'
import Live from '@/pages/live/index'
import type { DesktopFileRequest } from '@/pages/live/session-files'
import { FOCUS_STORAGE_KEY, storeSwitch } from '@/pages/live/workstation-layout'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

/** What the page reads of its surroundings that jsdom does not have. */
class NothingToObserve {
  observe() {}
  unobserve() {}
  disconnect() {}
}

const until = (holds: () => void, timeout = 8000) => waitFor(holds, { timeout, interval: 20 })

const NOT_LOOKED: AppUpdateStatus = {
  current: { version: '0.1.0', commit: '975fef5', builtAt: '2026-10-12T12:00:00.000Z' },
  canInstall: true,
  automatic: true,
  state: 'idle',
  update: null,
  error: null,
  checkedAt: null,
}
const NEWER = { version: '0.1.0', commit: 'a1b2c3d', publishedAt: '2026-10-14T12:00:00.000Z', page: 'https://ambient.town/download', needed: false }
const NEWEST: AppUpdateStatus = { ...NOT_LOOKED, state: 'current', checkedAt: '2026-10-14T12:30:00.000Z' }
const TO_GET: AppUpdateStatus = { ...NEWEST, canInstall: false, state: 'available', update: NEWER }
const READY: AppUpdateStatus = { ...NEWEST, state: 'ready', update: NEWER }

/**
 * The shell as the page finds it: its updater, which answers as the test has
 * set it and tells of a change when the test says so, and the channel the
 * app's menu asks the page on.
 */
function shell(first: AppUpdateStatus = NOT_LOOKED) {
  let now = first
  let heard: ((status: AppUpdateStatus) => void) | null = null
  let asked: ((request: DesktopFileRequest) => void) | null = null
  const update = {
    status: vi.fn<DesktopUpdate['status']>(async () => now),
    check: vi.fn<DesktopUpdate['check']>(async () => now),
    restart: vi.fn<DesktopUpdate['restart']>(async () => now),
    page: vi.fn<DesktopUpdate['page']>(async () => now),
    automatic: vi.fn<DesktopUpdate['automatic']>(async (on) => {
      now = { ...now, automatic: on }
      heard?.(now)
      return now
    }),
    onChange: (listener: (status: AppUpdateStatus) => void) => {
      heard = listener
      return () => {
        heard = null
      }
    },
  }
  return {
    update,
    desktop: {
      platform: 'darwin',
      update,
      onFileRequest: (listener: (request: DesktopFileRequest) => void) => {
        asked = listener
        return () => {
          asked = null
        }
      },
    },
    /** The shell's updater comes to stand here, and says so. */
    tell: (status: AppUpdateStatus) =>
      act(async () => {
        now = status
        heard?.(status)
      }),
    /** The app's menu asks the page for something. */
    menu: (request: DesktopFileRequest) => act(async () => asked?.(request)),
  }
}

describe('the desktop app’s update on the page', () => {
  const scope = globalThis as { ambientLiveDesktop?: unknown }

  beforeEach(() => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
    Object.assign(HTMLElement.prototype, {
      setPointerCapture: () => {},
      releasePointerCapture: () => {},
      hasPointerCapture: () => false,
    })
  })

  afterEach(() => {
    cleanup()
    delete scope.ambientLiveDesktop
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    vi.restoreAllMocks()
  })

  const one = <T extends HTMLElement = HTMLElement>(testId: string) => document.querySelector<T>(`[data-testid="${testId}"]`)

  /** The page in the app's window, over an empty piece, once it has asked the shell how the update stands. */
  async function open(desktop: ReturnType<typeof shell>['desktop'] | { onFileRequest: unknown }) {
    scope.ambientLiveDesktop = desktop
    // Said either way: where nothing is kept, a screen that is touched starts in focus mode.
    storeSwitch(window.localStorage, FOCUS_STORAGE_KEY, false)
    // jsdom lays nothing out: every element says the screen's size, and the shell counts its cells from it.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(1440)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(900)
    render(<Live samples={[]} />)
    await until(() => expect(one('settings-toggle')).not.toBeNull())
    await until(() => expect(window.ambientLive).toBeDefined())
  }

  /** What a tool answers, called as a script-driving agent calls it. */
  async function call(name: string, args: unknown = {}) {
    let outcome!: Awaited<ReturnType<NonNullable<typeof window.ambientLive>['call']>>
    await act(async () => {
      outcome = await window.ambientLive!.call(name, args)
    })
    if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
    return outcome.result as Record<string, any>
  }

  it('opens the settings on General and has the site asked, on Check for Updates… in the app’s menu', async () => {
    const app = shell()
    await open(app.desktop)
    expect(one('settings-panel')).toBeNull()
    expect(app.update.check).not.toHaveBeenCalled()

    await app.menu({ action: 'updates' })
    await until(() => expect(one('settings-panel')).not.toBeNull())
    expect(one('settings-section-general')!.getAttribute('aria-selected')).toBe('true')
    expect(one('settings-pane-general')!.hidden).toBe(false)
    expect(one('app-update-copy')!.textContent).toBe('Ambient Town 0.1.0 (975fef5)')
    expect(app.update.check).toHaveBeenCalledTimes(1)

    // Asked again with the settings left on another section: General shows again, and the site is asked again.
    await act(async () => void fireEvent.click(one('settings-section-look')!))
    await app.menu({ action: 'updates' })
    await until(() => expect(one('settings-section-general')!.getAttribute('aria-selected')).toBe('true'))
    expect(app.update.check).toHaveBeenCalledTimes(2)
    // Nothing of the session was asked for with it.
    expect(one('session-panel')).toBeNull()
  }, 60_000)

  it('asks the site nothing more from the menu while it is being asked already', async () => {
    const app = shell({ ...NOT_LOOKED, state: 'checking' })
    await open(app.desktop)
    await until(() => expect(app.update.status).toHaveBeenCalled())
    await app.tell({ ...NOT_LOOKED, state: 'checking' })
    await app.menu({ action: 'updates' })
    await until(() => expect(one('app-update-status')?.textContent).toBe('Looking for a newer version.'))
    expect(app.update.check).not.toHaveBeenCalled()
  }, 60_000)

  it('has no rows and does nothing on the menu’s asking in an app with no updater', async () => {
    const app = shell()
    await open({ onFileRequest: app.desktop.onFileRequest })
    await app.menu({ action: 'updates' })
    expect(one('settings-panel')).toBeNull()
    await act(async () => void fireEvent.click(one('settings-toggle')!))
    await act(async () => void fireEvent.click(one('settings-section-general')!))
    expect(one('settings-pane-general')!.hidden).toBe(false)
    expect(one('app-update-deed')).toBeNull()
    expect(one('app-update-note')).toBeNull()
    expect(await call('get_state')).not.toHaveProperty('appUpdate')
  }, 60_000)

  it('says a newer build once among the top bar’s notes, and a press opens the settings where it is got', async () => {
    const app = shell()
    await open(app.desktop)
    expect(one('app-update-note')).toBeNull()
    const focused = document.activeElement

    // The app looked by itself and found one.
    await app.tell(TO_GET)
    await until(() => expect(one('app-update-note')).not.toBeNull())
    const note = one('app-update-note')!
    expect(one('app-update-note-show')!.textContent).toBe('Update')
    expect(one('app-update-note-show')!.getAttribute('title')).toBe('A newer version is on ambient.town.')
    // Among the notes of the top bar, in no cell of its own, with the settings still shut and focus where it was.
    expect(one('top-bar')!.contains(note)).toBe(true)
    expect(one('settings-panel')).toBeNull()
    expect(document.activeElement).toBe(focused)
    expect(window.localStorage.getItem(APP_UPDATE_SAID_KEY)).toBe(appUpdateNews(TO_GET))

    await act(async () => void fireEvent.click(one('app-update-note-show')!))
    await until(() => expect(one('settings-panel')).not.toBeNull())
    expect(one('settings-section-general')!.getAttribute('aria-selected')).toBe('true')
    expect(one('app-update-note')).toBeNull()
    expect(one('app-update-status')!.textContent).toBe('A newer version is on ambient.town.')

    // Get it has the shell open the page; the page itself goes nowhere.
    await act(async () => void fireEvent.click(one('app-update-deed')!))
    expect(app.update.page).toHaveBeenCalledTimes(1)
    expect(app.update.restart).not.toHaveBeenCalled()

    // The app looks again and finds the same build: it is not said a second time.
    await app.tell({ ...TO_GET, state: 'checking' })
    await app.tell(TO_GET)
    expect(one('app-update-note')).toBeNull()
  }, 60_000)

  it('does not say the same build again at the next start, and says a newer one', async () => {
    const first = shell(READY)
    await open(first.desktop)
    await until(() => expect(one('app-update-note')).not.toBeNull())
    expect(one('app-update-note-show')!.textContent).toBe('Update ready')
    cleanup()

    // Quit without it going in, and started again.
    const second = shell(READY)
    await open(second.desktop)
    await until(() => expect(second.update.status).toHaveBeenCalled())
    await second.tell(READY)
    expect(one('app-update-note')).toBeNull()

    const newerStill: AppUpdateStatus = { ...READY, update: { ...NEWER, commit: 'e4f5a6b', publishedAt: '2026-10-16T12:00:00.000Z' } }
    await second.tell(newerStill)
    await until(() => expect(one('app-update-note')).not.toBeNull())
    await act(async () => void fireEvent.click(one('app-update-note-dismiss')!))
    expect(one('app-update-note')).toBeNull()
    expect(one('settings-panel')).toBeNull()
  }, 60_000)

  it('restarts only on the person’s own press of Restart now, and switches looking by itself through the shell', async () => {
    const app = shell(READY)
    await open(app.desktop)
    await app.menu({ action: 'updates' })
    await until(() => expect(one('app-update-deed')?.textContent).toBe('Restart now'))
    // The menu's look, and nothing else: opening the settings on a build that is ready restarts nothing.
    expect(app.update.restart).not.toHaveBeenCalled()

    await act(async () => void fireEvent.click(one('app-update-automatic')!))
    expect(app.update.automatic).toHaveBeenLastCalledWith(false)
    await until(() => expect(one('app-update-automatic')!.getAttribute('aria-pressed')).toBe('false'))

    await act(async () => void fireEvent.click(one('app-update-deed')!))
    expect(app.update.restart).toHaveBeenCalledTimes(1)
  }, 60_000)

  it('lets an agent read how the update stands, look now and switch looking by itself, and nothing that restarts', async () => {
    const app = shell(READY)
    await open(app.desktop)
    await until(() => expect(app.update.status).toHaveBeenCalled())
    await app.tell(READY)

    const state = await call('get_state')
    expect(state.appUpdate).toMatchObject({
      updater: true,
      state: 'ready',
      thisCopy: { name: 'Ambient Town 0.1.0 (975fef5)' },
      newer: { name: 'Ambient Town 0.1.0 (a1b2c3d)', page: 'https://ambient.town/download' },
      canInstall: true,
      automatic: true,
    })

    const looked = await call('set_app_update', { check: true })
    expect(app.update.check).toHaveBeenCalledTimes(1)
    expect(looked.state).toBe('ready')
    expect(looked.note).toContain('Restarting is the person\'s alone')

    await call('set_app_update', { automatic: false })
    expect(app.update.automatic).toHaveBeenLastCalledWith(false)
    // Under the tests' `act` the page draws again only once a call is over, so what one changed is read by the next.
    expect((await call('set_app_update')).automatic).toBe(false)
    expect((await call('get_state')).appUpdate.automatic).toBe(false)
    // Whatever was asked of it, the app was not quit.
    expect(app.update.restart).not.toHaveBeenCalled()
  }, 60_000)
})
