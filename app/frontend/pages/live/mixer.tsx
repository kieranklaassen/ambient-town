import { useCallback, useMemo, useSyncExternalStore, type ReactNode } from 'react'

import {
  findStripHost,
  type AudioTrack,
  type ChannelStrip,
  type MasterBus,
  type Operation,
  type SoundKind,
} from '@kieranklaassen/live-mix'
import {
  FADER_MAX_DB,
  FADER_MIN_DB,
  Fader,
  Meter,
  SoundIcon,
  faderDbToLevel,
  formatControlValue,
  levelToFaderDb,
  normalizeValue,
  useInserts,
  useMeter,
  useStrip,
  useStripMeter,
  type MeterSource,
  type UseStripResult,
} from '@kieranklaassen/live-mix/react'

import { BRUSH_PINNED_INSERTS, MASTER_PINNED_INSERTS, type LiveEngine } from '@/audio/live-engine'
import type { DeviceChannel } from './device-strip'
import { SILENT_READING } from './signal-flow'
import StripToolCells from './strip-tool-cells'

/** One brush in the mix: the sample, its colour, and the track its strokes play through. */
export interface MixChannel {
  sampleId: number
  name: string
  colour: number
  kind: SoundKind | null
  strokes: number
  track: AudioTrack
}

/** The keys' channel as the mix shows it: the page keeps its level and pan. */
export interface MixKeys {
  level: number
  pan: number
  onLevelChange: (level: number) => void
  onPanChange: (pan: number) => void
}

/** What the page hands the Mix view: the painted sounds, and the keys' level and pan. */
export interface MixProps {
  channels: readonly MixChannel[]
  /** The sample whose strokes are selected or being painted; its strip is marked. */
  activeSampleId: number | null
  onSelect: (sampleId: number) => void
  keys: MixKeys
  /** Where a fixed control (keys, mic, master) stops, as a linear level. */
  maxLevel: number
}

/** The mic's channel: the page keeps whether it is on, heard, and its level and pan. */
export interface MixMic {
  on: boolean
  monitor: boolean
  level: number
  pan: number
  onMonitorChange: (monitor: boolean) => void
  onLevelChange: (level: number) => void
  onPanChange: (pan: number) => void
}

/** The dB marks beside every fader, top to bottom. */
const SCALE_DB = [6, 0, -6, -12, -24, -48] as const
const position = (db: number) => normalizeValue(db, FADER_MIN_DB, FADER_MAX_DB, 'fader')
/** Marks too close to their neighbours on a short fader: shown once it is this tall, in px. */
const FINE_MARKS: Partial<Record<number, number>> = { [-6]: 160 }
const SCALE = SCALE_DB.map((db) => ({ db, at: position(db), above: FINE_MARKS[db] }))
const SCALE_TICKS = SCALE.map((mark) => mark.at)
const PAN_TICKS = [0.5] as const
const PEAK_AND_RMS = ['peak', 'rms'] as const
const PEAK = ['peak'] as const

/** A real minus in front of a number, where the kit writes a hyphen. */
const minus = (text: string) => text.replace(/^-/, '−')

/** A fader's level as it is read out: "−6.0 dB", "+1.5 dB", and "−∞ dB" at the bottom. */
export function levelText(level: number): string {
  const db = levelToFaderDb(level)
  return minus(db <= FADER_MIN_DB ? '-∞ dB' : formatControlValue(db, 'dB'))
}

/** A meter's reading in dB to one decimal; "−∞" when there is nothing. */
function readingText(db: number): string {
  return Number.isFinite(db) ? minus(db.toFixed(1)) : '−∞'
}

export function effectsText(count: number): string {
  if (count <= 0) return 'No effects'
  return count === 1 ? '1 effect' : `${count} effects`
}

export function strokesText(count: number): string {
  return count === 1 ? '1 stroke' : `${count} strokes`
}

const ICON = {
  width: 10,
  height: 10,
  viewBox: '0 0 10 10',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 1,
  'aria-hidden': true,
  className: 'shrink-0',
} as const

