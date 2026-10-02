import { useEffect, useEffectEvent, useMemo, useState, type CSSProperties, type ReactNode } from 'react'

import { parsePushPortName, type ControlSurface, type StorageLike } from '@kieranklaassen/live-mix'
import { DeviceFrame, type MeterSource } from '@kieranklaassen/live-mix/react'

import type { PluginBuffer, PluginHostState } from '@/audio/plugin-host'
import { BRUSH_PINNED_INSERTS, MASTER_PINNED_INSERTS, type LiveEngine } from '@/audio/live-engine'
import ChordsPanel, { type ChordTools } from './chords-panel'
import EffectChain from './effect-picker'
import type { PresetPreview } from './instrument-picker'
import InstrumentRack, { CHAIN_PANEL, LIST_FRAME, instrumentChoices } from './instrument-rack'
import Keyboard from './keyboard'
import LiveInputControls, { type LiveInputPanelProps } from './live-input-controls'
import MidiControls from './midi-controls'
import MidiMapCell, { type MidiMapLink } from './midi-map-cell'
import MixView, { MixSide, type MixProps } from './mixer'
import PlayToolsBar, { type PlayTools } from './play-tools-bar'
import PluginsPanel from './plugins-panel'
import PushPanel from './push-panel'
import ReverbControls, { MasterControls, type ReverbSettings } from './reverb-controls'
import { Flow, FlowLegend, Hint, InBlock, Level, OutBlock, useStripLevel } from './signal-flow'
import type { PushHandle } from './use-push'
import { useRenderCount } from './use-render-count'
import { STRIP_VIEWS, type StripView } from './workstation-layout'

export type { LiveInputPanelProps }

/**
 * The channels whose devices the strip can show, in signal order: three that
 * make sound and the Master they all run into. The ids are what the rest of
 * the app calls them; the labels say what each one is to the person playing.
 */
export const DEVICE_CHANNELS = [
  { id: 'instrument', label: 'Keys' },
  { id: 'sound', label: 'Strokes' },
  { id: 'input', label: 'Mic' },
  { id: 'master', label: 'Master' },
] as const

/** Each channel's label by its id, for the words of a picker opened on it. */
const CHANNEL_LABELS = Object.fromEntries(
  DEVICE_CHANNELS.map((channel) => [channel.id, channel.label]),
) as Record<(typeof DEVICE_CHANNELS)[number]['id'], string>

/** What arrives at the Master: every channel in front of it. */
const MASTER_SOURCES = DEVICE_CHANNELS.filter((channel) => channel.id !== 'master')

/** The two views of the bar, as the switch above the channel list names them. */
const VIEW_LABELS: Record<StripView, string> = { chain: 'Chain', mix: 'Mix' }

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
  /** `gone`: the key's keyboard went away with the key down. */
  onMidiNoteOff: (noteId: number, gone?: boolean) => void
  /** A MIDI keyboard's sustain pedal went down or came up. */
  onMidiSustain?: (down: boolean) => void
  /** Where the MIDI block keeps its choice, so a keyboard is back on the next visit. */
  storage?: StorageLike | null
  /** Latch and scale lock: the Play block, between the keys and MIDI and the chords. */
  play: PlayTools
  /** Generated chords, a note source in front of the instrument. */
  chords: ChordTools
  /** Where MIDI control events land; the map panel edits its table. */
  surface: ControlSurface
  /** MIDI Map mode, where a controller is given to a control; left out, the MIDI block has no way into it. */
  midiMap?: MidiMapLink
  /** An Ableton Push as a note source and control surface; left out, the strip has no Push block. */
  push?: PushHandle | null
  liveInput: LiveInputPanelProps
  instrumentId: string
  instrumentLoadingId: string | null
  instrumentError: string | null
  onInstrumentChange: (id: string, params?: Readonly<Record<string, number>>) => void
  /** Hearing an instrument's preset before it is loaded, from the instrument picker. */
  presetPreview?: PresetPreview | null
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
  /**
   * What the bar shows: one channel as a signal chain, or every channel as a
   * mixer strip. The page keeps it (and a height for each); left out, the
   * strip keeps its own.
   */
  view?: StripView
  onViewChange?: (view: StripView) => void
  /** The painted sounds and the keys' level and pan, for the Mix view. */
  mix: MixProps
  /** The desktop app's plug-in host; with it the strip gains a Plug-ins tab. */
  plugins?: PluginsProps | null
  /** The strip's height in cells of the shell's module, title row included. */
  rows: number
  className?: string
  style?: CSSProperties
  children?: ReactNode
}

