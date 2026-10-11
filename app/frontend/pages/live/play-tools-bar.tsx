import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { Dropdown, Group, Pill, PlainAction, Tick } from '@/kit'

import { NOTE_NAMES, SCALES, type ScaleId, type ScaleLock } from '@/audio/play-tools'

/** The playing tools' state, as the page holds it and the strip's Play block shows it. */
export interface PlayTools {
  latch: boolean
  onLatchChange: (on: boolean) => void
  scaleOn: boolean
  onScaleOnChange: (on: boolean) => void
  /** The instrument is a kit: its keys are drums and not pitches, so the lock leaves them alone while it is on. */
  unlocked?: boolean
  /** Kept while the lock is off: the generated chords are in this key either way. */
  scale: ScaleLock
  onScaleChange: (scale: ScaleLock) => void
  /** The notes the latch is holding. */
  latched: readonly number[]
  /** The computer's keys play notes; off, its letters are shortcuts, as in Live. Its switch is in the top bar. */
  computerKeys: boolean
  /** The notes Play this suggests, while it is shown: each one's key is marked on the keyboard. */
  shown?: readonly number[]
}

/** What plays the Keys now, as the Play block names it, and the way to the sheet where each is set up. */
export interface PlayedFrom {
  /** A MIDI keyboard or controller is connected and listened to. */
  midi: boolean
  /** A Push is connected; undefined where the page has none to offer. */
  push?: boolean
  /** The sheet is open. */
  open: boolean
  onSetUp: () => void
}

const GEAR = (
  <svg width="11" height="11" viewBox="0 0 11 11" fill="none" stroke="currentColor" strokeWidth="1.1" strokeLinecap="round" aria-hidden="true">
    <circle cx="5.5" cy="5.5" r="1.7" />
    <path d="M5.5 1V2.4M5.5 8.6V10M1 5.5H2.4M8.6 5.5H10M2.3 2.3L3.3 3.3M7.7 7.7L8.7 8.7M8.7 2.3L7.7 3.3M3.3 7.7L2.3 8.7" />
  </svg>
)

/**
 * The step between the note sources and the instrument, in three named groups: the key and scale,
 * the latch and the scale lock, and what plays the Keys now, with the way to the sheet where the
 * computer's keys, MIDI and a Push are set up. The Scale tick locks the keys and MIDI to the key;
 * the generated chords are always in it.
 */
export default function PlayToolsBar({
  latch,
  onLatchChange,
  scaleOn,
  onScaleOnChange,
  unlocked,
  scale,
  onScaleChange,
  computerKeys,
  from,
}: PlayTools & { from?: PlayedFrom }) {
  return (
    <div className="al-play-room">
    <div className="al-play" data-testid="play-tools">
      <Group name="Key" className="al-play__group">
        <div className="al-play__line">
          <Dropdown
            label="Key"
            title="Key of the scale lock and of the chords"
            value={scale.root}
            onChange={(event) => onScaleChange({ ...scale, root: Number(event.target.value) })}
            className="al-play__key"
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
          </Dropdown>
          <Dropdown
            label="Scale"
            title="Scale of the scale lock and of the chords"
            value={scale.scale}
            onChange={(event) => onScaleChange({ ...scale, scale: event.target.value as ScaleId })}
            className="al-play__scale"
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
          </Dropdown>
        </div>
      </Group>
      <Group name="While you play" className="al-play__group">
        <div className="al-play__line">
          <Tick
            on={latch}
            onChange={onLatchChange}
            title="Hold notes until they are pressed again"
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
          </Tick>
          <Tick
            on={scaleOn}
            onChange={onScaleOnChange}
            title="Snap the keys and MIDI to a key and scale"
            data-testid="scale-toggle"
            {...infoProps(
              'Scale lock',
              scaleOn && unlocked
                ? 'On, and left alone by this instrument: its keys are drums, not notes, so every key plays its own. An instrument with notes plays only those of the key and scale above.'
                : scaleOn
                  ? 'On: the keys, MIDI and a Push play only notes of the key and scale above. A key outside the scale plays its nearest note in it, and is dimmed on the keyboard. Off, every key plays its own note.'
                  : 'Snaps what the keys, MIDI and a Push play to the key and scale above: a key outside the scale plays its nearest note in it. The chords are in that key whether the lock is on or off.',
            )}
          >
            Keep to the scale
          </Tick>
        </div>
      </Group>
      {from && (
        <Group name="Played from" className="al-play__group al-play__from">
          <div className="al-play__line al-play__line--wrap" data-testid="played-from">
            <Pill
              on={computerKeys}
              data-testid="played-from-keys"
              {...infoProps(
                'Computer keys',
                computerKeys
                  ? 'Lit: the letters of the computer keyboard play notes now. Their switch is in the top bar, and the keys are drawn in the sheet behind Set up inputs.'
                  : 'Not lit: the letters of the computer keyboard are shortcuts now, not notes. Their switch is in the top bar.',
              )}
            >
              Computer keys
            </Pill>
            <Pill
              on={from.midi}
              data-testid="played-from-midi"
              {...infoProps(
                'MIDI',
                from.midi
                  ? 'Lit: a MIDI keyboard or controller is connected and plays the instrument.'
                  : 'Not lit: no MIDI keyboard plays yet. Set up inputs opens the sheet where MIDI is connected.',
              )}
            >
              MIDI
            </Pill>
            {from.push !== undefined && (
              <Pill
                on={from.push}
                data-testid="played-from-push"
                {...infoProps(
                  'Push',
                  from.push
                    ? 'Lit: a Push is connected, and its pads play the instrument or pick the chords.'
                    : 'Not lit: no Push is connected. Set up inputs opens the sheet where one is.',
                )}
              >
                Push
              </Pill>
            )}
          </div>
          <PlainAction
            icon={GEAR}
            onClick={from.onSetUp}
            aria-haspopup="dialog"
            aria-expanded={from.open}
            className="self-start"
            data-testid="inputs-open"
            {...infoProps(
              'Set up inputs',
              'Opens the sheet of what plays the Keys: the keys to press with the pointer or the computer keyboard, MIDI keyboards with their Map, and a Push. They go on playing with the sheet closed.',
            )}
          >
            Set up inputs
          </PlainAction>
        </Group>
      )}
    </div>
    </div>
  )
}
