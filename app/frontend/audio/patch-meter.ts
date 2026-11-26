// What a preset or a chain sounds like, in numbers. Whoever makes one from a
// description cannot listen to it (an agent, a test), so a made patch is
// tried the way the factory bank's are (live-mix docs/factory.md): a preset
// plays its category's phrase, a chain is fed a dry phrase, and what leaves
// the patch, at the level it leaves at, is read for level, attack, ring,
// brightness and width, and held to the limits the bank's own patches pass.
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server state, and nothing that needs a window: it also runs in a
// worker.

import type { Patch, PlanarAudio } from '@kieranklaassen/live-mix'
import {
  CHAIN_PREVIEW_INPUT_SECONDS,
  CHAIN_PREVIEW_PATCH,
  CHAIN_PREVIEW_PHRASE,
  renderPatch,
} from '@kieranklaassen/live-mix/dsp'

import {
  describeFactoryDevice,
  presetPhrase,
  type FactoryRenderContext,
  type PresetPatch,
} from './factory'

/** How long a trial is: the phrase, and what rings on after it. */
export const TRIAL_SECONDS = 12

/** A trial quieter than this at its peak is silence. */
export const TRIAL_SILENCE_DB = -70

/** What a trial runs on besides its own phrase. */
export interface TrialFeed {
  /** The sound a sample instrument (granular synth, sampler) plays. */
  sample?: PlanarAudio
  /** The sound a chain is fed, at the render's rate: its first six seconds. Without one a dry electric piano plays. */
  input?: PlanarAudio
}

/** A chain with nothing in it: its trial is the dry sound every chain is fed. */
export const DRY_CHAIN: Patch = {
  id: 'trial-dry',
  name: 'Dry',
  category: 'trial',
  description: 'What a chain is fed.',
  effects: [],
}

function isPreset(patch: Patch): patch is PresetPatch {
  return patch.instrument !== undefined
}

/** When the last note of a patch's trial is let go, or its input ends: what rings after that is the patch's own. */
export function trialReleaseSec(patch: Patch, feed: TrialFeed = {}): number {
  if (isPreset(patch)) {
    return presetPhrase(patch).notes.reduce((end, note) => Math.max(end, note.atSec + note.durSec), 0)
  }
  if (!feed.input) return CHAIN_PREVIEW_INPUT_SECONDS
  const seconds = (feed.input.channels[0]?.length ?? 0) / feed.input.sampleRate
  return Math.min(CHAIN_PREVIEW_INPUT_SECONDS, seconds)
}

/** The first six seconds of a sound, ended with a short fade so a chain's tail is heard and not a click. */
function trialInput(given: PlanarAudio): PlanarAudio {
  const frames = Math.round(CHAIN_PREVIEW_INPUT_SECONDS * given.sampleRate)
  return {
    sampleRate: given.sampleRate,
    channels: given.channels.map((channel) => {
      // The sound may already have been cut to six seconds before it got here: it is faded where it ends either way.
      const cut = channel.slice(0, frames)
      const fade = Math.min(cut.length, Math.round(0.05 * given.sampleRate))
      for (let i = 0; i < fade; i += 1) cut[cut.length - 1 - i] *= i / fade
      return cut
    }),
  }
}

/**
 * Twelve seconds of a patch as it leaves the patch, with no level correction
 * and no fade: a preset playing its category's phrase, or a chain fed six
 * seconds of sound and left to ring.
 */
export async function renderTrial(
  patch: Patch,
  context: FactoryRenderContext,
  feed: TrialFeed = {},
): Promise<PlanarAudio> {
  const options = { ...context, describe: describeFactoryDevice, durationSec: TRIAL_SECONDS }
  if (isPreset(patch)) {
    return renderPatch(patch, { ...options, phrase: presetPhrase(patch), sample: feed.sample })
  }
  const dry =
    feed.input ??
    (await renderPatch(CHAIN_PREVIEW_PATCH, {
      ...options,
      phrase: CHAIN_PREVIEW_PHRASE,
      durationSec: CHAIN_PREVIEW_INPUT_SECONDS,
    }))
  return renderPatch(patch, { ...options, sampleRate: dry.sampleRate, input: trialInput(dry) })
}

