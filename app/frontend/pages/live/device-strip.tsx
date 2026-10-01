import { useEffect, useEffectEvent, useState, type CSSProperties, type ReactNode } from 'react'

import type { ControlSurface } from '@kieranklaassen/live-mix'
import { DeviceChainView, DeviceFrame } from '@kieranklaassen/live-mix/react'

import type { ContextLatency } from '@/audio/latency'
import type { PluginBuffer, PluginHostState } from '@/audio/plugin-host'
import type { RoundTripMeasurement } from '@/audio/latency-probe'
import { BRUSH_PINNED_INSERTS, MASTER_PINNED_INSERTS, type LiveEngine } from '@/audio/live-engine'
import ChordsPanel, { type ChordTools } from './chords-panel'
import InstrumentRack, { STRIP_KNOB_SIZE } from './instrument-rack'
import Keyboard from './keyboard'
import LiveInputControls, { type LiveInputState } from './live-input-controls'
import MidiControls from './midi-controls'
import MidiMapPanel from './midi-map-panel'
import PlayToolsBar, { type PlayTools } from './play-tools-bar'
import PluginsPanel from './plugins-panel'
import ReverbControls, { MasterControls, type ReverbSettings } from './reverb-controls'
import { useRenderCount } from './use-render-count'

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

/** The channels whose devices the strip can show, in signal order. */
export const DEVICE_CHANNELS = [
  { id: 'instrument', label: 'Instrument' },
  { id: 'sound', label: 'Sound' },
  { id: 'input', label: 'Input' },
  { id: 'master', label: 'Master' },
] as const

/** The desktop app's extra tab: what its plug-in host found. Not a channel, so it sits last. */
export const PLUGINS_TAB = { id: 'plugins', label: 'Plug-ins' } as const

export type DeviceChannel = (typeof DEVICE_CHANNELS)[number]['id']

/** The plug-in host as the strip shows it; absent in a browser tab. */
export interface PluginsProps {
  state: PluginHostState
  onScan: (fresh: boolean) => void
  onBufferChange: (buffer: PluginBuffer) => void
}

/** The painted sound the Sound channel edits: the selected stroke's, else the brush's. */
export interface ActiveSound {
  sampleId: number
  name: string
  /** Brush colour index, once the sound has one. */
  colour: number | null
}

interface DeviceStripProps {
  enabled: boolean
  /** Null until audio has started. */
  live: LiveEngine | null
  settings: ReverbSettings
  onChange: (field: keyof ReverbSettings, value: number) => void
  onNoteOn: (noteId: number, frequency: number) => void
  onMidiNoteOn: (noteId: number, frequency: number, gain: number) => void
  onNoteOff: (noteId: number) => void
  onMidiNoteOff: (noteId: number) => void
  /** Latch and scale lock, between the keys and MIDI and the instrument. */
  play: PlayTools
  /** Generated chords, a note source in front of the instrument. */
  chords: ChordTools
  /** Where MIDI control events land; the map panel edits its table. */
  surface: ControlSurface
  liveInput: LiveInputPanelProps
  instrumentId: string
  instrumentLoadingId: string | null
  instrumentError: string | null
  onInstrumentChange: (id: string) => void
  sound: ActiveSound | null
  /**
   * The Sound channel is showing a sound that has no track yet (a brush not
   * painted with so far): give it one, so effects can be set up first.
   */
  onSoundNeeded?: (sound: ActiveSound) => void
  /**
   * The channel whose devices show, when the page keeps it (the browser's
   * chains load onto it); left out, the strip keeps its own.
   */
  channel?: DeviceChannel
  onChannelChange?: (channel: DeviceChannel) => void
  /** The desktop app's plug-in host; with it the strip gains a Plug-ins tab. */
  plugins?: PluginsProps | null
  /** The strip's height in cells of the shell's module, title row included. */
  rows: number
  className?: string
  style?: CSSProperties
  children?: ReactNode
}

const CHAIN_PANEL = { knobSize: STRIP_KNOB_SIZE } as const

/** A knob cell is three rows of the module; the title bar and the strip's top rule come off first. */
export function knobRows(stripRows: number): number {
  return Math.max(1, Math.floor((stripRows - 1) / 3))
}

function Hint({ children }: { children: ReactNode }) {
  return <p className="w-60 shrink-0 p-1.5 text-[10px] leading-4 text-al-dim">{children}</p>
}

/** Every stroke of one sound runs through this chain, after the stroke's own level. */
function SoundChain({
  live,
  sound,
  onSoundNeeded,
}: {
  live: LiveEngine
  sound: ActiveSound
  onSoundNeeded?: (sound: ActiveSound) => void
}) {
  // The track exists from the first stroke. Before that the arrangement is
  // asked for one, and the chain shows once the engine has made it.
  useRenderCount(live)
  const track = live.brushTrack(sound.sampleId)?.track ?? null
  const askForTrack = useEffectEvent(() => onSoundNeeded?.(sound))
  useEffect(() => {
    if (!track) askForTrack()
  }, [track, sound.sampleId])
  return (
    <>
      <DeviceFrame title={sound.name} className="w-[120px] shrink-0" data-testid="device-sound">
        <div className="flex items-start gap-1.5 p-1.5 text-[10px] leading-4 text-al-dim">
          <span
            aria-hidden="true"
            className="mt-1 size-2 shrink-0 rounded-full border border-al-hairline"
            style={
              sound.colour
                ? { background: `var(--lm-brush-${sound.colour})`, borderColor: 'transparent' }
                : undefined
            }
          />
          Effects on every stroke of this sound.
        </div>
      </DeviceFrame>
      {track && (
        <DeviceChainView
          key={sound.sampleId}
          strip={track}
          pinned={BRUSH_PINNED_INSERTS}
          panelProps={CHAIN_PANEL}
          addLabel="Add effect…"
          className="shrink-0"
          data-testid="sound-chain"
        />
      )}
    </>
  )
}

