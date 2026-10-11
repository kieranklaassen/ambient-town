import { describe, expect, it } from 'vitest'

import type { KeptPhrase } from './keep-buffer'
import { SLICE_SEC, brightnessHz, chopHits, chopPhrase, findHits, hitBand, type Hit } from './sing-hits'

const RATE = 44100

function makeNoise(seed: number) {
  let state = seed
  return () => {
    state = (state * 1664525 + 1013904223) >>> 0
    return state / 0x80000000 - 1
  }
}

/** A thump: a low tone that falls in pitch and dies away. */
function boom(target: Float32Array, atSec: number): void {
  const from = Math.round(atSec * RATE)
  for (let index = 0; index < 0.2 * RATE; index += 1) {
    const t = index / RATE
    target[from + index]! += 0.7 * Math.exp(-t * 18) * Math.sin(2 * Math.PI * (70 + 60 * Math.exp(-t * 30)) * t)
  }
}

/** A knock: noise through a band round 1.6 kHz. */
function ka(target: Float32Array, atSec: number): void {
  const from = Math.round(atSec * RATE)
  const noise = makeNoise(11)
  // A two-pole resonator.
  const r = 0.93
  const a1 = -2 * r * Math.cos((2 * Math.PI * 1600) / RATE)
  const a2 = r * r
  let y1 = 0
  let y2 = 0
  for (let index = 0; index < 0.1 * RATE; index += 1) {
    const y = noise() - a1 * y1 - a2 * y2
    y2 = y1
    y1 = y
    target[from + index]! += 0.06 * Math.exp((-index / RATE) * 35) * y
  }
}

/** A hiss: noise with its lows taken out. */
function tss(target: Float32Array, atSec: number): void {
  const from = Math.round(atSec * RATE)
  const noise = makeNoise(5)
  let before = 0
  for (let index = 0; index < 0.07 * RATE; index += 1) {
    const now = noise()
    target[from + index]! += 0.35 * Math.exp((-index / RATE) * 50) * (now - before)
    before = now
  }
}

function phrase(): Float32Array {
  const out = new Float32Array(3 * RATE)
  const hiss = makeNoise(3)
  for (let index = 0; index < out.length; index += 1) out[index] = 0.001 * hiss()
  boom(out, 0.5)
  tss(out, 0.77)
  ka(out, 1.02)
  tss(out, 1.26)
  boom(out, 1.5)
  ka(out, 2.03)
  return out
}

const AT = [0.5, 0.77, 1.02, 1.26, 1.5, 2.03]
const BANDS = ['low', 'high', 'mid', 'high', 'low', 'mid']

describe('brightnessHz', () => {
  it('reads a pure tone as its own frequency, and noise as high', () => {
    for (const hz of [100, 1000, 5000]) {
      const tone = Float32Array.from({ length: 4096 }, (_, index) => Math.sin((2 * Math.PI * hz * index) / RATE))
      expect(Math.abs(brightnessHz(tone, RATE) - hz) / hz).toBeLessThan(0.02)
    }
    const noise = makeNoise(1)
    expect(brightnessHz(Float32Array.from({ length: 4096 }, noise), RATE)).toBeGreaterThan(8000)
    expect(brightnessHz(new Float32Array(100), RATE)).toBe(0)
  })

  it('sorts into three', () => {
    expect([200, 1500, 6000].map(hitBand)).toEqual(['low', 'mid', 'high'])
  })
})

