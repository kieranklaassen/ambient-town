// The pitch of one voice, read off a short window of sound: a hum, a sung
// note, a whistle. Pure DSP with no Web Audio in it, so it runs the same in a
// test, on the page and over a file.
//
// The method is YIN (de Cheveigné and Kawahara): for every lag the window is
// held against itself moved by that lag, and the squared difference is added
// up. A periodic sound differs least from itself one period later. The sums
// are normalised by their running mean, so that lag 0 does not win and a
// sound with a weak fundamental is not read an octave up; the first lag that
// dips under a threshold is the period, refined between two samples by a
// parabola through the dip.
//
// One voice only: two notes at once have no single period and read as none.
//
// Boundary rule (plan KTD-8 / R16): no Inertia, pages, or server state here.

/** The lowest pitch looked for: under a low hum, above mains hum. */
export const PITCH_MIN_HZ = 70
/** The highest pitch looked for: a high whistle. */
export const PITCH_MAX_HZ = 2500
/** The first dip of the normalised difference under this is taken for the period. */
export const PITCH_THRESHOLD = 0.15
/** With no dip under the threshold the deepest one still counts when it is under this; above it there is no pitch. */
export const PITCH_LOOSE_THRESHOLD = 0.3

export interface PitchOptions {
  minHz?: number
  maxHz?: number
  threshold?: number
}

/** A pitch that was found. */
export interface Pitch {
  hz: number
  /** 0..1: how nearly the window repeats at that period. A clean tone is close to 1, noise close to 0. */
  clarity: number
}

/** A detector for windows of one length at one sample rate; it keeps its working memory between calls. */
export interface PitchDetector {
  readonly windowFrames: number
  readonly sampleRate: number
  /** The pitch of a window, or null where there is none to speak of: silence, noise, a breath. */
  detect(window: Float32Array): Pitch | null
}

/**
 * A detector for windows of `windowFrames` samples. The window has to hold
 * two periods of the lowest pitch looked for: 2048 frames at 44.1 kHz reach
 * down to 43 Hz, 1024 at half that rate the same.
 */
export function createPitchDetector(
  windowFrames: number,
  sampleRate: number,
  options: PitchOptions = {},
): PitchDetector {
  const half = Math.floor(windowFrames / 2)
  const minHz = options.minHz ?? PITCH_MIN_HZ
  const maxHz = options.maxHz ?? PITCH_MAX_HZ
  const threshold = options.threshold ?? PITCH_THRESHOLD
  const lagMin = Math.max(2, Math.floor(sampleRate / maxHz))
  const lagMax = Math.min(half - 1, Math.ceil(sampleRate / minHz))
  const difference = new Float32Array(lagMax + 2)

  return {
    windowFrames,
    sampleRate,
    detect(window) {
      if (window.length < windowFrames || lagMax <= lagMin) return null
      // The difference at each lag, normalised by the mean of the ones before it.
      let running = 0
      difference[0] = 1
      for (let lag = 1; lag <= lagMax + 1; lag += 1) {
        let sum = 0
        for (let index = 0; index < half; index += 1) {
          const delta = window[index]! - window[index + lag]!
          sum += delta * delta
        }
        running += sum
        difference[lag] = running > 0 ? (sum * lag) / running : 1
      }
      let lag = -1
      for (let candidate = lagMin; candidate <= lagMax; candidate += 1) {
        if (difference[candidate]! >= threshold) continue
        // Down to the bottom of the dip it is in.
        while (candidate + 1 <= lagMax && difference[candidate + 1]! < difference[candidate]!) candidate += 1
        lag = candidate
        break
      }
      if (lag < 0) {
        let deepest = lagMin
        for (let candidate = lagMin + 1; candidate <= lagMax; candidate += 1) {
          if (difference[candidate]! < difference[deepest]!) deepest = candidate
        }
        if (difference[deepest]! >= PITCH_LOOSE_THRESHOLD) return null
        lag = deepest
      }
      // A parabola through the dip and its two neighbours: the period between two samples.
      const before = difference[lag - 1]!
      const at = difference[lag]!
      const after = difference[lag + 1]!
      const bend = before - 2 * at + after
      const shift = bend > 0 ? Math.max(-0.5, Math.min(0.5, (before - after) / (2 * bend))) : 0
      const period = lag + shift
      if (!(period > 0)) return null
      return { hz: sampleRate / period, clarity: Math.max(0, Math.min(1, 1 - at)) }
    },
  }
}

/** One window's pitch, for a caller with a single window to read. */
export function detectPitch(window: Float32Array, sampleRate: number, options: PitchOptions = {}): Pitch | null {
  return createPitchDetector(window.length, sampleRate, options).detect(window)
}

/** A frequency as a MIDI note number, with fractions: 440 Hz is 69. */
export function hzToMidi(hz: number): number {
  return 69 + 12 * Math.log2(hz / 440)
}
