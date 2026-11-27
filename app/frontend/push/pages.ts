// The display's pages: what the eight encoders turn, what the sixteen buttons
// round the display do, and what is written beside them, for each thing the
// display can be about. A page is built afresh from the app as it stands
// every time it is shown or pressed, so it holds nothing of the app's: only
// what belongs to the device (which bank of eight shows, which row of a list
// the cursor is on).

import type { AgentHost, SoundEntry } from '@/agent/host'
import { inTheMix } from '@/audio/arrangement-score'
import {
  CHORD_FEELS,
  CHORD_LENGTHS,
  CHORD_OCTAVES,
  CHORD_RHYTHMS,
  chordColours,
  chordKeyName,
  chordNames,
  chordRing,
} from '@/audio/chords'
import { CHAINS, PRESETS, instrumentName, type ChainPatch, type PresetPatch } from '@/audio/factory'
import { packChains, packPresets } from '@/audio/factory-packs'
import { knownDurationSec } from '@/audio/factory-sounds'
import { soundFamily } from '@/audio/families'
import { FADE_IN_MAX_SEC, FADE_IN_MIN_SEC } from '@/audio/fade-in'
import { BOUNCE_FADE_MAX_SEC, BOUNCE_FADE_MIN_SEC } from '@/audio/bounce'
import { INPUT_MODES } from '@/audio/input-format'
import { KEEP_SOURCES } from '@/audio/live-engine'
import { CHANCE_CHOICES, SEED_MAX, SEED_MIN, maxExportPasses } from '@/audio/passes'
import { spaceName } from '@/audio/piece-start'
import { NOTE_NAMES, SCALES } from '@/audio/play-tools'
import { REALIGN_CHOICES, REALIGN_LABELS } from '@/audio/realign'
import {
  BEATS_PER_BAR,
  BEAT_SEC,
  FIELD_BEATS,
  LOOP_LENGTH_SEC,
  maxBars,
  MAX_BPM,
  MIN_BARS,
  MIN_BPM,
  SIGNATURE,
  TEMPO_TURN_MS,
  barPlaceOf,
  barsLabel,
  bpmLabel,
  unitBeatsOf,
} from '@/audio/tempo'
import { VIBES } from '@/audio/vibes'
import type { ChordTools } from '@/pages/live/chords-panel'
import { DEVICE_CHANNELS, type DeviceChannel } from '@/pages/live/device-strip'
import { EXPORT_FADE_INS, EXPORT_FORMATS, EXPORT_SHAPES } from '@/pages/live/export-settings'
import { instrumentChoices } from '@/pages/live/instrument-rack'
import { LAYER_FADES_DB } from '@/pages/live/layer-fade'
import { INPUT_MODE_LABELS } from '@/pages/live/live-input-controls'
import { addMarker, nextMarker, previousMarker, removeMarker, markerAt, markerPlaceFor } from '@/pages/live/markers'
import { PAINT_TOOLS } from '@/pages/live/paint-tools'
import { noRoomAcross, strokeAcross } from '@/pages/live/sample-drag'
import { AGE_ROWS } from '@/pages/live/stroke-age'
import { clipEndSec, reverseClip, rowLimit, setClipGain, setFadeIn, setFadeOut } from '@/pages/live/timeline-clips'
import {
  MAX_STROKE_ROWS,
  STROKE_GAIN_MAX_DB,
  STROKE_GAIN_MIN_DB,
  clampRows,
  type SampleRegion,
} from '@/pages/live/timeline-model'
import { KEEP_SOURCE_LABELS } from '@/pages/live/use-keep'

import { brushLed, brushScreenColor, type PushLedColor } from './colors'
import {
  addEffect,
  channelDevices,
  controlParam,
  effectChoices,
  soundMix,
  soundParam,
  type PushDeviceEntry,
  type PushParam,
} from './devices'
import { strokeStep } from './field'
import {
  PUSH_OCTAVE_MAX,
  PUSH_OCTAVE_MIN,
  PUSH_SCREEN_COLUMNS,
  emptyColumns,
  type PushScreenCell,
  type PushSettings,
} from './model'
import { PushPerform } from './perform'

/** One of the sixteen buttons round the display: its label, its LED and what a press does. */
export interface Soft {
  label: string
  on?: boolean
  /** The LED's colour while on; white when left out. */
  led?: PushLedColor
  /** The LED's colour while off; dim white when left out. */
  ledOff?: PushLedColor
  /** The colour of the label's mark on the display. */
  color?: string
  press(): void
  /** What a press with Delete held does, where that is something: an effect taken out, a marker removed. */
  remove?(): void
  /** What Help says of it, where the label does not say enough. */
  does?: string
}

/** A page that is a list: the jog wheel and the first encoder walk it, and its press does what a row is for. */
export interface PushList {
  count: number
  /** The row the cursor is on; -1 when it is on none. */
  cursor: number
  move(to: number): void
  /** What Return on the row does: lay the sound, load the preset, add the effect. */
  enter(): void
  /** The list beside this one: the next tab, the next kind. */
  tab(by: 1 | -1): void
  /** Where the next group of rows starts from `from`, going `by`: the next pack, the next kind of effect. */
  group?(from: number, by: 1 | -1): number
}

/** What the display and the controls round it are, for one page as it stands. */
export interface View {
  title: string
  top: (Soft | null)[]
  bottom: (Soft | null)[]
  params: (PushParam | null)[]
  /** A colour for each column's bar; the accent where there is none. */
  colors?: (string | undefined)[]
  note?: string
  /** How many banks of eight there are, and which shows. */
  bank: number
  banks: number
  setBank(bank: number): void
  /** The rows of a list, drawn in place of parameters. */
  cells?: (PushScreenCell | null)[]
  list?: PushList
  /**
   * What the Page buttons go on to where there are no more banks that way:
   * the device beside this one in the chain. Null where there is none.
   */
  neighbour?(by: 1 | -1): (() => void) | null
}

/** What a preset, a chain or an instrument is loaded with when it is the person's hand, not an agent's. */
export interface PushHands {
  /** The Instrument block's pick. */
  changeInstrument(id: string): void
  /** A double-click on a row of the Presets list. */
  loadPreset(preset: PresetPatch): void
  /** The same on the Chains list: onto the channel the strip shows. */
  loadChain(chain: ChainPatch): void
}

/** What the pages ask of the script that shows them. */
export interface PagesOwner {
  readonly settings: PushSettings
  readonly shift: boolean
  set(patch: Partial<PushSettings>): void
  /** Says something on the display for a moment. */
  say(text: string): void
  /** True on the second press of something that asks to be pressed twice; the first says `ask`. */
  confirm(key: string, ask: string): boolean
  /** The time in milliseconds, as the script's clock has it. */
  now(): number
  chords(): ChordTools | null
  hands(): PushHands | null
}

/** What the browser on the device lists. */
export type BrowseKind = 'sounds' | 'presets' | 'chains' | 'instruments' | 'effects' | 'device'
export const BROWSE_KINDS: readonly { id: BrowseKind; label: string }[] = [
  { id: 'sounds', label: 'Sounds' },
  { id: 'presets', label: 'Presets' },
  { id: 'chains', label: 'Chains' },
  { id: 'instruments', label: 'Instrum.' },
  { id: 'effects', label: 'Effects' },
  { id: 'device', label: 'Its presets' },
]

const SOUND_TABS = [
  { tab: 'factory', source: 'factory', label: 'Factory' },
  { tab: 'made', source: 'made', label: 'Made' },
  { tab: 'library', source: 'library', label: 'Library' },
  { tab: 'local', source: 'local', label: 'Local' },
  { tab: 'takes', source: 'take', label: 'Takes' },
] as const

// The roots on the Scale page, as Push lays them out: fifths up along the top, fifths down along the bottom.
const ROOTS_UP = [0, 7, 2, 9, 4, 11] as const
const ROOTS_DOWN = [5, 10, 3, 8, 1, 6] as const

/** The lengths Fixed Length offers while it is held, in bars, across the upper buttons. */
export const PUSH_LENGTHS_BARS = [1, 2, 4, 8, 16, 32, 64, 128] as const

/** Encoder steps from one line of the grid to the next, and from one bar or beat a minute to the next. */
const GRID_DETENTS = 4

function clamp(value: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, value))
}

/** A place on the field as bars and beats, both from 1: "3.2". */
export function placeText(sec: number): string {
  // To the nearest count of the piece's signature: a quarter in four four, an eighth in six eight.
  const unit = unitBeatsOf(SIGNATURE)
  const place = barPlaceOf(Math.max(0, Math.round(sec / BEAT_SEC / unit)) * unit)
  return `${place.bar}.${place.beat}`
}

/** A length on the field in bars where it is whole bars, else in beats. */
export function lengthText(sec: number): string {
  const beats = Math.round((sec / BEAT_SEC) * 10) / 10
  if (beats >= BEATS_PER_BAR && beats % BEATS_PER_BAR === 0) return barsLabel(beats / BEATS_PER_BAR)
  return `${beats} ${beats === 1 ? 'beat' : 'beats'}`
}

/** A tempo as it is said: "96 bpm". */
export function tempoText(bpm: number): string {
  return `${bpmLabel(bpm)} bpm`
}

function seconds(sec: number): string {
  return `${sec < 10 ? sec.toFixed(1) : Math.round(sec)} s`
}

/** A parameter that is one of a few named things, stepped through by an encoder. */
export function choiceParam<T>(
  key: string,
  name: string,
  options: readonly T[],
  current: () => number,
  label: (option: T) => string,
  pick: (option: T) => void,
): PushParam {
  const last = Math.max(1, options.length - 1)
  const index = () => clamp(current(), 0, options.length - 1)
  return {
    key,
    name,
    steps: options.length,
    unit: () => index() / last,
    text: () => (options.length > 0 ? label(options[index()]) : ''),
    set: (unit) => {
      const next = clamp(Math.round(unit * last), 0, options.length - 1)
      if (next !== index()) pick(options[next])
    },
  }
}

