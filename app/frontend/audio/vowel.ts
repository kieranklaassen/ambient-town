// The vowel of one voice, read off a short window of sound: which way the
// mouth is shaped, from a closed "oo" to an open "ah" to a bright "ee". Pure
// DSP with no Web Audio in it, so it runs the same in a test, on the page and
// over a file.
//
// A mouth is a tube, and each shape of it rings at its own frequencies, the
// formants. The first two tell the vowels apart: the first rises as the jaw
// opens (oo 300 Hz, ah 750 Hz), the second as the tongue comes forward
// (oo 800 Hz, ee 2300 Hz). They are found by linear prediction: the window is
// taken down to about 11 kHz, its tilt is flattened, and the filter that best
// predicts each sample from the twelve or so before it is worked out
// (autocorrelation, Levinson and Durbin). The poles of that filter are the
// resonances; the two lowest sharp ones are the formants.
//
// A sung note is a row of harmonics, and a predictor fitted to it finds the
// harmonics as readily as the mouth. So with the pitch known, the window is
// first reduced to how loud each harmonic is, with a straight line between
// them: the shape of the mouth with the pitch taken out of it.
//
// What it cannot do: the harmonics are the only places the mouth's shape can
// be read at, so the higher the voice the less is known of it (two vowels a
// harmonic apart read alike, and above about 480 Hz nothing is read at all);
// a hum with the mouth shut has no vowel, and a hiss has no formants of this
// kind. The caller reads it only where there is a clear pitch, and smooths
// what it reads.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

/** The formants are read at about this rate: nothing that tells two vowels apart is above half of it. */
export const FORMANT_RATE = 11025
/** Where the first formant is looked for, in Hz. */
export const FORMANT_F1_MIN_HZ = 200
export const FORMANT_F1_MAX_HZ = 1150
/** Where the second is looked for, and how far above the first it has to be. */
export const FORMANT_F2_MAX_HZ = 3300
export const FORMANT_APART_HZ = 150
/** A resonance wider than this is the tilt of the voice, not a formant. */
export const FORMANT_MAX_WIDTH_HZ = 700
/** A resonance gives way to one this much narrower that stands within this far above it. */
export const FORMANT_SHARPER_SHARE = 0.85
export const FORMANT_SHARPER_WITHIN_HZ = 600
/** With the two lowest formants read as one (a dark vowel), the second is taken to be this far above it. */
export const FORMANT_MERGED_RATIO = 1.6
/** With the pitch known, the shape of the mouth is read off this many points between 0 Hz and half the rate. */
export const FORMANT_ENVELOPE_POINTS = 128
/** Above this pitch the harmonics are too far apart for the formants to be told. */
export const VOWEL_MAX_PITCH_HZ = 480

/** The two lowest resonances of the mouth, in Hz. */
export interface Formants {
  f1: number
  f2: number
}

/** A reader for windows of one length at one sample rate; it keeps its working memory between calls. */
export interface FormantReader {
  /** The rate the formants are read at, after the window is taken down. */
  readonly rate: number
  /** How many samples before it each sample is predicted from. */
  readonly order: number
  /**
   * The formants of a window, or null where none are found: silence, noise.
   * With the pitch of the voice the harmonics are smoothed into one another
   * first, so a harmonic is not taken for a formant.
   */
  read(window: Float32Array, pitchHz?: number): Formants | null
}

/**
 * A frequency on the Bark scale, where equal steps are heard as equally far
 * apart (Traunmüller): what two vowels are compared on.
 */
export function hzToBark(hz: number): number {
  return (26.81 * hz) / (1960 + hz) - 0.53
}