describe('findHits', () => {
  it('finds each mouth sound where it begins, and tells a thump, a knock and a hiss apart', () => {
    const hits = findHits([phrase()], RATE)
    expect(hits.map((hit) => hit.band)).toEqual(BANDS)
    hits.forEach((hit, index) => expect(Math.abs(hit.atSec - AT[index]!)).toBeLessThan(0.012))
  })

  it('finds nothing in a held note that swells in, in hiss, or in silence', () => {
    const hum = Float32Array.from({ length: 2 * RATE }, (_, index) => {
      const t = index / RATE
      return 0.3 * Math.min(1, t / 0.4, (2 - t) / 0.4) * Math.sin(2 * Math.PI * 180 * t)
    })
    expect(findHits([hum], RATE)).toEqual([])
    const hiss = makeNoise(9)
    expect(findHits([Float32Array.from({ length: RATE }, () => 0.002 * hiss())], RATE)).toEqual([])
    expect(findHits([new Float32Array(RATE)], RATE)).toEqual([])
    expect(findHits([], RATE)).toEqual([])
  })

  it('leaves out what is far quieter than the hits beside it', () => {
    const out = phrase()
    const breath = new Float32Array(out.length)
    tss(breath, 2.5)
    for (let index = 0; index < out.length; index += 1) out[index]! += 0.04 * breath[index]!
    expect(findHits([out], RATE).length).toBe(AT.length)
  })
})

describe('chopHits', () => {
  const hits: Hit[] = [
    { atSec: 0.5, band: 'low', brightnessHz: 100, peak: 0.5 },
    { atSec: 0.6, band: 'high', brightnessHz: 6000, peak: 0.5 },
    { atSec: 1.07, band: 'mid', brightnessHz: 1500, peak: 0.5 },
  ]
  const ones = { sampleRate: RATE, channels: [new Float32Array(2 * RATE).fill(1), new Float32Array(2 * RATE).fill(1)] }

  it('leaves a slice at each hit and silence between: as long as its kind, or until the next hit', () => {
    const { audio, slices } = chopHits(ones, hits)
    expect(audio.channels.length).toBe(2)
    expect(audio.channels[0]!.length).toBe(2 * RATE)
    // The thump is cut short by the hiss that follows it; the others run their length.
    expect(slices.map((slice) => +slice.durationSec.toFixed(3))).toEqual([0.1, SLICE_SEC.high, SLICE_SEC.mid])
    const at = (sec: number) => audio.channels[1]![Math.round(sec * RATE)]!
    expect(at(0.3)).toBe(0)
    expect(at(0.52)).toBe(1)
    expect(at(0.62)).toBe(1)
    expect(at(0.8)).toBe(0)
    expect(at(1.1)).toBe(1)
    expect(at(1.3)).toBe(0)
    // No slice begins or ends on a step.
    let step = 0
    const samples = audio.channels[0]!
    for (let index = 1; index < samples.length; index += 1) step = Math.max(step, Math.abs(samples[index]! - samples[index - 1]!))
    expect(step).toBeLessThan(0.02)
  })

  it('moves each hit to the nearest step of the grid, counted from the start of the timeline', () => {
    // The phrase starts 3.3 s into the timeline; the grid is an eighth of a second.
    const { slices } = chopHits(ones, hits, { snap: { gridSec: 0.125, originSec: 3.3 }, leadSec: 0.0625 })
    const onTimeline = slices.map((slice) => 3.3 - 0.0625 + slice.atSec + 0.004)
    onTimeline.forEach((sec) => expect(Math.abs(sec / 0.125 - Math.round(sec / 0.125))).toBeLessThan(1e-6))
    expect(onTimeline.map((sec) => +sec.toFixed(3))).toEqual([3.75, 3.875, 4.375])
  })

  it('moves each hit part of the way to its step with an amount under one, and not at all with none', () => {
    const at = (amount: number) =>
      chopHits(ones, hits, { snap: { gridSec: 0.125, originSec: 3.3, amount }, leadSec: 0.0625 }).slices.map(
        (slice) => 3.3 - 0.0625 + slice.atSec + 0.004,
      )
    const [whole, half, none] = [at(1), at(0.5), at(0)]
    // Where each fell on the timeline: 3.8, 3.9 and 4.37.
    const fell = [3.8, 3.9, 4.37]
    none.forEach((sec, index) => expect(sec).toBeCloseTo(fell[index]!, 3))
    half.forEach((sec, index) => expect(sec).toBeCloseTo((fell[index]! + whole[index]!) / 2, 3))
  })
})

