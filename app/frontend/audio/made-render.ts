// Checking and rendering what is made in the app (see made-sounds.ts): a
// patch is checked against the devices the app has before anything is kept,
// and a made sound is rendered offline from the same device modules the
// engine plays, like a factory sound. Boundary rule (plan KTD-8 / R16): this
// module imports nothing from Inertia, pages, or server state.

import { hasPreset, type DeviceDescriptor, type Patch, type PatchDevice, type PlanarAudio } from '@kieranklaassen/live-mix'
import {
  FACTORY_PEAK_DB,
  SAMPLE_DEVICE_IDS,
  generateSound,
  isKitInstrument,
  keyChord,
  renderGeneratedSound,
  renderPatch,
  type GeneratedSound,
  type KeyTuning,
  type PhraseNote,
} from '@kieranklaassen/live-mix/dsp'

import { BUILT_IN_INSTRUMENT } from './arrangement-score'
import { describeFactoryDevice, sinePhrase, type FactoryRenderContext } from './factory'
import type { MadeSound } from './made-sounds'
import { inheritedKey, ownKey } from './own-key'
import type { TunedAs } from './own-tuning'

/** True for a patch whose instrument plays a sample: its recipe needs a `source`. */
export function playsSample(patch: Pick<Patch, 'instrument'>): boolean {
  return patch.instrument !== undefined && SAMPLE_DEVICE_IDS.has(patch.instrument.deviceId)
}

// Checking a patch --------------------------------------------------------------

export interface PatchProblem {
  /** Where in the patch, e.g. `effects[1].params.mix`. */
  path: string
  message: string
}

type DescribeDevice = (deviceId: string) => DeviceDescriptor | undefined

function checkDevice(
  device: PatchDevice,
  path: string,
  slot: 'instrument' | 'effect',
  describe: DescribeDevice,
): PatchProblem[] {
  const descriptor = describe(device.deviceId)
  if (!descriptor) return [{ path: `${path}.deviceId`, message: `there is no device "${device.deviceId}"` }]
  const isInstrument = descriptor.category === 'instrument'
  if (slot === 'instrument' && !isInstrument) {
    return [{ path: `${path}.deviceId`, message: `"${device.deviceId}" is an effect, not an instrument` }]
  }
  if (slot === 'effect' && isInstrument) {
    return [{ path: `${path}.deviceId`, message: `"${device.deviceId}" is an instrument, not an effect` }]
  }
  const problems: PatchProblem[] = []
  if (device.preset !== undefined && !hasPreset(descriptor, device.preset)) {
    const names = Object.keys(descriptor.presets ?? {})
    problems.push({
      path: `${path}.preset`,
      message:
        names.length > 0
          ? `"${device.deviceId}" has no preset "${device.preset}"; it has ${names.map((name) => `"${name}"`).join(', ')}`
          : `"${device.deviceId}" has no presets`,
    })
  }
  for (const [name, value] of Object.entries(device.params ?? {})) {
    // Its own parameters only: `constructor` is on every object.
    const spec = ownKey(descriptor.params, name) ? descriptor.params[name] : undefined
    if (!spec && descriptor.dynamicParams) {
      // A hosted plug-in's parameters are only known once it is loaded: there is no name or range
      // to hold one to here, only that it is a number, under a name that is not every object's.
      if (inheritedKey(name)) {
        problems.push({ path: `${path}.params.${name}`, message: `"${name}" is not a name a parameter can have` })
      } else if (!Number.isFinite(value)) {
        problems.push({ path: `${path}.params.${name}`, message: `${value} is not a number` })
      }
    } else if (!spec) {
      problems.push({
        path: `${path}.params.${name}`,
        message: `"${device.deviceId}" has no parameter "${name}"; it has ${Object.keys(descriptor.params).join(', ')}`,
      })
    } else if (!Number.isFinite(value) || value < spec.min || value > spec.max) {
      problems.push({
        path: `${path}.params.${name}`,
        message: `${value} is outside ${spec.min}..${spec.max}${spec.unit ? ` ${spec.unit}` : ''}`,
      })
    }
  }
  return problems
}

