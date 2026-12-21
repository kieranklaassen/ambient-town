import {
  useEffect,
  useLayoutEffect,
  useRef,
  useState,
  type KeyboardEvent as ReactKeyboardEvent,
  type ReactNode,
} from 'react'
import { createPortal } from 'react-dom'

import type { InfoProps } from '@kieranklaassen/live-mix/react'

import { PlainAction } from '@kieranklaassen/live-mix/react'

import { onlyShuts } from '@/pro/only-shuts'

import { PANEL_EDGE, panelBlock, panelLift } from './settings-menu'

interface HeaderPanelProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  /** What the cell says. */
  label: ReactNode
  title?: string
  /** The cell's own classes, after `al-cell`: its width and borders. */
  cellClassName?: string
  /** In a bar of named groups the cell is a plain action of the kit: the label is its sign, */
  plain?: boolean
  /** this the word beside the sign, where it has one, */
  word?: string
  /** and it is lit while its panel is open, and while this says so besides. */
  lit?: boolean
  disabled?: boolean
  /** A press on the cell that does something other than open the panel. */
  onCellPress?: () => void
  /** The panel's name for a screen reader. */
  name: string
  /** Its width in px, where the screen has the room. */
  width: number
  /** Which edge of the cell the panel lines up with. */
  align?: 'left' | 'right'
  testId: string
  cellProps?: Record<string, string | undefined>
  /** What the info view says of the cell: `infoProps(…)`. */
  info?: InfoProps
  /** Names what the panel is showing, for a panel that shows one thing after another: the focus goes into each as it comes. */
  showing?: string
  children: ReactNode
}

interface Anchor {
  host: HTMLElement
  top: number
  left: number
  /** For a cell of the status bar: how far from the foot of the screen the panel starts. It hangs over the bar. */
  lift: number | null
}

/** The panel's left edge under a cell, kept on screen with a little of the page beside it. */
export function panelLeft(
  cell: { left: number; right: number },
  width: number,
  viewportWidth: number,
  align: 'left' | 'right',
): number {
  const wanted = align === 'left' ? cell.left : cell.right - width
  return Math.max(PANEL_EDGE, Math.min(wanted, viewportWidth - PANEL_EDGE - width))
}

/**
 * A cell of the header and the panel that hangs under it; from a cell of the
 * status bar at the foot the panel opens upward. A bar clips what hangs out
 * of it, so the panel is rendered into the themed shell beside it, where the
 * scheme's colours still reach. A press anywhere else, or Escape, closes it,
 * and the focus goes back to the cell.
 */
