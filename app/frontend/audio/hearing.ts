// What a stretch of sound is, in numbers: how loud, where its energy sits,
// which tones stand out, how wide it is and how its level moves. It is what
// someone who cannot listen is handed in place of the speakers (an agent
// through `listen`, a test): a reading to set against the one from before a
// change, the way an ear compares before and after.
//
// The reading is taken as the sound arrives, a chunk at a time, and nothing of
// the sound is kept: a capture that runs for a minute on every channel of a
// piece costs what it costs for a second. A whole file is read the same way
// (`hear`).
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server state, and nothing that needs a window.

import { LoudnessAnalyzer, type PlanarAudio } from '@kieranklaassen/live-mix'
import { tuneKey, type KeyTuning } from '@kieranklaassen/live-mix/dsp'

import { EQUAL_TUNING, NOTE_NAMES } from './play-tools'

/** The parts of the spectrum a reading is given in, by the names a mix is talked about in. */
export const HEARING_BANDS = [
  { id: 'sub', fromHz: 20, toHz: 60 },
  { id: 'bass', fromHz: 60, toHz: 250 },
  { id: 'lowMid', fromHz: 250, toHz: 500 },
  { id: 'mid', fromHz: 500, toHz: 2000 },
  { id: 'highMid', fromHz: 2000, toHz: 4000 },
  { id: 'high', fromHz: 4000, toHz: 10_000 },
  { id: 'air', fromHz: 10_000, toHz: 20_000 },
] as const

export type HearingBand = (typeof HEARING_BANDS)[number]['id']

/** A sound that never rises above this is silence. */
export const HEARING_SILENCE_DB = -70

/** A tone that stands out of the sound around it. */
export interface HeardTone {
  hz: number
  /** The nearest note, as the keys name it with its octave: A3 is 220 Hz. */
  note: string
  /** How far the tone is from that note, in cents: above it when positive. */
  cents: number
  /** The level of the tone alone, dBFS. */
  db: number
}

export interface Heard {
  seconds: number
  /** Nothing in it rose above `HEARING_SILENCE_DB`. */
  silent: boolean
  /** The highest sample, dBFS. */
  peakDb: number
  /** Where the wave goes between two samples, dBFS; null where it was not measured. */
  truePeakDb: number | null
  /** The level over the whole stretch, both sides counted, dBFS. */
  averageDb: number
  /** The loudest and the quietest 400 ms of it, dBFS. */
  loudestDb: number
  quietestDb: number
  /** Loudness as a streaming service measures it (ITU-R BS.1770), LUFS; null where it was not measured or nothing passed the gate. */
  lufs: number | null
  /** The level of each band, dBFS: together they are `averageDb`. */
  bands: Record<HearingBand, number>
  /** Where the energy sits, Hz: the spectral centroid. */
  brightnessHz: number
  /** The tones that stand out, the loudest first; none in a sound that is all noise or all wash. */
  tones: HeardTone[]
  /**
   * Side energy over mid energy, dB: null is mono, or a sound on one side
   * only; 0 is as much apart as together, above 0 the sides work against
   * each other.
   */
  widthDb: number | null
  /** How alike the two sides are, 1 the same and -1 each other's opposite; null where one side is silent. */
  correlation: number | null
  /**
   * The right side's level over the left's, dB: above 0 the sound leans
   * right. Held to 60 either way, which is one side alone.
   */
  balanceDb: number
  /** The mean of the wave: a DC offset when far from zero. */
  dc: number
  /** How many samples stood at full scale or over it. */
  overs: number
  /** How many samples were no number at all (NaN, or without end): a broken effect. They are read as silence. */
  broken: number
  /** The level of each `stepSec` in turn, dBFS: how the sound moves. */
  overTime: { stepSec: number; db: number[] }
}

export interface HearingOptions {
  /**
   * The length of the window the spectrum is read from, a power of two. The
   * longer it is the closer two tones may lie and still be told apart, and
   * the more a reading costs. Default 16384: a third of a second at 48 kHz,
   * and a tone placed to a few cents.
   */
  fftSize?: number
  /** Measure loudness and true peak as well (BS.1770). Default true. */
  loudness?: boolean
  /** Look for the tones that stand out. Default true. */
  tones?: boolean
  /**
   * The sound begins with what is added first, out of silence: its first
   * instant then counts in full, as the click of a hit must. Without it what
   * is added is a stretch cut out of a sound that was already going, and its
   * first tenth of a second is faded in, so that the cut itself is not read
   * as a click. Default false.
   */
  begins?: boolean
  /** The sound ends with what was added last, in the same way. Default false. */
  ends?: boolean
}