function KeysIcon() {
  return (
    <svg {...ICON}>
      <path d="M0.5 2.5H9.5V7.5H0.5ZM3.5 2.5V7.5M6.5 2.5V7.5" />
    </svg>
  )
}

function MicIcon() {
  return (
    <svg {...ICON}>
      <path d="M3.5 1.5H6.5V5.5H3.5ZM1.5 4.5V5.5C1.5 6.6 2.4 7.5 3.5 7.5H6.5C7.6 7.5 8.5 6.6 8.5 5.5V4.5M5 7.5V9.5" />
    </svg>
  )
}

function SpeakerIcon() {
  return (
    <svg {...ICON}>
      <path d="M0.5 3.5H2.5L5.5 1V9L2.5 6.5H0.5ZM7.5 3.5V6.5M9.5 2V8" />
    </svg>
  )
}

interface Toggle {
  on: boolean
  onChange: (on: boolean) => void
}

interface StripProps {
  /** What the strip is called in test ids: a sample id, or keys, mic, master. */
  id: string
  name: string
  icon: ReactNode
  /** The dim line under the name. */
  note: string
  /** Drawn ahead of the note: a sound's kind. */
  noteIcon?: ReactNode
  /** The Master: half as wide again, with room for a second meter bar. */
  wide?: boolean
  selected?: boolean
  /** A click on the name; without it the name is plain text. */
  onSelect?: () => void
  /** Not heard right now: muted, silenced by a solo elsewhere, or switched off. */
  quiet?: boolean
  /** Switched off altogether, as the mic is until it is enabled. */
  off?: boolean
  disabled?: boolean
  pan?: { value: number; onChange: (pan: number) => void; onStart?: () => void; onEnd?: () => void }
  mute?: Toggle
  solo?: Toggle
  /** The strip's own tools, a row of cells: EQ and Comp, and Limit on the Master. */
  tools?: ReactNode
  /** Rows in place of pan, mute and solo, where the strip has none. */
  readouts?: ReactNode
  /** The fader, as a linear level (1 is 0 dB). */
  level: number
  onLevelChange: (level: number) => void
  onLevelStart?: () => void
  onLevelEnd?: () => void
  /** Where this fader stops, when that is short of the top of the scale. */
  maxLevel?: number
  meter: MeterSource | null
  bars?: readonly ('peak' | 'rms')[]
  effects: number
  onOpenChain: () => void
}

