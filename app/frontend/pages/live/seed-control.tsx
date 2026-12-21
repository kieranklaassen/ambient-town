import { useState } from 'react'

import { BarGroup, Figure, infoProps, infoText, Joined, PlainAction } from '@kieranklaassen/live-mix/react'

import { SEED_MAX, SEED_MIN, clampSeed } from '@/audio/passes'
import { keyLine } from './info-keys'
import { NUMBER_DRAG_INFO } from './number-drag'
import { TOOL_RANKS } from './tool-ranks'

interface SeedControlProps {
  /** The piece's seed: what every chance in it is drawn from. */
  seed: number
  onSeedChange: (seed: number) => void
  /** Another seed, picked for you. */
  onNewSeed: () => void
}

/** A die: what New seed throws. */
const DIE = (
  <svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" strokeWidth="1.2" aria-hidden="true">
    <rect x="2.5" y="2.5" width="11" height="11" rx="2.5" />
    <g fill="currentColor" stroke="none">
      <circle cx="5.6" cy="5.6" r="1.05" />
      <circle cx="10.4" cy="5.6" r="1.05" />
      <circle cx="8" cy="8" r="1.05" />
      <circle cx="5.6" cy="10.4" r="1.05" />
      <circle cx="10.4" cy="10.4" r="1.05" />
    </g>
  </svg>
)

/**
 * The piece's seed, in the row over the field, with the die that throws
 * another in the same box: the number everything left to chance
 * is drawn from (which passes a stroke sounds on, how the chords drift). The
 * same seed plays the same way every time; another is another take.
 */
export function SeedControl({ seed, onSeedChange, onNewSeed }: SeedControlProps) {
  // What is being typed, while it is not yet a seed (an empty field, say).
  const [draft, setDraft] = useState<string | null>(null)
  return (
    <BarGroup name="Seed" className="al-piece__seed" data-rank={TOOL_RANKS.seed}>
      <Joined>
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
          aria-label="New seed"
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
          title="New seed: another take of the same piece. Undo brings the last one back"
        />
      </Joined>
    </BarGroup>
  )
}
