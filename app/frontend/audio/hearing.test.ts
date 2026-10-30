// A reading of sound whose numbers are known beforehand: sines at a level and
// a pitch, noise, two sides set against each other, a swell.

import { describe, expect, it } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import type { KeyTuning } from '@kieranklaassen/live-mix/dsp'

import { HEARING_BANDS, Hearing, hear, heardKey, keyName, noteOf } from './hearing'
import { inScale } from './play-tools'

const RATE = 48_000

/** A sine at `level` (its peak, linear), the same on both sides. */
function sine(seconds: number, hz: number, level: number, rate = RATE): Float32Array {
  return Float32Array.from({ length: Math.round(seconds * rate) }, (_, i) => level * Math.sin((2 * Math.PI * hz * i) / rate))
}

function mix(...parts: Float32Array[]): Float32Array {
  return Float32Array.from({ length: parts[0].length }, (_, i) => parts.reduce((sum, part) => sum + part[i], 0))
}

/** Noise that is the same every run. */
function noise(seconds: number, level: number, seed = 1): Float32Array {
  let state = seed
  return Float32Array.from({ length: Math.round(seconds * RATE) }, () => {
    state = (state * 1_664_525 + 1_013_904_223) >>> 0
    return level * (state / 0x8000_0000 - 1)
  })
}

const stereo = (left: Float32Array, right: Float32Array = left): PlanarAudio => ({ sampleRate: RATE, channels: [left, right] })
const fromDb = (db: number) => 10 ** (db / 20)
const sumDb = (values: number[]) => 10 * Math.log10(values.reduce((sum, db) => sum + 10 ** (db / 10), 0))