const toDb = (level: number): number => (level > 0 ? 20 * Math.log10(level) : -Infinity)
const powerDb = (power: number): number => (power > 0 ? 10 * Math.log10(power) : -Infinity)

/** How often the level is taken: the hop the loudest and quietest stretch and the level over time are made of. */
const HOP_SEC = 0.1
/** The stretch `loudestDb` and `quietestDb` are read over, in hops: 400 ms, as a momentary meter has it. */
const WINDOW_HOPS = 4
/** The most points the level over time is given in. */
const MAX_STEPS = 12
/** The lowest and the highest tone looked for. */
const TONE_FROM_HZ = 30
const TONE_TO_HZ = 16_000
/** How far a tone stands above the sound either side of it, dB: over many windows, and over few, where chance alone throws up peaks. */
const TONE_STANDS_OUT_DB = 12
const TONE_STANDS_OUT_FEW_DB = 18
const FEW_WINDOWS = 4
/** How far under the loudest tone a tone may be and still be named. */
const TONE_RANGE_DB = 30
const MAX_TONES = 6
/** The bins either side of a peak that are the peak itself: the main lobe of the window. */
const LOBE_BINS = 3
/** How far either side of a tone the sound it is set against is taken from: three semitones. */
const AROUND_RATIO = 2 ** (3 / 12)
/** Side energy this far under the mid is none: the sound is mono. As far over it is all side, and read as that. */
const MONO_DB = -60
/** One side this far under the other is not there: the sound is on one side only. */
const ONE_SIDE_DB = 60
/** The spectrum is read from here up: under it lies nothing that is heard, and a DC offset. */
const SPECTRUM_FROM_HZ = 20

/** A transform of one size, with its tables made once. */
class Fft {
  private readonly cos: Float64Array
  private readonly sin: Float64Array
  private readonly swap: Uint32Array

  constructor(readonly size: number) {
    if (size < 2 || (size & (size - 1)) !== 0) throw new Error(`An FFT of ${size} points: the size must be a power of two.`)
    this.cos = new Float64Array(size / 2)
    this.sin = new Float64Array(size / 2)
    for (let i = 0; i < size / 2; i += 1) {
      this.cos[i] = Math.cos((-2 * Math.PI * i) / size)
      this.sin[i] = Math.sin((-2 * Math.PI * i) / size)
    }
    this.swap = new Uint32Array(size)
    for (let i = 1, j = 0; i < size; i += 1) {
      let bit = size >> 1
      for (; j & bit; bit >>= 1) j ^= bit
      j ^= bit
      this.swap[i] = j
    }
  }

  /** In place. */
  run(re: Float64Array, im: Float64Array): void {
    const { size, cos, sin, swap } = this
    for (let i = 1; i < size; i += 1) {
      const j = swap[i]
      if (i < j) {
        const r = re[i]
        re[i] = re[j]
        re[j] = r
        const m = im[i]
        im[i] = im[j]
        im[j] = m
      }
    }
    for (let width = 2; width <= size; width <<= 1) {
      const half = width >> 1
      const stride = size / width
      for (let start = 0; start < size; start += width) {
        for (let k = 0; k < half; k += 1) {
          const c = cos[k * stride]
          const s = sin[k * stride]
          const a = start + k
          const b = a + half
          const tr = re[b] * c - im[b] * s
          const ti = re[b] * s + im[b] * c
          re[b] = re[a] - tr
          im[b] = im[a] - ti
          re[a] += tr
          im[a] += ti
        }
      }
    }
  }
}

const transforms = new Map<number, { fft: Fft; window: Float64Array }>()

/** The transform of a size and the Hann window that goes with it, made on first use and kept. */
function transformOf(size: number): { fft: Fft; window: Float64Array } {
  let made = transforms.get(size)
  if (!made) {
    const window = new Float64Array(size)
    for (let i = 0; i < size; i += 1) window[i] = 0.5 - 0.5 * Math.cos((2 * Math.PI * i) / size)
    made = { fft: new Fft(size), window }
    transforms.set(size, made)
  }
  return made
}

