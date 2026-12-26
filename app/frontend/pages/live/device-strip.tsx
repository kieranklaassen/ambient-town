import { useContext, useEffect, useEffectEvent, useLayoutEffect, useMemo, useRef, useState, type ComponentProps, type CSSProperties, type ReactNode } from 'react'

import { parsePushPortName, type ControlSurface, type StorageLike } from '@kieranklaassen/live-mix'
import { DeviceFrame, infoProps, infoText, KeptSheet, LiveMixContext, LiveMixProvider, type MeterSource, SheetPart, Tick } from '@kieranklaassen/live-mix/react'

import { soundStripOwner } from '@/audio/arrangement-score'
import { playsLow } from '@/audio/families'
import type { PluginBuffer, PluginHostState } from '@/audio/plugin-host'
import { BRUSH_PINNED_INSERTS, type LiveEngine } from '@/audio/live-engine'
import ChordsPanel, { type ChordTools } from './chords-panel'
import { useChainFit, useChainReach } from './chain-fit'
import { useRevealAdded } from './chain-reveal'

import BarPlaces, { inputPlaceNote, type BarPlace } from './bar-places'
import { useEdgeScroll } from './effect-drag'
import EffectChain from './effect-picker'
import type { EffectPreview } from './effect-presets'
import { keyLine, keysLine } from './info-keys'
import type { PresetPreview } from './instrument-picker'
import InstrumentRack, { CHAIN_PANEL, instrumentChoices } from './instrument-rack'
import Keyboard from './keyboard'
import LiveInputControls, { type LiveInputPanelProps } from './live-input-controls'
import SecondInputControls from './second-input-controls'
import MidiControls, { type MidiLink } from './midi-controls'
import MidiMapCell, { type MidiMapLink } from './midi-map-cell'
import MixView, { MixActs, soundsOf, soundsText, type MixChannel, type MixProps } from './mixer'
import { PeakWatch } from './peak-holds'
import NotesBlock, { type NoteMakerTools } from './notes-block'
import { PanelAction, PanelStands, PanelStatus } from './panel-parts'
import GlassBlock from './glass/glass-block'
import { GlassToggle } from './glass/glass-toggle'
import type { GlassPlay } from './glass/use-glass'
import PlayToolsBar, { type PlayTools, VOICE_TAKES, voiceInfo } from './play-tools-bar'
import PluginsPanel from './plugins-panel'
import PushPanel from './push-panel'
import type { RandomizeTools } from './randomize'
import TuningBlock from './tuning-block'
import type { TuningChoice } from './tuning-picker'
import RandomizeBlock from './randomize-block'
import RecordPanel, { type RecordTools } from './record-panel'
import MasterControls, { type MasterSettings } from './master-controls'
import { BarFoldCell } from './shell-cells'
import { Hint, InBlock, OutBlock, useStripLevel } from './signal-flow'
import SoundPick, { type SoundPickSamples } from './sound-pick'
import { UprightPlates, plateZoom, standsUpright } from './upright-plates'
import type { PushHandle } from './use-push'
import { useRenderCount } from './use-render-count'
import { SwitchedOffLine } from './station-offer'
import { DEFAULT_STRIP_VIEW, type StripView } from './workstation-layout'

export type { LiveInputPanelProps }

/**
 * The channels whose devices the strip can show, in signal order: three that
 * make sound and the Master they all run into. The ids are what the rest of
 * the app calls them; the labels say what each one is to the person playing.
 */
export const DEVICE_CHANNELS = [
  { id: 'instrument', label: 'Keys' },
  { id: 'sound', label: 'Sound' },
  { id: 'input', label: 'Mic' },
  { id: 'master', label: 'Master' },
] as const

/** Each channel's label by its id, for the words of a picker opened on it. */
const CHANNEL_LABELS = Object.fromEntries(
  DEVICE_CHANNELS.map((channel) => [channel.id, channel.label]),
) as Record<(typeof DEVICE_CHANNELS)[number]['id'], string>

/**
 * What arrives at the Master: every channel in front of it. All the painted
 * sounds arrive there together, so their row says Sounds, while the channel it
 * shows is that of the one in hand.
 */
const MASTER_SOURCES = DEVICE_CHANNELS.filter((channel) => channel.id !== 'master').map((channel) =>
  channel.id === 'sound'
    ? {
        ...channel,
        label: 'Sounds',
        title: 'Show the chain of the sound in hand',
        info: 'Every painted sound, each through a chain of its own, plays into the Master here. A press shows the chain of the sound in hand; with none in hand it lists the sounds to pick from.',
      }
    : channel,
)

/** The two views of the bar, as the switch above the channel list names them. */
/** The desktop app's extra tab: what its plug-in host found. Not a channel, so it sits last. */
export const PLUGINS_TAB = { id: 'plugins', label: 'Plug-ins' } as const

export type DeviceChannel = (typeof DEVICE_CHANNELS)[number]['id']

/** What the info view says about the list of channels over a chain: whose the chain is, and how to show another. */
const HERE_INFO: Record<DeviceChannel | typeof PLUGINS_TAB.id, { title: string; text: string; list: string }> = {
  instrument: {
    title: 'Keys chain',
    text: 'You are in the chain of the Keys: the on-screen keys, a MIDI keyboard, a Push and the chords, through the instrument and its effects.',
    list: 'The list opens the chain of another channel.',
  },
  sound: {
    title: 'Sound chain',
    text: 'You are in the chain of one painted sound: every stroke of it runs through these effects. It is the sound of the selected stroke, else of the brush.',
    list: 'The list opens the chain of another sound or channel.',
  },
  input: {
    title: 'Mic chain',
    text: 'You are in the chain of the live input: a microphone or an instrument on the audio input of the computer.',
    list: 'The list opens the chain of another channel.',
  },
  master: {
    title: 'Master chain',
    text: 'You are in the chain of the Master: every channel added together, through the reverb, on the way to the speakers.',
    list: 'The list opens the chain of another channel.',
  },
  plugins: {
    title: 'Plug-ins',
    text: 'Not a channel: the VST3 and Audio Unit plug-ins the desktop app found, which the instrument list and every Add effect list offer.',
    list: 'The list opens the chain of a channel.',
  },
}

