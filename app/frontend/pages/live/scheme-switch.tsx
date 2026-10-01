import type { StorageLike } from '@kieranklaassen/live-mix'

/** The colour schemes, each a grid theme of the live-mix kit (`data-lm-theme`). */
export const SCHEMES = [
  { scheme: 'graphite', label: 'Graphite' },
  { scheme: 'paper', label: 'Paper' },
  { scheme: 'water', label: 'Water' },
] as const

export type Scheme = (typeof SCHEMES)[number]['scheme']

export const DEFAULT_SCHEME: Scheme = 'graphite'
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
    <div className={`flex ${className}`} role="radiogroup" aria-label="Colour scheme">
      {SCHEMES.map((entry) => (
        <button
          key={entry.scheme}
          type="button"
          role="radio"
          aria-checked={scheme === entry.scheme}
          onClick={() => onSchemeChange(entry.scheme)}
          className={`al-cell w-[60px] last:border-r-0 ${scheme === entry.scheme ? 'al-cell--on' : ''}`}
          data-testid={`scheme-${entry.scheme}`}
        >
          {entry.label}
        </button>
      ))}
    </div>
  )
}
