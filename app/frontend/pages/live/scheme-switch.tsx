import type { StorageLike } from '@kieranklaassen/live-mix'
import { infoProps } from '@kieranklaassen/live-mix/react'

/** The colour schemes, each a grid theme of the live-mix kit (`data-lm-theme`). */
export const SCHEMES = [
  { scheme: 'graphite', label: 'Graphite' },
  { scheme: 'paper', label: 'Paper' },
  { scheme: 'water', label: 'Water' },
  { scheme: 'dusk', label: 'Dusk' },
  { scheme: 'night', label: 'Night' },
  { scheme: 'sand', label: 'Sand' },
  { scheme: 'groovebox', label: 'Groovebox' },
  { scheme: 'chalk', label: 'Chalk' },
  { scheme: 'mist', label: 'Mist' },
] as const

export type Scheme = (typeof SCHEMES)[number]['scheme']

export const DEFAULT_SCHEME: Scheme = 'graphite'

/** What each scheme looks like: whether it is dark ink on a light ground, which Pro UI is told, and what the info view says of it. */
const SCHEME_LOOKS: Record<Scheme, { light: boolean; says: string }> = {
  graphite: { light: false, says: 'Draws the whole page dark, in neutral greys.' },
  paper: { light: true, says: 'Draws the whole page light: dark ink on off-white, for a bright room.' },
  water: { light: false, says: 'Draws the whole page dark, in deep sea greens.' },
  dusk: { light: false, says: 'Draws the whole page dark, in indigo greys with a peach accent, like the sky after sunset.' },
  night: { light: false, says: 'Draws the whole page near black with a dim amber accent, for a dark room late at night.' },
  sand: { light: true, says: 'Draws the whole page light and warm: brown ink on oat, with a terracotta accent.' },
  groovebox: { light: true, says: 'Draws the whole page like a hardware groovebox: a warm grey body, black ink and an orange accent.' },
  chalk: { light: true, says: 'Draws the whole page white, with black ink and one blue accent.' },
  mist: { light: true, says: 'Draws the whole page light and cool: slate ink on off-white, with a lavender accent.' },
}
export const SCHEME_STORAGE_KEY = 'ambient-live.scheme'

export function isLightScheme(scheme: Scheme): boolean {
  return SCHEME_LOOKS[scheme].light
}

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
}

/**
 * A page as a scheme draws it, small: the bar with Play, the field with four
 * strokes and the playhead. The kit's colours belong to whatever carries
 * `data-lm-theme`, so the picture is drawn from the scheme's own and nothing
 * is loaded for it.
 */
function SchemePicture({ scheme }: { scheme: Scheme }) {
  return (
    <svg className="al-scheme__page" data-lm-theme={scheme} viewBox="0 0 96 60" preserveAspectRatio="none" aria-hidden="true">
      <rect width="96" height="60" fill="var(--lm-pane)" />
      <rect width="96" height="60" fill="var(--lm-accent)" opacity="0.1" />
      <rect width="96" height="9" fill="var(--lm-bar)" />
      <rect x="4" y="3" width="9" height="3" rx="1.5" fill="var(--lm-accent)" />
      <g fill="var(--lm-muted)">
        <rect x="16" y="3.5" width="6" height="2" rx="1" />
        <rect x="80" y="3.5" width="12" height="2" rx="1" />
      </g>
      <g fill="none" strokeLinecap="round">
        <path d="M10 24 C24 17 38 21 54 19" stroke="var(--lm-brush-1)" strokeWidth="8" />
        <path d="M34 36 C50 32 66 39 84 33" stroke="var(--lm-brush-5)" strokeWidth="6" />
        <path d="M12 47 C22 44 30 49 40 46" stroke="var(--lm-brush-7)" strokeWidth="7" />
        <path d="M58 49 C68 47 76 51 86 49" stroke="var(--lm-brush-2)" strokeWidth="4" />
      </g>
      <path d="M48 9V60" stroke="var(--lm-playhead)" />
    </svg>
  )
}

/** The schemes as nine small pictures of the page, each with its name under it, in the Look section of the settings. The one in use is ringed. */
export default function SchemeSwitch({ scheme, onSchemeChange }: SchemeSwitchProps) {
  return (
    <div
      className="al-schemes"
      role="radiogroup"
      aria-label="Colour scheme"
      {...infoProps('Colour scheme', 'Nine sets of colours for the whole page, four dark and five light. The ringed one is in use.')}
    >
      {SCHEMES.map((entry) => (
        <button
          key={entry.scheme}
          type="button"
          role="radio"
          aria-checked={scheme === entry.scheme}
          onClick={() => onSchemeChange(entry.scheme)}
          className="al-scheme"
          data-testid={`scheme-${entry.scheme}`}
          {...infoProps(
            entry.label,
            `${SCHEME_LOOKS[entry.scheme].says}${scheme === entry.scheme ? ' In use now.' : ''}`,
          )}
        >
          <SchemePicture scheme={entry.scheme} />
          {entry.label}
        </button>
      ))}
    </div>
  )
}