describe('hear', () => {
  it('reads the level, the band and the note of a tone', () => {
    const heard = hear(stereo(sine(4, 220, fromDb(-12))))
    expect(heard.seconds).toBeCloseTo(4, 3)
    expect(heard.silent).toBe(false)
    expect(heard.peakDb).toBeCloseTo(-12, 1)
    // A sine's level is 3 dB under its peak.
    expect(heard.averageDb).toBeCloseTo(-15.01, 1)
    expect(heard.loudestDb).toBeCloseTo(-15.01, 1)
    expect(heard.quietestDb).toBeCloseTo(-15.01, 1)
    expect(heard.bands.bass).toBeCloseTo(-15.01, 1)
    // The other bands hold only the click of its starting and stopping at once, far under it.
    for (const band of ['sub', 'lowMid', 'mid', 'highMid', 'high', 'air'] as const) expect(heard.bands[band]).toBeLessThan(-45)
    expect(heard.brightnessHz).toBeCloseTo(220, 0)
    expect(heard.tones).toHaveLength(1)
    expect(heard.tones[0]).toMatchObject({ note: 'A3', cents: 0 })
    expect(heard.tones[0].hz).toBeCloseTo(220, 1)
    expect(heard.tones[0].db).toBeCloseTo(-15.01, 0)
    expect(heard.widthDb).toBeNull()
    expect(heard.correlation).toBeCloseTo(1, 6)
    expect(heard.balanceDb).toBeCloseTo(0, 6)
    expect(heard.overs).toBe(0)
    expect(Math.abs(heard.dc)).toBeLessThan(1e-4)
  })

  it('says how far a tone is off its note, and places a low one', () => {
    // 447 Hz is 27.3 cents above A4.
    const sharp = hear(stereo(sine(3, 447, 0.3))).tones[0]
    expect(sharp).toMatchObject({ note: 'A4', cents: 27 })
    expect(sharp.hz).toBeCloseTo(447, 1)
    // A1: a semitone there is 3.3 Hz wide.
    const low = hear(stereo(sine(3, 55.8, 0.3))).tones[0]
    expect(low.note).toBe('A1')
    expect(low.cents).toBeGreaterThanOrEqual(23)
    expect(low.cents).toBeLessThanOrEqual(27)
  })

  it('names every tone that stands out, the loudest first, and none in noise', () => {
    const chord = hear(stereo(mix(sine(4, 110, 0.1), sine(4, 329.63, 0.3), sine(4, 1760, 0.03), noise(4, 0.002))))
    expect(chord.tones.map((tone) => tone.note)).toEqual(['E4', 'A2', 'A6'])
    expect(chord.tones[0].db - chord.tones[1].db).toBeCloseTo(9.5, 0)
    expect(hear(stereo(noise(4, 0.3))).tones).toEqual([])
    // A tone far under the loudest is left out.
    expect(hear(stereo(mix(sine(4, 440, 0.5), sine(4, 3000, 0.5 * fromDb(-40))))).tones.map((tone) => tone.note)).toEqual(['A4'])
  })

  it('gives every band its share, and the bands add up to the level', () => {
    const heard = hear(stereo(mix(sine(4, 40, 0.2), sine(4, 1000, 0.1), sine(4, 12_000, 0.05))))
    expect(heard.bands.sub).toBeCloseTo(20 * Math.log10(0.2) - 3.01, 1)
    expect(heard.bands.mid).toBeCloseTo(20 * Math.log10(0.1) - 3.01, 1)
    expect(heard.bands.air).toBeCloseTo(20 * Math.log10(0.05) - 3.01, 1)
    expect(sumDb(Object.values(heard.bands))).toBeCloseTo(heard.averageDb, 1)
    // White noise has as much in every hertz: a band twice as wide is 3 dB up.
    const white = hear(stereo(noise(8, 0.5))).bands
    expect(white.high - white.highMid).toBeCloseTo(10 * Math.log10(6000 / 2000), 0)
    expect(HEARING_BANDS.map((band) => band.id)).toEqual(Object.keys(white))
  })

  it('reads how wide a sound is, how alike its sides are and which way it leans', () => {
    const tone = sine(2, 440, 0.3)
    const apart = hear(stereo(tone, tone.map((value) => -value)))
    expect(apart.widthDb).toBe(60)
    expect(apart.correlation).toBeCloseTo(-1, 6)
    // Two noises of their own: as much apart as together.
    const wide = hear(stereo(noise(4, 0.3, 1), noise(4, 0.3, 99)))
    expect(wide.widthDb).toBeCloseTo(0, 0)
    expect(Math.abs(wide.correlation!)).toBeLessThan(0.05)
    const leaning = hear(stereo(tone, tone.map((value) => value * 2)))
    expect(leaning.balanceDb).toBeCloseTo(6.02, 1)
    expect(leaning.correlation).toBeCloseTo(1, 6)
    // One side alone has no likeness to speak of, and nothing to be wide between: it leans all the way.
    expect(hear(stereo(tone, new Float32Array(tone.length)))).toMatchObject({ correlation: null, widthDb: null, balanceDb: -60 })
    expect(hear(stereo(new Float32Array(tone.length), tone))).toMatchObject({ correlation: null, widthDb: null, balanceDb: 60 })
  })

  it('hears the first instant of a sound: the click a hit begins with', () => {
    // Ten milliseconds of bright noise, then a low body that rings for half a second.
    const hit = (leadSec: number) => {
      const lead = Math.round(leadSec * RATE)
      const click = noise(0.01, 0.8)
      const body = sine(0.5, 100, 0.2)
      const out = new Float32Array(lead + body.length)
      out.set(body, lead)
      for (let i = 0; i < click.length; i += 1) out[lead + i] += click[i]
      return out
    }
    const atOnce = hear(stereo(hit(0)))
    const later = hear(stereo(hit(0.2)))
    // The click is there, a fifth of the hit's energy, well above a body alone at 100 Hz.
    expect(atOnce.brightnessHz).toBeGreaterThan(2000)
    // A silence before it changes little of where its weight lies: where in a window the click falls.
    expect(Math.abs(atOnce.brightnessHz - later.brightnessHz) / later.brightnessHz).toBeLessThan(0.4)
    expect(Math.abs(atOnce.bands.high - atOnce.bands.bass - (later.bands.high - later.bands.bass))).toBeLessThan(3)
  })

  it('hears the last instant of a sound as it hears the first: the same sound turned around reads the same', () => {
    // Ten milliseconds of bright noise on a low body: at its start, and turned around at its very end.
    for (const seconds of [0.3, 0.5, 0.6, 0.68, 1, 24_576 / RATE, 2.03]) {
      const body = sine(seconds, 100, 0.2)
      const click = noise(0.01, 0.8)
      const forward = Float32Array.from(body)
      for (let i = 0; i < click.length; i += 1) forward[i] += click[i]
      const turned = Float32Array.from(forward).reverse()
      const begins = hear(stereo(forward))
      const ends = hear(stereo(turned))
      expect(Math.abs(ends.brightnessHz - begins.brightnessHz) / begins.brightnessHz).toBeLessThan(0.02)
      for (const band of ['bass', 'mid', 'highMid', 'high', 'air'] as const) expect(Math.abs(ends.bands[band] - begins.bands[band])).toBeLessThan(0.3)
      // And the click is in it: far above what a body alone at 100 Hz has up there.
      expect(ends.bands.high).toBeGreaterThan(-40)
    }
  })

  it('takes what sounded before for what it is: a sound that was going is not cut, and a hit on it still counts in full', () => {
    // Where the listening starts: a fifth of a second in, at a peak of the tone.
    const before = Math.round(0.2025 * RATE)
    const reading = (sound: Float32Array, preceded: number | null) => {
      const hearing = new Hearing(RATE, { begins: true })
      if (preceded !== null) hearing.precede(sound.subarray(before - preceded, before))
      hearing.add(sound.subarray(before))
      return hearing.read()
    }
    // A low tone that was going all along: with nothing said of what came before, it begins with a click.
    const going = sine(1.2, 100, 0.5)
    expect(reading(going, null).bands.high).toBeGreaterThan(-75)
    for (const preceded of [before, 4800, 512]) {
      const heard = reading(going, preceded)
      expect(heard.bands.high).toBeLessThan(-100)
      // Its level is of what was added, not of what came before.
      expect(heard.seconds).toBeCloseTo(0.9975, 3)
      expect(heard.averageDb).toBeCloseTo(-9.03, 1)
    }

    // Ten milliseconds of bright noise, `at` frames after the listening starts, on a tone that rings under it.
    const hit = (under: number, at = 0) => {
      const out = sine(1.2, 100, under)
      const click = noise(0.01, 0.4)
      for (let i = 0; i < click.length; i += 1) out[before + at + i] += click[i]
      return out
    }
    const clean = reading(hit(0), before)
    expect(clean.bands.high).toBeGreaterThan(-60)
    // Where the listening starts, after a faint tail, it reads as it does out of silence.
    for (const preceded of [before, 4800, 512]) expect(Math.abs(reading(hit(0.0005), preceded).bands.high - clean.bands.high)).toBeLessThan(0.5)
    // On a tone that rings ten decibels under it, or louder, it reads as the same click does a window later.
    for (const under of [0.03, 0.12, 0.3]) {
      const later = reading(hit(under, 16_384), before).bands.high
      for (const preceded of [before, 4800, 512]) expect(Math.abs(reading(hit(under), preceded).bands.high - later)).toBeLessThan(0.5)
    }

    // Once it has heard something, it is too late to say what came before: nothing of it gets in.
    const late = new Hearing(RATE, { begins: true })
    const plain = new Hearing(RATE, { begins: true })
    const partWay = before + 20_000
    for (const hearing of [late, plain]) hearing.add(going.subarray(before, partWay))
    late.precede(sine(0.2, 3000, 0.9))
    for (const hearing of [late, plain]) hearing.add(going.subarray(partWay))
    expect(late.read()).toEqual(plain.read())
    // And a reading that does not begin takes none of it.
    const middle = new Hearing(RATE)
    expect(middle.leadFrames).toBe(0)
    middle.precede(going.subarray(0, before))
    middle.add(going.subarray(before))
    expect(middle.read().bands.high).toBeLessThan(-100)
  })

  it('does not take a stretch cut out of a sound that was going for a click', () => {
    // As listen hears it: a tone that was sounding before and sounds on after.
    const stretch = new Hearing(RATE)
    stretch.add(sine(4, 220, fromDb(-12)))
    const heard = stretch.read()
    expect(heard.bands.bass).toBeCloseTo(-15.01, 1)
    for (const band of ['sub', 'lowMid', 'mid', 'highMid', 'high', 'air'] as const) expect(heard.bands[band]).toBeLessThan(-80)
  })

  it('follows a level that moves', () => {
    const frames = 6 * RATE
    const swell = sine(6, 220, 0.5).map((value, i) => value * (i / frames))
    const heard = hear(stereo(swell))
    expect(heard.loudestDb - heard.quietestDb).toBeGreaterThan(20)
    const { stepSec, db } = heard.overTime
    expect(stepSec).toBeCloseTo(0.5, 6)
    expect(db).toHaveLength(12)
    for (let step = 1; step < db.length; step += 1) expect(db[step]).toBeGreaterThan(db[step - 1])
  })

  it('measures loudness and the peak between samples', () => {
    // A 1 kHz sine at -20 dBFS on both sides reads -20 LUFS.
    const heard = hear(stereo(sine(5, 997, fromDb(-20))))
    expect(heard.lufs).toBeCloseTo(-20, 0)
    expect(heard.truePeakDb).toBeCloseTo(-20, 0)
    const without = hear(stereo(sine(5, 997, fromDb(-20))), { loudness: false })
    expect(without.lufs).toBeNull()
    expect(without.truePeakDb).toBeNull()
    expect(without.averageDb).toBeCloseTo(heard.averageDb, 6)
  })

  it('counts the samples at full scale, and reads an offset', () => {
    const clipped = sine(1, 100, 1.5).map((value) => Math.max(-1, Math.min(1, value)))
    expect(hear(stereo(clipped)).overs).toBeGreaterThan(1000)
    expect(hear(stereo(sine(1, 100, 0.1).map((value) => value + 0.2))).dc).toBeCloseTo(0.2, 2)
  })

  it('leaves an offset out of the spectrum: it is no sound', () => {
    const tone = sine(4, 1000, fromDb(-20))
    const plain = new Hearing(RATE)
    plain.add(tone)
    const offset = new Hearing(RATE)
    offset.add(tone.map((value) => value + 0.2))
    const heard = offset.read()
    expect(heard.dc).toBeCloseTo(0.2, 3)
    expect(heard.brightnessHz).toBeCloseTo(1000, -1)
    expect(heard.bands.mid).toBeCloseTo(plain.read().bands.mid, 1)
    expect(heard.bands.sub).toBeLessThan(-80)
  })

  it('counts samples that are no numbers, and reads them as silence', () => {
    const tone = sine(1, 440, 0.3)
    const broken = tone.slice()
    broken[100] = NaN
    broken[200] = Infinity
    const heard = hear(stereo(broken, tone), { loudness: false })
    expect(heard.broken).toBe(2)
    expect(heard.averageDb).toBeCloseTo(hear(stereo(tone)).averageDb, 2)
    expect(Number.isFinite(heard.brightnessHz)).toBe(true)
    expect(hear(stereo(tone)).broken).toBe(0)
  })

  it('calls nothing silence, without a number that is not one', () => {
    const heard = hear(stereo(new Float32Array(RATE)))
    expect(heard.silent).toBe(true)
    expect(heard.peakDb).toBe(-Infinity)
    expect(heard.tones).toEqual([])
    expect(heard.widthDb).toBeNull()
    expect(heard.lufs).toBeNull()
    expect(heard.brightnessHz).toBe(0)
    expect(hear(stereo(sine(1, 440, fromDb(-80)))).silent).toBe(true)
    expect(hear({ sampleRate: RATE, channels: [] })).toMatchObject({ seconds: 0, silent: true })
  })

  it('reads a sound shorter than its window', () => {
    const heard = hear(stereo(sine(0.1, 880, 0.25)))
    expect(heard.seconds).toBeCloseTo(0.1, 6)
    expect(heard.averageDb).toBeCloseTo(20 * Math.log10(0.25) - 3.01, 1)
    expect(heard.bands.mid).toBeCloseTo(heard.averageDb, 0)
    expect(heard.tones[0]?.note).toBe('A5')
    expect(heard.loudestDb).toBeCloseTo(heard.averageDb, 1)
  })

  it('reads one side for both, and only as much as it is asked to', () => {
    const tone = sine(4, 440, 0.3)
    const mono = hear({ sampleRate: RATE, channels: [tone] })
    expect(mono.correlation).toBeCloseTo(1, 6)
    expect(mono.widthDb).toBeNull()
    expect(hear(stereo(tone), { maxSeconds: 1.5 }).seconds).toBeCloseTo(1.5, 3)
  })

  it('reads at another rate', () => {
    const heard = hear({ sampleRate: 44_100, channels: [sine(3, 261.63, 0.3, 44_100)] })
    expect(heard.tones[0]).toMatchObject({ note: 'C4', cents: 0 })
    expect(heard.bands.lowMid).toBeCloseTo(heard.averageDb, 1)
  })
})