/** The plug-in host as the strip shows it; absent in a browser tab. */
export interface PluginsProps {
  state: PluginHostState
  onScan: (fresh: boolean) => void
  /** Give one plug-in a scan could not load, or left out, another go. */
  onRetry: (file: string) => void
  /** End the scan that is running, keeping what it found. */
  onStop: () => void
  onBufferChange: (buffer: PluginBuffer) => void
}

/** The painted sound the Sound channel edits: the selected stroke's, else the brush's. */
export interface ActiveSound {
  sampleId: number
  name: string
  /** Brush colour index, once the sound has one. */
  colour: number | null
}

/** The colour of a sound's strokes, as a value of CSS, once it has one. */
const hueOf = (sound: ActiveSound): string | undefined => (sound.colour ? `var(--lm-brush-${sound.colour})` : undefined)

interface DeviceStripProps {
  enabled: boolean
  /**
   * Whether the keys, a MIDI keyboard and the chords have an instrument to play. Left out, as
   * `enabled`: there is one once audio has started. A remote has no audio of its own and plays the
   * main station's instrument, so the page sets it there.
   */
  playable?: boolean
  /** Null until audio has started. */
  live: LiveEngine | null
  settings: MasterSettings
  onChange: (field: keyof MasterSettings, value: number) => void
  onNoteOn: (noteId: number, frequency: number) => void
  onMidiNoteOn: (noteId: number, frequency: number, gain: number) => void
  onNoteOff: (noteId: number) => void
  /** `gone`: the key's keyboard went away with the key down. */
  onMidiNoteOff: (noteId: number, gone?: boolean) => void
  /** A keyboard's wheel or pressure on a key that is down, and the way in for a controller of fingers. */
  onMidiHand?: ComponentProps<typeof MidiControls>['onHand']
  midiFingersFor?: ComponentProps<typeof MidiControls>['fingersFor']
  /** A MIDI keyboard's sustain pedal went down or came up. */
  onMidiSustain?: (down: boolean) => void
  /** The middle or the left pedal of a MIDI keyboard was pressed: Keep. */
  onMidiKeep?: () => void
  /** How MIDI stands, and the press that connects it: MIDI Map offers it where nothing is connected. */
  onMidiLinkChange?: (link: MidiLink) => void
  /** Where the MIDI block keeps its choice, so a keyboard is back on the next visit. */
  storage?: StorageLike | null
  /** Latch and scale lock: the Play block, between the keys and MIDI and the chords. */
  play: PlayTools
  /** The glass, to stand in the Keys chain; left out, it is offered nowhere here. */
  glass?: GlassPlay
  /** Generated chords, a note source in front of the instrument. */
  chords: ChordTools
  /** The note maker between the chords and the instrument; left out, the chain has no Notes block. */
  notes?: NoteMakerTools
  /** Where MIDI control events land; the map panel edits its table. */
  surface: ControlSurface
  /** MIDI Map mode, where a controller is given to a control; left out, the MIDI block has no way into it. */
  midiMap?: MidiMapLink
  /** An Ableton Push as a note source and control surface; left out, the strip has no Push block. */
  push?: PushHandle | null
  liveInput: LiveInputPanelProps
  /** Record, beside Input in the chain of the live input: its mode cells and each mode's tools. Left out, the chain has no such block. */
  record?: RecordTools
  instrumentId: string
  instrumentLoadingId: string | null
  instrumentError: string | null
  /** The made instrument the piece plays: what to say of it under the instrument, and whether it is missing here. Null where it plays none. */
  madeInstrument?: { line: string; missing: boolean } | null
  onInstrumentChange: (id: string, params?: Readonly<Record<string, number>>) => void
  /** Hearing an instrument's preset before it is loaded, from the instrument picker. */
  presetPreview?: PresetPreview | null
  /** Hearing an effect on one of its own presets before it is loaded, from the effect's preset list. */
  effectPreview?: EffectPreview | null
  sound: ActiveSound | null
  /** What kind of sound that is, where it is known: its tab wears the sign of it. */
  soundKind?: MixChannel['kind']
  /**
   * The Sound channel is showing a sound that has no track yet (a brush not
   * painted with so far): give it one, so effects can be set up first.
   */
  onSoundNeeded?: (sound: ActiveSound) => void
  /**
   * What is left to chance about a stroke: the first block of a painted sound's chain, left of its
   * effects. Left out, the chain starts at its effects.
   */
  randomize?: RandomizeTools
  /** The tuning of the Keys' instrument alone, and of the painted sound whose chain shows; left out, neither can be chosen here. */
  keysTuning?: TuningChoice | null
  soundTuning?: TuningChoice | null
  /**
   * The channel whose devices show, when the page keeps it (the browser's
   * chains load onto it); left out, the strip keeps its own.
   */
  channel?: DeviceChannel
  onChannelChange?: (channel: DeviceChannel) => void
  /**
   * Counts the times the page itself asked for a channel's chain (a stroke
   * double-clicked, an agent's show_channel). The Plug-ins tab is the strip's
   * own and the page cannot see it: at each one it gives way to the channel.
   */
  chainAsked?: number
  /**
   * What the bar shows: one channel as a signal chain, or every channel as a
   * mixer strip. The page keeps it (and a height for each); left out, the
   * strip keeps its own.
   */
  view?: StripView
  onViewChange?: (view: StripView) => void
  /** The painted sounds and the keys' level and pan, for the Mix view. */
  mix: MixProps
  /**
   * The browser's Samples list, which the Sound place points to while no sound is in hand; left out
   * where there is no browser to show, the place only says where sounds come from.
   */
  samples?: SoundPickSamples
  /** The desktop app's plug-in host; with it the strip gains a Plug-ins tab. */
  plugins?: PluginsProps | null
  /** How high the view under the tabs is, in cells of the shell's module: the row of tabs is not counted. */
  rows: number
  /**
   * Whether the bar is open. Folded, the row of its tabs is all there is of it, and a tab
   * opens it there; everything in it stays as it is and goes on playing.
   * Left out, the bar is open and has no way to fold.
   */
  open?: boolean
  onOpenChange?: (open: boolean) => void
  /**
   * Focus mode, where the bar is the mixer brought up under the field: its
   * fold cell puts it away whole, with no row left behind.
   */
  foldsAway?: boolean
  /**
   * Whether the Mix is on screen, where the page knows better than the strip: the bar is put away
   * under the perform deck and in focus mode, on the view it showed last. Left out, it is on screen
   * whenever the bar is open on it.
   */
  mixShown?: boolean
  /**
   * A narrow shell: a chain has the whole width, and its own strip is left to the Mix.
   */
  narrow?: boolean
  className?: string
  style?: CSSProperties
  /** The strip takes what is left under its last whole row: so wherever no status bar lies under it. */
  fillsFoot?: boolean
  children?: ReactNode
}