/** One upright strip, a row of the module per line and the fader in what is left. */
function Strip({
  id,
  name,
  icon,
  note,
  noteIcon,
  wide = false,
  selected = false,
  onSelect,
  quiet = false,
  off = false,
  disabled = false,
  pan,
  mute,
  solo,
  tools,
  readouts,
  level,
  onLevelChange,
  onLevelStart,
  onLevelEnd,
  maxLevel,
  meter,
  bars = PEAK,
  effects,
  onOpenChain,
}: StripProps) {
  const testId = `mixer-strip-${id}`
  const stop = maxLevel === undefined ? 1 : position(levelToFaderDb(maxLevel))
  const meterProps = {
    bars,
    showReadout: false,
    label: `${name} level`,
    'data-testid': `${testId}-meter`,
  } as const
  return (
    <section
      className={`al-strip ${wide ? 'al-strip--wide' : ''} ${selected ? 'al-strip--selected' : ''} ${quiet ? 'al-strip--quiet' : ''} ${off ? 'al-strip--off' : ''}`}
      aria-label={`${name} strip`}
      data-testid={testId}
      data-selected={selected || undefined}
      data-quiet={quiet || undefined}
    >
      {onSelect ? (
        <button
          type="button"
          aria-pressed={selected}
          title={`${name}: pick this sound`}
          onClick={onSelect}
          className="al-strip__row al-strip__name"
          data-testid={`${testId}-name`}
        >
          {icon}
          <span className="truncate">{name}</span>
        </button>
      ) : (
        <div className="al-strip__row al-strip__name" title={name} data-testid={`${testId}-name`}>
          {icon}
          <span className="truncate">{name}</span>
        </div>
      )}
      <p className="al-strip__row al-strip__note" title={note} data-testid={`${testId}-note`}>
        {noteIcon}
        <span className="truncate">{note}</span>
      </p>
      {pan && (
        <div className="al-strip__row al-strip__pan">
          <span aria-hidden="true">Pan</span>
          <Fader
            label={`${name} pan`}
            orientation="horizontal"
            hideLabel
            hideValue
            value={pan.value}
            defaultValue={0}
            min={-1}
            max={1}
            step={0.01}
            unit="pan"
            ticks={PAN_TICKS}
            // The strips scroll sideways: a swipe across one must not turn it.
            wheel={false}
            disabled={disabled}
            onChange={pan.onChange}
            onChangeStart={pan.onStart}
            onChangeEnd={pan.onEnd}
            data-testid={`${testId}-pan`}
          />
        </div>
      )}
      {(mute || solo) && (
        <div className="al-strip__row al-strip__cells">
          {mute && (
            <button
              type="button"
              aria-pressed={mute.on}
              aria-label={`Mute ${name}`}
              title="Mute"
              disabled={disabled}
              onClick={() => mute.onChange(!mute.on)}
              className={`al-cell flex-1 ${mute.on ? 'al-cell--on' : ''}`}
              data-testid={`${testId}-mute`}
            >
              M
            </button>
          )}
          {solo && (
            <button
              type="button"
              aria-pressed={solo.on}
              aria-label={`Solo ${name}`}
              title="Solo: only soloed strips are heard"
              disabled={disabled}
              onClick={() => solo.onChange(!solo.on)}
              className={`al-cell flex-1 border-r-0 ${solo.on ? 'al-cell--solo' : ''}`}
              data-testid={`${testId}-solo`}
            >
              S
            </button>
          )}
        </div>
      )}
      {tools}
      {readouts}
      <div className="al-strip__level">
        <div className="al-strip__scale" aria-hidden="true">
          {SCALE.map(({ db, at, above }) => (
            <span key={db} data-above={above} style={{ bottom: `${at * 100}%` }}>
              {minus(db > 0 ? `+${db}` : String(db))}
            </span>
          ))}
        </div>
        <div className="al-strip__fader">
          <Fader
            label={`${name} level`}
            hideLabel
            hideValue
            value={levelToFaderDb(level)}
            defaultValue={0}
            resetValue={0}
            min={FADER_MIN_DB}
            max={FADER_MAX_DB}
            step={0.1}
            unit="dB"
            taper="fader"
            ticks={SCALE_TICKS}
            wheel={false}
            format={(db) => (db <= FADER_MIN_DB ? '-∞ dB' : formatControlValue(db, 'dB'))}
            disabled={disabled}
            onChange={(db) => onLevelChange(faderDbToLevel(db))}
            onChangeStart={onLevelStart}
            onChangeEnd={onLevelEnd}
            data-testid={`${testId}-fader`}
          />
          {stop < 1 && (
            // The part of the scale this fader does not reach.
            <span
              aria-hidden="true"
              className="al-strip__stop"
              style={{ height: `${(1 - stop) * 100}%` }}
              data-testid={`${testId}-stop`}
            />
          )}
        </div>
        {meter ? <Meter {...meterProps} source={meter} /> : <Meter {...meterProps} reading={SILENT_READING} />}
      </div>
      <output className="al-strip__row al-strip__db" data-testid={`${testId}-db`}>
        {levelText(level)}
      </output>
      <button
        type="button"
        title={`Show ${name} as a chain, with its effects`}
        onClick={onOpenChain}
        className={`al-strip__row al-strip__chain ${effects > 0 ? '' : 'al-strip__chain--none'}`}
        data-testid={`mix-open-chain-${id}`}
      >
        <span className="min-w-0 flex-1 truncate">{effectsText(effects)}</span>
        <span aria-hidden="true" className="al-arrow" />
      </button>
    </section>
  )
}

