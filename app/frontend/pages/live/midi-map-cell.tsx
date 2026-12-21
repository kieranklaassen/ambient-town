import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { shortcutLabel } from './keymap'

/** The way into MIDI Map mode from the MIDI block, and how much is mapped. */
export interface MidiMapLink {
  /** How many controls have a controller. */
  count: number
  /** MIDI Map mode is on. */
  on: boolean
  onToggle: () => void
}

/**
 * Where the MIDI block used to hold a table of its own: one line that opens
 * MIDI Map mode, in which any control on the page is clicked and then learned.
 */
export default function MidiMapCell({ count, on, onToggle }: MidiMapLink) {
  return (
    <button
      type="button"
      onClick={onToggle}
      aria-pressed={on}
      title={`MIDI Map: click any control on the page, then move a knob or hit a pad to give it that (${shortcutLabel('view.midiMap')})`}
      className={`lm-button lm-button--accent h-4 self-start ${on ? 'lm-button--on' : ''}`}
      data-testid="midi-map"
      data-mappings={count}
      data-map-skip=""
      {...infoProps(
        'MIDI Map',
        infoText(
          on
            ? 'MIDI Map is on: click a marked control or a marker, then move a knob or fader or hit a pad to give it that. Press again to leave.'
            : `Turns MIDI Map on: every control that can be given a knob, fader or pad is marked, and a click picks one to learn. ${count === 0 ? 'Nothing is mapped yet.' : `${count} mapped now.`}`,
          keyLine('view.midiMap'),
        ),
      )}
    >
      Map{count > 0 ? ` · ${count}` : ''}
    </button>
  )
}
