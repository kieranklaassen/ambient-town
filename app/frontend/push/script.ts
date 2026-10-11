// The Push script: what each pad, button and encoder does in Ambient Town,
// and what the LEDs and the display show. It follows how Push works with
// Live where the app has the same thing (notes in key on the pads, eight
// encoders on the device in view, the two rows of buttons round the display
// as tabs, Capture for what was just played), and gives the rest to what
// this app has instead: the paint field on the pads, the chord grid, the
// painted sounds, markers on the scene buttons, and the performance laid out
// as a session is (the sounds across the pads, the scenes down them).
//
// Every button of the device has a job (`jobs`): what it does as the app
// stands, what its light shows, and the sentence Help says for it. No button
// is left dark for want of something to do; one that has nothing to do right
// now says why on the display when it is pressed.
//
// The script holds no copy of the app's state. Every event is carried out
// through the page's own functions (the ones its buttons and the agent's
// tools call), and `render` reads the page afresh each time, so the device
// shows what the screen shows whoever made the change.

import {
  absoluteEvent,
  PUSH_LOWER_BUTTONS,
  PUSH_SCENE_BUTTONS,
  PUSH_TRACK_ENCODERS,
  PUSH_UPPER_BUTTONS,
  pushButtons,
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
import { chordRing } from '@/audio/chords'
import { liveControl } from '@/audio/live-controls'
import { velocityToGain } from '@/audio/midi'
import { spaceName } from '@/audio/piece-start'
import { clampTapeSpeed } from '@/audio/tape'
import { NOTE_NAMES, SCALES } from '@/audio/play-tools'
import {
  BEATS_PER_BAR,
  BEAT_SEC,
  LOOP_LENGTH_SEC,
  MAX_BARS,
  MAX_BPM,
  MIN_BPM,
  TEMPO_TURN_MS,
  barsLabel,
} from '@/audio/tempo'
import type { ChordTools } from '@/pages/live/chords-panel'
import { DEVICE_CHANNELS, type DeviceChannel } from '@/pages/live/device-strip'
import { historyLine } from '@/pages/live/history-line'
import { markerByNumber, removeMarker } from '@/pages/live/markers'
import { clipEndSec, duplicateClip, isClipLooping, openRow, passLengthSec, rowLimit } from '@/pages/live/timeline-clips'
import {
  DEFAULT_STROKE_ROWS,
  clampRows,
  createSampleRegion,
  snapSec,
  type SampleRegion,
} from '@/pages/live/timeline-model'

import { brushLed, type PushLedColor } from './colors'
import { controlParam, soundMix, toggleSound, type PushParam } from './devices'
import {
  FIELD_COLUMNS,
  FIELD_PAD_ROWS,
  fieldCell,
  fieldColumnAt,
  fieldPadRow,
  spanInColumn,
  strokeStep,
  strokesAtPlayhead,
  strokesUnder,
  type FieldCell,
} from './field'
import {
  DEFAULT_PUSH_SETTINGS,
  PUSH_OCTAVE_MAX,
  PUSH_OCTAVE_MIN,
  PUSH_SCREEN_COLUMNS,
  type PushPage,
  type PushScreen,
  type PushSettings,
} from './model'
import { PushPages, placeText, tempoText, type PushHands, type Soft, type View } from './pages'
import type { PerformLight } from './perform'

export type { PushHands } from './pages'

/** What the script reaches the app through; all are read at every event and every render. */
export interface PushScriptHost {
  /** The page as it is now; null before it has rendered. */
  page(): AgentHost | null
  /** The chord control, as the Chords panel has it. */
  chords(): ChordTools | null
  /**
   * Loading an instrument, a preset or a chain as the person's own hand does
   * (the page's host does those in an agent's name). Left out, the browser on
   * the device lists them and loads none.
   */
  hands?(): PushHands | null
}

export interface PushScriptOptions {
  settings?: PushSettings
  /** The settings changed, from the device or from `set`: store them. */
  onSettingsChange?: (settings: PushSettings) => void
  /** The time in milliseconds, for what is said for a moment and for taps; the clock's when left out. */
  now?: () => number
}

/** The name the pads' notes are held under in the note router, beside `keys` and `midi`. */
export const PUSH_NOTE_SOURCE = 'push'
/** The controller a pedal at each of the two jacks sends: what MIDI Map knows the pedal by. */
export const PUSH_PEDAL_CONTROLLERS = { 1: 64, 2: 69 } as const

/** Encoder steps from one end of a parameter to the other: a turn and a third. */
export const PUSH_STEPS_PER_RANGE = 280
/** With Shift held a parameter moves a tenth as far. */
export const PUSH_FINE_STEPS_PER_RANGE = 2800
/** Encoder steps from one named value to the next. */
export const PUSH_STEPS_PER_CHOICE = 16
/** Encoder steps from one row of a list to the next. */
export const PUSH_STEPS_PER_ROW = 4
/** How long something said on the display stays there. */
export const PUSH_MESSAGE_MS = 2600
/** How long a press that asks to be pressed twice waits for the second. */
export const PUSH_CONFIRM_MS = 4000
/**
 * How long a button that can be held may stay down and still be a tap. Held
 * longer and let go without having been used, it does nothing: a hand that
 * rested on Delete, or looked at the lengths under Fixed Length, changed its mind.
 */
export const PUSH_TAP_MS = 600

/** Taps further apart than this start counting again. */
export const PUSH_TAP_GAP_MS = 2000
/** How far a click of the tape encoder pushes or pulls the tape. */
export const PUSH_TAPE_STEP = 0.01

/** What each button is called on the device, for Help and for an agent reading the device. */
export const PUSH_BUTTON_NAMES: Record<PushButton, string> = {
  tapTempo: 'Tap Tempo',
  metronome: 'Metronome',
  lower1: 'Lower 1',
  lower2: 'Lower 2',
  lower3: 'Lower 3',
  lower4: 'Lower 4',
  lower5: 'Lower 5',
  lower6: 'Lower 6',
  lower7: 'Lower 7',
  lower8: 'Lower 8',
  master: 'Master',
  stopClip: 'Stop Clip',
  setup: 'Setup',
  layout: 'Layout',
  convert: 'Convert',
  scene8: 'Scene 8',
  scene7: 'Scene 7',
  scene6: 'Scene 6',
  scene5: 'Scene 5',
  scene4: 'Scene 4',
  scene3: 'Scene 3',
  scene2: 'Scene 2',
  scene1: 'Scene 1',
  left: 'Left',
  right: 'Right',
  up: 'Up',
  down: 'Down',
  select: 'Select',
  shift: 'Shift',
  note: 'Note',
  session: 'Session',
  addDevice: 'Add Device',
  addTrack: 'Add Track',
  octaveDown: 'Octave down',
  octaveUp: 'Octave up',
  repeat: 'Repeat',
  accent: 'Accent',
  scale: 'Scale',
  user: 'User',
  mute: 'Mute',
  solo: 'Solo',
  pageLeft: 'Page left',
  pageRight: 'Page right',
  play: 'Play',
  record: 'Record',
  new: 'New',
  duplicate: 'Duplicate',
  automate: 'Automate',
  fixedLength: 'Fixed Length',
  upper1: 'Upper 1',
  upper2: 'Upper 2',
  upper3: 'Upper 3',
  upper4: 'Upper 4',
  upper5: 'Upper 5',
  upper6: 'Upper 6',
  upper7: 'Upper 7',
  upper8: 'Upper 8',
  device: 'Device',
  browse: 'Browse',
  mix: 'Mix',
  clip: 'Clip',
  quantize: 'Quantize',
  doubleLoop: 'Double Loop',
  delete: 'Delete',
  undo: 'Undo',
  smallEncoderPress: 'Tempo encoder press',
  add: 'Add',
  hotSwap: 'Swap',
  sessionDisplay: 'Session display',
  capture: 'Capture',
  sets: 'Sets',
  learn: 'Learn',
  save: 'Save',
  lock: 'Lock',
  dpadCentre: 'D-pad centre',
  jogLeft: 'Jog left',
  jogPress: 'Jog press',
  jogRight: 'Jog right',
  volumeMode: 'Volume encoder press',
}

type Light = PushLed | PushLedColor | number

/** What one button does as the app stands, and what its light shows. */
interface Job {
  /** The sentence Help says for it. */
  does: string
  led: Light
  press(): void
  /**
   * A button that is also held while something else is pressed (Delete and a
   * pad): alone, it acts when it is let go without having been used that way.
   */
  hold?: boolean
}

/** One button as an agent reads it. */
export interface PushButtonReading {
  button: PushButton
  name: string
  does: string
  /** Whether its light is on at all. */
  lit: boolean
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

function failure(error: unknown): string {
  return error instanceof Error ? error.message : String(error)
}

/** The pages one goes to and comes back from: the button that showed one shows what was there before it. */
const BACK_PAGES: readonly PushPage[] = ['scale', 'piece', 'browse', 'setup', 'sets', 'export']

export class PushScript {
  private settingsValue: PushSettings
  private shift = false
  /** The buttons that are down and may be used with a pad or another button, and whether each has been. */
  private readonly held = new Map<PushButton, boolean>()
  /** When each held button went down. */
  private readonly heldSince = new Map<PushButton, number>()
  /** Pad (row × 8 + column) to the note its press started, so its release ends that note. */
  private readonly heldPads = new Map<number, number>()
  private readonly touched = new Map<number, PushParam | null>()
  /** One per touch of a parameter: every write of that touch is one undo step. */
  private readonly gestures = new Map<string, number>()
  /** Encoder steps not yet enough for the next named value. */
  private readonly turns = new Map<string, number>()
  private pedalDown = false
  /** The page a press of the same button goes back to. */
  private pageBefore: PushPage = 'device'
  /** The page the display showed when Session made the pads and the display Perform: leaving Perform shows it again. */
  private pageBeforePerform: PushPage = 'device'
  private channelBeforeMaster: DeviceChannel = 'instrument'
  private help = false
  private message: { text: string | (() => string); until: number } | null = null
  private pending: { key: string; until: number } | null = null
  private taps: number[] = []
  /** What the small encoder turns on a Push 3, where its press changes it; a Push 2 has an encoder for each. */
  private smallMode: 'tempo' | 'tape' = 'tempo'
  /** What the volume encoder turns. */
  private volumeMode: 'master' | 'input' = 'master'
  /** The tape is off its own speed because the encoder holds it there. */
  private tapeHeld = false
  private sentBrightness: { led: number | null; display: number | null } = { led: null, display: null }
  private readonly pages: PushPages
  private readonly now: () => number
  private readonly unsubscribe: () => void

  constructor(
    private readonly device: PushDevice,
    private readonly host: PushScriptHost,
    private readonly options: PushScriptOptions = {},
  ) {
    this.settingsValue = options.settings ?? DEFAULT_PUSH_SETTINGS
    this.now = options.now ?? (() => Date.now())
    const script = this
    this.pages = new PushPages({
      get settings() {
        return script.settingsValue
      },
      get shift() {
        return script.shift
      },
      set: (patch) => this.set(patch),
      say: (text) => this.say(text),
      confirm: (key, ask) => this.confirm(key, ask),
      now: () => this.now(),
      chords: () => this.host.chords(),
      hands: () => this.host.hands?.() ?? null,
    })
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
    // A page that is somewhere to go and come back from remembers where from.
    if (next.page !== this.settingsValue.page && !BACK_PAGES.includes(this.settingsValue.page)) {
      this.pageBefore = this.settingsValue.page
    }
    // Perform remembers the page it took over from, whoever brought it: Session, the panel or an agent.
    if (next.page === 'perform' && this.settingsValue.page !== 'perform') {
      this.pageBeforePerform = this.settingsValue.page
    }
    this.settingsValue = next
    this.options.onSettingsChange?.(next)
  }

  /** Lets go of every note and parameter the device holds, and stops listening. */
  dispose(): void {
    this.unsubscribe()
    this.pages.perform.dispose()
    const page = this.host.page()
    if (page) for (const index of [...this.heldPads.keys()]) this.releasePad(page, index)
    this.heldPads.clear()
    // A pedal that was down when the device went holds nothing any more.
    if (page && this.pedalDown) page.noteRouter.pedal(PUSH_NOTE_SOURCE, false)
    this.pedalDown = false
    for (const param of this.touched.values()) param?.release?.()
    this.touched.clear()
    // A tape held off its speed by the encoder goes back to it.
    if (page && this.tapeHeld) page.holdTape(1)
    this.tapeHeld = false
  }

  // What is said --------------------------------------------------------------------

  /**
   * Says something on the display for a moment, in place of the title. A
   * function is read each time the display is drawn: a value that is being
   * turned is written as the page has it then, not as it was at the turn.
   */
  say(text: string | (() => string)): void {
    this.message = { text, until: this.now() + PUSH_MESSAGE_MS }
  }

  /** True on the second press of something that asks to be pressed twice; the first says `ask`. */
  private confirm(key: string, ask: string): boolean {
    const now = this.now()
    if (this.pending?.key === key && now < this.pending.until) {
      this.pending = null
      return true
    }
    this.pending = { key, until: now + PUSH_CONFIRM_MS }
    this.say(ask)
    return false
  }

  // What the hands do -----------------------------------------------------------------

  handle(event: PushEvent): void {
    const page = this.host.page()
    if (!page) return
    // Whatever else is pressed or turned while a button is held, the hold was not a tap of that button:
    // Delete let go after Play was pressed under it deletes nothing.
    const other =
      (event.type === 'button' && event.down && event.button !== 'shift') ||
      (event.type === 'pad' && event.on) ||
      event.type === 'encoder'
    if (other) for (const button of this.held.keys()) this.held.set(button, true)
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
        if (this.settingsValue.pads === 'perform') {
          // With the performance on the pads the strip is its Energy dial: how much of the piece is in.
          this.pages.perform.setEnergy(page, event.value)
          return
        }
        // The strip is the plate's mix: a hand's width from dry to all reverb.
        const spec = liveControl('reverb.mix')
        page.setControl('reverb.mix', spec.min + event.value * (spec.max - spec.min))
        this.say(() => `Reverb ${controlParam(page, 'reverb.mix').text()}`)
        return
      }
      case 'pedal': {
        // A pedal given to a control in MIDI Map, or about to be, is that control and not its job here, as
        // a keyboard's pedal is: Freeze under a foot. The map hears it as the controller its jack sends.
        const source = { kind: 'cc', channel: 1, controller: PUSH_PEDAL_CONTROLLERS[event.pedal] } as const
        if (page.surface.handle(absoluteEvent(source, event.value)).consumed) {
          // A sustain that was down when it became a control's no longer says when it comes up: it lets go now.
          if (event.pedal === 1 && this.pedalDown) {
            this.pedalDown = false
            page.noteRouter.pedal(PUSH_NOTE_SOURCE, false)
          }
          return
        }
        if (event.pedal === 1) {
          // A sustain pedal holds what is played while it is down.
          this.pedalDown = event.value >= 0.5
          page.noteRouter.pedal(PUSH_NOTE_SOURCE, this.pedalDown)
          return
        }
        // The second pedal is Record under a foot, for hands that are on an instrument.
        if (event.value >= 0.5) this.record(page)
        return
      }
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
    const { pads } = this.settingsValue
    if (this.help) {
      this.say(
        pads === 'field'
          ? 'A pad of the field: selects the stroke under it, paints the brush where it is empty, keeps what waits there. With Shift, the playhead goes there'
          : pads === 'perform'
            ? this.pages.perform.padHelp(page, row)
            : pads === 'chords' && row >= 4
              ? 'A pad of the chord grid: puts that chord in that place of the loop. The eighth pad of a row picks the place'
              : 'A pad plays its note on the instrument, in the key of the piece. How hard it is hit is how loud',
      )
      return
    }
    if (pads === 'field') {
      this.fieldPad(page, row, column)
      return
    }
    if (pads === 'perform') {
      const held = this.using('delete') ? 'delete' : this.using('duplicate') ? 'duplicate' : null
      this.pages.perform.pad(page, row, column, { shift: this.shift, held })
      return
    }
    if (pads === 'chords' && row >= 4) {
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

  // The field on the pads -------------------------------------------------------------

  /** Whether a held button is down; asking marks it used, so letting it go does nothing more. */
  private using(button: PushButton): boolean {
    if (!this.held.has(button)) return false
    this.held.set(button, true)
    return true
  }

  /** The sections Keep holds, each with the pads it waits under: where Keep would lay it. */
  private ghosts(page: AgentHost): { startSec: number; durationSec: number; row: number; rows: number }[] {
    const { sections } = page.state().keep
    const strokes = page.arrangement.strokes
    return sections.map((section) => {
      const endSec = Math.min(LOOP_LENGTH_SEC, section.startSec + section.durationSec)
      const row =
        openRow(strokes, section.startSec, endSec, DEFAULT_STROKE_ROWS, rowLimit(DEFAULT_STROKE_ROWS)) ?? 0
      return { startSec: section.startSec, durationSec: section.durationSec, row, rows: DEFAULT_STROKE_ROWS }
    })
  }

  private ghostUnder(page: AgentHost, cell: FieldCell, padRow: number) {
    return (
      this.ghosts(page).find(
        (ghost) =>
          fieldPadRow(ghost.row) === padRow &&
          (spanInColumn(ghost.startSec, ghost.durationSec, cell) ||
            // A section played across the end of the piece goes on from its start.
            spanInColumn(ghost.startSec - LOOP_LENGTH_SEC, ghost.durationSec, cell)),
      ) ?? null
    )
  }

  private fieldPad(page: AgentHost, row: number, column: number): void {
    const state = page.state()
    const { arrangement } = page
    const strokes = arrangement.strokes
    const cell = fieldCell(row, column, LOOP_LENGTH_SEC)
    if (this.shift) {
      // On the beat, where the pad has one. A pad of half a beat (a piece of one bar) can have none:
      // the nearest is the one after it, and the playhead goes to the pad's own start.
      const beat = snapSec(cell.startSec)
      page.seek(beat < cell.endSec - 1e-6 ? beat : cell.startSec)
      return
    }
    const under = strokesUnder(strokes, cell)
    if (under.length > 0) {
      const mine = under.find((stroke) => stroke.id === state.selectedId) ?? under[0]
      if (this.using('delete')) {
        arrangement.commit(
          strokes.filter((stroke) => stroke.id !== mine.id),
          'Delete stroke',
        )
        if (state.selectedId === mine.id) page.select(null)
        return
      }
      if (this.using('duplicate')) {
        const copy = duplicateClip(mine)
        arrangement.commit([...strokes, copy], 'Duplicate stroke')
        page.select(copy.id)
        return
      }
      // A press picks the stroke that fills most of the pad; another goes on to the next one under it.
      const at = under.findIndex((stroke) => stroke.id === state.selectedId)
      // Several strokes can lie under one pad: the display names the one the press picked.
      this.pick(page, under[(at + 1) % under.length])
      return
    }
    if (this.using('delete') || this.using('duplicate')) return
    const ghost = this.ghostUnder(page, cell, row)
    if (ghost) {
      this.keep(page, Math.min(ghost.startSec + ghost.durationSec / 2, Math.max(ghost.startSec, cell.startSec)))
      return
    }
    const brush = state.brush
    if (!brush) {
      this.say('No brush yet: Add lists the sounds to paint with')
      return
    }
    // The brush, a column long, in the rows the pad stands for; on the beat, like a stroke drawn with the grid on.
    const rows = clampRows(state.brushRows)
    // In a piece of one bar a pad is half a beat, and the beat nearest its start can be the one after it:
    // the stroke goes on the beat the pad is in, so it lies under the pad that was pressed.
    const nearest = snapSec(cell.startSec)
    const beatSec = nearest < cell.endSec - 1e-6 ? nearest : nearest - BEAT_SEC
    const startSec = Math.min(beatSec, LOOP_LENGTH_SEC - BEAT_SEC)
    const endSec = Math.min(LOOP_LENGTH_SEC, Math.max(startSec + BEAT_SEC, snapSec(cell.endSec)))
    const sourceDurationSec = state.sampleInfo.get(brush.id)?.durationSec
    const region = createSampleRegion({
      sampleId: brush.id,
      name: brush.name,
      url: brush.url,
      startSec,
      durationSec: endSec - startSec,
      ...(sourceDurationSec === undefined ? {} : { sourceDurationSec }),
      row: Math.min(cell.row, rowLimit(rows)),
      rows,
      fixedLength: true,
    })
    page.ensureSound(brush.id, brush.name, brush.url)
    arrangement.commit([...strokes, region], 'Paint stroke')
    page.select(region.id)
  }

  // Record and Keep -------------------------------------------------------------------

  private record(page: AgentHost): void {
    const failed = (error: unknown) => this.say(failure(error))
    if (page.state().recording.state === 'idle') {
      page
        .startRecording()
        // A refusal is the page's own state: it reads back once the page has drawn again.
        .then(() => page.settle())
        .then(() => {
          // The page makes its host anew at every render: the one this press came with still reads
          // the page as it stood then, before there was a refusal to read.
          const { recording, input } = (this.host.page() ?? page).state()
          const why = recording.error ?? (recording.state === 'idle' ? input.error : null)
          if (why) this.say(why)
        })
        .catch(failed)
    } else void page.stopRecording().catch(failed)
  }

  /** Keep: what was just played becomes strokes on the field. `atSec` keeps the section drawn there. */
  private keep(page: AgentHost, atSec?: number): void {
    page
      .keepPlayed(atSec)
      .then((outcome) => {
        if (!outcome.kept) {
          this.say(outcome.reason)
          return
        }
        const count = outcome.takes.length
        this.say(count === 1 ? `Kept ${outcome.takes[0].name}` : `Kept ${count} sections`)
      })
      .catch((error: unknown) => this.say(failure(error)))
  }

  // Buttons ---------------------------------------------------------------------------

  private button(page: AgentHost, button: PushButton, down: boolean): void {
    if (button === 'shift') {
      this.shift = down
      if (down && this.help) this.say('Shift: held with another button, it gives that button its second job')
      return
    }
    if (!down) {
      const used = this.held.get(button)
      if (used === undefined) return
      const tapped = this.now() - (this.heldSince.get(button) ?? 0) < PUSH_TAP_MS
      this.held.delete(button)
      this.heldSince.delete(button)
      if (!used && tapped) this.jobs(page, this.view(page)).get(button)?.press()
      return
    }
    const job = this.jobs(page, this.view(page)).get(button)
    if (!job) return
    // Help is left the way it was come into: Learn, or Setup with Shift where there is no Learn.
    if (this.help && button !== 'learn' && !(button === 'setup' && this.shift)) {
      this.say(`${PUSH_BUTTON_NAMES[button]}: ${job.does}`)
      return
    }
    if (job.hold) {
      this.held.set(button, false)
      this.heldSince.set(button, this.now())
      return
    }
    job.press()
  }

  /** The page the display shows, with what a held button puts over it. */
  private view(page: AgentHost): View {
    const view = this.pages.view(page)
    return this.held.has('fixedLength') ? this.pages.lengthView(page, view) : view
  }

  /** The page the display shows once the pads stop being Perform: the one from before, where it still shows Perform. */
  private pageLeaving(settings: PushSettings): PushPage {
    return settings.pads === 'perform' && settings.page === 'perform' ? this.pageBeforePerform : settings.page
  }

  /** A light of the performance as the device takes it: a pulse for what is in play, a blink for what waits. */
  private light(light: PerformLight): Light {
    if (!light.motion) return light.color
    const index = (color: PushLedColor | 0) => (color === 0 ? 0 : this.device.color(color))
    return {
      color: index(light.color),
      to: index(light.to ?? 0),
      animation: light.motion === 'pulse' ? 'pulseQuarter' : 'blinkQuarter',
    }
  }

  /** Goes to a page, or back from it when it is the one that shows. */
  private toggle(to: PushPage): void {
    if (this.settingsValue.page !== to) {
      this.set({ page: to })
      return
    }
    // Back to Perform from a look at this page is not Perform taking the display over from it:
    // the page Perform leaves to stays the one from before it.
    const before = this.pageBeforePerform
    this.set({ page: this.pageBefore === to ? 'device' : this.pageBefore })
    this.pageBeforePerform = before
  }

  /** Selects a stroke and names it on the display: from the device, the name is how one knows which it is. */
  private pick(page: AgentHost, stroke: SampleRegion): void {
    page.select(stroke.id)
    this.say(`${stroke.name} · ${placeText(stroke.startSec)} to ${placeText(clipEndSec(stroke))}`)
  }

  private movePlayhead(page: AgentHost, bySec: number): void {
    page.seek(clamp(page.state().playheadSec + bySec, 0, LOOP_LENGTH_SEC))
  }

  private selectedStroke(page: AgentHost): SampleRegion | null {
    const id = page.state().selectedId
    return page.arrangement.strokes.find((stroke) => stroke.id === id) ?? null
  }

  private editSelected(page: AgentHost, label: string, change: (stroke: SampleRegion) => SampleRegion): boolean {
    const stroke = this.selectedStroke(page)
    if (!stroke) return false
    const next = change(stroke)
    if (next === stroke) return false
    page.arrangement.commit(
      page.arrangement.strokes.map((entry) => (entry.id === stroke.id ? next : entry)),
      label,
    )
    return true
  }

  private tap(page: AgentHost): void {
    const now = this.now()
    if (this.taps.length > 0 && now - this.taps[this.taps.length - 1] > PUSH_TAP_GAP_MS) this.taps = []
    this.taps = [...this.taps, now].slice(-5)
    if (this.taps.length < 2) {
      this.say('Tap again, in time')
      return
    }
    const span = this.taps[this.taps.length - 1] - this.taps[0]
    const bpm = clamp(Math.round(60000 / (span / (this.taps.length - 1))), MIN_BPM, MAX_BPM)
    // The taps of one tempo are one undo step, however slowly they come.
    this.say(`Tempo ${tempoText(page.setTempo(bpm, PUSH_TAP_GAP_MS))}`)
  }

  private tape(page: AgentHost, steps: number): void {
    // As far as a hand on the tape can push it, and no further.
    const speed = clampTapeSpeed(Math.round((page.state().tapeSpeed + steps * PUSH_TAPE_STEP) * 100) / 100)
    if (page.holdTape(speed)) this.tapeHeld = speed !== 1
    else this.say('The tape keeps its speed while a take is recorded')
  }

  /** Lets the tape go back to its own speed, where the encoder was holding it off it. */
  private freeTape(page: AgentHost): void {
    if (!this.tapeHeld) return
    this.tapeHeld = false
    page.holdTape(1)
  }

  /** What every button of this device does as the app stands. */
  private jobs(page: AgentHost, view: View): Map<PushButton, Job> {
    const state = page.state()
    const settings = this.settingsValue
    const { arrangement } = page
    const { snapshot } = arrangement
    const { shift, pages } = this
    const jobs = new Map<PushButton, Job>()
    const lit = (on: boolean): PushLedColor => (on ? 'on' : 'ready')
    const selected = this.selectedStroke(page)
    const marker = snapshot.markers.find((entry) => entry.id === state.selectedMarkerId) ?? null
    const listed = view.list ?? null
    const engine = page.engine()
    const mix = engine && state.activeSound ? soundMix(engine, state.activeSound.sampleId) : null
    const recording = state.recording.state
    const chords = settings.pads === 'chords' ? this.host.chords() : null
    const field = settings.pads === 'field'
    const performs = settings.pads === 'perform'

    // The sixteen round the display are the page's own.
    const soft = (item: Soft | null, fallback: string): Job => ({
      does: item === null ? fallback : (item.does ?? item.label),
      led: item === null ? 0 : item.on ? (item.led ?? 'on') : (item.ledOff ?? 'ready'),
      press: () => {
        if (item === null) return
        if (item.remove && this.using('delete')) item.remove()
        else item.press()
      },
    })
    PUSH_UPPER_BUTTONS.forEach((button, i) =>
      jobs.set(button, soft(view.top[i], 'Does what the display writes under it. Nothing on this page')),
    )
    PUSH_LOWER_BUTTONS.forEach((button, i) =>
      jobs.set(button, soft(view.bottom[i], 'Does what the display writes over it. Nothing on this page')),
    )

    // The eight beside the pads: the scenes of the performance beside their rows, the chord loop
    // beside the chord grid, the markers otherwise.
    const scenes = performs ? pages.perform.sceneButtons(page) : null
    PUSH_SCENE_BUTTONS.forEach((button, i) => {
      if (scenes) {
        const scene = scenes[i]
        jobs.set(button, {
          does: scene.does,
          led: this.light(scene.light),
          press: () => {
            const held = this.using('delete') ? 'delete' : this.using('duplicate') ? 'duplicate' : null
            if (held === 'delete') scene.remove?.()
            else if (held === 'duplicate') scene.copy?.()
            else scene.press()
          },
        })
        return
      }
      if (chords && i < 4) {
        jobs.set(button, {
          does: `Sends chord edits to place ${i + 1} of the loop, the row of the grid beside it`,
          led: chords.step === i ? 'chordOn' : chords.target === i ? 'on' : 'ready',
          press: () => chords.onPick(i),
        })
        return
      }
      if (chords) {
        const each: Job[] = [
          {
            does: 'Starts and stops the chord loop',
            led: chords.playing ? 'play' : 'ready',
            press: () => chords.onPlayingChange(!chords.playing),
          },
          {
            does: 'Keeps the loop on the chord edits go to, and lets it run again',
            led: chords.hold !== null ? 'warm' : 'ready',
            press: () => chords.onHoldChange(chords.hold === null),
          },
          {
            does: 'Lets one chord move on by itself each time the loop comes round',
            led: chords.drift ? 'solo' : 'ready',
            press: () => chords.onDriftChange(!chords.drift),
          },
          { does: 'Draws four new chords in the key', led: 'ready', press: () => chords.onGenerate(null) },
        ]
        jobs.set(button, each[i - 4])
        return
      }
      const number = i + 1
      const there = markerByNumber(snapshot.markers, number)
      if (there) {
        const next = markerByNumber(snapshot.markers, number + 1)
        const here = state.playheadSec >= there.sec - 0.02 && (next === null || state.playheadSec < next.sec - 0.02)
        jobs.set(button, {
          does: `Sends the playhead to marker ${number}, at ${placeText(there.sec)}. With Delete held, removes it`,
          led: here ? 'chordOn' : 'chordUsed',
          press: () => {
            if (this.using('delete')) {
              arrangement.setMarkers(removeMarker(snapshot.markers, there.id), 'Remove marker')
              this.say(`Marker ${number} removed`)
            } else page.seek(there.sec)
          },
        })
        return
      }
      jobs.set(
        button,
        number === snapshot.markers.length + 1
          ? {
              does: 'Sets a marker where the playhead is, to come back to with this button',
              led: 'ready',
              press: () => pages.setMarker(page),
            }
          : {
              does: `Marker ${number}: there are ${snapshot.markers.length} so far. The dim button above sets the next`,
              led: 0,
              press: () => this.say(`No marker ${number} yet: the dim scene button sets the next one`),
            },
      )
    })

    // Transport ----------------------------------------------------------------------
    jobs.set('play', {
      does: 'Plays and stops. With Shift, pauses and goes on from where it is',
      led: state.transport === 'playing' ? 'play' : 'ready',
      press: () => {
        // A tape the encoder was holding off its speed starts at its own.
        this.freeTape(page)
        if (shift) page.setTransport(state.transport === 'playing' ? 'paused' : 'playing')
        else page.setTransport(state.transport === 'playing' ? 'stopped' : 'playing')
      },
    })
    jobs.set('record', {
      does: 'Records the live input onto the field from the playhead, and ends the take. With Shift, keeps what was just played',
      led:
        recording === 'recording'
          ? 'record'
          : recording === 'idle'
            ? 'recordReady'
            : { color: this.device.color('recordReady'), to: this.device.color('record'), animation: 'blink8th' },
      press: () => (shift ? this.keep(page) : this.record(page)),
    })
    jobs.set(
      'capture',
      performs
        ? {
            does: 'Keeps what sounds now as a new scene, at the end of the row, and the music is in it from then',
            led: 'ready',
            press: () => pages.perform.capture(page),
          }
        : {
            does: 'Keeps what was just played, though nothing was recording: it becomes strokes on the field',
            led: state.keep.state === 'keeping' ? 'on' : state.keep.heldSec > 0 ? 'on' : 'ready',
            press: () => this.keep(page),
          },
    )
    jobs.set('tapTempo', {
      does: 'Tap it in time and the piece takes that tempo',
      led: this.beatLight(page),
      press: () => this.tap(page),
    })
    jobs.set('metronome', {
      does: 'The beat light: Tap Tempo blinks on every beat while the piece plays, and nothing is heard. With Shift, joins and leaves Link',
      led: lit(settings.beat),
      press: () => {
        if (!shift) {
          this.set({ beat: !settings.beat })
          this.say(settings.beat ? 'Beat light off' : 'Beat light on: Tap Tempo blinks on the beat')
          return
        }
        const { status } = state.link
        if (status === 'absent' || status === 'unavailable') {
          this.say('Link runs in the desktop app')
          return
        }
        void page.setLink({ enabled: status !== 'on' })
        this.say(status === 'on' ? 'Left the Link session' : 'Joined the Link session')
      },
    })
    jobs.set('fixedLength', {
      does: 'Tapped, turns the loop on and off. Held, the upper buttons set how many bars the piece is',
      led: lit(snapshot.loopEnabled),
      hold: true,
      press: () => {
        arrangement.setLoopEnabled(!snapshot.loopEnabled)
        this.say(snapshot.loopEnabled ? 'Loop off: the piece plays once' : 'Loop on')
      },
    })
    jobs.set('doubleLoop', {
      does: 'Doubles the piece, with everything painted again in the second half',
      led: arrangement.bars * 2 <= MAX_BARS ? 'ready' : 0,
      press: () => {
        if (arrangement.duplicateBars()) this.say(`${barsLabel(arrangement.bars)}: the piece twice over`)
        else this.say('The piece is as long as it can be')
      },
    })
    // With the performance on the pads, the scene that waits for its line is the first thing Stop Clip stops.
    const performance = performs ? page.perform.snapshot : null
    const waits = performance?.set.scenes.find((scene) => scene.id === performance.queued) ?? null
    jobs.set('stopClip', {
      does: performs
        ? 'Calls off the scene that waits for its line. With none waiting, stops the chords, lets go of latched notes and stops whatever is being listened to in the browser'
        : 'Stops the chords, lets go of latched notes and stops whatever is being listened to in the browser',
      led:
        waits || state.chordsPlaying || state.latched.length > 0 || state.playingSampleId !== null || state.previewingId !== null
          ? 'warm'
          : 0,
      press: () => {
        if (waits) {
          page.perform.cancel()
          this.say(`${waits.name} called off`)
          return
        }
        const sounding =
          state.chordsPlaying || state.latched.length > 0 || state.playingSampleId !== null || state.previewingId !== null
        page.setChordsPlaying(false)
        page.noteRouter.releaseLatched()
        page.stopSample()
        page.stopPreview()
        if (!sounding) {
          this.say(
            performs
              ? 'No scene waits for its line, and there are no chords, held notes or listening to stop'
              : 'No chords, held notes or listening to stop. Play stops the piece',
          )
        }
      },
    })

    // Editing ------------------------------------------------------------------------
    jobs.set('undo', {
      does: 'Undo. With Shift, redo',
      led: snapshot.canUndo || snapshot.canRedo ? 'ready' : 0,
      press: () => {
        // Away from the screen an undo shows nowhere: the display says what was taken back.
        const label = shift ? arrangement.redoLabel : arrangement.undoLabel
        const done = shift ? arrangement.redo() : arrangement.undo()
        this.say(historyLine(shift ? 'redo' : 'undo', label, done))
      },
    })
    jobs.set('delete', {
      does: performs
        ? 'Held: a scene button deletes its scene, a cue pad takes its cue away, a device button its effect. By itself it does nothing while the pads perform: no stroke is deleted by a slip of the hand'
        : 'Deletes the selected stroke or marker. Held: a pad of the field deletes its stroke, a scene button its marker, a device button its effect',
      led: this.held.has('delete')
        ? 'on'
        : selected || marker || field || performs || snapshot.markers.length > 0
          ? 'ready'
          : 0,
      hold: true,
      press: () => {
        if (performs) {
          // Performing leaves the piece as composed: a hand that lets go of Delete too soon must too.
          this.say('Hold Delete and press a scene button to delete its scene, or a cue pad to take its cue away')
          return
        }
        if (marker) {
          arrangement.setMarkers(removeMarker(snapshot.markers, marker.id), 'Remove marker')
          page.selectMarker(null)
          return
        }
        if (!selected) {
          this.say('Nothing is selected to delete')
          return
        }
        arrangement.commit(
          arrangement.strokes.filter((stroke) => stroke.id !== selected.id),
          'Delete stroke',
        )
        page.select(null)
      },
    })
    jobs.set('duplicate', {
      does: performs
        ? 'Held: a scene button makes a copy of its scene, after it. By itself it does nothing while the pads perform'
        : 'Duplicates the selected stroke, right after itself. Held: a pad of the field duplicates its stroke',
      led: this.held.has('duplicate') ? 'on' : selected || field || performs ? 'ready' : 0,
      hold: true,
      press: () => {
        if (performs) {
          this.say('Hold Duplicate and press a scene button to make a copy of its scene')
          return
        }
        if (!selected) {
          this.say('Select a stroke to duplicate. Double Loop doubles the whole piece')
          return
        }
        const copy = duplicateClip(selected)
        arrangement.commit([...arrangement.strokes, copy], 'Duplicate stroke')
        page.select(copy.id)
      },
    })
    jobs.set('quantize', {
      does: 'Moves the selected stroke onto the beat: its start, and its end where that does not make its sound start over. With Shift, onto the bar',
      led: selected ? 'ready' : 0,
      press: () => {
        if (!selected) {
          this.say('Select a stroke to put on the beat')
          return
        }
        const grid = shift ? BEAT_SEC * BEATS_PER_BAR : BEAT_SEC
        const moved = this.editSelected(page, 'Quantize stroke', (stroke) => {
          const startSec = clamp(snapSec(stroke.startSec, grid), 0, LOOP_LENGTH_SEC - grid)
          let endSec = clamp(snapSec(clipEndSec(stroke), grid), startSec + grid, LOOP_LENGTH_SEC)
          // A take that plays once is not stretched to the beat: it would start over for the sliver
          // past its own end. It keeps its length there, and only its start moves.
          const pass = passLengthSec(stroke)
          if (pass !== null && !isClipLooping(stroke) && endSec - startSec > pass + 1e-6) {
            endSec = Math.min(LOOP_LENGTH_SEC, startSec + Math.min(stroke.durationSec, pass))
          }
          return startSec === stroke.startSec && endSec === clipEndSec(stroke)
            ? stroke
            : { ...stroke, startSec, durationSec: endSec - startSec, fixedLength: true }
        })
        this.say(moved ? `On the ${shift ? 'bar' : 'beat'}` : `Already on the ${shift ? 'bar' : 'beat'}`)
      },
    })
    jobs.set('automate', {
      does: 'The Automate tool on the field on screen, on and off: a level curve drawn into a stroke. With Shift, clears the selected stroke\'s curve',
      led: state.tool === 'automate' ? 'record' : 'ready',
      press: () => {
        if (!shift) {
          page.setTool(state.tool === 'automate' ? 'select' : 'automate')
          return
        }
        const cleared = this.editSelected(page, 'Clear automation', (stroke) =>
          stroke.automation.length === 0 ? stroke : { ...stroke, automation: [] },
        )
        this.say(cleared ? 'Level curve cleared' : 'No level curve on a selected stroke')
      },
    })
    jobs.set('new', {
      does: 'A new piece. Asked twice when this one is not saved. With Shift, another start for this piece',
      led: 'ready',
      press: () => {
        if (!shift) {
          pages.newPiece(page)
          return
        }
        const start = arrangement.anotherStart({ plugins: page.startPlugins() })
        this.say(`Another start: ${spaceName(start)}`)
      },
    })
    jobs.set('save', {
      does: 'Saves the session: in this browser, and over its file or its saved session where it has one',
      led: state.session.unsaved || state.session.current?.edited ? 'on' : 'ready',
      press: () => pages.save(page),
    })
    jobs.set('mute', {
      does: 'Mutes the picked sound: every stroke of it',
      led: mix ? (mix.mute ? 'warm' : 'ready') : 0,
      press: () => {
        if (engine && state.activeSound) toggleSound(engine, state.activeSound.sampleId, 'mute')
        else this.say('Pick a sound first: Mix, then a button under the display')
      },
    })
    jobs.set('solo', {
      does: 'Solos the picked sound: only its strokes are heard',
      led: mix ? (mix.solo ? 'solo' : 'ready') : 0,
      press: () => {
        if (engine && state.activeSound) toggleSound(engine, state.activeSound.sampleId, 'solo')
        else this.say('Pick a sound first: Mix, then a button under the display')
      },
    })

    // The pads -----------------------------------------------------------------------
    jobs.set('note', {
      does: 'The pads play notes in the key. Pressed again, the chord grid takes the top four rows',
      led: lit(settings.pads === 'notes' || settings.pads === 'chords'),
      press: () => {
        if (settings.pads === 'notes') this.set({ pads: 'chords', page: 'chords' })
        else this.set({ pads: 'notes', page: settings.page === 'chords' ? 'device' : this.pageLeaving(settings) })
      },
    })
    jobs.set('session', {
      does: 'The pads become the field: the whole piece across, the room from front (top) to back. Pressed again, Perform: the scenes down the pads, the sounds across, the dials on the encoders. Again, the field',
      led: lit(field || performs),
      press: () => {
        if (performs && settings.page !== 'perform') {
          // The pads are Perform and the display has gone elsewhere: it comes back to them.
          this.set({ page: 'perform' })
          return
        }
        if (performs) {
          this.set({ pads: 'field', page: this.pageLeaving(settings) })
          return
        }
        if (!field) {
          this.set({ pads: 'field' })
          return
        }
        this.set({ pads: 'perform', page: 'perform' })
        // The page's bottom bar follows, as it does for Device and Mix: the perform deck, opened where the bar was folded.
        page.setStripView('perform')
        page.setBarOpen(true)
      },
    })
    jobs.set('scale', {
      does: 'Shows the key on the display: its root on the buttons, its scale on the first encoder',
      led: lit(settings.page === 'scale'),
      press: () => this.toggle('scale'),
    })
    jobs.set('layout', {
      does: 'Switches the note pads between only the notes of the key and every semitone',
      led: lit(settings.layout === 'chromatic'),
      press: () => {
        this.set({ layout: settings.layout === 'in-key' ? 'chromatic' : 'in-key' })
        this.say(settings.layout === 'in-key' ? 'Pads: every semitone' : 'Pads: the notes of the key')
      },
    })
    const nudgeRow = (by: 1 | -1) => () => {
      if (!selected) {
        this.say('Select a stroke to move it nearer or further')
        return
      }
      const moved = this.editSelected(page, 'Move stroke', (stroke) => {
        const row = clamp(stroke.row + by, 0, rowLimit(stroke.rows))
        return row === stroke.row ? stroke : { ...stroke, row }
      })
      if (!moved) this.say(`${selected.name} is at the ${by < 0 ? 'front' : 'back'} of the room`)
    }
    // In key, every octave of pads looks the same: the display says which one it is.
    const octave = (by: number) => {
      const to = clamp(settings.octave + by, PUSH_OCTAVE_MIN, PUSH_OCTAVE_MAX)
      if (to === settings.octave) {
        this.say(by > 0 ? 'The pads are as high as they go' : 'The pads are as low as they go')
        return
      }
      this.set({ octave: to })
      this.say(`Pads from ${NOTE_NAMES[state.scale.root]}${to}`)
    }
    // With the performance on the pads no pad is a note: the two have nothing to move.
    const noNotes = () => this.say('No pad plays a note while the pads perform. Up and Down move the scenes')
    jobs.set('octaveUp', {
      does: field
        ? 'Moves the selected stroke a row nearer the front of the room'
        : performs
          ? 'Nothing while the pads perform: it moves the note pads an octave up when they play notes'
          : 'Moves the note pads an octave up',
      led: field
        ? selected && selected.row > 0
          ? 'ready'
          : 0
        : !performs && settings.octave < PUSH_OCTAVE_MAX
          ? 'ready'
          : 0,
      press: field ? nudgeRow(-1) : performs ? noNotes : () => octave(1),
    })
    jobs.set('octaveDown', {
      does: field
        ? 'Moves the selected stroke a row further back in the room'
        : performs
          ? 'Nothing while the pads perform: it moves the note pads an octave down when they play notes'
          : 'Moves the note pads an octave down',
      led: field
        ? selected && selected.row < rowLimit(selected.rows)
          ? 'ready'
          : 0
        : !performs && settings.octave > PUSH_OCTAVE_MIN
          ? 'ready'
          : 0,
      press: field ? nudgeRow(1) : performs ? noNotes : () => octave(-1),
    })
    jobs.set('repeat', {
      does: 'Latch: a note that is played goes on sounding until it is played again',
      led: lit(state.latch),
      press: () => {
        page.setLatch(!state.latch)
        this.say(state.latch ? 'Latch off' : 'Latch on: a note goes on sounding until it is played again')
      },
    })
    jobs.set('accent', {
      does: 'Every pad plays at full level, however softly it is hit',
      led: lit(settings.accent),
      press: () => {
        this.set({ accent: !settings.accent })
        this.say(settings.accent ? 'Accent off: a pad plays as hard as it is hit' : 'Accent on: every pad plays at full level')
      },
    })
    jobs.set('lock', {
      does: 'Scale lock: every key and pad that is played lands on a note of the key',
      led: lit(state.scaleOn),
      press: () => {
        page.setScaleOn(!state.scaleOn)
        this.say(state.scaleOn ? 'Scale lock off' : 'Scale lock on')
      },
    })

    // The display's pages -------------------------------------------------------------
    jobs.set('device', {
      does: 'Shows the devices of the channel in view: eight parameters on the encoders. Pressed again, the next channel',
      led: lit(settings.page === 'device'),
      press: () => {
        if (settings.page === 'device' && state.stripView === 'chain') {
          // It shows already: on to the next channel, round from the master to the keys.
          const at = DEVICE_CHANNELS.findIndex((channel) => channel.id === state.deviceChannel)
          page.showChannel(DEVICE_CHANNELS[(at + 1) % DEVICE_CHANNELS.length].id)
          return
        }
        // The page's bottom bar follows: the channel as a chain for Device, the mixer for Mix.
        page.setStripView('chain')
        this.set({ page: 'device' })
      },
    })
    jobs.set('mix', {
      does: 'Shows the mixer: the level of each painted sound. Pressed again, their pans, then the channels',
      led: lit(settings.page === 'mix'),
      press: () => {
        if (settings.page === 'mix' && state.stripView === 'mix') {
          pages.nextMix()
          return
        }
        page.setStripView('mix')
        this.set({ page: 'mix' })
      },
    })
    jobs.set('clip', {
      does: 'Shows the selected stroke: where it is, how long, how loud, its fades. Pressed again, the next stroke',
      led: lit(settings.page === 'stroke'),
      press: () => {
        if (settings.page !== 'stroke') {
          this.set({ page: 'stroke' })
          return
        }
        const next = strokeStep(arrangement.strokes, state.selectedId, 1, state.playheadSec)
        if (next && next.id !== state.selectedId) this.pick(page, next)
        else this.say(next ? `${next.name} is the only stroke` : 'Nothing is painted yet')
      },
    })
    jobs.set('master', {
      does: 'Shows the master channel. Pressed again, goes back to the channel before',
      led: lit(settings.page === 'device' && state.deviceChannel === 'master'),
      press: () => {
        // As on Push: Master shows the master, and again goes back to where one was.
        if (state.deviceChannel === 'master' && settings.page === 'device') {
          page.showChannel(this.channelBeforeMaster)
        } else {
          if (state.deviceChannel !== 'master') this.channelBeforeMaster = state.deviceChannel
          page.showChannel('master')
        }
        this.set({ page: 'device' })
      },
    })
    jobs.set('sessionDisplay', {
      does: 'Shows the piece: tempo, length, depth, seed, markers, and the tools of the field',
      led: lit(settings.page === 'piece'),
      press: () => this.toggle('piece'),
    })
    jobs.set('setup', {
      does: 'Shows the live input and the lights of this device. With Shift, Help: a button says what it does',
      led: lit(settings.page === 'setup'),
      press: () => {
        if (shift) this.toggleHelp()
        else this.toggle('setup')
      },
    })
    jobs.set('sets', {
      does: 'Shows the saved sessions: save this one, open another',
      led: lit(settings.page === 'sets'),
      press: () => this.toggle('sets'),
    })
    jobs.set('convert', {
      does: 'Shows the export: the piece as an audio file',
      led: lit(settings.page === 'export'),
      press: () => this.toggle('export'),
    })
    const browsing = settings.page === 'browse'
    jobs.set('browse', {
      does: 'Shows the browser: sounds, presets, chains, instruments, effects',
      led: lit(browsing),
      press: () => (browsing ? this.toggle('browse') : pages.browse()),
    })
    jobs.set('addTrack', {
      does: 'Lists the sounds to paint with: a sound on the field is a track of its own. Pressed again, goes back',
      led: lit(browsing && pages.browseKind === 'sounds'),
      press: () => (browsing && pages.browseKind === 'sounds' ? this.toggle('browse') : pages.browse('sounds')),
    })
    jobs.set('addDevice', {
      does: 'Lists the effects, to add one to the channel in view. Pressed again, goes back',
      led: lit(browsing && pages.browseKind === 'effects'),
      press: () => (browsing && pages.browseKind === 'effects' ? this.toggle('browse') : pages.browse('effects')),
    })
    jobs.set('add', {
      does: 'Lists what can be added: effects for the channel while a device shows, sounds to paint with otherwise. With Shift, presets for the keys',
      led: lit(browsing && pages.browseKind !== 'device'),
      press: () => {
        if (browsing && !shift) this.toggle('browse')
        else pages.browse(shift ? 'presets' : settings.page === 'device' ? 'effects' : 'sounds')
      },
    })
    jobs.set('hotSwap', {
      does: 'Lists the presets of the device the encoders are on, to swap its sound',
      led: lit(browsing && pages.browseKind === 'device'),
      press: () => (browsing && pages.browseKind === 'device' ? this.toggle('browse') : pages.browse('device')),
    })
    jobs.set('user', {
      does: 'MIDI Map mode on screen, on and off: click a control, move a controller. With Shift, Key Map',
      led: lit(state.map.mode !== null),
      press: () => {
        const want = shift ? 'key' : 'midi'
        page.setMapMode(state.map.mode === want ? null : want)
        this.say(state.map.mode === want ? 'Map mode off' : `${shift ? 'Key' : 'MIDI'} Map: pick a control on screen`)
      },
    })
    jobs.set('learn', {
      does: 'Help: press any button and the display says what it does. Learn again leaves',
      led: lit(this.help),
      press: () => this.toggleHelp(),
    })
    const sounds = settings.page === 'perform'
    jobs.set('pageLeft', {
      does: listed
        ? 'The eight rows before. With Shift, the group before: the pack, the kind'
        : sounds
          ? 'The eight sounds before: the columns of the pads, and the buttons under the display'
          : 'The eight parameters before; after the first eight, the device before in the chain',
      led: (listed ? listed.cursor > 0 : view.bank > 0 || view.neighbour?.(-1)) ? 'ready' : 0,
      press: () => this.turnPage(view, -1),
    })
    jobs.set('pageRight', {
      does: listed
        ? 'The next eight rows. With Shift, the next group: the pack, the kind'
        : sounds
          ? 'The next eight sounds: the columns of the pads, and the buttons under the display'
          : 'The next eight parameters; after the last eight, the next device in the chain',
      led: (listed ? listed.cursor < listed.count - 1 : view.bank < view.banks - 1 || view.neighbour?.(1)) ? 'ready' : 0,
      press: () => this.turnPage(view, 1),
    })

    // Getting about ---------------------------------------------------------------------
    const bar = BEAT_SEC * BEATS_PER_BAR
    const arrow = (by: 1 | -1): Job =>
      listed
        ? {
            does: by < 0 ? 'The row before in the list' : 'The next row in the list',
            led: 'ready',
            press: () => listed.move(this.rowFrom(listed, by)),
          }
        : {
            does: `Moves the playhead a bar ${by < 0 ? 'back' : 'on'}. With Shift, a beat`,
            led: 'ready',
            press: () => this.movePlayhead(page, by * (shift ? BEAT_SEC : bar)),
          }
    jobs.set('left', arrow(-1))
    jobs.set('right', arrow(1))
    const upDown = (by: 1 | -1): Job =>
      listed
        ? {
            does: by < 0 ? 'Eight rows back in the list' : 'Eight rows on in the list',
            led: 'ready',
            press: () => listed.move(this.rowFrom(listed, by * PUSH_SCREEN_COLUMNS)),
          }
        : performs
          ? {
              does:
                by < 0
                  ? 'Shows the scenes before on the pads, a row at a time. With Shift, seven'
                  : 'Shows the scenes after on the pads, a row at a time. With Shift, seven',
              led: pages.perform.moreScenes(page, by) ? 'ready' : 0,
              press: () => pages.perform.scrollScenes(page, by),
            }
          : {
              does: by < 0 ? 'Selects the stroke before on the field' : 'Selects the next stroke on the field',
              led: arrangement.strokes.length > 0 ? 'ready' : 0,
              press: () => {
                const next = strokeStep(arrangement.strokes, state.selectedId, by, state.playheadSec)
                if (next) this.pick(page, next)
                else this.say('Nothing is painted yet')
              },
            }
    jobs.set('up', upDown(-1))
    jobs.set('down', upDown(1))
    const underPlayhead = () => strokesAtPlayhead(arrangement.strokes, state.playheadSec)
    jobs.set('dpadCentre', {
      does: listed
        ? 'Does what the list is for with the picked row: lay it, load it, add it, open it'
        : 'Sends the playhead to the start of the selected stroke. With none selected, selects the one under the playhead',
      led: listed ? 'on' : selected || arrangement.strokes.length > 0 ? 'ready' : 0,
      press: () => {
        if (listed) {
          listed.enter()
          return
        }
        if (selected) {
          page.seek(selected.startSec)
          return
        }
        const under = underPlayhead()
        if (under.length > 0) this.pick(page, under[0])
        else this.say('No stroke under the playhead')
      },
    })
    jobs.set('select', {
      does: 'Selects the stroke under the playhead; again, the next one there. With Shift, lets go of the selection',
      led: selected ? 'on' : arrangement.strokes.length > 0 ? 'ready' : 0,
      press: () => {
        if (shift) {
          page.select(null)
          page.selectMarker(null)
          return
        }
        const under = underPlayhead()
        if (under.length === 0) {
          this.say('No stroke under the playhead')
          return
        }
        const at = under.findIndex((stroke) => stroke.id === state.selectedId)
        const next = under[(at + 1) % under.length]
        if (next.id === state.selectedId) this.say(`${next.name} is the only stroke under the playhead`)
        else this.pick(page, next)
      },
    })
    jobs.set('jogPress', {
      does: listed
        ? 'Does what the list is for with the picked row: lay it, load it, add it, open it'
        : performs
          ? 'Goes to the scene the wheel stands on: a turn of the wheel walks the scenes, and the display says which'
          : 'Sets a marker where the playhead is, or takes away the one it stands on',
      led: 'ready',
      press: () => (listed ? listed.enter() : performs ? pages.perform.enter(page) : pages.toggleMarker(page)),
    })
    const jog = (by: 1 | -1): Job => ({
      does: listed
        ? by < 0
          ? 'The list before: the tab, the kind'
          : 'The next list: the tab, the kind'
        : performs
          ? by < 0
            ? 'Goes to the scene before the one in play'
            : 'Goes to the scene after the one in play'
          : by < 0
            ? 'Sends the playhead to the marker before it, or the start'
            : 'Sends the playhead to the next marker',
      led: 'ready',
      press: () => (listed ? listed.tab(by) : performs ? pages.perform.step(page, by) : pages.stepMarker(page, by)),
    })
    jobs.set('jogLeft', jog(-1))
    jobs.set('jogRight', jog(1))
    jobs.set('smallEncoderPress', {
      does: 'Switches the small encoder between the tempo and the tape: pushed or pulled while it is held, back at its own speed when let go',
      led: lit(this.smallMode === 'tape'),
      press: () => {
        this.smallMode = this.smallMode === 'tempo' ? 'tape' : 'tempo'
        if (this.smallMode === 'tempo') this.freeTape(page)
        this.say(this.smallMode === 'tempo' ? 'The small encoder turns the tempo' : 'The small encoder pushes and pulls the tape')
      },
    })
    jobs.set('volumeMode', {
      does: 'Switches the volume encoder between the master and the level of the live input',
      led: lit(this.volumeMode === 'input'),
      press: () => {
        this.volumeMode = this.volumeMode === 'master' ? 'input' : 'master'
        this.say(this.volumeMode === 'master' ? 'The volume encoder turns the master' : 'The volume encoder turns the live input')
      },
    })
    jobs.set('shift', {
      does: 'Held with another button, it gives that button its second job',
      led: lit(shift),
      press: () => undefined,
    })
    return jobs
  }

  /** The row `by` on from the cursor; with the cursor on none, the first. */
  private rowFrom(list: NonNullable<View['list']>, by: number): number {
    if (list.cursor < 0) return 0
    return clamp(list.cursor + by, 0, Math.max(0, list.count - 1))
  }

  private toggleHelp(): void {
    this.help = !this.help
    this.message = null
    if (!this.help) this.say('Help off')
  }

  private turnPage(view: View, by: 1 | -1): void {
    const list = view.list
    if (list?.group && this.shift) {
      const to = list.group(Math.max(0, list.cursor), by)
      if (to >= 0) list.move(to)
      return
    }
    if (list) {
      // A list turns a page by taking the cursor with it.
      const to = list.count === 0 ? -1 : clamp(Math.max(0, list.cursor) + by * PUSH_SCREEN_COLUMNS, 0, list.count - 1)
      if (to >= 0 && to !== list.cursor) list.move(to)
      else this.say(list.count === 0 ? 'Nothing is listed here' : by < 0 ? 'The top of the list' : 'The end of the list')
      return
    }
    const bank = clamp(view.bank + by, 0, view.banks - 1)
    if (bank !== view.bank) {
      view.setBank(bank)
      return
    }
    // Past the last eight of a device is the device beside it.
    const beside = view.neighbour?.(by)
    if (beside) beside()
    else this.say(by < 0 ? 'Nothing before these' : 'Nothing after these')
  }

  /** Tap Tempo's light: with the beat light on, a blink on every beat while it plays, the bar's first the brightest. */
  private beatLight(page: AgentHost): Light {
    const state = page.state()
    if (!this.settingsValue.beat || state.transport !== 'playing') return 'ready'
    const beat = state.playheadSec / BEAT_SEC
    const within = beat - Math.floor(beat)
    if (within > 0.3) return 0
    return Math.floor(beat) % BEATS_PER_BAR === 0 ? 'on' : 'key'
  }

  // Encoders --------------------------------------------------------------------------

  private encoder(page: AgentHost, encoder: PushEncoder, steps: number): void {
    switch (encoder) {
      case 'master': {
        // This encoder is on no page of the display: the display says what it came to.
        const param = controlParam(page, this.volumeMode === 'master' ? 'master.gain' : 'input.level')
        this.turn(param, steps)
        this.say(() => `${this.volumeMode === 'master' ? 'Master' : 'Live input'} ${param.text()}`)
        return
      }
      case 'swing':
        this.tape(page, steps)
        return
      case 'tempo':
        if (this.smallMode === 'tape') this.tape(page, steps)
        else {
          const bpm = clamp(Math.round(page.arrangement.bpm) + steps, MIN_BPM, MAX_BPM)
          this.say(`Tempo ${tempoText(page.setTempo(bpm, TEMPO_TURN_MS))}`)
        }
        return
      case 'jog': {
        const list = this.view(page).list
        if (list) this.walk(list, 'jog', steps, 1)
        // With the performance on the pads the wheel walks its scenes.
        else if (this.settingsValue.pads === 'perform') this.pages.perform.walk(page, steps)
        else this.movePlayhead(page, steps * (this.shift ? BEAT_SEC / 4 : BEAT_SEC))
        return
      }
      default:
        break
    }
    const column = (PUSH_TRACK_ENCODERS as readonly PushEncoder[]).indexOf(encoder)
    if (column < 0) return
    const view = this.view(page)
    if (view.list) {
      // On a list any of the eight walks it, as the wheel does.
      this.walk(view.list, 'list', steps, PUSH_STEPS_PER_ROW)
      return
    }
    // A held encoder keeps the parameter it was touched on, though the display has moved on.
    const held = this.touched.get(column)
    // Where the display still has that parameter, it is turned as the page stands now: the one kept
    // from the touch reads the page as it stood then, and a choice would step from there every time.
    const param = (held ? view.params.find((entry) => entry?.key === held.key) : null) ?? held ?? view.params[column]
    if (param) this.turn(param, steps)
  }

  private walk(list: NonNullable<View['list']>, key: string, steps: number, per: number): void {
    if (list.count === 0) return
    const total = (this.turns.get(key) ?? 0) + steps
    const whole = Math.trunc(total / per)
    this.turns.set(key, total - whole * per)
    if (whole === 0) return
    const to = clamp(Math.max(-1, list.cursor) + whole, 0, list.count - 1)
    if (to !== list.cursor) list.move(to)
  }

  private turn(param: PushParam, steps: number): void {
    const gesture = `push:${param.key}#${this.gestures.get(param.key) ?? 0}`
    if (param.steps !== undefined) {
      const per = param.detents ?? PUSH_STEPS_PER_CHOICE
      const total = (this.turns.get(param.key) ?? 0) + steps
      const whole = Math.trunc(total / per)
      this.turns.set(param.key, total - whole * per)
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
    // A hand off the tape encoder lets the tape go back to its own speed.
    if (control === 'swing' || (control === 'tempo' && this.smallMode === 'tape')) {
      if (!touched) this.freeTape(page)
      return
    }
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

  // What the device shows ----------------------------------------------------------------

  /** Every button of this device: what it is called, what it does as the app stands, and whether it is lit. */
  describe(): PushButtonReading[] {
    const page = this.host.page()
    if (!page) return []
    const jobs = this.jobs(page, this.view(page))
    return [...pushButtons(this.device.model).keys()].map((button) => {
      const job = jobs.get(button)
      return {
        button,
        name: PUSH_BUTTON_NAMES[button],
        does: job?.does ?? '',
        lit: job !== undefined && job.led !== 0,
      }
    })
  }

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
    const jobs = this.jobs(page, view)
    for (const button of pushButtons(this.device.model).keys()) {
      this.device.setButton(button, jobs.get(button)?.led ?? 0)
    }
    if (this.settingsValue.pads === 'perform') {
      // The strip is the Energy dial there: its lights are a bar from the foot to where the dial stands.
      this.device.setTouchStripValue(this.pages.perform.energy(page))
    } else {
      const mix = liveControl('reverb.mix')
      this.device.setTouchStripValue((state.controls['reverb.mix'] - mix.min) / (mix.max - mix.min))
    }
    const { ledBrightness, displayBrightness } = this.settingsValue
    if (ledBrightness !== this.sentBrightness.led) {
      // The device counts its lights from 0 to 127 and its display from 0 to 255; the setting is a share of that.
      if (ledBrightness !== null) this.device.setLedBrightness(Math.round(ledBrightness * 127))
      this.sentBrightness.led = ledBrightness
    }
    if (displayBrightness !== this.sentBrightness.display) {
      if (displayBrightness !== null) this.device.setDisplayBrightness(Math.round(displayBrightness * 255))
      this.sentBrightness.display = displayBrightness
    }

    const now = this.now()
    if (this.message && now >= this.message.until) this.message = null
    const said = this.message?.text
    const message =
      (typeof said === 'function' ? said() : said) ??
      (this.help
        ? `Help: press a button and this line says what it does. ${
            // A Push 2 has no Learn button: Help is come into and left with Shift and Setup there.
            pushButtons(this.device.model).has('learn') ? 'Learn' : 'Shift and Setup'
          } leaves Help`
        : undefined)
    const key = `${NOTE_NAMES[state.scale.root]} ${SCALES.find((entry) => entry.id === state.scale.scale)?.label ?? ''}`
    const transport =
      state.recording.state !== 'idle'
        ? `Recording ${clock(state.playheadSec)}`
        : state.transport === 'playing'
          ? `Playing ${clock(state.playheadSec)}`
          : state.transport === 'paused'
            ? `Paused ${clock(state.playheadSec)}`
            : 'Stopped'
    const tape = state.tapeSpeed !== 1 ? `Tape × ${state.tapeSpeed.toFixed(2)}` : ''
    const cells =
      view.cells ??
      view.params.map(
        (param, i) =>
          param && {
            label: param.name,
            value: param.text(),
            bar: clamp(param.unit(), 0, 1),
            ...(param.from !== undefined ? { from: param.from } : {}),
            ...(this.touched.has(i) ? { touched: true } : {}),
            ...(view.colors?.[i] ? { color: view.colors[i] } : {}),
          },
      )
    return {
      title: view.title,
      status: [key, tempoText(page.arrangement.bpm), state.latch ? 'Latch' : '', tape, transport]
        .filter(Boolean)
        .join(' · '),
      top: view.top.map((soft) => soft && { label: soft.label, on: soft.on, color: soft.color }),
      bottom: view.bottom.map((soft) => soft && { label: soft.label, on: soft.on, color: soft.color }),
      cells,
      progress:
        state.transport === 'stopped' && state.playheadSec === 0
          ? null
          : clamp(state.playheadSec / LOOP_LENGTH_SEC, 0, 1),
      ...(view.note ? { note: view.note } : {}),
      ...(message ? { message } : {}),
    }
  }

  private renderPads(page: AgentHost): void {
    if (this.settingsValue.pads === 'field') {
      this.renderField(page)
      return
    }
    if (this.settingsValue.pads === 'perform') {
      this.renderPerform(page)
      return
    }
    const state = page.state()
    const layout = this.layout(page)
    const sounding = new Set<number>([...this.heldPads.values(), ...state.latched])
    const chords = this.settingsValue.pads === 'chords' ? this.host.chords() : null
    const ring = chords ? chordRing(chords.setup.feel) : []
    for (let row = 0; row < 8; row += 1) {
      for (let column = 0; column < 8; column += 1) {
        let led: Light = 0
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

  /** The piece on the pads: each stroke in its sound's colour, what waits to be kept, and where the playhead is. */
  private renderField(page: AgentHost): void {
    const state = page.state()
    const strokes = page.arrangement.strokes
    const playing = state.transport === 'playing'
    const shown = playing || state.playheadSec > 0
    const at = fieldColumnAt(state.playheadSec, LOOP_LENGTH_SEC)
    const recording = state.recording.state !== 'idle'
    const ghosts = this.ghosts(page)
    for (let row = 0; row < FIELD_PAD_ROWS; row += 1) {
      for (let column = 0; column < FIELD_COLUMNS; column += 1) {
        const cell = fieldCell(row, column, LOOP_LENGTH_SEC)
        const under = strokesUnder(strokes, cell)
        let led: Light = 0
        if (under.length > 0) {
          const selected = under.find((stroke) => stroke.id === state.selectedId)
          const top = selected ?? under[0]
          const colour = state.brushColours.get(top.sampleId) ?? 1
          if (selected) {
            // The selected stroke breathes between its colour and white, as a selected clip does on Push.
            led = {
              color: this.device.color(brushLed(colour)),
              to: this.device.color('sounding'),
              animation: 'pulseQuarter',
            }
          } else if (top.muted) led = brushLed(colour, true)
          else if (playing && column === at && state.playheadSec < clipEndSec(top) && state.playheadSec >= top.startSec) {
            // What sounds now is white while the playhead is on it.
            led = 'sounding'
          } else led = brushLed(colour)
        } else if (
          ghosts.some(
            (ghost) =>
              fieldPadRow(ghost.row) === row &&
              (spanInColumn(ghost.startSec, ghost.durationSec, cell) ||
                spanInColumn(ghost.startSec - LOOP_LENGTH_SEC, ghost.durationSec, cell)),
          )
        ) {
          led = 'ghost'
        } else if (shown && column === at) led = recording ? 'cursorRecord' : 'cursor'
        this.device.setPad(row, column, led)
      }
    }
  }

  /** The performance on the pads: what each scene does with each sound, and the cues along the near row. */
  private renderPerform(page: AgentHost): void {
    const lights = this.pages.perform.pads(page)
    for (let row = 0; row < 8; row += 1) {
      for (let column = 0; column < 8; column += 1) {
        this.device.setPad(row, column, this.light(lights[row * 8 + column]))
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
}
