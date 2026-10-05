// @vitest-environment jsdom
//
// The header's Settings cell and the panel it opens into the themed shell:
// the colour scheme, the shortcut sheet, in a browser the way to the Mac app,
// the outside agent, in the desktop app the agent window's key, on the site
// the key the signed-in account keeps, clearing the field and, signed in,
// signing out; and in the desktop app the folder it watches.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { DISPLAY_SIZES, type DisplaySize } from '@/pages/live/display-size'
import HistoryControls from '@/pages/live/history-controls'
import { shortcutLabel } from '@/pages/live/keymap'
import { MAC_APP_INFO, macAppDownload, type DesktopApp } from '@/pages/live/mac-app-link'
import { SCHEMES, type Scheme } from '@/pages/live/scheme-switch'
import type { AgentKeyStatus } from '@/agent/desktop'
import { accountKeyLine } from '@/pages/live/account-key-field'
import SettingsMenu, { accountKeptLine, agentKeyLine, outsideAgentStatus } from '@/pages/live/settings-menu'
import type { AccountKey, AccountKeyStatus } from '@/pages/live/use-account-key'
import type { AgentKey } from '@/pages/live/use-agent-key'
import type { OutsideAgent } from '@/pages/live/use-outside-agent'
import type { WatchedFolder } from '@/pages/live/use-watched-folder'
import type { WatchedFolderStatus } from '@/pages/live/watched-folder'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

/** A browser tab on its first visit: the bridge is not looked for. */
const NO_BRIDGE: Omit<OutsideAgent, 'setOn'> = {
  on: false,
  status: 'off',
  agents: [],
  commands: null,
  desktop: false,
  note: null,
}

/** The desktop app on a machine with no key anywhere it looks. The keys below are made up. */
const NO_KEY: AgentKeyStatus = {
  available: false,
  source: null,
  hint: null,
  automatic: true,
  passed: [],
  model: 'claude-test',
  modelFrom: 'default',
  models: [
    { id: 'claude-test', name: 'Test', note: 'the one the tests ask' },
    { id: 'claude-other', name: 'Other', note: 'another, slower' },
  ],
}
const SHELL_KEY: AgentKeyStatus = { ...NO_KEY, available: true, source: 'shell', hint: '…0001' }
const GIVEN_KEY: AgentKeyStatus = { ...NO_KEY, available: true, source: 'given', hint: '…0002' }

/** The site, signed in: whose key the agent asks with. No key is ever in the page, so none is here. */
const NO_ACCOUNT_KEY: AccountKeyStatus = { source: null, hint: null }
const SERVERS_KEY: AccountKeyStatus = { source: 'server', hint: null }
const OWN_KEY: AccountKeyStatus = { source: 'account', hint: '…0003' }

/** The desktop app, watching nothing; then a folder of two recordings, and one the Mac will not let it read. */
const NOT_WATCHING: WatchedFolderStatus = { folder: null, files: [], error: null, more: 0 }
const RECORDINGS: WatchedFolderStatus = {
  folder: { name: 'Recordings', path: '/Users/someone/Recordings' },
  files: [
    { key: 'a'.repeat(32), name: 'Rain on the roof.m4a', former: [], size: 4000, modified: 2000 },
    { key: 'b'.repeat(32), name: 'Kitchen hum.m4a', former: [], size: 4000, modified: 1000 },
  ],
  error: null,
  more: 0,
}
const SHUT_OUT =
  'The Mac does not let the app read this folder. Allow the app under System Settings, Privacy & Security, Full Disk Access, then open the app again.'

/** What the Rails app hands the page while it has a Mac app to download. */
const DOWNLOAD: DesktopApp = { url: '/download' }

const COMMANDS = {
  claudeCode: 'claude mcp add --scope user ambient-live -- node /app/bridge/stdio.mjs',
  codex: 'codex mcp add ambient-live -- node /app/bridge/stdio.mjs',
}

function setup({
  canClear = true,
  initiallyOpen = false,
  outsideAgent = {},
  account = 'kieran@example.com',
  touch = false,
  restarts = false,
  agentKey,
  accountKey,
  kept = true,
  desktopApp,
  watchedFolder,
}: {
  /** The desktop app: the panel has the watched folder's rows. Left out, a browser. */
  watchedFolder?: Partial<Pick<WatchedFolder, 'status' | 'busy' | 'note'>>
  /** The site, signed in: the panel has the rows for the key the account keeps. Left out, anywhere else. */
  accountKey?: Partial<Pick<AccountKey, 'status' | 'busy' | 'note'>>
  /** Whether the server keeps what is pasted. */
  kept?: boolean
  /** The site has a Mac app to download, and this is a browser: the panel has the row that goes there. */
  desktopApp?: DesktopApp | null
  /** The desktop app: the panel has the agent key's rows. Left out, a browser. */
  agentKey?: Partial<Pick<AgentKey, 'status' | 'busy' | 'note'>>
  /** A touch screen whose page is the whole tab: the panel has its Size row. */
  touch?: boolean
  /** The page is inside another: a larger size starts it again. */
  restarts?: boolean
  canClear?: boolean
  initiallyOpen?: boolean
  outsideAgent?: Partial<OutsideAgent>
  account?: string | null
} = {}) {
  const onOutsideAgent = vi.fn()
  const onShortcuts = vi.fn()
  const onClear = vi.fn()
  const onSignOut = vi.fn()
  const onSchemeChange = vi.fn()
  const onSizeChange = vi.fn()
  const key = {
    setAutomatic: vi.fn(() => Promise.resolve()),
    lookAgain: vi.fn(() => Promise.resolve()),
    useClipboard: vi.fn(() => Promise.resolve()),
    forget: vi.fn(() => Promise.resolve()),
    setModel: vi.fn(() => Promise.resolve()),
    sendToAccount: vi.fn(() => Promise.resolve()),
    forgetAccountKey: vi.fn(() => Promise.resolve()),
  }
  const own = {
    keep: vi.fn((_apiKey: string) => Promise.resolve(kept)),
    forget: vi.fn(() => Promise.resolve()),
  }
  const watched = {
    choose: vi.fn(() => Promise.resolve()),
    forget: vi.fn(() => Promise.resolve()),
    look: vi.fn(() => Promise.resolve()),
  }

  function Shell() {
    const [size, setSize] = useState<DisplaySize>(125)
    const [open, setOpen] = useState(initiallyOpen)
    const [scheme, setScheme] = useState<Scheme>('graphite')
    const [agentOn, setAgentOn] = useState(outsideAgent.on ?? false)
    return (
      <main className="workstation-shell" data-lm-theme={scheme} data-testid="shell">
        <header data-testid="header">
          <button type="button" data-testid="elsewhere">
            Elsewhere
          </button>
          <SettingsMenu
            open={open}
            onOpenChange={setOpen}
            scheme={scheme}
            onSchemeChange={(next) => {
              setScheme(next)
              onSchemeChange(next)
            }}
            onShortcuts={onShortcuts}
            desktopApp={desktopApp}
            outsideAgent={{
              ...NO_BRIDGE,
              ...outsideAgent,
              on: agentOn,
              setOn: (on) => {
                setAgentOn(on)
                onOutsideAgent(on)
              },
            }}
            agentKey={agentKey && { status: NO_KEY, busy: false, note: null, ...agentKey, ...key }}
            accountKey={accountKey && { status: NO_ACCOUNT_KEY, busy: false, note: null, ...accountKey, ...own }}
            watchedFolder={watchedFolder && { status: NOT_WATCHING, busy: false, note: null, ...watchedFolder, ...watched }}
            canClear={canClear}
            onClear={onClear}
            account={account}
            onSignOut={onSignOut}
            displaySize={
              touch
                ? {
                    size,
                    restarts,
                    onChange: (next) => {
                      setSize(next)
                      onSizeChange(next)
                    },
                  }
                : undefined
            }
          />
        </header>
        <button type="button" data-testid="close-from-page" onClick={() => setOpen(false)}>
          Close
        </button>
      </main>
    )
  }

  render(<Shell />)
  const toggle = screen.getByTestId('settings-toggle')
  return { toggle, onShortcuts, onClear, onSignOut, onSchemeChange, onOutsideAgent, onSizeChange, key, own, watched }
}