export default function DeviceStrip({
  enabled,
  live,
  settings,
  onChange,
  onNoteOn,
  onMidiNoteOn,
  onNoteOff,
  onMidiNoteOff,
  play,
  chords,
  surface,
  liveInput,
  instrumentId,
  instrumentLoadingId,
  instrumentError,
  onInstrumentChange,
  sound,
  onSoundNeeded,
  channel: shownChannel,
  onChannelChange,
  plugins = null,
  rows,
  className = '',
  style,
  children,
}: DeviceStripProps) {
  const [ownChannel, setOwnChannel] = useState<DeviceChannel>('instrument')
  const channel = shownChannel ?? ownChannel
  const setChannel = (next: DeviceChannel) => {
    setOwnChannel(next)
    onChannelChange?.(next)
  }
  // The Plug-ins tab is the strip's own: the page's channel stays the one a
  // chain from the browser loads onto.
  const [pluginsShown, setPluginsShown] = useState(false)
  const shown = plugins && pluginsShown ? PLUGINS_TAB.id : channel
  const tabs = plugins ? [...DEVICE_CHANNELS, PLUGINS_TAB] : DEVICE_CHANNELS
  const show = (id: (typeof tabs)[number]['id']) => {
    setPluginsShown(id === PLUGINS_TAB.id)
    if (id !== PLUGINS_TAB.id) setChannel(id)
  }

  return (
    <section
      className={`workstation-region border-t border-al-rule bg-al-panel ${className}`}
      style={style}
      data-testid="device-strip"
      data-fill-block-end=""
      aria-label="Devices"
    >
      {children}
      <div className="flex h-full min-h-0">
        <div
          role="tablist"
          aria-label="Channel"
          aria-orientation="vertical"
          className="flex w-20 shrink-0 flex-col overflow-y-auto border-r border-al-border"
        >
          {tabs.map(({ id, label }) => (
            <button
              key={id}
              type="button"
              role="tab"
              id={`device-tab-${id}`}
              aria-selected={shown === id}
              aria-controls="device-chain"
              onClick={() => show(id)}
              className={`al-tab ${shown === id ? 'al-tab--on' : ''}`}
              data-testid={`device-tab-${id}`}
            >
              {label}
            </button>
          ))}
        </div>
        <div
          role="tabpanel"
          id="device-chain"
          aria-labelledby={`device-tab-${shown}`}
          className="flex min-w-0 flex-1 overflow-x-auto"
          style={{ '--lm-rack-rows': knobRows(rows) } as CSSProperties}
          data-testid="device-chain"
          data-channel={shown}
        >
          {shown === 'instrument' && (
            <>
              <ChordsPanel enabled={enabled} {...chords} />
              <InstrumentRack
                live={live}
                instrumentId={instrumentId}
                loadingId={instrumentLoadingId}
                error={instrumentError}
                onInstrumentChange={onInstrumentChange}
                // A scan changes what the registry offers; the list is read again.
                pluginCount={plugins?.state.plugins.length ?? 0}
              />
            </>
          )}
          {shown === 'sound' &&
            (live && sound ? (
              <SoundChain live={live} sound={sound} onSoundNeeded={onSoundNeeded} />
            ) : (
              <Hint>
                {live
                  ? 'Pick a sound in the browser or the mix to give it its own effects.'
                  : 'Start audio, then pick a sound to give it its own effects.'}
              </Hint>
            ))}
          {shown === 'input' && (
            <>
              <div className="w-80 shrink-0 [&>*]:h-full">
                <LiveInputControls enabled={enabled} {...liveInput} />
              </div>
              {live && (
                <DeviceChainView
                  strip={live.input}
                  panelProps={CHAIN_PANEL}
                  addLabel="Add effect…"
                  className="shrink-0"
                  data-testid="input-chain"
                />
              )}
            </>
          )}
          {shown === 'master' && (
            <>
              <div className="w-40 shrink-0 [&>*]:h-full">
                <MasterControls enabled={enabled} settings={settings} onChange={onChange} />
              </div>
              <div className="w-40 shrink-0 [&>*]:h-full">
                <ReverbControls enabled={enabled} settings={settings} onChange={onChange} />
              </div>
              {live && (
                <DeviceChainView
                  strip={live.engine.master}
                  pinned={MASTER_PINNED_INSERTS}
                  panelProps={CHAIN_PANEL}
                  addLabel="Add effect…"
                  className="shrink-0"
                  data-testid="master-chain"
                />
              )}
            </>
          )}
          {shown === 'plugins' && plugins && <PluginsPanel {...plugins} />}
        </div>
        <div className="w-[280px] shrink-0 overflow-x-auto border-l border-al-border [&>*]:h-full">
          <DeviceFrame title="Keyboard" data-testid="device-keyboard">
            <PlayToolsBar {...play} />
            <Keyboard
              enabled={enabled}
              onNoteOn={onNoteOn}
              onNoteOff={onNoteOff}
              compact
              lock={play.scaleOn ? play.scale : null}
              latched={play.latched}
            />
          </DeviceFrame>
        </div>
        <div className="w-60 shrink-0 [&>*]:h-full">
          <DeviceFrame title="MIDI" data-testid="device-midi">
            <MidiControls
              enabled={enabled}
              surface={surface}
              onNoteOn={onMidiNoteOn}
              onNoteOff={onMidiNoteOff}
            >
              <MidiMapPanel enabled={enabled} surface={surface} />
            </MidiControls>
          </DeviceFrame>
        </div>
      </div>
    </section>
  )
}
