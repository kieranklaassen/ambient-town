import { describe, expect, it } from 'vitest'

import { MADE_VOWELS, madeVowel } from '@/test/made-voice'
import {
  VOWELS,
  VOWEL_IDS,
  createFormantReader,
  hzToBark,
  readFormants,
  vowelDistance,
  vowelEndFrom,
  vowelFormants,
  vowelLabel,
  vowelPosition,
  type Formants,
  type VowelId,
} from './vowel'

const RATE = 22050
const FRAMES = 1024

/** The last window of a vowel held for a moment, so its resonances have settled. */
function held(vowel: VowelId, pitchHz: number, rate = RATE, frames = FRAMES): Float32Array {
  const sound = madeVowel({ pitchHz, formants: MADE_VOWELS[vowel], durationSec: 0.25, sampleRate: rate })
  return sound.slice(sound.length - frames)
}

/** The middle of what a reader says over a stretch of windows: one window may sit badly on its harmonics. */
function middle(sound: Float32Array, pitchHz?: number, rate = RATE, frames = FRAMES): Formants | null {
  const reader = createFormantReader(frames, rate)
  const read: Formants[] = []
  for (let from = frames; from + frames <= sound.length; from += frames / 4) {
    const one = reader.read(sound.subarray(from, from + frames), pitchHz)
    if (one) read.push(one)
  }
  if (read.length === 0) return null
  const mid = (values: number[]) => values.sort((a, b) => a - b)[values.length >> 1]!
  return { f1: mid(read.map((one) => one.f1)), f2: mid(read.map((one) => one.f2)) }
}

describe('createFormantReader', () => {
  it('reads the two formants of each vowel at the pitches of a low and a middle voice', () => {
    for (const vowel of VOWEL_IDS) {
      for (const pitchHz of [87, 98, 131, 175, 196, 262]) {
        const sound = madeVowel({ pitchHz, formants: MADE_VOWELS[vowel], durationSec: 0.5, sampleRate: RATE })
        const read = middle(sound, pitchHz)
        expect(read, `${vowel} at ${pitchHz} Hz`).not.toBeNull()
        const wanted = { f1: MADE_VOWELS[vowel][0], f2: MADE_VOWELS[vowel][1] }
        // Within a Bark of where it was made: nearer to its own vowel than to any other.
        expect(vowelDistance(read!, wanted), `${vowel} at ${pitchHz} Hz read as ${Math.round(read!.f1)}/${Math.round(read!.f2)}`).toBeLessThan(1)
      }
    }
  })

  it('tells each vowel from the others in a low voice', () => {
    for (const vowel of VOWEL_IDS) {
      for (const pitchHz of [98, 110, 147]) {
        const read = middle(madeVowel({ pitchHz, formants: MADE_VOWELS[vowel], durationSec: 0.5, sampleRate: RATE }), pitchHz)!
        const nearest = [...VOWEL_IDS].sort((a, b) => vowelDistance(read, VOWELS[a]) - vowelDistance(read, VOWELS[b]))[0]
        expect(nearest, `${vowel} at ${pitchHz} Hz read as ${Math.round(read.f1)}/${Math.round(read.f2)}`).toBe(vowel)
      }
    }
  })

  it('tells a dark vowel from an open one and from a bright one up to the top of a high voice', () => {
    // Higher up the harmonics are too far apart to tell OO from O, which stand a harmonic apart.
    const kind = { oo: 'dark', oh: 'dark', ah: 'open', eh: 'bright', ee: 'bright' } as const
    for (const vowel of VOWEL_IDS) {
      for (const pitchHz of [196, 220, 262, 330, 440]) {
        const read = middle(madeVowel({ pitchHz, formants: MADE_VOWELS[vowel], durationSec: 0.5, sampleRate: RATE }), pitchHz)!
        const nearest = [...VOWEL_IDS].sort((a, b) => vowelDistance(read, VOWELS[a]) - vowelDistance(read, VOWELS[b]))[0]!
        expect(kind[nearest], `${vowel} at ${pitchHz} Hz read as ${Math.round(read.f1)}/${Math.round(read.f2)}`).toBe(kind[vowel])
      }
    }
  })

  it('does not take two harmonics that stand between the formants for the formants', () => {
    // An open A at 330 Hz has harmonics at 660, 990 and 1320 Hz: without the pitch the two lowest are read.
    const sound = madeVowel({ pitchHz: 330, formants: MADE_VOWELS.ah, durationSec: 0.5, sampleRate: RATE })
    expect(middle(sound)!.f2).toBeLessThan(1050)
    expect(Math.abs(middle(sound, 330)!.f2 - 1200)).toBeLessThan(100)
  })

  it('reads without a pitch too, as well as the harmonics allow', () => {
    const read = middle(madeVowel({ pitchHz: 110, formants: MADE_VOWELS.eh, durationSec: 0.5, sampleRate: RATE }))!
    expect(vowelDistance(read, VOWELS.eh)).toBeLessThan(0.5)
  })

  it('reads the same at the rates a device runs the pitch at', () => {
    for (const rate of [16000, 22050, 24000]) {
      const read = middle(madeVowel({ pitchHz: 131, formants: MADE_VOWELS.ah, durationSec: 0.5, sampleRate: rate }), 131, rate)
      expect(read, `${rate} Hz`).not.toBeNull()
      expect(vowelDistance(read!, VOWELS.ah), `${rate} Hz read as ${Math.round(read!.f1)}/${Math.round(read!.f2)}`).toBeLessThan(1)
    }
  })

  it('is as loud as it likes: the level changes nothing', () => {
    const loud = held('ah', 131)
    const soft = loud.map((sample) => sample * 0.02)
    const reader = createFormantReader(FRAMES, RATE)
    const a = { ...reader.read(loud, 131)! }
    const b = { ...reader.read(soft, 131)! }
    expect(readFormants(loud, RATE)).not.toBeNull()
    expect(Math.abs(a.f1 - b.f1)).toBeLessThan(5)
    expect(Math.abs(a.f2 - b.f2)).toBeLessThan(5)
  })

  it('finds nothing in silence, and nothing in a window that is too short', () => {
    expect(readFormants(new Float32Array(FRAMES), RATE)).toBeNull()
    expect(createFormantReader(FRAMES, RATE).read(new Float32Array(FRAMES / 2))).toBeNull()
  })

  it('takes the window down to about 11 kHz, with a pole pair for each thousand Hz and one over', () => {
    expect(createFormantReader(FRAMES, 22050)).toMatchObject({ rate: 11025, order: 13 })
    expect(createFormantReader(FRAMES, 24000)).toMatchObject({ rate: 12000, order: 14 })
    expect(createFormantReader(FRAMES, 16000)).toMatchObject({ rate: 16000, order: 18 })
  })
})

