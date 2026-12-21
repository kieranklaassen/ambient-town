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
//   MenuGroup    rows that belong together, with air above them, and a line
//                where one part of the menu ends (`ends`)
//   MenuSection  a headed group of rows, for a part of the menu that is
//                about one thing. With `fold` its heading is a row that
//                opens and shuts it: shut, it says at its right how the
//                part stands, and the menu is as short as its rows
//   MenuChoice   one of several on a row of its own, with a mark before the
//                one that is chosen. It leaves the menu open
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

/** A menu's width in px: a row of six cells under a word is whole in it. */
export const MENU_WIDTH = 280
/** How near the window's edge a menu may come, in px. */
const MENU_EDGE = 4

/** What a control says in the info view: its title and its text. */
export interface MenuInfo {
  title: string
  text: string
}

const CloseContext = createContext<() => void>(() => {})

/** The folded parts that were left open, by their `fold.id`: a menu opens with them as they were left, for as long as the page is there. */
const leftOpen = new Set<string>()

/** Leaves these parts open, and no other: the next menu that has them shows what is in them. */
export function leaveMenuPartsOpen(ids: readonly string[]) {
  leftOpen.clear()
  for (const id of ids) leftOpen.add(id)
}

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
        className="al-context-menu fixed z-40"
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
      className="al-menu__row"
      data-testid={testId}
      {...infoProps(info.title, held ?? info.text)}
    >
      <span className="al-menu__name">{label}</span>
      {/* Under a finger there is no key to press, and it is not shown. */}
      {keys && <span className="al-menu__key">{keys}</span>}
    </button>
  )
}

interface MenuChoiceProps {
  label: string
  on: boolean
  info: MenuInfo
  onPick: () => void
  testId?: string
}

/** One of several, on a row of its own: a mark stands before the one that is chosen. The menu stays open. */
export function MenuChoice({ label, on, info, onPick, testId }: MenuChoiceProps) {
  return (
    <button type="button" role="menuitemradio" aria-checked={on} onClick={onPick} className="al-menu__row al-menu__choice" data-testid={testId} {...infoProps(info.title, info.text)}>
      <svg className="al-menu__mark" viewBox="0 0 12 12" aria-hidden="true">
        {on && <path d="M2.5 6.5 5 9l4.5-6" />}
      </svg>
      <span className="al-menu__name">{label}</span>
    </button>
  )
}

/** Rows that belong together. `ends`: a part of the menu ends before them, and a line says so. */
export function MenuGroup({ ends = false, children }: { ends?: boolean; children: ReactNode }) {
  return (
    <div role="none" className={`al-menu__group ${ends ? 'al-menu__group--ends' : ''}`}>
      {children}
    </div>
  )
}

interface MenuSectionProps {
  title: string
  /** Said at the right of the heading: how the part stands. */
  aside?: string
  /** It stands as nobody set it: it is said quietly, and what was set is what is read down the menu. */
  usual?: boolean
  /**
   * The part is shut until its heading is pressed, and is left as it was put (`leftOpen`, under `id`). `asked`: the
   * menu was opened for this part, which then stands open whatever it was left as.
   */
  fold?: { id: string; info: MenuInfo; asked?: boolean }
  children: ReactNode
  testId?: string
}

/** A headed group of rows: a part of the menu that is about one thing. */
export function MenuSection({ title, aside, usual = false, fold, children, testId }: MenuSectionProps) {
  const [open, setOpen] = useState(() => fold === undefined || fold.asked === true || leftOpen.has(fold.id))
  const says = aside && (
    <span className="al-menu__aside" data-usual={usual || undefined} data-testid={testId ? `${testId}-aside` : undefined}>
      {aside}
    </span>
  )
  return (
    <div role="group" aria-label={title} className="al-menu__part" data-open={fold && open ? '' : undefined} data-testid={testId}>
      {fold ? (
        <button
          type="button"
          role="menuitem"
          aria-expanded={open}
          onClick={() => {
            if (open) leftOpen.delete(fold.id)
            else leftOpen.add(fold.id)
            setOpen(!open)
          }}
          className="al-menu__row al-menu__fold"
          data-testid={testId ? `${testId}-fold` : undefined}
          {...infoProps(fold.info.title, fold.info.text)}
        >
          <span className="al-menu__name">{title}</span>
          {says}
          <svg className="al-menu__arrow" viewBox="0 0 8 8" aria-hidden="true">
            <path d="M2.5 1 5.5 4 2.5 7" />
          </svg>
        </button>
      ) : (
        <p className="al-menu__head">
          <span>{title}</span>
          {says}
        </p>
      )}
      {open && (fold ? <div role="none" className="al-menu__inside">{children}</div> : children)}
    </div>
  )
}

/** A row of cells side by side, under a word that says what they set. */
export function MenuCells({ label, children, testId }: { label?: string; children: ReactNode; testId?: string }) {
  return (
    <div className="al-menu__cells" data-testid={testId}>
      {label && <span className="al-menu__word">{label}</span>}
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
  /** Chosen, it stands for the usual or for nothing done: it is lifted, and the accent is left to what was set. */
  neutral?: boolean
  held?: string
  /** A press shuts the menu; left out, the menu stays open for the next press. */
  shuts?: boolean
  info: MenuInfo
  onPick: () => void
  /** Its width, as a class; left out, it takes an equal share of the row. */
  width?: string
  testId?: string
}

/** One cell of a row of cells. */
export function MenuCell({ label, name, on, neutral = false, held, shuts = false, info, onPick, width, testId }: MenuCellProps) {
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
      className={`al-menu__cell ${width ?? 'min-w-0 flex-1'} ${on ? 'al-menu__cell--on' : ''}`}
      data-neutral={neutral ? '' : undefined}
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
    <p className="al-menu__note" data-testid={testId}>
      {children}
    </p>
  )
}
