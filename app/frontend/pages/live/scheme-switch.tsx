import type { StorageLike } from '@kieranklaassen/live-mix'
import { infoProps } from '@kieranklaassen/live-mix/react'

/** The colour schemes, each a grid theme of the live-mix kit (`data-lm-theme`). */
export const SCHEMES = [
  { scheme: 'graphite', label: 'Graphite' },
  { scheme: 'paper', label: 'Paper' },
  { scheme: 'water', label: 'Water' },
] as const

export type Scheme = (typeof SCHEMES)[number]['scheme']

export const DEFAULT_SCHEME: Scheme = 'graphite'

/** What the info view says each scheme looks like. */
const SCHEME_INFO: Record<Scheme, string> = {
  graphite: 'Draws the whole page dark, in neutral greys.',
  paper: 'Draws the whole page light: dark ink on off-white, for a bright room.',
  water: 'Draws the whole page dark, in deep sea greens.',
}
export const SCHEME_STORAGE_KEY = 'ambient-live.scheme'

export function isScheme(value: unknown): value is Scheme {
  return SCHEMES.some((entry) => entry.scheme === value)
}

export function readStoredScheme(storage: StorageLike | null): Scheme {
  try {
    const stored = storage?.getItem(SCHEME_STORAGE_KEY)
    return isScheme(stored) ? stored : DEFAULT_SCHEME
  } catch {
    return DEFAULT_SCHEME
  }
}

export function storeScheme(storage: StorageLike | null, scheme: Scheme): void {
  try {
    storage?.setItem(SCHEME_STORAGE_KEY, scheme)
  } catch {
    // Storage full or blocked: the scheme holds for this visit only.
  }
}

interface SchemeSwitchProps {
  scheme: Scheme
  onSchemeChange: (scheme: Scheme) => void
  className?: string
}

/** The schemes as one row of three cells; it sits in the settings panel. */
export default function SchemeSwitch({ scheme, onSchemeChange, className = '' }: SchemeSwitchProps) {
  return (
    <div
      className={`flex ${className}`}
      role="radiogroup"
      aria-label="Colour scheme"
      {...infoProps('Colour scheme', 'Three sets of colours for the whole page. The lit one is in use.')}
    >
      {SCHEMES.map((entry) => (
        <button
          key={entry.scheme}
          type="button"
          role="radio"
          aria-checked={scheme === entry.scheme}
          onClick={() => onSchemeChange(entry.scheme)}
          className={`al-cell w-[60px] last:border-r-0 ${scheme === entry.scheme ? 'al-cell--on' : ''}`}
          data-testid={`scheme-${entry.scheme}`}
          {...infoProps(
            entry.label,
            `${SCHEME_INFO[entry.scheme]}${scheme === entry.scheme ? ' In use now.' : ''}`,
          )}
        >
          {entry.label}
        </button>
      ))}
    </div>
  )
}
