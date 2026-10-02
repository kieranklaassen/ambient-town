// The Push script: what each pad, button and encoder does in Ambient Live,
// and what the LEDs and the display show. It follows how Push works with
// Live where the app has the same thing (notes in key on the pads, eight
// encoders on the device in view, the two rows of buttons round the display
// as tabs), and gives the rest to what this app has instead: the chord grid,
// the painted sounds, the field's undo.
//
// The script holds no copy of the app's state. Every event is carried out
// through the page's own functions (the ones its buttons and the agent's
// tools call), and `render` reads the page afresh each time, so the device
// shows what the screen shows whoever made the change.

import {
  PUSH_LOWER_BUTTONS,
  PUSH_SCENE_BUTTONS,
  PUSH_TRACK_ENCODERS,
  PUSH_UPPER_BUTTONS,
  pushPadPitches,
  type PushButton,
  type PushDevice,
  type PushEncoder,
  type PushEvent,
  type PushLed,
  type PushPadPitch,
  type PushTouch,
} from '@kieranklaassen/live-mix'

import type { AgentHost } from '@/agent/host'
import { LOOP_LENGTH_SEC } from '@/audio/arrangement-score'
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
import { liveControl } from '@/audio/live-controls'
import { velocityToGain } from '@/audio/midi'
import { NOTE_NAMES, SCALES } from '@/audio/play-tools'
import type { ChordTools } from '@/pages/live/chords-panel'
import { DEVICE_CHANNELS, type DeviceChannel } from '@/pages/live/device-strip'
import { duplicateClip } from '@/pages/live/timeline-clips'

import { brushLed, brushScreenColor, type PushLedColor } from './colors'
import {
  channelDevices,
  controlParam,
  soundMix,
  soundParam,
  toggleSound,
  type PushDeviceEntry,
  type PushParam,
} from './devices'
import {
  DEFAULT_PUSH_SETTINGS,
  PUSH_OCTAVE_MAX,
  PUSH_OCTAVE_MIN,
  PUSH_SCREEN_COLUMNS,
  emptyColumns,
  type PushPage,
  type PushScreen,
  type PushSettings,
} from './model'

/** What the script reaches the app through; both are read at every event and every render. */
export interface PushScriptHost {
  /** The page as it is now; null before it has rendered. */
  page(): AgentHost | null
  /** The chord control, as the Chords panel has it. */
  chords(): ChordTools | null
}

export interface PushScriptOptions {
  settings?: PushSettings
  /** The settings changed, from the device or from `set`: store them. */
  onSettingsChange?: (settings: PushSettings) => void
}

/** The name the pads' notes are held under in the note router, beside `keys` and `midi`. */
export const PUSH_NOTE_SOURCE = 'push'

/** Encoder steps from one end of a parameter to the other: a turn and a third. */
export const PUSH_STEPS_PER_RANGE = 280
/** With Shift held a parameter moves a tenth as far. */
export const PUSH_FINE_STEPS_PER_RANGE = 2800
/** Encoder steps from one named value to the next. */
export const PUSH_STEPS_PER_CHOICE = 16
/** How far a click of the tempo encoder or the jog wheel moves the playhead: a beat of the grid. */
export const PUSH_JOG_SEC = 0.5
/** How far the arrow buttons move it: a bar. */
export const PUSH_ARROW_SEC = 2

// The roots on the Scale page, as Push lays them out: fifths up along the top, fifths down along the bottom.
const ROOTS_UP = [0, 7, 2, 9, 4, 11] as const
const ROOTS_DOWN = [5, 10, 3, 8, 1, 6] as const

/** One of the sixteen buttons round the display: its label, its LED and what a press does. */
interface Soft {
  label: string
  on?: boolean
  /** The LED's colour while on; white when left out. */
  led?: PushLedColor
  /** The LED's colour while off; dim white when left out. */
  ledOff?: PushLedColor
  /** The colour of the label's mark on the display. */
  color?: string
  press(): void
}

/** What the display and the controls round it are, for one page as it stands. */
interface View {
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
}

function clamp(value: number, min: number, max: number): number {
  return Math.max(min, Math.min(max, value))
}

function clock(seconds: number): string {
  const total = Math.max(0, seconds)
  const minutes = Math.floor(total / 60)
  const rest = Math.floor((total % 60) * 10) / 10
  return `${minutes}:${rest < 10 ? '0' : ''}${rest.toFixed(1)}`
}