/** The roots of `z^n + c[1] z^(n-1) + … + c[n]` (Durand and Kerner), as real and imaginary parts. */
function rootsOf(coefficients: Float64Array, re: Float64Array, im: Float64Array): void {
  const order = coefficients.length - 1
  for (let index = 0; index < order; index += 1) {
    // Spread round a circle inside the unit one, off the real axis so no pair starts as mirror images.
    const angle = (2 * Math.PI * index) / order + 0.4
    re[index] = 0.9 * Math.cos(angle)
    im[index] = 0.9 * Math.sin(angle)
  }
  for (let pass = 0; pass < 120; pass += 1) {
    let moved = 0
    for (let index = 0; index < order; index += 1) {
      const zr = re[index]!
      const zi = im[index]!
      // The polynomial at this root, by Horner.
      let pr = 1
      let pi = 0
      for (let k = 1; k <= order; k += 1) {
        const nr = pr * zr - pi * zi + coefficients[k]!
        pi = pr * zi + pi * zr
        pr = nr
      }
      // Over the product of its distances to the others.
      let qr = 1
      let qi = 0
      for (let other = 0; other < order; other += 1) {
        if (other === index) continue
        const dr = zr - re[other]!
        const di = zi - im[other]!
        const nr = qr * dr - qi * di
        qi = qr * di + qi * dr
        qr = nr
      }
      const size = qr * qr + qi * qi
      if (!(size > 0)) continue
      const stepR = (pr * qr + pi * qi) / size
      const stepI = (pi * qr - pr * qi) / size
      re[index] = zr - stepR
      im[index] = zi - stepI
      moved = Math.max(moved, Math.abs(stepR), Math.abs(stepI))
    }
    if (moved < 1e-9) break
  }
}

/**
 * A reader for windows of `windowFrames` samples at `sampleRate`. The window
 * should be 30 ms or longer: three periods of a low voice.
 */