/** How many keys either side of the nearest equal one a tuning may have put a pitch on: a gamelan tuning moves a key more than a step. */
const TUNED_REACH = 2
/** Two tuned pitches closer than this, in keys, are one pitch. */
const SAME_PITCH = 1e-9

/**
 * The whole key a frequency is heard as, and how far off that key's pitch it
 * is, in cents: the key whose pitch in `tuning` is nearest it (Equal when none
 * is given, where that is the nearest key). It compares against tuned pitches,
 * so a quarter tone of Rast falls on its key and not between two. Where a
 * tuning puts two keys on one pitch (a gamelan tuning has fewer tones than
 * keys), the one `prefer` names wins, and then the nearer on the keyboard.
 */
export function heardKey(
  hz: number,
  tuning: KeyTuning = EQUAL_TUNING,
  prefer: (key: number) => boolean = () => false,
): { key: number; cents: number } {
  const exact = 69 + 12 * Math.log2(hz / 440)
  let key = Math.round(exact)
  let pitch = key
  if (tuning.tuning !== 'equal') {
    const nearest = key
    let off = Infinity
    for (let other = nearest - TUNED_REACH; other <= nearest + TUNED_REACH; other += 1) {
      const at = tuneKey(other, tuning)
      const otherOff = Math.abs(exact - at)
      const tie = Math.abs(otherOff - off) < SAME_PITCH
      const wins = tie
        ? prefer(other) !== prefer(key)
          ? prefer(other)
          : Math.abs(exact - other) < Math.abs(exact - key)
        : otherOff < off
      if (wins) {
        key = other
        pitch = at
        off = otherOff
      }
    }
  }
  // Never a zero with a minus sign before it.
  return { key, cents: Math.round((exact - pitch) * 100) || 0 }
}

/** A key's name with its octave, as the keys name it: 57 is A3. */
export function keyName(key: number): string {
  return `${NOTE_NAMES[((key % 12) + 12) % 12]}${Math.floor(key / 12) - 1}`
}

/**
 * The note a frequency is heard as, with its octave, and how far off it the
 * frequency is: the nearest key, or in a tuning the key whose tuned pitch is
 * nearest (`heardKey`).
 */
export function noteOf(
  hz: number,
  tuning?: KeyTuning,
  prefer?: (key: number) => boolean,
): { note: string; cents: number } {
  const { key, cents } = heardKey(hz, tuning, prefer)
  return { note: keyName(key), cents }
}

/**
 * Listens to a sound as it arrives. `add` takes the next of it, in chunks of
 * any length; `read` says what all of it so far came to, and may be asked
 * more than once.
 */
export class Hearing {
  readonly sampleRate: number
  private readonly fftSize: number
  private readonly fft: Fft
  private readonly window: Float64Array
  private readonly wantTones: boolean
  private readonly ends: boolean
  /** How much of the first window is the silence before a sound that begins. */
  private readonly lead: number
  private readonly loudness: LoudnessAnalyzer | null

  private frames = 0
  private peak = 0
  private overs = 0
  private sumLeft = 0
  private sumRight = 0
  private sumBoth = 0
  private sumMid = 0
  private sumSide = 0
  private sumWaveLeft = 0
  private sumWaveRight = 0
  private broken = 0

  // The level of each hop, as a mean square of both sides.
  private readonly hops: number[] = []
  private readonly hopFrames: number
  private hopSum = 0
  private hopFilled = 0

  // The last `fftSize` frames of each side, and the spectrum summed over every window read from them.
  // For a sound that begins, the first window is half empty: its first instant is then in the middle
  // of a window, where it counts in full, and not at the faded edge of one.
  private readonly left: Float64Array
  private readonly right: Float64Array
  private filled: number
  private readonly power: Float64Array
  private windows = 0
  private readonly re: Float64Array
  private readonly im: Float64Array

  constructor(sampleRate: number, options: HearingOptions = {}) {
    this.sampleRate = sampleRate
    this.fftSize = options.fftSize ?? 16_384
    const { fft, window } = transformOf(this.fftSize)
    this.fft = fft
    this.window = window
    this.wantTones = options.tones ?? true
    this.loudness = (options.loudness ?? true) ? new LoudnessAnalyzer(sampleRate) : null
    this.hopFrames = Math.max(1, Math.round(HOP_SEC * sampleRate))
    this.left = new Float64Array(this.fftSize)
    this.right = new Float64Array(this.fftSize)
    this.ends = options.ends ?? false
    this.lead = options.begins ? this.fftSize / 2 : 0
    this.filled = this.lead
    this.power = new Float64Array(this.fftSize / 2)
    this.re = new Float64Array(this.fftSize)
    this.im = new Float64Array(this.fftSize)
  }

