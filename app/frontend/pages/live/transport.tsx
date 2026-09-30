import { LOOP_LENGTH_SEC } from './timeline-model'

export type TransportState = 'stopped' | 'playing' | 'paused'

interface TransportProps {
  transport: TransportState
  playheadSec: number
  loopEnabled: boolean
  onTransportChange: (next: TransportState) => void
  onLoopEnabledChange: (enabled: boolean) => void
}

/** Play/stop/loop and the playhead readout; sits centered in the control bar. */
export default function Transport({
  transport,
  playheadSec,
  loopEnabled,
  onTransportChange,
  onLoopEnabledChange,
}: TransportProps) {
  const playing = transport === 'playing'
  return (
    <div className="flex items-center gap-px" role="group" aria-label="Transport">
      <button
        type="button"
        onClick={() => onTransportChange(playing ? 'paused' : 'playing')}
        className={`lm-button lm-button--accent w-7 ${playing ? 'lm-button--on' : ''}`}
        data-testid="transport-play-pause"
        aria-label={playing ? 'Pause' : 'Play'}
        title={playing ? 'Pause (Shift+Space)' : 'Play (Space)'}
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
        className="lm-button lm-button--neutral w-7"
        data-testid="transport-stop"
        aria-label="Stop"
        title="Stop (Space)"
      >
        <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true">
          <rect x="1.5" y="1.5" width="7" height="7" fill="currentColor" />
        </svg>
      </button>
      <button
        type="button"
        onClick={() => onLoopEnabledChange(!loopEnabled)}
        className={`lm-button lm-button--accent w-7 ${loopEnabled ? 'lm-button--on' : ''}`}
        aria-pressed={loopEnabled}
        aria-label="Loop"
        data-testid="transport-loop"
        title="Loop (L)"
      >
        <svg viewBox="0 0 12 10" className="h-2.5 w-3" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.25">
          <path d="M2.5 6.5 V4 a1.5 1.5 0 0 1 1.5 -1.5 H9.5 M8 1 L9.5 2.5 L8 4" />
          <path d="M9.5 3.5 V6 a1.5 1.5 0 0 1 -1.5 1.5 H2.5 M4 9 L2.5 7.5 L4 6" />
        </svg>
      </button>
      <span
        className="ml-1.5 flex h-5 items-center border border-al-border bg-al-sunken px-1.5 font-mono text-[10px] tabular-nums text-al-muted"
        data-testid="playhead-readout"
      >
        <span className="text-al-control-value">{playheadSec.toFixed(2).padStart(5, '0')}</span>
        <span className="px-1 text-al-dim">/</span>
        {LOOP_LENGTH_SEC}s
      </span>
    </div>
  )
}