export function createFormantReader(windowFrames: number, sampleRate: number): FormantReader {
  const step = Math.max(1, Math.round(sampleRate / FORMANT_RATE))
  const rate = sampleRate / step
  const frames = Math.floor(windowFrames / step)
  // A pole pair for each thousand Hz there is room for, and one for the tilt.
  const order = Math.max(8, Math.min(20, Math.round(rate / 1000) + 2))
  // Taken down through a low-pass that ends where the lower rate can no longer carry it.
  const taps = step === 1 ? 1 : 8 * step + 1
  const lowpass = new Float64Array(taps)
  if (step === 1) lowpass[0] = 1
  else {
    const middle = (taps - 1) / 2
    let sum = 0
    for (let index = 0; index < taps; index += 1) {
      const at = index - middle
      const sinc = at === 0 ? 1 : Math.sin((Math.PI * at * 0.9) / step) / ((Math.PI * at * 0.9) / step)
      lowpass[index] = sinc * (0.5 + 0.5 * Math.cos((Math.PI * at) / (middle + 1)))
      sum += lowpass[index]!
    }
    for (let index = 0; index < taps; index += 1) lowpass[index]! /= sum
  }
  const shape = new Float64Array(frames)
  for (let index = 0; index < frames; index += 1) shape[index] = 0.54 - 0.46 * Math.cos((2 * Math.PI * index) / Math.max(1, frames - 1))
  const lowered = new Float64Array(frames)
  const samples = new Float64Array(frames)
  const levels = new Float64Array(Math.ceil((0.47 * rate) / 40) + 2)
  const envelope = new Float64Array(FORMANT_ENVELOPE_POINTS + 1)
  const turns = new Float64Array((order + 1) * (FORMANT_ENVELOPE_POINTS + 1))
  for (let lag = 0; lag <= order; lag += 1) {
    for (let point = 0; point <= FORMANT_ENVELOPE_POINTS; point += 1) {
      turns[lag * (FORMANT_ENVELOPE_POINTS + 1) + point] = Math.cos((Math.PI * point * lag) / FORMANT_ENVELOPE_POINTS)
    }
  }
  const lags = new Float64Array(order + 1)
  const predictor = new Float64Array(order + 1)
  const previous = new Float64Array(order + 1)
  const re = new Float64Array(order)
  const im = new Float64Array(order)
  const found: { hz: number; width: number }[] = []

  return {
    rate,
    order,
    read(window, pitchHz) {
      if (window.length < windowFrames || frames <= order * 2) return null
      const middle = (taps - 1) / 2
      for (let index = 0; index < frames; index += 1) {
        let sum = 0
        const centre = index * step
        for (let tap = 0; tap < taps; tap += 1) {
          const at = centre + tap - middle
          if (at >= 0 && at < windowFrames) sum += window[at]! * lowpass[tap]!
        }
        lowered[index] = sum
      }
      // The voice falls away towards the top: lifted, so the upper formant is not lost under the lower.
      for (let index = 0; index < frames; index += 1) {
        samples[index] = (lowered[index]! - 0.97 * (index > 0 ? lowered[index - 1]! : 0)) * shape[index]!
      }
      const harmonics = pitchHz !== undefined && pitchHz > 0 ? Math.floor((0.47 * rate) / pitchHz) : 0
      if (harmonics >= 4) {
        // How loud each harmonic of the voice is, and between them a straight line (in dB): the shape of the
        // mouth with the pitch taken out of it, so that a harmonic is not taken for a formant.
        for (let harmonic = 1; harmonic <= harmonics; harmonic += 1) {
          // Goertzel: the window against one frequency, with no sine worked out for each sample.
          const twice = 2 * Math.cos((2 * Math.PI * harmonic * pitchHz!) / rate)
          let one = 0
          let two = 0
          for (let index = 0; index < frames; index += 1) {
            const next = samples[index]! + twice * one - two
            two = one
            one = next
          }
          levels[harmonic] = Math.log(Math.max(0, one * one + two * two - twice * one * two) + 1e-30)
        }
        for (let point = 0; point <= FORMANT_ENVELOPE_POINTS; point += 1) {
          const at = Math.max(1, Math.min(harmonics, ((point / FORMANT_ENVELOPE_POINTS) * rate) / 2 / pitchHz!))
          const below = Math.min(harmonics - 1, Math.floor(at))
          envelope[point] = Math.exp(levels[below]! + (levels[below + 1]! - levels[below]!) * (at - below))
        }
        // What a window of that shape would match itself by, lag by lag.
        for (let lag = 0; lag <= order; lag += 1) {
          let sum = 0
          for (let point = 0; point <= FORMANT_ENVELOPE_POINTS; point += 1) {
            const edge = point === 0 || point === FORMANT_ENVELOPE_POINTS ? 0.5 : 1
            sum += edge * envelope[point]! * turns[lag * (FORMANT_ENVELOPE_POINTS + 1) + point]!
          }
          lags[lag] = sum
        }
      } else {
        for (let lag = 0; lag <= order; lag += 1) {
          let sum = 0
          for (let index = lag; index < frames; index += 1) sum += samples[index]! * samples[index - lag]!
          lags[lag] = sum
        }
      }
      if (!(lags[0]! > 1e-18)) return null
      // A little noise under it keeps the sums well behaved where the harmonics are few.
      lags[0]! *= 1.0001
      // Levinson and Durbin: the predictor of each order from the one before.
      predictor.fill(0)
      predictor[0] = 1
      let error = lags[0]!
      for (let at = 1; at <= order; at += 1) {
        let sum = lags[at]!
        for (let index = 1; index < at; index += 1) sum += predictor[index]! * lags[at - index]!
        const reflection = -sum / error
        previous.set(predictor)
        for (let index = 1; index < at; index += 1) predictor[index] = previous[index]! + reflection * previous[at - index]!
        predictor[at] = reflection
        error *= 1 - reflection * reflection
        if (!(error > 0)) return null
      }
      rootsOf(predictor, re, im)
      found.length = 0
      for (let index = 0; index < order; index += 1) {
        if (!(im[index]! > 0)) continue
        const radius = Math.hypot(re[index]!, im[index]!)
        if (!(radius > 0) || radius >= 1) continue
        const hz = (Math.atan2(im[index]!, re[index]!) * rate) / (2 * Math.PI)
        const width = (-Math.log(radius) * rate) / Math.PI
        if (width <= FORMANT_MAX_WIDTH_HZ) found.push({ hz, width })
      }
      found.sort((a, b) => a.hz - b.hz)
      const first = found.find((one) => one.hz >= FORMANT_F1_MIN_HZ && one.hz <= FORMANT_F1_MAX_HZ)
      if (!first) return null
      // The second is the next one up, unless that is a blurred one with a sharper one close above it:
      // between two formants that stand close together a third, wide resonance is often found.
      const above = found.filter((one) => one.hz >= first.hz + FORMANT_APART_HZ && one.hz <= FORMANT_F2_MAX_HZ)
      const second = above.find(
        (one) => !above.some((other) => other.hz > one.hz && other.hz <= one.hz + FORMANT_SHARPER_WITHIN_HZ && other.width < one.width * FORMANT_SHARPER_SHARE),
      )
      return { f1: first.hz, f2: second ? second.hz : first.hz * FORMANT_MERGED_RATIO }
    },
  }
}

