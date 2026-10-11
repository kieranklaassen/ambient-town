import type { ButtonHTMLAttributes, ReactNode } from 'react'

// What the ways of recording are laid out of, inside the Record panel: a
// sentence that says what the way does, one large action with Keep beside
// it, its choices as rows with a name at the left and a hint at the right,
// and a well that shows what the way hears. The classes are in
// `application.css` (`al-way`), where the panel's height and width decide how
// much of this stands: on a low bar the sentence, the names and the hints
// give their room to the well.

/** What a way is doing now, in words: at the head of its controls, and as the mark on its row in the list. */
export interface WayState {
  /** "Listening", "Nothing held", "No reel yet". */
  text: string
  /** It is at work, or holds something: its row in the list carries the words as a mark. */
  lit: boolean
  /** What the info view calls the words, and says of them. */
  title: string
  info: string
  /** The test id the words had as a line among the way's controls. */
  testId?: string
}

const ICON = {
  width: 14,
  height: 14,
  viewBox: '0 0 16 16',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 1.3,
  strokeLinecap: 'round',
  strokeLinejoin: 'round',
  'aria-hidden': true,
  className: 'shrink-0',
} as const

/** The small pictures on the rows of the list and on the large actions, drawn on a field of 16. */
export const WAY_ICONS = {
  sing: (
    <svg {...ICON}>
      <rect x="6" y="1.5" width="4" height="8" rx="2" />
      <path d="M3.5 7.5a4.5 4.5 0 0 0 9 0M8 12v2.5" />
    </svg>
  ),
  freeze: (
    <svg {...ICON}>
      <path d="M8 1.5v13M2.4 4.8l11.2 6.4M13.6 4.8L2.4 11.2" />
    </svg>
  ),
  grains: (
    <svg {...ICON}>
      <circle cx="3" cy="9" r="1" />
      <circle cx="6.5" cy="5" r="1" />
      <circle cx="8" cy="10.5" r="1" />
      <circle cx="11" cy="6.5" r="1" />
      <circle cx="13" cy="11" r="1" />
    </svg>
  ),
  answer: (
    <svg {...ICON}>
      <path d="M2 5h9l-2.5-2.5M14 11H5l2.5 2.5" />
    </svg>
  ),
  play: (
    <svg {...ICON}>
      <path d="M2 4h12M2 8h12M2 12h12" />
      <ellipse cx="6" cy="10" rx="1.6" ry="1.2" fill="currentColor" />
      <path d="M7.6 10V3.5" />
    </svg>
  ),
  tape: (
    <svg {...ICON}>
      <circle cx="4.5" cy="7" r="2.5" />
      <circle cx="11.5" cy="7" r="2.5" />
      <path d="M4.5 9.5h7M2 13h12" />
    </svg>
  ),
  instrument: (
    <svg {...ICON}>
      <rect x="1.5" y="3.5" width="13" height="9" rx="1" />
      <path d="M5 3.5v9M8 3.5v9M11 3.5v9" />
    </svg>
  ),
  /** Into a way, and back out of it. */
  into: (
    <svg {...ICON}>
      <path d="M6 3.5L10.5 8 6 12.5" />
    </svg>
  ),
  back: (
    <svg {...ICON} width={12} height={12}>
      <path d="M10 3.5L5.5 8 10 12.5" />
    </svg>
  ),
  /** Keep: down onto the field. */
  keep: (
    <svg {...ICON} width={13} height={13}>
      <path d="M8 2.5v8M4.5 7L8 10.5 11.5 7M3 13.5h10" />
    </svg>
  ),
  start: (
    <svg {...ICON}>
      <path d="M5 3.5v9l7-4.5z" fill="currentColor" />
    </svg>
  ),
  stop: (
    <svg {...ICON}>
      <rect x="4" y="4" width="8" height="8" rx="1" fill="currentColor" />
    </svg>
  ),
  record: (
    <svg {...ICON}>
      <circle cx="8" cy="8" r="4" fill="currentColor" />
    </svg>
  ),
  hold: (
    <svg {...ICON} width={18} height={18}>
      <path d="M5.5 8V3.5a1 1 0 0 1 2 0V7m0-1.5a1 1 0 0 1 2 0V7m0-.5a1 1 0 0 1 2 0v3.2c0 2.4-1.6 4.3-4 4.3-1.7 0-2.6-.8-3.4-2.2L3 9.6c-.5-.9.7-1.7 1.4-.9L5.5 10" />
    </svg>
  ),
  open: (
    <svg {...ICON}>
      <path d="M1.5 8h2l1.5-4 2 8 2-6 1.5 4 1-2h3" />
    </svg>
  ),
} as const

/** One choice of a way: its name in small capitals at the left, the choice, and a short hint at the right. */
export function WayRow({ name, hint, children }: { name: string; hint?: ReactNode; children: ReactNode }) {
  return (
    <div className="al-way__row">
      <span className="al-way__name">{name}</span>
      {children}
      {hint !== undefined && <span className="al-way__hint">{hint}</span>}
    </div>
  )
}

/** A switch with its name beside a box that is filled while it is on. */
export function Tick({ on, children, className = '', ...rest }: { on: boolean } & ButtonHTMLAttributes<HTMLButtonElement>) {
  return (
    <button type="button" aria-pressed={on} className={`al-way__tick ${className}`} {...rest}>
      <i aria-hidden="true" />
      {children}
    </button>
  )
}

/** Keep, beside a way's large action: `more` is the rest of its name, which a narrow panel leaves off. */
export function KeepButton({ keeping, more, ...rest }: { keeping: boolean; more?: string } & ButtonHTMLAttributes<HTMLButtonElement>) {
  return (
    <button type="button" className="al-way__keep" {...rest}>
      {WAY_ICONS.keep}
      {keeping ? (
        'Keeping'
      ) : (
        <>
          Keep
          {more && <span className="al-way__more"> {more}</span>}
        </>
      )}
    </button>
  )
}
