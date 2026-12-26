// The tuning of one thing alone, where that thing is: under the presets in
// the Instrument block for the Keys, and a narrow block of its own at the
// head of a painted sound's chain (docs/tuning.md). Both open the list of
// tunings the piece's opens, with As the piece on top.

import { infoProps } from '@kieranklaassen/live-mix/react'

import TuningPicker, { type TuningChoice } from './tuning-picker'
import { TuningMark } from './tuning-picture'
import { tunesNote } from './tuning-info'

/** The tuning something is in: its own, the one it was made in, or the piece's. */
const inNow = ({ picked, madeIn, piece }: TuningChoice) => picked?.tuning ?? madeIn ?? piece.tuning

/**
 * The cell with its name over it, and a quiet line where the tuning does not
 * reach the notes in full. Drums and what has no notes have no tuning to choose.
 */
export function OwnTuning({ choice, testId }: { choice: TuningChoice; testId: string }) {
  const tunes = choice.tunes ?? 'notes'
  if (tunes === 'drums' || tunes === 'none') return null
  const note = tunesNote(tunes, choice.of ?? 'It')
  return (
    <div className="al-own-tuning">
      <span className="al-own-tuning__name" aria-hidden="true">
        Tuning
      </span>
      <TuningPicker {...choice} className="al-own-tuning__cell" testId={testId} />
      {/* In Equal every note is on its key, and there is nothing to say. */}
      {note && inNow(choice) !== 'equal' && (
        <p
          className="al-own-tuning__note"
          data-testid={`${testId}-note`}
          {...infoProps('Whole keys', `${note} So a tuning is heard on it only where it moves a note to another key, and a chord lies as it does in Equal.`)}
        >
          Plays whole keys
        </p>
      )}
    </div>
  )
}

/** The block of a painted sound that plays notes, before its effects. */
export default function TuningBlock({ choice }: { choice: TuningChoice }) {
  if (choice.tunes === 'drums' || choice.tunes === 'none') return null
  const tuning = inNow(choice)
  return (
    <section
      className="lm-device al-tuning-block shrink-0"
      aria-label="Tuning"
      data-testid="device-tuning"
      {...infoProps(
        'Tuning',
        `Which tuning the notes of ${choice.of ?? 'the sound'} are in: the piece’s, or one of its own. Every stroke of it is rendered again in the one chosen, and its variants and the ways it is played go along.`,
      )}
    >
      <h3 className="al-inst__head">Tuning</h3>
      <OwnTuning choice={choice} testId="sound-tuning" />
      {tuning !== 'equal' && <TuningMark tuning={tuning} className="al-tuning-block__mark" />}
    </section>
  )
}
