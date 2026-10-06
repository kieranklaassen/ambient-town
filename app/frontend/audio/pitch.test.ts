import { describe, expect, it } from 'vitest'

import { createPitchDetector, detectPitch, hzToMidi } from './pitch'

const RATE = 22050
const FRAMES = 1024

function tone(hz: number, shape: (phase: number) => number = Math.sin, level = 0.3, rate = RATE): Float32Array {
  return Float32Array.from({ length: FRAMES }, (_, index) => level * shape((2 * Math.PI * hz * index) / rate))
}

/** A voice-like tone: a fundamental with stronger harmonics over it. */
const voiced = (phase: number) => 0.4 * Math.sin(phase) + 0.7 * Math.sin(2 * phase) + 0.5 * Math.sin(3 * phase) + 0.2 * Math.sin(5 * phase)
const saw = (phase: number) => 2 * ((phase / (2 * Math.PI)) % 1) - 1

function noise(level: number, seed = 7): Float32Array {
  let state = seed
  return Float32Array.from({ length: FRAMES }, () => {
    state = (state * 1664525 + 1013904223) >>> 0
    return level * (state / 0x80000000 - 1)
  })
}

const cents = (hz: number, wanted: number) => Math.abs(1200 * Math.log2(hz / wanted))

describe('detectPitch', () => {
  it('reads sines across the range of a voice and a whistle to within a few cents', () => {
    for (const hz of [82.4, 110, 196, 261.63, 440, 880, 1568, 2093]) {
      const pitch = detectPitch(tone(hz), RATE)
      expect(pitch, `${hz} Hz`).not.toBeNull()
      expect(cents(pitch!.hz, hz), `${hz} Hz read as ${pitch!.hz}`).toBeLessThan(12)
      expect(pitch!.clarity).toBeGreaterThan(0.9)
    }
  })

  it('reads the fundamental of a tone whose harmonics are louder than it, not an octave up', () => {
    for (const hz of [98, 146.8, 220, 330]) {
      const pitch = detectPitch(tone(hz, voiced), RATE)
      expect(cents(pitch!.hz, hz), `${hz} Hz read as ${pitch?.hz}`).toBeLessThan(15)
    }
  })

  it('reads a sawtooth', () => {
    const pitch = detectPitch(tone(174.6, saw), RATE)
    expect(cents(pitch!.hz, 174.6)).toBeLessThan(15)
  })

  it('reads a tone under noise a fifth as loud', () => {
    const window = tone(233.1)
    const hiss = noise(0.06)
    for (let index = 0; index < FRAMES; index += 1) window[index]! += hiss[index]!
    const pitch = detectPitch(window, RATE)
    expect(cents(pitch!.hz, 233.1)).toBeLessThan(20)
  })

  it('finds no pitch in noise or in silence', () => {
    expect(detectPitch(noise(0.3), RATE)).toBeNull()
    expect(detectPitch(noise(0.3, 99), RATE)).toBeNull()
    expect(detectPitch(new Float32Array(FRAMES), RATE)).toBeNull()
  })

  it('does not read what lies outside the range it was given', () => {
    // 50 Hz hum: under the lowest pitch looked for.
    const hum = detectPitch(tone(50), RATE)
    expect(hum === null || hum.hz > 65).toBe(true)
  })

  it('reads the same at the rate a browser gives it', () => {
    const detector = createPitchDetector(FRAMES, 24000)
    const pitch = detector.detect(tone(311.1, Math.sin, 0.3, 24000))
    expect(cents(pitch!.hz, 311.1)).toBeLessThan(12)
    // The detector keeps its memory between calls and still reads the next window on its own.
    expect(detector.detect(noise(0.2))).toBeNull()
    expect(cents(detector.detect(tone(207.7, Math.sin, 0.3, 24000))!.hz, 207.7)).toBeLessThan(12)
  })

  it('needs a whole window', () => {
    expect(createPitchDetector(FRAMES, RATE).detect(new Float32Array(100))).toBeNull()
  })
})

describe('hzToMidi', () => {
  it('puts 440 Hz on note 69 and an octave twelve notes on', () => {
    expect(hzToMidi(440)).toBe(69)
    expect(hzToMidi(880)).toBeCloseTo(81, 10)
    expect(hzToMidi(261.6256)).toBeCloseTo(60, 3)
  })
})
