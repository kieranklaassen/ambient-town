// From notes that were caught to an instrument: which notes are kept when a
// key is played more than once, how each kept note becomes a zone and how far
// over the keys it reaches, and which key would be the most use to play next.
//
//   keys      C2 . . . . . . G2 . . . . C3 . . . . . . . . . . . C4
//   sampled   ●              ●          ●                        ●
//   reach     ├──────────┤├────────┤├──────────────┤├──────────────→
//
// Each sampled key reaches halfway to its neighbours, and the lowest and
// highest to the ends of the keyboard, so every key plays something.
//
// Data only, so anything may import it.

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import type { Zone } from '@kieranklaassen/live-mix/dsp'

import { keyFileName, layInstrumentSheet, type InstrumentSound, type SheetSound } from './made-instruments'

/** What a key played again does: its new sound takes the old one's place, or the two take turns. */
export type PlayedAgain = 'replace' | 'round-robin'
export const PLAYED_AGAIN: readonly PlayedAgain[] = ['replace', 'round-robin']

/** Two takes of one key this far apart in level are a soft and a loud layer, not the same note again. */
export const LAYER_GAP_DB = 9
/** The most velocity layers a key has. */
export const LAYERS_MAX = 3
/** The most takes of one layer that take turns. */
export const ROUND_ROBIN_MAX = 4
/** The keys the guide asks for lie between these: C2 to C6. */
export const GUIDE_LO_KEY = 36
export const GUIDE_HI_KEY = 84
/** The first key the guide asks for when nothing has been played: middle C. */
export const GUIDE_FIRST_KEY = 60
/** Hits without a pitch go on keys of their own, from C1 up. */
export const HITS_FIRST_KEY = 24

/** A note that may become a zone. */
export interface ZoneNote {
  /** Tells it from the others: the order it was played in. */
  id: number
  key: number
  /** How far from the key it sounds, in cents: positive is sharp. */
  cents: number
  /** Its loudest level, in dB. */
  levelDb: number
}

/** A kept note with its place: which velocity layer of its key, and which turn of that layer. */
export interface PlacedNote<Note extends ZoneNote = ZoneNote> {
  note: Note
  /** 0 is the softest layer of its key. */
  layer: number
  /** How many layers its key has. */
  layers: number
  /** Its turn among the takes of its layer, from 1; and how many take turns. */
  turn: number
  turns: number
}

/**
 * The notes that are kept, each with its place. Takes of one key are sorted
 * into layers by level; within a layer the newest takes the others' place
 * (`replace`), or the newest few take turns (`round-robin`).
 */
export function placeNotes<Note extends ZoneNote>(notes: readonly Note[], again: PlayedAgain): PlacedNote<Note>[] {
  const byKey = new Map<number, Note[]>()
  for (const note of notes) byKey.set(note.key, [...(byKey.get(note.key) ?? []), note])
  const placed: PlacedNote<Note>[] = []
  for (const key of [...byKey.keys()].sort((a, b) => a - b)) {
    const takes = byKey.get(key)!.slice().sort((a, b) => a.levelDb - b.levelDb || a.id - b.id)
    const layers: Note[][] = []
    let anchor = -Infinity
    for (const take of takes) {
      if (layers.length === 0 || (take.levelDb - anchor > LAYER_GAP_DB && layers.length < LAYERS_MAX)) {
        layers.push([take])
        anchor = take.levelDb
      } else {
        layers[layers.length - 1]!.push(take)
      }
    }
    layers.forEach((layer, index) => {
      const newestFirst = layer.slice().sort((a, b) => b.id - a.id)
      const kept = (again === 'replace' ? newestFirst.slice(0, 1) : newestFirst.slice(0, ROUND_ROBIN_MAX)).reverse()
      kept.forEach((note, turn) => placed.push({ note, layer: index, layers: layers.length, turn: turn + 1, turns: kept.length }))
    })
  }
  return placed
}

/** How far each sampled key reaches over the keyboard: halfway to its neighbours, the ends to the ends. */
export function keyReach(keys: readonly number[], reserved: readonly number[] = []): { key: number; lo: number; hi: number }[] {
  const sorted = [...new Set(keys)].sort((a, b) => a - b)
  return sorted.map((key, index) => {
    const below = sorted[index - 1]
    const above = sorted[index + 1]
    let lo = below === undefined ? 0 : Math.floor((below + key) / 2) + 1
    let hi = above === undefined ? 127 : Math.floor((key + above) / 2)
    // A key that holds a hit is the hit's own: the reach stops short of it.
    for (const taken of reserved) {
      if (taken < key && taken >= lo) lo = taken + 1
      if (taken > key && taken <= hi) hi = taken - 1
    }
    return { key, lo, hi }
  })
}

/** What a placed note's sound is called among the zones: its key, its layer when the key has more than one, its turn likewise. */
export function placedName(placed: PlacedNote): string {
  const layerNames = placed.layers === 2 ? ['soft', 'loud'] : ['soft', 'medium', 'loud']
  return [keyFileName(placed.note.key), placed.layers > 1 ? layerNames[placed.layer] : null, placed.turns > 1 ? String(placed.turn) : null].filter(Boolean).join(' ')
}