/** A parameter that is a whole number of something: a place on the grid, a tempo, a count. */
function countParam(
  key: string,
  name: string,
  range: { min: number; max: number },
  value: () => number,
  text: (value: number) => string,
  set: (value: number) => void,
  extra: Partial<PushParam> = {},
): PushParam {
  const span = Math.max(1, range.max - range.min)
  const at = () => clamp(Math.round(value()), range.min, range.max)
  return {
    key,
    name,
    steps: span + 1,
    detents: GRID_DETENTS,
    unit: () => (at() - range.min) / span,
    text: () => text(at()),
    set: (unit) => {
      const next = clamp(Math.round(range.min + unit * span), range.min, range.max)
      if (next !== at()) set(next)
    },
    ...extra,
  }
}

/** A list's rows as the eight cells show them, with the buttons under them. */
function listCells<T>(
  rows: readonly T[],
  bank: number,
  cursor: number,
  describe: (row: T, index: number) => { label: string; name: string; color?: string },
): (PushScreenCell | null)[] {
  const cells = emptyColumns<PushScreenCell>()
  rows.slice(bank * PUSH_SCREEN_COLUMNS, (bank + 1) * PUSH_SCREEN_COLUMNS).forEach((row, i) => {
    const index = bank * PUSH_SCREEN_COLUMNS + i
    const { label, name, color } = describe(row, index)
    cells[i] = {
      label,
      value: name,
      bar: null,
      row: true,
      ...(index === cursor ? { picked: true } : {}),
      ...(color ? { color } : {}),
    }
  })
  return cells
}

const NO_BANKS = { bank: 0, banks: 1, setBank: () => undefined }

export class PushPages {
  /** The device each channel shows, by its key. */
  private readonly selected = new Map<DeviceChannel, string>()
  private readonly banks = new Map<string, number>()
  private mixMode: 'level' | 'pan' | 'channels' = 'level'
  private kind: BrowseKind = 'sounds'
  /** Where the cursor is in the lists that have no place of their own in the app. */
  private readonly cursors = new Map<string, number>()
  /** The preset and the chain the cursor was put on, by id: the made ones are listed before the packs', so one made or deleted moves every row after them. */
  private readonly cursorIds = new Map<string, string>()
  /** The performance: its page of the display, and what the pads and the scene buttons are while they are Perform. */
  readonly perform: PushPerform

  constructor(private readonly owner: PagesOwner) {
    this.perform = new PushPerform(owner)
  }

  /** The page the settings name. */
  view(page: AgentHost): View {
    switch (this.owner.settings.page) {
      case 'device':
        return this.deviceView(page)
      case 'mix':
        return this.mixView(page)
      case 'stroke':
        return this.strokeView(page)
      case 'chords':
        return this.chordsView()
      case 'scale':
        return this.scaleView(page)
      case 'piece':
        return this.pieceView(page)
      case 'perform':
        return this.perform.view(page)
      case 'browse':
        return this.browseView(page)
      case 'setup':
        return this.setupView(page)
      case 'sets':
        return this.setsView(page)
      case 'export':
        return this.exportView(page)
    }
  }

  /** Opens the browser on a kind of thing, or on the one it showed last. */
  browse(kind?: BrowseKind): void {
    if (kind) this.kind = kind
    this.owner.set({ page: 'browse' })
  }

  get browseKind(): BrowseKind {
    return this.kind
  }

  private banked(key: string, count: number): Pick<View, 'bank' | 'banks' | 'setBank'> {
    const banks = Math.max(1, Math.ceil(count / PUSH_SCREEN_COLUMNS))
    return {
      banks,
      bank: clamp(this.banks.get(key) ?? 0, 0, banks - 1),
      setBank: (bank) => void this.banks.set(key, bank),
    }
  }

  /** The device of the shown channel that the encoders are on. */
  currentDevice(page: AgentHost): { entries: PushDeviceEntry[]; entry: PushDeviceEntry | null } {
    const channel = page.state().deviceChannel
    const entries = channelDevices(page, channel)
    const entry = entries.find((item) => item.key === this.selected.get(channel)) ?? entries[0] ?? null
    return { entries, entry }
  }

  // Device ------------------------------------------------------------------------------

  /** Eight parameters of one device of the channel the strip shows. */
  private deviceView(page: AgentHost): View {
    const state = page.state()
    const channel = state.deviceChannel
    const label = DEVICE_CHANNELS.find((entry) => entry.id === channel)?.label ?? channel
    const { entries, entry } = this.currentDevice(page)
    const banked = this.banked(entry?.key ?? channel, entry?.params.length ?? 0)
    const top = emptyColumns<Soft>()
    entries.slice(0, PUSH_SCREEN_COLUMNS).forEach((item, i) => {
      top[i] = {
        label: item.title,
        on: item === entry,
        press: () => void this.selected.set(channel, item.key),
        ...(item.remove
          ? {
              remove: () => {
                item.remove?.()
                this.owner.say(`${item.title} taken off ${label}. Undo puts it back.`)
              },
            }
          : {}),
        does: `Puts the encoders on ${item.title}${item.remove ? '. With Delete held, takes it out of the chain' : ''}`,
      }
    })
    const bottom = emptyColumns<Soft>()
    DEVICE_CHANNELS.forEach((item, i) => {
      bottom[i] = {
        label: item.label,
        on: item.id === channel,
        press: () => page.showChannel(item.id),
        does: `Shows the ${item.label} channel: its devices along the top, here and on screen`,
      }
    })
    const presets = entry?.presets
    if (presets) {
      const step = (by: 1 | -1) => () => {
        const names = presets.names()
        if (names.length === 0) return
        const at = names.indexOf(presets.current() ?? '')
        const next = at < 0 ? (by > 0 ? 0 : names.length - 1) : (at + by + names.length) % names.length
        presets.load(names[next])
        this.owner.say(`${entry.title}: ${names[next]}`)
      }
      bottom[5] = { label: '‹ Preset', press: step(-1), does: `Loads the preset before on ${entry.title}` }
      bottom[6] = { label: 'Preset ›', press: step(1), does: `Loads the next preset on ${entry.title}` }
    }
    if (entry?.power) {
      const { power } = entry
      bottom[7] = {
        label: power.on() ? 'On' : 'Off',
        on: power.on(),
        led: 'play',
        press: power.toggle,
        does: `Switches ${entry.title} on and off without taking it out`,
      }
    }
    const params = emptyColumns<PushParam>()
    entry?.params
      .slice(banked.bank * PUSH_SCREEN_COLUMNS, (banked.bank + 1) * PUSH_SCREEN_COLUMNS)
      .forEach((param, i) => {
        params[i] = param
      })
    const sound = channel === 'sound' && state.activeSound ? `: ${state.activeSound.name}` : ''
    const preset = presets?.current() ? ` · ${presets.current()}` : ''
    const bank = banked.banks > 1 ? ` · ${banked.bank + 1}/${banked.banks}` : ''
    const at = entry ? entries.indexOf(entry) : -1
    return {
      title: `${label}${sound}${entry ? ` · ${entry.title}` : ''}${preset}${bank}`,
      top,
      bottom,
      params,
      ...banked,
      neighbour: (by) => {
        const beside = at < 0 ? undefined : entries[at + by]
        return beside ? () => void this.selected.set(channel, beside.key) : null
      },
      ...(page.engine() === null
        ? { note: 'Audio is starting' }
        : entry === null
          ? { note: 'Pick a sound to give it its own effects' }
          : entry.params.length === 0
            ? { note: 'Nothing to turn on this device' }
            : {}),
    }
  }

  // Mix ---------------------------------------------------------------------------------

  /** Mix pressed again: from the levels to the pans to the channels, and round. */
  nextMix(): void {
    const order = ['level', 'pan', 'channels'] as const
    this.mixMode = order[(order.indexOf(this.mixMode) + 1) % order.length]
  }

