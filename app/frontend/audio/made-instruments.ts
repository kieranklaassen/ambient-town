// Instruments made in the app: a name, a zone map and the sounds its zones
// play. One is made by playing notes into the live input, by pulling the
// notes out of a recording, or by opening another tool's instrument file.
// It plays through the library's Zone Sampler (`zone-sampler`).
//
// What is kept of one is a recipe, a few hundred bytes a zone, and one
// recording: every sound of the instrument back to back in a single take
// (take-store.ts), which the recipe cuts up again by frame. So an instrument's
// audio is stored, listed, saved to the account and carried in a session file
// by the paths a take already has, and nothing new is uploaded anywhere.
//
//   recipe  { id, name, take, sounds: where each sound lies in the take, zones }
//   take    sound 1 | sound 2 | sound 3 ...   (one or two channels, one rate)
//
// A sound can be edited after the instrument is made: where it starts and
// ends, how long it takes to rise and to fall, and its level. An edit is a
// few numbers beside the sound in the recipe (`SoundEdit`); the take is never
// altered, so an edit can always be taken back. What the Zone Sampler is
// handed is cut and faded from the take as the recipe says (`instrumentSamples`,
// `instrumentMap`), so the keys, an export and a file written for another
// tool all play the sound as it was edited.
//
// A piece names the instrument it plays (`INSTRUMENT_META` in
// arrangement-score.ts); the recipe and the take travel with a saved piece
// as a made sound's recipe and its take do (saved-sessions.ts).
//
// The edits of an instrument's sounds are kept in two places, as a set and
// its preset are in Ableton Live. The library's instrument has its own, in
// its recipe. A piece that plays the instrument can keep edits of its own
// beside the instrument's name (`MadeInstrumentRef.edits`): an edit made
// while the piece plays the instrument goes there and nowhere else, and the
// piece then plays the library's sounds with its own edits in place of the
// library's (`playedInstrument`). A piece that keeps none plays the
// instrument as the library has it. The library's instrument changes only
// when the piece's edits are saved to it, or when it is edited while no
// piece plays it.
//
// This module is data only, so anything may import it.

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import type { Zone, ZoneCapacity, ZoneMap, ZoneSample, ZoneSampleInfo } from '@kieranklaassen/live-mix/dsp'

import { isTakeSampleId } from './takes'

/** The library's multi-sample instrument, by registry id: what a made instrument plays through. */
export const ZONE_INSTRUMENT = 'zone-sampler'

/**
 * What the Zone Sampler holds: 512 zones, 512 sounds and a pool of sixteen
 * million floats (64 MB), fixed when it is made. The device's definition says
 * the same (`made-instruments.test.ts` holds the two together); it is written
 * here so a budget can be shown before there is an engine to ask.
 */
export const ZONE_CAPACITY: ZoneCapacity = { maxZones: 512, maxSamples: 512, poolFloats: 16_000_000 }

/** The memory budget in bytes: four a float. */
export const ZONE_BUDGET_BYTES = ZONE_CAPACITY.poolFloats * 4

/** Where a made instrument came from. */
export type InstrumentOrigin = 'played' | 'pulled' | 'imported'

export const INSTRUMENT_ORIGINS: readonly InstrumentOrigin[] = ['played', 'pulled', 'imported']

/**
 * What was changed on a sound after its instrument was made. Frames count
 * from the sound's own start, at the take's rate. Every field left out is as
 * the sound was made.
 */
export interface SoundEdit {
  /** The first frame that plays (default 0). */
  start?: number
  /** One past the last frame that plays (default, and 0: the end of the sound). */
  end?: number
  /** How many frames it takes to rise from silence, from where it starts. */
  fadeIn?: number
  /** How many frames it takes to fall to silence, to where it ends. */
  fadeOut?: number
  /** Its level in dB beside the others of its instrument (default 0). */
  gainDb?: number
}

/** One sound of an instrument: where it lies in the instrument's take. */
export interface InstrumentSound {
  /** What the zones call it. */
  name: string
  /** Its first frame in the take. */
  start: number
  frames: number
  /** How many of the take's channels it is: a mono sound in a stereo take is its left channel. */
  channels: 1 | 2
  /** What was changed on it since it was made; left out for a sound as it was made. */
  edit?: SoundEdit
}