describe('Hearing', () => {
  it('comes to the same however the sound is cut up as it arrives', () => {
    const left = mix(sine(3, 220, 0.2), noise(3, 0.05, 3))
    const right = mix(sine(3, 331, 0.1), noise(3, 0.05, 7))
    const whole = hear(stereo(left, right))
    for (const chunk of [128, 2048, 5000]) {
      const hearing = new Hearing(RATE, { begins: true, ends: true })
      for (let at = 0; at < left.length; at += chunk) hearing.add(left.subarray(at, at + chunk), right.subarray(at, at + chunk))
      const heard = hearing.read()
      expect(hearing.heardFrames).toBe(left.length)
      expect(heard.averageDb).toBeCloseTo(whole.averageDb, 6)
      expect(heard.bands.bass).toBeCloseTo(whole.bands.bass, 6)
      expect(heard.tones.map((tone) => tone.note)).toEqual(whole.tones.map((tone) => tone.note))
      expect(heard.overTime.db.length).toBe(whole.overTime.db.length)
      // The loudness filters round a little differently from one chunking to the next.
      expect(heard.lufs).toBeCloseTo(whole.lufs!, 3)
    }
  })

  it('can be read while it listens, and reads on', () => {
    const hearing = new Hearing(RATE, { fftSize: 4096 })
    hearing.add(sine(1, 440, 0.1))
    const first = hearing.read()
    expect(first.seconds).toBeCloseTo(1, 6)
    expect(first.averageDb).toBeCloseTo(-23.01, 1)
    hearing.add(sine(1, 440, 0.4))
    const second = hearing.read()
    expect(second.seconds).toBeCloseTo(2, 6)
    expect(second.loudestDb).toBeCloseTo(-10.97, 1)
    expect(second.quietestDb).toBeCloseTo(-23.01, 1)
    // A shorter window places a tone less finely, and still names it.
    expect(second.tones[0].note).toBe('A4')
  })

  it('refuses a window that is no power of two', () => {
    expect(() => new Hearing(RATE, { fftSize: 3000 })).toThrow(/power of two/)
  })
})