/** A connected Push plays through its own script: its ports leave the MIDI picker. */
const isPushPort = (name: string): boolean => parsePushPortName(name) !== null

/**
 * From this many rows of chain the Live input block stands in its tall form, two columns that fit a phone's width.
 * Under it the block lies low in three: the tall form is not whole in fewer rows. The CSS turns at the same height
 * (`@container input (max-height: 269px)`).
 */
export const TALL_INPUT_ROWS = 15
/** How wide the Live input block is standing tall, as on a phone, and lying low, where its three columns need the room. */
const TALL_INPUT_PX = 380
const LOW_INPUT_PX = 572
/** The Second input beside it: one column standing tall, two lying low. */
const TALL_SECOND_PX = 300
const LOW_SECOND_PX = 420
/**
 * The page width under which Record gives way to its narrow form, so that the chain of the live input fits the bar
 * with the browser open: the strip, the input, Record, the Add effect place and Out, at 1440 wide and
 * up. Lying low the input is wider, and Record gives way sooner.
 */
const RECORD_TIGHT_UNDER = { tall: 1360, low: 1552 } as const

/**
 * From this many rows of chain Randomize stands its four amounts in one column, with Vary again and how often it
 * sounds each on a line under them, and is about half as wide. Under it they stand two by two: in thirteen rows the
 * square form has nothing to spare with a stroke selected, and with none the line that says to select one does not fit.
 */
export const SQUARE_RANDOMIZE_ROWS = 14

/** Under this many rows of view the head of a block is a lower one: what is under it needs the height more. */
const LOW_VIEW_ROWS = 12

/** Under this many rows of view the key, the scale and the tuning stand on one row, and Play is a little wider for it. */
const PLAY_ONE_ROW_ROWS = 8

/** A sound in the chain's channel picker: the sound's id behind this. */
const SOUND_KEY = 'sound:'
const soundKey = (sampleId: number): string => `${SOUND_KEY}${sampleId}`
/** The painted sounds' channel in the picker while no sound is in hand: its chain asks for one. */
const SOUND_LABEL = CHANNEL_LABELS.sound

/** A knob cell is three rows of the module; the title bar and the strip's top rule come off first. */
export function knobRows(stripRows: number): number {
  return Math.max(1, Math.floor((stripRows - 1) / 3))
}

/** Every stroke of one sound runs through this chain, after the stroke's own level. */
function SoundChain({
  live,
  sound,
  onSoundNeeded,
  randomize,
  tuning,
  squareRandomize,
  channelLabel,
  preview,
  out,
}: {
  live: LiveEngine
  sound: ActiveSound
  onSoundNeeded?: (sound: ActiveSound) => void
  /** What is left to chance about the sound's strokes: the block the chain starts with. */
  randomize?: RandomizeTools
  /** The tuning of the sound, where it plays notes: the block after that one. */
  tuning?: TuningChoice | null
  /** The bar has the rows for that block's square form. */
  squareRandomize: boolean
  /** The channel as the person knows it. */
  channelLabel: string
  /** Hearing an effect on one of its presets before it is loaded. */
  preview: EffectPreview | null
  /** The block the chain ends in. */
  out: ReactNode
}) {
  // The track exists from the first stroke. Before that the arrangement is
  // asked for one, and the chain shows once the engine has made it.
  useRenderCount(live)
  const track = live.brushTrack(sound.sampleId)?.track ?? null
  // A merged channel's effects are on the bus its sounds share, with no trim in front of them.
  const bus = track ? live.channelBus(sound.sampleId) : null
  // Right after a merge or a split the engine still has the chain where it was: an effect added to it now
  // would go on a strip the arrangement no longer counts as this channel's, so it waits for the engine.
  const behind = track !== null && (bus ?? track).strip.name !== soundStripOwner(live.arbiter.score, sound.sampleId)
  const askForTrack = useEffectEvent(() => onSoundNeeded?.(sound))
  useEffect(() => {
    if (!track) askForTrack()
  }, [track, sound.sampleId])
  return (
    <>
      {randomize && <RandomizeBlock {...randomize} square={squareRandomize} />}
      {tuning && <TuningBlock choice={tuning} />}
      {track && (
        <EffectChain
          key={`${sound.sampleId}:${bus ? 'bus' : 'track'}`}
          strip={bus ?? track}
          live={live}
          preview={preview}
          channel="sound"
          channelLabel={channelLabel}
          pinned={bus ? 0 : BRUSH_PINNED_INSERTS}
          panelProps={CHAIN_PANEL}
          inert={behind}
          data-testid="sound-chain"
        />
      )}
      {out}
    </>
  )
}