/** A made instrument, as it is kept in the library and carried by a saved piece. */
export interface MadeInstrument {
  /** Tells it from a made sound where the two are listed together (a saved piece's `made`). */
  kind: 'instrument'
  /** What a piece names it by: given once, the same wherever it travels. */
  id: string
  name: string
  from: InstrumentOrigin
  /** The take that holds its sounds back to back, by sample id (takes.ts). */
  take: number
  sounds: readonly InstrumentSound[]
  /** The zones, each naming one of `sounds`; frames in a zone count from its sound's start. */
  zones: readonly Zone[]
  /** Envelope times an imported file set for the whole instrument: Attack and Release start there. */
  attackSec?: number
  releaseSec?: number
  /** Milliseconds since the epoch. */
  createdAt: number
  /**
   * When a sound of it was last edited, in milliseconds since the epoch; left
   * out for one that never was. A record only: it is written by whoever
   * saved the piece, so nothing is decided by it (`saved-sessions.ts`,
   * `adoptMadeInstruments`).
   */
  editedAt?: number
}

/** One sound's edit as a piece keeps it: the sound by its name, and how it plays there. */
export interface PieceSoundEdit extends SoundEdit {
  sound: string
}

/** A piece's own edits of an instrument's sounds: a sound left out plays as it was made. */
export type SoundEdits = readonly PieceSoundEdit[]

/** What a piece says of the instrument it plays: enough to find it, and to name it where it is missing. */
export interface MadeInstrumentRef {
  id: string
  name: string
  /**
   * The piece's own edits of the instrument's sounds, in place of the ones
   * the library's instrument has. Left out, the piece plays the instrument
   * as the library has it, and goes on doing so when the library's changes.
   */
  edits?: SoundEdits
}

/** The longest name an instrument takes. */
export const INSTRUMENT_NAME_MAX = 48

/** A name as it is kept: no space around it, one space where several were typed, and not too long. */
export function instrumentName(name: string): string {
  return name.trim().replace(/\s+/g, ' ').slice(0, INSTRUMENT_NAME_MAX).trim()
}

