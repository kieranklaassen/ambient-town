// A stand-in for a sung vowel, for tests: a buzz at a pitch through the
// resonances of a mouth. Not a voice, but it has what a vowel reader looks
// for: harmonics of one pitch, and formants over them.

export interface MadeVowel {
  /** The pitch, in Hz; a function of the time in seconds for one that moves. */
  pitchHz: number | ((sec: number) => number)
  /** The formants, lowest first, in Hz; a function of the time for a mouth that moves. */
  formants: readonly number[] | ((sec: number) => readonly number[])
  /** How wide each formant is, in Hz. */
  widths?: readonly number[]
  /** The peak level; a function of the time for a voice that swells. */
  level?: number | ((sec: number) => number)
  durationSec: number
  sampleRate: number
}

/** What a grown voice's formants are for each vowel, lowest first: the reader's own middle figures, with a third and a fourth over them. */
export const MADE_VOWELS = {
  oo: [320, 820, 2400, 3400],
  oh: [480, 880, 2500, 3400],
  ah: [760, 1200, 2600, 3500],
  eh: [560, 1850, 2600, 3500],
  ee: [290, 2300, 3000, 3600],
} as const

const WIDTHS = [70, 90, 130, 180] as const

/**
 * A vowel as samples: a pulse at each period (falling 12 dB an octave, as a
 * voice's does), run through one resonance for each formant, and levelled to
 * `level`.
 */
export function madeVowel({ pitchHz, formants, widths = WIDTHS, level = 0.3, durationSec, sampleRate }: MadeVowel): Float32Array {
  const frames = Math.round(durationSec * sampleRate)
  const out = new Float32Array(frames)
  const count = (typeof formants === 'function' ? formants(0) : formants).length
  // Each resonance keeps its last two outputs.
  const y1 = new Float64Array(count)
  const y2 = new Float64Array(count)
  let phase = 0
  let glottis = 0
  let slope = 0
  let peak = 0
  for (let index = 0; index < frames; index += 1) {
    const sec = index / sampleRate
    const hz = typeof pitchHz === 'function' ? pitchHz(sec) : pitchHz
    phase += hz / sampleRate
    let pulse = 0
    if (phase >= 1) {
      phase -= 1
      pulse = 1
    }
    // Two gentle low-passes: the buzz of the folds, not a click.
    glottis += 0.12 * (pulse - glottis)
    slope += 0.12 * (glottis - slope)
    let sample = slope
    const now = typeof formants === 'function' ? formants(sec) : formants
    for (let at = 0; at < count; at += 1) {
      const radius = Math.exp((-Math.PI * (widths[at] ?? 150)) / sampleRate)
      const turn = (2 * Math.PI * now[at]!) / sampleRate
      const a1 = 2 * radius * Math.cos(turn)
      const a2 = -radius * radius
      const next = (1 - a1 - a2) * sample + a1 * y1[at]! + a2 * y2[at]!
      y2[at] = y1[at]!
      y1[at] = next
      sample = next
    }
    out[index] = sample
    peak = Math.max(peak, Math.abs(sample))
  }
  if (peak > 0) {
    for (let index = 0; index < frames; index += 1) {
      const sec = index / sampleRate
      out[index]! *= (typeof level === 'function' ? level(sec) : level) / peak
    }
  }
  return out
}