  /** The painted sounds, eight at a time: their levels or their pans. Or the channels they all go through. */
  private mixView(page: AgentHost): View {
    const state = page.state()
    const engine = page.engine()
    const top = emptyColumns<Soft>()
    const mode = (id: typeof this.mixMode, label: string, does: string): Soft => ({
      label,
      on: this.mixMode === id,
      press: () => void (this.mixMode = id),
      does,
    })
    top[0] = mode('level', 'Levels', 'Puts the level of each painted sound on the encoders')
    top[1] = mode('pan', 'Pans', 'Puts the pan of each painted sound on the encoders')
    top[2] = mode('channels', 'Channels', 'Puts the channels on the encoders: keys, mic, all strokes, the reverb and the master')
    const bottom = emptyColumns<Soft>()
    const params = emptyColumns<PushParam>()
    if (this.mixMode === 'channels') {
      params[0] = controlParam(page, 'synth.level', 'Keys')
      params[1] = controlParam(page, 'synth.pan', 'Keys pan')
      params[2] = controlParam(page, 'input.level', 'Mic')
      params[3] = controlParam(page, 'input.pan', 'Mic pan')
      params[4] = controlParam(page, 'clips.level', 'Strokes')
      params[5] = controlParam(page, 'clips.pan', 'Strokes pan')
      params[6] = controlParam(page, 'reverb.mix', 'Reverb')
      params[7] = controlParam(page, 'master.gain', 'Master')
      const show = (label: string, channel: DeviceChannel): Soft => ({
        label,
        on: state.deviceChannel === channel,
        press: () => {
          page.showChannel(channel)
          this.owner.set({ page: 'device' })
        },
        does: `Shows the ${label} channel's devices on the encoders`,
      })
      bottom[0] = show('Keys', 'instrument')
      bottom[2] = show('Mic', 'input')
      bottom[4] = show('Strokes', 'sound')
      bottom[7] = show('Master', 'master')
      return {
        title: 'Mix · Channels',
        top,
        bottom,
        params,
        ...NO_BANKS,
        ...(engine === null ? { note: 'Audio is starting' } : {}),
      }
    }
    const param = this.mixMode
    const sounds = page.arrangement.snapshot.sounds.filter(inTheMix)
    const banked = this.banked('mix', sounds.length)
    const shown = sounds.slice(banked.bank * PUSH_SCREEN_COLUMNS, (banked.bank + 1) * PUSH_SCREEN_COLUMNS)
    const colors: (string | undefined)[] = []
    shown.forEach((sound, i) => {
      const colour = state.brushColours.get(sound.sampleId) ?? sound.colour
      // A sound no list holds cannot be the brush: the press selects one of its strokes, and the words say so.
      const listed = state.sounds.some((item) => item.id === sound.sampleId)
      const mix = engine ? soundMix(engine, sound.sampleId) : { mute: false, solo: false }
      bottom[i] = {
        label: `${sound.name}${mix.solo ? ' · S' : mix.mute ? ' · M' : ''}`,
        on: state.activeSound?.sampleId === sound.sampleId,
        led: brushLed(colour),
        ledOff: brushLed(colour, true),
        color: brushScreenColor(colour),
        // As a click on the mixer row: the sound becomes the brush, and the one Mute and Solo act on.
        press: () => {
          const entry = state.sounds.find((item) => item.id === sound.sampleId)
          if (entry) {
            page.pickBrush(entry)
            return
          }
          // A sound no list holds any more (deleted, and a stroke of it brought back by an undo; a file whose
          // folder is not open) cannot be the brush. One of its strokes is selected, as the mixer row does,
          // so Mute and Solo act on it and not on whatever was picked before. A channel whose own sound has
          // no stroke left is shown by a stroke of a sound merged into it.
          const { strokes, snapshot } = page.arrangement
          const stroke =
            strokes.find((item) => item.sampleId === sound.sampleId) ??
            strokes.find(
              (item) => snapshot.sounds.find((other) => other.sampleId === item.sampleId)?.channel === sound.sampleId,
            )
          if (stroke) page.select(stroke.id)
        },
        does: listed
          ? `Picks ${sound.name}: it becomes the brush, and the sound Mute and Solo act on`
          : `Picks ${sound.name}: one of its strokes is selected, and it is the sound Mute and Solo act on. No list holds it, so the brush stays as it is`,
      }
      colors[i] = brushScreenColor(colour)
      if (engine) params[i] = { ...soundParam(engine, sound.sampleId, param), name: sound.name }
    })
    const bank = banked.banks > 1 ? ` · ${banked.bank + 1}/${banked.banks}` : ''
    return {
      title: `Mix · ${param === 'level' ? 'Levels' : 'Pans'}${bank}`,
      top,
      bottom,
      params,
      colors,
      ...banked,
      ...(engine === null
        ? { note: 'Audio is starting' }
        : sounds.length === 0
          ? { note: 'Nothing is painted yet' }
          : {}),
    }
  }

  // The selected stroke -----------------------------------------------------------------

  /** One stroke of the field: where it is, how long, how loud, how it comes and goes. */
  private strokeView(page: AgentHost): View {
    const state = page.state()
    const { arrangement } = page
    const stroke = arrangement.strokes.find((entry) => entry.id === state.selectedId) ?? null
    const top = emptyColumns<Soft>()
    const bottom = emptyColumns<Soft>()
    const params = emptyColumns<PushParam>()
    const step = (by: 1 | -1) => () => {
      const next = strokeStep(arrangement.strokes, state.selectedId, by, state.playheadSec)
      if (next) page.select(next.id)
    }
    top[6] = { label: '‹ Stroke', press: step(-1), does: 'Selects the stroke before this one on the field' }
    top[7] = { label: 'Stroke ›', press: step(1), does: 'Selects the next stroke on the field' }
    if (!stroke) {
      return {
        title: 'Stroke',
        top,
        bottom,
        params,
        ...NO_BANKS,
        note:
          arrangement.strokes.length === 0
            ? 'Nothing is painted yet'
            : 'No stroke is selected: Select takes the one under the playhead',
      }
    }
    const id = stroke.id
    const current = () => arrangement.strokes.find((entry) => entry.id === id) ?? stroke
    const edit = (label: string, change: (now: SampleRegion) => SampleRegion) => {
      const now = current()
      const next = change(now)
      if (next === now) return
      arrangement.commit(
        arrangement.strokes.map((entry) => (entry.id === id ? next : entry)),
        label,
      )
    }
    // One touch of an encoder is one undo step, however far it is turned.
    const held = { touch: () => arrangement.beginGesture(), release: () => arrangement.endGesture() }
    const beats = Math.max(1, FIELD_BEATS)
    params[0] = countParam(
      `stroke:${id}:start`,
      'Start',
      { min: 0, max: beats - 1 },
      () => current().startSec / BEAT_SEC,
      (beat) => placeText(beat * BEAT_SEC),
      (beat) =>
        edit('Move stroke', (now) => {
          const startSec = Math.min(beat * BEAT_SEC, LOOP_LENGTH_SEC - now.durationSec)
          return startSec === now.startSec ? now : { ...now, startSec: Math.max(0, startSec) }
        }),
      held,
    )
    params[1] = countParam(
      `stroke:${id}:length`,
      'Length',
      { min: 1, max: beats },
      () => current().durationSec / BEAT_SEC,
      (count) => lengthText(count * BEAT_SEC),
      (count) =>
        edit('Stroke length', (now) => ({
          ...now,
          durationSec: Math.min(count * BEAT_SEC, LOOP_LENGTH_SEC - now.startSec),
          fixedLength: true,
        })),
      // A take is seldom a whole number of beats long: the display says what it is, the encoder steps in beats.
      { ...held, text: () => lengthText(current().durationSec) },
    )
    params[2] = countParam(
      `stroke:${id}:row`,
      'Row',
      { min: 0, max: rowLimit(stroke.rows) },
      () => current().row,
      (row) => (row === 0 ? 'Front' : row === rowLimit(current().rows) ? 'Back' : `Row ${row + 1}`),
      (row) => edit('Move stroke', (now) => ({ ...now, row: Math.min(row, rowLimit(now.rows)) })),
      held,
    )
    params[3] = countParam(
      `stroke:${id}:rows`,
      'Height',
      { min: 1, max: MAX_STROKE_ROWS },
      () => current().rows,
      (rows) => `${rows} ${rows === 1 ? 'row' : 'rows'}`,
      (rows) =>
        edit('Stroke height', (now) => {
          const tall = clampRows(rows)
          return { ...now, rows: tall, row: Math.min(now.row, rowLimit(tall)) }
        }),
      { ...held, detents: 16 },
    )
    const gainSpan = STROKE_GAIN_MAX_DB - STROKE_GAIN_MIN_DB
    params[4] = {
      key: `stroke:${id}:level`,
      name: 'Level',
      unit: () => (current().gainDb - STROKE_GAIN_MIN_DB) / gainSpan,
      text: () => `${current().gainDb >= 0 ? '+' : ''}${current().gainDb.toFixed(1)} dB`,
      set: (unit) =>
        edit('Stroke level', (now) => setClipGain(now, STROKE_GAIN_MIN_DB + clamp(unit, 0, 1) * gainSpan)),
      ...held,
    }
    params[5] = {
      key: `stroke:${id}:fadeIn`,
      name: 'Fade in',
      unit: () => current().fadeInSec / Math.max(current().durationSec, 1e-6),
      text: () => seconds(current().fadeInSec),
      set: (unit) => edit('Fade in', (now) => setFadeIn(now, clamp(unit, 0, 1) * now.durationSec)),
      ...held,
    }
    params[6] = {
      key: `stroke:${id}:fadeOut`,
      name: 'Fade out',
      unit: () => current().fadeOutSec / Math.max(current().durationSec, 1e-6),
      text: () => seconds(current().fadeOutSec),
      set: (unit) => edit('Fade out', (now) => setFadeOut(now, clamp(unit, 0, 1) * now.durationSec)),
      ...held,
    }
    params[7] = choiceParam(
      `stroke:${id}:chance`,
      'Sounds',
      // From the least often to every pass, so a turn to the right is more of it.
      [...CHANCE_CHOICES].reverse(),
      () => {
        const choices = [...CHANCE_CHOICES].reverse()
        let nearest = 0
        choices.forEach((choice, i) => {
          if (Math.abs(choice.value - current().chance) < Math.abs(choices[nearest].value - current().chance)) nearest = i
        })
        return nearest
      },
      (choice) => choice.label,
      (choice) => edit('Stroke chance', (now) => ({ ...now, chance: choice.value })),
    )
    top[0] = {
      label: stroke.muted ? 'Muted' : 'Mute',
      on: stroke.muted,
      led: 'warm',
      press: () => edit(stroke.muted ? 'Unmute stroke' : 'Mute stroke', (now) => ({ ...now, muted: !now.muted })),
      does: 'Mutes this one stroke, and lets it sound again',
    }
    top[1] = {
      label: 'Reverse',
      on: stroke.reversed,
      press: () => edit('Reverse stroke', (now) => reverseClip(now)),
      does: 'Plays this stroke backwards, and forwards again',
    }
    top[2] = {
      label: 'To playhead',
      press: () =>
        edit('Move stroke', (now) => {
          const at = Math.round(state.playheadSec / BEAT_SEC) * BEAT_SEC
          const startSec = clamp(at, 0, LOOP_LENGTH_SEC - now.durationSec)
          return startSec === now.startSec ? now : { ...now, startSec }
        }),
      does: 'Moves this stroke to start on the beat nearest the playhead',
    }
    if (stroke.automation && stroke.automation.length > 0) {
      top[3] = {
        label: 'Clear auto',
        press: () => edit('Clear automation', (now) => ({ ...now, automation: [] })),
        does: "Takes this stroke's drawn level curve away",
      }
    }
    const colour = state.brushColours.get(stroke.sampleId) ?? 1
    const sound = state.sounds.find((entry) => entry.id === stroke.sampleId)
    bottom[0] = {
      label: stroke.name,
      on: state.brush?.id === stroke.sampleId,
      led: brushLed(colour),
      ledOff: brushLed(colour, true),
      color: brushScreenColor(colour),
      press: () => {
        if (sound) page.pickBrush(sound)
      },
      does: `Makes ${stroke.name} the brush, to paint more of it`,
    }
    bottom[1] = {
      label: 'Its effects',
      press: () => {
        if (sound) page.pickBrush(sound)
        page.showChannel('sound')
        this.owner.set({ page: 'device' })
      },
      does: `Shows the effects every stroke of ${stroke.name} goes through`,
    }
    bottom[7] = { label: 'Deselect', press: () => page.select(null), does: 'Lets go of the stroke' }
    return {
      title: `Stroke · ${stroke.name} · ${placeText(stroke.startSec)} to ${placeText(clipEndSec(stroke))}`,
      top,
      bottom,
      params,
      colors: new Array<string | undefined>(PUSH_SCREEN_COLUMNS).fill(brushScreenColor(colour)),
      ...NO_BANKS,
    }
  }

