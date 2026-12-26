// The note maker in front of the instrument (docs/note-makers.md): what the
// keys, the chords, MIDI and a sung note play goes into it, and what it
// writes is what the instrument plays. The rules are live-mix's
// (`NOTE_MAKERS`); this is how the app holds one: what of it the piece
// keeps, the same rule under a hand and in a bounce, and which instrument
// plays which of its voices. Pure: no React, no AudioContext.

import {
  MakerPlayer,
  describeMaker,
  isPatchMaker,
  makePhrase,
  makerParams,
  type JsonObject,
  type JsonValue,
  type FingerAxis,
  type MadeEvent,
  type MakerKey,
  type MakerTimer,
  type NoteMaker,
  type NoteMakerDescriptor,
  type PatchDevice,
  type PatchMaker,
} from '@kieranklaassen/live-mix'
import { type KeyTuning, tuneKey } from '@kieranklaassen/live-mix/dsp'

import { INSTRUMENT_KEY_GAIN } from './key-gain'
import { midiToFrequency } from './midi'
import { hzToMidi } from './pitch'
import { SCALES, TUNED_NOTE_BASE, type ScaleLock } from './play-tools'

/** The maker a piece or a preset keeps; null for none, and for anything that is not one. */
export function makerFrom(value: unknown): PatchMaker | null {
  if (!isPatchMaker(value)) return null
  const { key: _key, ...kept } = value
  return kept
}

/** The entry as the piece keeps it: the parts of it that say something, and never a key. */
export function makerEntry(maker: PatchMaker | null): JsonObject | null {
  if (!maker) return null
  const { makerId, preset, params, parts, bypass } = maker
  return {
    makerId,
    ...(preset === undefined ? {} : { preset }),
    ...(params && Object.keys(params).length > 0 ? { params: { ...params } } : {}),
    ...(parts && Object.keys(parts).length > 0 ? { parts: partsEntry(parts) } : {}),
    ...(bypass ? { bypass: true } : {}),
  }
}

function partsEntry(parts: Readonly<Record<string, PatchDevice>>): JsonObject {
  return Object.fromEntries(
    Object.entries(parts).map(([part, device]): [string, JsonValue] => [
      part,
      {
        deviceId: device.deviceId,
        ...(device.preset === undefined ? {} : { preset: device.preset }),
        ...(device.params ? { params: { ...device.params } } : {}),
        ...(device.bypass ? { bypass: true } : {}),
      },
    ]),
  )
}

/** The key a maker counts its steps in, in a piece: the piece's own key and scale. */
export function makerKeyOf(key: ScaleLock): MakerKey {
  return { root: key.root, steps: SCALES.find((scale) => scale.id === key.scale)?.steps ?? SCALES[0].steps }
}

/** Two makers that are set exactly alike. */
export function sameMaker(a: PatchMaker | null, b: PatchMaker | null): boolean {
  return inOrder(makerEntry(a)) === inOrder(makerEntry(b))
}

/** An entry as text, whichever order its words are in: a piece keeps them in an order of its own. */
function inOrder(value: JsonValue): string {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) return JSON.stringify(value)
  return `{${Object.keys(value)
    .sort()
    .map((name) => `${name}:${inOrder((value as JsonObject)[name] ?? null)}`)
    .join(',')}}`
}

/**
 * The maker under a preset of its own: the settings that came over the last
 * one are forgotten, and which instruments play its voices stay.
 */
export function makerOnPreset(maker: PatchMaker, preset: string): PatchMaker {
  const { params: _params, ...rest } = maker
  return { ...rest, preset }
}

/** The maker with one control at a value. A value the control already had, set by hand or not, is kept off the list. */
export function makerWithParam(maker: PatchMaker, name: string, value: number): PatchMaker {
  const descriptor = describeMaker(maker.makerId)
  const { [name]: _before, ...others } = maker.params ?? {}
  const plain = descriptor ? makerParams(descriptor, { preset: maker.preset, params: others })[name] : undefined
  const params = plain === value ? others : { ...others, [name]: value }
  return { ...maker, params }
}

/** The maker with a voice on an instrument of its own, or back on the main one. */
export function makerWithPart(maker: PatchMaker, part: string, device: PatchDevice | null): PatchMaker {
  const { [part]: _before, ...others } = maker.parts ?? {}
  return { ...maker, parts: device ? { ...others, [part]: device } : others }
}

/** Every parameter of the maker, its preset and its own values over the defaults; none for one this build does not know. */
export function makerValues(maker: PatchMaker): Record<string, number> {
  const descriptor = describeMaker(maker.makerId)
  return descriptor ? makerParams(descriptor, maker) : {}
}