/** An id for a new instrument: a UUID, also where the browser hands none out. */
export function newInstrumentId(): string {
  if (typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function') return crypto.randomUUID()
  const hex = (count: number) => Array.from({ length: count }, () => Math.floor(Math.random() * 16).toString(16)).join('')
  return `${hex(8)}-${hex(4)}-4${hex(3)}-a${hex(3)}-${hex(12)}`
}

function isNumber(value: unknown): value is number {
  return typeof value === 'number' && Number.isFinite(value)
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function isSound(value: unknown): value is InstrumentSound {
  return (
    isRecord(value) &&
    typeof value.name === 'string' &&
    value.name !== '' &&
    isNumber(value.start) &&
    value.start >= 0 &&
    isNumber(value.frames) &&
    value.frames > 0 &&
    (value.channels === 1 || value.channels === 2)
  )
}

/** The lowest and highest level an edit gives a sound, in dB. */
export const SOUND_GAIN_MIN_DB = -24
export const SOUND_GAIN_MAX_DB = 12
/** The fewest frames an edited sound keeps: a trim never cuts a sound away whole. */
export const SOUND_FRAMES_MIN = 16

const frameCount = (value: unknown): number => (isNumber(value) && value > 0 ? Math.round(value) : 0)

/**
 * A sound's edit with every field in range, as it plays: read leniently, so
 * a recipe written by another build, or by hand, never fails to load for the
 * sake of an edit. `start` to `end` is at least `SOUND_FRAMES_MIN` frames
 * (or the whole of a sound shorter than that), and the two fades fit inside
 * it without overlapping: the fade in first, the fade out in what is left.
 * So the sound rises, holds and falls, and is drawn as it plays.
 */
export function soundEdit(sound: Pick<InstrumentSound, 'frames' | 'edit'>): Required<SoundEdit> {
  const edit: SoundEdit = isRecord(sound.edit) ? sound.edit : {}
  const frames = Math.max(1, Math.round(sound.frames))
  const least = Math.min(SOUND_FRAMES_MIN, frames)
  const asked = frameCount(edit.end)
  const end = Math.max(least, asked === 0 ? frames : Math.min(frames, asked))
  const start = Math.min(frameCount(edit.start), end - least)
  const length = end - start
  const fadeIn = Math.min(frameCount(edit.fadeIn), length)
  return {
    start,
    end,
    fadeIn,
    fadeOut: Math.min(frameCount(edit.fadeOut), length - fadeIn),
    gainDb: isNumber(edit.gainDb) ? Math.min(SOUND_GAIN_MAX_DB, Math.max(SOUND_GAIN_MIN_DB, edit.gainDb)) : 0,
  }
}

/** How many frames of a sound play: all of it, or what its edit leaves. */
export function soundFrames(sound: Pick<InstrumentSound, 'frames' | 'edit'>): number {
  const { start, end } = soundEdit(sound)
  return end - start
}

/** True when a sound plays otherwise than it was made. */
export function isSoundEdited(sound: Pick<InstrumentSound, 'frames' | 'edit'>): boolean {
  const edit = soundEdit(sound)
  return edit.start > 0 || edit.end < Math.max(1, Math.round(sound.frames)) || edit.fadeIn > 0 || edit.fadeOut > 0 || edit.gainDb !== 0
}

/**
 * A sound with its edit changed: `change` is laid over the edit it has, and
 * null takes every edit away. A fade in changed by itself stops where the
 * fade out begins, as a fade out does where the fade in ends (`soundEdit`):
 * changing one fade never shortens the other. What is kept is only what
 * differs from the sound as it was made, so a sound put back by hand is the
 * same recipe as one that was never touched.
 */
export function withSoundEdit(sound: InstrumentSound, change: SoundEdit | null): InstrumentSound {
  const { edit: _before, ...made } = sound
  if (change === null) return made
  const asked: SoundEdit = { ...(isRecord(sound.edit) ? sound.edit : {}), ...change }
  if (change.fadeIn !== undefined && change.fadeOut === undefined) {
    const { start, end } = soundEdit({ frames: sound.frames, edit: asked })
    // The fade out it plays, not the one written: a recipe from elsewhere may
    // be written with fades that overlap (`soundEdit` reads those apart).
    const fadeOut = Math.min(soundEdit(sound).fadeOut, end - start)
    asked.fadeIn = Math.min(frameCount(asked.fadeIn), end - start - fadeOut)
    asked.fadeOut = fadeOut
  }
  const next = soundEdit({ frames: sound.frames, edit: asked })
  const kept: SoundEdit = {}
  if (next.start > 0) kept.start = next.start
  if (next.end < Math.max(1, Math.round(sound.frames))) kept.end = next.end
  if (next.fadeIn > 0) kept.fadeIn = next.fadeIn
  if (next.fadeOut > 0) kept.fadeOut = next.fadeOut
  if (next.gainDb !== 0) kept.gainDb = Math.round(next.gainDb * 10) / 10
  return Object.keys(kept).length === 0 ? made : { ...made, edit: kept }
}

/**
 * An instrument with one sound's edit changed (`withSoundEdit`), or every
 * sound's when `name` is null, stamped as edited at `now`. The same object
 * when there is no such sound or nothing would change.
 */
export function withEditedSounds(instrument: MadeInstrument, name: string | null, change: SoundEdit | null, now = Date.now()): MadeInstrument {
  let changed = false
  const sounds = instrument.sounds.map((sound) => {
    if (name !== null && sound.name !== name) return sound
    const next = withSoundEdit(sound, change)
    if (JSON.stringify(next.edit ?? null) === JSON.stringify(sound.edit ?? null)) return sound
    changed = true
    return next
  })
  return changed ? { ...instrument, sounds, editedAt: now } : instrument
}

const ZONE_NUMBERS = ['tuneCents', 'loKey', 'hiKey', 'loVel', 'hiVel', 'gainDb', 'pan', 'pitchTrack', 'start', 'end'] as const

function isZone(value: unknown): value is Zone {
  if (!isRecord(value) || typeof value.sample !== 'string' || !isNumber(value.rootKey)) return false
  if (!ZONE_NUMBERS.every((field) => value[field] === undefined || isNumber(value[field]))) return false
  if (value.loop !== undefined && !isRecord(value.loop)) return false
  if (value.roundRobin !== undefined && !isRecord(value.roundRobin)) return false
  return true
}

/** Structural check for an instrument read back from storage or from a saved piece. */
export function isMadeInstrument(value: unknown): value is MadeInstrument {
  return (
    isRecord(value) &&
    value.kind === 'instrument' &&
    typeof value.id === 'string' &&
    value.id !== '' &&
    typeof value.name === 'string' &&
    (INSTRUMENT_ORIGINS as readonly unknown[]).includes(value.from) &&
    isNumber(value.take) &&
    isTakeSampleId(value.take) &&
    Array.isArray(value.sounds) &&
    value.sounds.length <= ZONE_CAPACITY.maxSamples &&
    value.sounds.every(isSound) &&
    Array.isArray(value.zones) &&
    value.zones.length <= ZONE_CAPACITY.maxZones &&
    value.zones.every(isZone) &&
    (value.attackSec === undefined || isNumber(value.attackSec)) &&
    (value.releaseSec === undefined || isNumber(value.releaseSec)) &&
    isNumber(value.createdAt)
  )
}

/**
 * What a piece says of its instrument, read from its meta; null where it
 * names none. Its own edits are read leniently, as a recipe's are: an entry
 * that is no edit is passed over, and the figures are held in range where
 * they are played (`soundEdit`).
 */
export function madeInstrumentRefFrom(value: unknown): MadeInstrumentRef | null {
  if (!isRecord(value) || typeof value.id !== 'string' || value.id === '') return null
  const ref: MadeInstrumentRef = { id: value.id, name: typeof value.name === 'string' ? value.name : 'Instrument' }
  if (!Array.isArray(value.edits)) return ref
  const edits: PieceSoundEdit[] = []
  for (const entry of value.edits as unknown[]) {
    if (!isRecord(entry) || typeof entry.sound !== 'string' || entry.sound === '') continue
    const edit: PieceSoundEdit = { sound: entry.sound }
    for (const field of EDIT_FIELDS) {
      const figure = entry[field]
      if (isNumber(figure)) edit[field] = figure
    }
    edits.push(edit)
  }
  return { ...ref, edits }
}

const EDIT_FIELDS = ['start', 'end', 'fadeIn', 'fadeOut', 'gainDb'] as const

/** The edits an instrument's sounds have: only the sounds that play otherwise than they were made, each as it plays, in the instrument's order. */
export function soundEdits(instrument: Pick<MadeInstrument, 'sounds'>): SoundEdits {
  const edits: PieceSoundEdit[] = []
  for (const sound of instrument.sounds) {
    const { edit } = withSoundEdit(sound, {})
    if (edit) edits.push({ sound: sound.name, ...edit })
  }
  return edits
}

/**
 * An instrument with `edits` in place of the ones its sounds have: a sound
 * the edits do not name is as it was made. The same object where every
 * sound already plays so.
 */
export function withSoundEdits(instrument: MadeInstrument, edits: SoundEdits): MadeInstrument {
  // A sound named twice plays as the later entry says.
  const named = new Map(edits.map((edit) => [edit.sound, edit]))
  let changed = false
  const sounds = instrument.sounds.map((sound) => {
    const { edit: _before, ...made } = sound
    const { sound: _name, ...wanted } = named.get(sound.name) ?? { sound: sound.name }
    const next = withSoundEdit(made, wanted)
    if (JSON.stringify(next.edit ?? null) === JSON.stringify(sound.edit ?? null)) return sound
    changed = true
    return next
  })
  return changed ? { ...instrument, sounds } : instrument
}

/**
 * The library's instrument as a piece plays it: with the piece's own edits
 * where it keeps any (`MadeInstrumentRef.edits`), else as the library has it.
 */
export function playedInstrument(instrument: MadeInstrument, ref: Pick<MadeInstrumentRef, 'edits'>): MadeInstrument {
  return ref.edits === undefined ? instrument : withSoundEdits(instrument, ref.edits)
}

/** How many sounds of the two play otherwise in one than in the other: the same instrument, with one set of edits and with another. */
export function soundsThatDiffer(one: Pick<MadeInstrument, 'sounds'>, other: Pick<MadeInstrument, 'sounds'>): number {
  const others = new Map(other.sounds.map((sound) => [sound.name, sound]))
  return one.sounds.filter((sound) => {
    const beside = others.get(sound.name)
    return !beside || JSON.stringify(soundEdit(sound)) !== JSON.stringify(soundEdit(beside))
  }).length
}

/** The sample memory an instrument takes in the device, in bytes: four a frame a channel, of what its edits leave of each sound. */
export function instrumentBytes(sounds: readonly Pick<InstrumentSound, 'frames' | 'channels' | 'edit'>[]): number {
  return sounds.reduce((bytes, sound) => bytes + soundFrames(sound) * sound.channels * 4, 0)
}

/** A size as the screen writes it: "3.2 MB". */
export function megabytes(bytes: number): string {
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`
}

/** How much of the memory budget is used, as the screen writes it: "3.2 of 61.0 MB". */
export function budgetLine(bytes: number, budgetBytes = ZONE_BUDGET_BYTES): string {
  return `${(bytes / (1024 * 1024)).toFixed(1)} of ${megabytes(budgetBytes)}`
}

/**
 * A zone as it plays an edited sound. The device is handed the sound cut to
 * what plays (`instrumentSamples`), so the frames a zone counts from the
 * sound's start are counted from the cut instead: a start or an end of the
 * zone's own is held inside the cut, and a loop that no longer lies in it is
 * left out. The sound's level is added to the zone's.
 */
function editedZone(zone: Zone, sound: InstrumentSound): Zone {
  const edit = soundEdit(sound)
  const length = edit.end - edit.start
  const next: Zone = { ...zone }
  if (edit.gainDb !== 0) next.gainDb = (zone.gainDb ?? 0) + edit.gainDb
  if (edit.start === 0 && edit.end >= sound.frames) return next
  // Where a frame of the whole sound is in the cut one, held inside it.
  const place = (frame: number) => Math.min(length, Math.max(0, frame - edit.start))
  const start = place(zone.start ?? 0)
  const end = place(zone.end || sound.frames)
  delete next.start
  delete next.end
  // A zone whose own stretch lies outside the cut plays the cut whole.
  if (end > start) {
    if (start > 0) next.start = start
    if (end < length) next.end = end
  }
  if (zone.loop) {
    const from = place(zone.loop.start ?? 0)
    const to = place(zone.loop.end || zone.end || sound.frames)
    if (to > from) next.loop = { ...zone.loop, start: from, end: to }
    else delete next.loop
  }
  return next
}

/** An instrument's zone map: the zones under the instrument's name, each as its sound's edit leaves it. */
export function instrumentMap(instrument: Pick<MadeInstrument, 'name' | 'zones'> & Partial<Pick<MadeInstrument, 'sounds'>>): ZoneMap {
  const edited = new Map((instrument.sounds ?? []).filter(isSoundEdited).map((sound) => [sound.name, sound]))
  return {
    name: instrument.name,
    zones: instrument.zones.map((zone) => {
      const sound = edited.get(zone.sample)
      return sound ? editedZone(zone, sound) : { ...zone }
    }),
  }
}

/** The size of each sound as it plays, for a plan made before any audio is read. */
export function instrumentSizes(instrument: Pick<MadeInstrument, 'sounds'>, sampleRate: number): Record<string, ZoneSampleInfo> {
  const sizes: Record<string, ZoneSampleInfo> = {}
  for (const sound of instrument.sounds) sizes[sound.name] = { frames: soundFrames(sound), channels: sound.channels, sampleRate }
  return sizes
}

/**
 * One channel of a sound as its edit leaves it: the stretch that plays, a
 * view into the take where nothing but the ends were moved, and a copy with
 * the fades and the level written into it otherwise. The fades are straight
 * lines, from silence at the start and to silence at the end.
 */
function editedChannel(channel: Float32Array, sound: InstrumentSound, edit: Required<SoundEdit>): Float32Array {
  const view = channel.subarray(sound.start + edit.start, sound.start + edit.end)
  if (edit.fadeIn === 0 && edit.fadeOut === 0) return view
  const out = view.slice()
  for (let index = 0; index < edit.fadeIn; index += 1) out[index]! *= index / edit.fadeIn
  for (let index = 0; index < edit.fadeOut; index += 1) out[out.length - 1 - index]! *= index / edit.fadeOut
  return out
}

/**
 * One sound of an instrument cut out of its take as it plays: trimmed and
 * faded as its edit says. Its level is not in the audio: the zones carry it
 * (`instrumentMap`), so `level` true writes it in for a listen outside the
 * device. Null for a sound that runs past the end of the take.
 */
export function soundAudio(sound: InstrumentSound, take: PlanarAudio, level = false): PlanarAudio | null {
  const [left, right] = take.channels
  if (!left || sound.start + sound.frames > left.length) return null
  const edit = soundEdit(sound)
  const channels = [editedChannel(left, sound, edit)]
  if (sound.channels === 2 && right) channels.push(editedChannel(right, sound, edit))
  if (!level || edit.gainDb === 0) return { sampleRate: take.sampleRate, channels }
  const gain = 10 ** (edit.gainDb / 20)
  return { sampleRate: take.sampleRate, channels: channels.map((channel) => channel.map((value) => value * gain)) }
}

/**
 * The instrument's sounds cut out of its take, each as its edit leaves it:
 * views into the take's channels, which the device copies as it loads, and
 * copies only where a fade was written in. A sound that runs past the end of
 * the take (a take cut short elsewhere) is left out, and its zones are then
 * named missing by the load.
 */
export function instrumentSamples(instrument: Pick<MadeInstrument, 'sounds'>, take: PlanarAudio): Record<string, ZoneSample> {
  const samples: Record<string, ZoneSample> = {}
  for (const sound of instrument.sounds) {
    const audio = soundAudio(sound, take)
    if (audio) samples[sound.name] = { channels: audio.channels, sampleRate: audio.sampleRate }
  }
  return samples
}

/** A sound to go into an instrument's take: its name among the zones, and its audio. */
export interface SheetSound {
  name: string
  channels: readonly Float32Array[]
}

/**
 * Lays sounds back to back as one take: two channels when any sound has two
 * (a mono sound is then written to both, and still counts as one channel in
 * the device), else one. Answers the take and where each sound lies in it.
 */
export function layInstrumentSheet(sounds: readonly SheetSound[], sampleRate: number): { audio: PlanarAudio; sounds: InstrumentSound[] } {
  const stereo = sounds.some((sound) => sound.channels.length >= 2)
  const total = sounds.reduce((frames, sound) => frames + (sound.channels[0]?.length ?? 0), 0)
  const channels = Array.from({ length: stereo ? 2 : 1 }, () => new Float32Array(total))
  const laid: InstrumentSound[] = []
  let at = 0
  for (const sound of sounds) {
    const [left, right] = sound.channels
    if (!left || left.length === 0) continue
    channels[0]!.set(left, at)
    if (stereo) channels[1]!.set(right ?? left, at)
    laid.push({ name: sound.name, start: at, frames: left.length, channels: right ? 2 : 1 })
    at += left.length
  }
  return { audio: { sampleRate, channels }, sounds: laid }
}

const NOTE_NAMES = ['C', 'C♯', 'D', 'E♭', 'E', 'F', 'F♯', 'G', 'A♭', 'A', 'B♭', 'B'] as const

/** A key by name: "E♭3". Middle C, key 60, is C4. */
export function keyName(key: number): string {
  return `${NOTE_NAMES[((Math.round(key) % 12) + 12) % 12]}${Math.floor(Math.round(key) / 12) - 1}`
}

/** A key as a file name takes it: "Eb3", "Fs2". */
export function keyFileName(key: number): string {
  return keyName(key).replace('♯', 's').replace('♭', 'b')
}

/** What a list says of an instrument: how many keys were sampled, and its size. */
export function instrumentSummary(instrument: Pick<MadeInstrument, 'zones' | 'sounds'>): string {
  const roots = new Set(instrument.zones.map((zone) => zone.rootKey)).size
  return `${roots} ${roots === 1 ? 'key' : 'keys'}, ${megabytes(instrumentBytes(instrument.sounds))}`
}
