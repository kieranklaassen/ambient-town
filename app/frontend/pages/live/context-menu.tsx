// A menu that opens where the pointer asked for it: the right-click menu of
// the app. There is one shell for all of them, so every menu opens, closes
// and takes the keyboard the same way; what a menu holds is its owner's.
//
// To give a thing a menu, render `ContextMenu` with where it was asked for
// (`at`, from the `contextmenu` event's clientX and clientY) and fill it with
// the parts below:
//
//   MenuItem     a row that does one thing and shuts the menu: its name on
//                the left, its key on the right
//   MenuSection  a headed group of rows, for a part of the menu that is
//                about one thing
//   MenuCells    a row of small cells side by side: a choice of a few, or
//                steps that are set one after another. A cell leaves the
//                menu open unless it says `shuts`
//   MenuCell     one cell of such a row
//   MenuNote     a line of text: why something is held, what a row means
//
// Every row and cell is a control like any other: it carries its own Info
// text (`info`), and an action that has a key shows it from the keymap
// (`keys`, a `shortcutLabel`). The menu is rendered into the themed shell,
// since what it hangs over may clip it, and is kept whole inside the window.
// A press outside it, Escape, another right-click, a resize or the window
// losing the focus shuts it. Arrow keys walk its controls, Home and End go
// to its ends. While the menu has the keyboard the page's own keys wait:
// Space, Delete or a letter does nothing to what is behind it. Undo and redo
// alone go on to the page.
//
// A menu can be asked for by a finger's long press (a stroke's is: `STROKE_HOLD_MS`
// in `timeline.tsx`). The finger is still down when the menu opens, with the menu
// under it. So a pointer presses a control only when its own press began in the
// menu: the finger that opened it lifts and presses nothing, and the browser's own
// word of that long press, which can come after the menu is open, does not shut it.

import {
  createContext,
  useContext,
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type KeyboardEvent,
  type MouseEvent as ReactMouseEvent,
  type ReactNode,
} from 'react'
import { createPortal } from 'react-dom'

import { infoProps } from '@kieranklaassen/live-mix/react'

/** Where a menu was asked for: the pointer's place in the window, in px. */
export interface MenuAt {
  x: number
  y: number
}

/** A menu's width in px: a whole number of 20px cells. */
export const MENU_WIDTH = 240
/** How near the window's edge a menu may come, in px. */
const MENU_EDGE = 4

/** What a control says in the info view: its title and its text. */
export interface MenuInfo {
  title: string
  text: string
}

const CloseContext = createContext<() => void>(() => {})

/**
 * Where the menu's top left corner goes so that all of it is inside a window
 * `width` by `height`: at the pointer, moved left and up by what would hang
 * out, and never past the top left.
 */
export function menuPlace(at: MenuAt, size: { width: number; height: number }, window: { width: number; height: number }): { left: number; top: number } {
  const left = Math.max(MENU_EDGE, Math.min(at.x, window.width - size.width - MENU_EDGE))
  const top = Math.max(MENU_EDGE, Math.min(at.y, window.height - size.height - MENU_EDGE))
  return { left, top }
}

interface ContextMenuProps {
  at: MenuAt
  /** What it is a menu of, for a screen reader and for tests: "Stroke Warm pad". */
  label: string
  onClose: () => void
  children: ReactNode
  testId?: string
  /**
   * The menu was opened by a cell of a bar, and is that cell's as a panel is:
   * a press in it is not a press away from the bar (the top bar's menu on a
   * small screen stays open under it).
   */
  ofCell?: boolean
  /**
   * The menu was asked for one part of it (Find's command for a stroke's way): `part` is at the top of what the menu
   * shows once it opens, and the keyboard is on `control` where there is one, else on the menu as ever. Both are
   * selectors inside the menu.
   */
  start?: { part: string; control?: string }
}

const CONTROLS = 'button:not(:disabled)'

