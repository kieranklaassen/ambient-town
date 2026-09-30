import { DeviceFrame, Knob } from '@kieranklaassen/live-mix/react'

import { liveControl } from '@/audio/live-controls'
import { formatMs, type ContextLatency } from '@/audio/latency'
import type { RoundTripMeasurement } from '@/audio/latency-probe'

export interface LiveInputState {
  /** A capture stream is attached to the input track. */
  enabled: boolean
  /** `getUserMedia` is in flight. */
  busy: boolean
  error: string | null
  monitor: boolean
  level: number
  pan: number
  deviceLabel: string | null
  /** `MediaTrackSettings.latency` when the browser reports it (Chrome does). */
  trackLatencySec: number | null
}

interface LiveInputControlsProps {
  /** Audio has started. */
  enabled: boolean
  input: LiveInputState
  latency: ContextLatency | null
  measurement: RoundTripMeasurement | null
  measuring: boolean
  measureError: string | null
  onInputEnabledChange: (enabled: boolean) => void
  onMonitorChange: (monitor: boolean) => void
  onLevelChange: (level: number) => void
  onPanChange: (pan: number) => void
  onMeasure: () => void
}

const LEVEL = liveControl('input.level')
const PAN = liveControl('input.pan')

function roundTripText(measurement: RoundTripMeasurement | null): string {
  if (!measurement) return 'not measured'
  if (measurement.roundTripSec === null) return 'no loopback heard'
  return formatMs(measurement.roundTripSec)
}

/** Mic/instrument input with monitoring, a level and pan, and the latency readout. */
export default function LiveInputControls({
  enabled,
  input,
  latency,
  measurement,
  measuring,
  measureError,
  onInputEnabledChange,
  onMonitorChange,
  onLevelChange,
  onPanChange,
  onMeasure,
}: LiveInputControlsProps) {
  const active = enabled && input.enabled
  return (
    <DeviceFrame
      title="Live input"
      powered={input.enabled}
      disabled={!enabled || input.busy}
      onPowerChange={onInputEnabledChange}
      data-testid="device-live-input"
    >
      <div className="flex flex-col gap-1.5">
        <div className="flex items-center gap-2">
          <button
            type="button"
            aria-pressed={input.monitor}
            disabled={!active}
            onClick={() => onMonitorChange(!input.monitor)}
            className={`lm-button lm-button--accent ${input.monitor ? 'lm-button--on' : ''}`}
            data-testid="live-input-monitor"
          >
            Monitor
          </button>
          <span className="min-w-0 flex-1 truncate text-[10px] text-al-dim" data-testid="live-input-device">
            {input.busy ? 'Requesting input…' : input.deviceLabel ?? (input.enabled ? 'Input' : 'Off')}
          </span>
          <button
            type="button"
            disabled={!active || measuring}
            onClick={onMeasure}
            title="Plays a short chirp through the output and times its return through the input (speakers → mic, or a loopback cable)."
            className="lm-button lm-button--neutral shrink-0"
            data-testid="live-input-measure"
          >
            Measure
          </button>
        </div>

        <div className="flex items-start gap-2">
          <div className="grid shrink-0 grid-cols-2 justify-items-center gap-x-1">
            <Knob
              label={LEVEL.label}
              value={input.level}
              min={LEVEL.min}
              max={LEVEL.max}
              step={0.01}
              defaultValue={LEVEL.default}
              unit="ratio"
              size={40}
              disabled={!active}
              onChange={onLevelChange}
              data-testid="live-input-level"
            />
            <Knob
              label={PAN.label}
              value={input.pan}
              min={PAN.min}
              max={PAN.max}
              step={0.01}
              defaultValue={PAN.default}
              unit="raw"
              bipolar
              size={40}
              disabled={!active}
              onChange={onPanChange}
              data-testid="live-input-pan"
            />
          </div>

          <dl
            className="grid min-w-0 flex-1 grid-cols-[auto_1fr] content-center gap-x-2 gap-y-px self-center text-[10px] tabular-nums text-al-muted"
            data-testid="latency-readout"
          >
            <dt className="text-al-dim">Base</dt>
            <dd data-testid="latency-base">{latency ? formatMs(latency.baseLatencySec) : '—'}</dd>
            <dt className="text-al-dim">Output</dt>
            <dd data-testid="latency-output">
              {latency && latency.outputLatencySec > 0 ? formatMs(latency.outputLatencySec) : '—'}
            </dd>
            <dt className="text-al-dim">Input</dt>
            <dd data-testid="latency-input">
              {input.trackLatencySec !== null ? formatMs(input.trackLatencySec) : '—'}
            </dd>
            <dt className="text-al-dim">Trip</dt>
            <dd
              className={measurement?.roundTripSec != null ? 'text-al-text' : undefined}
              data-testid="latency-round-trip"
              data-seconds={measurement?.roundTripSec ?? undefined}
            >
              {measuring ? 'measuring…' : roundTripText(measurement)}
            </dd>
          </dl>
        </div>


        {(input.error || measureError) && (
          <p className="text-[10px] text-al-danger" data-testid="live-input-error">
            {input.error ?? measureError}
          </p>
        )}
      </div>
    </DeviceFrame>
  )
}