  // Chords ------------------------------------------------------------------------------

  /** The chord loop: what it plays and how. */
  private chordsView(): View {
    const chords = this.owner.chords()
    const top = emptyColumns<Soft>()
    const bottom = emptyColumns<Soft>()
    const params = emptyColumns<PushParam>()
    if (!chords) return { title: 'Chords', top, bottom, params, ...NO_BANKS }
    const { setup } = chords
    top[0] = {
      label: chords.playing ? 'Playing' : 'Play',
      on: chords.playing,
      led: 'play',
      press: () => chords.onPlayingChange(!chords.playing),
      does: 'Starts and stops the chord loop',
    }
    top[1] = {
      label: 'Hold',
      on: chords.hold !== null,
      press: () => chords.onHoldChange(chords.hold === null),
      does: 'Keeps the loop on the chord edits go to, and lets it run again',
    }
    top[2] = {
      label: 'Drift',
      on: chords.drift,
      press: () => chords.onDriftChange(!chords.drift),
      does: 'Lets one chord move on by itself each time the loop comes round',
    }
    top[3] = { label: 'New', press: () => chords.onGenerate(null), does: 'Draws four new chords in the key' }
    top[4] = {
      label: 'Another',
      press: () => chords.onGenerate(chords.target),
      does: 'Draws another chord for the place edits go to',
    }
    chordNames(setup, chords.scale).forEach((name, slot) => {
      bottom[slot] = {
        label: name.label,
        on: chords.step === slot,
        led: 'chordOn',
        // The place edits go to carries the mark.
        ...(chords.target === slot ? { ledOff: 'chordUsed' as const, color: brushScreenColor(1) } : {}),
        press: () => chords.onPick(slot),
        does: `Sends edits to chord ${slot + 1} of the loop`,
      }
    })
    bottom[4] = { label: '‹ Chord', press: () => chords.onNudge(-1), does: 'The chord before on the ring of thirds' }
    bottom[5] = { label: 'Chord ›', press: () => chords.onNudge(1), does: 'The next chord on the ring of thirds' }
    const colours = chordColours(setup.feel)
    const ring = chordRing(setup.feel)
    const names = () => chordNames(setup, chords.scale)
    params[0] = choiceParam(
      'chords:feel',
      'Feel',
      CHORD_FEELS,
      () => CHORD_FEELS.findIndex((feel) => feel.id === setup.feel),
      (feel) => feel.label,
      (feel) => chords.onFeelChange(feel.id),
    )
    params[1] = choiceParam(
      'chords:rhythm',
      'Rhythm',
      CHORD_RHYTHMS,
      () => CHORD_RHYTHMS.findIndex((rhythm) => rhythm.value === setup.rhythm),
      (rhythm) => rhythm.label,
      (rhythm) => chords.onSetupChange({ rhythm: rhythm.value }),
    )
    params[2] = choiceParam(
      'chords:length',
      'Length',
      CHORD_LENGTHS,
      () => CHORD_LENGTHS.findIndex((length) => length.value === setup.length),
      (length) => `${length.seconds} s`,
      (length) => chords.onSetupChange({ length: length.value }),
    )
    params[3] = choiceParam(
      'chords:octave',
      'Octave',
      CHORD_OCTAVES,
      () => CHORD_OCTAVES.indexOf(setup.octave as (typeof CHORD_OCTAVES)[number]),
      (octave) => String(octave),
      (octave) => chords.onSetupChange({ octave }),
    )
    params[4] = choiceParam(
      'chords:colour',
      'Colour',
      colours,
      () => colours.findIndex((colour) => colour.value === setup.colours[chords.target]),
      (colour) => colour.label,
      (colour) => chords.onColourChange(chords.target, colour.value),
    )
    params[5] = choiceParam(
      'chords:chord',
      `Chord ${chords.target + 1}`,
      ring,
      () => ring.indexOf(setup.degrees[chords.target]),
      () => names()[chords.target]?.label ?? '',
      (degree) => chords.onSwap(degree),
    )
    return { title: `Chords · ${chordKeyName(chords.scale)}`, top, bottom, params, ...NO_BANKS }
  }

  // Scale -------------------------------------------------------------------------------

  /** The key: its root on the buttons in fifths, as Push has it, and its scale on the first encoder. */
  private scaleView(page: AgentHost): View {
    const state = page.state()
    const { scale } = state
    const { settings } = this.owner
    const top = emptyColumns<Soft>()
    const bottom = emptyColumns<Soft>()
    const root = (pitchClass: number): Soft => ({
      label: NOTE_NAMES[pitchClass],
      on: scale.root === pitchClass,
      led: 'root',
      press: () => page.setScale({ ...scale, root: pitchClass }),
      does: `Puts the piece in ${NOTE_NAMES[pitchClass]}: the pads, the chords and the scale lock follow`,
    })
    top[0] = {
      label: settings.layout === 'in-key' ? 'In key' : 'Chromatic',
      on: settings.layout === 'in-key',
      press: () => this.owner.set({ layout: settings.layout === 'in-key' ? 'chromatic' : 'in-key' }),
      does: 'Switches the pads between only the notes of the key and every semitone',
    }
    ROOTS_UP.forEach((pitchClass, i) => {
      top[i + 1] = root(pitchClass)
    })
    bottom[0] = {
      label: 'Lock keys',
      on: state.scaleOn,
      press: () => page.setScaleOn(!state.scaleOn),
      does: 'Moves every key and pad that is played onto the nearest note of the key',
    }
    ROOTS_DOWN.forEach((pitchClass, i) => {
      bottom[i + 1] = root(pitchClass)
    })
    const params = emptyColumns<PushParam>()
    params[0] = choiceParam(
      'scale:scale',
      'Scale',
      SCALES,
      () => SCALES.findIndex((entry) => entry.id === scale.scale),
      (entry) => entry.label,
      (entry) => page.setScale({ ...scale, scale: entry.id }),
    )
    params[1] = choiceParam(
      'scale:root',
      'Root',
      NOTE_NAMES.map((_, pitchClass) => pitchClass),
      () => scale.root,
      (pitchClass) => NOTE_NAMES[pitchClass],
      (pitchClass) => page.setScale({ ...scale, root: pitchClass }),
    )
    const octaves = Array.from({ length: PUSH_OCTAVE_MAX - PUSH_OCTAVE_MIN + 1 }, (_, i) => PUSH_OCTAVE_MIN + i)
    params[7] = choiceParam(
      'scale:octave',
      'Pad octave',
      octaves,
      () => settings.octave - PUSH_OCTAVE_MIN,
      (octave) => `${NOTE_NAMES[scale.root]}${octave}`,
      (octave) => this.owner.set({ octave }),
    )
    return {
      title: `Scale · ${NOTE_NAMES[scale.root]} ${SCALES.find((entry) => entry.id === scale.scale)?.label ?? ''}`,
      top,
      bottom,
      params,
      ...NO_BANKS,
    }
  }

  // The piece ---------------------------------------------------------------------------

  /** Sets a marker where the playhead is, or takes away the one it stands on. */
  toggleMarker(page: AgentHost): void {
    const state = page.state()
    const { markers } = page.arrangement.snapshot
    const playing = state.transport === 'playing'
    const there = playing ? null : markerAt(markers, state.playheadSec)
    if (there) {
      page.arrangement.setMarkers(removeMarker(markers, there.id), 'Remove marker')
      this.owner.say(`Marker at ${placeText(there.sec)} removed`)
      return
    }
    this.setMarker(page)
  }

  /** Sets a marker where the playhead is; says so where one stands there already. */
  setMarker(page: AgentHost): void {
    const state = page.state()
    const { markers } = page.arrangement.snapshot
    const edit = addMarker(markers, markerPlaceFor(state.playheadSec, state.transport === 'playing'))
    if (edit.markers === markers) {
      this.owner.say(edit.marker ? `A marker stands at ${placeText(edit.marker.sec)}` : 'The timeline has all the markers it can hold')
      return
    }
    page.arrangement.setMarkers(edit.markers, 'Set marker')
    if (edit.marker) this.owner.say(`Marker ${edit.markers.indexOf(edit.marker) + 1} set at ${placeText(edit.marker.sec)}`)
  }

  /** The marker before the playhead, or the next one. Before the first one is the start. */
  stepMarker(page: AgentHost, by: 1 | -1): void {
    const state = page.state()
    const { markers } = page.arrangement.snapshot
    if (by > 0) {
      const next = nextMarker(markers, state.playheadSec)
      if (next) page.seek(next.sec)
      else this.owner.say(markers.length === 0 ? 'No markers are set' : 'No marker after the playhead')
      return
    }
    page.seek(previousMarker(markers, state.playheadSec, state.transport === 'playing')?.sec ?? 0)
  }

