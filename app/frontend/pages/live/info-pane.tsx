import { useEffect, useRef, type CSSProperties, type ReactNode, type RefObject } from 'react'

import { InfoView, infoProps, infoText, type InfoEntry } from '@kieranklaassen/live-mix/react'

import { CrossMark } from './browser-list'
import { keyLine } from './info-keys'

interface InfoPaneProps {
  /** The shell: everything inside it is described. */
  root: RefObject<HTMLElement | null>
  onHide: () => void
  className?: string
  style?: CSSProperties
  /** In its corner it runs on to the foot of the page; as a strip above the bottom bar it ends on its last row. */
  fillsFoot?: boolean
  /** The divider on its top edge. */
  children?: ReactNode
}

/** What the box says about itself, and while the pointer is over nothing that has an entry. */
export const INFO_ABOUT: InfoEntry = {
  title: 'Info',
  text: infoText(
    'Point at a button, a knob or anything on the field, and this box says what it is and what it does.',
    'The Info cell hides the box and shows it again: at the left of the status bar, or in the menu on a small screen.',
    keyLine('view.info'),
  ),
}

/** How far over the pane above it a long text may run, in px: over the foot of the browser, whole, and none of its rows. The stylesheet holds it there (`.al-info-pane`). */
export const INFO_GROWS = 140

/** On the pane while what is described stands where the text would run to: the view then keeps to its own rows. */
export const INFO_NEAR_ATTR = 'data-near'

type Box = Pick<DOMRect, 'left' | 'right' | 'top' | 'bottom'>

/** Whether a control lies, in part or whole, where the info view at `pane` runs to when its text is long. */
export function underInfo(control: Box, pane: Box): boolean {
  return control.bottom > pane.top - INFO_GROWS && control.top < pane.top && control.right > pane.left && control.left < pane.right
}

/**
 * The info view, in the bottom left corner: the name of
 * the control under the pointer and a sentence or two on what it does. Every
 * control of the page carries its text (`infoProps`); the kit's knobs, faders
 * and devices bring their own.
 *
 * A text of more lines than the corner has runs up over the foot of the pane
 * above it, and back when another is shown. It never covers what it is
 * about: over a control that stands there it keeps to its own rows.
 */
export default function InfoPane({ root, onHide, className = '', style, fillsFoot = false, children }: InfoPaneProps) {
  const pane = useRef<HTMLElement>(null)
  useEffect(() => {
    const shell = root.current
    if (!shell) return undefined
    const look = ({ target }: Event) => {
      const own = pane.current
      if (!own || !(target instanceof Element) || own.contains(target)) return
      const control = target.closest('[data-lm-info]') ?? target
      own.toggleAttribute(INFO_NEAR_ATTR, underInfo(control.getBoundingClientRect(), own.getBoundingClientRect()))
    }
    shell.addEventListener('pointerover', look)
    shell.addEventListener('focusin', look)
    return () => {
      shell.removeEventListener('pointerover', look)
      shell.removeEventListener('focusin', look)
    }
  }, [root])
  return (
    <section
      ref={pane}
      className={`workstation-region lm-pane al-info-pane relative ${className}`}
      style={style}
      data-testid="info-pane"
      data-fill-block-end={fillsFoot ? '' : undefined}
      aria-label="Info view"
      {...infoProps(INFO_ABOUT.title, INFO_ABOUT.text)}
    >
      {children}
      <InfoView
        root={root}
        idle={INFO_ABOUT}
        data-testid="info-view"
        actions={
          <button
            type="button"
            onClick={onHide}
            aria-label="Hide the info view"
            className="al-cell"
            data-testid="info-hide"
            {...infoProps(
              'Hide info',
              infoText(
                'Hides this box and gives its room to the bottom bar. The Info cell shows it again: at the left of the status bar, or in the menu on a small screen.',
                keyLine('view.info'),
              ),
            )}
          >
            <CrossMark />
          </button>
        }
      />
    </section>
  )
}