/** A strip of the engine, read and set the kit's way, for the strip drawn from it. */
function OfStrip({
  strip,
  children,
}: {
  strip: ChannelStrip
  children: (state: UseStripResult) => ReactNode
}) {
  return <>{children(useStrip(strip))}</>
}

/** Everything one brush laid down: its strokes' level, pan, mute and solo, saved and undone with them. */
function SoundStrip({
  live,
  channel,
  selected,
  onSelect,
  onOpenChain,
}: {
  live: LiveEngine | null
  channel: MixChannel
  selected: boolean
  onSelect: () => void
  onOpenChain: () => void
}) {
  const s = useStrip(channel.track.strip)
  const meter = useStripMeter(channel.track.strip)
  return (
    <Strip
      id={String(channel.sampleId)}
      name={channel.name}
      icon={
        <span
          aria-hidden="true"
          className="size-2 shrink-0 rounded-full"
          style={{ background: `var(--lm-brush-${channel.colour})` }}
        />
      }
      note={strokesText(channel.strokes)}
      noteIcon={channel.kind && <SoundIcon kind={channel.kind} className="shrink-0 text-al-muted" />}
      selected={selected}
      onSelect={onSelect}
      quiet={s.mute || s.implicitlyMuted}
      pan={{
        value: s.pan,
        onChange: (pan) => s.setPan(pan),
        onStart: () => s.touch('pan'),
        onEnd: () => s.release('pan'),
      }}
      mute={{ on: s.mute, onChange: (mute) => s.setMute(mute) }}
      solo={{ on: s.solo, onChange: (solo) => s.setSolo(solo) }}
      tools={
        <StripToolCells
          live={live}
          channel="sound"
          target={{ host: channel.track.strip, pinned: BRUSH_PINNED_INSERTS }}
          sampleId={channel.sampleId}
          kind={channel.kind}
          name={channel.name}
          id={String(channel.sampleId)}
        />
      }
      level={s.level}
      onLevelChange={(level) => s.setLevel(level)}
      onLevelStart={() => s.touch('level')}
      onLevelEnd={() => s.release('level')}
      meter={meter}
      // The first insert is the strokes' own level trim, not an effect.
      effects={s.inserts.length - BRUSH_PINNED_INSERTS}
      onOpenChain={onOpenChain}
    />
  )
}

/** The two numbers the master's meter draws as bars, at a rate that can be read. */
function MasterReadouts({ master }: { master: MasterBus | null }) {
  return master ? <MeteredReadouts master={master} /> : <Readouts peak="−∞" rms="−∞" />
}

function MeteredReadouts({ master }: { master: MasterBus }) {
  const reading = useMeter(master, { fps: 8 })
  const rmsDb = reading.rms > 0 ? 20 * Math.log10(reading.rms) : -Infinity
  return <Readouts peak={readingText(reading.peakDb)} rms={readingText(rmsDb)} />
}

function Readouts({ peak, rms }: { peak: string; rms: string }) {
  return (
    <>
      <div className="al-strip__row al-strip__readout" title="Peak level at the output, dBFS">
        <span>Peak</span>
        <output data-testid="mixer-master-peak">{peak}</output>
      </div>
      <div className="al-strip__row al-strip__readout" title="Average (RMS) level at the output, dBFS">
        <span>RMS</span>
        <output data-testid="mixer-master-rms">{rms}</output>
      </div>
    </>
  )
}

/** How many of the master's inserts there are, the plate among them. */
function MasterEffects({ master, children }: { master: MasterBus; children: (count: number) => ReactNode }) {
  return <>{children(useInserts(master).length)}</>
}

interface MixViewProps extends MixProps {
  /** Null until audio has started: the fixed strips then show, switched off. */
  live: LiveEngine | null
  /** The name of the instrument under the keys. */
  instrument: string
  mic: MixMic
  master: { level: number; onLevelChange: (level: number) => void }
  /** The levels the bar already reads off the keys' and the mic's strips. */
  meters: { keys: MeterSource | null; mic: MeterSource | null }
  /** Shows a channel as a chain; for a sound, that sound's. */
  onOpenChain: (channel: DeviceChannel, sampleId?: number) => void
}

