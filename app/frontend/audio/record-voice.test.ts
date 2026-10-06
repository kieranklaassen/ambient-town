import { describe, expect, it } from 'vitest'

import type { TakeChunk } from './take-recorder'
import {
  VOICE_PAUSE_SEC,
  VoiceCapture,
  voicePhraseKept,
  type VoicePhrase,
  type VoiceRecorder,
} from './record-voice'

const RATE = 1000

/** A recorder that is fed by hand: every frame it was given, and what it was told to let go. */
function fakeRecorder() {
  const frames: number[] = []
  let released = 0
  let listener: ((chunk: TakeChunk) => void) | null = null
  const recorder: VoiceRecorder = {
    start: () => {},
    flush: async () => frames.length,
    slice: (from, to) => [Float32Array.from(frames.slice(Math.round(from), Math.round(to)))],
    release: (frame) => {
      released = Math.max(released, frame)
    },
    onChunk: (heard) => {
      listener = heard
      return () => {
        listener = null
      }
    },
    get endFrame() {
      return frames.length
    },
  }
  /** `sec` seconds at one level come in, in chunks of a tenth of a second. */
  const feed = (sec: number, level: number) => {
    for (let left = Math.round(sec * RATE); left > 0; left -= 100) {
      const chunk = new Float32Array(Math.min(100, left)).fill(level)
      const startFrame = frames.length
      frames.push(...chunk)
      listener?.({ startFrame, channels: [chunk] })
    }
  }
  return { recorder, feed, now: () => frames.length, released: () => released }
}

function capture(maxSec = 60) {
  const fake = fakeRecorder()
  const voice = new VoiceCapture({
    recorder: fake.recorder,
    sampleRate: RATE,
    nowFrame: fake.now,
    maxSec: () => maxSec,
    // The ring is fed as it is waited for: a quarter of a second of silence each look.
    wait: async () => fake.feed(0.25, 0),
  })
  return { ...fake, voice }
}

describe('VoiceCapture', () => {
  it('holds nothing until the voice is driven, and lets go of what comes in meanwhile', async () => {
    const { voice, feed, released } = capture()
    feed(1, 0.5)
    expect(voice.holding).toBe(false)
    expect(released()).toBe(1000)
    expect(await voice.cut()).toBeNull()
  })

  it('cuts the phrase from just before the press to where its ring died away', async () => {
    const { voice, feed } = capture()
    feed(1, 0)
    voice.drive()
    feed(2, 0.5)
    voice.rest()
    feed(0.5, 0.2)
    expect(voice.heldSec).toBeCloseTo(2.52, 2)
    const phrase = (await voice.cut()) as VoicePhrase
    // 20 ms of lead, two seconds held, half a second of ring, 50 ms of tail.
    expect(phrase.fromFrame).toBe(980)
    expect(phrase.durationSec).toBeCloseTo(2.57, 2)
    expect(phrase.audio.channels[0]![100]).toBe(0.5)
    // The ring had ended: nothing is faded.
    expect(phrase.audio.channels[0]![2500]).toBeCloseTo(0.2, 5)
    expect(voice.holding).toBe(false)
    expect(await voice.cut()).toBeNull()
  })

  it('goes on with the phrase across a short pause, and begins another after a rest', () => {
    const { voice, feed } = capture()
    voice.drive()
    feed(1, 0.5)
    voice.rest()
    feed(1, 0)
    voice.drive()
    feed(1, 0.5)
    expect(voice.heldSec).toBeCloseTo(3, 1)
    voice.rest()
    feed(VOICE_PAUSE_SEC + 0.5, 0)
    voice.drive()
    feed(0.5, 0.5)
    expect(voice.heldSec).toBeCloseTo(0.52, 2)
  })

  it('begins afresh when asked, whatever is in hand', () => {
    const { voice, feed } = capture()
    voice.drive()
    feed(2, 0.5)
    voice.drive(true)
    feed(0.5, 0.5)
    expect(voice.heldSec).toBeCloseTo(0.52, 2)
  })

  it('keeps no more of an endless hold than it may: the oldest of it falls away', () => {
    const { voice, feed } = capture(3)
    voice.drive()
    feed(10, 0.5)
    expect(voice.heldSec).toBeCloseTo(3, 1)
  })

  it('fades out a phrase that still sounds when the wait for its ring runs out', async () => {
    const fake = fakeRecorder()
    const voice = new VoiceCapture({
      recorder: fake.recorder,
      sampleRate: RATE,
      nowFrame: fake.now,
      maxSec: () => 60,
      wait: async () => fake.feed(1, 0.5),
    })
    voice.drive()
    fake.feed(1, 0.5)
    voice.rest()
    const phrase = (await voice.cut()) as VoicePhrase
    const sound = phrase.audio.channels[0]!
    expect(sound[sound.length - 1]).toBe(0)
    expect(sound[sound.length - 60]).toBe(0.5)
    expect(phrase.durationSec).toBeGreaterThan(6)
  })

  it('has nothing to cut of a press nothing sounded in', async () => {
    const { voice, feed } = capture()
    voice.drive()
    feed(1, 0)
    voice.rest()
    expect(voice.holding).toBe(false)
    expect(await voice.cut()).toBeNull()
  })
})

describe('voicePhraseKept', () => {
  const phrase = (durationSec: number): VoicePhrase => ({
    audio: { sampleRate: RATE, channels: [new Float32Array(Math.round(durationSec * RATE))] },
    fromFrame: 0,
    durationSec,
  })

  it('is one stroke where it began', () => {
    expect(voicePhraseKept(phrase(3), 10, 32).layers).toEqual([
      { startSec: 10, durationSec: 3, offsetSec: 0, fadeInSec: 0, fadeOutSec: 0 },
    ])
  })

  it('is two strokes of one take past the end of the loop', () => {
    const { layers } = voicePhraseKept(phrase(5), 30, 32)
    expect(layers.map((layer) => [layer.startSec, layer.durationSec, layer.offsetSec])).toEqual([
      [30, 2, 0],
      [0, 3, 2],
    ])
  })

  it('is never laid over itself: at most one pass of the loop', () => {
    const { layers, durationSec } = voicePhraseKept(phrase(40), 8, 32)
    expect(layers.reduce((total, layer) => total + layer.durationSec, 0)).toBe(32)
    expect(durationSec).toBe(40)
  })

  it('is one stroke where the timeline does not come round', () => {
    expect(voicePhraseKept(phrase(40), 8, null).layers).toHaveLength(1)
  })
})