/**
 * A level as the makers count it: every instrument but the sine core is
 * played at `INSTRUMENT_KEY_GAIN`, and the sine is softer by a factor, so a
 * rule that reads how loud a key was reads the same loudness on both.
 */
export function makerLevelScale(keyGain: number): number {
  return INSTRUMENT_KEY_GAIN / keyGain
}

/** What a written note is called to its instrument: past every key and every name a note between two keys has. */
export const MADE_NOTE_BASE = 100_000

/** Where a maker's notes go: to the instrument (no part), or to a part's own. */
export interface MadeNoteOut {
  noteOn(noteId: number, frequency: number, gain: number, part?: string): void
  noteOff(noteId: number, part?: string): void
  noteFinger?(noteId: number, axis: FingerAxis, value: number): void
}

/** The notes of one instrument, with a maker in front of it. Handed the same notes in the same order, a player writes the same ones. */
export interface KeysMakerOptions {
  /** The audio clock, in seconds. */
  now: () => number
  out: MadeNoteOut
  /** What the keys are tuned against now, for the notes a maker wrote. */
  tuning: () => KeyTuning
  /** How much louder a note is counted than the instrument is played (`makerLevelScale`). */
  scale: () => number
  timer?: MakerTimer
}

interface Press {
  note: number
  frequency: number
  gain: number
  /** Straight to the instrument, or into the maker. */
  route: 'straight' | 'maker'
}

/**
 * The notes of the keys on their way to the instrument. With no maker, with
 * one that is switched off or unknown to this build, and on a kit, they go
 * straight through, exactly as they came. With one, they go in as keys and
 * what comes out is what it writes. A change of maker under held keys lets go
 * of what sounds and takes the keys up again in the new one.
 */
export class KeysMaker {
  private maker: PatchMaker | null = null
  private parts: readonly string[] = []
  private player: MakerPlayer | null = null
  private params: Record<string, number> = {}
  /** What is down, by the id it came under. */
  private readonly pressed = new Map<number, Press>()

  constructor(private readonly options: KeysMakerOptions) {}

  /** The maker whose notes are written now, null where the notes go straight through. */
  get playing(): NoteMakerDescriptor | null {
    return this.player ? this.player.maker.descriptor : null
  }

  /** What is set, as `set` was told it. */
  get setting(): PatchMaker | null {
    return this.maker
  }

  /**
   * The maker, the key it counts in, and the parts whose own instrument is
   * loaded (a part whose instrument is not plays the main one). `off` is a
   * kit or a piece with nothing that can play: the notes go straight.
   */
  set(maker: PatchMaker | null, key: MakerKey, parts: readonly string[], off = false): void {
    const wanted = off || maker?.bypass ? null : maker
    const descriptor = wanted ? describeMaker(wanted.makerId) : undefined
    const same =
      this.player !== null &&
      descriptor !== undefined &&
      descriptor === this.player.maker.descriptor &&
      String([...parts].sort()) === String([...this.parts].sort())
    this.maker = maker
    if (same && wanted && this.player) {
      const params = makerValues(wanted)
      for (const [name, value] of Object.entries(params)) {
        if (this.params[name] !== value) this.player.setParam(name, value)
      }
      this.params = params
      this.player.setKey(key)
      return
    }
    if (this.player === null && descriptor === undefined) {
      this.parts = [...parts]
      return
    }
    this.change(() => {
      this.parts = [...parts]
      this.player = null
      this.params = {}
      if (!descriptor || !wanted) return
      this.params = makerValues(wanted)
      const maker: NoteMaker = descriptor.create({ params: this.params, key, parts: this.parts })
      this.player = new MakerPlayer(maker, {
        now: this.options.now,
        note: (event) => this.wrote(event),
        ...(this.options.timer ? { timer: this.options.timer } : {}),
      })
    })
  }

  /**
   * A key, under the id it came with and at the pitch it was tuned to. The
   * id of a key is its note; one of a note between two keys is a name no key
   * has (`TUNED_NOTE_BASE`), so its pitch is read off the frequency. A
   * finger's own voice is named past every key too, and brings the `key` it
   * was struck at.
   */
  noteOn(noteId: number, frequency: number, gain: number, key?: number): void {
    if (this.pressed.has(noteId)) this.noteOff(noteId)
    const note = key ?? (noteId < TUNED_NOTE_BASE ? noteId : hzToMidi(frequency))
    const press: Press = { note, frequency, gain, route: this.player ? 'maker' : 'straight' }
    this.pressed.set(noteId, press)
    this.begin(noteId, press)
  }

