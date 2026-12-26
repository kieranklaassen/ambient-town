import {
  createContext,
  memo,
  useCallback,
  useContext,
  useEffect,
  useLayoutEffect,
  useMemo,
  useRef,
  useState,
  useSyncExternalStore,
  type CSSProperties,
  type PointerEvent as ReactPointerEvent,
  type ReactNode,
} from 'react'
import { createPortal } from 'react-dom'

import {
  findStripHost,
  MASTER_OWNER,
  type ChannelStrip,
  type Device,
  type MasterBus,
  type Operation,
  type SoundKind,
} from '@kieranklaassen/live-mix'
import {
  deviceSkin,
  FADER_MAX_DB,
  FADER_MIN_DB,
  faderDbToLevel,
  type InfoProps,
  infoProps,
  infoText,
  levelToFaderDb,
  Meter,
  type MeterSource,
  normalizeValue,
  PeakReadout,
  QUIET_SKIN,
  SoundIcon,
  STRIP_INFO,
  Tick,
  useInserts,
  useMaybeArbiter,
  useMeter,
  useStrip,
  useStripMeter,
  type UseStripResult,
} from '@kieranklaassen/live-mix/react'
import type { ProFader } from '@kieranklaassen/live-mix/pro-ui'

import { INPUT_TRACK, SYNTH_TRACK } from '@/audio/arrangement-score'
import type { LiveControlId } from '@/audio/live-controls'
import type { LiveEngine } from '@/audio/live-engine'
import type { StripToolId } from '@/audio/strip-tools'
import { Fader, Knob } from '@/pro'
import { useChannelCarry } from './channel-carry'
import type { KeptChain } from './channel-merge'
import { KeysIcon, SIGN, SpeakerIcon } from './channel-signs'
import { CarriedPanel, MergeAskPanel, type CarriedSound, type MergeAskSide } from './channel-panels'
import type { DeviceChannel } from './device-strip'
import { soundKindLabel } from './family-hue'
import { DeskCell, DeskEdge } from './desk-panel'
import { keyLine } from './info-keys'
import type { MixerMuteAction } from './keymap'
import { dbText, shownDb, useLevelInDb } from './level-slider'
import { listed } from './listed'
import { DEFAULT_MASTER_SETTINGS } from './master-controls'
import { resetPeaks, soundPeakKey, useHeldPeak, usePeakResets, type PeakKey } from './peak-holds'
import { ChevronDown } from './picker'
import { MASTER_PEAK_HOT_DB, PEAK_HOT_DB, READING_FLOOR_DB, SILENT_READING, readingText } from './signal-flow'
import StripToolCells, { ToolReductionMeter, ToolReductionReadout } from './strip-tool-cells'
import { useSwitchedOff } from './use-station-notes'
import { FLAT_UNDER_ROWS, FLAT_UNDER_ROWS_BESIDE, LOW_UNDER_ROWS } from './workstation-layout'

/** One brush in the mix: the sample, its colour, and the track its strokes play through. */
export interface MixChannel {
  sampleId: number
  name: string
  colour: number
  kind: SoundKind | null
  /** The strokes that play through its strip: its own, and those of the sounds merged into it. */
  strokes: number
  /** Its strip in the mix: the sound's own track's, or the one a merged channel's sounds share. */
  strip: ChannelStrip
  /** How many of the strip's first inserts are not effects: a track's trim, none on a merged channel's. */
  pinned: number
  /** The sounds merged into this channel, first used first; none for a channel of one sound. */
  merged?: readonly CarriedSound[]
  /**
   * A merge or a split has moved the channel to another strip and the engine has not built it yet: `strip`
   * is still the one from before, which an edit would reach under a name the arrangement no longer uses for
   * this channel. The strip takes no edit until the engine has caught up.
   */
  behind?: boolean
}

/** Merging two channels of the mix into one, and splitting a merged one again: the page does both. */
export interface MixMerging {
  /** A merge that waits on which chain of effects to keep: the channel that goes, and the one that stays. */
  ask: { from: number; into: number } | null
  /** The name of one strip was let go on another: the first goes into the second, once it is known which chain is kept. */
  onRequest: (from: number, into: number) => void
  /** The answer to `ask`. */
  onKeep: (from: number, into: number, keep: KeptChain) => void
  onCancel: () => void
  /** Gives a merged sound a strip of its own again; with a channel's own sound, every sound merged into it. */
  onSplit: (sampleId: number) => void
}

/** The keys' channel as the mix shows it: the page keeps its level and pan. */
export interface MixKeys {
  level: number
  pan: number
  onLevelChange: (level: number) => void
  onPanChange: (pan: number) => void
}

/**
 * A hand took a fader or a pan that the page keeps, those of the keys, the mic and the Master, or let it go: what it
 * turns meanwhile is one step of undo, and none where it was called off. A sound's strip keeps its own.
 */
export type ControlHeld = (id: LiveControlId, held: boolean) => void

/** What the page hands the Mix view: the painted sounds, and the keys' level and pan. */
export interface MixProps {
  channels: readonly MixChannel[]
  /** The sample whose strokes are selected or being painted; its strip is marked. */
  activeSampleId: number | null
  onSelect: (sampleId: number) => void
  keys: MixKeys
  /** Where a fixed control (keys, mic, master) stops, as a linear level. */
  maxLevel: number
  onHeld?: ControlHeld
  /** Left out, the strips cannot be merged. */
  merging?: MixMerging
}

/** The mic's channel: the page keeps whether it is on, heard, and its level and pan. */
export interface MixMic {
  on: boolean
  /** Its device is being opened: the browser may be asking whether the page may use the microphone. */
  busy?: boolean
  /** Switched on for a Link channel that is not playing in yet: it attaches by itself when it can. */
  waiting?: boolean
  /** The input is set to a Link channel another program sends: no microphone is asked for. */
  link?: boolean
  /** Why the input last could not be opened, in words for the person; null when it opened, or was not asked. */
  error?: string | null
  /**
   * Opens the live input, and closes it: what the power switch of the Live input block does, on the
   * strip too. Left out, the strip only says whether the input is on.
   */
  onOnChange?: (on: boolean) => void
  monitor: boolean
  level: number
  pan: number
  onMonitorChange: (monitor: boolean) => void
  onLevelChange: (level: number) => void
  onPanChange: (pan: number) => void
}

/**
 * How far up a strip's fader 0 dB is, from 0 to 1. The fader goes straight in dB, as the meter beside it
 * is drawn, so the top of the meter is here; what is over it is the fader's own, the dB it can add.
 */
const UNITY = normalizeValue(0, FADER_MIN_DB, FADER_MAX_DB, 'linear')
/** The level at the top of the scale: a painted sound's own fader goes as far. */
const TOP_LEVEL = faderDbToLevel(FADER_MAX_DB)
const PEAK_AND_RMS = ['peak', 'rms'] as const
const PAN_KNOB_PX = 32
/** The least a dial is drawn at. Its figure is not under it then: it shows beside the hand while the dial is turned. */
const LOW_PAN_KNOB_PX = 28
/** F1 to F8 switch the first eight strips, as their numbers do. */
const KEYED_STRIPS = 8

/** A fader's level as it is read out: "−6.0 dB", "+1.5 dB", and "−∞ dB" at the bottom. */
export const levelText = (level: number): string => dbText(levelToFaderDb(level))

// Where the numbers of a meter are written: Out, at the end of a chain, writes them the same way.
export { READING_FLOOR_DB, readingText }

/** The door into a chain shows this many plate colours; past them it shows the count. */
const MOST_PLATES = 6
/** As many have room beside the word on the strip of a sound. */
const FEW_PLATES = 4