describe('SettingsMenu', () => {
  it('is one cell that says it opens a panel, closed until pressed', () => {
    const { toggle } = setup()
    expect(toggle.textContent).toBe('Settings')
    expect(toggle.getAttribute('aria-haspopup')).toBe('dialog')
    expect(toggle.getAttribute('aria-expanded')).toBe('false')
    expect(screen.queryByTestId('settings-panel')).toBeNull()

    fireEvent.click(toggle)
    expect(toggle.getAttribute('aria-expanded')).toBe('true')
    const panel = screen.getByTestId('settings-panel')
    expect(panel.getAttribute('role')).toBe('dialog')
    expect(toggle.getAttribute('aria-controls')).toBe(panel.id)
  })

  it('renders the panel in the themed shell, outside the header that would clip it', () => {
    const { toggle } = setup()
    fireEvent.click(toggle)
    const panel = screen.getByTestId('settings-panel')
    expect(screen.getByTestId('header').contains(panel)).toBe(false)
    expect(panel.parentElement).toBe(screen.getByTestId('shell'))
    expect(panel.closest('[data-lm-theme]')?.getAttribute('data-lm-theme')).toBe('graphite')
  })

  it('has no Size row where the page cannot be drawn larger', () => {
    const { toggle } = setup()
    fireEvent.click(toggle)
    expect(screen.queryByRole('radiogroup', { name: 'Size' })).toBeNull()
  })

  it('offers three sizes on a touch screen and stays open while they are tried', () => {
    const { toggle, onSizeChange } = setup({ touch: true })
    fireEvent.click(toggle)
    const group = screen.getByRole('radiogroup', { name: 'Size' })
    expect(within(group).getAllByRole('radio').map((cell) => cell.textContent)).toEqual(
      DISPLAY_SIZES.map((size) => `${size}%`),
    )
    expect(screen.getByTestId('display-size-125').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('display-size-125').className).toContain('al-cell--on')

    fireEvent.click(screen.getByTestId('display-size-150'))
    expect(onSizeChange).toHaveBeenLastCalledWith(150)
    expect(screen.getByTestId('display-size-150').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('display-size-125').getAttribute('aria-checked')).toBe('false')
    expect(undescribedControls(screen.getByTestId('settings-panel'))).toEqual([])
  })

  it('says of a larger size that the page starts again, where it does', () => {
    const { toggle } = setup({ touch: true, restarts: true })
    fireEvent.click(toggle)
    const info = (size: number) => screen.getByTestId(`display-size-${size}`).getAttribute('data-lm-info')
    expect(info(125)).toContain('starts again')
    expect(info(150)).toContain('What is painted is kept')
    // The page's own size starts nothing again.
    expect(info(100)).not.toContain('starts again')
    cleanup()

    // In a whole tab, and once the page is in the frame that is scaled, no size starts it again.
    fireEvent.click(setup({ touch: true }).toggle)
    expect(info(125)).not.toContain('starts again')
  })

  it('offers the nine schemes as radios and stays open while they are tried', () => {
    const { toggle, onSchemeChange } = setup()
    fireEvent.click(toggle)
    const group = screen.getByRole('radiogroup', { name: 'Colour scheme' })
    expect(within(group).getAllByRole('radio')).toHaveLength(SCHEMES.length)
    expect(screen.getByTestId('scheme-graphite').getAttribute('aria-checked')).toBe('true')

    for (const scheme of [...SCHEMES.map((entry) => entry.scheme)].reverse()) {
      fireEvent.click(screen.getByTestId(`scheme-${scheme}`))
      expect(onSchemeChange).toHaveBeenLastCalledWith(scheme)
      expect(screen.getByTestId(`scheme-${scheme}`).getAttribute('aria-checked')).toBe('true')
      expect(screen.getByTestId('shell').getAttribute('data-lm-theme')).toBe(scheme)
      expect(screen.queryByTestId('settings-panel')).not.toBeNull()
    }
  })

  it('moves focus into the panel when it opens and back to the cell when it closes', () => {
    const { toggle } = setup()
    toggle.focus()
    fireEvent.click(toggle)
    expect(document.activeElement).toBe(screen.getByTestId('scheme-graphite'))

    // The page closes it, as Escape does through the keymap.
    fireEvent.click(screen.getByTestId('close-from-page'))
    expect(screen.queryByTestId('settings-panel')).toBeNull()
    expect(document.activeElement).toBe(toggle)
  })

  it('walks its rows with Tab and the arrows without leaving the panel', () => {
    const { toggle } = setup()
    fireEvent.click(toggle)
    const panel = screen.getByTestId('settings-panel')
    const press = (key: string, shiftKey = false) =>
      fireEvent.keyDown(document.activeElement ?? panel, { key, shiftKey })

    press('Tab')
    expect(document.activeElement).toBe(screen.getByTestId('scheme-paper'))
    press('ArrowRight')
    expect(document.activeElement).toBe(screen.getByTestId('scheme-water'))
    // The grid's cells are walked in reading order, row after row.
    for (const scheme of ['dusk', 'night', 'sand', 'groovebox', 'chalk', 'mist']) {
      press('ArrowRight')
      expect(document.activeElement).toBe(screen.getByTestId(`scheme-${scheme}`))
    }
    press('ArrowDown')
    expect(document.activeElement).toBe(screen.getByTestId('settings-shortcuts'))
    press('Tab')
    expect(document.activeElement).toBe(screen.getByTestId('outside-agent-off'))
    press('Tab')
    expect(document.activeElement).toBe(screen.getByTestId('outside-agent-on'))
    press('Tab')
    press('Tab')
    expect(document.activeElement).toBe(screen.getByTestId('sign-out'))
    // Past the last row comes the first.
    press('Tab')
    expect(document.activeElement).toBe(screen.getByTestId('scheme-graphite'))
    press('Tab', true)
    expect(document.activeElement).toBe(screen.getByTestId('sign-out'))
  })

  it('skips Clear field while there is nothing to clear', () => {
    const { toggle, onClear } = setup({ canClear: false })
    fireEvent.click(toggle)
    const clear = screen.getByTestId('clear-field') as HTMLButtonElement
    expect(clear.disabled).toBe(true)
    fireEvent.click(clear)
    expect(onClear).not.toHaveBeenCalled()

    screen.getByTestId('outside-agent-on').focus()
    fireEvent.keyDown(document.activeElement as HTMLElement, { key: 'ArrowDown' })
    expect(document.activeElement).toBe(screen.getByTestId('sign-out'))
  })

  it('offers Sign out only to someone signed in, and says who that is', () => {
    const signedIn = setup()
    fireEvent.click(signedIn.toggle)
    expect(screen.getByTestId('sign-out').textContent).toBe('Sign outkieran@example.com')
    cleanup()

    // Signed out, or the static build: Clear field is the last row.
    const { toggle } = setup({ account: null })
    fireEvent.click(toggle)
    expect(screen.queryByTestId('sign-out')).toBeNull()
    screen.getByTestId('clear-field').focus()
    fireEvent.keyDown(document.activeElement as HTMLElement, { key: 'Tab' })
    expect(document.activeElement).toBe(screen.getByTestId('scheme-graphite'))
  })

  it('closes on a press outside it, and not on one inside', () => {
    const { toggle } = setup()
    fireEvent.click(toggle)
    fireEvent.pointerDown(screen.getByTestId('settings-shortcuts'))
    expect(screen.queryByTestId('settings-panel')).not.toBeNull()
    fireEvent.pointerDown(screen.getByTestId('elsewhere'))
    expect(screen.queryByTestId('settings-panel')).toBeNull()
  })

  it('closes when its own cell is pressed again', () => {
    const { toggle } = setup()
    fireEvent.click(toggle)
    fireEvent.pointerDown(toggle)
    fireEvent.click(toggle)
    expect(screen.queryByTestId('settings-panel')).toBeNull()
    expect(toggle.getAttribute('aria-expanded')).toBe('false')
  })

  it('runs Keyboard shortcuts, Clear field and Sign out, closing after each', () => {
    const { toggle, onShortcuts, onClear, onSignOut } = setup()
    const cases = [
      ['settings-shortcuts', onShortcuts],
      ['clear-field', onClear],
      ['sign-out', onSignOut],
    ] as const
    for (const [testId, handler] of cases) {
      fireEvent.click(toggle)
      fireEvent.click(screen.getByTestId(testId))
      expect(handler, testId).toHaveBeenCalledTimes(1)
      expect(screen.queryByTestId('settings-panel'), testId).toBeNull()
    }
  })

  it('prints on the Keyboard shortcuts row the key that opens the sheet, as the keymap has it', () => {
    const { toggle } = setup()
    fireEvent.click(toggle)
    const row = screen.getByTestId('settings-shortcuts')
    // A bare ? shows and hides the info view; the sheet is on the key the row's own info text names.
    expect(row.querySelector('kbd')!.textContent).toBe(shortcutLabel('overlay.shortcuts'))
    expect(row.querySelector('kbd')!.textContent).not.toBe(shortcutLabel('view.info'))
    expect(row.getAttribute('data-lm-info')).toContain(`Key: ${row.querySelector('kbd')!.textContent}.`)
  })

  it('says in the info view what every control does', () => {
    // The shell's two other buttons are this file's own, there to be pressed outside the menu.
    const own = ['[data-testid="elsewhere"]', '[data-testid="close-from-page"]']
    const bridge = { on: true, status: 'connected', commands: COMMANDS } as const
    for (const state of [
      {},
      { initiallyOpen: true },
      { initiallyOpen: true, canClear: false },
      { initiallyOpen: true, desktopApp: DOWNLOAD },
      // The outside agent's rows in each state the bridge can be in.
      { initiallyOpen: true, outsideAgent: { on: true, status: 'looking' } as const },
      { initiallyOpen: true, outsideAgent: { on: true, status: 'looking', desktop: true } as const },
      { initiallyOpen: true, outsideAgent: bridge },
      { initiallyOpen: true, outsideAgent: { ...bridge, agents: ['Claude Code'] } },
      // The agent key's rows in each state the desktop app's key can be in.
      { initiallyOpen: true, agentKey: { status: null } },
      { initiallyOpen: true, agentKey: { status: NO_KEY } },
      { initiallyOpen: true, agentKey: { status: { ...NO_KEY, passed: ['login', 'gateway', 'admin'] as const } } },
      { initiallyOpen: true, agentKey: { status: { ...NO_KEY, automatic: false } } },
      { initiallyOpen: true, agentKey: { status: SHELL_KEY, busy: true } },
      { initiallyOpen: true, agentKey: { status: { ...GIVEN_KEY, automatic: false } } },
      { initiallyOpen: true, agentKey: { status: NO_KEY, note: 'No API key on the clipboard.' } },
      {
        initiallyOpen: true,
        agentKey: {
          status: {
            ...SHELL_KEY,
            model: 'claude-named',
            modelFrom: 'environment' as const,
            models: [...NO_KEY.models, { id: 'claude-named', name: 'claude-named' }],
          },
        },
      },
      // The watched folder's rows in each state the desktop app's folder can be in.
      { initiallyOpen: true, watchedFolder: { status: null } },
      { initiallyOpen: true, watchedFolder: { status: NOT_WATCHING } },
      { initiallyOpen: true, watchedFolder: { status: RECORDINGS, busy: true } },
      { initiallyOpen: true, watchedFolder: { status: { ...RECORDINGS, files: [], more: 0 } } },
      { initiallyOpen: true, watchedFolder: { status: { ...RECORDINGS, more: 12 } } },
      { initiallyOpen: true, watchedFolder: { status: { ...RECORDINGS, files: [], error: SHUT_OUT } } },
      { initiallyOpen: true, watchedFolder: { status: NOT_WATCHING, note: 'The app did not answer. Try again.' } },
    ]) {
      setup(state)
      expect(screen.queryByTestId('settings-panel') !== null, JSON.stringify(state)).toBe(state.initiallyOpen === true)
      const missing = undescribedControls(screen.getByTestId('shell')).filter((name) => !own.includes(name))
      expect(missing, JSON.stringify(state)).toEqual([])
      // The line under the switch is no control, and says at more length what it reports.
      if (state.initiallyOpen) {
        expect(screen.getByTestId('outside-agent-status').getAttribute('data-lm-info'), JSON.stringify(state)).toBeTruthy()
      }
      if ('agentKey' in state) {
        expect(screen.getByTestId('agent-key-status').getAttribute('data-lm-info'), JSON.stringify(state)).toBeTruthy()
      }
      if ('watchedFolder' in state) {
        expect(screen.getByTestId('watched-folder-status').getAttribute('data-lm-info'), JSON.stringify(state)).toBeTruthy()
      }
      cleanup()
    }
  })
})