  noteOff(noteId: number): void {
    const press = this.pressed.get(noteId)
    if (!press) {
      // Nothing is known of it: with no maker in between, that is the instrument's to say.
      if (!this.player) this.options.out.noteOff(noteId)
      return
    }
    this.pressed.delete(noteId)
    this.finish(noteId, press)
  }

  /** A finger moves a note that went straight to the instrument. What a maker writes has no finger on it: its notes are not the hand's. */
  noteFinger(noteId: number, axis: FingerAxis, value: number): void {
    if (this.pressed.get(noteId)?.route === 'straight') this.options.out.noteFinger?.(noteId, axis, value)
  }

  /** The instrument let go of everything it held (it was swapped): what was down is forgotten, and nothing the maker wrote goes on. */
  forget(): void {
    this.pressed.clear()
    this.player?.silence()
  }

  /** Let go of everything and stop. */
  dispose(): void {
    this.player?.dispose()
    this.player = null
    this.pressed.clear()
  }

  private begin(noteId: number, press: Press): void {
    if (press.route === 'maker' && this.player) {
      const level = Math.min(1, Math.max(0, press.gain * this.options.scale()))
      this.player.noteOn(noteId, press.note, level)
    } else {
      this.options.out.noteOn(noteId, press.frequency, press.gain)
    }
  }

  private finish(noteId: number, press: Press): void {
    if (press.route === 'maker') this.player?.noteOff(noteId)
    else this.options.out.noteOff(noteId)
  }

  /** A change of maker under held keys: what sounded is let go of, and the keys go into what takes over. */
  private change(apply: () => void): void {
    const down = [...this.pressed]
    for (const [noteId, press] of down) if (press.route === 'straight') this.options.out.noteOff(noteId)
    this.player?.dispose()
    apply()
    for (const [noteId, press] of down) {
      const taken: Press = { ...press, route: this.player ? 'maker' : 'straight' }
      this.pressed.set(noteId, taken)
      this.begin(noteId, taken)
    }
  }

  private wrote(event: MadeEvent): void {
    if (!event.on) {
      this.options.out.noteOff(MADE_NOTE_BASE + event.id, event.part)
      return
    }
    const gain = event.part === undefined ? event.gain / this.options.scale() : event.gain
    this.options.out.noteOn(MADE_NOTE_BASE + event.id, madeFrequency(event.note, this.options.tuning()), gain, event.part)
  }
}

/** Where a written note sounds: a whole key in the piece's tuning, a fraction of one as it is. */
export function madeFrequency(note: number, tuning: KeyTuning): number {
  return midiToFrequency(Number.isInteger(note) ? tuneKey(note, tuning) : note)
}

/** A key as a bounce plays it: on and off at times of the render, as `planNotes` writes them. */
export interface PlayedKeyNote {
  atSec: number
  durSec: number
  noteId: number
  frequency: number
  gain: number
  /** What the key was tuned against. */
  tuning: KeyTuning
}

/** What a bounce sends an instrument in place of the keys. */
export interface MadeKeyNote {
  atSec: number
  durSec: number
  noteId: number
  frequency: number
  gain: number
  part?: string
}

/** What a maker writes of a bounce's notes over its whole length, the same as under a hand. */
export function madeKeyNotes(
  notes: readonly PlayedKeyNote[],
  maker: PatchMaker,
  key: MakerKey,
  parts: readonly string[],
  scale: number,
  endSec: number,
): MadeKeyNote[] {
  const descriptor = describeMaker(maker.makerId)
  if (!descriptor || maker.bypass) return notes.map((note) => ({ ...note }))
  const heard = [...notes].sort((a, b) => a.atSec - b.atSec)
  /** The tuning in force at a moment: that of the last key that came before it. */
  const tuningAt = (atSec: number): KeyTuning => {
    let found = heard[0]?.tuning
    for (const note of heard) {
      if (note.atSec > atSec) break
      found = note.tuning
    }
    return found ?? { tuning: 'equal', root: 0 }
  }
  const written = makePhrase(
    notes.map((note) => ({
      atSec: note.atSec,
      durSec: note.durSec,
      note: note.noteId < TUNED_NOTE_BASE ? note.noteId : hzToMidi(note.frequency),
      gain: Math.min(1, note.gain * scale),
    })),
    { ...maker, key, parts: Object.fromEntries(parts.map((part) => [part, maker.parts?.[part] ?? { deviceId: '' }])) },
    { durationSec: endSec },
  )
  return written.map((note, index) => ({
    atSec: note.atSec,
    durSec: note.durSec,
    noteId: MADE_NOTE_BASE + index,
    frequency: madeFrequency(note.note, tuningAt(note.atSec)),
    gain: note.part === undefined ? note.gain / scale : note.gain,
    ...(note.part === undefined ? {} : { part: note.part }),
  }))
}