describe('vowelPosition', () => {
  it('is 0 at the one end, 1 at the other and half way between', () => {
    const from = VOWELS.oh
    const to = VOWELS.ah
    expect(vowelPosition(from, from, to)).toBe(0)
    expect(vowelPosition(to, from, to)).toBe(1)
    const between = { f1: 610, f2: 1030 }
    expect(vowelPosition(between, from, to)).toBeGreaterThan(0.35)
    expect(vowelPosition(between, from, to)).toBeLessThan(0.65)
  })

  it('stays at an end for a sound beyond it, and is 0 between two ends that are the same', () => {
    expect(vowelPosition(VOWELS.oo, VOWELS.oh, VOWELS.ah)).toBe(0)
    expect(vowelPosition({ f1: 900, f2: 1500 }, VOWELS.oh, VOWELS.ah)).toBe(1)
    expect(vowelPosition(VOWELS.ah, VOWELS.oh, VOWELS.oh)).toBe(0)
  })

  it('goes from O to A as a made mouth opens', () => {
    const places = [0, 0.25, 0.5, 0.75, 1].map((open) => {
      const formants = MADE_VOWELS.oh.map((hz, index) => hz + (MADE_VOWELS.ah[index]! - hz) * open)
      const read = middle(madeVowel({ pitchHz: 131, formants, durationSec: 0.5, sampleRate: RATE }), 131)!
      return vowelPosition(read, VOWELS.oh, VOWELS.ah)
    })
    for (let index = 1; index < places.length; index += 1) {
      expect(places[index]!, places.map((place) => place.toFixed(2)).join(' ')).toBeGreaterThan(places[index - 1]!)
    }
    expect(places[0]!).toBeLessThan(0.2)
    expect(places[4]!).toBeGreaterThan(0.8)
  })
})

describe('vowel ends', () => {
  it('reads a vowel by name and a learned sound back, and nothing else', () => {
    expect(vowelEndFrom('oh')).toBe('oh')
    expect(vowelEndFrom({ f1: 500, f2: 900 })).toEqual({ f1: 500, f2: 900 })
    expect(vowelEndFrom('uu')).toBeNull()
    expect(vowelEndFrom({ f1: 5, f2: 900 })).toBeNull()
    expect(vowelEndFrom({ f1: '500', f2: 900 })).toBeNull()
    expect(vowelEndFrom(null)).toBeNull()
  })

  it('names a vowel by its letter and a learned sound as the voice\'s own', () => {
    expect(vowelLabel('ah')).toBe('A')
    expect(vowelLabel({ f1: 500, f2: 900 })).toBe('Yours')
    expect(vowelFormants('ee')).toMatchObject({ f1: 290, f2: 2300 })
    expect(vowelFormants({ f1: 500, f2: 900 })).toEqual({ f1: 500, f2: 900 })
  })

  it('measures on the Bark scale, where the low formants count for more than the high', () => {
    expect(hzToBark(1000)).toBeCloseTo(8.53, 1)
    expect(hzToBark(500) - hzToBark(400)).toBeGreaterThan(hzToBark(2100) - hzToBark(2000))
  })
})