/** The plate colour of each effect: its own where it has a look of its own, else null. */
export function platesOf(inserts: readonly Device[]): (string | null)[] {
  return inserts.map((device) => {
    const skin = deviceSkin(device)
    return skin && skin !== QUIET_SKIN ? skin.plate : null
  })
}

/**
 * The effects of a chain as its strip counts them: what the person has on the
 * channel, without what the app pins there and without the strip of the desk
 * the whole mix is on, which the edge of the strip shows (`DeskEdge`).
 */
export function ownEffects(live: LiveEngine | null, inserts: readonly Device[], pinned = 0): readonly Device[] {
  return inserts.slice(pinned).filter((device) => !live?.isDeskStrip(device))
}

export function effectsText(count: number): string {
  if (count <= 0) return 'No effects'
  return count === 1 ? '1 effect' : `${count} effects`
}

export function strokesText(count: number): string {
  return count === 1 ? '1 stroke' : `${count} strokes`
}

/** What the note of a merged channel says: how many sounds play through it. */
export function soundsText(count: number): string {
  return count === 1 ? '1 sound' : `${count} sounds`
}


/** A turn back to the start: what Reset peaks is drawn as where the tabs' row has no room for the words. */
function ResetIcon() {
  return (
    <svg {...SIGN}>
      <path d="M1.5 5A3.5 3.5 0 1 0 2.5 2.5L1.5 3.5M1.5 1.5V3.5H3.5" />
    </svg>
  )
}

interface Toggle {
  on: boolean
  onChange: (on: boolean) => void
}

/** What the info view says about the parts of a strip that differ from one kind of strip to the next. */
interface StripInfo {
  /** The strip as a whole: its frame, and its name where that is plain text. */
  strip: InfoProps
  /** The dim line under the name. */
  note: InfoProps
  /** Where mute is not the plain mute of a channel. */
  mute?: string
  level: string
  /** What the meter reads. What its bars are is said after it. */
  meter: string
  /** The bars, where they are not a strip's usual ones: the Master's. */
  bars?: string
  /** What is counted as an effect here, and what else opening the chain does. */
  chain: string
}

/** Added to a control that waits for the engine. */
const NEEDS_AUDIO = 'Works once audio has started.'
/** How two channels are merged, on the name that is carried. */
const MERGE_BY_NAME =
  'Dragged onto the name of another sound it merges the two channels: this one goes into that one, and its strokes play through that strip from then on, at that strip\'s level and pan and not at its own. With a finger, hold the name a moment first. If both have effects you are asked which chain to keep.'
const METER_BARS =
  'The wide bar is the peak, with a mark that holds the highest one for a moment, and the narrow bar the average level (RMS), both read against the scale beside the fader. They are lit in segments: warm from −12 dB, hot from −6.'
const METER_RESET = 'A click on the meter resets the peak number and the lamp over the bars.'
const STRIP_MUTE =
  'Silences this channel in the mix: M is filled while it is silent, and another press brings it back. Its effects keep their settings.'

interface StripProps {
  /** What the strip is called in test ids: a sample id, or keys, mic, master. */
  id: string
  name: string
  /** What the channel is or holds, as words: read out, and in the title of its glyph. */
  note: string
  /** A word or two on the line under the name: which instrument, whether the input is on. */
  says?: string
  /** The glyph before the name: a sound's kind, the keys, the speakers. */
  noteIcon?: ReactNode
  /** The Master: a little wider than the narrowest strips, and held at the right edge. */
  wide?: boolean
  selected?: boolean
  /** A click on the name; without it the name is plain text. */
  onSelect?: () => void
  /** A sound's strip: the sample it is of, for a name carried onto it. */
  channel?: number
  /** The press on the name that may carry the strip onto another. */
  onNamePointerDown?: (event: ReactPointerEvent<HTMLElement>) => void
  /** Its name is being carried: the strip is dimmed where it stands. */
  carried?: boolean
  /** A carried name is over it: let go here, that channel goes into this one. */
  dropTarget?: boolean
  /** A click on the note; without it the note is plain text. */
  onNote?: () => void
  /** How many sounds are merged into this one: what the note that is a door shows. */
  carries?: number
  /** The note is the switch of what plays into the strip, as the mic's is: lit while it is switched on. */
  power?: Toggle & { title: string; disabled?: boolean }
  /** Not heard right now: muted, silenced by a solo elsewhere, or switched off. */
  quiet?: boolean
  /** Switched off altogether, as the mic is until it is enabled. */
  off?: boolean
  disabled?: boolean
  /** Drawn as it is, and out of reach of the pointer and the keys for the moment (`MixChannel.behind`). */
  inert?: boolean
  pan?: { value: number; onChange: (pan: number) => void; onStart?: () => void; onEnd?: () => void }
  mute?: Toggle
  solo?: Toggle
  /** The channel's place in the mix, counted from 1: F1 to F8 mute the first eight. */
  number?: number
  /** Whose held peak the strip shows: under its meter, and on the Master at its head. */
  peak: PeakKey
  /** The Master's peak has a name of its own. */
  peakTestId?: string
  /** The strip's own tools, a row of cells: EQ and Comp, and Limit on the Master. */
  tools?: ReactNode
  /** Two numbers where the other strips have pan: the Master's average level, and what its limiter takes off. */
  readings?: ReactNode
  /** A meter of what a tool takes off, beside the level meter. */
  reduction?: ReactNode
  /** The fader, as a linear level (1 is 0 dB). */
  level: number
  onLevelChange: (level: number) => void
  onLevelStart?: () => void
  onLevelEnd?: () => void
  /** Where this fader stops, when that is short of the top of the scale. */
  maxLevel?: number
  /** The level a new piece has, which is said quietly: 1 where it is not said, as on every strip but the Master's. */
  usualLevel?: number
  meter: MeterSource | null
  /** The colour across the top of the strip, and its meter: the colour of the sound it carries, or the channel's own (`--al-ch-*`). */
  hue?: string
  effects: number
  /** The plate colour of each effect that has a look of its own, in chain order; null for one that has none. */
  plates?: readonly (string | null)[]
  onOpenChain: () => void
  /** Whose strip it is in the piece: the desk of the mix has a place on it by this name. */
  owner: string
  /** Opens the chain where the desk's own strip stands in it. */
  onOpenDesk: () => void
  info: StripInfo
}

/**
 * Whether the strip stands beside the chain it belongs to, at the left of its devices: the strip as in
 * the Mix, without its name and its door. The bar's tab over it says whose it is, and its chain is open.
 */
const SideContext = createContext(false)

/**
 * The figures of the one scale every fader and its meter are read against, in dB. They stand on the
 * Master, which is always in sight: every strip has the scale's marks at the same heights.
 */
const SCALE_MARKS = '6 0 -6 -12 -24 -36 -48 -60'

/** The scale as marks alone, between a strip's fader and its meter: a long one at each 12 dB from 0 down, and 0 the strongest. */
function ScaleMarks() {
  return (
    <svg className="al-strip__scale" viewBox="0 0 8 66" preserveAspectRatio="none" aria-hidden="true">
      <path d="M0 18H8M0 30H8M0 42H8M0 54H8M0 66H8M4 0H8M4 12H8M4 24H8M4 36H8M4 48H8M4 60H8" />
      <path className="al-strip__zero" d="M0 6H8" />
    </svg>
  )
}

/**
 * Every level is in dB, which the Master's says once for all of them: the figure of a strip is drawn
 * without the unit. A screen reader hears the two together.
 */