export default function ContextMenu({ at, label, onClose, children, testId = 'context-menu', ofCell = false, start }: ContextMenuProps) {
  const menuRef = useRef<HTMLDivElement>(null)
  const startRef = useRef(start)
  startRef.current = start
  const [host, setHost] = useState<HTMLElement | null>(null)
  const [place, setPlace] = useState<{ left: number; top: number } | null>(null)
  const closeRef = useRef(onClose)
  closeRef.current = onClose
  // The pointers that have pressed in the menu and not lifted since, by id; and whether the pointer that
  // lifted last was one of them, until the click that follows a lift has been read.
  const pressedRef = useRef(new Set<number>())
  const liftRef = useRef<'own' | 'other' | null>(null)

  useLayoutEffect(() => {
    setHost(document.querySelector<HTMLElement>('[data-lm-theme]') ?? document.body)
  }, [])

  // Measured once it is in the page, and again when what it holds changes its height.
  useLayoutEffect(() => {
    const menu = menuRef.current
    if (!menu) return
    const fit = () => {
      const box = menu.getBoundingClientRect()
      const next = menuPlace(at, { width: box.width, height: box.height }, { width: document.documentElement.clientWidth, height: document.documentElement.clientHeight })
      setPlace((was) => (was && was.left === next.left && was.top === next.top ? was : next))
    }
    fit()
    if (typeof ResizeObserver === 'undefined') return
    const observer = new ResizeObserver(fit)
    observer.observe(menu)
    return () => observer.disconnect()
  }, [at, host])

  // The keyboard is the menu's while it is open, and goes back to where it was. It is taken once the menu has its
  // place: until then the menu is hidden, and a browser gives the focus to nothing it does not draw.
  // It is asked for again a frame later: a right-click on a thing that takes the focus itself (a button, a knob) can
  // leave it there after the menu is drawn. What had it last is what gets it back.
  const placed = place !== null
  useEffect(() => {
    if (!placed) return
    let before: HTMLElement | null = null
    const take = () => {
      const menu = menuRef.current
      const has = document.activeElement
      if (!menu || menu.contains(has)) return
      if (has instanceof HTMLElement) before = has
      // A menu asked for one part of it shows that part, with the keyboard on the control named there.
      const asked = startRef.current
      const part = asked ? menu.querySelector<HTMLElement>(asked.part) : null
      const control = asked?.control ? menu.querySelector<HTMLElement>(asked.control) : null
      if (part) menu.scrollTop = part.offsetTop
      ;(control ?? menu).focus({ preventScroll: true })
    }
    take()
    const frame = typeof requestAnimationFrame === 'function' ? requestAnimationFrame(take) : null
    return () => {
      if (frame !== null) cancelAnimationFrame(frame)
      if (before && before.isConnected) before.focus({ preventScroll: true })
    }
  }, [placed])

  useEffect(() => {
    const shut = () => closeRef.current()
    // Escape shuts it wherever the keyboard is, and is nobody else's while it is open.
    const onKeyDown = (event: globalThis.KeyboardEvent) => {
      if (event.key !== 'Escape') return
      event.preventDefault()
      event.stopPropagation()
      shut()
    }
    const onPointerDown = (event: PointerEvent) => {
      if (menuRef.current?.contains(event.target as Node | null)) return
      shut()
    }
    // Another right-click is another menu, or the browser's own: this one goes either way. A finger's long press
    // is no right-click of that kind. A finger that landed after the menu opened has shut it by landing, or is in
    // it; so this is the finger under which the menu opened saying so late, or one that was at rest before that.
    const onContextMenu = (event: MouseEvent) => {
      const finger = (event as Partial<PointerEvent>).pointerType === 'touch'
      if (finger || menuRef.current?.contains(event.target as Node | null)) {
        event.preventDefault()
        return
      }
      shut()
    }
    // A pointer lifts, wherever it is by then: its click, if it makes one, is the next.
    const onPointerUp = (event: PointerEvent) => {
      liftRef.current = pressedRef.current.delete(event.pointerId) ? 'own' : 'other'
    }
    // One the system takes back makes no click.
    const onPointerCancel = (event: PointerEvent) => {
      pressedRef.current.delete(event.pointerId)
    }
    document.addEventListener('keydown', onKeyDown, true)
    document.addEventListener('pointerdown', onPointerDown, true)
    document.addEventListener('pointerup', onPointerUp, true)
    document.addEventListener('pointercancel', onPointerCancel, true)
    document.addEventListener('contextmenu', onContextMenu, true)
    window.addEventListener('resize', shut)
    window.addEventListener('blur', shut)
    return () => {
      document.removeEventListener('keydown', onKeyDown, true)
      document.removeEventListener('pointerdown', onPointerDown, true)
      document.removeEventListener('pointerup', onPointerUp, true)
      document.removeEventListener('pointercancel', onPointerCancel, true)
      document.removeEventListener('contextmenu', onContextMenu, true)
      window.removeEventListener('resize', shut)
      window.removeEventListener('blur', shut)
    }
  }, [])

  function handleKeyDown(event: KeyboardEvent<HTMLDivElement>) {
    const step = event.key === 'ArrowDown' || event.key === 'ArrowRight' ? 1 : event.key === 'ArrowUp' || event.key === 'ArrowLeft' ? -1 : 0
    const end = event.key === 'Home' ? 'first' : event.key === 'End' ? 'last' : null
    if (step === 0 && end === null) {
      // A key pressed in the menu is the menu's: the page's shortcuts do not hear it, so Space presses the control
      // it is on and plays nothing. Only undo and redo go on to the page.
      const history = (event.metaKey || event.ctrlKey) && !event.altKey && ['z', 'y'].includes(event.key.toLowerCase())
      if (!history) event.stopPropagation()
      return
    }
    const controls = [...(menuRef.current?.querySelectorAll<HTMLElement>(CONTROLS) ?? [])]
    if (controls.length === 0) return
    event.preventDefault()
    event.stopPropagation()
    const now = controls.indexOf(document.activeElement as HTMLElement)
    const next = end === 'first' ? 0 : end === 'last' ? controls.length - 1 : now < 0 ? (step > 0 ? 0 : controls.length - 1) : (now + step + controls.length) % controls.length
    controls[next].focus()
  }

  /**
   * A click a pointer made without pressing in the menu first is the lift of the finger that opened it: nobody's.
   * A click comes after its pointer's lift and before any other lift, so the last lift says whose it is, and
   * another finger at work in the menu does not let the opening finger's through.
   */
  function handleClickCapture(event: ReactMouseEvent<HTMLDivElement>) {
    // The keyboard's click (Return or Space on a control) has no press: it names no kind of pointer, and where a
    // browser's click says nothing of pointers at all, it has no count. (A finger's click can have no count too.)
    const kind = (event.nativeEvent as Partial<PointerEvent>).pointerType
    const byPointer = kind === undefined ? event.detail > 0 : kind !== ''
    if (!byPointer) return
    const lift = liftRef.current
    liftRef.current = null
    // Where no lift was said since the press, any press in the menu answers for the click.
    const own = lift === null ? pressedRef.current.size > 0 : lift === 'own'
    if (lift === null) pressedRef.current.clear()
    if (own) return
    event.preventDefault()
    event.stopPropagation()
  }

  // A press can hold the control it was on (a cell that takes something off has nothing left to take off), and a
  // held control has no keyboard: the menu takes it back, so Escape and the arrows still go somewhere.
  function keepKeyboard() {
    setTimeout(() => {
      const menu = menuRef.current
      if (!menu) return
      const at = document.activeElement
      const lost = !(at instanceof HTMLElement) || !menu.contains(at) || (at instanceof HTMLButtonElement && at.disabled)
      if (lost) menu.focus({ preventScroll: true })
    }, 0)
  }

  if (!host) return null
  return createPortal(
    <CloseContext.Provider value={onClose}>
      <div
        ref={menuRef}
        role="menu"
        aria-label={label}
        tabIndex={-1}
        className="al-context-menu fixed z-40 bg-al-panel text-[11px] text-al-text outline outline-al-rule focus:outline-al-rule"
        style={{ left: place?.left ?? at.x, top: place?.top ?? at.y, width: MENU_WIDTH, maxWidth: '100vw', visibility: place ? 'visible' : 'hidden' }}
        onKeyDown={handleKeyDown}
        onPointerDownCapture={(event) => {
          // The last lift is left as it was said: the click of a finger that has just lifted may still be on its
          // way when another presses.
          pressedRef.current.add(event.pointerId)
        }}
        onClickCapture={handleClickCapture}
        onClick={keepKeyboard}
        data-testid={testId}
        data-of-cell={ofCell ? '' : undefined}
      >
        {children}
      </div>
    </CloseContext.Provider>,
    host,
  )
}