/** One window's formants, for a caller with a single window to read. */
export function readFormants(window: Float32Array, sampleRate: number): Formants | null {
  return createFormantReader(window.length, sampleRate).read(window)
}

// Vowels ----------------------------------------------------------------------------

/** The vowels that can stand at either end of what the voice moves. */
export type VowelId = 'oo' | 'oh' | 'ah' | 'eh' | 'ee'

export const VOWEL_IDS: readonly VowelId[] = ['oo', 'oh', 'ah', 'eh', 'ee']

/**
 * Where each vowel stands for a grown voice, between the figures measured for
 * men and for women (Peterson and Barney; Hillenbrand). A voice of its own is
 * some way off these, which is what learning the two ends from it is for.
 */
export const VOWELS: Readonly<Record<VowelId, Formants & { label: string; as: string }>> = {
  oo: { label: 'OO', as: 'as in "moon"', f1: 320, f2: 820 },
  oh: { label: 'O', as: 'as in "more"', f1: 480, f2: 880 },
  ah: { label: 'A', as: 'as in "father"', f1: 760, f2: 1200 },
  eh: { label: 'E', as: 'as in "bed"', f1: 560, f2: 1850 },
  ee: { label: 'I', as: 'as in "see"', f1: 290, f2: 2300 },
}

/** One end of what the vowel moves: a vowel by name, or a sound that was learned from the voice. */
export type VowelEnd = VowelId | Formants

export function isVowelId(value: unknown): value is VowelId {
  return typeof value === 'string' && (VOWEL_IDS as readonly string[]).includes(value)
}

/** An end read back from where it was kept; null when it is neither a vowel nor two formants. */
export function vowelEndFrom(value: unknown): VowelEnd | null {
  if (isVowelId(value)) return value
  if (typeof value !== 'object' || value === null) return null
  const { f1, f2 } = value as { f1?: unknown; f2?: unknown }
  if (typeof f1 !== 'number' || typeof f2 !== 'number') return null
  if (!(f1 >= 100 && f1 <= 2000 && f2 >= 300 && f2 <= 4000)) return null
  return { f1, f2 }
}

export function vowelFormants(end: VowelEnd): Formants {
  return typeof end === 'string' ? VOWELS[end] : end
}

/** What an end is called: "O", or "Yours" for a sound that was learned. */
export function vowelLabel(end: VowelEnd): string {
  return typeof end === 'string' ? VOWELS[end].label : 'Yours'
}

/** How far apart two sounds are, in Bark: under about one they are the same vowel to the ear. */
export function vowelDistance(a: Formants, b: Formants): number {
  return Math.hypot(hzToBark(a.f1) - hzToBark(b.f1), hzToBark(a.f2) - hzToBark(b.f2))
}

/**
 * Where a sound stands between two vowels, 0 at `from` and 1 at `to`: its
 * place along the line from the one to the other, on the Bark scale. A sound
 * beyond either end stays at that end; two ends that are the same sound give 0.
 */
export function vowelPosition(sound: Formants, from: Formants, to: Formants): number {
  const ax = hzToBark(from.f1)
  const ay = hzToBark(from.f2)
  const dx = hzToBark(to.f1) - ax
  const dy = hzToBark(to.f2) - ay
  const length = dx * dx + dy * dy
  if (!(length > 1e-6)) return 0
  const along = ((hzToBark(sound.f1) - ax) * dx + (hzToBark(sound.f2) - ay) * dy) / length
  return Math.max(0, Math.min(1, along))
}
