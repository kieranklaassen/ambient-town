import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
} from 'react'
import { createPortal } from 'react-dom'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import SchemeSwitch, { type Scheme } from './scheme-switch'

interface SettingsMenuProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  scheme: Scheme
  onSchemeChange: (scheme: Scheme) => void
  /** Opens the keyboard shortcut sheet. */
  onShortcuts: () => void
  /** There is at least one stroke to take off the field. */
  canClear: boolean
  onClear: () => void
  onSignOut: () => void
}

/** Where the panel hangs: in the themed shell, under the Settings cell, right edges together. */
export interface PanelAnchor {
  host: HTMLElement
  top: number
  right: number
}

interface Box {
  bottom: number
  right: number
}

/** The panel's place in the viewport under a cell, kept on screen. */
export function panelPlace(cell: Box, viewportWidth: number): { top: number; right: number } {
  return { top: Math.max(0, cell.bottom), right: Math.max(0, viewportWidth - cell.right) }
}

/** Which row takes focus after `key`, among `count` rows with the `at`th focused; null when the key moves nothing. */
export function panelFocusStep(
  key: string,
  shiftKey: boolean,
  at: number,
  count: number,
): number | null {
  if (count <= 0) return null
  const forward = key === 'ArrowDown' || key === 'ArrowRight' || (key === 'Tab' && !shiftKey)
  const back = key === 'ArrowUp' || key === 'ArrowLeft' || (key === 'Tab' && shiftKey)
  if (!forward && !back) return null
  // Focus that is not on a row enters at the near end.
  if (at < 0) return forward ? 0 : count - 1
  return (at + (forward ? 1 : -1) + count) % count
}

/**
 * The header's last cell and the panel it opens: the colour scheme, the
 * shortcut sheet, clearing the field and signing out. The header clips what
 * hangs out of it, so the panel is rendered into the shell beside it, where
 * the scheme's colours still reach it.
 */
export default function SettingsMenu({
  open,
  onOpenChange,
  scheme,
  onSchemeChange,
  onShortcuts,
  canClear,
  onClear,
  onSignOut,
}: SettingsMenuProps) {
  const buttonRef = useRef<HTMLButtonElement>(null)
  const panelRef = useRef<HTMLDivElement>(null)
  const [anchor, setAnchor] = useState<PanelAnchor | null>(null)

  useLayoutEffect(() => {
    if (!open) {
      setAnchor(null)
      return
    }
    const place = () => {
      const button = buttonRef.current
      const host = button?.closest<HTMLElement>('[data-lm-theme]')
      if (!button || !host) return
      // The bar's rule is below its cells: the panel starts under it, on the next row.
      const bar = button.closest<HTMLElement>('.al-bar') ?? button
      const cell = {
        bottom: bar.getBoundingClientRect().bottom,
        right: button.getBoundingClientRect().right,
      }
      setAnchor({ host, ...panelPlace(cell, document.documentElement.clientWidth) })
    }
    place()
    window.addEventListener('resize', place)
    return () => window.removeEventListener('resize', place)
  }, [open])

  const shown = anchor !== null

  // Focus goes into the panel when it opens and back to the cell when it closes.
  useEffect(() => {
    if (!shown) return
    const button = buttonRef.current
    panelRef.current?.querySelector<HTMLElement>('[role="radio"][aria-checked="true"]')?.focus()
    return () => {
      // The focused row left with the panel; a press elsewhere keeps the focus it took.
      const active = document.activeElement
      if (!active || active === document.body || panelRef.current?.contains(active)) button?.focus()
    }
  }, [shown])

  useEffect(() => {
    if (!open) return
    const onPointerDown = (event: PointerEvent) => {
      const target = event.target as Node | null
      if (panelRef.current?.contains(target) || buttonRef.current?.contains(target)) return
      onOpenChange(false)
    }
    document.addEventListener('pointerdown', onPointerDown, true)
    return () => document.removeEventListener('pointerdown', onPointerDown, true)
  }, [open, onOpenChange])

  // Tab and the arrows walk the rows and stay in the panel; Escape is the page's own dismiss key.
  function handleKeyDown(event: ReactKeyboardEvent<HTMLDivElement>) {
    const rows = [
      ...event.currentTarget.querySelectorAll<HTMLElement>('button:not(:disabled)'),
    ]
    const next = panelFocusStep(
      event.key,
      event.shiftKey,
      rows.indexOf(document.activeElement as HTMLElement),
      rows.length,
    )
    if (next === null) return
    event.preventDefault()
    rows[next]?.focus()
  }

  function run(action: () => void) {
    onOpenChange(false)
    action()
  }

  return (
    <>
      <button
        ref={buttonRef}
        type="button"
        onClick={() => onOpenChange(!open)}
        aria-haspopup="dialog"
        aria-expanded={open}
        aria-controls="settings-panel"
        className={`al-cell w-[60px] border-r-0 border-l border-al-border ${open ? 'al-cell--on' : ''}`}
        data-testid="settings-toggle"
        {...infoProps(
          'Settings',
          open
            ? infoText('Closes the settings panel. A press anywhere outside it does the same.', keyLine('overlay.dismiss'))
            : 'Opens a panel with the colour scheme, the list of keyboard shortcuts, Clear field and Sign out.',
        )}
      >
        Settings
      </button>
      {anchor &&
        createPortal(
          <div
            ref={panelRef}
            id="settings-panel"
            role="dialog"
            aria-label="Settings"
            className="fixed z-40 w-[180px] bg-al-panel text-[11px] outline outline-al-rule"
            style={{ top: anchor.top, right: anchor.right }}
            onKeyDown={handleKeyDown}
            data-testid="settings-panel"
            {...infoProps(
              'Settings',
              'The colour scheme, the list of keyboard shortcuts, clearing the field and signing out. Tab and the arrow keys move through the rows; Esc or a press outside closes the panel.',
            )}
          >
            <p
              className="flex h-5 items-center border-b border-al-border px-1.5 text-al-dim"
              {...infoProps(
                'Colour scheme',
                'The row below picks the colours the whole page is drawn in. The choice is kept in this browser.',
              )}
            >
              Colour scheme
            </p>
            <SchemeSwitch
              scheme={scheme}
              onSchemeChange={onSchemeChange}
              className="al-bar h-5 border-b border-al-border"
            />
            <button
              type="button"
              onClick={() => run(onShortcuts)}
              className="al-tab w-full justify-between"
              data-testid="settings-shortcuts"
              {...infoProps(
                'Keyboard shortcuts',
                infoText('Opens the list of every key the page answers to, with what each one does.', keyLine('overlay.shortcuts')),
              )}
            >
              Keyboard shortcuts
              <kbd className="font-mono text-[10px] text-al-dim">?</kbd>
            </button>
            <button
              type="button"
              onClick={() => run(onClear)}
              disabled={!canClear}
              className="al-tab w-full"
              title="Take every stroke off the field (undo brings them back)"
              data-testid="clear-field"
              {...infoProps(
                'Clear field',
                canClear
                  ? 'Takes every stroke off the field in one step. Undo brings them back.'
                  : 'The field is empty already: there are no strokes to take off.',
              )}
            >
              Clear field
            </button>
            <button
              type="button"
              onClick={() => run(onSignOut)}
              className="al-tab w-full border-b-0"
              data-testid="sign-out"
              {...infoProps(
                'Sign out',
                'Ends your session and returns to the sign-in page. The arrangement stays saved in this browser.',
              )}
            >
              Sign out
            </button>
          </div>,
          anchor.host,
        )}
    </>
  )
}