interface MenuItemProps {
  label: string
  /** The action's key, as the keymap says it (`shortcutLabel`); left out for one that has none. */
  keys?: string
  /** Why it cannot be pressed now; left out, it can. */
  held?: string
  info: MenuInfo
  onPick: () => void
  testId?: string
}

/** A row that does one thing and shuts the menu. */
export function MenuItem({ label, keys, held, info, onPick, testId }: MenuItemProps) {
  const close = useContext(CloseContext)
  return (
    <button
      type="button"
      role="menuitem"
      disabled={held !== undefined}
      title={held}
      onClick={() => {
        close()
        onPick()
      }}
      className="al-cell group flex h-5 w-full justify-between gap-2 border-b px-1.5 text-left"
      data-testid={testId}
      {...infoProps(info.title, held ?? info.text)}
    >
      <span className="min-w-0 truncate">{label}</span>
      {/* Dim, so it does not read as a second name; on the row the pointer or the keyboard is on, the dim ink is too near its ground. Under a finger there is no key to press, and it is not shown. */}
      {keys && <span className="shrink-0 font-mono text-[9px] text-al-dim group-hover:text-al-muted group-focus-visible:text-al-muted pointer-coarse:hidden">{keys}</span>}
    </button>
  )
}

/** A headed group of rows: a part of the menu that is about one thing. `aside` is said at the right of the heading. */
export function MenuSection({ title, aside, children, testId }: { title: string; aside?: string; children: ReactNode; testId?: string }) {
  return (
    <div role="group" aria-label={title} data-testid={testId}>
      <p className="flex h-5 items-center justify-between gap-2 border-b border-al-border px-1.5 text-[9px] uppercase tracking-wide text-al-dim">
        <span>{title}</span>
        {aside && <span className="min-w-0 truncate font-mono normal-case tracking-normal" data-testid={testId ? `${testId}-aside` : undefined}>{aside}</span>}
      </p>
      {children}
    </div>
  )
}

