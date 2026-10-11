import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { Choice, MainAction, Row, Says, Well } from '@/kit'

import { GUIDE_HI_KEY, GUIDE_LO_KEY, LAYER_GAP_DB, ROUND_ROBIN_MAX, type PlayedAgain } from '@/audio/instrument-zones'
import { INSTRUMENT_NAME_MAX, budgetLine, keyName } from '@/audio/made-instruments'
import RecordNote from './record-mode-note'
import { WAY_ICONS, type WayState } from './record-way'
import type { LastNote, SampledKey } from './use-sample-instrument'

/** Instrument, as the page holds it and the panel shows it. */
export interface InstrumentTools {
  /** The live input is being listened to for notes. */
  recording: boolean
  /** The input is being opened, or the instrument is being made. */
  busy: boolean
  /** What a key played again does. */
  again: PlayedAgain
  /** The name the instrument will have; empty for a free one. */
  name: string
  /** The keys sampled so far, lowest first, each with how far it reaches. */
  keys: readonly SampledKey[]
  /** The last note caught. */
  last: LastNote | null
  /** The key Next key asked for; null when none is asked for. */
  asked: number | null
  usedBytes: number
  budgetBytes: number
  /** Sounds that had no pitch and were let go. */
  skipped: number
  note: string | null
  onRecord: () => void
  onStop: () => void
  onAgainChange: (again: PlayedAgain) => void
  onNameChange: (name: string) => void
  onNext: () => void
  onDropLast: () => void
  onNoteDismiss: () => void
}

/** The keys the strip draws: C1 to C7. */
export const STRIP_LO_KEY = 24
export const STRIP_HI_KEY = 96
const BLACK = [1, 3, 6, 8, 10]

/**
 * The keyboard, C1 to C7: the keys that were sampled are lit, and under them
 * a band for each shows how far it reaches toward its neighbours. The key
 * that was asked for is ringed.
 */
export function KeyStrip({ keys, asked }: { keys: readonly SampledKey[]; asked: number | null }) {
  const count = STRIP_HI_KEY - STRIP_LO_KEY + 1
  const x = (key: number) => Math.max(0, Math.min(count, key - STRIP_LO_KEY))
  const strip: number[] = []
  for (let key = STRIP_LO_KEY; key <= STRIP_HI_KEY; key += 1) strip.push(key)
  return (
    <svg viewBox={`0 0 ${count} 20`} preserveAspectRatio="none" className="absolute inset-0 size-full" aria-hidden="true" data-testid="instrument-strip-keys">
      {strip.map((key) => (
        <rect key={key} x={key - STRIP_LO_KEY + 0.08} y={0} width={0.84} height={12} fill={BLACK.includes(key % 12) ? 'var(--color-al-border)' : 'var(--color-al-raised)'} />
      ))}
      {keys.map((one, index) => (
        <rect
          key={`reach-${one.key}`}
          x={x(one.lo)}
          y={14}
          width={Math.max(0, x(one.hi + 1) - x(one.lo))}
          height={6}
          fill="var(--lm-accent)"
          opacity={index % 2 === 0 ? 0.55 : 0.3}
          data-testid="instrument-reach"
          data-key={one.key}
          data-lo={one.lo}
          data-hi={one.hi}
        />
      ))}
      {keys
        .filter((one) => one.key >= STRIP_LO_KEY && one.key <= STRIP_HI_KEY)
        .map((one) => (
          <rect key={`key-${one.key}`} x={one.key - STRIP_LO_KEY} y={0} width={1} height={14} fill="var(--lm-accent)" data-testid="instrument-key" data-key={one.key} data-takes={one.takes} />
        ))}
      {asked !== null && asked >= STRIP_LO_KEY && asked <= STRIP_HI_KEY && (
        <rect x={asked - STRIP_LO_KEY} y={0.5} width={1} height={13} fill="none" stroke="var(--color-al-text)" strokeWidth={1} vectorEffect="non-scaling-stroke" data-testid="instrument-asked" data-key={asked} />
      )}
    </svg>
  )
}

const cents = (value: number) => (value === 0 ? 'in tune' : `${value > 0 ? '+' : '−'}${Math.abs(value)} cents`)