describe('noteOf', () => {
  it('names the note and the octave', () => {
    expect(noteOf(440)).toEqual({ note: 'A4', cents: 0 })
    expect(noteOf(261.63)).toEqual({ note: 'C4', cents: 0 })
    expect(noteOf(27.5)).toEqual({ note: 'A0', cents: 0 })
    expect(noteOf(466.16)).toEqual({ note: 'B♭4', cents: 0 })
    expect(noteOf(255)).toEqual({ note: 'C4', cents: -44 })
  })

  // Middle C, and a pitch so many cents above it.
  const C4 = 440 * 2 ** (-9 / 12)
  const above = (cents: number) => C4 * 2 ** (cents / 1200)
  const tunedNote = (hz: number, tuning: KeyTuning, prefer?: (key: number) => boolean) => {
    const { key, cents } = heardKey(hz, tuning, prefer)
    return { note: keyName(key), cents }
  }

  it('reads a pure third as in tune under Just, and about 14 cents flat under Equal', () => {
    expect(heardKey(C4 * (5 / 4), { tuning: 'just', root: 0 })).toEqual({ key: 64, cents: 0 })
    expect(heardKey(C4 * (5 / 4), { tuning: 'equal', root: 0 })).toEqual({ key: 64, cents: -14 })
    expect(noteOf(C4 * (5 / 4))).toEqual({ note: 'E4', cents: -14 })
    // On the root of the key: a pure third above A.
    expect(heardKey(440 * (5 / 4), { tuning: 'just', root: 9 })).toEqual({ key: 73, cents: 0 })
  })

  it('places a quarter tone of Rast on its own key, not between two', () => {
    expect(tunedNote(above(350), { tuning: 'rast', root: 0 })).toEqual({ note: 'E4', cents: 0 })
    expect(tunedNote(above(1050), { tuning: 'rast', root: 0 })).toEqual({ note: 'B4', cents: 0 })
    expect(tunedNote(above(150), { tuning: 'bayati', root: 0 })).toEqual({ note: 'D4', cents: 0 })
    // A plain E flat is still E flat.
    expect(tunedNote(above(300), { tuning: 'rast', root: 0 })).toEqual({ note: 'E♭4', cents: 0 })
  })

  it('tunes By ear against the chord that sounds', () => {
    // Under D minor, ii of C, A is a pure fifth above D: 27/16 above C.
    expect(tunedNote(C4 * (27 / 16), { tuning: 'by-ear', root: 0, chordRoot: 2 })).toEqual({ note: 'A4', cents: 0 })
    // With no chord it is a pure sixth above the root, and the same tone reads sharp of it.
    expect(tunedNote(C4 * (27 / 16), { tuning: 'by-ear', root: 0 })).toEqual({ note: 'A4', cents: 22 })
  })

  it('gives a pitch two keys of a gamelan tuning share to the key in the scale', () => {
    const slendro = { tuning: 'slendro', root: 0 } as const
    const pentatonic = (key: number) => inScale(key, { root: 0, scale: 'major-pentatonic' })
    // Slendro's third tone, 474 cents up: E and F both sound there, and E is in the scale.
    expect(heardKey(above(474), slendro, pentatonic)).toEqual({ key: 64, cents: 0 })
    // Without a scale to go by, the nearer key on the keyboard.
    expect(heardKey(above(474), slendro)).toEqual({ key: 65, cents: 0 })
    expect(heardKey(above(231), slendro, pentatonic)).toEqual({ key: 62, cents: 0 })
  })

  it('is the nearest key under Equal, whatever the scale prefers', () => {
    for (const hz of [27.5, 100, 255, 261.63, 440, 1234.5, 15_000]) {
      const exact = 69 + 12 * Math.log2(hz / 440)
      expect(heardKey(hz, { tuning: 'equal', root: 3 }, () => true)).toEqual({ key: Math.round(exact), cents: Math.round((exact - Math.round(exact)) * 100) || 0 })
    }
  })
})
