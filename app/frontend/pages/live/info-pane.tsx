import type { CSSProperties, ReactNode, RefObject } from 'react'

import { InfoView, infoProps, infoText, type InfoEntry } from '@kieranklaassen/live-mix/react'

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

/**
 * The info view, in the bottom left corner as in Ableton Live: the name of
 * the control under the pointer and a sentence or two on what it does. Every
 * control of the page carries its text (`infoProps`); the kit's knobs, faders
 * and devices bring their own.
 */
export default function InfoPane({ root, onHide, className = '', style, fillsFoot = false, children }: InfoPaneProps) {
  return (
    <section
      className={`workstation-region lm-pane al-info-pane relative border-t border-r border-al-rule bg-al-panel ${className}`}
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
        className="h-full"
        data-testid="info-view"
        actions={
          <button
            type="button"
            onClick={onHide}
            aria-label="Hide the info view"
            className="al-cell h-full w-5 border-l border-r-0"
            data-testid="info-hide"
            {...infoProps(
              'Hide info',
              infoText(
                'Hides this box and gives its room to the bottom bar. The Info cell shows it again: at the left of the status bar, or in the menu on a small screen.',
                keyLine('view.info'),
              ),
            )}
          >
            ×
          </button>
        }
      />
    </section>
  )
}