/** A parameter that is one of a few named things, stepped through by an encoder. */
function choiceParam<T>(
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

export class PushScript {
  private settingsValue: PushSettings
  private shift = false
  /** Pad (row × 8 + column) to the note its press started, so its release ends that note. */
  private readonly heldPads = new Map<number, number>()
  /** The device each channel shows, by its key. */
  private readonly selected = new Map<DeviceChannel, string>()
  private readonly banks = new Map<string, number>()
  private mixMode: 'level' | 'pan' = 'level'
  private readonly touched = new Map<number, PushParam | null>()
  /** One per touch of a parameter: every write of that touch is one undo step. */
  private readonly gestures = new Map<string, number>()
  /** Encoder steps not yet enough for the next named value. */
  private readonly turns = new Map<string, number>()
  private pedalDown = false
  private pageBeforeScale: PushPage = 'device'
  private channelBeforeMaster: DeviceChannel = 'instrument'
  private readonly unsubscribe: () => void

  constructor(
    private readonly device: PushDevice,
    private readonly host: PushScriptHost,
    private readonly options: PushScriptOptions = {},
  ) {
    this.settingsValue = options.settings ?? DEFAULT_PUSH_SETTINGS
    this.unsubscribe = device.on((event) => this.handle(event))
  }

  get settings(): PushSettings {
    return this.settingsValue
  }

  /** Changes what the pads and the display are; what the buttons on the device do too. */
  set(patch: Partial<PushSettings>): void {
    const next = { ...this.settingsValue, ...patch }
    next.octave = clamp(Math.round(next.octave), PUSH_OCTAVE_MIN, PUSH_OCTAVE_MAX)
    const same = (Object.keys(next) as (keyof PushSettings)[]).every(
      (key) => next[key] === this.settingsValue[key],
    )
    if (same) return
    this.settingsValue = next
    this.options.onSettingsChange?.(next)
  }

  /** Lets go of every note and parameter the device holds, and stops listening. */
  dispose(): void {
    this.unsubscribe()
    const page = this.host.page()
    if (page) for (const index of [...this.heldPads.keys()]) this.releasePad(page, index)
    this.heldPads.clear()
    // A pedal that was down when the device went holds nothing any more.
    if (page && this.pedalDown) page.noteRouter.pedal(PUSH_NOTE_SOURCE, false)
    this.pedalDown = false
    for (const param of this.touched.values()) param?.release?.()
    this.touched.clear()
  }

  // What the hands do -----------------------------------------------------------------

  handle(event: PushEvent): void {
    const page = this.host.page()
    if (!page) return
    switch (event.type) {
      case 'pad':
        this.pad(page, event.row, event.column, event.on, event.velocity)
        return
      case 'button':
        this.button(page, event.button, event.down)
        return
      case 'encoder':
        this.encoder(page, event.encoder, event.steps)
        return
      case 'touch':
        this.touch(page, event.control, event.touched)
        return
      case 'strip': {
        // The strip is the plate's mix: a hand's width from dry to all reverb.
        const spec = liveControl('reverb.mix')
        page.setControl('reverb.mix', spec.min + event.value * (spec.max - spec.min))
        return
      }
      case 'pedal':
        // A sustain pedal holds what is played while it is down.
        if (event.pedal !== 1) return
        this.pedalDown = event.value >= 0.5
        page.noteRouter.pedal(PUSH_NOTE_SOURCE, this.pedalDown)
        return
      default:
        return
    }
  }

  private layout(page: AgentHost): (PushPadPitch | null)[] {
    const { scale } = page.state()
    const steps = SCALES.find((entry) => entry.id === scale.scale)?.steps ?? SCALES[0].steps
    return pushPadPitches({
      layout: this.settingsValue.layout,
      root: scale.root,
      steps,
      octave: this.settingsValue.octave,
      // With the chord grid on the top half, the notes keep the bottom four rows.
      rows: this.settingsValue.pads === 'chords' ? 4 : 8,
    })
  }

  private pad(page: AgentHost, row: number, column: number, on: boolean, velocity: number): void {
    const index = row * 8 + column
    // A release always ends the note its press began, whatever the pads have become since.
    this.releasePad(page, index)
    if (!on) return
    if (this.settingsValue.pads === 'chords' && row >= 4) {
      const chords = this.host.chords()
      if (!chords) return
      // The loop's four places from the top down, the key's seven chords across.
      const slot = 7 - row
      if (column < 7) chords.onSwap(chordRing(chords.setup.feel)[column], slot)
      else chords.onPick(slot)
      return
    }
    const pitch = this.layout(page)[index]
    if (!pitch) return
    this.heldPads.set(index, pitch.note)
    page.noteRouter.press(
      PUSH_NOTE_SOURCE,
      pitch.note,
      velocityToGain(this.settingsValue.accent ? 127 : velocity),
    )
  }

  private releasePad(page: AgentHost, index: number): void {
    const note = this.heldPads.get(index)
    if (note === undefined) return
    this.heldPads.delete(index)
    page.noteRouter.release(PUSH_NOTE_SOURCE, note)
  }

  private button(page: AgentHost, button: PushButton, down: boolean): void {
    if (button === 'shift') {
      this.shift = down
      return
    }
    if (!down) return
    const state = page.state()
    const settings = this.settingsValue
    const upper = (PUSH_UPPER_BUTTONS as readonly PushButton[]).indexOf(button)
    if (upper >= 0) {
      this.view(page).top[upper]?.press()
      return
    }
    const lower = (PUSH_LOWER_BUTTONS as readonly PushButton[]).indexOf(button)
    if (lower >= 0) {
      this.view(page).bottom[lower]?.press()
      return
    }
    const scene = (PUSH_SCENE_BUTTONS as readonly PushButton[]).indexOf(button)
    if (scene >= 0) {
      // Beside the chord grid, each of the top four picks its place in the loop.
      if (settings.pads === 'chords' && scene < 4) this.host.chords()?.onPick(scene)
      return
    }
    switch (button) {
      case 'play':
        if (this.shift) page.setTransport(state.transport === 'playing' ? 'paused' : 'playing')
        else page.setTransport(state.transport === 'playing' ? 'stopped' : 'playing')
        return
      case 'record':
        if (state.recording.state === 'idle') void page.startRecording()
        else void page.stopRecording()
        return
      case 'undo':
        if (this.shift) page.arrangement.redo()
        else page.arrangement.undo()
        return
      case 'delete': {
        const { strokes } = page.arrangement
        if (!strokes.some((stroke) => stroke.id === state.selectedId)) return
        page.arrangement.commit(
          strokes.filter((stroke) => stroke.id !== state.selectedId),
          'Delete stroke',
        )
        page.select(null)
        return
      }
      case 'duplicate': {
        const stroke = page.arrangement.strokes.find((entry) => entry.id === state.selectedId)
        if (!stroke) return
        const copy = duplicateClip(stroke)
        page.arrangement.commit([...page.arrangement.strokes, copy], 'Duplicate stroke')
        page.select(copy.id)
        return
      }
      case 'repeat':
        page.setLatch(!state.latch)
        return
      case 'accent':
        this.set({ accent: !settings.accent })
        return
      case 'stopClip':
        page.setChordsPlaying(false)
        page.noteRouter.releaseLatched()
        return
      case 'note':
        this.set({ pads: 'notes', page: settings.page === 'chords' ? 'device' : settings.page })
        return
      case 'session':
        this.set({ pads: 'chords', page: 'chords' })
        return
      case 'scale':
        if (settings.page === 'scale') this.set({ page: this.pageBeforeScale })
        else {
          this.pageBeforeScale = settings.page
          this.set({ page: 'scale' })
        }
        return
      case 'layout':
        this.set({ layout: settings.layout === 'in-key' ? 'chromatic' : 'in-key' })
        return
      case 'octaveUp':
        this.set({ octave: settings.octave + 1 })
        return
      case 'octaveDown':
        this.set({ octave: settings.octave - 1 })
        return
      case 'device':
        // The page's bottom bar follows: the channel as a chain for Device, the mixer for Mix.
        page.setStripView('chain')
        this.set({ page: 'device' })
        return
      case 'mix':
        page.setStripView('mix')
        this.set({ page: 'mix' })
        return
      case 'clip':
        this.set({ page: 'chords' })
        return
      case 'master':
        // As on Push: Master shows the master, and again goes back to where one was.
        if (state.deviceChannel === 'master' && settings.page === 'device') {
          page.showChannel(this.channelBeforeMaster)
        } else {
          if (state.deviceChannel !== 'master') this.channelBeforeMaster = state.deviceChannel
          page.showChannel('master')
        }
        this.set({ page: 'device' })
        return
      case 'pageLeft':
      case 'pageRight': {
        const view = this.view(page)
        view.setBank(clamp(view.bank + (button === 'pageLeft' ? -1 : 1), 0, view.banks - 1))
        return
      }
      case 'left':
      case 'jogLeft':
        this.movePlayhead(page, -(this.shift ? PUSH_JOG_SEC : PUSH_ARROW_SEC))
        return
      case 'right':
      case 'jogRight':
        this.movePlayhead(page, this.shift ? PUSH_JOG_SEC : PUSH_ARROW_SEC)
        return
      case 'mute':
      case 'solo': {
        const engine = page.engine()
        if (engine && state.activeSound) toggleSound(engine, state.activeSound.sampleId, button)
        return
      }
      default:
        return
    }
  }

  private movePlayhead(page: AgentHost, bySec: number): void {
    page.seek(clamp(page.state().playheadSec + bySec, 0, LOOP_LENGTH_SEC))
  }

  private encoder(page: AgentHost, encoder: PushEncoder, steps: number): void {
    if (encoder === 'master') {
      this.turn(controlParam(page, 'master.gain'), steps)
      return
    }
    if (encoder === 'tempo' || encoder === 'jog') {
      this.movePlayhead(page, steps * (this.shift ? PUSH_JOG_SEC / 5 : PUSH_JOG_SEC))
      return
    }
    const column = (PUSH_TRACK_ENCODERS as readonly PushEncoder[]).indexOf(encoder)
    if (column < 0) return
    // A held encoder keeps the parameter it was touched on, though the display has moved on.
    const param = this.touched.get(column) ?? this.view(page).params[column]
    if (param) this.turn(param, steps)
  }

  private turn(param: PushParam, steps: number): void {
    const gesture = `push:${param.key}#${this.gestures.get(param.key) ?? 0}`
    if (param.steps !== undefined) {
      const total = (this.turns.get(param.key) ?? 0) + steps
      const whole = Math.trunc(total / PUSH_STEPS_PER_CHOICE)
      this.turns.set(param.key, total - whole * PUSH_STEPS_PER_CHOICE)
      if (whole === 0) return
      const last = Math.max(1, param.steps - 1)
      const index = Math.round(param.unit() * last)
      const next = clamp(index + whole, 0, last)
      if (next !== index) param.set(next / last, gesture)
      return
    }
    const range = this.shift ? PUSH_FINE_STEPS_PER_RANGE : PUSH_STEPS_PER_RANGE
    param.set(clamp(param.unit() + steps / range, 0, 1), gesture)
  }

  private touch(page: AgentHost, control: PushTouch, touched: boolean): void {
    const column = (PUSH_TRACK_ENCODERS as readonly string[]).indexOf(control)
    if (column < 0) return
    if (touched) {
      const param = this.view(page).params[column]
      this.touched.set(column, param)
      if (!param) return
      this.gestures.set(param.key, (this.gestures.get(param.key) ?? 0) + 1)
      this.turns.delete(param.key)
      param.touch?.()
      return
    }
    this.touched.get(column)?.release?.()
    this.touched.delete(column)
  }

  // The pages ---------------------------------------------------------------------------

  private view(page: AgentHost): View {
    switch (this.settingsValue.page) {
      case 'device':
        return this.deviceView(page)
      case 'mix':
        return this.mixView(page)
      case 'chords':
        return this.chordsView()
      case 'scale':
        return this.scaleView(page)
    }
  }

  private banked(key: string, count: number): Pick<View, 'bank' | 'banks' | 'setBank'> {
    const banks = Math.max(1, Math.ceil(count / PUSH_SCREEN_COLUMNS))
    return {
      banks,
      bank: clamp(this.banks.get(key) ?? 0, 0, banks - 1),
      setBank: (bank) => void this.banks.set(key, bank),
    }
  }

  private currentDevice(page: AgentHost): { entries: PushDeviceEntry[]; entry: PushDeviceEntry | null } {
    const channel = page.state().deviceChannel
    const entries = channelDevices(page, channel)
    const entry = entries.find((item) => item.key === this.selected.get(channel)) ?? entries[0] ?? null
    return { entries, entry }
  }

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
      }
    })
    const bottom = emptyColumns<Soft>()
    DEVICE_CHANNELS.forEach((item, i) => {
      bottom[i] = {
        label: item.label,
        on: item.id === channel,
        press: () => page.showChannel(item.id),
      }
    })
    if (entry?.power) {
      const { power } = entry
      bottom[7] = { label: power.on() ? 'On' : 'Off', on: power.on(), led: 'play', press: power.toggle }
    }
    const params = emptyColumns<PushParam>()
    entry?.params
      .slice(banked.bank * PUSH_SCREEN_COLUMNS, (banked.bank + 1) * PUSH_SCREEN_COLUMNS)
      .forEach((param, i) => {
        params[i] = param
      })
    const sound = channel === 'sound' && state.activeSound ? `: ${state.activeSound.name}` : ''
    const bank = banked.banks > 1 ? ` · ${banked.bank + 1}/${banked.banks}` : ''
    return {
      title: `${label}${sound}${entry ? ` · ${entry.title}` : ''}${bank}`,
      top,
      bottom,
      params,
      ...banked,
      ...(page.engine() === null
        ? { note: 'Audio is starting' }
        : entry === null
          ? { note: 'Pick a sound to give it its own effects' }
          : entry.params.length === 0
            ? { note: 'Nothing to turn on this device' }
            : {}),
    }
  }

  /** The painted sounds, eight at a time: their levels or their pans. */
  private mixView(page: AgentHost): View {
    const state = page.state()
    const engine = page.engine()
    const sounds = page.arrangement.snapshot.sounds.filter((sound) => sound.strokes > 0)
    const banked = this.banked('mix', sounds.length)
    const shown = sounds.slice(banked.bank * PUSH_SCREEN_COLUMNS, (banked.bank + 1) * PUSH_SCREEN_COLUMNS)
    const top = emptyColumns<Soft>()
    top[0] = { label: 'Levels', on: this.mixMode === 'level', press: () => void (this.mixMode = 'level') }
    top[1] = { label: 'Pans', on: this.mixMode === 'pan', press: () => void (this.mixMode = 'pan') }
    const bottom = emptyColumns<Soft>()
    const params = emptyColumns<PushParam>()
    const colors: (string | undefined)[] = []
    shown.forEach((sound, i) => {
      const colour = state.brushColours.get(sound.sampleId) ?? sound.colour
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
          if (entry) page.pickBrush(entry)
        },
      }
      colors[i] = brushScreenColor(colour)
      if (engine) params[i] = { ...soundParam(engine, sound.sampleId, this.mixMode), name: sound.name }
    })
    const bank = banked.banks > 1 ? ` · ${banked.bank + 1}/${banked.banks}` : ''
    return {
      title: `Mix · ${this.mixMode === 'level' ? 'Levels' : 'Pans'}${bank}`,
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

  /** The chord loop: what it plays and how. */
  private chordsView(): View {
    const chords = this.host.chords()
    const top = emptyColumns<Soft>()
    const bottom = emptyColumns<Soft>()
    const params = emptyColumns<PushParam>()
    const none = { bank: 0, banks: 1, setBank: () => undefined }
    if (!chords) return { title: 'Chords', top, bottom, params, ...none }
    const { setup } = chords
    top[0] = {
      label: chords.playing ? 'Playing' : 'Play',
      on: chords.playing,
      led: 'play',
      press: () => chords.onPlayingChange(!chords.playing),
    }
    top[1] = { label: 'Hold', on: chords.hold !== null, press: () => chords.onHoldChange(chords.hold === null) }
    top[2] = { label: 'Drift', on: chords.drift, press: () => chords.onDriftChange(!chords.drift) }
    top[3] = { label: 'New', press: () => chords.onGenerate(null) }
    top[4] = { label: 'Another', press: () => chords.onGenerate(chords.target) }
    chordNames(setup, chords.scale).forEach((name, slot) => {
      bottom[slot] = {
        label: name.label,
        on: chords.step === slot,
        led: 'chordOn',
        // The place edits go to carries the mark.
        ...(chords.target === slot ? { ledOff: 'chordUsed' as const, color: brushScreenColor(1) } : {}),
        press: () => chords.onPick(slot),
      }
    })
    bottom[4] = { label: '‹ Chord', press: () => chords.onNudge(-1) }
    bottom[5] = { label: 'Chord ›', press: () => chords.onNudge(1) }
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
    return { title: `Chords · ${chordKeyName(chords.scale)}`, top, bottom, params, ...none }
  }

  /** The key: its root on the buttons in fifths, as Push has it, and its scale on the first encoder. */
  private scaleView(page: AgentHost): View {
    const state = page.state()
    const { scale } = state
    const top = emptyColumns<Soft>()
    const bottom = emptyColumns<Soft>()
    const root = (pitchClass: number): Soft => ({
      label: NOTE_NAMES[pitchClass],
      on: scale.root === pitchClass,
      led: 'root',
      press: () => page.setScale({ ...scale, root: pitchClass }),
    })
    top[0] = {
      label: this.settingsValue.layout === 'in-key' ? 'In key' : 'Chromatic',
      on: this.settingsValue.layout === 'in-key',
      press: () => this.set({ layout: this.settingsValue.layout === 'in-key' ? 'chromatic' : 'in-key' }),
    }
    ROOTS_UP.forEach((pitchClass, i) => {
      top[i + 1] = root(pitchClass)
    })
    bottom[0] = { label: 'Lock keys', on: state.scaleOn, press: () => page.setScaleOn(!state.scaleOn) }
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
    const octaves = Array.from(
      { length: PUSH_OCTAVE_MAX - PUSH_OCTAVE_MIN + 1 },
      (_, i) => PUSH_OCTAVE_MIN + i,
    )
    params[7] = choiceParam(
      'scale:octave',
      'Pad octave',
      octaves,
      () => this.settingsValue.octave - PUSH_OCTAVE_MIN,
      (octave) => `${NOTE_NAMES[scale.root]}${octave}`,
      (octave) => this.set({ octave }),
    )
    return {
      title: `Scale · ${NOTE_NAMES[scale.root]} ${SCALES.find((entry) => entry.id === scale.scale)?.label ?? ''}`,
      top,
      bottom,
      params,
      bank: 0,
      banks: 1,
      setBank: () => undefined,
    }
  }

  // What the device shows ----------------------------------------------------------------

  /**
   * Lights the device as the page stands now and returns what its display
   * should show. Cheap enough to call many times a second: the driver sends
   * only the LEDs that changed.
   */
  render(): PushScreen | null {
    const page = this.host.page()
    if (!page) return null
    const state = page.state()
    const view = this.view(page)
    this.renderPads(page)
    this.renderButtons(page, view)
    const mix = liveControl('reverb.mix')
    this.device.setTouchStripValue((state.controls['reverb.mix'] - mix.min) / (mix.max - mix.min))

    const key = `${NOTE_NAMES[state.scale.root]} ${SCALES.find((entry) => entry.id === state.scale.scale)?.label ?? ''}`
    const transport =
      state.recording.state !== 'idle'
        ? `Recording ${clock(state.playheadSec)}`
        : state.transport === 'playing'
          ? `Playing ${clock(state.playheadSec)}`
          : state.transport === 'paused'
            ? `Paused ${clock(state.playheadSec)}`
            : 'Stopped'
    return {
      title: view.title,
      status: [key, state.latch ? 'Latch' : '', transport].filter(Boolean).join(' · '),
      top: view.top.map((soft) => soft && { label: soft.label, on: soft.on, color: soft.color }),
      bottom: view.bottom.map((soft) => soft && { label: soft.label, on: soft.on, color: soft.color }),
      cells: view.params.map(
        (param, i) =>
          param && {
            label: param.name,
            value: param.text(),
            bar: clamp(param.unit(), 0, 1),
            ...(param.from !== undefined ? { from: param.from } : {}),
            ...(this.touched.has(i) ? { touched: true } : {}),
            ...(view.colors?.[i] ? { color: view.colors[i] } : {}),
          },
      ),
      progress:
        state.transport === 'stopped' && state.playheadSec === 0
          ? null
          : clamp(state.playheadSec / LOOP_LENGTH_SEC, 0, 1),
      ...(view.note ? { note: view.note } : {}),
    }
  }

  private renderPads(page: AgentHost): void {
    const state = page.state()
    const layout = this.layout(page)
    const sounding = new Set<number>([...this.heldPads.values(), ...state.latched])
    const chords = this.settingsValue.pads === 'chords' ? this.host.chords() : null
    const ring = chords ? chordRing(chords.setup.feel) : []
    for (let row = 0; row < 8; row += 1) {
      for (let column = 0; column < 8; column += 1) {
        let led: PushLed | PushLedColor | number = 0
        if (this.settingsValue.pads === 'chords' && row >= 4) {
          if (chords) led = this.chordPad(chords, ring, 7 - row, column)
        } else {
          const pitch = layout[row * 8 + column]
          if (pitch) {
            if (sounding.has(pitch.note)) led = 'sounding'
            else if (pitch.role === 'root') led = 'root'
            else if (pitch.role === 'scale') led = 'key'
          }
        }
        this.device.setPad(row, column, led)
      }
    }
  }

  private chordPad(
    chords: ChordTools,
    ring: readonly number[],
    slot: number,
    column: number,
  ): PushLed | PushLedColor {
    if (column === 7) return chords.hold === slot ? 'warm' : chords.target === slot ? 'on' : 'ready'
    const degree = ring[column]
    if (chords.setup.degrees[slot] === degree) {
      // The place that sounds breathes.
      return chords.playing && chords.step === slot
        ? {
            color: this.device.color('chordOn'),
            to: this.device.color('sounding'),
            animation: 'pulseQuarter',
          }
        : 'chordOn'
    }
    return chords.setup.degrees.includes(degree) ? 'chordUsed' : 'chord'
  }

  private renderButtons(page: AgentHost, view: View): void {
    const state = page.state()
    const settings = this.settingsValue
    const device = this.device
    const { snapshot } = page.arrangement
    const soft = (item: Soft | null): PushLedColor | number =>
      item === null ? 0 : item.on ? (item.led ?? 'on') : (item.ledOff ?? 'ready')
    PUSH_UPPER_BUTTONS.forEach((button, i) => device.setButton(button, soft(view.top[i])))
    PUSH_LOWER_BUTTONS.forEach((button, i) => device.setButton(button, soft(view.bottom[i])))
    const chords = settings.pads === 'chords' ? this.host.chords() : null
    PUSH_SCENE_BUTTONS.forEach((button, i) => {
      device.setButton(
        button,
        chords && i < 4 ? (chords.step === i ? 'chordOn' : chords.target === i ? 'on' : 'ready') : 0,
      )
    })

    const lit = (on: boolean): PushLedColor => (on ? 'on' : 'ready')
    const recording = state.recording.state
    device.setButton('play', state.transport === 'playing' ? 'play' : 'ready')
    device.setButton(
      'record',
      recording === 'recording'
        ? 'record'
        : recording === 'idle'
          ? 'recordReady'
          : { color: device.color('recordReady'), to: device.color('record'), animation: 'blink8th' },
    )
    device.setButton('undo', snapshot.canUndo || snapshot.canRedo ? 'ready' : 0)
    const selected = snapshot.strokes.some((stroke) => stroke.id === state.selectedId)
    device.setButton('delete', selected ? 'ready' : 0)
    device.setButton('duplicate', selected ? 'ready' : 0)
    device.setButton('repeat', lit(state.latch))
    device.setButton('accent', lit(settings.accent))
    device.setButton('stopClip', state.chordsPlaying || state.latched.length > 0 ? 'warm' : 0)
    device.setButton('note', lit(settings.pads === 'notes'))
    device.setButton('session', lit(settings.pads === 'chords'))
    device.setButton('scale', lit(settings.page === 'scale'))
    device.setButton('layout', lit(settings.layout === 'chromatic'))
    device.setButton('octaveUp', settings.octave < PUSH_OCTAVE_MAX ? 'ready' : 0)
    device.setButton('octaveDown', settings.octave > PUSH_OCTAVE_MIN ? 'ready' : 0)
    device.setButton('device', lit(settings.page === 'device'))
    device.setButton('mix', lit(settings.page === 'mix'))
    device.setButton('clip', lit(settings.page === 'chords'))
    device.setButton('master', lit(settings.page === 'device' && state.deviceChannel === 'master'))
    device.setButton('pageLeft', view.bank > 0 ? 'ready' : 0)
    device.setButton('pageRight', view.bank < view.banks - 1 ? 'ready' : 0)
    device.setButton('left', 'ready')
    device.setButton('right', 'ready')
    device.setButton('shift', lit(this.shift))
    const engine = page.engine()
    const mix = engine && state.activeSound ? soundMix(engine, state.activeSound.sampleId) : null
    device.setButton('mute', mix ? (mix.mute ? 'warm' : 'ready') : 0)
    device.setButton('solo', mix ? (mix.solo ? 'solo' : 'ready') : 0)
  }
}
