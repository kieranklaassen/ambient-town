import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { NOTE_NAMES, SCALES, type ScaleId, type ScaleLock } from '@/audio/play-tools'

import { keyLine } from './info-keys'
import { shortcutLabel } from './keymap'

/** The playing tools' state, as the page holds it and the strip's Play block shows it. */
export interface PlayTools {
  latch: boolean
  onLatchChange: (on: boolean) => void
  scaleOn: boolean
  onScaleOnChange: (on: boolean) => void
  /** Kept while the lock is off: the generated chords are in this key either way. */
  scale: ScaleLock
  onScaleChange: (scale: ScaleLock) => void
  /** The notes the latch is holding. */
  latched: readonly number[]
  /** The computer's keys play notes; off, its letters are shortcuts, as in Live. */
  computerKeys: boolean
  onComputerKeysChange: (on: boolean) => void
}

const ROW = 'al-bar flex h-5 shrink-0 items-stretch border-b border-al-border'

/**
 * The step between the note sources and the instrument: the latch, and the
 * key and scale, a row each. The Scale button locks the keys and MIDI to it;
 * the generated chords are always in it.
 */
export default function PlayToolsBar({
  latch,
  onLatchChange,
  scaleOn,
  onScaleOnChange,
  scale,
  onScaleChange,
  computerKeys,
  onComputerKeysChange,
}: PlayTools) {
  return (
    <div className="flex h-full flex-col overflow-y-auto text-[11px]" data-testid="play-tools">
      <div className={ROW}>
        <button
          type="button"
          aria-pressed={latch}
          title="Hold notes until they are pressed again"
          onClick={() => onLatchChange(!latch)}
          className={`al-cell min-w-0 flex-1 ${latch ? 'al-cell--on' : ''}`}
          data-testid="latch-toggle"
          {...infoProps(
            'Latch',
            infoText(
              latch
                ? 'On: a note played on the keys, MIDI or a Push goes on sounding until its key is pressed again. Turning the latch off lets go of everything it holds.'
                : 'Keeps a note sounding after its key is let go, until the same key is pressed again: a way to lay a drone under the field. It holds what the keys, MIDI and a Push play, not the chords.',
              'Notes the latch holds are part of an export.',
            ),
          )}
        >
          Latch
        </button>
        <button
          type="button"
          aria-pressed={scaleOn}
          title="Snap the keys and MIDI to a key and scale"
          onClick={() => onScaleOnChange(!scaleOn)}
          className={`al-cell min-w-0 flex-1 border-r-0 ${scaleOn ? 'al-cell--on' : ''}`}
          data-testid="scale-toggle"
          {...infoProps(
            'Scale lock',
            scaleOn
              ? 'On: the keys, MIDI and a Push play only notes of the key and scale below. A key outside the scale plays its nearest note in it, and is dimmed on the keyboard. Off, every key plays its own note.'
              : 'Snaps what the keys, MIDI and a Push play to the key and scale below: a key outside the scale plays its nearest note in it. The chords are in that key whether the lock is on or off.',
          )}
        >
          Scale
        </button>
      </div>
      <div className={ROW}>
        <button
          type="button"
          aria-pressed={computerKeys}
          title={
            computerKeys
              ? `The computer keyboard plays notes: A to L and the row above, Z and X for the octave (${shortcutLabel('keyboard.toggle')}). Off, those letters are shortcuts.`
              : `The computer keyboard is off: A is the automate tool, S solos the picked sound, W shows the whole loop (${shortcutLabel('keyboard.toggle')}). On, the letters play notes.`
          }
          onClick={() => onComputerKeysChange(!computerKeys)}
          className={`al-cell min-w-0 flex-1 border-r-0 ${computerKeys ? 'al-cell--on' : ''}`}
          data-testid="computer-keys-toggle"
          {...infoProps(
            'Computer keys',
            infoText(
              computerKeys
                ? 'On: the letters A to L and the row above them play the instrument, and Z and X move the octave. Turn it off and those letters are shortcuts: A the automate tool, S solo, W the whole loop.'
                : 'Off: the letters are shortcuts (A the automate tool, S solo, W the whole loop) and play no notes. Turn it on to play the instrument from the computer keyboard, as in Ableton Live.',
              keyLine('keyboard.toggle'),
            ),
          )}
        >
          Computer keys
        </button>
      </div>
      <div className={ROW}>
        <select
          aria-label="Key"
          title="Key of the scale lock and of the chords"
          value={scale.root}
          onChange={(event) => onScaleChange({ ...scale, root: Number(event.target.value) })}
          className="al-field"
          data-testid="scale-root"
          {...infoProps(
            'Key',
            'The note the scale starts on. The scale lock snaps to this key and the chords are built in it. It is saved with the arrangement, and a change is one undo step.',
          )}
        >
          {NOTE_NAMES.map((name, root) => (
            <option key={name} value={root}>
              {name}
            </option>
          ))}
        </select>
      </div>
      <div className={ROW}>
        <select
          aria-label="Scale"
          title="Scale of the scale lock and of the chords"
          value={scale.scale}
          onChange={(event) => onScaleChange({ ...scale, scale: event.target.value as ScaleId })}
          className="al-field"
          data-testid="scale-name"
          {...infoProps(
            'Scale',
            'Which notes belong to the key: the ones the scale lock lets through and the chords are made of. A five-note scale gives the chords the seven-note scale it is cut from.',
          )}
        >
          {SCALES.map(({ id, label }) => (
            <option key={id} value={id}>
              {label}
            </option>
          ))}
        </select>
      </div>
    </div>
  )
}