export default function HeaderPanel({
  open,
  onOpenChange,
  label,
  title,
  cellClassName = '',
  plain = false,
  word,
  lit = false,
  disabled = false,
  onCellPress,
  name,
  width,
  align = 'left',
  testId,
  cellProps,
  info,
  showing,
  children,
}: HeaderPanelProps) {
  const buttonRef = useRef<HTMLButtonElement>(null)
  const panelRef = useRef<HTMLDivElement>(null)
  const [anchor, setAnchor] = useState<Anchor | null>(null)

  useLayoutEffect(() => {
    if (!open) {
      setAnchor(null)
      return
    }
    const place = () => {
      const button = buttonRef.current
      const host = button?.closest<HTMLElement>('[data-lm-theme]')
      if (!button || !host) return
      // The panel hangs under the whole bar and not under the cell, so two panels of a bar hang from one line.
      const bar = button.closest<HTMLElement>('.al-bar') ?? button
      // A cell that is behind the bar's More has no place of its own: its panel hangs from More.
      const more = button.getClientRects().length === 0 ? bar.querySelector('[data-more]') : null
      setAnchor({
        host,
        top: Math.max(0, bar.getBoundingClientRect().bottom),
        left: panelLeft(
          (more ?? button).getBoundingClientRect(),
          width,
          document.documentElement.clientWidth,
          align,
        ),
        lift: panelLift(bar, document.documentElement.clientHeight),
      })
    }
    place()
    window.addEventListener('resize', place)
    return () => window.removeEventListener('resize', place)
  }, [open, width, align])

  // Shut, it shows nothing from that render on: what it held does not stay for the one in which it lets go of its place.
  const shown = open && anchor !== null

  // Focus goes into the panel when it opens and back to the cell when it closes.
  useEffect(() => {
    if (!shown) return
    const button = buttonRef.current
    const panel = panelRef.current
    const first =
      panel?.querySelector<HTMLElement>('[data-autofocus]') ??
      panel?.querySelector<HTMLElement>('input, button:not(:disabled)')
    // What takes the focus may be the panel's last button (Export): the panel is read from its top all the same.
    first?.focus({ preventScroll: true })
    return () => {
      // A press elsewhere keeps the focus it took.
      const active = document.activeElement
      if (!active || active === document.body || panel?.contains(active)) button?.focus()
    }
  }, [shown, showing])

  useEffect(() => {
    if (!open) return
    const onPointerDown = (event: PointerEvent) => {
      const target = event.target as Node | null
      if (panelRef.current?.contains(target) || buttonRef.current?.contains(target)) return
      onlyShuts(event)
      onOpenChange(false)
    }
    document.addEventListener('pointerdown', onPointerDown, true)
    return () => document.removeEventListener('pointerdown', onPointerDown, true)
  }, [open, onOpenChange])

  // A control of the panel that is held while it works (the open window's switch, while the input is asked
  // for) loses the focus it had: the browser hands it to the page's body, and a key pressed then never passes
  // through the panel. Escape still shuts the panel from there. Focus anywhere else is that thing's own.
  useEffect(() => {
    if (!open) return
    const onKeyDown = (event: KeyboardEvent) => {
      if (event.key !== 'Escape' || event.isComposing) return
      const active = document.activeElement
      if (active && active !== document.body && active !== document.documentElement) return
      event.preventDefault()
      event.stopPropagation()
      onOpenChange(false)
    }
    document.addEventListener('keydown', onKeyDown, true)
    return () => document.removeEventListener('keydown', onKeyDown, true)
  }, [open, onOpenChange])

  function handleKeyDown(event: ReactKeyboardEvent<HTMLDivElement>) {
    // Return held down comes again and again, and the browser presses the button in focus for each one. The
    // focus goes into the panel as it opens and into each thing it shows after that, so a Return held a moment
    // too long on File went on through New to the answer of the question it asks, and the piece was gone unasked.
    if (event.key === 'Enter' && event.repeat && (event.target as Element).closest('button') !== null) {
      event.preventDefault()
      return
    }
    // An Escape that calls off a word being composed in one of the panel's fields is not the panel's.
    if (event.key !== 'Escape' || event.nativeEvent.isComposing) return
    event.preventDefault()
    event.stopPropagation()
    onOpenChange(false)
  }

  const cell = {
    ref: buttonRef,
    onClick: () => (onCellPress ? onCellPress() : onOpenChange(!open)),
    // The other end of the held Return below: on a line that does its work and shuts the panel (Save), the
    // keys come back to the cell while the key is still down, and the next of them would open the panel again.
    onKeyDown: (event: ReactKeyboardEvent<HTMLButtonElement>) => {
      if (event.key === 'Enter' && event.repeat) event.preventDefault()
    },
    disabled,
    'aria-haspopup': 'dialog' as const,
    'aria-expanded': open,
    title,
    'data-testid': testId,
    ...cellProps,
    ...info,
  }

  return (
    <>
      {plain ? (
        <PlainAction {...cell} on={open || lit} className={cellClassName} icon={label}>
          {word}
        </PlainAction>
      ) : (
        <button {...cell} type="button" className={`al-cell ${cellClassName} ${open ? 'al-cell--on' : ''}`}>
          {label}
        </button>
      )}
      {shown &&
        anchor &&
        createPortal(
          <div
            ref={panelRef}
            role="dialog"
            aria-label={name}
            className="al-panel fixed z-40"
            // No taller than the screen under the bar (or over it), no wider than the screen: what does not fit scrolls inside it.
            style={{ left: anchor.left, width, ...panelBlock(anchor) }}
            onKeyDown={handleKeyDown}
            data-testid={`${testId}-panel`}
          >
            {children}
          </div>,
          anchor.host,
        )}
    </>
  )
}