  /** How much has been heard so far, in frames. */
  get heardFrames(): number {
    return this.frames
  }

  /** How much of what sounded before its first instant a reading that begins takes: half a window; none where it does not begin. */
  get leadFrames(): number {
    return this.lead
  }

  /**
   * What sounded right before the first instant, the last of it last. A
   * reading that begins takes it in place of the silence before a sound: a
   * sound that was going is then not cut where the listening starts, and one
   * that begins there still counts in full. It is no part of what is heard:
   * no level and no loudness counts it, and of the spectrum it is the rise of
   * the first window only. Less of it than the reading takes is faded in, so
   * that it does not begin with a cut itself. Said before anything is added;
   * after that, and to a reading that does not begin, it says nothing.
   */
  precede(left: Float32Array, right: Float32Array = left): void {
    if (this.frames > 0) return
    const count = Math.min(this.lead, left.length, right.length)
    const sound = (value: number) => (Number.isFinite(value) ? value : 0)
    for (let i = 0; i < count; i += 1) {
      const fade = count < this.lead ? 0.5 - 0.5 * Math.cos((Math.PI * (i + 0.5)) / count) : 1
      this.left[this.lead - count + i] = sound(left[left.length - count + i]) * fade
      this.right[this.lead - count + i] = sound(right[right.length - count + i]) * fade
    }
  }

  /** The next of the sound: its two sides, or one side for both. */
  add(left: Float32Array, right: Float32Array = left): void {
    const frames = Math.min(left.length, right.length)
    const half = this.fftSize / 2
    for (let i = 0; i < frames; i += 1) {
      let l = left[i]
      let r = right[i]
      if (!Number.isFinite(l) || !Number.isFinite(r)) {
        this.broken += 1
        if (!Number.isFinite(l)) l = 0
        if (!Number.isFinite(r)) r = 0
      }
      const high = Math.max(Math.abs(l), Math.abs(r))
      if (high > this.peak) this.peak = high
      if (high >= 1) this.overs += 1
      this.sumLeft += l * l
      this.sumRight += r * r
      this.sumBoth += l * r
      const mid = (l + r) / 2
      const side = (l - r) / 2
      this.sumMid += mid * mid
      this.sumSide += side * side
      this.sumWaveLeft += l
      this.sumWaveRight += r

      this.hopSum += (l * l + r * r) / 2
      this.hopFilled += 1
      if (this.hopFilled === this.hopFrames) {
        this.hops.push(this.hopSum / this.hopFrames)
        this.hopSum = 0
        this.hopFilled = 0
      }

      this.left[this.filled] = l
      this.right[this.filled] = r
      this.filled += 1
      if (this.filled === this.fftSize) {
        this.readWindow(this.fftSize, this.power)
        this.windows += 1
        // Windows overlap by half, so nothing is at the faded edge of every window it is in.
        this.left.copyWithin(0, half)
        this.right.copyWithin(0, half)
        this.filled = half
      }
    }
    this.frames += frames
    this.loudness?.process(left, right, frames)
  }

  /**
   * Adds the spectrum of the first `frames` in hand, both sides, to `power`.
   * With `toTheEnd` the window does not fade over its second half: what is in
   * hand is the last of a sound, and its last instant counts in full, as the
   * first instant of a sound that begins does at the middle of its window.
   */
  private readWindow(frames: number, power: Float64Array, toTheEnd = false): void {
    const { fftSize, window, re, im } = this
    const half = fftSize / 2
    for (const side of [this.left, this.right]) {
      for (let i = 0; i < fftSize; i += 1) {
        re[i] = i < frames ? side[i] * (toTheEnd && i >= half ? 1 : window[i]) : 0
        im[i] = 0
      }
      this.fft.run(re, im)
      for (let bin = 1; bin < fftSize / 2; bin += 1) power[bin] += re[bin] * re[bin] + im[bin] * im[bin]
    }
  }

