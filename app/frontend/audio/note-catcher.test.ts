import { describe, expect, it } from 'vitest'

import { CATCH_MAX_SEC, NoteCatcher, catchNotes, pitchOfNote } from './note-catcher'

const RATE = 48000
const hz = (key: number) => 440 * 2 ** ((key - 69) / 12)

/** A plucked string: a few harmonics that die away, the higher ones faster. */
function pluck(key: number, seconds: number, level = 0.5, cents = 0): Float32Array {
  const out = new Float32Array(Math.round(seconds * RATE))
  const f = hz(key) * 2 ** (cents / 1200)
  for (let i = 0; i < out.length; i += 1) {
    const t = i / RATE
    let sample = 0
    for (let h = 1; h <= 5; h += 1) sample += (Math.sin(2 * Math.PI * f * h * t) / h) * Math.exp(-t * (3 + h * 1.5))
    out[i] = level * sample * Math.min(1, i / 48)
  }
  return out
}

/** A burst of noise that dies away fast: a knock. */
function knock(seconds: number, level = 0.5): Float32Array {
  const out = new Float32Array(Math.round(seconds * RATE))
  let seed = 7
  for (let i = 0; i < out.length; i += 1) {
    seed = (seed * 16807) % 2147483647
    out[i] = level * (seed / 1073741823.5 - 1) * Math.exp((-i / RATE) * 18)
  }
  return out
}

/** Sounds laid on a quiet room, each at its time in seconds. */
function room(seconds: number, sounds: [number, Float32Array][], hiss = 0.0005): Float32Array {
  const out = new Float32Array(Math.round(seconds * RATE))
  let seed = 3
  for (let i = 0; i < out.length; i += 1) {
    seed = (seed * 16807) % 2147483647
    out[i] = hiss * (seed / 1073741823.5 - 1)
  }
  for (const [at, sound] of sounds) {
    const from = Math.round(at * RATE)
    for (let i = 0; i < sound.length && from + i < out.length; i += 1) out[from + i]! += sound[i]!
  }
  return out
}

const KEYS = [36, 43, 48, 60, 67]

describe('catchNotes', () => {
  it('finds each plucked note of C2 G2 C3 C4 G4, with its key, where it starts and its sound', () => {
    const sound = room(11, KEYS.map((key, index) => [0.5 + index * 2, pluck(key, 1.8)]))
    const notes = catchNotes({ sampleRate: RATE, channels: [sound] })
    expect(notes.map((note) => note.key)).toEqual(KEYS)
    notes.forEach((note, index) => {
      expect(Math.abs(note.fromFrame / RATE - (0.5 + index * 2))).toBeLessThan(0.03)
      expect(Math.abs(note.cents)).toBeLessThan(6)
      expect(note.durationSec).toBeGreaterThan(0.6)
      expect(note.durationSec).toBeLessThan(1.9)
      expect(note.audio.channels).toHaveLength(1)
      // It starts from nothing and ends on nothing.
      expect(Math.abs(note.audio.channels[0]![0]!)).toBe(0)
      expect(Math.abs(note.audio.channels[0]!.at(-1)!)).toBeLessThan(1e-4)
    })
    expect(notes.map((note) => note.id)).toEqual([1, 2, 3, 4, 5])
  })

  it('reads how far off its key a note is, and how loud it was', () => {
    const sound = room(5, [
      [0.3, pluck(57, 1.5, 0.5, 30)],
      [2.5, pluck(57, 1.5, 0.05, -20)],
    ])
    const [sharp, flat] = catchNotes({ sampleRate: RATE, channels: [sound] })
    expect(sharp!.key).toBe(57)
    expect(Math.abs(sharp!.cents - 30)).toBeLessThan(6)
    expect(Math.abs(flat!.cents + 20)).toBeLessThan(6)
    expect(sharp!.levelDb - flat!.levelDb).toBeGreaterThan(15)
    expect(sharp!.levelDb - flat!.levelDb).toBeLessThan(25)
  })

  it('takes a note struck while the last one rings for the next note', () => {
    const sound = room(4, [
      [0.3, pluck(60, 3)],
      [1.0, pluck(64, 2.5)],
    ])
    const notes = catchNotes({ sampleRate: RATE, channels: [sound] })
    expect(notes.map((note) => note.key)).toEqual([60, 64])
    expect(Math.abs(notes[0]!.durationSec - 0.7)).toBeLessThan(0.05)
  })

  it('catches a knock as a hit with no key, and passes over a click', () => {
    const click = new Float32Array(200).fill(0.5)
    const sound = room(4, [
      [0.5, knock(0.5)],
      [2, click],
      [2.5, pluck(48, 1)],
    ])
    const notes = catchNotes({ sampleRate: RATE, channels: [sound] })
    expect(notes.map((note) => note.key)).toEqual([null, 48])
    expect(notes[0]!.cents).toBe(0)
  })

  it('finds nothing in a quiet room, or in no sound at all', () => {
    expect(catchNotes({ sampleRate: RATE, channels: [room(3, [])] })).toEqual([])
    expect(catchNotes({ sampleRate: RATE, channels: [] })).toEqual([])
  })

  it('keeps both channels of a sound that differs between them, and one of a sound that does not', () => {
    const left = room(3, [[0.5, pluck(60, 1.5)]])
    const right = room(3, [[0.5, pluck(60, 1.5, 0.2)]])
    expect(catchNotes({ sampleRate: RATE, channels: [left, right] })[0]!.audio.channels).toHaveLength(2)
    expect(catchNotes({ sampleRate: RATE, channels: [left, left.slice()] })[0]!.audio.channels).toHaveLength(1)
  })
})