/** The zones of placed notes, each naming its sound by `placedName`. Keys in `reserved` are left to hits. */
export function layZones(placed: readonly PlacedNote[], reserved: readonly number[] = []): Zone[] {
  const reach = new Map(keyReach(placed.map((one) => one.note.key), reserved).map((one) => [one.key, one]))
  const groups = new Map<string, number>()
  return placed.map((one) => {
    const { lo, hi } = reach.get(one.note.key)!
    const zone: Zone = { sample: placedName(one), rootKey: one.note.key, loKey: lo, hiKey: hi }
    // Played sharp, it is tuned down by as much, and the other way round.
    if (Math.abs(one.note.cents) >= 3) zone.tuneCents = -one.note.cents
    if (one.layers > 1) {
      zone.loVel = Math.floor((128 * one.layer) / one.layers)
      zone.hiVel = Math.floor((128 * (one.layer + 1)) / one.layers) - 1
    }
    if (one.turns > 1) {
      const group = `${one.note.key}:${one.layer}`
      if (!groups.has(group)) groups.set(group, groups.size + 1)
      zone.roundRobin = { group: groups.get(group)!, position: one.turn, length: one.turns }
    }
    return zone
  })
}

/** The keys hits go on: one each from C1 up, passing over the keys in `taken`. */
export function hitKeys(count: number, taken: readonly number[] = [], first = HITS_FIRST_KEY): number[] {
  const keys: number[] = []
  for (let key = first; keys.length < count && key <= 127; key += 1) {
    if (!taken.includes(key)) keys.push(key)
  }
  return keys
}

/** A hit's zone: its own key and no other, at the pitch it was recorded whatever the key. */
export function hitZone(sample: string, key: number): Zone {
  return { sample, rootKey: key, loKey: key, hiKey: key, pitchTrack: 0 }
}

/**
 * The key that would be the most use to sample next; null when the keyboard
 * between C2 and C6 is covered. Octaves of the first note come first, then
 * its fifths, then the middle of the widest gap.
 */
export function nextUsefulKey(keys: readonly number[], lo = GUIDE_LO_KEY, hi = GUIDE_HI_KEY): number | null {
  const sampled = [...new Set(keys)].sort((a, b) => a - b)
  if (sampled.length === 0) return GUIDE_FIRST_KEY
  const near = (key: number) => sampled.some((one) => Math.abs(one - key) <= 1)
  const middle = sampled[sampled.length >> 1]!
  const anchor = ((keys[0]! % 12) + 12) % 12
  for (const step of [0, 7]) {
    const wanted: number[] = []
    for (let key = lo; key <= hi; key += 1) {
      if (((key - anchor - step) % 12 + 12) % 12 === 0 && !near(key)) wanted.push(key)
    }
    // The nearest to what has been played first; of two as near, the lower.
    wanted.sort((a, b) => Math.abs(a - middle) - Math.abs(b - middle) || a - b)
    if (wanted.length > 0) return wanted[0]!
  }
  const inside = sampled.filter((key) => key >= lo && key <= hi)
  const edges = [lo - 1, ...inside, hi + 1]
  let widest = 0
  let at = -1
  for (let index = 1; index < edges.length; index += 1) {
    const gap = edges[index]! - edges[index - 1]!
    if (gap > widest) {
      widest = gap
      at = index
    }
  }
  if (widest < 5) return null
  return Math.floor((edges[at - 1]! + edges[at]!) / 2)
}

/** A caught sound with its audio, pitched or a hit. */
export interface SoundedNote extends ZoneNote {
  audio: PlanarAudio
}

/** What an instrument is made of, before it has a take: its sounds as one recording, and its zones. */
export interface LaidInstrument {
  audio: PlanarAudio
  sounds: InstrumentSound[]
  zones: Zone[]
}

/**
 * An instrument's sounds and zones from pitched notes and hits: the notes
 * placed over the keys, the hits on keys of their own from `hitsFrom` up.
 * Null when there is nothing to make one of.
 */
export function layInstrument(
  notes: readonly SoundedNote[],
  again: PlayedAgain,
  hits: readonly { audio: PlanarAudio }[] = [],
  hitsFrom = HITS_FIRST_KEY,
): LaidInstrument | null {
  const placed = placeNotes(notes, again)
  if (placed.length === 0 && hits.length === 0) return null
  const sampleRate = placed[0]?.note.audio.sampleRate ?? hits[0]!.audio.sampleRate
  const keysForHits = hitKeys(hits.length, placed.map((one) => one.note.key), hitsFrom)
  const sheet: SheetSound[] = placed.map((one) => ({ name: placedName(one), channels: one.note.audio.channels }))
  const zones = layZones(placed, keysForHits)
  hits.slice(0, keysForHits.length).forEach((hit, index) => {
    const name = `hit ${keyFileName(keysForHits[index]!)}`
    sheet.push({ name, channels: hit.audio.channels })
    zones.push(hitZone(name, keysForHits[index]!))
  })
  const laid = layInstrumentSheet(sheet, sampleRate)
  return { audio: laid.audio, sounds: laid.sounds, zones }
}
