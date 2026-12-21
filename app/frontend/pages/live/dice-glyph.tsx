/** A die: what is new is drawn, not chosen. */
export default function DiceGlyph() {
  return (
    <svg viewBox="0 0 16 16" className="size-3 shrink-0" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.3">
      <rect x="2.5" y="2.5" width="11" height="11" rx="2" />
      <circle cx="5.8" cy="5.8" r="0.7" fill="currentColor" />
      <circle cx="8" cy="8" r="0.7" fill="currentColor" />
      <circle cx="10.2" cy="10.2" r="0.7" fill="currentColor" />
    </svg>
  )
}
