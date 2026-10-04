import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { shortcutLabel } from './keymap'
import type { BrowserPlace } from './workstation-layout'

/**
 * The cells that put a pane away and bring it back: the top bar's menu on a
 * small screen, the browser, and the bottom bar. They are what makes the
 * page fit a phone: the field keeps the middle, and the rest is one press away.
 */

function Glyph({ children }: { children: React.ReactNode }) {
  return (
    <svg
      viewBox="0 0 12 10"
      className="h-2.5 w-3"
      aria-hidden="true"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.25"
      strokeLinecap="square"
    >
      {children}
    </svg>
  )
}

interface MenuCellProps {
  open: boolean
  onOpenChange: (open: boolean) => void
}

/** Leads a one-row top bar: opens the cells that do not fit the row as a menu under it. */
export function MenuCell({ open, onOpenChange }: MenuCellProps) {
  return (
    <button
      type="button"
      onClick={() => onOpenChange(!open)}
      aria-expanded={open}
      aria-controls="top-bar-cells"
      aria-label="Menu"
      title={open ? 'Close the menu' : 'Menu: the rest of the top bar'}
      className={`al-cell w-[30px] px-0 ${open ? 'al-cell--on' : ''}`}
      data-testid="menu-toggle"
      data-lead="first"
      {...infoProps(
        'Menu',
        open
          ? 'Closes the menu: the top bar is one row again. A press on the field closes it too.'
          : 'Opens the rest of the top bar under this row. On a screen this small the bar keeps one row, and the cells that do not fit wait here: the tempo, the key, saving, export, the settings and the rest.',
      )}
    >
      <Glyph>
        <path d="M1.5 2H10.5M1.5 5H10.5M1.5 8H10.5" />
      </Glyph>
    </button>
  )
}

interface BrowserCellProps {
  place: BrowserPlace
  /** The browser would be a drawer over the field here, not a pane beside it. */
  narrow: boolean
  onShownChange: (shown: boolean) => void
}

/** Shows the browser and puts it away, as Live's own browser switch does. */
export function BrowserCell({ place, narrow, onShownChange }: BrowserCellProps) {
  const shown = place !== 'hidden'
  return (
    <button
      type="button"
      onClick={() => onShownChange(!shown)}
      aria-pressed={shown}
      aria-label="Browser"
      title={`${shown ? 'Put the browser away' : 'Show the browser'} (${shortcutLabel('view.browser')})`}
      className={`al-cell w-[30px] px-0 ${shown ? 'al-cell--on' : ''}`}
      data-testid="browser-toggle"
      data-browser={place}
      data-lead="first"
      {...infoProps(
        'Browser',
        infoText(
          shown
            ? narrow
              ? 'Closes the browser, which lies over the field here. A press on the field beside it closes it too.'
              : 'Puts the browser away and gives its columns to the field.'
            : narrow
              ? 'Opens the browser over the field: the samples to paint with, and the presets and chains. Pick one, then close it to paint.'
              : 'Shows the browser at the left of the field: the samples to paint with, and the presets and chains.',
          keyLine('view.browser'),
        ),
      )}
    >
      {/* A pane with its left column filled in. */}
      <Glyph>
        <path d="M1 1H11V9H1Z" />
        <path d="M2.5 2.5H4V7.5H2.5Z" fill="currentColor" />
      </Glyph>
    </button>
  )
}

interface BarFoldCellProps {
  open: boolean
  onOpenChange: (open: boolean) => void
  /**
   * Focus mode, where the bar is the mixer brought up under the field: folded
   * it leaves no row behind, and the mixer's key brings it back.
   */
  away?: boolean
  className?: string
}

/** Folds the bottom bar down to one row and opens it again, as Live's detail view switch does. */
export function BarFoldCell({ open, onOpenChange, away = false, className = '' }: BarFoldCellProps) {
  // Away, there is no cell left to open it with: it only ever puts the bar away.
  const puts = away && open
  return (
    <button
      type="button"
      onClick={() => onOpenChange(!open)}
      aria-expanded={open}
      aria-controls="device-body"
      aria-label={puts ? 'Put the mixer away' : open ? 'Fold the bottom bar' : 'Open the bottom bar'}
      title={
        puts
          ? `Put the mixer away (${shortcutLabel('view.mixer')})`
          : `${open ? 'Fold the bottom bar down to one row' : 'Open the bottom bar'} (${shortcutLabel('view.detail')})`
      }
      className={`al-cell w-5 px-0 ${className}`}
      data-testid="bar-fold"
      {...infoProps(
        puts ? 'Put the mixer away' : open ? 'Fold the bottom bar' : 'Open the bottom bar',
        infoText(
          puts
            ? 'Puts the bottom bar away again and gives its rows back to the field: focus mode is as it was. What plays through the bar goes on playing.'
            : open
              ? 'Folds the bottom bar down to one row and gives its rows to the field. What plays through it goes on playing.'
              : 'Opens the bottom bar again: the Mix, or the chain it was showing, at the height it had.',
          keyLine(puts ? 'view.mixer' : 'view.detail'),
        ),
      )}
    >
      <svg viewBox="0 0 10 10" className="size-2" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.3" strokeLinecap="round" strokeLinejoin="round">
        <path d={open ? 'M2.5 3.5L5 6.5L7.5 3.5' : 'M2.5 6.5L5 3.5L7.5 6.5'} />
      </svg>
    </button>
  )
}