  /** The whole piece: its tempo and length, how it turns over, and the tools of the field. */
  private pieceView(page: AgentHost): View {
    const state = page.state()
    const { arrangement } = page
    const { snapshot } = arrangement
    const all: PushParam[] = [
      countParam(
        'piece:tempo',
        'Tempo',
        { min: MIN_BPM, max: MAX_BPM },
        () => arrangement.bpm,
        (bpm) => tempoText(bpm),
        (bpm) => void page.setTempo(bpm, TEMPO_TURN_MS),
      ),
      countParam(
        'piece:bars',
        'Length',
        { min: MIN_BARS, max: maxBars() },
        () => arrangement.bars,
        (bars) => barsLabel(bars),
        (bars) => this.setLength(page, bars),
        // One touch is one step: turned shorter and back within it, what was cut off the end is there again.
        { touch: () => arrangement.beginGesture(), release: () => arrangement.endGesture() },
      ),
      {
        key: 'piece:depth',
        name: 'Depth',
        unit: () => arrangement.snapshot.depth,
        text: () => `${Math.round(arrangement.snapshot.depth * 100)} %`,
        set: (unit) => arrangement.setDepth(Math.round(clamp(unit, 0, 1) * 100) / 100),
      },
      countParam(
        'piece:seed',
        'Seed',
        { min: SEED_MIN, max: SEED_MAX },
        () => arrangement.snapshot.seed,
        (seed) => String(seed),
        (seed) => arrangement.setSeed(seed),
        { detents: 2 },
      ),
      choiceParam(
        'piece:realign',
        'Comes round',
        REALIGN_CHOICES,
        () => REALIGN_CHOICES.indexOf(arrangement.snapshot.realign),
        (realign) => REALIGN_LABELS[realign],
        (realign) => arrangement.setRealign(realign),
      ),
      choiceParam(
        'piece:age',
        'Strokes age',
        AGE_ROWS,
        () => AGE_ROWS.indexOf(arrangement.snapshot.age),
        (rows) => (rows === 0 ? 'Never' : `${rows} ${rows === 1 ? 'row' : 'rows'} a pass`),
        (rows) => arrangement.setAge(rows),
      ),
      choiceParam(
        'piece:vibe',
        'Vibe',
        VIBES,
        () => VIBES.findIndex((vibe) => vibe.id === arrangement.snapshot.vibe.id),
        (vibe) => vibe.name,
        (vibe) => arrangement.setVibe({ id: vibe.id }),
      ),
      {
        key: 'piece:vibeAmount',
        name: 'Vibe amount',
        unit: () => arrangement.snapshot.vibe.amount,
        text: () => `${Math.round(arrangement.snapshot.vibe.amount * 100)} %`,
        set: (unit) => arrangement.setVibe({ amount: Math.round(clamp(unit, 0, 1) * 100) / 100 }),
      },
      choiceParam(
        'piece:zoom',
        'Zoom',
        [1, 2, 4, 8, 16],
        () => clamp(Math.round(Math.log2(Math.max(1, page.state().zoom))), 0, 4),
        (zoom) => (zoom === 1 ? 'Whole piece' : `× ${zoom}`),
        (zoom) => page.setZoom(zoom),
      ),
      countParam(
        'piece:brush',
        'Brush height',
        { min: 1, max: MAX_STROKE_ROWS },
        () => page.state().brushRows,
        (rows) => `${rows} ${rows === 1 ? 'row' : 'rows'}`,
        (rows) => page.setBrushRows(rows),
        { detents: 16 },
      ),
      choiceParam(
        'piece:keep',
        'Keep hears',
        KEEP_SOURCES,
        () => KEEP_SOURCES.indexOf(page.state().keep.source),
        (source) => KEEP_SOURCE_LABELS[source],
        (source) => page.setKeepSource(source),
      ),
    ]
    const banked = this.banked('piece', all.length)
    const params = emptyColumns<PushParam>()
    all.slice(banked.bank * PUSH_SCREEN_COLUMNS, (banked.bank + 1) * PUSH_SCREEN_COLUMNS).forEach((param, i) => {
      params[i] = param
    })
    const top = emptyColumns<Soft>()
    top[0] = {
      label: 'Loop',
      on: snapshot.loopEnabled,
      press: () => arrangement.setLoopEnabled(!snapshot.loopEnabled),
      does: 'Plays the piece round and round, or once through',
    }
    top[1] = {
      label: 'Follow',
      on: state.follow !== 'off',
      press: () => page.setFollow(state.follow === 'off'),
      does: 'Keeps the playhead in view on screen',
    }
    if (state.link.status === 'on' || state.link.status === 'off') {
      top[2] = {
        label: state.link.status === 'on' ? `Link · ${state.link.peers}` : 'Link',
        on: state.link.status === 'on',
        press: () => void page.setLink({ enabled: state.link.status !== 'on' }),
        does: 'Joins and leaves the Ableton Link session: tempo and bar shared with other programs',
      }
    }
    top[3] = {
      label: 'New seed',
      press: () => {
        const seed = SEED_MIN + Math.floor(Math.random() * (SEED_MAX - SEED_MIN + 1))
        arrangement.setSeed(seed)
        this.owner.say(`Seed ${arrangement.snapshot.seed}: another take of the same piece`)
      },
      does: 'Draws another seed: everything left to chance falls differently',
    }
    top[4] = {
      label: 'Another',
      press: () => {
        const start = arrangement.anotherStart({ plugins: page.startPlugins() })
        this.owner.say(`Another start: ${spaceName(start)}`)
      },
      does: 'Draws another start for the piece: another space to play in',
    }
    top[5] = {
      label: 'Plain',
      on: snapshot.start === null,
      press: () => arrangement.plainStart(),
      does: 'Puts the piece on the plain start: the stock room, nothing on the master',
    }
    top[6] = {
      label: 'Double',
      press: () => {
        if (arrangement.duplicateBars()) this.owner.say(`${barsLabel(arrangement.bars)}: the piece twice over`)
        else this.owner.say('The piece is as long as it can be')
      },
      does: 'Doubles the piece, with everything painted again in the second half',
    }
    top[7] = {
      label: 'Marker',
      press: () => this.toggleMarker(page),
      does: 'Sets a marker where the playhead is, or takes away the one it stands on',
    }
    const bottom = emptyColumns<Soft>()
    bottom[0] = { label: '‹ Marker', press: () => this.stepMarker(page, -1), does: 'Sends the playhead to the marker before it' }
    bottom[1] = { label: 'Marker ›', press: () => this.stepMarker(page, 1), does: 'Sends the playhead to the next marker' }
    bottom[2] = { label: 'To start', press: () => page.seek(0), does: 'Sends the playhead to the start of the piece' }
    // The tools take the right end of the row, however many there are.
    PAINT_TOOLS.forEach((tool, i) => {
      bottom[bottom.length - PAINT_TOOLS.length + i] = {
        label: tool.label,
        on: state.tool === tool.tool,
        press: () => page.setTool(tool.tool),
        does: `The ${tool.label} tool on the field: ${tool.hint.charAt(0).toLowerCase()}${tool.hint.slice(1)}`,
      }
    })
    const bank = banked.banks > 1 ? ` · ${banked.bank + 1}/${banked.banks}` : ''
    return {
      title: `Piece · ${tempoText(arrangement.bpm)} · ${barsLabel(arrangement.bars)} · ${snapshot.markers.length} ${snapshot.markers.length === 1 ? 'marker' : 'markers'}${bank}`,
      top,
      bottom,
      params,
      ...banked,
    }
  }

  /** Sets how many bars the piece is, and says what a shorter piece cost: strokes past its end go. */
  private setLength(page: AgentHost, bars: number): void {
    const { arrangement } = page
    const before = arrangement.strokes.length
    arrangement.setBars(bars)
    const gone = before - arrangement.strokes.length
    const length = `The piece is ${barsLabel(arrangement.bars)}`
    this.owner.say(
      gone > 0
        ? `${length}: ${gone === 1 ? '1 stroke' : `${gone} strokes`} past its end went. Undo brings ${gone === 1 ? 'it' : 'them'} back`
        : length,
    )
  }

  /** The lengths of the piece across the upper buttons, while Fixed Length is held. */
  lengthView(page: AgentHost, base: View): View {
    const { arrangement } = page
    const top = emptyColumns<Soft>()
    PUSH_LENGTHS_BARS.forEach((bars, i) => {
      top[i] = {
        label: barsLabel(bars),
        on: arrangement.bars === bars,
        press: () => this.setLength(page, bars),
        does: `Makes the piece ${barsLabel(bars)} long`,
      }
    })
    return { ...base, title: `Length · ${barsLabel(arrangement.bars)}`, top }
  }

  // The browser -------------------------------------------------------------------------

  /** Return on a browser row: the sound as one stroke across the whole piece. */
  layAcross(page: AgentHost, sound: SoundEntry): void {
    const state = page.state()
    const region = strokeAcross(
      { sampleId: sound.id, name: sound.name, url: sound.url },
      page.arrangement.strokes,
      state.brushRows,
      knownDurationSec(sound.id, state.sampleInfo.get(sound.id)?.durationSec, sound.durationSec) ?? null,
    )
    if (!region) {
      this.owner.say(noRoomAcross(state.brushRows))
      return
    }
    page.stopSample()
    page.stopPreview()
    if (state.brush?.id !== sound.id) page.pickBrush(sound)
    page.ensureSound(sound.id, sound.name, sound.url)
    page.arrangement.commit([...page.arrangement.strokes, region], 'Lay across the piece')
    page.select(region.id)
    this.owner.say(`${sound.name} laid across the piece`)
  }

