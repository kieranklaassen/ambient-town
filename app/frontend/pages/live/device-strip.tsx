import type { CSSProperties, ReactNode } from 'react'

import type { ControlSurface } from '@kieranklaassen/live-mix'
import { DeviceFrame } from '@kieranklaassen/live-mix/react'

import type { ContextLatency } from '@/audio/latency'
import type { RoundTripMeasurement } from '@/audio/latency-probe'
import Keyboard from './keyboard'
import LiveInputControls, { type LiveInputState } from './live-input-controls'
import MidiControls from './midi-controls'
import MidiMapPanel from './midi-map-panel'
import ReverbControls, { MasterControls, type ReverbSettings } from './reverb-controls'

export interface LiveInputPanelProps {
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

interface DeviceStripProps {
  enabled: boolean
  settings: ReverbSettings
  onChange: (field: keyof ReverbSettings, value: number) => void
  onNoteOn: (noteId: number, frequency: number) => void
  onMidiNoteOn: (noteId: number, frequency: number, gain: number) => void
  onNoteOff: (noteId: number) => void
  /** Where MIDI control events land; the map panel edits its table. */
  surface: ControlSurface
  liveInput: LiveInputPanelProps
  className?: string
  style?: CSSProperties
  children?: ReactNode
}

export default function DeviceStrip({
  enabled,
  settings,
  onChange,
  onNoteOn,
  onMidiNoteOn,
  onNoteOff,
  surface,
  liveInput,
  className = '',
  style,
  children,
}: DeviceStripProps) {
  return (
    <section
      className={`workstation-region border-t border-al-rule bg-al-panel ${className}`}
      style={style}
      data-testid="device-strip"
      data-fill-block-end=""
      aria-label="Devices"
    >
      {children}
      <div className="grid h-full min-h-0 overflow-auto lg:grid-cols-[160px_minmax(280px,1fr)_240px_320px_160px]">
        <div className="min-w-0 [&>*]:h-full">
          <ReverbControls enabled={enabled} settings={settings} onChange={onChange} />
        </div>
        <div className="min-w-0 overflow-x-auto [&>*]:h-full">
          <DeviceFrame title="Keyboard" data-testid="device-keyboard">
            <Keyboard enabled={enabled} onNoteOn={onNoteOn} onNoteOff={onNoteOff} compact />
          </DeviceFrame>
        </div>
        <div className="min-w-0 [&>*]:h-full">
          <DeviceFrame title="MIDI" data-testid="device-midi">
            <MidiControls
              enabled={enabled}
              surface={surface}
              onNoteOn={onMidiNoteOn}
              onNoteOff={onNoteOff}
            >
              <MidiMapPanel enabled={enabled} surface={surface} />
            </MidiControls>
          </DeviceFrame>
        </div>
        <div className="min-w-0 [&>*]:h-full">
          <LiveInputControls enabled={enabled} {...liveInput} />
        </div>
        <div className="min-w-0 [&>*]:h-full">
          <MasterControls enabled={enabled} settings={settings} onChange={onChange} />
        </div>
      </div>
    </section>
  )
}