  read(): Heard {
    const { frames, sampleRate } = this
    const seconds = frames / sampleRate
    const meanSquare = frames > 0 ? (this.sumLeft + this.sumRight) / 2 / frames : 0
    const peakDb = toDb(this.peak)

    // A sound shorter than one window still has a spectrum: what there is of it, the rest of the
    // window empty. And the last of a sound that ends is read in a window of its own, which rises
    // over what the window before it faded out and holds from there to the last instant. Into a
    // copy, so that listening can go on.
    let power = this.power
    let windows = this.windows
    if (windows === 0 ? this.filled > this.lead : this.ends) {
      power = this.power.slice()
      this.readWindow(this.filled, power, this.ends)
      windows += 1
    }

    // A steady offset is no sound: it is the lowest bin and the one beside it, and is left out of the
    // spectrum and of the level the spectrum is a share of.
    const dcLeft = frames > 0 ? this.sumWaveLeft / frames : 0
    const dcRight = frames > 0 ? this.sumWaveRight / frames : 0
    const moving = Math.max(0, meanSquare - (dcLeft * dcLeft + dcRight * dcRight) / 2)
    const binHz = sampleRate / this.fftSize
    const lowest = Math.max(2, Math.ceil(SPECTRUM_FROM_HZ / binHz))
    let all = 0
    for (let bin = 2; bin < power.length; bin += 1) all += power[bin]
    let total = 0
    let weighted = 0
    for (let bin = lowest; bin < power.length; bin += 1) {
      total += power[bin]
      weighted += power[bin] * bin * binHz
    }
    // What a bin's share of the spectrum is of the sound's own level: the bands then add up to `averageDb`.
    const scale = all > 0 ? moving / all : 0
    const bands = Object.fromEntries(
      HEARING_BANDS.map(({ id, fromHz, toHz }) => {
        let sum = 0
        const from = Math.max(lowest, Math.ceil(fromHz / binHz))
        const to = Math.min(power.length, Math.ceil(toHz / binHz))
        for (let bin = from; bin < to; bin += 1) sum += power[bin]
        return [id, powerDb(sum * scale)]
      }),
    ) as Record<HearingBand, number>

    const windowed: number[] = []
    for (let end = WINDOW_HOPS; end <= this.hops.length; end += 1) {
      let sum = 0
      for (let hop = end - WINDOW_HOPS; hop < end; hop += 1) sum += this.hops[hop]
      windowed.push(sum / WINDOW_HOPS)
    }
    // Shorter than one such stretch: the whole of it is both the loudest and the quietest there is.
    const loudest = windowed.length > 0 ? Math.max(...windowed) : meanSquare
    const quietest = windowed.length > 0 ? Math.min(...windowed) : meanSquare

    const perStep = Math.max(1, Math.ceil(this.hops.length / MAX_STEPS))
    const overTime: number[] = []
    for (let start = 0; start + perStep <= this.hops.length; start += perStep) {
      let sum = 0
      for (let hop = start; hop < start + perStep; hop += 1) sum += this.hops[hop]
      overTime.push(powerDb(sum / perStep))
    }

    const width = powerDb(this.sumSide) - powerDb(this.sumMid)
    const bothSound = this.sumLeft > 0 && this.sumRight > 0
    const eitherSounds = this.sumLeft > 0 || this.sumRight > 0
    const balance = eitherSounds
      ? Math.max(-ONE_SIDE_DB, Math.min(ONE_SIDE_DB, powerDb(this.sumRight) - powerDb(this.sumLeft)))
      : 0
    // On one side only there is nothing to be wide between.
    const oneSide = Math.abs(balance) >= ONE_SIDE_DB
    const measured = this.loudness?.read()

    return {
      seconds,
      silent: !(peakDb > HEARING_SILENCE_DB),
      peakDb,
      truePeakDb: measured ? toDb(measured.maxTruePeak) : null,
      averageDb: powerDb(meanSquare),
      loudestDb: powerDb(loudest),
      quietestDb: powerDb(quietest),
      lufs: this.loudness && Number.isFinite(this.loudness.integrated) ? this.loudness.integrated : null,
      bands,
      brightnessHz: total > 0 ? weighted / total : 0,
      tones: this.wantTones && scale > 0 ? tonesOf(power, windows, binHz, scale) : [],
      widthDb: this.sumSide > 0 && width > MONO_DB && !oneSide ? Math.min(width, -MONO_DB) : null,
      correlation: bothSound && !oneSide ? this.sumBoth / Math.sqrt(this.sumLeft * this.sumRight) : null,
      balanceDb: balance,
      dc: (dcLeft + dcRight) / 2,
      overs: this.overs,
      broken: this.broken,
      overTime: { stepSec: perStep * HOP_SEC, db: overTime },
    }
  }
}

