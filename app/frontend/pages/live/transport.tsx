import { formatShortcutKeys, isMacPlatform, shortcutKeys, shortcutLabel } from './keymap'
import { LOOP_LENGTH_SEC } from './timeline-model'
import { ZOOM_MAX, ZOOM_MIN, stepZoom, zoomLabel, type FollowState } from './timeline-view'
import type { RecordingState } from './use-live-recording'

export type TransportState = 'stopped' | 'playing' | 'paused'

interface TransportProps {
  transport: TransportState
  playheadSec: number
  loopEnabled: boolean
  onTransportChange: (next: TransportState) => void
  onLoopEnabledChange: (enabled: boolean) => void
  /** Recording the live input; left out, the bar has no record button. */
  recording?: RecordingState
  /** Audio has started, so there is something to record with. */
  recordEnabled?: boolean
  onRecordToggle?: () => void
  /** Whether the timeline keeps the playhead in view; left out, the bar has no follow button. */
  follow?: FollowState
  onFollowToggle?: () => void
  /** How far the timeline is zoomed in; left out, the bar has no zoom. */
  zoom?: number
  onZoomChange?: (zoom: number) => void
}

/** What the record button says it will do, by where the recording stands. */
export const RECORD_TITLES: Record<RecordingState, string> = {
  idle: `Record the live input onto the field (${shortcutKeys('transport.record')})`,
  arming: 'Opening the input…',
  recording: `Stop recording; the loop plays on (${shortcutKeys('transport.record')})`,
  finishing: 'Finishing the take…',
}

const FOLLOW_KEYS = shortcutKeys('view.follow')

/** What the follow button says, by where following stands. */
export function followTitle(follow: FollowState, isMac: boolean = isMacPlatform()): string {
  const keys = formatShortcutKeys(FOLLOW_KEYS, isMac)
  switch (follow) {
    case 'on':
      return `Follow is on: the timeline scrolls with the playhead in the middle (${keys})`
    case 'held':
      return 'Follow is waiting, because you scrolled or edited. Click to follow again; it also comes back on the next Play'
    case 'off':
      return `Follow is off: the timeline stays where you put it (${keys})`
  }
}

/** Play/stop/record/loop, follow, zoom and the playhead readout; sits centered in the control bar. */
export default function Transport({
  transport,
  playheadSec,
  loopEnabled,
  onTransportChange,
  onLoopEnabledChange,
  recording,
  recordEnabled = false,
  onRecordToggle,
  follow,
  onFollowToggle,
  zoom,
  onZoomChange,
}: TransportProps) {
  const playing = transport === 'playing'
  const takingPlace = recording === 'recording' || recording === 'finishing'
  return (
    <div className="flex items-stretch" role="group" aria-label="Transport">
      <button
        type="button"
        onClick={() => onTransportChange(playing ? 'paused' : 'playing')}
        className={`al-cell w-10 ${playing ? 'al-cell--on' : ''}`}
        data-testid="transport-play-pause"
        aria-label={playing ? 'Pause' : 'Play'}
        title={playing ? 'Pause where it is (Shift+Space)' : 'Play from the playhead (Space)'}
      >
        {playing ? (
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
            <rect x="1.5" y="1" width="2.5" height="8" fill="currentColor" />
            <rect x="6" y="1" width="2.5" height="8" fill="currentColor" />
          </svg>
        ) : (
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
            <path d="M2 1 L9 5 L2 9 Z" fill="currentColor" />
          </svg>
        )}
      </button>
      <button
        type="button"
        onClick={() => onTransportChange('stopped')}
        className="al-cell w-10"
        data-testid="transport-stop"
        aria-label="Stop"
        title="Stop and go back to where the playhead was put (Space); again for the start"
      >
        <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
          <rect x="1.5" y="1.5" width="7" height="7" fill="currentColor" />
        </svg>
      </button>
      {recording !== undefined && (
        <button
          type="button"
          onClick={onRecordToggle}
          disabled={!recordEnabled || recording === 'arming' || recording === 'finishing'}
          className={`al-cell al-record w-10 ${takingPlace ? 'al-record--on' : ''}`}
          aria-pressed={takingPlace}
          aria-label="Record"
          data-testid="transport-record"
          data-recording={recording}
          title={RECORD_TITLES[recording]}
        >
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
            <circle cx="5" cy="5" r="3.5" fill="currentColor" />
          </svg>
        </button>
      )}
      <button
        type="button"
        onClick={() => onLoopEnabledChange(!loopEnabled)}
        className={`al-cell w-10 ${loopEnabled ? 'al-cell--on' : ''}`}
        aria-pressed={loopEnabled}
        aria-label="Loop"
        data-testid="transport-loop"
        title={`Loop (${shortcutLabel('loop.toggle')})`}
      >
        <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
          <path d="M2.5 6.5 V4 a1.5 1.5 0 0 1 1.5 -1.5 H9.5 M8 1 L9.5 2.5 L8 4" />
          <path d="M9.5 3.5 V6 a1.5 1.5 0 0 1 -1.5 1.5 H2.5 M4 9 L2.5 7.5 L4 6" />
        </svg>
      </button>
      {follow !== undefined && (
        <button
          type="button"
          onClick={onFollowToggle}
          className={`al-cell w-10 ${follow === 'on' ? 'al-cell--on' : follow === 'held' ? 'al-cell--target' : ''}`}
          aria-pressed={follow !== 'off'}
          aria-label="Follow"
          data-testid="transport-follow"
          data-follow={follow}
          title={followTitle(follow)}
        >
          <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
            <path d="M1 5 H7 M4.5 2.5 L7 5 L4.5 7.5" />
            <path d="M10 1 V9" />
          </svg>
        </button>
      )}
      <span
        className="flex items-center border-r border-al-border bg-al-sunken px-1.5 font-mono text-[10px] tabular-nums text-al-muted"
        data-testid="playhead-readout"
      >
        <span className="text-al-control-value">{playheadSec.toFixed(2).padStart(5, '0')}</span>
        <span className="px-1 text-al-dim">/</span>
        {LOOP_LENGTH_SEC}s
      </span>
      {zoom !== undefined && onZoomChange && (
        <>
          <button
            type="button"
            onClick={() => onZoomChange(stepZoom(zoom, -1))}
            disabled={zoom <= ZOOM_MIN}
            className="al-cell w-5"
            aria-label="Zoom out"
            data-testid="zoom-out"
            title="Zoom the timeline out (-)"
          >
            −
          </button>
          <button
            type="button"
            onClick={() => onZoomChange(ZOOM_MIN)}
            disabled={zoom <= ZOOM_MIN}
            className="al-cell w-9 font-mono text-[10px] tabular-nums disabled:opacity-100"
            aria-label={`Zoom ${zoomLabel(zoom)}: show the whole loop`}
            data-testid="zoom-readout"
            title="How far the timeline is zoomed in. Click to see the whole loop; Ctrl or Cmd and the wheel zooms where the pointer is"
          >
            {zoomLabel(zoom)}
          </button>
          <button
            type="button"
            onClick={() => onZoomChange(stepZoom(zoom, 1))}
            disabled={zoom >= ZOOM_MAX}
            className="al-cell w-5"
            aria-label="Zoom in"
            data-testid="zoom-in"
            title="Zoom the timeline in (+)"
          >
            +
          </button>
        </>
      )}
    </div>
  )
}
