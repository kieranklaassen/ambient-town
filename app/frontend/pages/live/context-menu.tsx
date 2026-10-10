// A STAND-IN for the shell "Chords on loops" brings (ambient-live #367): the
// same file name, the same parts and props, so that this file is dropped for
// that one when it is on main and nothing that uses it changes.
//
// The app's one right-click menu: a shell that knows nothing of what it is
// opened on. Whatever has entries of its own renders a `ContextMenu` with
// its rows where its own thing is right-clicked; nothing is registered
// anywhere, and only one is open at a time, since opening one is a press
// outside the other.
//
// It portals into the themed shell (a plate cuts off what leaves it), keeps
// itself whole inside the window, takes the keys while it is open (the
// arrows, Home, End, Escape) and gives the focus back to what had it. A
// press outside, Escape, another right-click, a resize or the window losing
// the focus shuts it.
//
// Rows are the module's 20 px, in the pickers' own look, with no icons and a
// hairline between groups.

import {
  createContext,
  useContext,
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
  type ReactNode,
} from 'react'
import { createPortal } from 'react-dom'

import { infoProps } from '@kieranklaassen/live-mix/react'

import { cursorStep } from './picker'

const MENU_WIDTH = 240

/** What a row or a cell says in the info view. */
export interface MenuInfo {
  title: string
  text: string
}

const MenuClose = createContext<() => void>(() => {})

/** The rows the arrows step through: what can be pressed, in order. */
function stopsOf(menu: HTMLElement): HTMLElement[] {
  return [...menu.querySelectorAll<HTMLElement>('button[data-menu-row]:not(:disabled)')]
}

export interface ContextMenuProps {
  /** Where the pointer was: the menu's corner, moved in where it would leave the window. */
  at: { x: number; y: number }
  /** What the menu is of, for a reader that cannot see where it opened. */
  label: string
  onClose: () => void
  children: ReactNode
  testId?: string
}