function withoutUnit(fader: ProFader | null) {
  if (!fader) return
  Object.defineProperty(fader, 'parts', { configurable: true, get: () => [fader.as(fader.value).replace(/ dB$/, ''), ''] })
  fader.touch()
}

/**
 * How much of itself a strip has the height for: all of it (`tall`), all but the room for the pan's figure (`low`), or
 * a fader that lies along it with no meter beside it (`flat`).
 */
const HeightContext = createContext<'tall' | 'low' | 'flat'>('tall')

/** The last word of a name, where it is a short one: a note, a number, what tells two sounds of one name apart. */
export function nameEnd(name: string): string {
  return /\S\s+(\S{1,6})$/.exec(name)?.[1] ?? ''
}

/**
 * A name in two parts that are near as long as each other, so that it is whole on two lines where one is
 * too short for it: "Felt piano" and "phrase Am". A name of one word is one part. The space between them is
 * neither's: at the end of a line it would take room from the words.
 */
export function nameLines(name: string): [string, string] {
  const words = name.trim().split(/\s+/)
  let best = 0
  let least = Infinity
  for (let at = 1; at < words.length; at++) {
    const longer = Math.max(words.slice(0, at).join(' ').length, words.slice(at).join(' ').length)
    if (longer < least) [best, least] = [at, longer]
  }
  if (best === 0) return [name, '']
  return [words.slice(0, best).join(' '), words.slice(best).join(' ')]
}

/**
 * The name of a strip: on one line where the strip is wide enough for it, else on two (`bar.css`). A part
 * still too long is cut, the last one before its last word, which stays whole. The one line of a low bar
 * is cut in that same place, and draws what comes before it from `data-begin`.
 */
function Name({ name }: { name: string }) {
  const [first, rest] = nameLines(name)
  const end = rest && nameEnd(name)
  const middle = end ? rest.slice(0, -end.length) : rest
  return (
    <>
      <span className="al-strip__name-part">{first}</span>
      {rest && (
        <>
          {/* Read out and copied; drawn as the gap between the two. */}
          {' '}
          <span className="al-strip__name-part al-strip__name-part--last" data-begin={`${first} ${middle}`.trim()}>
            {middle && <span className="truncate">{middle}</span>}
            {end && <span className="al-strip__name-end">{end}</span>}
          </span>
        </>
      )}
    </>
  )
}

/**
 * One strip, a calm column: its colour and whose it is, pan beside mute and solo, the fader beside its
 * meter on one scale, each with its figure under it, and the strip's own tools with the way into its
 * chain. The Master has its readings where the others have pan, mute and solo. Which of those a low bar leaves out, and in what order, the stylesheet says (`bar.css`).
 */