// Reading ---------------------------------------------------------------------------

export interface PatchReading {
  /** Sample peak, dBFS. */
  peakDb: number
  /** Level of the loudest 400 ms, dBFS. */
  loudestDb: number
  /** Seconds until the level first comes within 6 dB of its loudest 50 ms. */
  attackSec: number
  /**
   * Seconds the patch rings on once the last note is let go (or its input
   * has ended), until it is 40 dB under its loudest. Null when it still
   * rings where the trial ends: `ringsPastSec` then says how long that was.
   */
  ringSec: number | null
  ringsPastSec?: number
  /** Where the energy sits, Hz: the spectral centroid of the whole trial. */
  brightnessHz: number
  /**
   * Side energy over mid energy, dB: null is mono, 0 is as much apart as
   * together, and above 0 the sides work against each other (60 where there
   * is no mid at all), which thins out or goes silent on one speaker.
   */
  widthDb: number | null
  /** Mean of the left channel: a DC offset when far from zero. */
  dc: number
}

const toDb = (level: number): number => (level > 0 ? 20 * Math.log10(level) : -Infinity)

interface Turns {
  cos: Float64Array
  sin: Float64Array
}

/** What a transform of each size turns by: worked out the first time one is made, and kept. */
const turns = new Map<number, Turns>()

function turnsOf(size: number): Turns {
  let known = turns.get(size)
  if (!known) {
    const angle = (-2 * Math.PI) / size
    known = {
      cos: Float64Array.from({ length: size / 2 }, (_, k) => Math.cos(angle * k)),
      sin: Float64Array.from({ length: size / 2 }, (_, k) => Math.sin(angle * k)),
    }
    turns.set(size, known)
  }
  return known
}

function fft(re: Float64Array, im: Float64Array): void {
  const n = re.length
  for (let i = 1, j = 0; i < n; i += 1) {
    let bit = n >> 1
    for (; j & bit; bit >>= 1) j ^= bit
    j ^= bit
    if (i < j) {
      ;[re[i], re[j]] = [re[j], re[i]]
      ;[im[i], im[j]] = [im[j], im[i]]
    }
  }
  for (let size = 2; size <= n; size <<= 1) {
    const turn = turnsOf(size)
    for (let start = 0; start < n; start += size) {
      for (let k = 0; k < size / 2; k += 1) {
        const cos = turn.cos[k]
        const sin = turn.sin[k]
        const a = start + k
        const b = a + size / 2
        const tr = re[b] * cos - im[b] * sin
        const ti = re[b] * sin + im[b] * cos
        re[b] = re[a] - tr
        im[b] = im[a] - ti
        re[a] += tr
        im[a] += ti
      }
    }
  }
}

const FFT_SIZE = 4096

/** The spectral centroid of a sound, from windows a third of a second apart. */
function centroid(mono: Float32Array, sampleRate: number): number {
  let weighted = 0
  let total = 0
  const re = new Float64Array(FFT_SIZE)
  const im = new Float64Array(FFT_SIZE)
  const window = Float64Array.from({ length: FFT_SIZE }, (_, i) => 0.5 - 0.5 * Math.cos((2 * Math.PI * i) / FFT_SIZE))
  for (let start = 0; start + FFT_SIZE <= mono.length; start += FFT_SIZE * 4) {
    for (let i = 0; i < FFT_SIZE; i += 1) {
      re[i] = mono[start + i] * window[i]
      im[i] = 0
    }
    fft(re, im)
    for (let bin = 1; bin < FFT_SIZE / 2; bin += 1) {
      const power = re[bin] * re[bin] + im[bin] * im[bin]
      weighted += power * ((bin * sampleRate) / FFT_SIZE)
      total += power
    }
  }
  return total > 0 ? weighted / total : 0
}