describe('SettingsMenu, the Mac app', () => {
  const row = () => screen.queryByTestId('settings-mac-app') as HTMLAnchorElement | null

  it('has no row for it where the site has no app to download', () => {
    for (const desktopApp of [undefined, null]) {
      const { toggle } = setup({ desktopApp })
      fireEvent.click(toggle)
      expect(row(), String(desktopApp)).toBeNull()
      cleanup()
    }
  })

  it('goes to the download page in a new tab, so what is playing carries on', () => {
    const { toggle } = setup({ desktopApp: DOWNLOAD })
    fireEvent.click(toggle)
    const link = row()!
    expect(link.tagName).toBe('A')
    expect(link.textContent).toBe('Get the Mac app')
    expect(link.getAttribute('href')).toBe('/download')
    expect(link.getAttribute('target')).toBe('_blank')
    expect(link.getAttribute('rel')).toBe('noopener')
    // A row like the others, under Keyboard shortcuts and over the outside agent's.
    expect(link.className).toContain('al-tab w-full')
    expect(screen.getByTestId('settings-shortcuts').nextElementSibling).toBe(link)
    expect(link.compareDocumentPosition(screen.getByTestId('clear-field')) & Node.DOCUMENT_POSITION_FOLLOWING).toBeTruthy()
  })

  it('leaves the press to the browser and shuts the panel behind it', () => {
    const { toggle } = setup({ desktopApp: DOWNLOAD })
    fireEvent.click(toggle)
    const link = row()!
    // The tests' DOM opens no tab; what counts is that nothing here stopped the browser from opening one.
    expect(fireEvent.click(link)).toBe(true)
    expect(screen.queryByTestId('settings-panel')).toBeNull()
    expect(toggle.getAttribute('aria-expanded')).toBe('false')
  })

  it('is a row Tab and the arrows stop on', () => {
    const { toggle } = setup({ desktopApp: DOWNLOAD })
    fireEvent.click(toggle)
    screen.getByTestId('settings-shortcuts').focus()
    fireEvent.keyDown(document.activeElement as HTMLElement, { key: 'Tab' })
    expect(document.activeElement).toBe(row())
    fireEvent.keyDown(document.activeElement as HTMLElement, { key: 'ArrowDown' })
    expect(document.activeElement).toBe(screen.getByTestId('outside-agent-off'))
    fireEvent.keyDown(document.activeElement as HTMLElement, { key: 'Tab', shiftKey: true })
    expect(document.activeElement).toBe(row())
  })

  it('says in the info view where it goes and what the Mac app adds, in what the box holds', () => {
    const { toggle } = setup({ desktopApp: DOWNLOAD })
    fireEvent.click(toggle)
    expect(row()!.getAttribute('data-lm-info-title')).toBe('Get the Mac app')
    expect(row()!.getAttribute('data-lm-info')).toBe(MAC_APP_INFO)
    expect(MAC_APP_INFO).toContain('in a new tab')
    expect(MAC_APP_INFO).toContain('What is playing here carries on.')
    expect(MAC_APP_INFO.length).toBeLessThanOrEqual(300)
    expect(undescribedControls(screen.getByTestId('settings-panel'))).toEqual([])
  })

  it('is offered in a browser tab only: the desktop app is that app already', () => {
    expect(macAppDownload(DOWNLOAD, false)).toEqual(DOWNLOAD)
    expect(macAppDownload(DOWNLOAD, true)).toBeNull()
    // No app to download on this site, and the static build, which has no site behind it.
    expect(macAppDownload(null, false)).toBeNull()
    expect(macAppDownload(undefined, false)).toBeNull()
  })
})

