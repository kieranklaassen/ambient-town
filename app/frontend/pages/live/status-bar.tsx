import type { CSSProperties, ReactNode } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { shortcutLabel } from './keymap'

interface StatusBarProps {
  className?: string
  style?: CSSProperties
  /** Whether the info view shows, in the corner over this bar. */
  infoView: boolean
  onInfoViewChange: (shown: boolean) => void
  /** Opens Find: everything the app does, by a few letters of its name. */
  onFind: () => void
  /** One line on what the tool in hand does, or on the part of a stroke under the pointer. */
  hint: string
  /** The hint is about what the pointer is over: it changes too often to be read out. */
  hintIsHover: boolean
  /** Whether the bottom bar shows the mix; the Mix cell switches it with the chain. */
  mixShown: boolean
  onMixShownChange: (shown: boolean) => void
  /** What else switches what shows round the field (the way into focus mode): it starts the group Mix closes. */
  view?: ReactNode
  /** The readouts and the cells that open a mode or a panel, between the hint and Mix. */
  children: ReactNode
}

/**
 * The row at the foot of the shell, as in Ableton Live: what the page has to
 * say (the hint for the tool in hand), its readouts, and the switches for
 * what shows around the field. Nothing in it sets the piece, so the bars over
 * the field keep to playing and to what is in hand. Its panels open upward
 * (`data-panels="up"`).
 */
export default function StatusBar({
  className = '',
  style,
  infoView,
  onInfoViewChange,
  onFind,
  hint,
  hintIsHover,
  mixShown,
  onMixShownChange,
  view,
  children,
}: StatusBarProps) {
  return (
    <footer
      className={`workstation-region lm-pane al-foot text-[11px] ${className}`}
      style={style}
      data-testid="status-bar"
      data-panels="up"
      data-fill-block-end=""
      {...infoProps(
        'Status bar',
        'At the left, the info view and Find. Then a line on what the tool in hand does. At the right: the load on the computer, the mapping modes, the settings, focus mode and the Mix switch.',
      )}
    >
      <div className="al-bar al-statusbar">
        <button
          type="button"
          onClick={() => onInfoViewChange(!infoView)}
          aria-pressed={infoView}
          className={`al-cell w-10 ${infoView ? 'al-cell--on' : ''}`}
          data-testid="info-toggle"
          {...infoProps(
            'Info',
            infoText(
              infoView
                ? 'Hides the box in the bottom left corner that says what the control under the pointer does. The bottom bar takes its room.'
                : 'Shows a box in the bottom left corner that says what the control under the pointer does, as the Info View of Ableton Live does.',
              keyLine('view.info'),
            ),
          )}
        >
          Info
        </button>
        <button
          type="button"
          onClick={onFind}
          aria-haspopup="dialog"
          title={`Find anything the app does and do it (${shortcutLabel('overlay.palette')})`}
          className="al-cell gap-1.5 px-1.5"
          data-testid="find-toggle"
          {...infoProps(
            'Find',
            infoText(
              'Opens a list of everything the app does. Type a few letters of what you want, and Return does it or says where it is.',
              keyLine('overlay.palette'),
            ),
          )}
        >
          <span>Find</span>
          <span className="font-mono text-[10px] text-al-dim">{shortcutLabel('overlay.palette')}</span>
        </button>
        {/* The hint takes what room is left and gives it up first: with no room for a few words it says nothing. */}
        <p
          className="@container min-w-0 flex-1 text-[10px] leading-5 text-al-muted"
          title={hint}
          aria-live={hintIsHover ? 'off' : 'polite'}
          data-testid="tool-hint"
          {...infoProps(
            'Hint',
            'One line on what the tool in hand does, or on what a press would do to the part of a stroke under the pointer.',
          )}
        >
          <span className="block truncate px-1.5 @max-[79px]:hidden">{hint}</span>
        </p>
        {children}
        {view}
        <button
          type="button"
          aria-pressed={mixShown}
          title={
            mixShown
              ? 'Show the bottom bar as a chain again'
              : 'Show the mix in the bottom bar: a strip for every sound, the keys, the mic and the master'
          }
          onClick={() => onMixShownChange(!mixShown)}
          className={`al-cell ${view ? '' : 'al-gap'} w-10 border-r-0 ${mixShown ? 'al-cell--on' : ''}`}
          data-testid="mixer-toggle"
          {...infoProps(
            'Mix',
            mixShown
              ? 'The bottom bar shows the mix: a strip for every sound, the keys, the mic and the master. Turned off, it shows the chain again.'
              : 'Shows the mix in the bottom bar in place of the chain: a strip for every sound, the keys, the mic and the master.',
          )}
        >
          Mix
        </button>
      </div>
    </footer>
  )
}