/** The level of each `windowSec` of a sound, both sides counted. */
function envelope(left: Float32Array, right: Float32Array, sampleRate: number, windowSec: number): number[] {
  const hop = Math.max(1, Math.round(windowSec * sampleRate))
  const out: number[] = []
  for (let start = 0; start + hop <= left.length; start += hop) {
    let sum = 0
    for (let i = start; i < start + hop; i += 1) sum += (left[i] * left[i] + right[i] * right[i]) / 2
    out.push(Math.sqrt(sum / hop))
  }
  return out
}

const FINE_SEC = 0.05
/** A ring is over once the level is this far under the loudest it was. */
const RING_FLOOR = 0.01
/** Side energy this far under the mid is none: the sound is mono. As far over it is all side, and read as that. */
const MONO_DB = -60

/**
 * Reads a trial. `releaseSec` is when its last note was let go or its input
 * ended (`trialReleaseSec`): what sounds after that is counted as its ring.
 */
export function readTrial(audio: PlanarAudio, releaseSec: number): PatchReading {
  const [left, right = left] = audio.channels
  const frames = left.length
  const mid = new Float32Array(frames)
  let peak = 0
  let midPower = 0
  let sidePower = 0
  let sum = 0
  for (let i = 0; i < frames; i += 1) {
    const m = (left[i] + right[i]) / 2
    const s = (left[i] - right[i]) / 2
    mid[i] = m
    midPower += m * m
    sidePower += s * s
    sum += left[i]
    peak = Math.max(peak, Math.abs(left[i]), Math.abs(right[i]))
  }
  const fine = envelope(left, right, audio.sampleRate, FINE_SEC)
  const loudestFine = Math.max(...fine, 0)
  const attackIndex = fine.findIndex((value) => value >= loudestFine / 2)
  const loudest = Math.max(...envelope(left, right, audio.sampleRate, 0.4), 0)

  // The last stretch still above the floor: the ring ends where it does.
  let lastAbove = -1
  for (let index = fine.length - 1; index >= 0; index -= 1) {
    if (fine[index] > loudestFine * RING_FLOOR) {
      lastAbove = index
      break
    }
  }
  const stillRinging = loudestFine > 0 && lastAbove === fine.length - 1
  const durationSec = frames / audio.sampleRate
  const width = toDb(Math.sqrt(sidePower)) - toDb(Math.sqrt(midPower))

  return {
    peakDb: toDb(peak),
    loudestDb: toDb(loudest),
    attackSec: Math.max(0, attackIndex) * FINE_SEC,
    ...(stillRinging
      ? { ringSec: null, ringsPastSec: Math.max(0, durationSec - releaseSec) }
      : { ringSec: Math.max(0, (lastAbove + 1) * FINE_SEC - releaseSec) }),
    brightnessHz: centroid(mid, audio.sampleRate),
    widthDb: sidePower > 0 && width > MONO_DB ? Math.min(width, -MONO_DB) : null,
    dc: sum / Math.max(1, frames),
  }
}

/** What a chain did to the dry sound it was fed. */
export interface ChainEffect {
  /** How much louder (or, negative, quieter) the loudest 400 ms came out than it went in, dB. */
  levelChangeDb: number
  /** The brightness of the dry sound, to set the chain's against. */
  dryBrightnessHz: number
  /** The width of the dry sound. */
  dryWidthDb: number | null
  /** The largest difference between a sample out and the sample in: next to nothing when the chain does nothing. */
  difference: number
}

export function chainEffect(wet: PlanarAudio, dry: PlanarAudio, wetReading: PatchReading, dryReading: PatchReading): ChainEffect {
  let difference = 0
  const frames = Math.min(wet.channels[0].length, dry.channels[0].length)
  for (let channel = 0; channel < Math.min(wet.channels.length, dry.channels.length); channel += 1) {
    const out = wet.channels[channel]
    const into = dry.channels[channel]
    for (let i = 0; i < frames; i += 1) difference = Math.max(difference, Math.abs(out[i] - into[i]))
  }
  return {
    levelChangeDb: wetReading.loudestDb - dryReading.loudestDb,
    dryBrightnessHz: dryReading.brightnessHz,
    dryWidthDb: dryReading.widthDb,
    difference,
  }
}