describe('SettingsMenu, the watched folder', () => {
  it('has no rows for it in a browser, which watches nothing', () => {
    setup({ initiallyOpen: true })
    expect(screen.queryByTestId('watched-folder-status')).toBeNull()
    expect(screen.queryByTestId('watched-folder-choose')).toBeNull()
    expect(screen.queryByTestId('watched-folder-stop')).toBeNull()
  })

  it('says that nothing is watched, and offers to choose a folder and nothing else', () => {
    const { watched } = setup({ initiallyOpen: true, watchedFolder: { status: NOT_WATCHING } })
    const line = screen.getByTestId('watched-folder-status')
    expect(line.textContent).toBe('No folder is watched.')
    expect(line.getAttribute('data-watching')).toBe('false')
    expect(screen.queryByTestId('watched-folder-stop')).toBeNull()

    const choose = screen.getByTestId('watched-folder-choose')
    expect(choose.textContent).toBe('Choose folder…')
    fireEvent.click(choose)
    expect(watched.choose).toHaveBeenCalledTimes(1)
    // The panel stays, so what was picked is read where it was asked for.
    expect(screen.queryByTestId('settings-panel')).not.toBeNull()
  })

  it('waits for the app before it offers anything', () => {
    setup({ initiallyOpen: true, watchedFolder: { status: null } })
    expect(screen.getByTestId('watched-folder-status').textContent).toBe('Asking the app…')
    expect((screen.getByTestId('watched-folder-choose') as HTMLButtonElement).disabled).toBe(true)
  })

  it('names the folder watched and how much it holds, with its place on the line', () => {
    const { watched } = setup({ initiallyOpen: true, watchedFolder: { status: RECORDINGS } })
    const line = screen.getByTestId('watched-folder-status')
    expect(line.textContent).toBe('Watching Recordings · 2 audio files')
    expect(line.getAttribute('data-watching')).toBe('true')
    expect(line.getAttribute('title')).toBe('/Users/someone/Recordings')
    expect(line.className).not.toContain('text-al-danger')
    expect(screen.getByTestId('watched-folder-choose').textContent).toBe('Choose another folder…')

    fireEvent.click(screen.getByTestId('watched-folder-stop'))
    expect(watched.forget).toHaveBeenCalledTimes(1)
    expect(watched.choose).not.toHaveBeenCalled()
    expect(screen.queryByTestId('settings-panel')).not.toBeNull()
  })

  it('says why a folder cannot be read, in the words the app gives, and keeps both ways out', () => {
    setup({ initiallyOpen: true, watchedFolder: { status: { ...RECORDINGS, files: [], error: SHUT_OUT } } })
    const line = screen.getByTestId('watched-folder-status')
    expect(line.textContent).toBe(SHUT_OUT)
    expect(line.className).toContain('text-al-danger')
    expect(line.getAttribute('data-lm-info')).toContain('The app keeps trying')
    expect((screen.getByTestId('watched-folder-choose') as HTMLButtonElement).disabled).toBe(false)
    expect((screen.getByTestId('watched-folder-stop') as HTMLButtonElement).disabled).toBe(false)
  })

  it('takes no second press while the folder panel is up', () => {
    const { watched } = setup({ initiallyOpen: true, watchedFolder: { status: RECORDINGS, busy: true } })
    for (const id of ['watched-folder-choose', 'watched-folder-stop']) {
      expect((screen.getByTestId(id) as HTMLButtonElement).disabled, id).toBe(true)
      fireEvent.click(screen.getByTestId(id))
    }
    expect(watched.choose).not.toHaveBeenCalled()
    expect(watched.forget).not.toHaveBeenCalled()
  })

  it('says when the app did not answer, in place of the line', () => {
    setup({ initiallyOpen: true, watchedFolder: { status: RECORDINGS, note: 'The app did not answer. Try again.' } })
    const line = screen.getByTestId('watched-folder-status')
    expect(line.textContent).toBe('The app did not answer. Try again.')
    expect(line.className).toContain('text-al-danger')
  })
})

