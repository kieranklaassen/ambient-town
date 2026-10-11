import { useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { SEED_MAX, SEED_MIN, clampSeed } from '@/audio/passes'
import { BarGroup, Figure, PlainAction } from '@/kit'
import { keyLine } from './info-keys'
import { NUMBER_DRAG_INFO } from './number-drag'

interface SeedControlProps {
  /** The piece's seed: what every chance in it is drawn from. */
  seed: number
  onSeedChange: (seed: number) => void
  /** Another seed, picked for you. */
  onNewSeed: () => void
}

/** A die: what New seed throws. */
const DIE = (
  <svg width="12" height="12" viewBox="0 0 12 12" fill="none" stroke="currentColor" strokeWidth="1.1" aria-hidden="true">
    <rect x="1.5" y="1.5" width="9" height="9" rx="1.5" />
    <circle cx="4" cy="4" r="0.6" fill="currentColor" />
    <circle cx="6" cy="6" r="0.6" fill="currentColor" />
    <circle cx="8" cy="8" r="0.6" fill="currentColor" />
  </svg>
)

/**
 * The piece's seed, in the control bar: the number everything left to chance
 * is drawn from (which passes a stroke sounds on, how the chords drift). The
 * same seed plays the same way every time; another is another take.
 */
export function SeedControl({ seed, onSeedChange, onNewSeed }: SeedControlProps) {
  // What is being typed, while it is not yet a seed (an empty field, say).
  const [draft, setDraft] = useState<string | null>(null)
  return (
    <BarGroup ruled name="Seed" className="al-piece__seed">
      <Figure
        chars={4}
        title={`The seed of this piece, ${SEED_MIN} to ${SEED_MAX}: what everything left to chance is drawn from. One seed always plays the same passes; another is another take of the same piece. Saved with the piece.`}
      >
        <input
          type="number"
          min={SEED_MIN}
          max={SEED_MAX}
          step={1}
          value={draft ?? String(seed)}
          onChange={(event) => {
            const typed = event.target.valueAsNumber
            const whole = Number.isFinite(typed) && clampSeed(typed) === typed
            setDraft(whole ? null : event.target.value)
            if (whole) onSeedChange(typed)
          }}
          onBlur={() => setDraft(null)}
          className="al-field"
          aria-label="Seed"
          data-testid="seed-field"
          {...infoProps(
            'Seed',
            `The number everything left to chance is drawn from: which passes a stroke sounds on, and how the chords drift. One seed always plays the same way; another is another take of the same piece. ${SEED_MIN} to ${SEED_MAX}, saved with the piece. ${NUMBER_DRAG_INFO}`,
          )}
        />
      </Figure>
      <PlainAction
        icon={DIE}
        onClick={() => {
          setDraft(null)
          onNewSeed()
        }}
        data-testid="seed-new"
        {...infoProps(
          'New seed',
          infoText(
            'Picks another seed for you: another take of the same piece, with other passes sat out and another drift.',
            `Undo brings the last one back. ${keyLine('history.undo')}`,
          ),
        )}
        title="Another seed: another take of the same piece. Undo brings the last one back"
      >
        New seed
      </PlainAction>
    </BarGroup>
  )
}
