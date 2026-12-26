// What a tuning is heard on before it is taken: the notes are the tuning's,
// and so are the pitches of what is rendered. The instruments are the real
// modules, read from disk.

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { FACTORY_PEAK_DB, KEY_TUNINGS, KEY_TUNING_KEYS, peakOf, tuneKey, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { describe, expect, it } from 'vitest'

import { compileFromDisk } from '@/agent/testing'

import { BUILT_IN_INSTRUMENT } from './arrangement-score'
import { renderJobKey, runRenderJob, type RenderJob } from './render-jobs'
import {
  TUNING_LEVEL_DB,
  hearsTunings,
  phraseInstrument,
  renderPlainTone,
  tuningChord,
  tuningPhrase,
  tuningScale,
  tuningSteps,
  type TuningPhraseAsk,
} from './tuning-phrase'

const RATE = 24_000
const ask = (over: Partial<TuningPhraseAsk> = {}): TuningPhraseAsk => ({ heard: 'scale', tuning: 'just', root: 2, scale: 'major', ...over })

/** How much of `hz` there is in a stretch of audio. */
function partOf(audio: PlanarAudio, hz: number, fromSec: number, toSec: number): number {
  const [left] = audio.channels
  const from = Math.round(fromSec * audio.sampleRate)
  const frames = Math.round((toSec - fromSec) * audio.sampleRate)
  let re = 0
  let im = 0
  for (let at = 0; at < frames; at += 1) {
    const window = 0.5 - 0.5 * Math.cos((2 * Math.PI * at) / frames)
    const turn = (2 * Math.PI * hz * at) / audio.sampleRate
    re += left[from + at] * window * Math.cos(turn)
    im += left[from + at] * window * Math.sin(turn)
  }
  return Math.hypot(re, im)
}

const hzOf = (key: number) => 440 * 2 ** ((key - 69) / 12)

/** Where the tone nearest a key lies, in keys: the strongest place within a third of a key either side. */
function heardNear(audio: PlanarAudio, key: number, fromSec: number, toSec: number): number {
  let best = key
  let most = -1
  for (let cents = -34; cents <= 34; cents += 1) {
    const at = key + cents / 100
    const part = partOf(audio, hzOf(at), fromSec, toSec)
    if (part > most) [best, most] = [at, part]
  }
  return best
}

describe('the notes a tuning is heard on', () => {
  it('goes over the keys it is laid on, else over its own scale’s or the piece’s', () => {
    expect(tuningScale('slendro', 'dorian')).toEqual(KEY_TUNING_KEYS.slendro)
    expect(tuningScale('hijaz', 'major')).toEqual([0, 1, 4, 5, 7, 8, 10])
    expect(tuningScale('rast', 'minor')).toEqual([0, 2, 4, 5, 7, 9, 11])
    expect(tuningScale('just', 'dorian')).toEqual([0, 2, 3, 5, 7, 9, 10])
  })

  it('takes the third the scale has, and for a tuning of overtones the seventh with it', () => {
    expect(tuningChord('just', 'major')).toEqual([0, 4, 7, 12])
    expect(tuningChord('just', 'minor')).toEqual([0, 3, 7, 12])
    expect(tuningChord('overtones', 'minor')).toEqual([0, 4, 7, 10])
  })

  it.each(KEY_TUNINGS)('are the keys of %s where the tuning puts them, on every root', (tuning) => {
    for (const heard of ['chord', 'scale'] as const) {
      for (let root = 0; root < 12; root += 1) {
        const asked = ask({ heard, tuning, root })
        const { notes, durationSec } = tuningPhrase(asked)
        const steps = tuningSteps(asked)
        expect(notes).toHaveLength(steps.length)
        notes.forEach(({ note, atSec, durSec }, index) => {
          expect(note).toBeGreaterThan(38)
          expect(note).toBeLessThan(82)
          expect(atSec + durSec).toBeLessThan(durationSec)
          if (tuning !== 'by-ear') {
            // The lit key is the one that sounds: tuned, some octave of it is the note.
            const off = (((note - tuneKey(root + 60 + steps[index].step, { tuning, root })) % 12) + 12) % 12
            expect(Math.min(off, 12 - off)).toBeCloseTo(0, 6)
          }
        })
      }
    }
  })

  it('moves to a second chord by ear, which is pure on its own root', () => {
    const { notes } = tuningPhrase(ask({ heard: 'chord', tuning: 'by-ear', root: 0 }))
    // A minor after C major: its fifth, A to E, is 3/2, which Just leaves pure as well, and its root is A's place in the chord of the piece.
    const second = notes.slice(-3).map(({ note }) => note)
    expect(second[2] - second[0]).toBeCloseTo(12 * Math.log2(3 / 2), 6)
    expect(second[1] - second[0]).toBeCloseTo(12 * Math.log2(6 / 5), 6)
  })
})

describe('the sound of it', () => {
  it.each<KeyTuningId>([...KEY_TUNINGS])('has the pitches of %s on the plain tone', (tuning) => {
    const { notes, durationSec } = tuningPhrase(ask({ tuning }))
    const audio = renderPlainTone(notes, durationSec, RATE)
    // The line without the low root under it.
    for (const { note, atSec, durSec } of notes.slice(1, 6)) {
      expect(Math.abs(heardNear(audio, note, atSec + 0.04, atSec + durSec) - note)).toBeLessThanOrEqual(0.03)
    }
  })

  it.each(['organ', 'aurora', 'flute', BUILT_IN_INSTRUMENT])('has them on the instrument %s too, however slow it is', async (deviceId) => {
    const job: RenderJob = { kind: 'tuning', ask: ask({ heard: 'chord', tuning: 'just', root: 0 }), instrument: { deviceId } }
    const audio = await runRenderJob(job, { sampleRate: RATE, compile: compileFromDisk })
    const third = tuningPhrase(job.ask).notes[2].note
    expect(Math.abs(heardNear(audio, third, 0.8, 3) - third)).toBeLessThanOrEqual(deviceId === 'organ' || deviceId === BUILT_IN_INSTRUMENT ? 0.03 : 0.08)
  })

  it('is as loud as the other previews at most, whatever it is played on', async () => {
    for (const instrument of [undefined, { deviceId: 'organ' }, { deviceId: 'handpan' }]) {
      for (const heard of ['chord', 'scale'] as const) {
        const audio = await runRenderJob({ kind: 'tuning', ask: ask({ heard }), instrument }, { sampleRate: RATE, compile: compileFromDisk })
        expect(peakOf(audio.channels)).toBeLessThanOrEqual(10 ** (FACTORY_PEAK_DB / 20) + 1e-6)
        let sum = 0
        for (const value of audio.channels[0]) sum += value * value
        expect(10 * Math.log10(sum / audio.channels[0].length)).toBeLessThanOrEqual(TUNING_LEVEL_DB + 1)
      }
    }
  })

  it('goes by its pitches: another root is another render, and another preset too', () => {
    const key = (over: Partial<TuningPhraseAsk>, deviceId?: string) => renderJobKey({ kind: 'tuning', ask: ask(over), ...(deviceId ? { instrument: { deviceId } } : {}) })
    expect(key({})).toBe(key({}))
    expect(new Set([key({}), key({ root: 3 }), key({ tuning: 'meantone' }), key({ heard: 'chord' }), key({}, 'organ')]).size).toBe(5)
  })

  it('speaks at once on a slow instrument, and leaves a quick one as it is set', () => {
    expect(phraseInstrument({ deviceId: 'drone' }, 'scale').params).toMatchObject({ attack: 0.02, release: 0.3 })
    expect(phraseInstrument({ deviceId: 'drone', params: { attack: 5 } }, 'chord').params).toMatchObject({ attack: 0.25, release: 0.8 })
    expect(phraseInstrument({ deviceId: 'zither', params: { release: 0.1 } }, 'chord').params).toEqual({ release: 0.1 })
  })

  it('is on the plain tone for what plays whole keys, drums, a sample or a plug-in', () => {
    expect(hearsTunings('organ', false)).toBe(true)
    expect(hearsTunings(BUILT_IN_INSTRUMENT, false)).toBe(true)
    for (const id of ['felt-piano', 'thesis', 'drum-kit', 'sampler', 'grain-synth', 'zone-sampler', 'coloured-noise', 'not-here']) expect(hearsTunings(id, false), id).toBe(false)
    expect(hearsTunings('organ', true)).toBe(false)
  })
})
