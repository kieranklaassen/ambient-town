import { infoProps } from '@kieranklaassen/live-mix/react'

/**
 * Why a way of recording did nothing, in words, with a cell that shuts it.
 * It stands over the whole of the way's controls under their head, so a
 * note of four lines is read whole; a longer one scrolls.
 */
export default function RecordNote({
  note,
  testId,
  closes,
  onDismiss,
}: {
  note: string | null
  /** `sing-note`, with `sing-note-close` on its cell. */
  testId: string
  /** What the info view says of the Close cell. */
  closes: string
  onDismiss: () => void
}) {
  if (!note) return null
  return (
    <div className="al-note-over" aria-live="polite" data-testid={testId}>
      <p className="al-note-over__text" data-testid={`${testId}-text`}>
        {note}
      </p>
      <button
        type="button"
        onClick={onDismiss}
        className="al-note-panel__press"
        data-testid={`${testId}-close`}
        {...infoProps('Close', closes)}
      >
        Close
      </button>
    </div>
  )
}