/** The middle value of a few numbers. */
function median(values: number[]): number {
  if (values.length === 0) return 0
  const sorted = values.slice().sort((a, b) => a - b)
  const middle = sorted.length >> 1
  return sorted.length % 2 === 1 ? sorted[middle] : (sorted[middle - 1] + sorted[middle]) / 2
}

/**
 * The tones that stand out of a spectrum: the peaks that rise well above the
 * sound either side of them, each placed between its bins by the shape of
 * the peak, the loudest first.
 */
function tonesOf(power: Float64Array, windows: number, binHz: number, scale: number): HeardTone[] {
  const standsOut = 10 ** ((windows < FEW_WINDOWS ? TONE_STANDS_OUT_FEW_DB : TONE_STANDS_OUT_DB) / 10)
  const from = Math.max(LOBE_BINS + 1, Math.ceil(TONE_FROM_HZ / binHz))
  const to = Math.min(power.length - LOBE_BINS - 2, Math.floor(TONE_TO_HZ / binHz))
  const found: { hz: number; level: number }[] = []
  for (let bin = from; bin <= to; bin += 1) {
    const here = power[bin]
    if (!(here > 0) || !(here > power[bin - 1]) || !(here >= power[bin + 1])) continue
    // The sound either side of it: three semitones each way, and never fewer than a few bins, the peak's own left out.
    const reach = Math.max(LOBE_BINS + 5, Math.ceil(bin * (AROUND_RATIO - 1)))
    const around: number[] = []
    for (let other = Math.max(1, bin - reach); other <= Math.min(power.length - 1, bin + reach); other += 1) {
      if (Math.abs(other - bin) > LOBE_BINS) around.push(power[other])
    }
    if (!(here >= median(around) * standsOut)) continue
    // A peak that is the foot of a louder one beside it is that one's, not a tone.
    let lobe = 0
    let highest = 0
    for (let other = bin - LOBE_BINS; other <= bin + LOBE_BINS; other += 1) {
      highest = Math.max(highest, power[other])
      if (Math.abs(other - bin) <= 2) lobe += power[other]
    }
    if (highest > here) continue
    const before = Math.log(Math.max(power[bin - 1], Number.MIN_VALUE))
    const at = Math.log(here)
    const after = Math.log(Math.max(power[bin + 1], Number.MIN_VALUE))
    const curve = before - 2 * at + after
    const offset = curve < 0 ? Math.max(-0.5, Math.min(0.5, (0.5 * (before - after)) / curve)) : 0
    found.push({ hz: (bin + offset) * binHz, level: lobe * scale })
  }
  found.sort((a, b) => b.level - a.level)
  const floor = found.length > 0 ? found[0].level / 10 ** (TONE_RANGE_DB / 10) : 0
  return found
    .filter((tone) => tone.level >= floor)
    .slice(0, MAX_TONES)
    .map(({ hz, level }) => ({ hz, ...noteOf(hz), db: powerDb(level) }))
}

/** How much is handed to the reading at a time. */
const CHUNK_FRAMES = 16_384

/**
 * Reads a whole sound, or its first `maxSeconds`: its first two channels, or
 * the one it has on both sides. It begins and ends as the sound does, unless
 * told that it is a loop, which does neither.
 */
export function hear(audio: PlanarAudio, options: HearingOptions & { maxSeconds?: number } = {}): Heard {
  const left = audio.channels[0] ?? new Float32Array(0)
  const right = audio.channels[1] ?? left
  const frames = Math.min(left.length, Math.round((options.maxSeconds ?? Infinity) * audio.sampleRate))
  const hearing = new Hearing(audio.sampleRate, { begins: true, ends: frames === left.length, ...options })
  for (let at = 0; at < frames; at += CHUNK_FRAMES) {
    const end = Math.min(frames, at + CHUNK_FRAMES)
    hearing.add(left.subarray(at, end), right.subarray(at, end))
  }
  return hearing.read()
}
