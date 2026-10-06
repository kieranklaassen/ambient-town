import { infoProps } from '@kieranklaassen/live-mix/react'

/**
 * Why a way of recording did nothing, in words, with a cell that shuts it.
 * It stands over the whole of the way's controls under the mode cells, so a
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
    <div className="absolute inset-0 z-10 flex flex-col bg-al-panel" aria-live="polite" data-testid={testId}>
      <p className="min-h-0 flex-1 overflow-y-auto px-1.5 py-0.5 text-[10px] leading-[15px] text-al-danger" data-testid={`${testId}-text`}>
        {note}
      </p>
      <button
        type="button"
        onClick={onDismiss}
        className="al-cell h-5 shrink-0 border-r-0 border-t border-al-border"
        data-testid={`${testId}-close`}
        {...infoProps('Close', closes)}
      >
        Close
      </button>
    </div>
  )
}