/**
 * What is wrong with a patch, against the devices the app has: an unknown
 * device, an effect where the instrument goes, a preset or parameter the
 * device does not have, a value outside its range. Empty when it will load.
 * `describe` is where devices are looked up: the ones the app ships unless a
 * caller has more (the engine's list, with the desktop app's plug-ins). A
 * hosted plug-in's knobs pass as far as they can be held to anything here: a
 * channel takes them, and a preset or chain that names one does not load,
 * which is for its caller to refuse.
 */
export function checkPatch(
  patch: Pick<Patch, 'instrument' | 'effects'>,
  describe: DescribeDevice = describeFactoryDevice,
): PatchProblem[] {
  return [
    ...(patch.instrument ? checkDevice(patch.instrument, 'instrument', 'instrument', describe) : []),
    ...patch.effects.flatMap((effect, index) =>
      checkDevice(effect, `effects[${index}]`, 'effect', describe),
    ),
  ]
}

// Rendering ---------------------------------------------------------------------

export type MadeRenderContext = FactoryRenderContext & {
  /** The decoded `source`, at the render's sample rate when a chain processes it. */
  source?: PlanarAudio
  /** The piece's tuning its notes are played in (`madeKeyTuning`); absent or Equal, the notes as written. */
  keyTuning?: KeyTuning
}

// The generated sound behind each recipe, worked out once for each.
const generatedOf = new WeakMap<MadeSound, GeneratedSound | null>()

/**
 * The sound the generator gives for a generated recipe's seed, kind and key,
 * on the chord it is played on: the one it is numbered by, or, where that is
 * the key's diminished chord and the sound was made again in this key, the
 * plain chord it was moved to (`plainDegree` in generated-sounds.ts, which
 * keeps the number it had). The recipe's chord by name tells the two apart,
 * and a pass of a way keeps it. Null for a recipe that was not generated, or
 * plays another sound's audio.
 */
function generatedSoundOf(recipe: MadeSound): GeneratedSound | null {
  const known = generatedOf.get(recipe)
  if (known !== undefined) return known
  const from = recipe.generated
  let sound: GeneratedSound | null = null
  if (from && recipe.source === null) {
    const at = (degree: number) => generateSound({ seed: from.seed, kind: from.kind, degree, key: from.key })
    const own = at(from.degree)
    sound = keyChord(from.key, from.degree).fifth === 7 || own.chord === from.chord ? own : at((from.degree + 2) % 7)
  }
  generatedOf.set(recipe, sound)
  return sound
}

/** The root of the chord a generated sound is played on, as a pitch class; null for a sound that was not generated. */
export function generatedChordRoot(recipe: MadeSound): number | null {
  const sound = generatedSoundOf(recipe)
  return sound ? keyChord(sound.key, sound.degree).root : null
}

/**
 * The tuning a made sound's notes are played in when the piece is in `piece`
 * (its tuning and root): none where the tuning is Equal, or where the recipe
 * has no notes it would change (effects alone, a kit, whose keys are drums,
 * or weather with no pitch in it). Under By ear a generated sound is tuned
 * against its own chord; a sound made by hand has none to name, and is tuned
 * against the root of the piece.
 *
 * A patch can say a tuning of its own (`Patch.tuning`), and is then in that
 * one, on the root of `piece`, unless the piece says one for this very sound
 * (`TunedAs.own`), which goes before it.
 */