/** What a key played again does: the two choices, with what each says. */
const AGAIN = [
  ['replace', 'Replace', `A key played again takes the place of what it had: play a note over until it is right. Two takes of one key more than ${LAYER_GAP_DB} dB apart are still kept both, as a soft and a loud layer.`],
  ['round-robin', 'Take turns', `A key played again is kept beside what it had, and the takes take turns each time the key is played: up to ${ROUND_ROBIN_MAX} of them. Two takes more than ${LAYER_GAP_DB} dB apart are a soft and a loud layer instead.`],
] as const

/** What Instrument is doing now: at the head of its controls, and on its row in the list. */
export function instrumentState(instrument: InstrumentTools): WayState {
  const { recording, busy, keys } = instrument
  const caught = `${keys.length} ${keys.length === 1 ? 'key' : 'keys'} caught`
  return {
    text: busy ? 'Wait' : recording ? (keys.length > 0 ? `Listening · ${caught}` : 'Listening') : keys.length > 0 ? caught : 'Nothing caught',
    lit: recording,
    title: 'Instrument, now',
    info: recording
      ? 'The live input is listened to for notes: each one played is caught, named for its key and laid over the keyboard. Stop makes the instrument.'
      : keys.length > 0
        ? 'Not listening. The keys caught last are still on the keyboard below.'
        : 'Not listening, and no note has been caught.',
  }
}

/**
 * Instrument, in the Record panel: what it does in a sentence, Record with
 * what was last caught beside it, what a key played again does, the press
 * that asks for a key and the instrument's name as rows, and the keyboard
 * with what is sampled.
 */