describe('SettingsMenu, outside agent', () => {
  it('is off in a browser until switched on, and stays open while it is', () => {
    const { toggle, onOutsideAgent } = setup()
    fireEvent.click(toggle)
    const group = screen.getByRole('radiogroup', { name: 'Outside agent' })
    expect(within(group).getAllByRole('radio')).toHaveLength(2)
    expect(screen.getByTestId('outside-agent-off').getAttribute('aria-checked')).toBe('true')
    expect(screen.getByTestId('outside-agent-status').textContent).toBe('No agent outside the app can reach it.')

    fireEvent.click(screen.getByTestId('outside-agent-on'))
    expect(onOutsideAgent).toHaveBeenLastCalledWith(true)
    expect(screen.getByTestId('outside-agent-on').getAttribute('aria-checked')).toBe('true')
    expect(screen.queryByTestId('settings-panel')).not.toBeNull()
  })

  it('says where the bridge stands', () => {
    const base = { on: true, agents: [], desktop: false } as const
    expect(outsideAgentStatus({ ...base, on: false, status: 'off' })).toBe('No agent outside the app can reach it.')
    // In a browser the person starts the bridge; the desktop app is only a moment from having it.
    expect(outsideAgentStatus({ ...base, status: 'looking' })).toBe('No bridge found. Run npm run bridge.')
    expect(outsideAgentStatus({ ...base, status: 'looking', desktop: true })).toBe('Looking for the bridge…')
    expect(outsideAgentStatus({ ...base, status: 'connected' })).toBe('Bridge ready. No agent yet.')
    expect(outsideAgentStatus({ ...base, status: 'connected', agents: ['Claude Code'] })).toBe('Claude Code connected.')
    expect(outsideAgentStatus({ ...base, status: 'connected', agents: ['Claude Code', 'codex'] })).toBe(
      'Claude Code, codex connected.',
    )
  })

  it('has no line to copy until the bridge has said where it is', () => {
    const { toggle } = setup({ outsideAgent: { on: true, status: 'looking' } })
    fireEvent.click(toggle)
    expect(screen.queryByTestId('outside-agent-copy-claude-code')).toBeNull()
    expect(screen.queryByTestId('outside-agent-copy-codex')).toBeNull()
  })

  it('copies the line that connects Claude Code or Codex, and says so', async () => {
    const writeText = vi.fn(() => Promise.resolve())
    vi.stubGlobal('navigator', { ...navigator, clipboard: { writeText } })
    try {
      const { toggle } = setup({ outsideAgent: { on: true, status: 'connected', commands: COMMANDS } })
      fireEvent.click(toggle)
      const claude = screen.getByTestId('outside-agent-copy-claude-code')
      expect(claude.textContent).toBe('Copy line for Claude Code')
      expect(claude.title).toContain(COMMANDS.claudeCode)
      fireEvent.click(claude)
      expect(writeText).toHaveBeenLastCalledWith(COMMANDS.claudeCode)
      expect((await screen.findByText('Copied')).getAttribute('data-testid')).toBe('outside-agent-copy-claude-code')
      // Copying is not leaving: the panel stays for the other line.
      expect(screen.queryByTestId('settings-panel')).not.toBeNull()

      fireEvent.click(screen.getByTestId('outside-agent-copy-codex'))
      expect(writeText).toHaveBeenLastCalledWith(COMMANDS.codex)
    } finally {
      vi.unstubAllGlobals()
    }
  })

  it('hides the lines while it is switched off', () => {
    const { toggle } = setup({ outsideAgent: { on: false, status: 'off', commands: COMMANDS } })
    fireEvent.click(toggle)
    expect(screen.queryByTestId('outside-agent-copy-claude-code')).toBeNull()
  })
})

