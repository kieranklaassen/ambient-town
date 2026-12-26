// Which tuning each thing that plays notes is in: the piece's, or one of its
// own. The piece has a tuning, set on the root of its key or on a root it was
// given; the Keys' instrument and every painted sound that plays notes follow
// it until they are given their own (docs/tuning.md).
//
// Both are kept in the document's meta. The piece's is `tuning`, `{ name }`
// with a `root` where it is not the key's. The own ones are `tunings`: a map
// by the track that is tuned (`synth` for the Keys, `brush-<id>` for a sound),
// each `{ name }`, with a `root` where it is not the piece's. No entry is no
// tuning of its own. They are in the meta and not on a device: an earlier
// build keeps a meta entry it does not know and would drop a device's field.
//
// Pure: no React, no AudioContext, so the player and a test ask it too.

import type { JsonObject, JsonValue, PatchDevice, Score } from '@kieranklaassen/live-mix'
import {
  type FactorySound,
  type KeyTuning,
  type KeyTuningId,
  WHOLE_KEY_INSTRUMENTS,
  factoryPreset,
  factorySound,
  isKeyTuningId,
  isKitInstrument,
} from '@kieranklaassen/live-mix/dsp'

import { KEY_META, SYNTH_TRACK, TUNINGS_META, TUNING_META, brushTrackName, tuningFrom, tuningRootFrom } from './arrangement-score'
import { factorySample, listedSampleId } from './factory-sounds'
import type { MadeSound } from './made-sounds'
import { EQUAL_TUNING, scaleLockFrom } from './play-tools'

/** A tuning something has for itself. */
export interface OwnTuning {
  tuning: KeyTuningId
  /** The pitch class it is set on; left out, the piece's root. */
  root?: number
  /** It came with the preset under the keys, and goes when another preset is loaded. */
  preset?: true
}

/** The tunings of their own, by the track that has one. */
export type OwnTunings = Readonly<Record<string, OwnTuning>>

export const NO_OWN_TUNINGS: OwnTunings = Object.freeze({})

/** What the Keys' tuning is kept under: the track they play. */
export const KEYS_TUNED = SYNTH_TRACK

/** What a painted sound's tuning is kept under: its track. A variant of it, and a pass of a way, are the sound. */
export function soundTuned(sampleId: number): string {
  return brushTrackName(listedSampleId(sampleId))
}

/** A tuning as something is played in it. `own` says that it is its own and not the piece's. */
export type TunedAs = KeyTuning & { own?: true }

/** What is needed of a piece to say which tuning anything in it is in. */
export interface PieceTunings {
  piece: KeyTuning
  own: OwnTunings
}

/** The tuning of what is kept under `holder`: its own on its own root or the piece's, else the piece's whole. */
export function tunedAs({ piece, own }: PieceTunings, holder: string): TunedAs {
  const its = own[holder]
  return its ? { tuning: its.tuning, root: its.root ?? piece.root, own: true } : piece
}

/** The tuning a sound is played in. A variant of it and a pass of a way are asked by their own ids. */
export const soundTunedAs = (tunings: PieceTunings, sampleId: number): TunedAs => tunedAs(tunings, soundTuned(sampleId))

/** A piece in Equal, in all of it. */
export const EQUAL_TUNINGS: PieceTunings = Object.freeze({ piece: EQUAL_TUNING, own: NO_OWN_TUNINGS })

/** The tunings a document says. */
export function tuningsOf(score: Score): PieceTunings {
  const entry = score.meta?.[TUNING_META]
  return {
    piece: { tuning: tuningFrom(entry), root: tuningRootFrom(entry) ?? scaleLockFrom(score.meta?.[KEY_META]).root },
    own: ownTuningsFrom(score.meta?.[TUNINGS_META]),
  }
}

const isObject = (value: unknown): value is JsonObject => typeof value === 'object' && value !== null && !Array.isArray(value)