export default function InstrumentBody({ enabled, instrument }: { enabled: boolean; instrument: InstrumentTools }) {
  const { recording, busy, again, name, keys, last, asked, usedBytes, budgetBytes, skipped, note, onRecord, onStop, onAgainChange, onNameChange, onNext, onDropLast, onNoteDismiss } = instrument
  const takes = keys.reduce((sum, one) => sum + one.takes, 0)
  const status = last ? `${last.name} ${cents(last.cents)}` : recording ? 'Play a note' : keys.length > 0 ? 'Stopped' : 'Nothing caught'
  return (
    <div className="al-way">
      <Says>Play the notes of an instrument one at a time into the live input. Each is caught and laid over the keyboard, and Stop makes an instrument of them under the keys.</Says>
      <div className="al-way__acts">
        <MainAction
          icon={recording ? WAY_ICONS.stop : WAY_ICONS.record}
          tone={recording ? 'line' : 'fill'}
          aria-pressed={recording}
          disabled={!enabled || busy}
          title={recording ? 'Stop: make an instrument of the notes caught, and put it under the keys' : 'Record: play notes into the live input, one at a time'}
          onClick={recording ? onStop : onRecord}
          data-testid="instrument-record"
          {...infoProps(
            recording ? 'Stop' : 'Record',
            !enabled
              ? 'Waits for the audio engine: until it runs there is nothing to listen with.'
              : recording
                ? infoText(
                    'Stops listening and makes an instrument of the notes caught: it is named, put in your instruments at the head of the browser\'s Presets, and put under the keys. Its sounds are one recording under Takes.',
                    keys.length === 0 && 'Nothing has been caught yet, so there would be nothing to make.',
                  )
                : infoText(
                    'Listens to the live input for notes, and opens it if it is off: the browser may ask for the microphone. Play your instrument one note at a time, in any order; each note is caught, named for its key and laid over the keyboard.',
                    'A note begins when it rises out of the room and ends when it has died away or the next begins. A sound without a steady pitch is let go.',
                    keys.length > 0 && 'What was caught before is let go when a new recording starts.',
                  ),
          )}
        >
          {busy ? 'Wait' : recording ? 'Stop and make it' : 'Record notes'}
        </MainAction>
        <span
          className="al-way__now"
          role="status"
          data-testid="instrument-status"
          {...infoProps(
            'The last note',
            last
              ? `The last note caught was ${last.name}, ${cents(last.cents)}, ${last.durationSec.toFixed(1)} s long and ${Math.round(last.levelDb)} dB at its loudest. A note that is off its key is tuned to it. ${keys.length} ${keys.length === 1 ? 'key is' : 'keys are'} sampled, in ${takes} ${takes === 1 ? 'take' : 'takes'}.`
              : 'The note that was last caught is named here, with how far off its key it was.',
          )}
        >
          <span className="min-w-0 truncate">{status}</span>
          {keys.length > 0 && <span className="shrink-0 text-al-dim">{keys.length} {keys.length === 1 ? 'key' : 'keys'}</span>}
        </span>
        <MainAction
          tone="plain"
          disabled={!last}
          title="Let the last note go"
          onClick={onDropLast}
          data-testid="instrument-drop-last"
          {...infoProps('Let the last note go', last ? `Lets ${last.name}, the note caught last, go: a wrong note, or a noise taken for one. Pressed again, the one before it goes.` : 'Waits for a note to have been caught.')}
        >
          Let it go
        </MainAction>
      </div>
      <div className="al-way__rows">
        <Row name="Again" hint={again === 'replace' ? 'A key played again takes its place' : 'Takes of one key take turns'}>
          <Choice
            label="A key played again"
            value={again}
            onChange={onAgainChange}
            options={AGAIN.map(([value, label, said]) => ({
              value,
              label,
              props: { 'data-testid': `instrument-again-${value}`, ...infoProps(`Played again: ${label.toLowerCase()}`, said) },
            }))}
          />
        </Row>
        <Row name="Next" hint={asked !== null ? 'It is ringed on the keyboard' : 'Rings the key most worth playing'}>
          <MainAction
            small
            tone={asked !== null ? 'line' : 'plain'}
            disabled={!enabled}
            title="Ring the key that would be the most use to play next"
            onClick={onNext}
            data-testid="instrument-next"
            {...infoProps(
              'Next key',
              !enabled
                ? 'Waits for the audio engine.'
                : infoText(
                    asked !== null ? `${keyName(asked)} was asked for, and is ringed on the keyboard. A press rings it again.` : 'Names the key that would be the most use to play next, rings it, and marks it on the keyboard. Nothing is asked for unless this is pressed: any note in any order is taken.',
                    `Octaves of the first note come first, then its fifths, then the middle of the widest gap, between ${keyName(GUIDE_LO_KEY)} and ${keyName(GUIDE_HI_KEY)}. While it rings, the input is passed over, so the ring is not taken for a note.`,
                  ),
            )}
          >
            {asked !== null ? `Play ${keyName(asked)}` : 'Next key'}
          </MainAction>
        </Row>
        <Row name="Name">
          <input
            value={name}
            maxLength={INSTRUMENT_NAME_MAX}
            placeholder="Instrument"
            onChange={(event) => onNameChange(event.target.value)}
            className="al-field al-way__text"
            aria-label="Name of the instrument"
            data-testid="instrument-name"
            {...infoProps('Name', 'What the instrument will be called when Stop makes it. Left empty it is called Instrument, with a number if that is taken. It can be renamed afterwards on its row in the browser.')}
          />
          <span
            className="al-way__read"
            data-testid="instrument-memory"
            {...infoProps(
              'Sample memory',
              infoText(
                `The notes caught take ${budgetLine(usedBytes, budgetBytes)} of the sample memory the Zone Sampler has. When it is full, no more notes are taken.`,
                skipped > 0 && `${skipped} ${skipped === 1 ? 'sound' : 'sounds'} without a steady pitch ${skipped === 1 ? 'was' : 'were'} let go: a knock, a breath, two notes at once.`,
              ),
            )}
          >
            {budgetLine(usedBytes, budgetBytes)}
          </span>
        </Row>
      </div>
      <Well
        className="al-way__well al-way__keys"
        caption={keys.length === 0 ? `The keys you catch light up here, ${keyName(STRIP_LO_KEY)} to ${keyName(STRIP_HI_KEY)}.` : undefined}
        role="img"
        aria-label={keys.length === 0 ? 'The keyboard: no key is sampled' : `The keyboard: sampled ${keys.map((one) => one.name).join(', ')}`}
        data-testid="instrument-strip"
        {...infoProps(
          'The keyboard',
          infoText(
            `${keyName(STRIP_LO_KEY)} to ${keyName(STRIP_HI_KEY)}, low on the left. A lit key was sampled; the band under the keys shows how far each one reaches, halfway to its neighbours, and the lowest and highest to the ends, so every key plays.`,
            keys.length > 0 ? `Sampled: ${keys.map((one) => (one.takes > 1 ? `${one.name} (${one.takes} takes)` : one.name)).join(', ')}.` : 'Nothing is sampled yet.',
            asked !== null && `${keyName(asked)} is ringed: it was asked for.`,
          ),
        )}
      >
        <KeyStrip keys={keys} asked={asked} />
      </Well>
      <RecordNote note={note} testId="instrument-note" closes="Shuts this note and shows the controls it stands over again." onDismiss={onNoteDismiss} />
    </div>
  )
}
