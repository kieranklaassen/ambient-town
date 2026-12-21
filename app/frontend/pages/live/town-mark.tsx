import type { AudioStatus } from './use-audio-start'

/**
 * The app's mark: one stroke of the field, with its wave in it. It is painted in the accent once the sound
 * runs, and is a stroke not yet painted, its outline alone, until then.
 */
export default function TownMark({ status, title }: { status: AudioStatus; title: string }) {
  return (
    <span
      className="al-town-mark"
      title={title}
      data-testid={status === 'live' ? 'audio-started' : undefined}
      data-audio-status={status}
    >
      <svg viewBox="0 0 20 10" width="20" height="10" aria-hidden="true">
        <rect x="0.5" y="0.5" width="19" height="9" rx="4.5" />
        <path d="M5 4.2V5.8 M7.5 3V7 M10 2.2V7.8 M12.5 3.4V6.6 M15 4.2V5.8" />
      </svg>
    </span>
  )
}
