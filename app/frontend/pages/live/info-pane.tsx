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

/** On the pane while its text goes on under its last line. */
export const INFO_MORE_ATTR = 'data-more'

/**
 * The info view, in the bottom left corner: the name of
 * the control under the pointer and a sentence or two on what it does. Every
 * control of the page carries its text (`infoProps`); the kit's knobs, faders
 * and devices bring their own.
 *
 * It keeps its height whatever it says. A text longer than the corner starts
 * at its top, says that it goes on (`data-more`) and scrolls: over its own
 * words the pointer describes nothing else, so they stay to be read. They stay
 * where they were scrolled to while the control's own words change, as those
 * with a figure in them do.
 */
export default function InfoPane({ root, onHide, className = '', style, fillsFoot = false, children }: InfoPaneProps) {
  const pane = useRef<HTMLElement>(null)
  useEffect(() => {
    const own = pane.current
    const text = own?.querySelector<HTMLElement>('.lm-info__text')
    const title = own?.querySelector<HTMLElement>('.lm-info__title')
    if (!own || !text || !title) return undefined
    // The last 8 px are the room under the words: with no more than that out of sight every line shows.
    const look = () => own.toggleAttribute(INFO_MORE_ATTR, text.scrollHeight - text.clientHeight - text.scrollTop > 8)
    let named = title.textContent
    const reworded = () => {
      if (title.textContent !== named) text.scrollTop = 0
      named = title.textContent
      look()
    }
    // The view follows the pointer and the keyboard from the shell: over its words neither gets there.
    const hold = (event: Event) => {
      if (event.target instanceof Element && event.target.closest('.lm-info__title, .lm-info__text')) event.stopPropagation()
    }
    const words = new MutationObserver(reworded)
    words.observe(own, { subtree: true, childList: true, characterData: true })
    const size = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(look)
    size?.observe(text)
    text.addEventListener('scroll', look, { passive: true })
    own.addEventListener('pointerover', hold)
    own.addEventListener('focusin', hold)
    look()
    return () => {
      words.disconnect()
      size?.disconnect()
      text.removeEventListener('scroll', look)
      own.removeEventListener('pointerover', hold)
      own.removeEventListener('focusin', hold)
    }
  }, [])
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