describe('SettingsMenu, agent key', () => {
  it('has no rows for it in a browser, where the key is the server’s', () => {
    const { toggle } = setup()
    fireEvent.click(toggle)
    expect(screen.queryByRole('radiogroup', { name: 'Agent key' })).toBeNull()
    expect(screen.queryByTestId('agent-key-status')).toBeNull()
  })

  it('says where the key in use came from, and only how it ends', () => {
    const { toggle } = setup({ agentKey: { status: SHELL_KEY } })
    fireEvent.click(toggle)
    const group = screen.getByRole('radiogroup', { name: 'Agent key' })
    expect(within(group).getAllByRole('radio').map((cell) => cell.textContent)).toEqual(['Automatic', 'Off'])
    expect(screen.getByTestId('agent-key-automatic').getAttribute('aria-checked')).toBe('true')
    const line = screen.getByTestId('agent-key-status')
    expect(line.textContent).toBe('Using ANTHROPIC_API_KEY from your shell · …0001')
    expect(line.getAttribute('data-source')).toBe('shell')
    expect(line.getAttribute('data-lm-info')).toContain('claude-test')
    // A key that was found is not one to forget.
    expect(screen.queryByTestId('agent-key-forget')).toBeNull()
  })

  it('stops looking and looks again when asked, and stays open while it does', () => {
    const { toggle, key } = setup({ agentKey: { status: SHELL_KEY } })
    fireEvent.click(toggle)
    fireEvent.click(screen.getByTestId('agent-key-off'))
    expect(key.setAutomatic).toHaveBeenLastCalledWith(false)
    fireEvent.click(screen.getByTestId('agent-key-automatic'))
    expect(key.setAutomatic).toHaveBeenLastCalledWith(true)
    fireEvent.click(screen.getByTestId('agent-key-look'))
    expect(key.lookAgain).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId('settings-panel')).not.toBeNull()
  })

  it('takes a key from the clipboard and lets a given one go', () => {
    const { toggle, key } = setup({ agentKey: { status: GIVEN_KEY } })
    fireEvent.click(toggle)
    expect(screen.getByTestId('agent-key-status').textContent).toBe('Using the key you gave · …0002')
    fireEvent.click(screen.getByTestId('agent-key-clipboard'))
    expect(key.useClipboard).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('agent-key-forget'))
    expect(key.forget).toHaveBeenCalledTimes(1)
    expect(screen.queryByTestId('settings-panel')).not.toBeNull()
  })

  it('has nothing to look again for while it is off', () => {
    const { toggle } = setup({ agentKey: { status: { ...NO_KEY, automatic: false } } })
    fireEvent.click(toggle)
    expect(screen.getByTestId('agent-key-off').getAttribute('aria-checked')).toBe('true')
    expect(screen.queryByTestId('agent-key-look')).toBeNull()
    expect(screen.getByTestId('agent-key-status').textContent).toBe('Not looking, and no key given.')
    expect((screen.getByTestId('agent-key-clipboard') as HTMLButtonElement).disabled).toBe(false)
  })

  it('waits for the app to have looked before anything can be pressed', () => {
    const { toggle, key } = setup({ agentKey: { status: null } })
    fireEvent.click(toggle)
    expect(screen.getByTestId('agent-key-status').textContent).toBe('Looking for a key…')
    for (const testId of ['agent-key-automatic', 'agent-key-off', 'agent-key-look', 'agent-key-clipboard']) {
      const control = screen.getByTestId(testId) as HTMLButtonElement
      expect(control.disabled, testId).toBe(true)
      fireEvent.click(control)
    }
    expect(key.setAutomatic).not.toHaveBeenCalled()
    expect(key.useClipboard).not.toHaveBeenCalled()
    const models = screen.getByTestId('agent-model-select') as HTMLSelectElement
    expect(models.disabled).toBe(true)
    expect(models.options).toHaveLength(0)
  })

  it('lists the models there are, with the one asked picked, and asks for another', () => {
    const { toggle, key } = setup({ agentKey: { status: SHELL_KEY } })
    fireEvent.click(toggle)
    const models = screen.getByTestId('agent-model-select') as HTMLSelectElement
    expect([...models.options].map((option) => [option.value, option.textContent])).toEqual([
      ['claude-test', 'Test'],
      ['claude-other', 'Other'],
    ])
    expect(models.value).toBe('claude-test')
    expect(models.disabled).toBe(false)
    const info = models.getAttribute('data-lm-info') ?? ''
    expect(info).toContain('Test: the one the tests ask.')
    expect(info).toContain('Other: another, slower.')
    expect(info).not.toContain('AMBIENT_LIVE_AGENT_MODEL')

    fireEvent.change(models, { target: { value: 'claude-other' } })
    expect(key.setModel).toHaveBeenCalledWith('claude-other')
  })

  it('can pick a model with no key yet, and not while the app is busy', () => {
    const none = setup({ agentKey: { status: NO_KEY } })
    fireEvent.click(none.toggle)
    expect((screen.getByTestId('agent-model-select') as HTMLSelectElement).disabled).toBe(false)
    cleanup()

    const busy = setup({ agentKey: { status: SHELL_KEY, busy: true } })
    fireEvent.click(busy.toggle)
    expect((screen.getByTestId('agent-model-select') as HTMLSelectElement).disabled).toBe(true)
  })

  it('offers a model the environment names beside its own, and says a pick comes before it', () => {
    const status = {
      ...SHELL_KEY,
      model: 'claude-named',
      modelFrom: 'environment' as const,
      models: [...NO_KEY.models, { id: 'claude-named', name: 'claude-named' }],
    }
    const { toggle } = setup({ agentKey: { status } })
    fireEvent.click(toggle)
    const models = screen.getByTestId('agent-model-select') as HTMLSelectElement
    expect(models.value).toBe('claude-named')
    expect(models.selectedOptions[0].textContent).toBe('claude-named')
    const info = models.getAttribute('data-lm-info') ?? ''
    expect(info).toContain('AMBIENT_LIVE_AGENT_MODEL names the one in use, claude-named; a model picked here comes before it.')
    // A model the list does not know has nothing said of it.
    expect(info).not.toContain('claude-named:')
  })

  it('says where the key stands in a line, the last press first', () => {
    expect(agentKeyLine({ status: null, note: null })).toBe('Looking for a key…')
    expect(agentKeyLine({ status: NO_KEY, note: null })).toBe('No API key found on this computer.')
    expect(agentKeyLine({ status: { ...NO_KEY, automatic: false }, note: null })).toBe('Not looking, and no key given.')
    expect(agentKeyLine({ status: { ...SHELL_KEY, source: 'environment' }, note: null })).toBe(
      'Using ANTHROPIC_API_KEY, set where the app was started · …0001',
    )
    expect(agentKeyLine({ status: { ...SHELL_KEY, source: 'claude-code' }, note: null })).toBe(
      'Using the key in Claude Code’s settings · …0001',
    )
    expect(agentKeyLine({ status: SHELL_KEY, note: 'That is an admin key. It cannot ask a model anything.' })).toBe(
      'That is an admin key. It cannot ask a model anything.',
    )
  })

  it('says what it left alone when it found no key', () => {
    const { toggle } = setup({ agentKey: { status: { ...NO_KEY, passed: ['login', 'gateway'] } } })
    fireEvent.click(toggle)
    const info = screen.getByTestId('agent-key-status').getAttribute('data-lm-info') ?? ''
    expect(info).toContain('A Claude Code login is not one')
    expect(info).toContain('a gateway')
  })
})