  /** Sounds to paint with, presets and instruments for the keys, chains and effects for the channel in view. */
  private browseView(page: AgentHost): View {
    const state = page.state()
    const kind = this.kind
    const top = emptyColumns<Soft>()
    const tabs = (by: 1 | -1) => {
      const at = BROWSE_KINDS.findIndex((entry) => entry.id === this.kind)
      this.kind = BROWSE_KINDS[(at + by + BROWSE_KINDS.length) % BROWSE_KINDS.length].id
    }
    const channel = state.deviceChannel
    const channelLabel = DEVICE_CHANNELS.find((entry) => entry.id === channel)?.label ?? channel

    interface Rows {
      title: string
      count: number
      cursor: number
      cells(bank: number): (PushScreenCell | null)[]
      move(to: number): void
      enter(): void
      /** What the list's own button says and does: Lay across, Load, Add. */
      action: { label: string; does: string } | null
      /** The second button: hearing a row before it is used. */
      play: Soft | null
      empty: string
      group?(from: number, by: 1 | -1): number
      /** Pressing the kind again goes round what the kind has more of: the tabs of the sounds. */
      again?(): void
    }

    const remembered = (key: string, count: number, otherwise: number) =>
      count === 0 ? -1 : clamp(this.cursors.get(key) ?? otherwise, 0, count - 1)
    /** The cursor of a list of presets or chains: on the one it was put on, wherever the list has it now, or where that one was once it is gone. */
    const rememberedOn = (key: string, rows: readonly { id: string }[]) => {
      const at = remembered(key, rows.length, 0)
      const id = this.cursorIds.get(key)
      if (at < 0 || id === undefined || rows[at].id === id) return at
      const moved = rows.findIndex((row) => row.id === id)
      const cursor = moved < 0 ? at : moved
      this.cursors.set(key, cursor)
      this.cursorIds.set(key, rows[cursor].id)
      return cursor
    }
    /** Where the next group starts: the first row whose group differs, going `by`. */
    const groups = <T,>(rows: readonly T[], of: (row: T) => string) => (from: number, by: 1 | -1) => {
      if (rows.length === 0) return -1
      const start = clamp(from, 0, rows.length - 1)
      const here = of(rows[start])
      if (by > 0) {
        for (let i = start + 1; i < rows.length; i += 1) if (of(rows[i]) !== here) return i
        return rows.length - 1
      }
      // Backwards: to the start of this group, or from there to the start of the one before.
      let first = start
      while (first > 0 && of(rows[first - 1]) === here) first -= 1
      if (first < start || first === 0) return first
      const before = of(rows[first - 1])
      let i = first - 1
      while (i > 0 && of(rows[i - 1]) === before) i -= 1
      return i
    }

    const rows = ((): Rows => {
      switch (kind) {
        case 'sounds': {
          const tab = SOUND_TABS.find((entry) => entry.tab === state.browser.tab) ?? SOUND_TABS[0]
          const listed = state.sounds.filter((sound) => sound.source === tab.source)
          // The factory sounds come by kind, as the browser on screen lists them: the kinds in the
          // order the list first names them, with the basses, the drums and the glitches each a
          // group of their own ahead of their kind. The other lists are flat there, and here.
          const byKind = tab.source === 'factory'
          const groupOf = (sound: (typeof listed)[number]) => (byKind ? soundFamily(sound.id) : undefined) ?? sound.kind
          const kinds = new Map<string, number>()
          for (const sound of listed) {
            const group = groupOf(sound)
            if (group && !kinds.has(group)) kinds.set(group, kinds.size)
          }
          const place = (sound: (typeof listed)[number]) => kinds.get(groupOf(sound) ?? '') ?? kinds.size
          const sounds = byKind ? [...listed].sort((a, b) => place(a) - place(b)) : listed
          const cursor = sounds.findIndex((sound) => sound.id === state.brush?.id)
          const picked = cursor >= 0 ? sounds[cursor] : null
          const playing = picked !== null && state.playingSampleId === picked.id
          return {
            title: `Sounds · ${tab.label}`,
            count: sounds.length,
            cursor,
            cells: (bank) =>
              listCells(sounds, bank, cursor, (sound) => ({
                label: groupOf(sound) ?? tab.label,
                name: sound.name,
                ...(state.brushColours.has(sound.id) ? { color: brushScreenColor(state.brushColours.get(sound.id)) } : {}),
              })),
            // As the arrow keys in the browser: the row the cursor comes to is the brush.
            move: (to) => {
              const sound = sounds[clamp(to, 0, sounds.length - 1)]
              if (!sound) return
              page.pickBrush(sound)
              if (state.playingSampleId !== null) void page.playSample(sound)
            },
            enter: () => {
              if (picked) this.layAcross(page, picked)
              else this.owner.say('Pick a sound first: the buttons under the display')
            },
            action: { label: 'Lay across', does: 'Lays the picked sound as one stroke across the whole piece' },
            ...(byKind ? { group: groups(sounds, (sound) => groupOf(sound) ?? '') } : {}),
            play: {
              label: playing ? 'Stop' : 'Hear',
              on: playing,
              led: 'play',
              press: () => {
                if (playing) page.stopSample()
                else if (picked) void page.playSample(picked)
                else this.owner.say('Pick a sound first: the buttons under the display')
              },
              does: 'Plays the picked sound by itself, and stops it. While it plays, walking the list plays each sound',
            },
            empty:
              tab.source === 'take'
                ? 'Nothing recorded yet: Record takes the live input, Capture keeps what was played'
                : tab.source === 'local'
                  ? 'No folder is open: open one in the browser on screen'
                  : `No ${tab.label.toLowerCase()} sounds here yet`,
            again: () => {
              const at = SOUND_TABS.indexOf(tab)
              const next = SOUND_TABS[(at + (this.owner.shift ? SOUND_TABS.length - 1 : 1)) % SOUND_TABS.length]
              page.showBrowser({ mode: 'samples', tab: next.tab })
            },
          }
        }
        case 'presets': {
          const presets: readonly PresetPatch[] = [...PRESETS, ...page.made.snapshot.presets, ...packPresets()]
          const group = (preset: PresetPatch) =>
            // In an instrument's pack, a direction a group.
            `${(preset as { pack?: string }).pack ?? (preset as { category?: string }).category ?? 'Made'}${(preset as { direction?: string }).direction ?? ''}`
          const cursor = rememberedOn('presets', presets)
          const picked = presets[cursor] ?? null
          const previewing = picked !== null && state.previewingId === picked.id
          return {
            title: 'Presets for the keys',
            count: presets.length,
            cursor,
            cells: (bank) =>
              listCells(presets, bank, cursor, (preset) => ({
                label: instrumentName(preset.instrument.deviceId),
                name: preset.name,
              })),
            move: (to) => {
              this.cursors.set('presets', clamp(to, 0, presets.length - 1))
              const next = presets[clamp(to, 0, presets.length - 1)]
              if (next) this.cursorIds.set('presets', next.id)
              if (state.previewingId !== null && next) page.previewPreset(next)
            },
            enter: () => {
              const hands = this.owner.hands()
              if (!picked || !hands) return
              hands.loadPreset(picked)
              this.owner.say(`${picked.name} loaded on the keys`)
            },
            action: { label: 'Load', does: 'Loads the picked preset on the keys: its instrument and its effects' },
            play: {
              label: previewing ? 'Stop' : 'Hear',
              on: previewing,
              led: 'play',
              press: () => {
                if (previewing) page.stopPreview()
                else if (picked) page.previewPreset(picked)
              },
              does: 'Plays a phrase on the picked preset before it is loaded',
            },
            empty: 'No presets',
            group: groups(presets, group),
          }
        }
        case 'chains': {
          // As the presets: the bank's, the made ones, then the packs' once they have arrived, a pack a group.
          const chains: readonly ChainPatch[] = [...CHAINS, ...page.made.snapshot.chains, ...packChains()]
          const group = (chain: ChainPatch) =>
            (chain as { pack?: string }).pack ?? (chain as { category?: string }).category ?? 'Made'
          const cursor = rememberedOn('chains', chains)
          const picked = chains[cursor] ?? null
          const previewing = picked !== null && state.previewingId === picked.id
          return {
            title: `Chains for ${channelLabel}`,
            count: chains.length,
            cursor,
            cells: (bank) =>
              listCells(chains, bank, cursor, (chain) => ({
                label: (chain as { category?: string }).category ?? 'Made',
                name: chain.name,
              })),
            move: (to) => {
              this.cursors.set('chains', clamp(to, 0, chains.length - 1))
              const next = chains[clamp(to, 0, chains.length - 1)]
              if (next) this.cursorIds.set('chains', next.id)
              if (state.previewingId !== null && next) page.previewChain(next)
            },
            enter: () => {
              const hands = this.owner.hands()
              if (!picked || !hands) return
              if (channel === 'sound' && !state.activeSound) {
                this.owner.say('Pick a sound first: a chain for Strokes goes on one sound')
                return
              }
              hands.loadChain(picked)
              this.owner.say(`${picked.name} put on ${channelLabel}, in place of its effects`)
            },
            action: {
              label: 'Load',
              does: `Puts the picked chain on ${channelLabel} in place of the effects it has. Undo brings them back`,
            },
            play: {
              label: previewing ? 'Stop' : 'Hear',
              on: previewing,
              led: 'play',
              press: () => {
                if (previewing) page.stopPreview()
                else if (picked) page.previewChain(picked)
              },
              does: 'Plays a phrase through the picked chain before it is loaded',
            },
            empty: 'No chains',
            group: groups(chains, group),
          }
        }
        case 'instruments': {
          const engine = page.engine()
          const instruments = engine ? instrumentChoices(engine.engine.devices.list()) : []
          const current = instruments.findIndex((entry) => entry.id === state.instrumentId)
          const cursor = remembered('instruments', instruments.length, Math.max(0, current))
          const picked = instruments[cursor] ?? null
          return {
            title: 'Instruments for the keys',
            count: instruments.length,
            cursor,
            cells: (bank) =>
              listCells(instruments, bank, cursor, (instrument, index) => ({
                label: index === current ? 'On the keys' : 'Instrument',
                name: instrument.name,
              })),
            move: (to) => void this.cursors.set('instruments', clamp(to, 0, instruments.length - 1)),
            enter: () => {
              const hands = this.owner.hands()
              if (!picked || !hands) return
              hands.changeInstrument(picked.id)
              this.owner.say(`${picked.name} on the keys`)
            },
            action: { label: 'Load', does: 'Puts the picked instrument on the keys and the pads' },
            play: null,
            empty: 'Audio is starting',
          }
        }
        case 'effects': {
          const effects = effectChoices(page, channel)
          const cursor = remembered(`effects:${channel}`, effects.length, 0)
          const picked = effects[cursor] ?? null
          return {
            title: `Effects for ${channelLabel}`,
            count: effects.length,
            cursor,
            cells: (bank) => listCells(effects, bank, cursor, (effect) => ({ label: effect.kind, name: effect.name })),
            move: (to) => void this.cursors.set(`effects:${channel}`, clamp(to, 0, effects.length - 1)),
            enter: () => {
              if (!picked) return
              if (!addEffect(page, channel, picked.id)) {
                this.owner.say('Pick a sound first: an effect for Strokes goes on one sound')
                return
              }
              this.owner.say(`${picked.name} added to ${channelLabel}`)
            },
            action: { label: 'Add', does: `Adds the picked effect to the end of the chain of ${channelLabel}` },
            play: null,
            empty: 'Audio is starting',
            group: groups(effects, (effect) => effect.kind),
          }
        }
        case 'device': {
          const { entry } = this.currentDevice(page)
          const presets = entry?.presets ?? null
          const names = presets?.names() ?? []
          const cursor = presets ? names.indexOf(presets.current() ?? '') : -1
          return {
            title: entry ? `Presets of ${entry.title}` : 'Presets of the device in view',
            count: names.length,
            cursor,
            cells: (bank) => listCells(names, bank, cursor, (name) => ({ label: entry?.title ?? '', name })),
            // A device's preset is only its knobs: the row the cursor comes to is loaded, as the ‹ › beside its name do.
            move: (to) => {
              const name = names[clamp(to, 0, names.length - 1)]
              if (name !== undefined) presets?.load(name)
            },
            enter: () => {
              const name = names[cursor]
              if (name !== undefined) this.owner.say(`${entry?.title ?? ''}: ${name}`)
            },
            action: null,
            play: null,
            empty: entry ? `${entry.title} has no presets of its own` : 'No device is in view',
          }
        }
      }
    })()

    BROWSE_KINDS.forEach((entry, i) => {
      top[i] = {
        label: entry.label,
        on: entry.id === kind,
        press: () => {
          if (entry.id === kind) rows.again?.()
          else this.kind = entry.id
        },
        does:
          entry.id === 'sounds'
            ? 'Lists the sounds to paint with. Again goes round its tabs: Factory, Made, Library, Local, Takes'
            : entry.id === 'presets'
              ? 'Lists the presets for the keys: an instrument with its effects'
              : entry.id === 'chains'
                ? 'Lists the effect chains, to put on the channel in view'
                : entry.id === 'instruments'
                  ? 'Lists the instruments the keys and the pads can play'
                  : entry.id === 'effects'
                    ? 'Lists the effects, to add to the channel in view'
                    : 'Lists the presets of the device the encoders are on',
      }
    })
    top[6] = rows.play
    if (rows.action) {
      top[7] = { label: rows.action.label, led: 'play', ledOff: 'play', press: rows.enter, does: rows.action.does }
    }
    const banked = this.banked(`browse:${rows.title}`, rows.count)
    // The page shown is the one the cursor is on, unless the Page buttons have moved off it since.
    const bankKey = `browse:${rows.title}`
    const cursorBank = rows.cursor >= 0 ? Math.floor(rows.cursor / PUSH_SCREEN_COLUMNS) : 0
    const follow = this.cursors.get(`${bankKey}:for`) !== rows.cursor
    if (follow) {
      this.banks.set(bankKey, cursorBank)
      this.cursors.set(`${bankKey}:for`, rows.cursor)
    }
    const bank = follow ? clamp(cursorBank, 0, banked.banks - 1) : banked.bank
    const bottom = emptyColumns<Soft>()
    for (let i = 0; i < PUSH_SCREEN_COLUMNS; i += 1) {
      const index = bank * PUSH_SCREEN_COLUMNS + i
      if (index >= rows.count) break
      bottom[i] = {
        label: index === rows.cursor ? (rows.action?.label ?? 'Picked') : 'Pick',
        on: index === rows.cursor,
        // A second press of the row the cursor is on is Return.
        press: () => (index === rows.cursor ? rows.enter() : rows.move(index)),
        does: 'Puts the cursor on the row above. Pressed again, it does what the list is for',
      }
    }
    const place = rows.count > 0 ? ` · ${rows.cursor >= 0 ? rows.cursor + 1 : '–'}/${rows.count}` : ''
    return {
      title: `${rows.title}${place}`,
      top,
      bottom,
      params: emptyColumns<PushParam>(),
      cells: rows.cells(bank),
      bank,
      banks: banked.banks,
      setBank: banked.setBank,
      list: {
        count: rows.count,
        cursor: rows.cursor,
        move: rows.move,
        enter: rows.enter,
        tab: (by) => (kind === 'sounds' && rows.again ? this.soundTab(page, by) : tabs(by)),
        ...(rows.group ? { group: rows.group } : {}),
      },
      ...(rows.count === 0 ? { note: rows.empty } : {}),
    }
  }