/** A row of cells side by side, under a word that says what they set. */
export function MenuCells({ label, children, testId }: { label?: string; children: ReactNode; testId?: string }) {
  return (
    <div className="al-bar flex min-h-5 flex-wrap items-stretch border-b border-al-border" data-testid={testId}>
      {label && <span className="flex h-5 w-[60px] shrink-0 items-center px-1.5 text-[10px] text-al-muted">{label}</span>}
      {children}
    </div>
  )
}

interface MenuCellProps {
  label: string
  /** What it is called where its label alone does not say (a "+" in each of several rows): read out in place of the label. */
  name?: string
  /** It is the one that is chosen, or the step that is being set: said for a cell that is a choice, left out for one that does a thing. */
  on?: boolean
  held?: string
  /** A press shuts the menu; left out, the menu stays open for the next press. */
  shuts?: boolean
  info: MenuInfo
  onPick: () => void
  /** How wide, as a Tailwind width; left out, it takes an equal share of the row. */
  width?: string
  testId?: string
}

/** One cell of a row of cells. */
export function MenuCell({ label, name, on, held, shuts = false, info, onPick, width, testId }: MenuCellProps) {
  const close = useContext(CloseContext)
  return (
    <button
      type="button"
      role={on === undefined ? 'menuitem' : 'menuitemradio'}
      aria-checked={on}
      aria-label={name}
      disabled={held !== undefined}
      title={held}
      onClick={() => {
        if (shuts) close()
        onPick()
      }}
      className={`al-cell h-5 ${width ?? 'min-w-0 flex-1'} ${on ? 'al-cell--on' : ''}`}
      data-testid={testId}
      {...infoProps(info.title, held ?? info.text)}
    >
      <span className="truncate">{label}</span>
    </button>
  )
}

/** A line of text in a menu: why something is held, or what a row means. */
export function MenuNote({ children, testId }: { children: ReactNode; testId?: string }) {
  return (
    <p className="border-b border-al-border px-1.5 py-0.5 text-[10px] leading-4 text-al-muted" data-testid={testId}>
      {children}
    </p>
  )
}