/**
 * Scrolls the bar until a control the keys put the focus on stands whole in
 * it. Only for the keys: a control pressed with the pointer stays where the
 * pointer found it, cut or not.
 */
export function bringIntoBar(bar: HTMLElement, control: HTMLElement): void {
  let byKeys = false
  try {
    byKeys = control.matches(':focus-visible')
  } catch {
    // A browser without the selector scrolls for no focus: the bar stays as it is.
  }
  if (!byKeys || typeof control.scrollIntoView !== 'function') return
  const edge = bar.getBoundingClientRect()
  const box = control.getBoundingClientRect()
  if (box.width === 0 || (box.left >= edge.left && box.right <= edge.right)) return
  control.scrollIntoView({ block: 'nearest', inline: 'nearest' })
}

/**
 * The kit's context with the master as its effects alone (`master-stages.ts`), its plate one of them:
 * the kit tells the master's chain by the engine's own master, so the chain is handed that one. The
 * rest of the context around it (its frames, its versions) goes on as it was.
 */
function MasterEffectsContext({ live, children }: { live: LiveEngine; children: ReactNode }) {
  const around = useContext(LiveMixContext)
  return (
    <LiveMixProvider engine={live.effectsEngine} arbiter={live.arbiter} frame={around?.frame} versions={around?.versions}>
      {children}
    </LiveMixProvider>
  )
}

/** How many frames the desk's strip is looked for in a chain that was just opened. */
const DESK_LOOKS = 30