  private soundTab(page: AgentHost, by: 1 | -1): void {
    const at = Math.max(0, SOUND_TABS.findIndex((entry) => entry.tab === page.state().browser.tab))
    const next = SOUND_TABS[(at + by + SOUND_TABS.length) % SOUND_TABS.length]
    page.showBrowser({ mode: 'samples', tab: next.tab })
  }

  // Setup -------------------------------------------------------------------------------

  /** The live input and how it is recorded, and the device's own lights. */
  private setupView(page: AgentHost): View {
    const state = page.state()
    const { input } = state
    const { settings } = this.owner
    const params = emptyColumns<PushParam>()
    const devices = [{ id: null as string | null, label: 'First input' }, ...input.devices.map((device) => ({ id: device.id as string | null, label: device.label || 'Input' }))]
    params[0] = choiceParam(
      'setup:device',
      'Input',
      devices,
      () => Math.max(0, devices.findIndex((device) => device.id === input.deviceId)),
      (device) => device.label,
      (device) => page.setInputDevice(device.id),
    )
    params[1] = choiceParam(
      'setup:mode',
      'Channels',
      INPUT_MODES,
      () => INPUT_MODES.indexOf(input.mode),
      (mode) => INPUT_MODE_LABELS[mode].label,
      (mode) => page.setInputMode(mode),
    )
    params[2] = controlParam(page, 'input.level', 'Input level')
    params[3] = controlParam(page, 'input.monitor', 'Monitor')
    params[4] = choiceParam(
      'setup:layers',
      'Layers fade',
      LAYER_FADES_DB,
      () => LAYER_FADES_DB.indexOf(input.layerFadeDb),
      (db) => (db === 0 ? 'Never' : `${db} dB a pass`),
      (db) => page.setLayerFade(db),
    )
    params[5] = choiceParam(
      'setup:keep',
      'Keep hears',
      KEEP_SOURCES,
      () => KEEP_SOURCES.indexOf(state.keep.source),
      (source) => KEEP_SOURCE_LABELS[source],
      (source) => page.setKeepSource(source),
    )
    const brightness = (key: 'ledBrightness' | 'displayBrightness', name: string): PushParam => ({
      key: `setup:${key}`,
      name,
      unit: () => settings[key] ?? 1,
      text: () => (settings[key] === null ? 'As it is' : `${Math.round((settings[key] ?? 1) * 100)} %`),
      set: (unit) => this.owner.set({ [key]: Math.round(clamp(unit, 0.05, 1) * 100) / 100 }),
    })
    params[6] = brightness('ledBrightness', 'Pad lights')
    params[7] = brightness('displayBrightness', 'Display')
    const top = emptyColumns<Soft>()
    top[0] = {
      label: input.busy ? 'Opening' : input.enabled ? 'Input on' : 'Input',
      on: input.enabled,
      led: 'record',
      press: () => {
        if (input.enabled) page.disableLiveInput()
        else void page.enableLiveInput()
      },
      does: 'Opens the live input (a microphone, an interface) and closes it',
    }
    top[1] = {
      label: input.recordWet ? 'Rec with FX' : 'Rec dry',
      on: input.recordWet,
      press: () => page.setRecordWet(!input.recordWet),
      does: "Records takes after the input's effects and level, or as they come in",
    }
    top[2] = {
      label: 'Measure',
      press: () => {
        void page.measureLatency()
        this.owner.say('Measuring the round trip: a chirp goes out and is listened for')
      },
      does: 'Times the way out and back in, so takes land where they were played',
    }
    top[4] = {
      label: 'Beat light',
      on: settings.beat,
      press: () => this.owner.set({ beat: !settings.beat }),
      does: 'Blinks Tap Tempo on every beat while the piece plays. Nothing is heard',
    }
    top[5] = {
      label: 'Keys play',
      on: state.computerKeys,
      press: () => page.setComputerKeys(!state.computerKeys),
      does: "Switches the computer's letter keys between playing notes and being shortcuts",
    }
    top[6] = {
      label: 'Info view',
      on: state.infoView,
      press: () => page.setInfoView(!state.infoView),
      does: 'Shows and hides the info view on screen: what the control under the pointer does',
    }
    const bottom = emptyColumns<Soft>()
    bottom[0] = {
      label: 'Sessions',
      press: () => this.owner.set({ page: 'sets' }),
      does: 'Shows the saved sessions, to save this one and open another',
    }
    bottom[1] = { label: 'Export', press: () => this.owner.set({ page: 'export' }), does: 'Shows the export: the piece as an audio file' }
    bottom[2] = { label: 'Piece', press: () => this.owner.set({ page: 'piece' }), does: 'Shows the piece: tempo, length, markers' }
    const latency = input.takeLatency.sec > 0 ? ` · takes ${Math.round(input.takeLatency.sec * 1000)} ms earlier` : ''
    const what = input.error
      ? input.error
      : input.enabled
        ? `${input.deviceLabel ?? 'Input'} is open${latency}`
        : (input.notice ?? 'The input is off: Record opens it')
    return { title: `Setup · ${what}`, top, bottom, params, ...NO_BANKS }
  }

