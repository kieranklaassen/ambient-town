// A tuning to hear before it is taken: a chord, or a scale over its root, on
// the instrument it would tune or on a plain tone (docs/tuning.md).
//
// The notes are tuned here, by the `tuneKey` the keys and every render go
// through, and played at the pitch that gives. So what is heard is what the
// tuning does, By ear's own root for each chord included, and a render in
// Equal and one in any other tuning are told apart by their notes alone.
//
// The plain tone is made here too: eight partials that fall away evenly, held
// as long as the note. Two of them on a pure third stand still, and on a wide
// one they beat, which a sine does not show and a slow pad hides. It is also
// what is heard where the instrument plays whole keys, or drums, or a sample.
//
// Pure: no React, no AudioContext, so a worker renders it too.

import type { PatchDevice, PlanarAudio } from '@kieranklaassen/live-mix'
import {
  FACTORY_PEAK_DB,
  KEY_TUNING_KEYS,
  KEY_TUNING_SCALES,
  SAMPLE_DEVICE_IDS,
  peakOf,
  renderPatch,
  tuneKey,
  type KeyTuning,
  type KeyTuningId,
  type PhraseNote,
} from '@kieranklaassen/live-mix/dsp'

import { BUILT_IN_INSTRUMENT } from './arrangement-score'
import { describeFactoryDevice, sinePhrase, type FactoryRenderContext } from './factory'
import { INSTRUMENT_KEY_GAIN } from './key-gain'
import { ZONE_INSTRUMENT } from './made-instruments'
import { tunesInstrument } from './own-tuning'
import { SCALES, type ScaleId } from './play-tools'

/** What a tuning is heard on: a chord held on the root, or the scale up and down over the root. */
export type TuningHeard = 'chord' | 'scale'

export interface TuningPhraseAsk {
  heard: TuningHeard
  tuning: KeyTuningId
  /** The pitch class it is set on. */
  root: number
  /** The piece's scale: what is played where the tuning is not laid on keys of its own. */
  scale: ScaleId
}

/** A note of the phrase before it is tuned: a key, and how loud it is beside the others. */
interface Step {
  atSec: number
  durSec: number
  key: number
  share: number
  /** The root of its chord, as a pitch class. */
  chordRoot: number
}

/** The keys above the root the melody of a tuning goes over, where neither its set nor its scale says so. */
const MELODY_KEYS: Partial<Record<KeyTuningId, readonly number[]>> = {
  hijaz: [0, 1, 4, 5, 7, 8, 10],
  saba: [0, 2, 3, 4, 7, 8, 10],
}

/** The chord on the root that shows what a tuning is for, where a triad of the scale does not. */
const CHORD_KEYS: Partial<Record<KeyTuningId, readonly number[]>> = {
  blue: [0, 4, 7, 10],
  // Its thirds are neither major nor minor: the second, the fifth and the seventh overtone's place are what it is made of.
  sevens: [0, 2, 7, 9],
  neutral: [0, 4, 7, 11],
  overtones: [0, 4, 7, 10],
  undertones: [0, 3, 7, 10],
}

const setKeys = (tuning: KeyTuningId): readonly number[] | undefined =>
  (KEY_TUNING_KEYS as Partial<Record<KeyTuningId, readonly number[]>>)[tuning]

const stepsOf = (scale: ScaleId): readonly number[] => (SCALES.find(({ id }) => id === scale) ?? SCALES[0]).steps

/** What a chord or a scale in a tuning goes by among everything that can be heard before it is taken. */
export function tuningHeardId(ask: TuningPhraseAsk, plain: boolean): string {
  return `tuning:${ask.heard}:${ask.tuning}@${ask.root}:${ask.scale}:${plain ? 'plain' : 'instrument'}`
}

/** The keys above the root a tuning's melody goes over: the ones it is laid on, else its own scale's, else the piece's. */
export function tuningScale(tuning: KeyTuningId, scale: ScaleId): readonly number[] {
  return setKeys(tuning) ?? MELODY_KEYS[tuning] ?? stepsOf(KEY_TUNING_SCALES[tuning] ?? scale)
}

/** The keys above the root a tuning is made for; null for one that tunes all twelve. */
export function tuningLaidOn(tuning: KeyTuningId): readonly number[] | null {
  const scale = KEY_TUNING_SCALES[tuning]
  return setKeys(tuning) ?? MELODY_KEYS[tuning] ?? (scale ? stepsOf(scale) : null)
}

/** The chord a tuning is heard on, as keys above the root. */
export function tuningChord(tuning: KeyTuningId, scale: ScaleId): readonly number[] {
  const own = CHORD_KEYS[tuning]
  if (own) return own
  const keys = tuningScale(tuning, scale)
  const third = [4, 3, 5].find((key) => keys.includes(key)) ?? keys[1] ?? 4
  const fifth = [7, 6, 8].find((key) => keys.includes(key)) ?? 7
  return [0, third, fifth, 12]
}

