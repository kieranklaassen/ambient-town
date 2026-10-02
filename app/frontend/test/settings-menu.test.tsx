// @vitest-environment jsdom
//
// The header's Settings cell and the panel it opens into the themed shell:
// the colour scheme, the shortcut sheet, clearing the field and signing out.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { cleanup, fireEvent, render, screen, within } from '@testing-library/react'
import { useState } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import HistoryControls from '@/pages/live/history-controls'
import type { Scheme } from '@/pages/live/scheme-switch'
import SettingsMenu from '@/pages/live/settings-menu'

import { undescribedControls } from './info-coverage'

afterEach(cleanup)

function setup({ canClear = true, initiallyOpen = false } = {}) {
  const onShortcuts = vi.fn()
  const onClear = vi.fn()
  const onSignOut = vi.fn()
  const onSchemeChange = vi.fn()

  function Shell() {
    const [open, setOpen] = useState(initiallyOpen)
    const [scheme, setScheme] = useState<Scheme>('graphite')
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
            canClear={canClear}
            onClear={onClear}
            onSignOut={onSignOut}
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
  return { toggle, onShortcuts, onClear, onSignOut, onSchemeChange }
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

  it('offers the three schemes as radios and stays open while they are tried', () => {
    const { toggle, onSchemeChange } = setup()
    fireEvent.click(toggle)
    const group = screen.getByRole('radiogroup', { name: 'Colour scheme' })
    expect(within(group).getAllByRole('radio')).toHaveLength(3)
    expect(screen.getByTestId('scheme-graphite').getAttribute('aria-checked')).toBe('true')

    for (const scheme of ['paper', 'water', 'graphite'] as const) {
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
    press('ArrowDown')
    expect(document.activeElement).toBe(screen.getByTestId('settings-shortcuts'))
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

    screen.getByTestId('settings-shortcuts').focus()
    fireEvent.keyDown(document.activeElement as HTMLElement, { key: 'ArrowDown' })
    expect(document.activeElement).toBe(screen.getByTestId('sign-out'))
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

  it('says in the info view what every control does', () => {
    // The shell's two other buttons are this file's own, there to be pressed outside the menu.
    const own = ['[data-testid="elsewhere"]', '[data-testid="close-from-page"]']
    for (const state of [{}, { initiallyOpen: true }, { initiallyOpen: true, canClear: false }]) {
      setup(state)
      expect(screen.queryByTestId('settings-panel') !== null, JSON.stringify(state)).toBe(state.initiallyOpen === true)
      const missing = undescribedControls(screen.getByTestId('shell')).filter((name) => !own.includes(name))
      expect(missing, JSON.stringify(state)).toEqual([])
      cleanup()
    }
  })
})

describe('HistoryControls', () => {
  it('keeps undo, redo and the save state, and leaves clearing to the settings panel', () => {
    const onUndo = vi.fn()
    const onRedo = vi.fn()
    render(
      <HistoryControls canUndo canRedo={false} saveState="saved" onUndo={onUndo} onRedo={onRedo} />,
    )
    fireEvent.click(screen.getByTestId('undo'))
    expect(onUndo).toHaveBeenCalledTimes(1)
    expect((screen.getByTestId('redo') as HTMLButtonElement).disabled).toBe(true)
    expect(screen.getByTestId('save-state').textContent).toBe('Saved')
    expect(screen.queryByTestId('clear-field')).toBeNull()
  })

  it('says in the info view what every control does', () => {
    for (const saveState of ['saved', 'failed'] as const) {
      const { container, unmount } = render(
        <HistoryControls canUndo canRedo={false} saveState={saveState} onUndo={vi.fn()} onRedo={vi.fn()} />,
      )
      expect(undescribedControls(container), saveState).toEqual([])
      // The note beside them is no control, and says what it means all the same.
      expect(screen.getByTestId('save-state').getAttribute('data-lm-info'), saveState).toBeTruthy()
      unmount()
    }
  })
})
