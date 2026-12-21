import type { CSSProperties, ReactNode } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { shortcutLabel } from './keymap'

export interface StatusBarProps {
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
  /** The info view, over this bar, says it too: the line is then for a screen reader alone. */
  hintIsSaid?: boolean
  /** What the agent is doing with the words Find handed it (`agent-line.tsx`): while there is such a line it stands where the hint does. */
  agentLine?: ReactNode
  /** Whether the mixer is on screen: the bottom bar open on the mix. The Mix cell shows it, and puts the bar back as it was before. */
  mixShown: boolean
  onMixShownChange: (shown: boolean) => void
  /** Whether the bottom bar shows the perform deck; the Perform cell switches it with what showed before. */
  performShown: boolean
  /** Something is being performed: a sound is out, a dial is off its rest, a scene is in play. */
  performing: boolean
  onPerformShownChange: (shown: boolean) => void
  /** What else switches what shows round the field: the way into focus mode, before Perform and Mix. */
  view?: ReactNode
  /** The cells hold the way to the Mac app (a browser tab, where the site has it to download): the bar's own text names it. */
  macApp?: boolean
  /** The cells hold the computer keyboard's switch, the mapping modes and the load: the bar's own text names them. */
  maps?: boolean
  /** The cells that act on the piece as a whole or open a panel, between the hint and that group. */
  children: ReactNode
}

/**
 * The row at the foot of the shell: what the page has to
 * say (the hint for the tool in hand), undo and redo, and the switches for
 * what shows around the field. The bars over the field keep to playing and
 * to what is in hand. Its panels open upward (`data-panels="up"`).
 */
export default function StatusBar({
  className = '',
  style,
  infoView,
  onInfoViewChange,
  onFind,
  hint,
  hintIsHover,
  hintIsSaid = false,
  agentLine,
  mixShown,
  onMixShownChange,
  performShown,
  performing,
  onPerformShownChange,
  view,
  macApp = false,
  maps = true,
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
        `At the left, the info view and Find. Then a line on what the tool in hand does, or on what the agent is doing with words Find handed it. At the right, in groups: in a piece read by BPM its tempo, time signature and grid; undo and redo; ${maps ? 'the computer keyboard with the Key Map and MIDI Map modes; the load of the audio engine and the settings; ' : 'the settings; '}${macApp ? 'the way to the Mac app; ' : ''}and what shows, which is focus mode, Perform and Mix.`,
      )}
    >
      <div className="al-bar al-statusbar">
        <button
          type="button"
          onClick={() => onInfoViewChange(!infoView)}
          aria-pressed={infoView}
          className={`al-cell ${infoView ? 'al-cell--on' : ''}`}
          data-testid="info-toggle"
          data-view-switch=""
          {...infoProps(
            'Info',
            infoText(
              infoView
                ? 'Hides the box in the bottom left corner that says what the control under the pointer does. The bottom bar takes its room.'
                : 'Shows a box in the bottom left corner that says what the control under the pointer does.',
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
          className="al-cell"
          data-testid="find-toggle"
          {...infoProps(
            'Find',
            infoText(
              'Opens a list of everything the app does. Type a few letters of what you want, and Return does it or says where it is. What has no name there goes to the agent, and this bar says what it did.',
              keyLine('overlay.palette'),
            ),
          )}
        >
          <span>Find</span>
          <span className="al-statusbar__key">{shortcutLabel('overlay.palette')}</span>
        </button>
        {/* The hint takes what room is left and gives it up first: with no room for a few words it says nothing. */}
        {agentLine ?? (
          <p
            className="al-gap @container min-w-0 flex-1"
            title={hint}
            aria-live={hintIsHover ? 'off' : 'polite'}
            data-testid="tool-hint"
            {...infoProps(
              'Hint',
              'One line on what the tool in hand does, or on what a press would do to the part of a stroke under the pointer.',
            )}
          >
            <span className={hintIsSaid ? 'sr-only' : 'block truncate @max-[79px]:hidden'}>{hint}</span>
          </p>
        )}
        {children}
        {view}
        <button
          type="button"
          aria-pressed={performShown}
          title={`${
            performShown
              ? 'Show the bottom bar as it was before'
              : 'Perform the piece: scenes, the sounds that are in, dials and cues in the bottom bar'
          } (${shortcutLabel('view.perform')})`}
          onClick={() => onPerformShownChange(!performShown)}
          className={`al-cell al-gap al-statusbar__perform ${performShown ? 'al-cell--on' : ''}`}
          data-testid="perform-toggle"
          data-view-switch=""
          data-performing={performing ? '' : undefined}
          {...infoProps(
            'Perform',
            infoText(
              performShown
                ? 'The bottom bar shows the perform deck: scenes to go to, the sounds that are in, three dials and the cues. Turned off, it shows the chain or the mix again, and what is being performed goes on.'
                : 'Shows the perform deck in the bottom bar: scenes to go to, the sounds that are in, three dials and the cues. What is played there rides on top of the piece and is not written to it.',
              performing &&
                'The dot says something is being performed now: a sound is out, a dial is off its rest, or a scene is in play. Reset, in the deck, gives the piece back as composed.',
              keyLine('view.perform'),
            ),
          )}
        >
          {performing && <span aria-hidden="true" className="al-perform-dot" />}
          Perform
        </button>
        <button
          type="button"
          aria-pressed={mixShown}
          title={`${
            mixShown
              ? 'Show the bottom bar as it was before'
              : 'Show the mix in the bottom bar: a strip for every sound, the keys, the mic and the master'
          } (${shortcutLabel('view.mixer')})`}
          onClick={() => onMixShownChange(!mixShown)}
          className={`al-cell ${mixShown ? 'al-cell--on' : ''}`}
          data-testid="mixer-toggle"
          data-view-switch=""
          {...infoProps(
            'Mix',
            infoText(
              mixShown
                ? 'The bottom bar shows the mix: a strip for every sound, the keys, the mic and the master. Turned off, the bar is as it was before the mix was asked for: on its chain, on the perform deck or folded. A mix that was there all along is folded away.'
                : 'Shows the mix in the bottom bar, and opens the bar if it is folded: a strip for every sound, the keys, the mic and the master. Pressed again, the bar is as it was before.',
              keyLine('view.mixer'),
            ),
          )}
        >
          Mix
        </button>
      </div>
    </footer>
  )
}