/** How far apart the notes of a chord come in: near enough to be one chord, and each is heard to join. */
const ROLL_SEC = 0.12
const CHORD_SEC = 3.6
/** How long each of By ear's two chords is held. */
const MOVED_CHORD_SEC = 2.6
const STEP_SEC = 0.44
/** What rings on after the last note ends. */
const TAIL_SEC = 0.9

/** The low key of a root: between F♯ under middle C's octave and the F over it, so no root is far from another. */
function lowKey(root: number): number {
  const pitchClass = ((Math.round(root) % 12) + 12) % 12
  return pitchClass > 5 ? 36 + pitchClass : 48 + pitchClass
}

function chordSteps(low: number, root: number, keys: readonly number[], atSec: number, durSec: number, over = 0): Step[] {
  const chordRoot = (root + over) % 12
  return [low + over, ...keys.map((key) => low + 12 + over + key)].map((key, index) => ({
    atSec: atSec + index * ROLL_SEC,
    durSec: durSec - index * ROLL_SEC,
    key,
    share: index === 0 ? 0.9 : 0.75,
    chordRoot,
  }))
}

function phraseSteps({ heard, tuning, root, scale }: TuningPhraseAsk): Step[] {
  const low = lowKey(root)
  if (heard === 'chord') {
    const chord = tuningChord(tuning, scale)
    // By ear is a tuning of chords that move: on one chord alone it is Just.
    if (tuning !== 'by-ear') return chordSteps(low, root, chord, 0, CHORD_SEC)
    const minor = !stepsOf(scale).includes(4)
    return [
      ...chordSteps(low, root, chord, 0, MOVED_CHORD_SEC),
      ...chordSteps(low, root, minor ? [0, 4, 7] : [0, 3, 7], MOVED_CHORD_SEC, MOVED_CHORD_SEC, minor ? 8 : 9).map((step) => ({ ...step, key: step.key - 12 })),
    ]
  }
  const up = [...tuningScale(tuning, scale), 12]
  const line = [...up, ...up.slice(0, -1).reverse()]
  return [
    { atSec: 0, durSec: line.length * STEP_SEC + 0.6, key: low, share: 0.45, chordRoot: root },
    ...line.map((key, index) => ({
      atSec: index * STEP_SEC,
      durSec: index === line.length - 1 ? 1 : STEP_SEC * 0.95,
      key: low + 12 + key,
      share: 0.9,
      chordRoot: root,
    })),
  ]
}

/** One note of the phrase as the picture lights it: which of the twelve keys above the root sounds, and when. */
export interface TuningStep {
  atSec: number
  endSec: number
  /** Keys above the root of the tuning, 0 to 11. */
  step: number
  /** It is the low root under the line. */
  drone: boolean
}

export function tuningSteps(ask: TuningPhraseAsk): TuningStep[] {
  return phraseSteps(ask).map(({ atSec, durSec, key, share }, index) => ({
    atSec,
    endSec: atSec + durSec,
    step: (((key - ask.root) % 12) + 12) % 12,
    drone: ask.heard === 'scale' && index === 0 && share < 0.5,
  }))
}

/** The phrase, tuned: each note at the pitch its key has in the tuning. */
export function tuningPhrase(ask: TuningPhraseAsk): { notes: PhraseNote[]; durationSec: number } {
  const steps = phraseSteps(ask)
  const notes = steps.map(({ atSec, durSec, key, share, chordRoot }) => {
    const against: KeyTuning = { tuning: ask.tuning, root: ask.root, chordRoot }
    return { atSec, durSec, note: tuneKey(key, against), gain: INSTRUMENT_KEY_GAIN * share }
  })
  return { notes, durationSec: Math.max(...steps.map(({ atSec, durSec }) => atSec + durSec)) + TAIL_SEC }
}

/** Beds of air, noise and weather with a pitch somewhere in them: a tuning reaches it, and a chord on one says little of the tuning. */
const MOSTLY_AIR: readonly string[] = ['atmosphere', 'outdoors', 'coloured-noise', 'breath-pacer']

/** Whether a tuning can be heard on an instrument by itself: it plays between the keys with a pitch that is plain to hear, and needs no sound to play. */
export function hearsTunings(instrumentId: string, hosted: boolean): boolean {
  return (
    tunesInstrument(instrumentId, hosted) === 'notes' &&
    !SAMPLE_DEVICE_IDS.has(instrumentId) &&
    instrumentId !== ZONE_INSTRUMENT &&
    !MOSTLY_AIR.includes(instrumentId) &&
    describeFactoryDevice(instrumentId) !== undefined
  )
}

/** A slow instrument speaks at once in a phrase: its notes would run into each other, and their pitch with them. */
const QUICK: Record<TuningHeard, { attack: number; release: number }> = {
  chord: { attack: 0.25, release: 0.8 },
  scale: { attack: 0.02, release: 0.3 },
}

