import type { StorageLike } from '@kieranklaassen/live-mix'
import { infoProps, type PlateLook } from '@kieranklaassen/live-mix/react'

/**
 * The two ways an effect and an instrument are drawn (the kit's plate looks): Studio, a box photographed from
 * above, and Flat, the plate in its three colours.
 */
export const PLATE_LOOKS = [
  { look: 'studio', label: 'Studio' },
  { look: 'flat', label: 'Flat' },
] as const satisfies readonly { look: PlateLook; label: string }[]

export const DEFAULT_PLATE_LOOK: PlateLook = 'studio'

/** What the info view says each look is. */
const PLATE_LOOK_INFO: Record<PlateLook, string> = {
  studio:
    'Draws every effect and instrument as a box photographed from above: real knobs, a screen under glass, a lamp. Every knob and screen is the one it is in Flat. Where the browser cannot draw it, they stay flat.',
  flat: 'Draws every effect and instrument flat, in its own three colours: the plainest look, and the lightest to draw.',
}

export const PLATE_LOOK_STORAGE_KEY = 'ambient-live.plate-look'

export function isPlateLook(value: unknown): value is PlateLook {
  return PLATE_LOOKS.some((entry) => entry.look === value)
}

export function readStoredPlateLook(storage: StorageLike | null): PlateLook {
  try {
    const stored = storage?.getItem(PLATE_LOOK_STORAGE_KEY)
    return isPlateLook(stored) ? stored : DEFAULT_PLATE_LOOK
  } catch {
    return DEFAULT_PLATE_LOOK
  }
}

export function storePlateLook(storage: StorageLike | null, look: PlateLook): void {
  try {
    storage?.setItem(PLATE_LOOK_STORAGE_KEY, look)
  } catch {
    // Storage full or blocked: the look holds for this visit only.
  }
}

interface PlateLookSwitchProps {
  look: PlateLook
  onLookChange: (look: PlateLook) => void
  className?: string
}

/** The two looks as one row of two cells; it sits in the Look section of the settings, under the colour schemes. */
export default function PlateLookSwitch({ look, onLookChange, className = '' }: PlateLookSwitchProps) {
  return (
    <div
      className={`flex h-5 border-b border-al-border ${className}`}
      role="radiogroup"
      aria-label="Effects and instruments"
      {...infoProps(
        'Effects and instruments',
        'Two ways to draw the effects and the instruments. The lit one is in use.',
      )}
    >
      {PLATE_LOOKS.map((entry) => (
        <button
          key={entry.look}
          type="button"
          role="radio"
          aria-checked={look === entry.look}
          onClick={() => onLookChange(entry.look)}
          className={`al-cell flex-1 last:border-r-0 ${look === entry.look ? 'al-cell--on' : ''}`}
          data-testid={`plate-look-${entry.look}`}
          {...infoProps(entry.label, `${PLATE_LOOK_INFO[entry.look]}${look === entry.look ? ' In use now.' : ''}`)}
        >
          {entry.label}
        </button>
      ))}
    </div>
  )
}