/**
 * The mix: one upright strip for everything that makes sound, left to right
 * the painted sounds, the keys and the mic, and the Master they run into at
 * the right edge, where it stays while the others scroll.
 */
export default function MixView({
  live,
  channels,
  activeSampleId,
  onSelect,
  keys,
  maxLevel,
  instrument,
  mic,
  master,
  meters,
  onOpenChain,
}: MixViewProps) {
  const keysStrip = (s: UseStripResult | null) => (
    <Strip
      id="keys"
      name="Keys"
      icon={<KeysIcon />}
      note={instrument}
      disabled={!s}
      quiet={s ? s.mute || s.implicitlyMuted : false}
      pan={{ value: keys.pan, onChange: keys.onPanChange }}
      mute={{ on: s?.mute ?? false, onChange: (mute) => s?.setMute(mute) }}
      solo={{ on: s?.solo ?? false, onChange: (solo) => s?.setSolo(solo) }}
      tools={
        <StripToolCells
          live={live}
          channel="instrument"
          target={live && { host: live.synth.strip, pinned: 0 }}
          name="Keys"
          id="keys"
        />
      }
      level={keys.level}
      onLevelChange={keys.onLevelChange}
      maxLevel={maxLevel}
      meter={meters.keys}
      effects={s?.inserts.length ?? 0}
      onOpenChain={() => onOpenChain('instrument')}
    />
  )
  const micStrip = (s: UseStripResult | null) => (
    <Strip
      id="mic"
      name="Mic"
      icon={<MicIcon />}
      note={mic.on ? 'On' : 'Off'}
      off={!mic.on}
      disabled={!s}
      // Mute is the monitor switch turned round: muted, the mic is not heard.
      quiet={!mic.on || !mic.monitor || (s?.implicitlyMuted ?? false)}
      pan={{ value: mic.pan, onChange: mic.onPanChange }}
      mute={{ on: !mic.monitor, onChange: (mute) => mic.onMonitorChange(!mute) }}
      solo={{ on: s?.solo ?? false, onChange: (solo) => s?.setSolo(solo) }}
      tools={
        <StripToolCells
          live={live}
          channel="input"
          target={live && { host: live.input.strip, pinned: 0 }}
          name="Mic"
          id="mic"
        />
      }
      level={mic.level}
      onLevelChange={mic.onLevelChange}
      maxLevel={maxLevel}
      meter={meters.mic}
      effects={s?.inserts.length ?? 0}
      onOpenChain={() => onOpenChain('input')}
    />
  )
  const masterStrip = (effects: number) => (
    <Strip
      id="master"
      name="Master"
      icon={<SpeakerIcon />}
      note="To speakers"
      wide
      disabled={!live}
      tools={
        <StripToolCells
          live={live}
          channel="master"
          target={live && { host: live.engine.master, pinned: MASTER_PINNED_INSERTS }}
          name="Master"
          id="master"
        />
      }
      readouts={<MasterReadouts master={live?.engine.master ?? null} />}
      level={master.level}
      onLevelChange={master.onLevelChange}
      maxLevel={maxLevel}
      meter={live?.engine.master ?? null}
      bars={PEAK_AND_RMS}
      effects={effects}
      onOpenChain={() => onOpenChain('master')}
    />
  )
  return (
    <div
      role="tabpanel"
      id="device-mix"
      aria-labelledby="strip-view-mix"
      className="al-mix"
      data-testid="mixer"
    >
      <div className="al-mix__strips" data-testid="mixer-strips">
        {channels.map((channel) => (
          <SoundStrip
            key={channel.sampleId}
            live={live}
            channel={channel}
            selected={channel.sampleId === activeSampleId}
            onSelect={() => onSelect(channel.sampleId)}
            onOpenChain={() => {
              onSelect(channel.sampleId)
              onOpenChain('sound', channel.sampleId)
            }}
          />
        ))}
        {live ? <OfStrip strip={live.synth.strip}>{keysStrip}</OfStrip> : keysStrip(null)}
        {live ? <OfStrip strip={live.input.strip}>{micStrip}</OfStrip> : micStrip(null)}
      </div>
      <div className="al-mix__gap" data-testid="mixer-gap">
        {channels.length === 0 && <span className="truncate">Each sound you paint adds a strip</span>}
      </div>
      {live ? <MasterEffects master={live.engine.master}>{masterStrip}</MasterEffects> : masterStrip(0)}
    </div>
  )
}