  // Sessions ----------------------------------------------------------------------------

  /** The Save key: the browser's copy, and over the session's file or its saved session where it has one. */
  save(page: AgentHost): void {
    const { session } = page.state()
    page.saveNow()
    const { current } = session
    const failed = (error: unknown) => this.owner.say(error instanceof Error ? error.message : String(error))
    if (current && current.file !== null) {
      page
        .saveSessionFile(false)
        .then((file) => this.owner.say(file ? `Saved to ${file.name}` : 'Not saved'))
        .catch(failed)
      return
    }
    if (session.available && session.account && current && current.id !== null) {
      page
        .saveSession()
        .then((saved) => this.owner.say(`Saved as ${saved.name}`))
        .catch(failed)
      return
    }
    this.owner.say(
      session.available && session.account
        ? 'Kept in this browser. Name it on screen (File, Save) to keep it in the account'
        : 'Kept in this browser. File, Save on screen puts it in a file',
    )
  }

  /** A new piece in place of the one on the field; asked twice when something would be lost. */
  newPiece(page: AgentHost): void {
    if (page.state().session.unsaved && !this.owner.confirm('new', 'Not saved yet: press again for a new piece')) return
    try {
      page.newSession()
      this.owner.say('A new piece')
    } catch (error) {
      this.owner.say(error instanceof Error ? error.message : String(error))
    }
  }

  /** The saved sessions: the account's, and in the desktop app the files opened lately. */
  private setsView(page: AgentHost): View {
    const { session } = page.state()
    type Row = { kind: 'account'; id: number; name: string } | { kind: 'file'; path: string; name: string }
    const rows: Row[] = [
      ...session.saved.map((saved) => ({ kind: 'account' as const, id: saved.id, name: saved.name })),
      ...session.recentFiles.map((file) => ({ kind: 'file' as const, path: file.path, name: file.name })),
    ]
    const on = (row: Row) =>
      row.kind === 'account' ? session.current?.id === row.id : session.current?.file === row.path
    const current = rows.findIndex(on)
    const cursor = rows.length === 0 ? -1 : clamp(this.cursors.get('sets') ?? Math.max(0, current), 0, rows.length - 1)
    const open = () => {
      const row = rows[cursor]
      if (!row) return
      // Asked about by what the row is, not by where it stands: the list may change between the two presses.
      const asked = row.kind === 'account' ? `open:account:${row.id}` : `open:file:${row.path}`
      if (session.unsaved && !this.owner.confirm(asked, `Not saved yet: press again to open ${row.name}`)) return
      const done = () => this.owner.say(`${row.name} is open`)
      const failed = (error: unknown) => this.owner.say(error instanceof Error ? error.message : String(error))
      if (row.kind === 'account') page.openSession(row.id).then(done).catch(failed)
      else page.openSessionFile(row.path).then(done).catch(failed)
    }
    const banked = this.banked('sets', rows.length)
    const bank = rows.length === 0 ? 0 : clamp(Math.floor(Math.max(0, cursor) / PUSH_SCREEN_COLUMNS), 0, banked.banks - 1)
    const top = emptyColumns<Soft>()
    top[0] = { label: 'Save', press: () => this.save(page), does: 'Saves the session: over its file or its saved session where it has one' }
    top[1] = { label: 'New', press: () => this.newPiece(page), does: 'Starts a new piece. Asked twice when this one is not saved' }
    if (session.available && session.account) {
      top[2] = {
        label: 'Refresh',
        press: () => void page.listSessions().catch(() => undefined),
        does: "Reads the account's saved sessions again",
      }
    }
    if (rows.length > 0) top[7] = { label: 'Open', led: 'play', ledOff: 'play', press: open, does: 'Opens the picked session in place of the one on the field' }
    const bottom = emptyColumns<Soft>()
    for (let i = 0; i < PUSH_SCREEN_COLUMNS; i += 1) {
      const index = bank * PUSH_SCREEN_COLUMNS + i
      if (index >= rows.length) break
      bottom[i] = {
        label: index === cursor ? 'Open' : 'Pick',
        on: index === cursor,
        press: () => (index === cursor ? open() : void this.cursors.set('sets', index)),
        does: 'Puts the cursor on the session above. Pressed again, it opens it',
      }
    }
    const name = session.current?.name ?? 'Not saved yet'
    return {
      title: `Sessions · ${name}${session.unsaved ? ' · edited' : ''}`,
      top,
      bottom,
      params: emptyColumns<PushParam>(),
      cells: listCells(rows, bank, cursor, (row) => ({
        label: on(row) ? 'On the field' : row.kind === 'account' ? 'Account' : 'File',
        name: row.name,
      })),
      bank,
      banks: banked.banks,
      setBank: (to) => void this.cursors.set('sets', clamp(to * PUSH_SCREEN_COLUMNS, 0, Math.max(0, rows.length - 1))),
      list: {
        count: rows.length,
        cursor,
        move: (to) => void this.cursors.set('sets', clamp(to, 0, rows.length - 1)),
        enter: open,
        tab: () => undefined,
      },
      ...(rows.length === 0
        ? {
            note: session.account
              ? 'No saved sessions yet: Save keeps this one'
              : session.available
                ? 'Sign in on screen to list the saved sessions'
                : 'The piece is kept in this browser. Files are opened from File on screen',
          }
        : {}),
    }
  }

  // Export ------------------------------------------------------------------------------

  /** The piece as an audio file: how much of it, in what shape, and the button that renders it. */
  private exportView(page: AgentHost): View {
    const state = page.state()
    const params = emptyColumns<PushParam>()
    const fade = state.exportShape === 'fade-out'
    const comesIn = state.exportShape !== 'loop' && state.exportFadeIn !== 'off'
    params[0] = countParam(
      'export:passes',
      'Passes',
      { min: 1, max: maxExportPasses() },
      () => page.state().exportPasses,
      (passes) => `${passes} × ${seconds(LOOP_LENGTH_SEC)}`,
      (passes) => page.setExportSettings({ passes }),
      { detents: 8 },
    )
    params[1] = choiceParam(
      'export:shape',
      'Shape',
      EXPORT_SHAPES,
      () => EXPORT_SHAPES.findIndex((shape) => shape.value === page.state().exportShape),
      (shape) => shape.label,
      (shape) => page.setExportSettings({ shape: shape.value }),
    )
    params[2] = choiceParam(
      'export:format',
      'Format',
      EXPORT_FORMATS,
      () => EXPORT_FORMATS.findIndex((format) => format.value === page.state().exportFormat),
      (format) => format.label,
      (format) => page.setExportSettings({ format: format.value }),
    )
    if (fade) {
      params[3] = countParam(
        'export:fade',
        'Fade out',
        { min: BOUNCE_FADE_MIN_SEC, max: BOUNCE_FADE_MAX_SEC },
        () => page.state().exportFadeSec,
        (sec) => `${sec} s`,
        (fadeSec) => page.setExportSettings({ fadeSec }),
      )
    }
    if (state.exportShape !== 'loop') {
      params[4] = choiceParam(
        'export:fadeIn',
        'Fade in',
        EXPORT_FADE_INS,
        () => EXPORT_FADE_INS.findIndex((choice) => choice.value === page.state().exportFadeIn),
        (choice) => choice.label,
        (choice) => page.setExportSettings({ fadeIn: choice.value }),
      )
    }
    if (comesIn) {
      params[5] = countParam(
        'export:fadeInSec',
        'Comes in over',
        { min: FADE_IN_MIN_SEC, max: FADE_IN_MAX_SEC },
        () => page.state().exportFadeInSec,
        (sec) => `${sec} s`,
        (fadeInSec) => page.setExportSettings({ fadeInSec }),
      )
    }
    const top = emptyColumns<Soft>()
    top[0] = {
      label: state.exporting ? 'Exporting' : 'Export',
      on: state.exporting,
      led: 'record',
      ledOff: 'play',
      press: () => {
        if (state.exporting) {
          this.owner.say('The export is still rendering')
          return
        }
        if (page.arrangement.strokes.length === 0) {
          this.owner.say('Nothing is painted yet: there is nothing to export')
          return
        }
        this.owner.say('Rendering the piece: the file comes to this computer')
        void page.exportAudio().catch((error: unknown) => this.owner.say(error instanceof Error ? error.message : String(error)))
      },
      does: 'Renders the piece as set here and hands the file to this computer',
    }
    const bottom = emptyColumns<Soft>()
    bottom[0] = { label: 'Sessions', press: () => this.owner.set({ page: 'sets' }), does: 'Shows the saved sessions' }
    const total = state.exportPasses * LOOP_LENGTH_SEC
    return {
      // A render takes a while and the line that announced it is gone in a moment: the title holds it.
      title: `Export · ${seconds(total)}${state.exporting ? ' · rendering' : state.exportNote ? ` · ${state.exportNote.text}` : ''}`,
      top,
      bottom,
      params,
      ...NO_BANKS,
    }
  }
}