describe('chopPhrase', () => {
  const kept = (startSec: number): KeptPhrase => ({
    audio: { sampleRate: RATE, channels: [phrase()] },
    durationSec: 3,
    notes: [],
    layers: [{ startSec, durationSec: 3, offsetSec: 0, fadeInSec: 0.2, fadeOutSec: 0.5 }],
  })

  it('keeps the phrase where it was and as long, with only the hits in it', () => {
    const chopped = chopPhrase(kept(4), null)!
    expect(chopped.slices.map((slice) => slice.band)).toEqual(BANDS)
    expect(chopped.phrase.layers).toEqual([{ startSec: 4, durationSec: 3, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 }])
    const samples = chopped.phrase.audio.channels[0]!
    // Between two hits there is nothing, not even the hiss.
    expect(samples[Math.round(0.3 * RATE)]).toBe(0)
    expect(Math.abs(samples[Math.round(0.52 * RATE)]!)).toBeGreaterThan(0.05)
  })

  it('snapped, starts half a step earlier so the first hit has room, and every hit is on a step', () => {
    const chopped = chopPhrase(kept(4.03), 0.125)!
    const [layer] = chopped.phrase.layers
    expect(layer!.startSec).toBeCloseTo(4.03 - 0.0625, 6)
    expect(layer!.durationSec).toBeCloseTo(chopped.phrase.durationSec, 6)
    for (const slice of chopped.slices) {
      const sec = layer!.startSec + slice.atSec + 0.004
      expect(Math.abs(sec / 0.125 - Math.round(sec / 0.125))).toBeLessThan(0.1)
    }
  })

  it('snapped half way, leaves every hit between where it fell and its step', () => {
    const whole = chopPhrase(kept(4.03), 0.125)!
    const half = chopPhrase(kept(4.03), 0.125, 0.5)!
    const free = chopPhrase(kept(4.03), null)!
    expect(half.phrase.layers[0]!.startSec).toBeCloseTo(4.03 - 0.0625, 6)
    half.slices.forEach((slice, index) => {
      // The free phrase has no room before it: its hits are half a step earlier in their audio.
      const fell = free.slices[index]!.atSec + 0.0625
      expect(slice.atSec).toBeCloseTo((fell + whole.slices[index]!.atSec) / 2, 3)
    })
    // With no amount at all nothing is moved, and no room is made.
    expect(chopPhrase(kept(4.03), 0.125, 0)!.phrase.layers[0]!.startSec).toBe(4.03)
  })

  it('has no room to give before the start of the field', () => {
    const chopped = chopPhrase(kept(0.01), 0.125)!
    expect(chopped.phrase.layers[0]!.startSec).toBeCloseTo(0, 6)
  })

  it('leaves the later stroke of a phrase that ran past the end of the loop where the audio now is', () => {
    const phraseOver: KeptPhrase = {
      ...kept(30.5),
      layers: [
        { startSec: 30.5, durationSec: 1.5, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 },
        { startSec: 0, durationSec: 1.5, offsetSec: 1.5, fadeInSec: 0, fadeOutSec: 0 },
      ],
    }
    const chopped = chopPhrase(phraseOver, 0.125)!
    expect(chopped.phrase.layers[0]).toMatchObject({ startSec: 30.4375, durationSec: 1.5625, offsetSec: 0 })
    expect(chopped.phrase.layers[1]!.offsetSec).toBeCloseTo(1.5625, 6)
    expect(chopped.phrase.layers[1]!.startSec).toBe(0)
  })

  it('answers null for a phrase with no hit in it', () => {
    const hum = Float32Array.from({ length: 2 * RATE }, (_, index) => {
      const t = index / RATE
      return 0.3 * Math.min(1, t / 0.4, (2 - t) / 0.4) * Math.sin(2 * Math.PI * 180 * t)
    })
    expect(
      chopPhrase({ audio: { sampleRate: RATE, channels: [hum] }, durationSec: 2, notes: [], layers: [{ startSec: 1, durationSec: 2, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 }] }, null),
    ).toBeNull()
  })
})
