import { describe, expect, it } from 'vitest'

import { PREVIEW_SECONDS } from '@kieranklaassen/live-mix/dsp'

import { compileFromDisk } from '@/agent/testing'

import {
  PREVIEW_KEYS_MAX,
  instrumentIdOfPatch,
  instrumentParams,
  instrumentPatch,
  instrumentPatchId,
  instrumentPhrase,
  instrumentStamp,
  previewKeys,
  renderInstrumentPreview,
} from './instrument-preview'
import { ZONE_INSTRUMENT, withEditedSounds, type MadeInstrument } from './made-instruments'
import { takeSampleId } from './takes'

const RATE = 24000

/** One second of a steady tone at `hz`, loud from its first frame to its last. */
function tone(hz: number, frames = RATE): Float32Array {
  return Float32Array.from({ length: frames }, (_, index) => 0.5 * Math.sin((2 * Math.PI * hz * index) / RATE))
}

/** Two sampled keys, an octave apart, each a second of its own tone: back to back in one take. */
function felt(change: Partial<MadeInstrument> = {}): MadeInstrument {
  return {
    kind: 'instrument',
    id: 'felt',
    name: 'Felt',
    from: 'played',
    take: takeSampleId(3),
    sounds: [
      { name: 'C3', start: 0, frames: RATE, channels: 1 },
      { name: 'C4', start: RATE, frames: RATE, channels: 1 },
    ],
    zones: [
      { sample: 'C3', rootKey: 48, loKey: 0, hiKey: 53 },
      { sample: 'C4', rootKey: 60, loKey: 54, hiKey: 127 },
    ],
    createdAt: 1,
    ...change,
  }
}

function take(): { sampleRate: number; channels: Float32Array[] } {
  const channel = new Float32Array(RATE * 2)
  channel.set(tone(130.81), 0)
  channel.set(tone(261.63), RATE)
  return { sampleRate: RATE, channels: [channel] }
}

/** The loudest sample between two times of a render. */
function peak(audio: { sampleRate: number; channels: readonly Float32Array[] }, fromSec: number, toSec: number): number {
  let loudest = 0
  for (const channel of audio.channels) {
    for (let index = Math.floor(fromSec * audio.sampleRate); index < Math.min(channel.length, Math.floor(toSec * audio.sampleRate)); index += 1) {
      loudest = Math.max(loudest, Math.abs(channel[index]!))
    }
  }
  return loudest
}

describe('an instrument of your own as a row of the preset list', () => {
  it('goes by an id no preset has, and is found again by it', () => {
    expect(instrumentPatchId('felt')).toBe('instrument:felt')
    expect(instrumentIdOfPatch('instrument:felt')).toBe('felt')
    expect(instrumentIdOfPatch('made-warm-pad')).toBeNull()
    expect(instrumentIdOfPatch('fm-keys-glass')).toBeNull()
  })

  it('is a preset of the Zone Sampler with nothing after it, and says what it is', () => {
    const patch = instrumentPatch(felt({ from: 'imported', attackSec: 0.2, releaseSec: 40 }))
    expect(patch.instrument).toEqual({ deviceId: ZONE_INSTRUMENT, params: { attack: 0.2, release: 12 } })
    expect(patch.effects).toEqual([])
    expect(patch.name).toBe('Felt')
    expect(patch.description).toBe('An instrument of your own, opened from an instrument file: 2 keys, 0.2 MB. Its sounds are one recording under Takes.')
    expect(instrumentParams(felt())).toEqual({})
  })
})

describe('the phrase an instrument is heard on', () => {
  it('is its sampled keys once each, lowest first', () => {
    const { phrase, durationSec } = instrumentPhrase(felt())
    expect(phrase.notes.map((note) => note.note)).toEqual([48, 60])
    expect(phrase.notes[0]!.atSec).toBe(0)
    expect(phrase.notes[1]!.atSec).toBeGreaterThan(phrase.notes[0]!.durSec)
    expect(durationSec).toBeLessThanOrEqual(PREVIEW_SECONDS)
    expect(durationSec).toBeGreaterThan(phrase.notes[1]!.atSec + 1)
  })

  it('counts a key once however many layers and turns it has', () => {
    const layered = felt({ zones: [{ sample: 'C3', rootKey: 48, loVel: 0, hiVel: 63 }, { sample: 'C4', rootKey: 48, loVel: 64, hiVel: 127 }] })
    expect(previewKeys(layered)).toEqual([48])
    expect(instrumentPhrase(layered).durationSec).toBeLessThan(2)
  })

  it('plays a spread of the keys of an instrument that has many, from its lowest to its highest, inside eight seconds', () => {
    const many = felt({ zones: Array.from({ length: 61 }, (_, index) => ({ sample: 'C3', rootKey: 36 + index })) })
    const keys = previewKeys(many)
    expect(keys).toHaveLength(PREVIEW_KEYS_MAX)
    expect(keys[0]).toBe(36)
    expect(keys.at(-1)).toBe(96)
    expect([...keys].sort((a, b) => a - b)).toEqual(keys)
    const { phrase, durationSec } = instrumentPhrase(many)
    expect(durationSec).toBeLessThanOrEqual(PREVIEW_SECONDS)
    expect(phrase.notes.at(-1)!.atSec).toBeLessThan(durationSec - 1)
  })
})

describe('the preview cache', () => {
  it('tells an edited instrument from itself before the edit, and not a renamed one', () => {
    const before = instrumentStamp(felt())
    expect(instrumentStamp(felt({ name: 'Felt, renamed' }))).toBe(before)
    expect(instrumentStamp(withEditedSounds(felt(), 'C3', { fadeOut: 100 }, 5))).not.toBe(before)
    expect(instrumentStamp(felt({ id: 'other' }))).not.toBe(before)
  })
})

describe('a preview of an instrument', () => {
  const context = { sampleRate: RATE, compile: compileFromDisk, sliceMs: 0 }

  it('is the instrument itself through the Zone Sampler: both keys sound, one after the other', async () => {
    const audio = await renderInstrumentPreview(felt(), take(), context)
    const { phrase, durationSec } = instrumentPhrase(felt())
    expect(audio.sampleRate).toBe(RATE)
    expect(audio.channels[0]!.length).toBe(Math.round(durationSec * RATE))
    const second = phrase.notes[1]!.atSec
    expect(peak(audio, 0.05, 0.4)).toBeGreaterThan(0.1)
    expect(peak(audio, second + 0.05, second + 0.4)).toBeGreaterThan(0.1)
    // As loud as any preview: its peak is the bank's.
    expect(peak(audio, 0, durationSec)).toBeCloseTo(10 ** (-6 / 20), 2)
  })

  it('plays a sound as it was edited: one cut to its last tenth of a second is over a tenth of a second in', async () => {
    const whole = await renderInstrumentPreview(felt(), take(), context)
    const cut = await renderInstrumentPreview(withEditedSounds(felt(), 'C3', { start: Math.round(RATE * 0.9) }, 5), take(), context)
    // Whole, the first key still sounds half a second in; cut, it has ended by then.
    expect(peak(whole, 0.45, 0.55)).toBeGreaterThan(0.1)
    expect(peak(cut, 0.45, 0.55)).toBeLessThan(0.02)
    expect(peak(cut, 0, 0.1)).toBeGreaterThan(0.1)
  })

  it('says why when the recording does not hold its sounds', async () => {
    const short = { sampleRate: RATE, channels: [new Float32Array(10)] }
    expect(() => renderInstrumentPreview(felt(), short, context)).toThrow(/“Felt” cannot be heard/)
  })
})