export default function ContextMenu({ at, label, onClose, children, testId = 'context-menu' }: ContextMenuProps) {
  const menuRef = useRef<HTMLDivElement | null>(null)
  const [host] = useState<HTMLElement>(
    () => document.querySelector<HTMLElement>('[data-lm-theme]') ?? document.body,
  )
  const [place, setPlace] = useState<{ left: number; top: number } | null>(null)
  const close = useRef(onClose)
  close.current = onClose

  // Its own size is only known once it is drawn: it is placed before it is seen.
  useLayoutEffect(() => {
    const menu = menuRef.current
    if (!menu) return
    const { width, height } = menu.getBoundingClientRect()
    const room = {
      width: document.documentElement.clientWidth || width,
      height: document.documentElement.clientHeight || height,
    }
    setPlace({
      left: Math.round(Math.max(0, Math.min(at.x, room.width - width))),
      top: Math.round(Math.max(0, Math.min(at.y, room.height - height))),
    })
  }, [at.x, at.y])

  // The keys are the menu's while it is open, and go back to what had them.
  useEffect(() => {
    const menu = menuRef.current
    if (!menu) return
    let cameFrom: HTMLElement | null = null
    const take = () => {
      const active = document.activeElement
      if (menu.contains(active)) return
      if (active instanceof HTMLElement && active !== document.body) cameFrom = active
      ;(stopsOf(menu)[0] ?? menu).focus()
    }
    take()
    // The press that opened it may still hand the focus to what was pressed (a knob takes it on a
    // right-click, after the menu is drawn): the menu takes it from there, and gives it back to that.
    const frame = requestAnimationFrame(take)
    return () => {
      cancelAnimationFrame(frame)
      const active = document.activeElement
      // A press elsewhere keeps the focus it took.
      if (active && active !== document.body && !menu.contains(active)) return
      if (cameFrom?.isConnected) cameFrom.focus()
    }
  }, [])

  useEffect(() => {
    const shut = () => close.current()
    const outside = (event: Event) => {
      if (menuRef.current?.contains(event.target as Node | null)) return
      shut()
    }
    // Escape shuts it wherever the keys are: nothing under an open menu takes it for its own.
    const escape = (event: KeyboardEvent) => {
      if (event.key !== 'Escape') return
      event.preventDefault()
      event.stopPropagation()
      shut()
    }
    document.addEventListener('pointerdown', outside, true)
    document.addEventListener('contextmenu', outside, true)
    document.addEventListener('keydown', escape, true)
    window.addEventListener('resize', shut)
    window.addEventListener('blur', shut)
    return () => {
      document.removeEventListener('pointerdown', outside, true)
      document.removeEventListener('contextmenu', outside, true)
      document.removeEventListener('keydown', escape, true)
      window.removeEventListener('resize', shut)
      window.removeEventListener('blur', shut)
    }
  }, [])

  function handleKeyDown(event: ReactKeyboardEvent<HTMLDivElement>) {
    // The page's own keys (space, delete, the note keys) are not for a menu that is open.
    event.stopPropagation()
    const menu = menuRef.current
    if (!menu) return
    const stops = stopsOf(menu)
    const at = stops.indexOf(document.activeElement as HTMLElement)
    switch (event.key) {
      case 'ArrowDown':
      case 'ArrowUp':
        event.preventDefault()
        stops[cursorStep(at, event.key === 'ArrowDown' ? 1 : -1, stops.length)]?.focus()
        return
      case 'Home':
      case 'End':
        event.preventDefault()
        stops[event.key === 'Home' ? 0 : stops.length - 1]?.focus()
        return
      case 'Tab':
        // Tab does not leave an open menu.
        event.preventDefault()
        if (stops.length > 0) stops[(at + (event.shiftKey ? -1 : 1) + stops.length) % stops.length].focus()
        return
    }
  }

  return createPortal(
    <MenuClose.Provider value={onClose}>
      <div
        ref={menuRef}
        role="menu"
        aria-label={label}
        tabIndex={-1}
        className="al-pick al-menu"
        style={{
          left: place?.left ?? at.x,
          top: place?.top ?? at.y,
          width: MENU_WIDTH,
          visibility: place ? undefined : 'hidden',
        }}
        onKeyDown={handleKeyDown}
        onKeyUp={(event) => event.stopPropagation()}
        // A right-click on the menu itself is not one on what lies under it.
        onContextMenu={(event) => event.preventDefault()}
        data-testid={testId}
      >
        {children}
      </div>
    </MenuClose.Provider>,
    host,
  )
}

export interface MenuItemProps {
  label: string
  /** The keys that do the same, as `shortcutLabel(action)` gives them. */
  keys?: string
  /** Why the row cannot be pressed now; it is drawn dim and says so in the info view. */
  held?: string
  info: MenuInfo
  onPick: () => void
  testId?: string
}

/** A row that acts and shuts the menu. */
export function MenuItem({ label, keys, held, info, onPick, testId }: MenuItemProps) {
  const close = useContext(MenuClose)
  return (
    <button
      type="button"
      role="menuitem"
      data-menu-row=""
      className="al-pick__row al-channel-panel__row"
      disabled={held !== undefined}
      onClick={() => {
        close()
        onPick()
      }}
      data-testid={testId}
      {...infoProps(info.title, held ? `${info.text}\n${held}` : info.text)}
    >
      <span className="min-w-0 flex-1 truncate">{label}</span>
      {keys ? <span className="shrink-0 text-al-dim">{keys}</span> : null}
    </button>
  )
}

/** A group of rows under a title, with a hairline above it. */
export function MenuSection({ title, aside, children }: { title: string; aside?: string; children: ReactNode }) {
  return (
    <div role="group" aria-label={title} className="al-menu__section">
      <div className="al-channel-panel__head">
        <span className="min-w-0 flex-1 truncate">{title}</span>
        {aside ? <span className="shrink-0 text-al-dim">{aside}</span> : null}
      </div>
      {children}
    </div>
  )
}

/** A line of words: what the menu is about, or why it has nothing to offer. */
export function MenuNote({ children }: { children: ReactNode }) {
  return <p className="al-channel-panel__note al-menu__note">{children}</p>
}