export function madeKeyTuning(recipe: MadeSound, piece: TunedAs | undefined): KeyTuning | undefined {
  const tuning = (piece?.own ? piece.tuning : (recipe.patch.tuning ?? piece?.tuning)) ?? 'equal'
  if (tuning === 'equal') return undefined
  const { instrument } = recipe.patch
  if (!instrument || isKitInstrument(instrument.deviceId) || recipe.notes.length === 0) return undefined
  if (recipe.generated && !recipe.generated.pitched) return undefined
  const plain = { tuning, root: piece?.root ?? 0 }
  if (tuning !== 'by-ear') return plain
  const chordRoot = generatedChordRoot(recipe)
  return chordRoot === null ? plain : { ...plain, chordRoot }
}

function sameNotes(a: readonly PhraseNote[], b: readonly PhraseNote[]): boolean {
  return a === b || JSON.stringify(a) === JSON.stringify(b)
}

/**
 * Render a made sound: its notes on its instrument, or its source through
 * its effects, looped without a seam when the recipe asks for it.
 */
export function renderMadeSound(sound: MadeSound, context: MadeRenderContext): Promise<PlanarAudio> {
  const { source, keyTuning, ...render } = context
  // Which tuning it is in has been settled (`madeKeyTuning`): its own is not laid on it once more.
  const patch = sound.patch.tuning === undefined ? sound.patch : { ...sound.patch, tuning: undefined }
  const shape = {
    ...render,
    describe: describeFactoryDevice,
    durationSec: sound.durationSec,
    skipSec: sound.skipSec || undefined,
    loopCrossfadeSec: sound.loopCrossfadeSec || undefined,
    fadeOutSec: sound.loopCrossfadeSec ? 0 : sound.fadeOutSec,
    normalizePeakDb: sound.peakDb,
  }
  if (!patch.instrument) {
    if (!source) throw new Error(`"${sound.name}" has no sound to run through its effects`)
    return renderPatch(patch, { ...shape, input: source })
  }
  if (playsSample(patch) && !source) {
    throw new Error(`"${sound.name}" has no sound for its ${patch.instrument.deviceId} to play`)
  }
  const tuning = keyTuning && keyTuning.tuning !== 'equal' ? keyTuning : undefined
  // A generated sound of steady tones is tuned as the generator renders it: each tone at its tuned
  // pitch and then a whole number of cycles in its loop again, so it still loops whole.
  const generated = tuning ? generatedSoundOf(sound) : null
  if (
    generated?.steady &&
    !source &&
    sound.peakDb === FACTORY_PEAK_DB &&
    patch.instrument.deviceId !== BUILT_IN_INSTRUMENT &&
    sameNotes(generated.phrase.notes, sound.notes)
  ) {
    return renderGeneratedSound(
      {
        ...generated,
        patch,
        phrase: { notes: sound.notes },
        durationSec: sound.durationSec,
        skipSec: sound.skipSec || undefined,
        loopCrossfadeSec: sound.loopCrossfadeSec || undefined,
        fadeOutSec: sound.fadeOutSec,
      },
      { ...render, describe: describeFactoryDevice, keyTuning: tuning },
    )
  }
  const phrase = { notes: sound.notes }
  return renderPatch(patch, {
    ...shape,
    sample: source,
    phrase: patch.instrument.deviceId === BUILT_IN_INSTRUMENT ? sinePhrase(phrase) : phrase,
    ...(tuning ? { keyTuning: tuning } : {}),
  })
}

/** How loud a render is: its peak and its level over the whole length, in dBFS. */
export function measureLevel(audio: PlanarAudio): { peakDb: number; rmsDb: number } {
  let peak = 0
  let sum = 0
  let frames = 0
  for (const channel of audio.channels) {
    for (let i = 0; i < channel.length; i += 1) {
      const value = Math.abs(channel[i])
      if (value > peak) peak = value
      sum += value * value
    }
    frames += channel.length
  }
  const db = (value: number) => (value > 0 ? 20 * Math.log10(value) : -Infinity)
  return { peakDb: db(peak), rmsDb: db(frames > 0 ? Math.sqrt(sum / frames) : 0) }
}

export const MADE_DEFAULT_PEAK_DB = FACTORY_PEAK_DB