describe('NoteCatcher', () => {
  it('hands notes over as they end, whatever the size of the chunks, and lets hits go unless asked for them', () => {
    const sound = room(6, [
      [0.5, pluck(55, 1.5)],
      [2.5, knock(0.5)],
      [3.5, pluck(62, 1.5)],
    ])
    const catcher = new NoteCatcher(RATE, { firstId: 10 })
    const keys: (number | null)[] = []
    for (let at = 0; at < sound.length; at += 1000) {
      catcher.push([sound.subarray(at, at + 1000)])
      for (const note of catcher.takeNotes()) keys.push(note.key)
      if (at === 48000) expect(catcher.sounding).toBe(true)
    }
    catcher.end()
    expect(keys).toEqual([55, 62])
    expect(catcher.unpitched).toBe(1)
    expect(catcher.heardSec).toBeCloseTo(6, 2)
    expect(catcher.sounding).toBe(false)
  })

  it('passes over what sounds while it is muted: the app\'s own ring of a key', () => {
    const sound = room(5, [
      [0.5, pluck(72, 1)],
      [2.5, pluck(60, 1.5)],
    ])
    const catcher = new NoteCatcher(RATE)
    catcher.mute(1.8)
    catcher.push([sound])
    catcher.end()
    expect(catcher.takeNotes().map((note) => note.key)).toEqual([60])
  })

  it('cuts a sound that never ends at the longest a note may be', () => {
    const drone = new Float32Array(RATE * 12)
    for (let i = 0; i < drone.length; i += 1) drone[i] = 0.3 * Math.sin((2 * Math.PI * 220 * i) / RATE)
    const catcher = new NoteCatcher(RATE)
    catcher.push([drone])
    const [first] = catcher.takeNotes()
    expect(first!.key).toBe(57)
    expect(first!.durationSec).toBeCloseTo(CATCH_MAX_SEC, 1)
  })
})

describe('pitchOfNote', () => {
  it('reads a low note, a high one and a short one, and none in noise', () => {
    expect(Math.round(pitchOfNote(pluck(28, 1.5), RATE)!.midi)).toBe(28)
    expect(Math.round(pitchOfNote(pluck(96, 1), RATE)!.midi)).toBe(96)
    expect(Math.round(pitchOfNote(pluck(72, 0.09), RATE)!.midi)).toBe(72)
    expect(pitchOfNote(knock(0.5), RATE)).toBeNull()
    expect(pitchOfNote(new Float32Array(100), RATE)).toBeNull()
  })
})