describe('SettingsMenu, the key the app sends to the account', () => {
  it('has no rows for the account while nobody is signed in', () => {
    const { toggle } = setup({ agentKey: { status: { ...SHELL_KEY, account: { kept: true, hint: '…0001' } } }, account: null })
    fireEvent.click(toggle)
    expect(screen.queryByTestId('agent-key-account')).toBeNull()
    expect(screen.queryByTestId('agent-key-send')).toBeNull()
    expect(screen.queryByTestId('agent-key-forget-account')).toBeNull()
  })

  it('says what the account keeps, sends it the key in use and has it forget', () => {
    const { toggle, key } = setup({ agentKey: { status: { ...SHELL_KEY, account: { kept: true, hint: '…0009' } } } })
    fireEvent.click(toggle)
    const line = screen.getByTestId('agent-key-account')
    expect(line.textContent).toBe('Your account keeps a key · …0009')
    expect(line.getAttribute('data-kept')).toBe('true')
    fireEvent.click(screen.getByTestId('agent-key-send'))
    expect(key.sendToAccount).toHaveBeenCalledTimes(1)
    fireEvent.click(screen.getByTestId('agent-key-forget-account'))
    expect(key.forgetAccountKey).toHaveBeenCalledTimes(1)
    // The app's own key is another matter: nothing here lets it go.
    expect(key.forget).not.toHaveBeenCalled()
    expect(screen.queryByTestId('settings-panel')).not.toBeNull()
    expect(undescribedControls(screen.getByTestId('settings-panel'))).toEqual([])
  })

  it('has nothing to forget where the account keeps none, and nothing to send while the app has no key', () => {
    const { toggle, key } = setup({ agentKey: { status: { ...NO_KEY, account: { kept: false, hint: null } } } })
    fireEvent.click(toggle)
    expect(screen.getByTestId('agent-key-account').textContent).toBe('Your account keeps no key.')
    expect(screen.queryByTestId('agent-key-forget-account')).toBeNull()
    const send = screen.getByTestId('agent-key-send') as HTMLButtonElement
    expect(send.disabled).toBe(true)
    expect(send.getAttribute('data-lm-info')).toContain('The app has no API key to send')
    fireEvent.click(send)
    expect(key.sendToAccount).not.toHaveBeenCalled()
  })

  it('says so while the server has not answered', () => {
    expect(accountKeptLine(null)).toBe('Your account has not said what it keeps.')
    const { toggle } = setup({ agentKey: { status: SHELL_KEY } })
    fireEvent.click(toggle)
    expect(screen.getByTestId('agent-key-account').textContent).toBe('Your account has not said what it keeps.')
    expect((screen.getByTestId('agent-key-send') as HTMLButtonElement).disabled).toBe(false)
  })
})

