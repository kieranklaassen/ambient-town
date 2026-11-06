// Audio at one sample rate made into another, for a file that is to be at a
// rate of its own whatever the engine runs at: a preview an agent listens to
// is 48 kHz, and an engine may run at 44.1 kHz or 96 kHz.
//
// Each sample out is a windowed sinc over the samples in around it: a
// Blackman window, cut off at the lower of the two Nyquists, so nothing above
// what the new rate can hold folds back down. Plain JavaScript, no context:
// it runs where an OfflineAudioContext does not, and gives the same samples
// everywhere.

import type { PlanarAudio } from '@kieranklaassen/live-mix'

/** Samples either side of each output sample, at the lower of the two rates. */
const HALF_TAPS = 16

function blackman(x: number): number {
  // x runs from -1 to 1 across the window.
  const t = (x + 1) / 2
  return 0.42 - 0.5 * Math.cos(2 * Math.PI * t) + 0.08 * Math.cos(4 * Math.PI * t)
}

function sinc(x: number): number {
  if (x === 0) return 1
  const px = Math.PI * x
  return Math.sin(px) / px
}

/** Phases at most worth keeping a kernel for: 44.1 kHz into 48 kHz has 160. */
const MOST_PHASES = 4096

function gcd(a: number, b: number): number {
  return b === 0 ? a : gcd(b, a % b)
}

/** The taps of one sample out whose centre lies `fraction` of a sample past an input sample: from `first` taps before it. */
interface Kernel {
  first: number
  weights: Float64Array
}

function kernelAt(fraction: number, cutoff: number, reach: number): Kernel {
  const first = Math.ceil(fraction - reach)
  const last = Math.floor(fraction + reach)
  const weights = new Float64Array(last - first + 1)
  for (let tap = first; tap <= last; tap += 1) {
    const offset = fraction - tap
    weights[tap - first] = cutoff * sinc(cutoff * offset) * blackman(offset / reach)
  }
  return { first, weights }
}

/**
 * The resampling of `audio` to `rate`, done a stretch at a time: `run(from, to)` fills the
 * samples out from `from` up to `to`, and `channels` holds them.
 */
function resampler(audio: PlanarAudio, rate: number) {
  const inputs = audio.channels
  const ratio = rate / audio.sampleRate
  // Going down, the band is cut at the new Nyquist; going up, the old one holds everything there is.
  const cutoff = Math.min(1, ratio)
  // How far either side the window reaches, in input samples.
  const reach = HALF_TAPS / cutoff
  const length = inputs[0]?.length ?? 0
  const frames = Math.round(length * ratio)
  const channels = inputs.map(() => new Float32Array(frames))
  // Sample `at` out lies at at * down / up in: a whole input sample and a phase of up. The
  // weights depend only on the phase, so each phase's are worked out once, and once for every
  // channel. A pair of rates with more phases than is worth keeping works them out per sample.
  const divisor = gcd(rate, audio.sampleRate)
  const up = rate / divisor
  const down = audio.sampleRate / divisor
  const kept = up <= MOST_PHASES ? new Map<number, Kernel>() : null
  function run(from: number, to: number) {
    for (let at = from; at < Math.min(to, frames); at += 1) {
      const step = at * down
      const whole = Math.floor(step / up)
      const phase = step - whole * up
      let kernel = kept?.get(phase)
      if (!kernel) {
        kernel = kernelAt(phase / up, cutoff, reach)
        kept?.set(phase, kernel)
      }
      const { first, weights } = kernel
      const lowest = Math.max(first, -whole)
      const highest = Math.min(first + weights.length - 1, length - 1 - whole)
      for (let channel = 0; channel < inputs.length; channel += 1) {
        const input = inputs[channel]
        let sum = 0
        for (let tap = lowest; tap <= highest; tap += 1) sum += input[whole + tap] * weights[tap - first]
        channels[channel][at] = sum
      }
    }
  }
  return { frames, channels, run }
}

/** `audio` at `rate`. The same audio when it is already there. */
export function resample(audio: PlanarAudio, rate: number): PlanarAudio {
  if (audio.sampleRate === rate) return audio
  const { frames, channels, run } = resampler(audio, rate)
  run(0, frames)
  return { sampleRate: rate, channels }
}

/** Samples out made between two turns of the event loop: well under a tick of the engine's scheduler. */
const FRAMES_PER_TURN = 24_000

/**
 * `resample`, giving the page a turn between stretches, so a page that plays
 * goes on being scheduled while a long clip is made. The same samples.
 */
export async function resampleInTurns(audio: PlanarAudio, rate: number): Promise<PlanarAudio> {
  if (audio.sampleRate === rate) return audio
  const { frames, channels, run } = resampler(audio, rate)
  for (let from = 0; from < frames; from += FRAMES_PER_TURN) {
    run(from, from + FRAMES_PER_TURN)
    if (from + FRAMES_PER_TURN < frames) await new Promise<void>((resume) => setTimeout(resume, 0))
  }
  return { sampleRate: rate, channels }
}