/** How many of these strips are soloed, followed as they change. */
function useSoloCount(strips: readonly ChannelStrip[]): number {
  const subscribe = useCallback(
    (listener: () => void) => {
      const stops = strips.map((strip) => strip.onChange(() => listener()))
      return () => stops.forEach((stop) => stop())
    },
    [strips],
  )
  const count = useCallback(() => strips.filter((strip) => strip.solo).length, [strips])
  return useSyncExternalStore(subscribe, count, count)
}

/**
 * Takes every solo off. A painted sound's solo is in the arrangement, so
 * those go through it as one undo step; the keys' and the mic's are the
 * engine's own.
 */
function clearSolo(live: LiveEngine, strips: readonly ChannelStrip[]) {
  const ops: Operation[] = []
  for (const strip of strips) {
    if (!strip.solo) continue
    if (findStripHost(live.arbiter.score, strip.name)) {
      ops.push({ type: 'strip.solo', owner: strip.name, solo: false })
    } else {
      strip.setSolo(false)
    }
  }
  if (ops.length === 0) return
  const label = 'Clear solo'
  live.arbiter.apply(ops.length === 1 ? ops[0] : { type: 'batch', ops, label }, { label })
  live.arbiter.endGesture()
}

const LINE = 'flex h-5 shrink-0 items-center border-b border-al-line pl-1.5 text-[11px] text-al-muted'
const VALUE = 'ml-auto pr-1.5 font-mono text-[10px] tabular-nums text-al-text'

/** Rows of the module the hints want under the lines above them. */
const HINT_ROWS = 6

/**
 * Beside the strips, under the view switch: how many sounds there are, how
 * many strips are soloed with a cell that takes the solos off, and what the
 * strips do while there is room to say it.
 */
export function MixSide({
  live,
  channels,
  rows,
}: {
  live: LiveEngine | null
  channels: readonly MixChannel[]
  /** Rows of the module under the view switch. */
  rows: number
}) {
  const strips = useMemo(
    () => [
      ...channels.map((channel) => channel.track.strip),
      ...(live ? [live.synth.strip, live.input.strip] : []),
    ],
    [channels, live],
  )
  const soloed = useSoloCount(strips)
  return (
    <div className="flex min-h-0 flex-1 flex-col" data-testid="mix-side">
      <div className={LINE}>
        Sounds
        <output className={VALUE} data-testid="mix-sounds">
          {channels.length}
        </output>
      </div>
      <div className={LINE}>
        Soloed
        <output className={VALUE} data-testid="mix-soloed">
          {soloed === 0 ? 'none' : soloed}
        </output>
        <button
          type="button"
          disabled={!live || soloed === 0}
          title="Take solo off every strip"
          onClick={() => live && clearSolo(live, strips)}
          className="al-cell h-full w-10 border-l border-r-0"
          data-testid="mix-clear-solo"
        >
          Clear
        </button>
      </div>
      {rows >= 2 + HINT_ROWS && (
        <div
          className="mt-auto flex shrink-0 flex-col gap-1 px-1.5 pb-1 text-[10px] leading-[14px] text-al-dim"
          data-testid="mix-hints"
        >
          <p>Drag a fader. Double-click sets 0 dB.</p>
          <p>A name picks the sound on the field.</p>
          <p>The arrow opens its chain.</p>
        </div>
      )}
    </div>
  )
}
