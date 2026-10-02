import { useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { MAX_EXPORT_PASSES, SEED_MAX, SEED_MIN, clampExportPasses, clampSeed } from '@/audio/passes'
import { keyLine } from './info-keys'
import { LOOP_LENGTH_SEC } from './timeline-model'

interface SeedControlProps {
  /** The piece's seed: what every chance in it is drawn from. */
  seed: number
  onSeedChange: (seed: number) => void
  /** Another seed, picked for you. */
  onNewSeed: () => void
}

/**
 * Under this width the header keeps the fields and drops the words beside them, so nothing is pushed off its end.
 * Narrower still, Reseed goes too: the field and undo are left.
 */
const NARROW_HIDDEN = 'max-[1269px]:hidden'

// No spinner, as the toolbar's number fields have none: it would take half the cell. The arrow keys still step.
const NUMBER_FIELD =
  'al-field [appearance:textfield] px-1 font-mono text-[10px] tabular-nums [&::-webkit-inner-spin-button]:appearance-none'

/**
 * The piece's seed, in the control bar: the number everything left to chance
 * is drawn from (which passes a stroke sounds on, how the chords drift). The
 * same seed plays the same way every time; another is another take.
 */
export function SeedControl({ seed, onSeedChange, onNewSeed }: SeedControlProps) {
  // What is being typed, while it is not yet a seed (an empty field, say).
  const [draft, setDraft] = useState<string | null>(null)
  return (
    <div className="flex items-stretch border-l border-al-border" role="group" aria-label="Seed">
      <label
        className="flex shrink-0 items-center pl-1.5 text-[10px] text-al-muted"
        title={`The seed of this piece, ${SEED_MIN} to ${SEED_MAX}: what everything left to chance is drawn from. One seed always plays the same passes; another is another take of the same piece. Saved with the piece.`}
      >
        <span className={`pr-1 whitespace-nowrap ${NARROW_HIDDEN}`}>Seed</span>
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
          className={`${NUMBER_FIELD} w-9`}
          aria-label="Seed"
          data-testid="seed-field"
          {...infoProps(
            'Seed',
            `The number everything left to chance is drawn from: which passes a stroke sounds on, and how the chords drift. One seed always plays the same way; another is another take of the same piece. ${SEED_MIN} to ${SEED_MAX}, saved with the piece.`,
          )}
        />
      </label>
      <button
        type="button"
        onClick={() => {
          setDraft(null)
          onNewSeed()
        }}
        className="al-cell w-11 border-l border-r-0 max-[1159px]:hidden"
        data-testid="seed-new"
        {...infoProps(
          'Reseed',
          infoText(
            'Picks another seed for you: another take of the same piece, with other passes sat out and another drift.',
            `Undo brings the last one back. ${keyLine('history.undo')}`,
          ),
        )}
        title="Another seed: another take of the same piece. Undo brings the last one back"
      >
        Reseed
      </button>
    </div>
  )
}

interface ExportPassesProps {
  passes: number
  onPassesChange: (passes: number) => void
  disabled?: boolean
}

/** How many passes of the loop the export holds; sits against the Export cell. */
export function ExportPasses({ passes, onPassesChange, disabled = false }: ExportPassesProps) {
  const [draft, setDraft] = useState<string | null>(null)
  // Whole seconds: at most tempos a pass is not a round number of them.
  const seconds = Math.round(passes * LOOP_LENGTH_SEC)
  const minutes = Math.round((passes * LOOP_LENGTH_SEC) / 6) / 10
  return (
    <label
      className="flex shrink-0 items-center border-l border-al-border pl-1.5 text-[10px] text-al-muted"
      title={`How many passes of the loop the export holds, 1 to ${MAX_EXPORT_PASSES}, from the piece's first: ${passes} ${passes === 1 ? 'pass is' : 'passes are'} ${seconds} s${passes > 1 ? ` (${minutes} min)` : ''} and the tail. Strokes left to chance and drifting chords change from pass to pass as they do live, the same way every time for one seed.`}
    >
      <span className={`pr-1 whitespace-nowrap ${NARROW_HIDDEN}`}>Passes</span>
      <input
        type="number"
        min={1}
        max={MAX_EXPORT_PASSES}
        step={1}
        disabled={disabled}
        value={draft ?? String(passes)}
        onChange={(event) => {
          const typed = event.target.valueAsNumber
          const whole = Number.isFinite(typed) && clampExportPasses(typed) === typed
          setDraft(whole ? null : event.target.value)
          if (whole) onPassesChange(typed)
        }}
        onBlur={() => setDraft(null)}
        className={`${NUMBER_FIELD} w-7`}
        aria-label="Passes to export"
        data-testid="export-passes"
        {...infoProps(
          'Passes to export',
          disabled
            ? 'How many passes of the loop the export holds. Held while there is nothing to export or an export is running.'
            : `How many passes of the loop Export writes, from the piece's first: ${passes} now, ${seconds} s and the tail. Strokes left to chance and drifting chords change from pass to pass as they do live. 1 to ${MAX_EXPORT_PASSES}.`,
        )}
      />
    </label>
  )
}