/** A connected Push plays through its own script: its ports leave the MIDI picker. */
const isPushPort = (name: string): boolean => parsePushPortName(name) !== null

/** Rows of the module the legend under the channel list wants free; with one, it lies on a single row. */
const LEGEND_ROWS = 2
/** The view switch is the first row of the left column. */
const SWITCH_ROWS = 1

/** A knob cell is three rows of the module; the title bar and the strip's top rule come off first. */
export function knobRows(stripRows: number): number {
  return Math.max(1, Math.floor((stripRows - 1) / 3))
}

/** Every stroke of one sound runs through this chain, after the stroke's own level. */
function SoundChain({
  live,
  sound,
  onSoundNeeded,
  channelLabel,
  out,
}: {
  live: LiveEngine
  sound: ActiveSound
  onSoundNeeded?: (sound: ActiveSound) => void
  /** The channel as the person knows it. */
  channelLabel: string
  /** The block the chain ends in. */
  out: ReactNode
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
      <Flow kind="audio" />
      {track && (
        <>
          <EffectChain
            key={sound.sampleId}
            strip={track}
            live={live}
            channel="sound"
            channelLabel={channelLabel}
            pinned={BRUSH_PINNED_INSERTS}
            panelProps={CHAIN_PANEL}
            data-testid="sound-chain"
          />
          <Flow kind="audio" />
        </>
      )}
      {out}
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
  onMidiSustain,
  storage = null,
  play,
  chords,
  surface,
  midiMap,
  push = null,
  liveInput,
  instrumentId,
  instrumentLoadingId,
  instrumentError,
  onInstrumentChange,
  presetPreview = null,
  sound,
  onSoundNeeded,
  channel: shownChannel,
  onChannelChange,
  view: shownView,
  onViewChange,
  mix,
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
  const [ownView, setOwnView] = useState<StripView>('chain')
  const view = shownView ?? ownView
  const setView = (next: StripView) => {
    setOwnView(next)
    onViewChange?.(next)
  }
  // The rows left under the view switch and the channel list, for the legend.
  const legendRows = rows - SWITCH_ROWS - tabs.length
  // What the chain draws; nothing while the mix shows in its place.
  const open = view === 'chain' ? shown : null
  const keys = open === 'instrument'
  // The Keys strip of the mix is named after what the keys play.
  const registry = live?.engine.devices ?? null
  const pluginCount = plugins?.state.plugins.length ?? 0
  const instrumentName = useMemo(
    () =>
      instrumentChoices(registry ? registry.list() : undefined).find(
        (choice) => choice.id === instrumentId,
      )?.name ?? 'Instrument',
    // A scan changes what the registry offers.
    [registry, instrumentId, pluginCount],
  )

  // What each channel sends on: a tap on its strip's output, read by the
  // meters in the channel list and in the Out block. A sound's track comes a
  // moment after the sound is picked, so the strip follows the engine's renders.
  useRenderCount(live)
  const soundStrip = live && sound ? (live.brushTrack(sound.sampleId)?.track.strip ?? null) : null
  const levels: Record<DeviceChannel, MeterSource | null> = {
    instrument: useStripLevel(live?.synth.strip ?? null),
    sound: useStripLevel(soundStrip),
    input: useStripLevel(live?.input.strip ?? null),
    master: live?.engine.master ?? null,
  }
  const out = (id: DeviceChannel) => {
    const { label } = DEVICE_CHANNELS.find((entry) => entry.id === id)!
    return (
      <OutBlock
        channel={id}
        name={label}
        level={levels[id]}
        onShowMaster={id === 'master' ? undefined : () => show('master')}
      />
    )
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
        <div className="flex w-[120px] shrink-0 flex-col border-r border-al-border">
          <div
            role="tablist"
            aria-label="View"
            className="flex h-5 shrink-0 border-b border-al-border"
          >
            {STRIP_VIEWS.map((id) => (
              <button
                key={id}
                type="button"
                role="tab"
                id={`strip-view-${id}`}
                aria-selected={view === id}
                aria-controls={id === 'mix' ? 'device-mix' : 'device-chain'}
                title={
                  id === 'mix'
                    ? 'Every channel as a mixer strip: level, pan, mute and solo'
                    : 'One channel left to right: its source, each effect, then where it goes'
                }
                onClick={() => setView(id)}
                className={`al-cell flex-1 last:border-r-0 ${view === id ? 'al-cell--on' : ''}`}
                data-testid={`strip-view-${id}`}
              >
                {VIEW_LABELS[id]}
              </button>
            ))}
          </div>
          {view === 'mix' && <MixSide live={live} channels={mix.channels} rows={rows - SWITCH_ROWS} />}
          <div
            role="tablist"
            aria-label="Channel"
            aria-orientation="vertical"
            hidden={view !== 'chain'}
            className={view === 'chain' ? 'flex min-h-0 flex-1 flex-col overflow-y-auto' : 'hidden'}
            data-testid="device-tabs"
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
                className={`al-tab gap-1.5 ${shown === id ? 'al-tab--on' : ''}`}
                data-testid={`device-tab-${id}`}
              >
                <span className="min-w-0 flex-1 truncate">{label}</span>
                {id !== PLUGINS_TAB.id && (
                  // The level is for the eye; the Out block's meter is the one that is announced.
                  <span aria-hidden="true" className="w-[30px] shrink-0">
                    <Level source={levels[id]} label={`${label} level`} data-testid={`channel-level-${id}`} />
                  </span>
                )}
              </button>
            ))}
          </div>
          {view === 'chain' && legendRows >= 1 && <FlowLegend inline={legendRows < LEGEND_ROWS} />}
        </div>
        {view === 'mix' && (
          <MixView
            live={live}
            {...mix}
            instrument={instrumentName}
            mic={{
              on: liveInput.input.enabled,
              monitor: liveInput.input.monitor,
              level: liveInput.input.level,
              pan: liveInput.input.pan,
              onMonitorChange: liveInput.onMonitorChange,
              onLevelChange: liveInput.onLevelChange,
              onPanChange: liveInput.onPanChange,
            }}
            master={{
              level: settings.masterGain,
              onLevelChange: (level) => onChange('masterGain', level),
            }}
            meters={{ keys: levels.instrument, mic: levels.input }}
            onOpenChain={(id) => {
              show(id)
              setView('chain')
            }}
          />
        )}
        {/* The chain stays mounted under the mix: its note sources go on playing. */}
        <div
          role="tabpanel"
          id="device-chain"
          aria-labelledby={`device-tab-${shown}`}
          hidden={view !== 'chain'}
          className={`al-chain min-w-0 flex-1 overflow-x-auto ${view === 'chain' ? 'flex' : 'hidden'}`}
          style={{ '--lm-rack-rows': knobRows(rows) } as CSSProperties}
          data-testid="device-chain"
          data-channel={shown}
        >
          {/*
            The note sources are the start of the Keys channel. They stay
            mounted while another channel shows: the computer keys are bound
            by the keyboard and the MIDI port is held by its picker, and both
            go on playing the instrument whatever the strip shows.
          */}
          <div className={keys ? 'contents' : 'hidden'} hidden={!keys} data-testid="note-sources">
            <DeviceFrame title="Keyboard" className="w-60 shrink-0" data-testid="device-keyboard">
              <Keyboard
                enabled={enabled}
                onNoteOn={onNoteOn}
                onNoteOff={onNoteOff}
                compact
                computerKeys={play.computerKeys}
                lock={play.scaleOn ? play.scale : null}
                latched={play.latched}
              />
            </DeviceFrame>
            <DeviceFrame
              title="MIDI"
              // The mapping table is longer than the strip is tall: it scrolls under the title.
              className={`w-40 shrink-0 ${LIST_FRAME} [&>:last-child]:overflow-y-auto`}
              data-testid="device-midi"
            >
              <MidiControls
                enabled={enabled}
                surface={surface}
                onNoteOn={onMidiNoteOn}
                onNoteOff={onMidiNoteOff}
                onSustain={onMidiSustain}
                storage={storage}
                hidePort={push?.status.midi === 'on' ? isPushPort : undefined}
              >
                {midiMap && <MidiMapCell {...midiMap} />}
              </MidiControls>
            </DeviceFrame>
            {push && (
              <DeviceFrame
                title="Push"
                className={`w-60 shrink-0 ${LIST_FRAME} [&>:last-child]:overflow-y-auto`}
                data-testid="device-push"
              >
                <PushPanel enabled={enabled} connection={push.connection} status={push.status} />
              </DeviceFrame>
            )}
          </div>
          {keys && (
            <>
              <Flow kind="notes" />
              <DeviceFrame title="Play" className="w-[120px] shrink-0" data-testid="device-play">
                <PlayToolsBar {...play} />
              </DeviceFrame>
              <Flow kind="notes" />
              <ChordsPanel enabled={enabled} {...chords} />
              <Flow kind="notes" />
              <InstrumentRack
                live={live}
                instrumentId={instrumentId}
                loadingId={instrumentLoadingId}
                error={instrumentError}
                onInstrumentChange={onInstrumentChange}
                // A scan changes what the registry offers; the list is read again.
                pluginCount={pluginCount}
                between={<Flow kind="audio" />}
                channelLabel={CHANNEL_LABELS.instrument}
                preview={presetPreview}
              />
              <Flow kind="audio" />
              {out('instrument')}
            </>
          )}
          {open === 'sound' &&
            (live && sound ? (
              <SoundChain
                live={live}
                sound={sound}
                onSoundNeeded={onSoundNeeded}
                channelLabel={CHANNEL_LABELS.sound}
                out={out('sound')}
              />
            ) : (
              <Hint>
                {live
                  ? 'Pick a sound in the browser or the mix to give it its own effects.'
                  : 'Pick a sound to give it its own effects.'}
              </Hint>
            ))}
          {open === 'input' && (
            <>
              <div className="w-[420px] shrink-0 [&>*]:h-full">
                <LiveInputControls enabled={enabled} {...liveInput} />
              </div>
              <Flow kind="audio" />
              {live && (
                <>
                  <EffectChain
                    strip={live.input}
                    live={live}
                    channel="input"
                    channelLabel={CHANNEL_LABELS.input}
                    panelProps={CHAIN_PANEL}
                    data-testid="input-chain"
                  />
                  <Flow kind="audio" />
                </>
              )}
              {out('input')}
            </>
          )}
          {open === 'master' && (
            <>
              <InBlock sources={MASTER_SOURCES} onShow={show} />
              <Flow kind="audio" />
              <div className="w-40 shrink-0 [&>*]:h-full">
                <MasterControls enabled={enabled} settings={settings} onChange={onChange} />
              </div>
              <Flow kind="audio" />
              <div className="w-40 shrink-0 [&>*]:h-full">
                <ReverbControls enabled={enabled} settings={settings} onChange={onChange} />
              </div>
              <Flow kind="audio" />
              {live && (
                <>
                  <EffectChain
                    strip={live.engine.master}
                    live={live}
                    channel="master"
                    channelLabel={CHANNEL_LABELS.master}
                    // The plate has a panel of its own in front of the chain.
                    after="Reverb"
                    pinned={MASTER_PINNED_INSERTS}
                    panelProps={CHAIN_PANEL}
                    data-testid="master-chain"
                  />
                  <Flow kind="audio" />
                </>
              )}
              {out('master')}
            </>
          )}
          {open === 'plugins' && plugins && <PluginsPanel {...plugins} />}
        </div>
      </div>
    </section>
  )
}