// Limits ----------------------------------------------------------------------------

/** What the bank holds a preset to as it leaves the patch, so one preset is about as loud as the next. */
export const PRESET_LIMITS = { maxPeakDb: -3, minLoudestDb: -36, maxLoudestDb: -12, maxDc: 0.01 }
/** What the bank holds a chain to on the dry phrase. */
export const CHAIN_LIMITS = { maxPeakDb: -1, maxLevelChangeDb: 9, minDifference: 0.002, maxDc: 0.01 }

const one = (value: number): string => (Number.isFinite(value) ? value.toFixed(1) : 'no')

/**
 * Where a preset's reading is outside what the factory presets keep to, in
 * words someone can act on. Empty when it would pass as one of them.
 */
export function presetProblems(reading: PatchReading): string[] {
  const { maxPeakDb, minLoudestDb, maxLoudestDb, maxDc } = PRESET_LIMITS
  if (reading.peakDb < TRIAL_SILENCE_DB) {
    return ['Silent on its phrase: the notes may be outside the range the instrument sounds in, a level may be at 0, or an effect at full mix lets nothing through.']
  }
  const problems: string[] = []
  if (reading.peakDb > maxPeakDb) {
    problems.push(`Too loud: it peaks at ${one(reading.peakDb)} dBFS on a held chord, and the factory presets stay under ${maxPeakDb}. Turn the instrument's level or the last effect's output down.`)
  } else if (reading.loudestDb > maxLoudestDb) {
    problems.push(`Too loud: its loudest stretch is at ${one(reading.loudestDb)} dBFS, and the factory presets stay under ${maxLoudestDb}. Turn the instrument's level down.`)
  }
  if (reading.loudestDb < minLoudestDb) {
    problems.push(`Too quiet: its loudest stretch is at ${one(reading.loudestDb)} dBFS, and the factory presets are above ${minLoudestDb}. Turn the instrument's level up, or an effect's mix down if it swallows the sound.`)
  }
  if (Math.abs(reading.dc) >= maxDc) {
    problems.push(`It leaves a DC offset of ${reading.dc.toFixed(3)}: an effect is pushing the wave off centre (a drive or shaper with no filter after it).`)
  }
  return problems
}

/** Where a chain's reading is outside what the factory chains keep to. Empty when it would pass as one of them. */
export function chainProblems(reading: PatchReading, effect: ChainEffect): string[] {
  const { maxPeakDb, maxLevelChangeDb, minDifference, maxDc } = CHAIN_LIMITS
  if (reading.peakDb < TRIAL_SILENCE_DB) {
    return ['Nothing comes out of it: an effect at full mix lets nothing through, or a level is at 0.']
  }
  const problems: string[] = []
  if (effect.difference <= minDifference) {
    problems.push('It changes nothing that can be heard: what comes out is what went in. Raise a mix, or check that its effects are not bypassed.')
  }
  if (reading.peakDb > maxPeakDb) {
    problems.push(`Too loud: it peaks at ${one(reading.peakDb)} dBFS, and the factory chains stay under ${maxPeakDb}. Turn an output or a drive down.`)
  }
  if (Math.abs(effect.levelChangeDb) >= maxLevelChangeDb) {
    problems.push(`It makes the sound ${one(Math.abs(effect.levelChangeDb))} dB ${effect.levelChangeDb > 0 ? 'louder' : 'quieter'}: a chain should leave the level within ${maxLevelChangeDb} dB of what went in, so loading it does not jump.`)
  }
  if (Math.abs(reading.dc) >= maxDc) {
    problems.push(`It leaves a DC offset of ${reading.dc.toFixed(3)}: an effect is pushing the wave off centre.`)
  }
  return problems
}