describe('SettingsMenu, the key the account keeps', () => {
  it('has no rows for it where there is no account to keep one', () => {
    const { toggle } = setup()
    fireEvent.click(toggle)
    expect(screen.queryByTestId('account-key-status')).toBeNull()
    expect(screen.queryByTestId('account-key')).toBeNull()
  })

  it('says whose key the agent asks with, and only how the account’s own ends', () => {
    const { toggle } = setup({ accountKey: { status: OWN_KEY } })
    fireEvent.click(toggle)
    const line = screen.getByTestId('account-key-status')
    expect(line.textContent).toBe('Using your key · …0003')
    expect(line.getAttribute('data-source')).toBe('account')
    expect(line.getAttribute('data-lm-info')).toContain('never sent back')
    expect(screen.queryByTestId('account-key-forget')).not.toBeNull()
    expect(undescribedControls(screen.getByTestId('settings-panel'))).toEqual([])
  })

  it('keeps what is pasted, drawn as dots, and empties the field once the server has it', async () => {
    const { toggle, own } = setup({ accountKey: { status: SERVERS_KEY } })
    fireEvent.click(toggle)
    expect(screen.getByTestId('account-key-status').textContent).toBe('Using the server’s key.')
    // The server's own key is not the account's to forget.
    expect(screen.queryByTestId('account-key-forget')).toBeNull()
    const field = screen.getByTestId('account-key') as HTMLInputElement
    const keep = screen.getByTestId('account-key-keep') as HTMLButtonElement
    // Not a password field: a browser would offer to keep the key as the site's password.
    expect(field.type).toBe('text')
    expect(field.className).toContain('[-webkit-text-security:disc]')
    expect(field.getAttribute('autocomplete')).toBe('off')
    expect(keep.disabled).toBe(true)

    fireEvent.change(field, { target: { value: '  sk-ant-api03-made-up-for-the-tests-0003  ' } })
    expect(keep.disabled).toBe(false)
    fireEvent.click(keep)
    expect(own.keep).toHaveBeenCalledExactlyOnceWith('sk-ant-api03-made-up-for-the-tests-0003')
    await vi.waitFor(() => expect(field.value).toBe(''))
    expect(screen.queryByTestId('settings-panel')).not.toBeNull()
  })

  it('leaves what was pasted in the field when the server did not keep it, and says why', async () => {
    const note = 'That is not an Anthropic API key. One starts with sk-ant-.'
    const { toggle, own } = setup({ accountKey: { status: NO_ACCOUNT_KEY, note }, kept: false })
    fireEvent.click(toggle)
    const line = screen.getByTestId('account-key-status')
    expect(line.textContent).toBe(note)
    expect(line.className).toContain('text-al-danger')
    const field = screen.getByTestId('account-key') as HTMLInputElement
    fireEvent.change(field, { target: { value: 'not-a-key' } })
    // Until the server's answer is in and the page has drawn again: only then could the field have been emptied.
    await act(async () => {
      fireEvent.submit(field.closest('form')!)
    })
    expect(own.keep).toHaveBeenCalledTimes(1)
    expect(field.value).toBe('not-a-key')
  })

  it('keeps nothing while the server is being asked', () => {
    const { toggle, own } = setup({ accountKey: { status: OWN_KEY, busy: true } })
    fireEvent.click(toggle)
    const field = screen.getByTestId('account-key') as HTMLInputElement
    fireEvent.change(field, { target: { value: 'sk-ant-api03-made-up-for-the-tests-0003' } })
    fireEvent.submit(field.closest('form')!)
    expect(own.keep).not.toHaveBeenCalled()
    expect((screen.getByTestId('account-key-keep') as HTMLButtonElement).disabled).toBe(true)
    expect((screen.getByTestId('account-key-forget') as HTMLButtonElement).disabled).toBe(true)
  })

  it('has the account forget its key', () => {
    const { toggle, own } = setup({ accountKey: { status: OWN_KEY } })
    fireEvent.click(toggle)
    fireEvent.click(screen.getByTestId('account-key-forget'))
    expect(own.forget).toHaveBeenCalledTimes(1)
  })

  it('takes the arrow keys in the field as the field’s own', () => {
    const { toggle } = setup({ accountKey: { status: SERVERS_KEY } })
    fireEvent.click(toggle)
    const field = screen.getByTestId('account-key') as HTMLInputElement
    field.focus()
    fireEvent.keyDown(field, { key: 'ArrowDown' })
    expect(document.activeElement).toBe(field)
  })

  it('says where the key stands in a line, the last press first', () => {
    expect(accountKeyLine({ status: NO_ACCOUNT_KEY, note: null })).toBe('No key yet. Paste one of your own.')
    expect(accountKeyLine({ status: SERVERS_KEY, note: null })).toBe('Using the server’s key.')
    expect(accountKeyLine({ status: OWN_KEY, note: null })).toBe('Using your key · …0003')
    expect(accountKeyLine({ status: { ...SERVERS_KEY, hint: '…0003', unreadable: true }, note: null })).toBe(
      'Your key can no longer be read. Paste it again.',
    )
    expect(accountKeyLine({ status: OWN_KEY, note: 'Too many keys in a row.' })).toBe('Too many keys in a row.')
  })
})

describe('HistoryControls', () => {
  it('keeps undo and redo, and leaves saving to the session cells and clearing to the settings panel', () => {
    const onUndo = vi.fn()
    const onRedo = vi.fn()
    render(
      <HistoryControls canUndo canRedo={false} onUndo={onUndo} onRedo={onRedo} />,
    )
    fireEvent.click(screen.getByTestId('undo'))
    expect(onUndo).toHaveBeenCalledTimes(1)
    expect((screen.getByTestId('redo') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.queryByTestId('save-state')).toBeNull()
    expect(screen.queryByTestId('clear-field')).toBeNull()
  })

  it('says in the info view what every control does', () => {
    for (const canRedo of [false, true]) {
      const { container, unmount } = render(
        <HistoryControls canUndo canRedo={canRedo} onUndo={vi.fn()} onRedo={vi.fn()} />,
      )
      expect(undescribedControls(container), String(canRedo)).toEqual([])
      unmount()
    }
  })
})
