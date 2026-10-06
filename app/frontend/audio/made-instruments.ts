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
// A piece names the instrument it plays (`INSTRUMENT_META` in
// arrangement-score.ts); the recipe and the take travel with a saved piece
// as a made sound's recipe and its take do (saved-sessions.ts).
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

/** One sound of an instrument: where it lies in the instrument's take. */
export interface InstrumentSound {
  /** What the zones call it. */
  name: string
  /** Its first frame in the take. */
  start: number
  frames: number
  /** How many of the take's channels it is: a mono sound in a stereo take is its left channel. */
  channels: 1 | 2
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
}

/** What a piece says of the instrument it plays: enough to find it, and to name it where it is missing. */
export interface MadeInstrumentRef {
  id: string
  name: string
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

/** What a piece says of its instrument, read from its meta; null where it names none. */
export function madeInstrumentRefFrom(value: unknown): MadeInstrumentRef | null {
  if (!isRecord(value) || typeof value.id !== 'string' || value.id === '') return null
  return { id: value.id, name: typeof value.name === 'string' ? value.name : 'Instrument' }
}

/** The sample memory an instrument takes in the device, in bytes: four a frame a channel. */
export function instrumentBytes(sounds: readonly Pick<InstrumentSound, 'frames' | 'channels'>[]): number {
  return sounds.reduce((bytes, sound) => bytes + sound.frames * sound.channels * 4, 0)
}

/** A size as the screen writes it: "3.2 MB". */
export function megabytes(bytes: number): string {
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`
}

/** How much of the memory budget is used, as the screen writes it: "3.2 of 61.0 MB". */
export function budgetLine(bytes: number, budgetBytes = ZONE_BUDGET_BYTES): string {
  return `${(bytes / (1024 * 1024)).toFixed(1)} of ${megabytes(budgetBytes)}`
}

/** An instrument's zone map: the zones under the instrument's name. */
export function instrumentMap(instrument: Pick<MadeInstrument, 'name' | 'zones'>): ZoneMap {
  return { name: instrument.name, zones: instrument.zones.map((zone) => ({ ...zone })) }
}

/** The size of each sound, for a plan made before any audio is read. */
export function instrumentSizes(instrument: Pick<MadeInstrument, 'sounds'>, sampleRate: number): Record<string, ZoneSampleInfo> {
  const sizes: Record<string, ZoneSampleInfo> = {}
  for (const sound of instrument.sounds) sizes[sound.name] = { frames: sound.frames, channels: sound.channels, sampleRate }
  return sizes
}

/**
 * The instrument's sounds cut out of its take: views into the take's
 * channels, which the device copies as it loads. A sound that runs past the
 * end of the take (a take cut short elsewhere) is left out, and its zones are
 * then named missing by the load.
 */
export function instrumentSamples(instrument: Pick<MadeInstrument, 'sounds'>, take: PlanarAudio): Record<string, ZoneSample> {
  const samples: Record<string, ZoneSample> = {}
  const [left, right] = take.channels
  if (!left) return samples
  for (const sound of instrument.sounds) {
    const end = sound.start + sound.frames
    if (end > left.length) continue
    const channels = [left.subarray(sound.start, end)]
    if (sound.channels === 2 && right) channels.push(right.subarray(sound.start, end))
    samples[sound.name] = { channels, sampleRate: take.sampleRate }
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
