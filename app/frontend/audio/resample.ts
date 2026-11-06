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

function resampleChannel(input: Float32Array, ratio: number, frames: number, cutoff: number, reach: number): Float32Array {
  const output = new Float32Array(frames)
  for (let at = 0; at < frames; at += 1) {
    const centre = at / ratio
    const first = Math.max(0, Math.ceil(centre - reach))
    const last = Math.min(input.length - 1, Math.floor(centre + reach))
    let sum = 0
    for (let k = first; k <= last; k += 1) {
      const offset = centre - k
      sum += input[k] * cutoff * sinc(cutoff * offset) * blackman(offset / reach)
    }
    output[at] = sum
  }
  return output
}

/** `audio` at `rate`. The same audio when it is already there. */
export function resample(audio: PlanarAudio, rate: number): PlanarAudio {
  if (audio.sampleRate === rate) return audio
  const ratio = rate / audio.sampleRate
  // Going down, the band is cut at the new Nyquist; going up, the old one holds everything there is.
  const cutoff = Math.min(1, ratio)
  // How far either side the window reaches, in input samples.
  const reach = HALF_TAPS / cutoff
  const frames = Math.round((audio.channels[0]?.length ?? 0) * ratio)
  return {
    sampleRate: rate,
    channels: audio.channels.map((channel) => resampleChannel(channel, ratio, frames, cutoff, reach)),
  }
}
