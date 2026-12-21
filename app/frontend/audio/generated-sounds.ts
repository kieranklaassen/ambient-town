// Sounds generated from a seed, in the key of the piece: a drone, a pad, a
// texture, a single hit or a short phrase (the library's `generateSound`).
// One is kept as a made sound like any other, with what it was made from
// beside its recipe, so when the key of the piece changes it is made again
// there: the same instrument and settings, the notes moved. Data and
// arithmetic only; rendering is made-render.ts.

import {
  FACTORY_PEAK_DB,
  GENERATED_KINDS,
  factoryTranspose,
  generateSound,
  keyChord,
  type FactoryKey,
  type GeneratedKind,
} from '@kieranklaassen/live-mix/dsp'

import { keyMode } from './chords'
import type { GeneratedFrom, MadeSound } from './made-sounds'
import type { ScaleLock } from './play-tools'

export { GENERATED_KINDS, type GeneratedKind }

/** What the hand calls each kind: the name of one of its five sounds. The browser calls a kind what its list does (`SOUND_KIND_LABELS`), where it makes one too. */
export const GENERATED_KIND_LABELS: Record<GeneratedKind, string> = {
  drone: 'Drone',
  pad: 'Pad',
  texture: 'Texture',
  oneshot: 'Hit',
  melodic: 'Phrase',
}

/** The key of the piece as the generator and the factory bank take it: a root and a seven-note mode. */
export function pieceKey(lock: ScaleLock): FactoryKey {
  return { root: lock.root, mode: keyMode(lock) }
}

export function sameKey(a: FactoryKey, b: FactoryKey): boolean {
  return a.root === b.root && a.mode === b.mode
}

/** How far the factory sounds are moved from their own key to sit in the piece's, in semitones. */
export function factoryShift(lock: ScaleLock): number {
  return factoryTranspose(pieceKey(lock))
}

/** A seed nobody chose: any whole number a `Uint32` holds. */
export function newSeed(random: () => number = Math.random): number {
  return Math.floor(random() * 4294967296) >>> 0
}

export interface GenerateRequest {
  seed: number
  /** Drawn from the seed when left out. */
  kind?: GeneratedKind
  /** The chord of the key, 0 to 6; drawn from the seed when left out. */
  degree?: number
}

/** The recipe of a generated sound in `key`, as the made sound with `sampleId`. */
export function generatedRecipe(sampleId: number, request: GenerateRequest, key: FactoryKey): MadeSound {
  const sound = generateSound({ ...request, key })
  const generated: GeneratedFrom = {
    seed: sound.seed,
    kind: sound.kind,
    degree: sound.degree,
    key: sound.key,
    chord: sound.chord,
    pitched: sound.pitched,
  }
  return {
    sampleId,
    name: sound.name,
    kind: sound.kind,
    description: sound.description,
    patch: sound.patch,
    notes: sound.phrase.notes,
    source: null,
    durationSec: sound.durationSec,
    skipSec: sound.skipSec ?? 0,
    loopCrossfadeSec: sound.loopCrossfadeSec ?? 0,
    fadeOutSec: sound.fadeOutSec ?? 0.05,
    peakDb: FACTORY_PEAK_DB,
    generated,
  }
}

/**
 * The chord a sound takes in `key` when its own number, `degree`, was not
 * asked for there: that number, unless it is the key's diminished chord
 * (every key has one); then the chord a third above, which holds two of the
 * same notes.
 */
export function plainDegree(key: FactoryKey, degree: number): number {
  return keyChord(key, degree).fifth === 7 ? degree : (degree + 2) % 7
}

/**
 * A generated sound made again in `key`: the same seed and kind, on the same
 * chord of the key by number, so what sat on the key's own chord still does.
 * It does not follow onto the key's diminished chord (see `plainDegree`), and
 * goes back to its own number in a key where that is a plain chord again.
 * Null when there is nothing to do: the sound was not generated, it has no
 * pitch, or it is in that key already.
 */
export function recipeInKey(sound: MadeSound, key: FactoryKey): MadeSound | null {
  const from = sound.generated
  if (!from || !from.pitched || sameKey(from.key, key)) return null
  const degree = plainDegree(key, from.degree)
  const recipe = generatedRecipe(sound.sampleId, { seed: from.seed, kind: from.kind, degree }, key)
  return recipe.generated
    ? { ...recipe, generated: { ...recipe.generated, degree: from.degree } }
    : recipe
}

/** `name`, with a number after it when another made sound already has it. */
export function freeName(name: string, sampleId: number, sounds: readonly MadeSound[]): string {
  const taken = new Set(sounds.filter((sound) => sound.sampleId !== sampleId).map((sound) => sound.name))
  if (!taken.has(name)) return name
  for (let n = 2; ; n += 1) {
    if (!taken.has(`${name} ${n}`)) return `${name} ${n}`
  }
}
