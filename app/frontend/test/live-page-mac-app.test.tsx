// @vitest-environment jsdom
//
// The way to the Mac app in plain sight, on the whole page: a cell of the
// status bar beside Settings, in a browser tab where the site has the app to
// download; in the top bar's menu on a small screen, which has no status bar;
// and nowhere in the Mac app itself, where the site has none, or in the
// static build, which has no site behind it.
//
// The row of the settings is in settings-menu.test.tsx, with what decides
// whether the page offers the app at all (`macAppDownload`).
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import Live from '@/pages/live/index'
import { MAC_APP_INFO, MAC_APP_LABEL, type DesktopApp } from '@/pages/live/mac-app-link'
import type { ServedAgent } from '@/pages/live/use-account-key'
import { FOCUS_STORAGE_KEY, storeSwitch } from '@/pages/live/workstation-layout'
import { undescribedControls } from '@/test/info-coverage'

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

const DOWNLOAD: DesktopApp = { url: '/download' }

describe('the way to the Mac app on the page', () => {
  const scope = globalThis as { ambientLiveBridge?: unknown }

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
    delete scope.ambientLiveBridge
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    vi.restoreAllMocks()
  })

  const one = <T extends HTMLElement = HTMLElement>(testId: string) => document.querySelector<T>(`[data-testid="${testId}"]`)
  const cell = () => one<HTMLAnchorElement>('mac-app-cell')

  /** The page over an empty piece, on a screen of this size, handed what the site handed it. */
  async function open(desktopApp: DesktopApp | null | undefined, { width = 1440, height = 900, focus = false, agent }: { width?: number; height?: number; focus?: boolean; agent?: ServedAgent } = {}) {
    // Said either way: where nothing is kept, a screen that is touched starts in focus mode.
    storeSwitch(window.localStorage, FOCUS_STORAGE_KEY, focus)
    // jsdom lays nothing out: every element says the screen's size, and the shell counts its cells from it.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(width)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(height)
    render(<Live samples={[]} desktopApp={desktopApp} agent={agent} account={agent && { email: 'a@example.com', name: null, id: null, invites: false }} />)
    await until(() => expect(one('settings-toggle')).not.toBeNull())
    await until(() => expect(window.ambientLive).toBeDefined())
  }

  it('stands in the status bar beside Settings, and goes to the download page in a new tab', async () => {
    await open(DOWNLOAD)
    const link = cell()!
    expect(link.tagName).toBe('A')
    expect(link.textContent).toBe(MAC_APP_LABEL)
    expect(MAC_APP_LABEL).toBe('Download the Mac app')
    expect(link.getAttribute('href')).toBe('/download')
    // A new tab, so what is playing here carries on.
    expect(link.getAttribute('target')).toBe('_blank')
    expect(link.getAttribute('rel')).toBe('noopener')
    // A cell of the status bar, right after Settings, as in the menu of a small screen: the top bar has none, and gains no row for it.
    expect(one('status-bar')!.contains(link)).toBe(true)
    expect(one('top-bar')!.contains(link)).toBe(false)
    expect(one('settings-toggle')!.nextElementSibling).toBe(link)
    expect(link.className).toContain('al-cell')
    // It gives way in a bar too narrow for all its cells, after the hint: nothing after it is pushed out of the bar.
    expect(link.className).toContain('min-w-0 shrink')
    expect(link.querySelector('.truncate')!.textContent).toBe(MAC_APP_LABEL)
    expect(link.title).toContain('new tab')
    // The info view says what the settings' row says.
    expect(link.getAttribute('data-lm-info-title')).toBe(MAC_APP_LABEL)
    expect(link.getAttribute('data-lm-info')).toBe(MAC_APP_INFO)
    expect(undescribedControls(one('status-bar')!)).toEqual([])
    // The bar's own text names it among its cells, where it has one.
    expect(one('status-bar')!.getAttribute('data-lm-info')).toContain('the load of the audio engine and the settings; the way to the Mac app; and what shows, which is focus mode')
    // The browser has the press: nothing here stops it, and the settings stay shut.
    expect(fireEvent.click(link)).toBe(true)
    expect(one('settings-panel')).toBeNull()
  }, 60_000)

  it('is the same address the settings and the agent have', async () => {
    await open(DOWNLOAD)
    await act(async () => void fireEvent.click(one('settings-toggle')!))
    await act(async () => void fireEvent.click(one('settings-section-general')!))
    expect(one<HTMLAnchorElement>('settings-mac-app')!.getAttribute('href')).toBe(cell()!.getAttribute('href'))
    let state!: Awaited<ReturnType<NonNullable<typeof window.ambientLive>['call']>>
    await act(async () => {
      state = await window.ambientLive!.call('get_state', {})
    })
    // The agent is told the whole address, as it would say it to the person.
    expect(state.ok && (state.result as { desktopApp: DesktopApp | null }).desktopApp).toEqual({ url: cell()!.href })
    expect(cell()!.href).toBe(new URL('/download', window.location.href).href)
  }, 60_000)

  // The agent's line stands where the hint does and is read and pressed: what of it has no room lies under the cell after it.
  it('leaves its room in a narrow window to the agent’s line, whose Stop and Undo give way to nothing', async () => {
    // No answer of the server comes, the agent's least of all: it is at work until it is stopped.
    const never = (_url: unknown, init?: RequestInit) =>
      new Promise<Response>((_answer, reject) => {
        init?.signal?.addEventListener('abort', () => reject(new DOMException('The request was aborted.', 'AbortError')))
      })
    vi.stubGlobal('fetch', vi.fn(never))
    for (const [width, beside] of [[1180, false], [1200, true]] as const) {
      await open(DOWNLOAD, { width, agent: { available: true, model: 'claude-test' } })
      expect(one('status-bar')!.contains(cell()), `${width}`).toBe(true)
      await act(async () => void fireEvent.click(one('find-toggle')!))
      await act(async () => void fireEvent.change(one('command-palette-input')!, { target: { value: 'zzqx, a little darker' } }))
      await act(async () => void fireEvent.keyDown(one('command-palette-input')!, { key: 'Enter' }))
      await until(() => expect(one('agent-line-stop')).not.toBeNull())
      expect(cell() !== null, `${width}`).toBe(beside)
      expect(one('status-bar')!.getAttribute('data-lm-info')!.includes('the way to the Mac app'), `${width}`).toBe(beside)
      expect(undescribedControls(one('status-bar')!)).toEqual([])
      // The line goes, and the link is back.
      await act(async () => void fireEvent.click(one('agent-line-stop')!))
      await until(() => expect(one('agent-line-dismiss')).not.toBeNull())
      await act(async () => void fireEvent.click(one('agent-line-dismiss')!))
      expect(cell(), `${width}`).not.toBeNull()
      cleanup()
    }
  }, 60_000)

  it('is in the top bar’s menu after Settings on a small screen, which has no status bar, and shuts the menu behind it', async () => {
    await open(DOWNLOAD, { width: 390, height: 844 })
    expect(one('status-bar')).toBeNull()
    const link = cell()!
    expect(one('top-bar')!.contains(link)).toBe(true)
    expect(one('settings-toggle')!.nextElementSibling).toBe(link)
    // Not one of the cells that keep the one row: it waits in the menu, and the bar says its menu holds it.
    expect(link.hasAttribute('data-lead')).toBe(false)
    expect(one('top-bar')!.getAttribute('data-lm-info')).toContain('the agent, the settings and the way to the Mac app.')
    await act(async () => void fireEvent.click(one('menu-toggle')!))
    expect(one('top-bar')!.getAttribute('data-menu')).toBe('open')
    await act(async () => void fireEvent.click(link))
    expect(one('top-bar')!.getAttribute('data-menu')).toBe('closed')
  }, 60_000)

  it('is put away with both bars in focus mode, where nothing of it can be pressed', async () => {
    await open(DOWNLOAD, { focus: true })
    expect(one('status-bar')).toBeNull()
    // The top bar keeps its cells while it is away, this one among them: it is not drawn, so Tab does not stop on it.
    expect(one('top-bar')!.classList.contains('hidden')).toBe(true)
    expect(one('top-bar')!.contains(cell())).toBe(true)
    expect(document.querySelectorAll('[data-testid="mac-app-cell"]')).toHaveLength(1)
  }, 60_000)

  it('is nowhere where the site has no app to download, and in the static build', async () => {
    for (const desktopApp of [null, undefined]) {
      await open(desktopApp)
      expect(cell(), String(desktopApp)).toBeNull()
      // Neither bar's text names a cell it does not have.
      expect(one('status-bar')!.getAttribute('data-lm-info')).toContain('the load of the audio engine and the settings; and what shows, which is focus mode')
      cleanup()
    }
  }, 60_000)

  it('is nowhere in the Mac app, which is that app already', async () => {
    // The app is known by the bridge its shell hands the page, as by its plug-in host.
    scope.ambientLiveBridge = { url: 'ws://127.0.0.1:1/' }
    await open(DOWNLOAD)
    expect(cell()).toBeNull()
    await act(async () => void fireEvent.click(one('settings-toggle')!))
    await act(async () => void fireEvent.click(one('settings-section-general')!))
    expect(one('settings-pane-general')!.hidden).toBe(false)
    expect(one('settings-mac-app')).toBeNull()
  }, 60_000)
})