/** The instrument as the phrase plays it: as it is set, with its attack and its release no longer than the notes can bear. */
export function phraseInstrument(instrument: PatchDevice, heard: TuningHeard): PatchDevice {
  const descriptor = describeFactoryDevice(instrument.deviceId)
  if (!descriptor) return instrument
  const preset = instrument.preset === undefined ? undefined : descriptor.presets?.[instrument.preset]
  const params: Record<string, number> = { ...instrument.params }
  for (const [name, longest] of Object.entries(QUICK[heard])) {
    const spec = descriptor.params[name]
    if (!spec) continue
    const set = params[name] ?? (typeof preset?.[name] === 'number' ? preset[name] : spec.default)
    if (set > longest) params[name] = Math.max(spec.min, longest)
  }
  return { ...instrument, params }
}

const PARTIALS = [1, 0.5, 0.36, 0.27, 0.2, 0.15, 0.11, 0.08]
const PLAIN_ATTACK_SEC = 0.02
const PLAIN_RELEASE_SEC = 0.25

/** The phrase on the plain tone. */
export function renderPlainTone(notes: readonly PhraseNote[], durationSec: number, sampleRate: number): PlanarAudio {
  const out = new Float32Array(Math.round(durationSec * sampleRate))
  for (const { atSec, durSec, note, gain = 1 } of notes) {
    const from = Math.round(atSec * sampleRate)
    const hold = Math.round(durSec * sampleRate)
    const attack = PLAIN_ATTACK_SEC * sampleRate
    const release = PLAIN_RELEASE_SEC * sampleRate
    const end = Math.min(out.length - from, hold + Math.round(release))
    const hz = 440 * 2 ** ((note - 69) / 12)
    PARTIALS.forEach((level, index) => {
      const partial = hz * (index + 1)
      if (partial > sampleRate * 0.45) return
      const turn = (2 * Math.PI * partial) / sampleRate
      for (let frame = 0; frame < end; frame += 1) {
        const envelope = Math.min(1, frame / attack) * (frame < hold ? 1 : 1 - (frame - hold) / release)
        out[from + frame] += Math.sin(turn * frame) * level * gain * envelope
      }
    })
  }
  return { sampleRate, channels: [out, out.slice()] }
}

/** The loudest a phrase gets on average, in dBFS: held tones are louder at one peak than a phrase of a preset is, so they are brought to a level and not to a peak. */
export const TUNING_LEVEL_DB = -22
const LEVEL_WINDOW_SEC = 0.4

/** Brings audio to the level a tuning is heard at, in place, and never over the peak of the other previews. */
function levelled(audio: PlanarAudio): PlanarAudio {
  const { channels, sampleRate } = audio
  const window = Math.max(1, Math.round(LEVEL_WINDOW_SEC * sampleRate))
  let loudest = 0
  for (let from = 0; from < (channels[0]?.length ?? 0); from += window) {
    let sum = 0
    let count = 0
    for (const channel of channels) {
      const end = Math.min(channel.length, from + window)
      for (let frame = from; frame < end; frame += 1) sum += channel[frame] ** 2
      count += end - from
    }
    loudest = Math.max(loudest, Math.sqrt(sum / Math.max(1, count)))
  }
  const peak = peakOf(channels)
  if (!(loudest > 0) || !(peak > 0)) return audio
  const gain = Math.min(10 ** (TUNING_LEVEL_DB / 20) / loudest, 10 ** (FACTORY_PEAK_DB / 20) / peak)
  for (const channel of channels) for (let frame = 0; frame < channel.length; frame += 1) channel[frame] *= gain
  return audio
}

/** The phrase on `instrument` with nothing after it, or on the plain tone where there is none. */
export async function renderTuningPhrase(
  ask: TuningPhraseAsk,
  instrument: PatchDevice | null,
  context: FactoryRenderContext,
): Promise<PlanarAudio> {
  const { notes, durationSec } = tuningPhrase(ask)
  if (!instrument) return levelled(renderPlainTone(notes, durationSec, context.sampleRate))
  const phrase = { notes }
  const played = await renderPatch(
    { id: 'tuning', name: 'Tuning', description: '', category: 'pad', instrument: phraseInstrument(instrument, ask.heard), effects: [] },
    {
      ...context,
      describe: describeFactoryDevice,
      phrase: instrument.deviceId === BUILT_IN_INSTRUMENT ? sinePhrase(phrase) : phrase,
      durationSec,
      fadeOutSec: 0.25,
    },
  )
  // An instrument that says nothing at these keys is heard on the plain tone all the same.
  if (!(peakOf(played.channels) > 1e-4)) return levelled(renderPlainTone(notes, durationSec, context.sampleRate))
  return levelled(played)
}