/** The entry of the own tunings, read. One this build does not know by name is as if it were not there, and stays where it is kept. */
export function ownTuningsFrom(entry: JsonValue | undefined): OwnTunings {
  if (!isObject(entry)) return NO_OWN_TUNINGS
  const read: Record<string, OwnTuning> = {}
  for (const [holder, value] of Object.entries(entry)) {
    if (!isObject(value) || !isKeyTuningId(value.name)) continue
    const root = tuningRootFrom(value)
    read[holder] = {
      tuning: value.name,
      ...(root === null ? {} : { root }),
      ...(value.preset === true ? { preset: true as const } : {}),
    }
  }
  return Object.keys(read).length > 0 ? read : NO_OWN_TUNINGS
}

/** The entry with what `holder` has changed to `next`, or taken out with null. What else is in it stays as it came. Null for an entry with nothing in it. */
export function withOwnTuning(entry: JsonValue | undefined, holder: string, next: OwnTuning | null): JsonObject | null {
  const { [holder]: _was, ...others } = isObject(entry) ? entry : {}
  const kept: JsonObject = next
    ? {
        ...others,
        [holder]: {
          name: next.tuning,
          ...(next.root === undefined ? {} : { root: next.root }),
          ...(next.preset ? { preset: true } : {}),
        },
      }
    : others
  return Object.keys(kept).length > 0 ? kept : null
}

export function sameOwnTuning(a: OwnTuning | null | undefined, b: OwnTuning | null | undefined): boolean {
  if (!a || !b) return !a && !b
  return a.tuning === b.tuning && a.root === b.root && a.preset === b.preset
}

/** Whether two pieces tune everything alike. By name, in any order. */
export function sameTunings(a: PieceTunings, b: PieceTunings): boolean {
  if (a === b) return true
  if (a.piece.tuning !== b.piece.tuning || a.piece.root !== b.piece.root) return false
  if (a.own === b.own) return true
  const holders = Object.keys(a.own)
  return holders.length === Object.keys(b.own).length && holders.every((holder) => sameOwnTuning(a.own[holder], b.own[holder]))
}

/**
 * What a tuning does to something that plays:
 * - `notes`: its notes are tuned;
 * - `whole-keys`: it plays whole keys alone, so each note goes to the nearest;
 * - `drums`: its keys are drums, which are never tuned;
 * - `none`: it has no notes (a file, a take, effects alone).
 */
export type Tunes = 'notes' | 'whole-keys' | 'drums' | 'none'

/** What a tuning does to an instrument. A hosted plug-in is sent keys, so it plays whole keys. */
export function tunesInstrument(instrumentId: string, hosted: boolean): Tunes {
  if (isKitInstrument(instrumentId)) return 'drums'
  return hosted || WHOLE_KEY_INSTRUMENTS.includes(instrumentId) ? 'whole-keys' : 'notes'
}

/** What a tuning does to a painted sound: `made` is its recipe where it was made in the app. */
export function tunesSound(sampleId: number, made: MadeSound | undefined): Tunes {
  if (made) {
    const { instrument } = made.patch
    if (!instrument || made.notes.length === 0 || (made.generated && !made.generated.pitched)) return 'none'
    return tunesInstrument(instrument.deviceId, false)
  }
  const sound = factorySample(sampleId)?.sound
  return sound ? tunesFactorySound(sound) : 'none'
}

/** The instruments that make weather and not notes. */
const WEATHER: readonly string[] = ['atmosphere', 'outdoors']

function tunesFactorySound(sound: FactorySound): Tunes {
  if (sound.kit) return 'drums'
  const instrument = factoryInstrument(sound)?.deviceId
  if (instrument === undefined || WEATHER.includes(instrument)) return 'none'
  return tunesInstrument(instrument, false)
}

/** The instrument a sound of the bank is played on. One made from another sound's audio is played on that one's. */
function factoryInstrument(sound: FactorySound): PatchDevice | undefined {
  const from = sound.source === undefined ? undefined : factorySound(sound.source)
  if (from) return factoryInstrument(from)
  const patch = typeof sound.patch === 'string' ? factoryPreset(sound.patch) : sound.patch
  return patch?.instrument
}

/** The instrument a painted sound is played on, where it is played on one: `made` is its recipe where it was made in the app. */
export function instrumentOfSound(sampleId: number, made: MadeSound | undefined): PatchDevice | undefined {
  if (made) return made.patch.instrument
  const sound = factorySample(sampleId)?.sound
  return sound && factoryInstrument(sound)
}