function Strip({
  id,
  name,
  note,
  says,
  noteIcon,
  wide = false,
  selected = false,
  onSelect,
  channel,
  onNamePointerDown,
  carried = false,
  dropTarget = false,
  onNote,
  carries = 0,
  power,
  quiet = false,
  off = false,
  disabled = false,
  inert = false,
  pan,
  mute,
  solo,
  number,
  peak,
  peakTestId,
  tools,
  readings,
  reduction,
  level,
  onLevelChange,
  onLevelStart,
  onLevelEnd,
  maxLevel,
  usualLevel = 1,
  meter,
  hue,
  effects,
  plates,
  onOpenChain,
  owner,
  onOpenDesk,
  info,
}: StripProps) {
  const side = useContext(SideContext)
  const height = useContext(HeightContext)
  const flat = height === 'flat'
  // On a remote nothing here waits for audio: the mix, its meters and the chains are the main station's.
  const mixOff = useSwitchedOff('mixer')
  const metersOff = useSwitchedOff('meters')
  const chainOff = useSwitchedOff('chain')
  const testId = `mixer-strip-${id}`
  const most = maxLevel ?? TOP_LEVEL
  const stops = most < TOP_LEVEL
  const { db, take, levelAt } = useLevelInDb(level, 1, most)
  // A press on the peak lets go of the meter's mark and lamp too: the meter is drawn anew.
  const resets = usePeakResets(peak)
  const meterProps = {
    bars: PEAK_AND_RMS,
    showReadout: false,
    look: 'segments',
    label: `${name} level`,
    info: infoText(info.meter, info.bars ?? METER_BARS, METER_RESET, metersOff?.info),
    'data-testid': `${testId}-meter`,
  } as const
  const waiting = disabled && (mixOff?.info ?? NEEDS_AUDIO)
  const keyed = number !== undefined && number <= KEYED_STRIPS && keyLine(`mixer.mute.${number}` as MixerMuteAction)
  const chainLabel = `Open the chain of ${name}: ${effectsText(effects).toLowerCase()}`
  const sign = noteIcon ?? <i aria-hidden="true" className="al-strip__dot" />
  /** The name is the button; the sign and the number that stand before it are a part of the same press. */
  const press = onSelect && !side ? { onClick: onSelect, onDoubleClick: onOpenChain, onPointerDown: onNamePointerDown } : undefined
  /** Whose strip it is: its name, over the whole head. */
  const whose = onSelect ? (
    <button
      type="button"
      aria-pressed={selected}
      title={`${name}: pick this sound`}
      onClick={onSelect}
      onDoubleClick={onOpenChain}
      onPointerDown={onNamePointerDown}
      className="al-strip__name"
      data-testid={`${testId}-name`}
      {...infoProps(
        'Sound',
        infoText(
          selected
            ? 'The sound in hand: the brush, or the sound of the selected stroke, which is why its strip is marked. A click makes it the brush and switches to the paint tool. A double-click opens its chain.'
            : 'Makes this sound the brush and switches to the paint tool, so the next stroke you paint is this sound. Its strip is then the marked one. A double-click opens its chain.',
          onNamePointerDown && MERGE_BY_NAME,
        ),
      )}
    >
      <Name name={name} />
    </button>
  ) : (
    // Inside the switch of the Mic it is a part of the press, whose title says what that does.
    <span className="al-strip__name" title={power ? undefined : name} data-testid={`${testId}-name`}>
      <Name name={name} />
    </span>
  )
  const highest = <StripPeak id={peak} name={name} testId={peakTestId ?? `${testId}-peak`} />
  return (
    <section
      className={`al-strip ${side ? 'al-strip--side' : ''} ${wide ? 'al-strip--wide' : ''} ${selected && !side ? 'al-strip--selected' : ''} ${off ? 'al-strip--off' : ''} ${carried ? 'al-strip--carried' : ''} ${dropTarget ? 'al-strip--drop' : ''}`}
      style={{ '--al-strip-hue': hue, '--al-fader-over': 1 - UNITY } as CSSProperties}
      aria-label={`${name} strip`}
      data-testid={testId}
      data-channel={side ? undefined : channel}
      inert={inert}
      data-selected={(selected && !side) || undefined}
      data-quiet={quiet || undefined}
      data-carried={carried || undefined}
      data-drop={dropTarget || undefined}
      data-side={side ? '' : undefined}
      data-flat={flat ? '' : undefined}
      {...info.strip}
    >
      <div className="al-strip__head" data-says={onNote || says || power ? '' : undefined}>
        {power ? (
          <div className="al-strip__note al-strip__note--power">
            <Tick
              on={power.on}
              onChange={power.onChange}
              // The word that shows is part of the name: "Opening" and "Waiting" are said too.
              aria-label={`${name} input: ${note}`}
              title={power.title}
              disabled={disabled || power.disabled}
              data-testid={`${testId}-power`}
              {...info.note}
            >
              {!side && whose}
              <span className="al-strip__says" data-testid={`${testId}-note`}>
                {note}
              </span>
            </Tick>
          </div>
        ) : (
          <>
            {/* A merged channel's words are a door, on the line under its name. */}
            {onNote ? (
              <span className="al-strip__sign" aria-hidden="true" {...press}>
                {sign}
              </span>
            ) : (
              <p
                className="al-strip__note al-strip__sign"
                title={note}
                {...press}
                data-testid={`${testId}-note`}
                {...info.note}
              >
                {sign}
                <span className="sr-only">{note}</span>
              </p>
            )}
            {number !== undefined && (
              <span
                className="al-strip__place"
                aria-hidden="true"
                title={keyed ? `Channel ${number}: F${number} mutes it` : `Channel ${number}`}
                {...press}
              >
                {number}
              </span>
            )}
            {!side && whose}
            {onNote ? (
              <button
                type="button"
                aria-haspopup="dialog"
                title={note}
                onClick={onNote}
                className="al-strip__note al-strip__note--door"
                data-testid={`${testId}-note`}
                // How many sounds it carries besides its own, written by the stylesheet: what is read out is the whole count.
                data-more={`+${carries}`}
                {...info.note}
              >
                <span className="sr-only">{note}</span>
                <ChevronDown />
              </button>
            ) : (
              says && (
                <span className="al-strip__says" aria-hidden="true" {...info.note}>
                  {says}
                </span>
              )
            )}
          </>
        )}
        {/* What leaves for the speakers is read with its word before it, over the average and the limiter. */}
        {wide && (
          <div className="al-strip__reading al-strip__reading--peak">
            <span aria-hidden="true">Peak</span>
            {highest}
          </div>
        )}
      </div>
      {(pan || mute || solo) && (
        <div className="al-strip__balance">
          {pan && (
            <Knob
              label={`${name} pan`}
              hideLabel
              value={pan.value}
              min={-1}
              max={1}
              step={0.01}
              usual={0}
              unit="pan"
              size={height === 'tall' ? PAN_KNOB_PX : LOW_PAN_KNOB_PX}
              hideValue={height !== 'tall'}
              disabled={disabled}
              onGrab={pan.onStart}
              onMove={pan.onChange}
              onRelease={pan.onEnd}
              className="al-strip__pan"
              // In the middle it says so quietly: what was panned is read first.
              data-usual={pan.value === 0 ? '' : undefined}
              data-testid={`${testId}-pan`}
              {...infoProps(`${name} pan`, infoText(STRIP_INFO.pan, waiting))}
            />
          )}
          {(mute || solo) && (
            <div className="al-strip__switches">
              {mute && (
                <button
                  type="button"
                  aria-pressed={mute.on}
                  aria-label={`Mute ${name}`}
                  title={mute.on ? 'Muted: a press brings it back' : 'Mute: a press silences it'}
                  disabled={disabled}
                  onClick={() => mute.onChange(!mute.on)}
                  className="al-strip__switch"
                  data-tone="mute"
                  data-testid={`${testId}-mute`}
                  {...infoProps('Mute', infoText(info.mute ?? STRIP_MUTE, waiting, keyed))}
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
                  className="al-strip__switch"
                  data-tone="solo"
                  data-testid={`${testId}-solo`}
                  {...infoProps('Solo', infoText(STRIP_INFO.solo, waiting))}
                >
                  S
                </button>
              )}
            </div>
          )}
          {flat && highest}
        </div>
      )}
      {readings && <div className="al-strip__readings">{readings}</div>}
      <div className="al-strip__fade">
        <Fader
          label={`${name} level`}
          hideLabel
          value={db}
          min={FADER_MIN_DB}
          max={FADER_MAX_DB}
          step={0.1}
          usual={0}
          unit="dB"
          // Straight in dB, as the meter beside it is drawn, so the one scale is read by both.
          taper="linear"
          ref={wide ? undefined : withoutUnit}
          marks={wide && !flat ? SCALE_MARKS : ''}
          flat={flat}
          disabled={disabled}
          onGrab={() => {
            take()
            onLevelStart?.()
          }}
          // Where it stops short of the top it is held there by the level it is handed back.
          onMove={(at) => onLevelChange(levelAt(at))}
          onRelease={onLevelEnd}
          className="al-strip__fader"
          data-usual={db === shownDb(usualLevel) ? '' : undefined}
          data-testid={`${testId}-fader`}
          {...infoProps(
            `${name} level`,
            infoText(
              info.level,
              `The meter beside it is read against the same scale, with a long mark at each 12 dB below 0 and its figures on the Master: 0 is the level the channel came in at. ${
                stops ? `It stops at ${levelText(most)}, the most this channel takes.` : 'What is over the 0 is the 6 dB it can add.'
              } Its number can be typed.`,
              waiting,
            ),
          )}
          meter={
            !flat && (
              <div slot="meter" className="al-strip__meters">
                {!wide && <ScaleMarks />}
                {/* A click on the bars lets go of the peak, as the number under them does; the meter puts its own lamp out. */}
                <div className="al-strip__meter" onClick={() => resetPeaks(peak)}>
                  {meter ? <Meter key={resets} {...meterProps} source={meter} /> : <Meter {...meterProps} reading={SILENT_READING} />}
                </div>
                {reduction}
              </div>
            )
          }
        />
        {!flat && !wide && highest}
      </div>
      <div className="al-strip__foot">
        {tools}
        {!side && (
          <button
            type="button"
            aria-label={chainLabel}
            title={chainLabel}
            onClick={onOpenChain}
            className="al-cell al-strip__chain"
            data-usual={effects === 0 ? '' : undefined}
            data-many={effects > MOST_PLATES ? 'always' : effects > FEW_PLATES ? 'narrow' : undefined}
            data-testid={`mix-open-chain-${id}`}
            {...infoProps(
              'Chain',
              disabled
                ? infoText(
                    'The door into the chain of this channel: where its sound starts, each effect, and where it goes, from left to right.',
                    chainOff?.info ?? 'Its effects are counted once audio has started.',
                  )
                : infoText(
                    effects > 0
                      ? 'The door into the chain of this channel, with each effect and its knobs from left to right. It shows the effects the sound runs through, each as a chip in the colour of its plate, in order (a grey one is an effect with no look of its own), and says how many they are where there is no room for a chip of each. Mix, the first tab of the bottom bar, comes back here.'
                      : 'The door into the chain of this channel, where Add effect… puts an effect on; it has none yet. Mix, the first tab of the bottom bar, comes back here.',
                    info.chain,
                  ),
            )}
          >
            <span className="al-strip__effects">Effects</span>
            {effects > 0 && (
              <>
                {plates && plates.length > 0 && (
                  <span className="al-strip__plates" aria-hidden="true" data-testid={`${testId}-plates`}>
                    {plates.slice(0, MOST_PLATES).map((plate, index) => (
                      <i key={index} style={plate ? { background: plate } : undefined} />
                    ))}
                  </span>
                )}
                <span className="al-strip__count" data-testid={`${testId}-effects`}>
                  {effects}
                </span>
              </>
            )}
            <span aria-hidden="true" className="al-arrow" />
          </button>
        )}
      </div>
      <DeskEdge owner={owner} name={name} named={wide} disabled={disabled} onOpen={onOpenDesk} testId={`${testId}-desk`} />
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

/**
 * Which of a strip's faders are in hand. A fader that leaves the page in the
 * middle of a move (its chain opened by a key or by an agent, another channel
 * picked beside a chain) never says it was let go, and the arrangement would
 * hold it against an agent's edits from then on: what is still in hand is let
 * go as the strip goes.
 */
function useInHand(owner: string): Set<'level' | 'pan'> {
  const arbiter = useMaybeArbiter()
  const [inHand] = useState(() => new Set<'level' | 'pan'>())
  useEffect(
    () => () => {
      if (!arbiter || inHand.size === 0) return
      for (const param of inHand) arbiter.release({ kind: 'strip', owner, param })
      inHand.clear()
      // As a fader's own release does: the next edit is its own undo step.
      arbiter.endGesture()
    },
    [arbiter, owner, inHand],
  )
  return inHand
}

/** What a sound's strip asks of the mix, by the sound: made once, so a strip is handed the same at every render. */
interface SoundStripActs {
  select: (sampleId: number) => void
  openChain: (sampleId: number) => void
  openDesk: (sampleId: number) => void
  takeName: (sampleId: number, event: ReactPointerEvent<HTMLElement>) => void
  showMerged: (sampleId: number) => void
}

/** The acts of the last render, through a set of functions that never changes. */
function useStableActs(acts: SoundStripActs): SoundStripActs {
  const latest = useRef(acts)
  useLayoutEffect(() => {
    latest.current = acts
  })
  return useState<SoundStripActs>(() => ({
    select: (sampleId) => latest.current.select(sampleId),
    openChain: (sampleId) => latest.current.openChain(sampleId),
    openDesk: (sampleId) => latest.current.openDesk(sampleId),
    takeName: (sampleId, event) => latest.current.takeName(sampleId, event),
    showMerged: (sampleId) => latest.current.showMerged(sampleId),
  }))[0]
}

/**
 * Everything one brush laid down: its strokes' level, pan, mute and solo, saved and undone with them. The
 * page renders the mix with everything else it does, so a strip renders with it only when what it is handed
 * changed; what its channel does it hears from the channel itself.
 */
const SoundStrip = memo(function SoundStrip({
  live,
  channel,
  number,
  selected,
  acts,
  carries = false,
  carried,
  dropTarget,
  showsMerged = false,
}: {
  live: LiveEngine | null
  channel: MixChannel
  /** Its place in the mix, counted from 1. */
  number: number
  selected: boolean
  acts: SoundStripActs
  /** Its name can be carried onto another strip, to merge the two. */
  carries?: boolean
  carried?: boolean
  dropTarget?: boolean
  /** The list of sounds merged into this channel can be opened. */
  showsMerged?: boolean
}) {
  const s = useStrip(channel.strip)
  const inHand = useInHand(s.name)
  const meter = useStripMeter(channel.strip)
  const merged = channel.merged ?? []
  const names = [channel.name, ...merged.map((sound) => sound.name)]
  // The first insert is the strokes' own level trim, not an effect.
  const effects = ownEffects(live, s.inserts, channel.pinned)
  return (
    <Strip
      id={String(channel.sampleId)}
      channel={channel.sampleId}
      onNamePointerDown={carries ? (event) => acts.takeName(channel.sampleId, event) : undefined}
      carried={carried}
      dropTarget={dropTarget}
      onNote={showsMerged && merged.length > 0 ? () => acts.showMerged(channel.sampleId) : undefined}
      carries={merged.length}
      inert={channel.behind}
      name={channel.name}
      hue={`var(--lm-brush-${channel.colour})`}
      note={merged.length > 0 ? soundsText(names.length) : strokesText(channel.strokes)}
      noteIcon={channel.kind && <SoundIcon kind={channel.kind} className="shrink-0" />}
      selected={selected}
      onSelect={() => acts.select(channel.sampleId)}
      quiet={s.mute || s.implicitlyMuted}
      pan={{
        value: s.pan,
        onChange: (pan) => s.setPan(pan),
        onStart: () => {
          inHand.add('pan')
          s.touch('pan')
        },
        onEnd: () => {
          inHand.delete('pan')
          s.release('pan')
        },
      }}
      mute={{ on: s.mute, onChange: (mute) => s.setMute(mute) }}
      solo={{ on: s.solo, onChange: (solo) => s.setSolo(solo) }}
      number={number}
      peak={soundPeakKey(channel.sampleId)}
      tools={
        <StripToolCells
          live={live}
          channel="sound"
          target={{ host: channel.strip, pinned: channel.pinned }}
          sampleId={channel.sampleId}
          kind={channel.kind}
          name={channel.name}
          id={String(channel.sampleId)}
        />
      }
      level={s.level}
      onLevelChange={(level) => s.setLevel(level)}
      onLevelStart={() => {
        inHand.add('level')
        s.touch('level')
      }}
      onLevelEnd={() => {
        inHand.delete('level')
        s.release('level')
      }}
      meter={meter}
      effects={effects.length}
      plates={platesOf(effects)}
      onOpenChain={() => acts.openChain(channel.sampleId)}
      owner={channel.strip.name}
      onOpenDesk={() => acts.openDesk(channel.sampleId)}
      info={{
        strip: infoProps(
          'Sound strip',
          'Every stroke painted with this sound plays through this strip, so its level, pan, mute, solo and effects act on all of them at once. What is set here is saved with the arrangement and can be undone.',
        ),
        note:
          merged.length > 0
            ? infoProps(
                'Merged sounds',
                infoText(
                  `This channel carries ${names.length} sounds merged into one: ${listed(names)}, ${strokesText(channel.strokes)} in all. A click lists them, each with the way to split it off onto a strip of its own again.`,
                  channel.kind && `${channel.name} is a sound of this kind: ${soundKindLabel(channel.kind, channel.sampleId)}.`,
                ),
              )
            : infoProps(
                'Strokes',
                infoText(
                  `${strokesText(channel.strokes)} on the field ${channel.strokes === 1 ? 'is' : 'are'} painted with this sound. The strip goes when the last of them is removed.`,
                  channel.kind && `The glyph is the kind of sound: ${soundKindLabel(channel.kind, channel.sampleId)}.`,
                  'The number beside it is the place of this channel in the mix.',
                ),
              ),
        level:
          'How loud this sound is in the mix: every stroke painted with it passes through this fader, after the effects of the sound. With Earlier layers set on the Mic channel, a recording turns its earlier takes down on these faders.',
        meter: 'What this sound sends to the Master, after its effects, pan, fader and mute.',
        chain: 'EQ and Comp count as effects. Opening the chain also makes this sound the brush.',
      }}
    />
  )
})

/** What the info view says of the highest peak of a strip. */
const peakInfo = (hot: string) =>
  `The highest peak this channel has reached since the number was last reset, in dBFS. ${hot}, and is filled with it once the channel has reached 0 and clipped. A press resets it, with the mark and the lamp of the meter. It is not saved with the piece.`
const PEAK_INFO = peakInfo('It turns to the hot colour from −6')
const MASTER_PEAK_INFO = peakInfo(
  'The limiter holds every piece just under 0, so here it turns to the hot colour only within a tenth of a dB of 0, which the mix reaches with the limiter off or its ceiling raised',
)

/**
 * The highest peak a channel has reached, and the button that lets it go. The
 * number follows the peaks as they are read (`peak-holds.tsx`), so it is the
 * one part of a strip that renders with them.
 */
function StripPeak({ id, name, testId }: { id: PeakKey; name: string; testId: string }) {
  const db = useHeldPeak(id)
  // On a remote the meters are the main station's: the number here has nothing to hold.
  const metersOff = useSwitchedOff('meters')
  const master = id === 'master'
  return (
    <PeakReadout
      db={db}
      hotDb={master ? MASTER_PEAK_HOT_DB : PEAK_HOT_DB}
      floorDb={READING_FLOOR_DB}
      onReset={() => resetPeaks(id)}
      // The name is what the button does, and stays as it is: MIDI Map lists a control by it. What it reads is said after it.
      aria-label={`Reset the peak of ${name}`}
      aria-description={`${readingText(db)} dBFS`}
      title="Highest peak, dBFS. A press resets it"
      className="al-strip__peak"
      // What leaves for the speakers is in full ink; a channel's own peak is what one looks up.
      data-usual={!master || db === -Infinity ? '' : undefined}
      data-testid={testId}
      {...infoProps('Peak', infoText(master ? MASTER_PEAK_INFO : PEAK_INFO, metersOff?.info))}
    />
  )
}

/** The Master's average level as a number, at a rate that can be read: "−∞" before audio. */
function MasterRms({ master }: { master: MasterBus | null }) {
  return master ? <MeteredRms master={master} /> : <Rms db={-Infinity} />
}

function MeteredRms({ master }: { master: MasterBus }) {
  const reading = useMeter(master, { fps: 8 })
  return <Rms db={reading.rms > 0 ? 20 * Math.log10(reading.rms) : -Infinity} />
}

function Rms({ db }: { db: number }) {
  return (
    <output data-usual={db === -Infinity ? '' : undefined} data-testid="mixer-master-rms">
      {readingText(db)}
    </output>
  )
}

const RMS_INFO = infoProps(
  'RMS',
  'The average level at the output, in dBFS, read after the master reverb and the effects on the Master. It follows how loud the mix sounds more closely than the peak does.',
)

/** The Master has no pan, mute or solo: its limiter stands there with its reading, and its other tools at its foot. */
const MASTER_FOOT: readonly StripToolId[] = ['eq', 'comp']
const MASTER_LIMIT: readonly StripToolId[] = ['limit']

/** Over the limiter's reading the Master has its average level. */
function MasterReading({ master }: { master: MasterBus | null }) {
  return (
    <div className="al-strip__reading" title="Average (RMS) level at the output, dBFS" {...RMS_INFO}>
      <span>RMS</span>
      <MasterRms master={master} />
    </div>
  )
}

/**
 * How many effects the master has, and the plate of each. `master` is the
 * master as its effects alone: the stage the vibe's medium sits in is no
 * effect of the chain, it is the Vibe of the paint toolbar.
 */
function MasterEffects({
  live,
  master,
  children,
}: {
  live: LiveEngine
  master: MasterBus
  children: (count: number, plates: readonly (string | null)[]) => ReactNode
}) {
  const inserts = ownEffects(live, useInserts(master))
  return <>{children(inserts.length, platesOf(inserts))}</>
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
  /** The same, brought to where the desk's own strip stands in that chain. */
  onOpenDesk: (channel: DeviceChannel, sampleId?: number) => void
  /**
   * Draws one channel's strip in place of the mix: what stands at the left of
   * its chain. A sound is the one with `sampleId`; without a strip of its own
   * yet (a brush not painted with), nothing is drawn.
   */
  side?: { channel: DeviceChannel; sampleId: number | null }
  /** How many rows the bar's view has: in a low one the faders lie flat. */
  rows?: number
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
  onHeld,
  instrument,
  mic,
  master,
  meters,
  onOpenChain,
  onOpenDesk,
  side,
  merging: handed,
  rows = Infinity,
}: MixViewProps) {
  // On a remote the gap says where the mix is worked: no strip is merged or split here, and a question
  // about a merge that was open when this station stopped playing is put away.
  const mixOff = useSwitchedOff('mixer')
  // On a remote the live input is the main station's: the Mic strip's switch says so.
  const inputOff = useSwitchedOff('live-input')
  const merging = mixOff ? undefined : handed
  const putAway = mixOff ? (handed?.ask ? handed.onCancel : undefined) : undefined
  useEffect(() => putAway?.(), [putAway])
  const carry = useChannelCarry((from, into) => merging?.onRequest(from, into))
  // The element the strips scroll in: a panel finds the strip it opens over there.
  const [stripsElement, setStripsElement] = useState<HTMLElement | null>(null)
  const { stripsRef } = carry
  const stripsHost = useCallback(
    (element: HTMLElement | null) => {
      stripsRef(element)
      setStripsElement(element)
    },
    [stripsRef],
  )
  // The channel whose list of merged sounds is open.
  const [listOf, setListOf] = useState<number | null>(null)
  const acts = useStableActs({
    select: onSelect,
    openChain: (sampleId) => {
      // Beside an open chain the sound is the brush already.
      if (!side) onSelect(sampleId)
      onOpenChain('sound', sampleId)
    },
    openDesk: (sampleId) => {
      if (!side) onSelect(sampleId)
      onOpenDesk('sound', sampleId)
    },
    takeName: (sampleId, event) => carry.onPointerDown(sampleId)(event),
    showMerged: setListOf,
  })
  const listedChannel = channels.find((channel) => channel.sampleId === listOf && (channel.merged?.length ?? 0) > 0)
  const ask = merging?.ask ?? null
  const askFrom = ask && channels.find((channel) => channel.sampleId === ask.from)
  const askInto = ask && channels.find((channel) => channel.sampleId === ask.into)
  // A question about a channel that has left the mix (an undo, an edit from elsewhere) is no question any more.
  const cancelAsk = merging?.onCancel
  const stale = ask !== null && !side && (!askFrom || !askInto)
  useEffect(() => {
    if (stale) cancelAsk?.()
  }, [stale, cancelAsk])
  const partOf = (sampleId: number, part: string) =>
    stripsElement?.querySelector<HTMLElement>(`[data-channel="${sampleId}"] ${part}`) ?? null
  const askSide = (channel: MixChannel): MergeAskSide => {
    const effects = ownEffects(live, channel.strip.inserts, channel.pinned)
    return {
      sampleId: channel.sampleId,
      name: channel.name,
      colour: channel.colour,
      effects: effects.map((device) => live?.engine.devices.get(device.id)?.name ?? device.id),
      plates: platesOf(effects),
    }
  }
  const carriedChannel = carry.carried && channels.find((channel) => channel.sampleId === carry.carried?.from)
  const overChannel = carry.carried && channels.find((channel) => channel.sampleId === carry.carried?.over)
  const handOn = (id: LiveControlId) => ({ onStart: () => onHeld?.(id, true), onEnd: () => onHeld?.(id, false) })
  const keysStrip = (s: UseStripResult | null) => (
    <Strip
      id="keys"
      name="Keys"
      hue="var(--al-ch-keys)"
      note={instrument}
      says={instrument}
      noteIcon={<KeysIcon />}
      disabled={!s}
      quiet={s ? s.mute || s.implicitlyMuted : false}
      pan={{ value: keys.pan, onChange: keys.onPanChange, ...handOn('synth.pan') }}
      mute={{ on: s?.mute ?? false, onChange: (mute) => s?.setMute(mute) }}
      number={channels.length + 1}
      peak="instrument"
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
      onLevelStart={handOn('synth.level').onStart}
      onLevelEnd={handOn('synth.level').onEnd}
      maxLevel={maxLevel}
      meter={meters.keys}
      effects={s ? ownEffects(live, s.inserts).length : 0}
      plates={s ? platesOf(ownEffects(live, s.inserts)) : undefined}
      onOpenChain={() => onOpenChain('instrument')}
      owner={SYNTH_TRACK}
      onOpenDesk={() => onOpenDesk('instrument')}
      info={{
        strip: infoProps(
          'Keys strip',
          'The instrument that the computer keys, a MIDI keyboard and the chords play, as one channel of the mix.',
        ),
        note: infoProps(
          'Instrument',
          `${instrument} is what the keys are playing right now. Another instrument is picked in the chain of the Keys, behind the arrow of this strip.`,
        ),
        level: 'How loud the instrument under the keys is in the mix, after its effects.',
        meter: 'What the keys send to the Master, after the effects, pan, fader and mute of this strip.',
        chain: 'EQ and Comp count as effects; the instrument itself does not.',
      }}
    />
  )
  // The mic's switch stands as the power switch of the Live input block does: lit while the input is on,
  // and while a Link channel is waited for, which a press lets go of.
  const micWaiting = mic.waiting ?? false
  const micOpening = (mic.busy ?? false) && !micWaiting
  const micSays = mic.busy ? 'Opening' : micWaiting ? 'Waiting' : mic.on ? 'On' : 'Off'
  const micStrip = (s: UseStripResult | null) => (
    <Strip
      id="mic"
      name="Mic"
      hue="var(--al-ch-mic)"
      note={micSays}
      says={micSays}
      power={
        mic.onOnChange && {
          on: mic.on || micWaiting,
          onChange: mic.onOnChange,
          title: micOpening
            ? 'The live input is being opened'
            : mic.on || micWaiting
              ? 'Switch the live input off'
              : (mic.error ?? 'Switch the live input on'),
          // One device is opened at a time: the browser's answer is waited for.
          disabled: micOpening,
        }
      }
      off={!mic.on}
      disabled={!s}
      // Mute is the monitor switch turned round: muted, the mic is not heard.
      quiet={!mic.on || !mic.monitor || (s?.implicitlyMuted ?? false)}
      pan={{ value: mic.pan, onChange: mic.onPanChange, ...handOn('input.pan') }}
      mute={{ on: !mic.monitor, onChange: (mute) => mic.onMonitorChange(!mute) }}
      number={channels.length + 2}
      peak="input"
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
      onLevelStart={handOn('input.level').onStart}
      onLevelEnd={handOn('input.level').onEnd}
      maxLevel={maxLevel}
      meter={meters.mic}
      effects={s ? ownEffects(live, s.inserts).length : 0}
      plates={s ? platesOf(ownEffects(live, s.inserts)) : undefined}
      onOpenChain={() => onOpenChain('input')}
      owner={INPUT_TRACK}
      onOpenDesk={() => onOpenDesk('input')}
      info={{
        strip: infoProps(
          'Mic strip',
          'The live input, a microphone or an instrument on an audio interface, as one channel of the mix. It is dimmed while the input is off or not monitored.',
        ),
        note: infoProps(
          'Input',
          !mic.onOnChange
            ? mic.on
              ? 'On: the device of the live input is open, and what it sends arrives at this strip.'
              : 'Off: nothing arrives at this strip until the live input is switched on. Its power switch is in the chain of the Mic, behind the arrow of this strip, and Record switches it on too.'
            : micOpening
              ? 'The live input is being opened: the browser may be asking whether this page may use the microphone.'
              : micWaiting
                ? 'Switched on, and the Link channel the input is set to is not playing in yet. It attaches by itself when it is in the Link session. A press stops the waiting.'
                : mic.on
                  ? 'On: the live input is open, and what it sends arrives at this strip. A press closes it, so nothing comes in, and Record opens it again when it is needed. It is the power switch in the chain of the Mic, here too.'
                  : infoText(
                      mic.error && `${mic.error} The chain of the Mic, behind the arrow of this strip, says more.`,
                      mic.link
                        ? 'Off: nothing arrives at this strip. A press listens to the Link channel the input is set to, and no microphone is asked for.'
                        : 'Off: nothing arrives at this strip. A press opens the input device. The first time, the browser asks whether this page may use the microphone.',
                      !mic.error && 'It is the power switch in the chain of the Mic, here too, and Record switches the input on as well.',
                      !s && (inputOff?.info ?? mixOff?.info ?? NEEDS_AUDIO),
                    ),
        ),
        mute: 'Whether the live input is heard in the mix: Hear myself on the Mic channel, turned round. M is filled while the input is silent, and another press brings it back. An input that is not heard is still recorded.',
        level:
          'How loud the live input is in the mix, after its effects. It is the same fader as Level on the Live input block. Where a take keeps the effects (A take keeps, on that block), it is recorded at this level too.',
        meter:
          'What the live input sends to the Master, after its effects, pan, fader and mute, so it is still while the input is muted. The meter on the Mic channel shows what the device itself sends.',
        chain: 'EQ and Comp count as effects. The device, its channels and Hear myself are there too.',
      }}
    />
  )
  const masterEffects = live && { host: live.masterEffects, pinned: 0 }
  const masterStrip = (effects: number, plates?: readonly (string | null)[]) => (
    <Strip
      id="master"
      name="Master"
      hue="var(--al-ch-master)"
      note="To speakers"
      noteIcon={<SpeakerIcon />}
      wide
      disabled={!live}
      tools={
        <StripToolCells
          live={live}
          channel="master"
          target={masterEffects}
          name="Master"
          id="master"
          only={MASTER_FOOT}
        />
      }
      peak="master"
      peakTestId="mixer-master-peak"
      readings={
        <>
          <MasterReading master={live?.engine.master ?? null} />
          {/* The limiter stands before what it takes off, level with the Solo of the other strips. */}
          <div className="al-strip__limit">
            <StripToolCells
              live={live}
              channel="master"
              target={masterEffects}
              name="Master"
              id="master"
              only={MASTER_LIMIT}
            />
            <ToolReductionReadout target={masterEffects} tool="limit" testId="mixer-master-limit" />
          </div>
        </>
      }
      reduction={<ToolReductionMeter target={masterEffects} tool="limit" testId="mixer-strip-master-reduction" />}
      level={master.level}
      onLevelChange={master.onLevelChange}
      onLevelStart={handOn('master.gain').onStart}
      onLevelEnd={handOn('master.gain').onEnd}
      maxLevel={maxLevel}
      usualLevel={DEFAULT_MASTER_SETTINGS.masterGain}
      meter={live?.engine.master ?? null}
      effects={effects}
      plates={plates}
      onOpenChain={() => onOpenChain('master')}
      owner={MASTER_OWNER}
      onOpenDesk={() => onOpenDesk('master')}
      info={{
        strip: infoProps(
          'Master strip',
          'Where every channel ends up: the sounds, the keys and the mic added together, on their way through the master reverb to the speakers. It stays at the right edge while the other strips scroll.',
        ),
        note: infoProps('Output', 'The Master is the end of the line: what leaves it goes to the speakers.'),
        level:
          'How loud everything is once the channels are added up. The master reverb and the effects on the Master come after this fader, so it also sets how hard they are driven. It is the same fader as Master gain in the chain of the Master.',
        meter: 'What goes to the speakers, after the master reverb and the effects on the Master.',
        bars: 'The bars show the peak, with a mark that holds the highest one for a moment, and the average level (RMS). At 0 dB the output clips.',
        chain: 'The plate reverb is one of them, as are EQ, Comp and Limit once they are on.',
      }}
    />
  )
  const height = rows < (side ? FLAT_UNDER_ROWS_BESIDE : FLAT_UNDER_ROWS) ? 'flat' : rows < LOW_UNDER_ROWS ? 'low' : 'tall'
  if (side) {
    const sound =
      side.channel === 'sound' ? channels.find((channel) => channel.sampleId === side.sampleId) : null
    return (
      <SideContext value>
        <HeightContext value={height}>
          {sound && (
            <SoundStrip
              key={sound.sampleId}
              live={live}
              channel={sound}
              number={channels.indexOf(sound) + 1}
              selected
              acts={acts}
            />
          )}
          {side.channel === 'instrument' &&
            (live ? <OfStrip strip={live.synth.strip}>{keysStrip}</OfStrip> : keysStrip(null))}
          {side.channel === 'input' &&
            (live ? <OfStrip strip={live.input.strip}>{micStrip}</OfStrip> : micStrip(null))}
          {side.channel === 'master' &&
            (live ? <MasterEffects live={live} master={live.masterEffects}>{masterStrip}</MasterEffects> : masterStrip(0))}
        </HeightContext>
      </SideContext>
    )
  }
  return (
    <HeightContext value={height}>
      <div
        role="region"
        id="device-mix"
        aria-labelledby="strip-view-mix"
        className="al-mix"
        data-testid="mixer"
        {...infoProps(
          'Mix',
          'One strip for everything that makes sound: each painted sound, then the keys and the mic, and the Master they all run into. The strips scroll sideways and the Master stays at the right edge.',
        )}
      >
        <div
          ref={stripsHost}
          className={`al-mix__strips ${carry.carried ? 'al-mix__strips--carrying' : ''}`}
          // How many strips it holds, the keys and the mic among them: the room it asks for is theirs at their widest.
          style={{ '--al-mix-strips': channels.length + 2 } as CSSProperties}
          data-testid="mixer-strips"
        >
          {channels.map((channel, index) => (
            <SoundStrip
              key={channel.sampleId}
              live={live}
              channel={channel}
              number={index + 1}
              selected={channel.sampleId === activeSampleId}
              acts={acts}
              carries={merging !== undefined && channels.length > 1}
              carried={carry.carried?.from === channel.sampleId}
              dropTarget={carry.carried?.over === channel.sampleId}
              showsMerged={merging !== undefined}
            />
          ))}
          {live ? <OfStrip strip={live.synth.strip}>{keysStrip}</OfStrip> : keysStrip(null)}
          {live ? <OfStrip strip={live.input.strip}>{micStrip}</OfStrip> : micStrip(null)}
        </div>
        <div
          className="al-mix__gap"
          data-testid="mixer-gap"
          {...(mixOff
            ? infoProps(mixOff.heading, mixOff.info)
            : channels.length === 0
              ? infoProps(
                  'No sounds yet',
                  'Nothing is painted on the field. The first stroke of a sound gives that sound a strip here, to the left of the keys.',
                )
              : {})}
        >
          {mixOff ? (
            <span className="truncate" title={mixOff.text} data-testid="mixer-off">
              {mixOff.text}
            </span>
          ) : (
            channels.length === 0 && <span className="truncate">Each sound you paint adds a strip</span>
          )}
        </div>
        {live ? <MasterEffects live={live} master={live.masterEffects}>{masterStrip}</MasterEffects> : masterStrip(0)}
        {carriedChannel &&
          createPortal(
            // The name in hand, under the pointer: what is carried, and where it would go.
            <div ref={carry.labelRef} className="al-mix__carried" aria-hidden="true" data-testid="mixer-carried">
              <span
                className="size-2 shrink-0 rounded-full"
                style={{ background: `var(--lm-brush-${carriedChannel.colour})` }}
              />
              <span className="truncate">{carriedChannel.name}</span>
              {overChannel && <span className="shrink-0 text-al-muted">into {overChannel.name}</span>}
            </div>,
            stripsElement?.closest<HTMLElement>('[data-lm-theme]') ?? document.body,
          )}
        {merging && ask && askFrom && askInto && (
          <MergeAskPanel
            anchor={partOf(ask.into, '.al-strip__name')}
            from={askSide(askFrom)}
            into={askSide(askInto)}
            onKeep={(keep) => merging.onKeep(ask.from, ask.into, keep)}
            onClose={merging.onCancel}
          />
        )}
        {merging && listedChannel && (
          <CarriedPanel
            anchor={partOf(listedChannel.sampleId, '.al-strip__note')}
            nameAnchor={partOf(listedChannel.sampleId, '.al-strip__name')}
            name={listedChannel.name}
            sounds={listedChannel.merged ?? []}
            onSplit={(sampleId) => {
              setListOf(null)
              merging.onSplit(sampleId)
            }}
            onSplitAll={() => {
              setListOf(null)
              merging.onSplit(listedChannel.sampleId)
            }}
            onClose={() => setListOf(null)}
          />
        )}
      </div>
    </HeightContext>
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
 * Takes every solo off. A painted sound's solo, the keys' and the mic's are
 * in the arrangement, so they go through it as one undo step.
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

/** How many painted sounds play through the mix: merged ones share a strip, and each is counted. */
export function soundsOf(channels: readonly MixChannel[]): number {
  return channels.reduce((sounds, channel) => sounds + 1 + (channel.merged?.length ?? 0), 0)
}

/**
 * What the tabs' row says of the whole mix: how many strips are soloed, with a cell that takes the solos
 * off, while any is, and the cell that resets every strip's peak while the strips show.
 */
export function MixActs({
  live,
  channels,
  shows,
}: {
  live: LiveEngine | null
  channels: readonly MixChannel[]
  /** The strips are on screen: a peak that is not seen is not reset from here. */
  shows: boolean
}) {
  const strips = useMemo(
    () => [
      // Every sound's track and every merged channel's bus, not only the ones with a strip here: a channel
      // soloed and then left with no strokes keeps its solo, which silences the rest with no strip to show it
      // or to take it off. `channels` is a new list whenever the graph has changed, which is when one can have come.
      ...new Set([
        ...channels.map((channel) => channel.strip),
        ...(live ? live.brushTracks().map((brush) => brush.track.strip) : []),
        ...(live ? live.channelBuses().map(({ bus }) => bus.strip) : []),
      ]),
      ...(live ? [live.synth.strip, live.input.strip] : []),
    ],
    [channels, live],
  )
  const soloed = useSoloCount(strips)
  return (
    <>
      {soloed > 0 && (
        // In every view and folded too: a solo silences the rest wherever the person is.
        <div
          className="al-bar-tabs__soloed"
          {...infoProps(
            'Soloed',
            'How many strips have solo on. While any has, only the soloed strips are heard; the Master is never silenced.',
          )}
        >
          <output data-testid="mix-soloed">{soloed} soloed</output>
          <button
            type="button"
            disabled={!live}
            title="Take solo off every strip"
            onClick={() => live && clearSolo(live, strips)}
            className="al-cell"
            data-testid="mix-clear-solo"
            {...infoProps(
              'Clear solo',
              'Takes solo off every strip at once, so all of them are heard again. For the sounds and the keys that is one step of undo.',
            )}
          >
            Clear
          </button>
        </div>
      )}
      {shows && (
        <button
          type="button"
          // Where the row is narrow the cell is as wide as its sign; the name is what a screen reader and the info view say.
          aria-label="Reset the peak of every strip"
          title="Reset the peak of every strip"
          onClick={() => resetPeaks()}
          className="al-cell al-bar-tabs__reset"
          data-testid="mix-reset-peaks"
          {...infoProps(
            'Reset peaks',
            'Resets the peak number of every strip at once, the Master among them, and puts out the lamps over their meters. The number under the meter of a strip, and at the head of the Master, is the highest peak its channel has reached since it was last reset; a press on one resets that one.',
          )}
        >
          <ResetIcon />
          <span>Reset peaks</span>
        </button>
      )}
      {shows && <DeskCell channels={channels} />}
    </>
  )
}