export default function DeviceStrip({
  enabled,
  playable = enabled,
  live,
  settings,
  onChange,
  onNoteOn,
  onMidiNoteOn,
  onNoteOff,
  onMidiNoteOff,
  onMidiHand,
  midiFingersFor,
  onMidiSustain,
  onMidiKeep,
  onMidiLinkChange,
  storage = null,
  play,
  glass,
  chords,
  notes,
  surface,
  midiMap,
  push = null,
  liveInput,
  record,
  instrumentId,
  instrumentLoadingId,
  instrumentError,
  madeInstrument = null,
  onInstrumentChange,
  presetPreview = null,
  effectPreview = null,
  sound,
  soundKind = null,
  onSoundNeeded,
  randomize,
  keysTuning = null,
  soundTuning = null,
  channel: shownChannel,
  onChannelChange,
  chainAsked = 0,
  view: shownView,
  onViewChange,
  mix,
  samples,
  plugins = null,
  rows,
  open: barOpen = true,
  onOpenChange,
  foldsAway = false,
  mixShown,
  narrow = false,
  className = '',
  style,
  fillsFoot = true,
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
  /** The sheet of what plays the Keys is open, and how many MIDI inputs play, as its MIDI part reports. */
  const [inputsOpen, setInputsOpen] = useState(false)
  const [midiInputs, setMidiInputs] = useState(0)
  useEffect(() => setPluginsShown(false), [chainAsked])
  const shown = plugins && pluginsShown ? PLUGINS_TAB.id : channel
  const tabs = plugins ? [...DEVICE_CHANNELS, PLUGINS_TAB] : DEVICE_CHANNELS
  const show = (id: (typeof tabs)[number]['id']) => {
    setPluginsShown(id === PLUGINS_TAB.id)
    if (id !== PLUGINS_TAB.id) setChannel(id)
  }
  const [ownView, setOwnView] = useState<StripView>(DEFAULT_STRIP_VIEW)
  // An effect carried from the browser to the bar's edge scrolls the chain, so a place out of sight can be dropped on.
  const chainBar = useRef<HTMLDivElement>(null)
  useEdgeScroll(chainBar)
  // An effect that joins the chain, or is moved along it, is brought into the bar.
  useRevealAdded(chainBar, live?.document ?? null)
  // How often the desk's own strip in a chain was asked for.
  const [deskAsked, setDeskAsked] = useState(0)
  // The chain the bar's sideways scroll belongs to: another one coming up starts from its left.
  const scrolledChain = useRef<string | null>(null)
  const view = shownView ?? ownView
  const setView = (next: StripView) => {
    setOwnView(next)
    onViewChange?.(next)
  }
  // Upright plates are drawn no wider than lets the whole chain stand in the bar.
  useChainFit(chainBar, view === 'chain' && standsUpright(rows))
  // No scroll bar is drawn in a chain: the wheel moves one wider than its bar, and its cut end fades.
  useChainReach(chainBar)
  // What the chain draws; nothing while the mix shows in its place.
  const open = view === 'chain' ? shown : null
  const keys = open === 'instrument'
  // What the chain belongs to, by the name its strip has in the mix.
  const shownLabel =
    shown === 'sound' && sound ? sound.name : (tabs.find((tab) => tab.id === shown)?.label ?? '')
  // The Keys strip of the mix is named after what the keys play.
  const registry = live?.engine.devices ?? null
  const pluginCount = plugins?.state.plugins.length ?? 0
  // What a voice of a note maker can be given: the instrument list as it stands.
  const noteInstruments = useMemo(() => instrumentChoices(registry ? registry.list() : undefined), [registry, pluginCount])
  const instrumentName = useMemo(
    () =>
      instrumentChoices(registry ? registry.list() : undefined).find(
        (choice) => choice.id === instrumentId,
      )?.name ??
      // A plug-in that is not here is not in the list; the registry still has its name, as the rack shows it.
      registry?.get(instrumentId)?.name ??
      'Instrument',
    // A scan changes what the registry offers.
    [registry, instrumentId, pluginCount],
  )

  // What each channel sends on: a tap on its strip's output, read by the
  // meters in the channel list and in the Out block. A sound's track comes a
  // moment after the sound is picked, so the strip follows the engine's renders.
  useRenderCount(live)
  const soundStrip = live && sound ? (live.channelStrip(sound.sampleId)?.strip ?? null) : null
  const levels: Record<DeviceChannel, MeterSource | null> = {
    instrument: useStripLevel(live?.synth.strip ?? null),
    sound: useStripLevel(soundStrip),
    input: useStripLevel(live?.input.strip ?? null),
    master: live?.engine.master ?? null,
  }
  // The Mic strip's switch was pressed for on, and what came of it is not known yet.
  const micAsked = useRef(false)
  // The input could not be opened from the mix: its chain says why (the microphone refused, none found)
  // and what to do about it, so the bar turns to it. Not where the person has gone elsewhere meanwhile:
  // to a chain, to the perform deck, or with the bar folded or put away.
  const showRefusal = useEffectEvent(() => {
    if (!(mixShown ?? (view === 'mix' && barOpen))) return
    show('input')
    setView('chain')
  })
  useEffect(() => {
    const { enabled: on, busy, waiting, error } = liveInput.input
    if (!micAsked.current || busy) return
    micAsked.current = false
    if (!on && !waiting && error) showRefusal()
  }, [liveInput.input])
  // What the mix draws its strips from; the chain draws one of them on its side.
  const mixView = {
    live,
    ...mix,
    instrument: instrumentName,
    mic: {
      on: liveInput.input.enabled,
      busy: liveInput.input.busy,
      waiting: liveInput.input.waiting === true,
      link: liveInput.input.kind === 'link',
      error: liveInput.input.error,
      onOnChange: (on: boolean) => {
        micAsked.current = on
        liveInput.onInputEnabledChange(on)
      },
      monitor: liveInput.input.monitor,
      level: liveInput.input.level,
      pan: liveInput.input.pan,
      onMonitorChange: liveInput.onMonitorChange,
      onLevelChange: liveInput.onLevelChange,
      onPanChange: liveInput.onPanChange,
    },
    master: {
      level: settings.masterGain,
      onLevelChange: (level: number) => onChange('masterGain', level),
    },
    meters: { keys: levels.instrument, mic: levels.input },
    onOpenChain: (id: DeviceChannel) => {
      show(id)
      setView('chain')
    },
    onOpenDesk: (id: DeviceChannel) => {
      show(id)
      setView('chain')
      setDeskAsked((times) => times + 1)
    },
  }
  const place: BarPlace = view === 'mix' ? 'mix' : shown
  const sounds = soundsOf(mix.channels)
  const showPlugins = () => {
    show(PLUGINS_TAB.id)
    setView('chain')
  }
  const places = (
    <BarPlaces
      here={place}
      folded={!barOpen}
      notes={{
        mix: sounds === 0 ? 'No sounds yet' : soundsText(sounds),
        // With none in hand a press shows the sounds of the piece to pick from, so none is named here.
        sound: sound?.name ?? (mix.channels.length > 0 ? 'None picked' : 'None yet'),
        instrument: instrumentName,
        input: inputPlaceNote(liveInput.input.enabled, record?.running ?? []),
        plugins: String(pluginCount),
      }}
      atWork={(record?.running.length ?? 0) > 0}
      levels={levels}
      sound={sound && { name: sound.name, hue: hueOf(sound) ?? null, kind: soundKind }}
      onShow={(next) => {
        if (next === 'mix') setView('mix')
        else {
          show(next)
          setView('chain')
        }
        if (!barOpen) onOpenChange?.(true)
      }}
    />
  )
  const here = shown === 'sound' && sound ? soundKey(sound.sampleId) : shown
  const pick = (value: string) => {
    if (value.startsWith(SOUND_KEY)) {
      mix.onSelect(Number(value.slice(SOUND_KEY.length)))
      show('sound')
    } else show(value as (typeof tabs)[number]['id'])
  }
  // A place pressed, a tool showing a channel, another sound picked: that chain starts from its left, where its
  // sound starts. The same chain back from under the Mix stays where it was, and so does one an effect joins.
  useLayoutEffect(() => {
    if (view !== 'chain' || scrolledChain.current === here) return
    if (scrolledChain.current !== null && chainBar.current) chainBar.current.scrollLeft = 0
    scrolledChain.current = here
  }, [view, here])
  // The edge of a strip was pressed: its chain goes to where the desk stands in it, once it is drawn.
  useEffect(() => {
    if (deskAsked === 0) return
    let frame = 0
    let tries = 0
    const go = () => {
      const zone = chainBar.current?.querySelector<HTMLElement>('[data-desk-at]')
      const at = zone
        ? zone.querySelectorAll<HTMLElement>('.lm-chain__item')[Number(zone.dataset.deskAt)]
        : chainBar.current?.querySelector<HTMLElement>('.al-desk-seat[data-off]')
      if (at) at.scrollIntoView?.({ block: 'nearest', inline: 'center' })
      else if ((tries += 1) < DESK_LOOKS) frame = requestAnimationFrame(go)
    }
    frame = requestAnimationFrame(go)
    return () => cancelAnimationFrame(frame)
  }, [deskAsked])
  // A sound with nothing on the field has no strip in the Mix, and so none beside its chain.
  const hasStrip = shown !== 'sound' || mix.channels.some((entry) => entry.sampleId === sound?.sampleId)
  const tallInput = rows >= TALL_INPUT_ROWS
  const squareRandomize = rows >= SQUARE_RANDOMIZE_ROWS
  const out = (id: DeviceChannel) => {
    const { label } = DEVICE_CHANNELS.find((entry) => entry.id === id)!
    return (
      <OutBlock
        channel={id}
        name={label}
        level={levels[id]}
        sends={id === 'sound' ? 'this sound' : undefined}
        onShowMaster={id === 'master' ? undefined : () => show('master')}
      />
    )
  }

  return (
    <section
      className={`workstation-region lm-pane al-bottom border-t border-al-rule bg-al-panel ${className}`}
      style={style}
      data-testid="device-strip"
      data-fill-block-end={fillsFoot ? '' : undefined}
      // A sheet lies over the whole page, and the bar it is in comes to the front with it.
      data-sheet={inputsOpen ? '' : undefined}
      aria-label="Devices"
      {...infoProps(
        'Bottom bar',
        view === 'mix'
          ? 'In the Mix, where the bar starts: every channel as a mixer strip. The tabs over it go to the chain of the sound in hand, of the Keys or of the Mic, and the arrow at the foot of a strip goes into that channel\'s.'
          : `In the chain of ${shownLabel}: one channel from left to right, from where its sound starts to where it goes, with its strip from the Mix at the left. Mix, the first tab, goes back to every channel.`,
      )}
    >
      {children}
      {/* The peak each channel has reached is kept whether the Mix shows or not. */}
      <PeakWatch sounds={mix.channels} keys={levels.instrument} mic={levels.input} master={levels.master} />
      <div className="al-bar-frame">
        <div className="al-bar-tabs" data-testid="bar-tabs" data-folded={barOpen ? undefined : ''}>
          {places}
          <div className="al-bar-tabs__end">
            {barOpen && view === 'chain' && (
              <label className="al-bar-tabs__channel">
                <span className="al-bar-tabs__word">Chain of</span>
                <select
                  aria-label="Channel whose chain shows"
                  // A long name is cut by the field: the whole of it is here.
                  title={`${shownLabel}: the channel whose chain shows`}
                  value={here}
                  onChange={(event) => pick(event.target.value)}
                  className="lm-dropdown"
                  data-testid="device-channel"
                  {...infoProps(
                    HERE_INFO[shown].title,
                    [
                      // A sound is named whole first: the field cuts a long name.
                      shown === 'sound' && sound && `${sound.name}.`,
                      HERE_INFO[shown].text,
                      // The strip has no room on a phone: it is in the Mix.
                      !narrow && shown !== PLUGINS_TAB.id && 'At the left is its strip from the Mix.',
                      HERE_INFO[shown].list,
                    ]
                      .filter(Boolean)
                      .join(' '),
                  )}
                >
                  {mix.channels.map((entry) => (
                    <option key={entry.sampleId} value={soundKey(entry.sampleId)}>
                      {entry.name}
                    </option>
                  ))}
                  {sound && !mix.channels.some((entry) => entry.sampleId === sound.sampleId) && (
                    <option value={soundKey(sound.sampleId)}>{sound.name}</option>
                  )}
                  {!sound && <option value="sound">{SOUND_LABEL}</option>}
                  {tabs
                    .filter((tab) => tab.id !== 'sound')
                    .map((tab) => (
                      <option key={tab.id} value={tab.id}>
                        {tab.label}
                      </option>
                    ))}
                </select>
              </label>
            )}
            <MixActs live={live} channels={mix.channels} shows={barOpen && view === 'mix'} />
            {plugins && barOpen && view === 'mix' && (
              <button
                type="button"
                title="Open the list of plug-ins the desktop app found"
                onClick={showPlugins}
                className="al-cell al-bar-tabs__plugins"
                data-testid="mix-open-plugins"
                {...infoProps(
                  'Plug-ins',
                  'Opens the list of VST3 and Audio Unit plug-ins the desktop app found on this computer, with the scan and the buffer choice. The number is how many it found. Mix, the first tab, comes back here.',
                )}
              >
                {PLUGINS_TAB.label}
                <span className="al-bar-tabs__count">{pluginCount}</span>
                <span aria-hidden="true" className="al-arrow" />
              </button>
            )}
            {onOpenChange && <BarFoldCell open={barOpen} onOpenChange={onOpenChange} away={foldsAway} className="al-bar-tabs__fold" />}
          </div>
        </div>
        {/* Folded, the body stays mounted under the row: the note sources and the chain go on playing. */}
        <div
          id="device-body"
          className={barOpen ? 'al-bar-view' : 'hidden'}
          data-low={rows < LOW_VIEW_ROWS ? '' : undefined}
          // A swipe or a wheel over the bar moves its row of strips or blocks: a fader or a knob that lies in its way is not moved by it.
          data-pro-wheel="off"
          hidden={!barOpen}
        >
          {view === 'chain' && !narrow && shown !== PLUGINS_TAB.id && hasStrip && (
            <div className="al-chain-side" data-testid="chain-side">
              <MixView {...mixView} rows={rows} side={{ channel: shown, sampleId: sound?.sampleId ?? null }} />
            </div>
          )}
          {view === 'mix' && (
            <MixView {...mixView} rows={rows} />
          )}
          {/* The chain stays mounted under the mix: its note sources go on playing. */}
          <div
            role="region"
            id="device-chain"
            aria-label={shown === PLUGINS_TAB.id ? PLUGINS_TAB.label : `${shownLabel} chain`}
            ref={chainBar}
            hidden={view !== 'chain'}
            className={`al-chain min-w-0 flex-1 overflow-x-auto ${view === 'chain' ? 'flex' : 'hidden'}`}
            // An upright plate is as tall as the view's rows: the stylesheet draws it that much larger. The colour is the sound's whose chain it is.
            style={{ '--lm-rack-rows': knobRows(rows), '--al-plate-zoom': plateZoom(rows), '--al-sound-hue': shown === 'sound' && sound ? hueOf(sound) : undefined } as CSSProperties}
            data-testid="device-chain"
            data-upright={standsUpright(rows) || undefined}
            data-channel={shown}
            // Tab can put the focus on a control the bar's edge cuts, and a browser does not scroll sideways
            // for one that is partly in view: the next key would turn a knob nobody sees.
            onFocus={(event) => bringIntoBar(event.currentTarget, event.target)}
            // Whose chain it is, the sound told from the next: what joins it is told from another chain coming up.
            data-chain={here}
            {...infoProps(
              shown === PLUGINS_TAB.id ? PLUGINS_TAB.label : `${shownLabel} chain`,
              shown === PLUGINS_TAB.id
                ? 'What the plug-in host of the desktop app found: the plug-ins the instrument list and every Add effect list offer.'
                : `The ${shownLabel} channel as a signal chain: it starts on the left, passes each block in turn and ends in Out. Notes run as far as the instrument, audio from there on.`,
            )}
          >
            <UprightPlates value={standsUpright(rows)}>
            {/* On a remote: where instruments and effects are chosen. Nothing on a station that plays. */}
            <SwitchedOffLine what="chain" className="w-60 shrink-0" />
            {keys && (
              <>
                <DeviceFrame
                  title="Play"
                  info="Where the Keys channel starts: what is played on the computer's keys, MIDI or a Push comes in here, and with Voice ticked what you sing. Latch holds it, and the scale lock snaps it to the key and scale chosen here, which is also the key the chords are in. Set up inputs opens the sheet of what plays."
                  className={`${rows < PLAY_ONE_ROW_ROWS ? 'w-[260px]' : 'w-[240px]'} shrink-0`}
                  data-testid="device-play"
                >
                  <PlayToolsBar
                    {...play}
                    from={{
                      midi: midiInputs > 0,
                      push: push ? push.status.midi === 'on' : undefined,
                      open: inputsOpen,
                      onSetUp: () => setInputsOpen(true),
                      glass: glass && <GlassToggle prefs={glass.prefs} testId="played-from-glass" />,
                    }}
                  />
                </DeviceFrame>
                {glass && <GlassBlock {...glass} />}
                <ChordsPanel enabled={playable} {...chords} />
                {notes && <NotesBlock {...notes} instruments={noteInstruments} />}
                <InstrumentRack
                  live={live}
                  instrumentId={instrumentId}
                  loadingId={instrumentLoadingId}
                  error={instrumentError}
                  made={madeInstrument}
                  onInstrumentChange={onInstrumentChange}
                  // A scan changes what the registry offers; the list is read again.
                  pluginCount={pluginCount}
                  channelLabel={CHANNEL_LABELS.instrument}
                  preview={presetPreview}
                  tuning={keysTuning}
                  effectPreview={effectPreview}
                />
                {out('instrument')}
              </>
            )}
            {/* Where no engine runs, as on a remote, a sound has no chain to show: what is left to chance about its strokes still stands here. */}
            {open === 'sound' && !live && sound && randomize && <RandomizeBlock {...randomize} square={squareRandomize} />}
            {open === 'sound' &&
              (live && sound ? (
                <SoundChain
                  live={live}
                  sound={sound}
                  onSoundNeeded={onSoundNeeded}
                  randomize={randomize}
                  tuning={soundTuning}
                  squareRandomize={squareRandomize}
                  channelLabel={sound.name}
                  preview={effectPreview}
                  out={out('sound')}
                />
              ) : live ? (
                // No sound in hand: the sounds of the piece to pick from. A card opens a chain as the arrow of a strip in the Mix does.
                <SoundPick
                  live={live}
                  channels={mix.channels}
                  onOpen={(sampleId) => {
                    mix.onSelect(sampleId)
                    mixView.onOpenChain('sound')
                  }}
                  samples={samples}
                />
              ) : (
                <Hint
                  infoTitle="No sound picked"
                  info="The Sound channel shows the chain of one painted sound at a time: that of the selected stroke, else of the brush. It appears once a sound is picked and the audio engine runs."
                >
                  Pick a sound to give it its own effects.
                </Hint>
              ))}
            {open === 'input' && (
              <>
                {/* Standing tall the block is two columns, as wide as a phone; lying low it needs its three. Where the screen is narrower than the block (a phone at its larger size) the chain scrolls: pressed into less, its groups lay over each other. */}
                <div className="shrink-0 [&>*]:h-full" style={{ width: tallInput ? TALL_INPUT_PX : LOW_INPUT_PX }}>
                  <LiveInputControls enabled={enabled} {...liveInput} onHeld={mix.onHeld} />
                </div>
                {liveInput.second?.on && (
                  // Beside the first: the two play in side by side and meet before the effects.
                  <div className="max-w-full shrink-0 [&>*]:h-full" style={{ width: tallInput ? TALL_SECOND_PX : LOW_SECOND_PX }}>
                    <SecondInputControls enabled={enabled} second={liveInput.second} />
                  </div>
                )}
                {record && (
                  <RecordPanel
                    enabled={enabled}
                    instrument={instrumentName}
                    narrow={narrow}
                    tightUnder={tallInput ? RECORD_TIGHT_UNDER.tall : RECORD_TIGHT_UNDER.low}
                    record={record}
                  />
                )}
                {live && (
                  <EffectChain
                    strip={live.input}
                    live={live}
                    preview={effectPreview}
                    channel="input"
                    channelLabel={CHANNEL_LABELS.input}
                    panelProps={CHAIN_PANEL}
                    data-testid="input-chain"
                  />
                )}
                {out('input')}
              </>
            )}
            {open === 'master' && (
              <>
                <div className="al-master-in">
                  <InBlock sources={MASTER_SOURCES} onShow={show} />
                  <MasterControls enabled={enabled} settings={settings} onChange={onChange} onHeld={mix.onHeld} />
                </div>
                {live && (
                  <MasterEffectsContext live={live}>
                    <EffectChain
                      strip={live.masterEffects}
                      live={live}
                      preview={effectPreview}
                      channel="master"
                      channelLabel={CHANNEL_LABELS.master}
                      panelProps={CHAIN_PANEL}
                      data-testid="master-chain"
                    />
                  </MasterEffectsContext>
                )}
                {out('master')}
              </>
            )}
            {open === 'plugins' && plugins && <PluginsPanel {...plugins} />}
            </UprightPlates>
          </div>
        </div>
      </div>
      {/*
        What plays the Keys, in a sheet of its own and no longer at the head of the chain. It stays
        mounted while it is closed and while another channel shows: the computer keys are bound by the
        keyboard and the MIDI port is held by its picker, and both go on playing the instrument.
      */}
      <KeptSheet
        open={inputsOpen}
        onClose={() => setInputsOpen(false)}
        title="What plays the Keys"
        className="al-panel al-inputs"
        data-testid="inputs-sheet"
        closeProps={{
          className: 'al-panel__close',
          'data-testid': 'inputs-close',
          ...infoProps('Close', infoText('Closes the window. What is set up here goes on playing the Keys. A press anywhere outside the window does the same.', keyLine('overlay.dismiss'))),
        }}
      >
        <div className="contents" data-testid="note-sources">
          <SheetPart
            name="Keyboard"
            state={play.computerKeys ? 'Computer keys on' : 'Computer keys off'}
            on={play.computerKeys}
            data-testid="device-keyboard"
            {...infoProps(
              'Keyboard',
              infoText(
                'A note source of the Keys channel: an octave of keys to press with the pointer or with fingers, several at once, or to play from the computer keyboard by the letter on each key. A bass lies an octave lower than the rest. Two more keys move the row an octave down or up.',
                keysLine('Z / X'),
              ),
            )}
          >
            <div className="al-inputs__keys">
              <Keyboard
                enabled={playable}
                onNoteOn={onNoteOn}
                onNoteOff={onNoteOff}
                compact
                computerKeys={play.computerKeys}
                lock={play.scaleOn && !play.unlocked ? play.scale : null}
                latched={play.latched}
                shown={play.shown}
                low={playsLow(instrumentId)}
              />
            </div>
            {glass && <GlassToggle prefs={glass.prefs} testId="inputs-glass" />}
            {!play.computerKeys && <PanelStatus>The cell left of Key Map lets the letters play.</PanelStatus>}
          </SheetPart>
          <SheetPart
            name="MIDI"
            state={midiInputs > 0 ? (midiInputs === 1 ? '1 connected' : `${midiInputs} connected`) : 'None connected'}
            on={midiInputs > 0}
            data-testid="device-midi"
            {...infoProps(
              'MIDI',
              'A note source of the Keys channel: every MIDI keyboard that is plugged in plays the instrument, louder the harder a key is hit, and its sustain pedal holds notes. Under Map its knobs, faders, pads and pedals drive controls of the page: a sustain pedal given to Freeze holds the moment under the foot.',
            )}
          >
            <MidiControls
              enabled={playable}
              surface={surface}
              onNoteOn={onMidiNoteOn}
              onNoteOff={onMidiNoteOff}
              onHand={onMidiHand}
              fingersFor={midiFingersFor}
              onSustain={onMidiSustain}
              onKeep={onMidiKeep}
              storage={storage}
              hidePort={push?.status.midi === 'on' ? isPushPort : undefined}
              onInputsChange={setMidiInputs}
              onLinkChange={onMidiLinkChange}
            >
              {/* Map mode is worked on the page itself: the sheet gets out of its way. */}
              {midiMap && (
                <MidiMapCell
                  {...midiMap}
                  onToggle={() => {
                    midiMap.onToggle()
                    setInputsOpen(false)
                  }}
                />
              )}
            </MidiControls>
          </SheetPart>
          {push && (
            <SheetPart
              name="Push"
              state={push.status.midi === 'on' ? 'Connected' : 'Not connected'}
              on={push.status.midi === 'on'}
              data-testid="device-push"
              {...infoProps(
                'Push',
                'A note source of the Keys channel and a control surface: an Ableton Push 2 or 3 over USB. Its pads play the instrument or pick the chords, and its encoders and buttons work the page as its display shows.',
              )}
            >
              <PushPanel enabled={enabled} connection={push.connection} status={push.status} />
            </SheetPart>
          )}
          {play.voice && (
            <SheetPart
              name="Voice"
              state={play.voice.on ? 'Playing the Keys' : 'Off'}
              on={play.voice.on}
              data-testid="device-voice"
              {...infoProps('Voice', voiceInfo(play.voice))}
            >
              <PanelStands>
                <Tick
                  on={play.voice.on}
                  onChange={play.voice.onChange}
                  disabled={play.voice.disabled || play.voice.busy}
                  aria-busy={play.voice.busy || undefined}
                  data-testid="device-voice-on"
                  {...infoProps('Voice', voiceInfo(play.voice))}
                >
                  Play with my voice
                </Tick>
                {/* Sing's panel is under this sheet: the sheet gets out of its way. */}
                <PanelAction
                  onClick={() => {
                    play.voice?.onSetUp()
                    setInputsOpen(false)
                  }}
                  data-testid="device-voice-set-up"
                  {...infoProps(
                    'Set up Sing',
                    'Closes this sheet and shows Sing in the Record panel of the Mic: how sung notes are pulled to the key, their timing and loudness, what your vowel moves, and whether your voice is kept too.',
                  )}
                >
                  Set up Sing
                </PanelAction>
              </PanelStands>
              {/* While it plays: what Keep and Record take of it. Before that, what it does. */}
              <PanelStatus>{play.voice.on ? VOICE_TAKES[play.voice.takes] : 'Hum, sing or whistle, and each note plays the instrument.'}</PanelStatus>
            </SheetPart>
          )}
        </div>
      </KeptSheet>
    </section>
  )
}
