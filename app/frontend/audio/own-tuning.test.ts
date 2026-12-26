// Which tuning each thing that plays is in, and that what is rendered sounds
// there: the renders run the real modules, read from disk.

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import { KEY_TUNINGS, tuneKey } from '@kieranklaassen/live-mix/dsp'
import { describe, expect, it } from 'vitest'

import { compileFromDisk } from '@/agent/testing'

import { BUILT_IN_INSTRUMENT, createArrangementScore } from './arrangement-score'
import { FACTORY_SAMPLES, variantSampleId } from './factory-sounds'
import { madeKeyTuning, renderMadeSound } from './made-render'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from './made-sounds'
import { midiToFrequency } from './midi'
import {
  KEYS_TUNED,
  ownTuningsFrom,
  sameTunings,
  soundTuned,
  soundTunedAs,
  tunedAs,
  tunesInstrument,
  tunesSound,
  tuningsOf,
  withOwnTuning,
  type PieceTunings,
} from './own-tuning'
import { wayTakeSampleId, wayTakeUrl } from './way-takes'

const RATE = 48_000
const inJustOnD = (own: PieceTunings['own'] = {}): PieceTunings => ({ piece: { tuning: 'just', root: 2 }, own })

/** One long note on the plain sine, so its pitch can be counted. */
const made = (note: number, over: Partial<MadeSound> = {}): MadeSound => ({
  sampleId: MADE_SAMPLE_ID_BASE,
  name: 'One note',
  kind: 'pad',
  description: '',
  patch: { id: 'one', name: 'One', category: 'made', description: '', instrument: { deviceId: BUILT_IN_INSTRUMENT }, effects: [] },
  notes: [{ note, atSec: 0, durSec: 2 }],
  source: null,
  durationSec: 2,
  skipSec: 0,
  loopCrossfadeSec: 0,
  fadeOutSec: 0.05,
  peakDb: -6,
  ...over,
})

/** The pitch of a steady tone between a half and one and a half seconds, by its upward crossings. */
function hzOf({ channels: [left] }: PlanarAudio): number {
  const crossings: number[] = []
  for (let at = RATE * 0.5; at < RATE * 1.5; at += 1) {
    if (left[at - 1] < 0 && left[at] >= 0) crossings.push(at - left[at] / (left[at] - left[at - 1]))
  }
  return ((crossings.length - 1) * RATE) / (crossings[crossings.length - 1] - crossings[0])
}

describe('the tuning something plays in', () => {
  it('is the piece’s until it has its own, on the root of its own or the piece’s', () => {
    expect(tunedAs(inJustOnD(), KEYS_TUNED)).toEqual({ tuning: 'just', root: 2 })
    expect(tunedAs(inJustOnD({ synth: { tuning: 'pelog' } }), KEYS_TUNED)).toEqual({ tuning: 'pelog', root: 2, own: true })
    expect(tunedAs(inJustOnD({ synth: { tuning: 'pelog', root: 7 } }), KEYS_TUNED)).toEqual({ tuning: 'pelog', root: 7, own: true })
    // Equal is a tuning of its own too: it keeps one thing plain in a tuned piece.
    expect(tunedAs(inJustOnD({ synth: { tuning: 'equal' } }), KEYS_TUNED)).toEqual({ tuning: 'equal', root: 2, own: true })
  })

  it('is a sound’s for its variants and for the passes of a way it is played', () => {
    const [sample] = FACTORY_SAMPLES
    const own = { [soundTuned(sample.id)]: { tuning: 'blue' as const } }
    const way = { way: 'mirror', seed: 1, far: 50, take: 0 }
    const pass = wayTakeSampleId(wayTakeUrl(sample.url, way))!
    for (const id of [sample.id, variantSampleId(sample.sound, 3, { touch: 25 }), pass]) {
      expect(soundTunedAs(inJustOnD(own), id).tuning, String(id)).toBe('blue')
    }
    expect(soundTunedAs(inJustOnD(own), FACTORY_SAMPLES[1].id).tuning).toBe('just')
    // A made sound's pass too, which is known by its url alone.
    const madePass = wayTakeSampleId(wayTakeUrl(madeSoundUrl(MADE_SAMPLE_ID_BASE), way))!
    expect(soundTunedAs(inJustOnD({ [soundTuned(MADE_SAMPLE_ID_BASE)]: { tuning: 'sevens' } }), madePass).tuning).toBe('sevens')
  })

  it('is read from a piece, on the root of its key unless it names one', () => {
    const score = createArrangementScore()
    expect(tuningsOf(score)).toEqual({ piece: { tuning: 'equal', root: 0 }, own: {} })
    score.meta = { ...score.meta, key: { root: 5, scale: 'minor' }, tuning: { name: 'rast' }, tunings: { synth: { name: 'hijaz', root: 1, preset: true } } }
    expect(tuningsOf(score)).toEqual({ piece: { tuning: 'rast', root: 5 }, own: { synth: { tuning: 'hijaz', root: 1, preset: true } } })
    score.meta = { ...score.meta, tuning: { name: 'rast', root: 9 } }
    expect(tuningsOf(score).piece).toEqual({ tuning: 'rast', root: 9 })
  })

  it('reads past what is no tuning', () => {
    expect(ownTuningsFrom(undefined)).toEqual({})
    expect(ownTuningsFrom(['just'])).toEqual({})
    expect(ownTuningsFrom({ synth: 'just', 'brush-1': { name: 'nothing' }, 'brush-2': { name: 'just', root: 12 } })).toEqual({ 'brush-2': { tuning: 'just' } })
    expect(withOwnTuning(null, 'synth', null)).toBeNull()
    expect(withOwnTuning({ 'brush-1': { name: 'nothing' } }, 'synth', null)).toEqual({ 'brush-1': { name: 'nothing' } })
  })

  it('is the same in two pieces that say the same in another order', () => {
    const one = inJustOnD({ synth: { tuning: 'blue' }, 'brush-1': { tuning: 'just', root: 1 } })
    expect(sameTunings(one, inJustOnD({ 'brush-1': { tuning: 'just', root: 1 }, synth: { tuning: 'blue' } }))).toBe(true)
    expect(sameTunings(one, inJustOnD({ 'brush-1': { tuning: 'just' }, synth: { tuning: 'blue' } }))).toBe(false)
    expect(sameTunings(one, inJustOnD())).toBe(false)
  })
})

describe('what a tuning does to it', () => {
  it('tunes notes, goes to the nearest key of what plays whole keys, and leaves drums and recordings', () => {
    expect(tunesInstrument('organ', false)).toBe('notes')
    expect(tunesInstrument(BUILT_IN_INSTRUMENT, false)).toBe('notes')
    expect(tunesInstrument('felt-piano', false)).toBe('whole-keys')
    expect(tunesInstrument('thesis', false)).toBe('whole-keys')
    expect(tunesInstrument('some-plugin', true)).toBe('whole-keys')
    expect(tunesInstrument('drum-kit', false)).toBe('drums')
  })

  it('says so of every factory sound, and of a made one by its recipe', () => {
    const kit = FACTORY_SAMPLES.find(({ sound }) => sound.kit)!
    expect(tunesSound(kit.id, undefined)).toBe('drums')
    expect(tunesSound(7, undefined)).toBe('none')
    expect(tunesSound(made(60).sampleId, made(60))).toBe('notes')
    expect(tunesSound(made(60).sampleId, made(60, { notes: [] }))).toBe('none')
    expect(tunesSound(made(60).sampleId, made(60, { patch: { ...made(60).patch, instrument: undefined } }))).toBe('none')
    // Most of the bank has notes to tune.
    const notes = FACTORY_SAMPLES.filter(({ id }) => tunesSound(id, undefined) === 'notes')
    expect(notes.length).toBeGreaterThan(FACTORY_SAMPLES.length / 2)
  })
})

describe('what is rendered', () => {
  const heard = async (recipe: MadeSound, tunings: PieceTunings) =>
    hzOf(
      await renderMadeSound(recipe, {
        sampleRate: RATE,
        compile: compileFromDisk,
        keyTuning: madeKeyTuning(recipe, soundTunedAs(tunings, recipe.sampleId)),
      }),
    )
  const cents = (hz: number, key: number) => 1200 * Math.log2(hz / midiToFrequency(key))

  it('sounds in the piece’s tuning, in its patch’s where that has one, and in its own before both', async () => {
    const plain = made(66)
    const patched = made(66, { patch: { ...plain.patch, tuning: 'blue' } })
    const own = inJustOnD({ [soundTuned(plain.sampleId)]: { tuning: 'pythagorean', root: 9 } })
    const at = (tuning: (typeof KEY_TUNINGS)[number], root: number) => cents(midiToFrequency(tuneKey(66, { tuning, root })), 66)
    expect(cents(await heard(plain, { piece: { tuning: 'equal', root: 2 }, own: {} }), 66)).toBeCloseTo(0, 0)
    expect(cents(await heard(plain, inJustOnD()), 66)).toBeCloseTo(at('just', 2), 0)
    expect(cents(await heard(patched, inJustOnD()), 66)).toBeCloseTo(at('blue', 2), 0)
    expect(cents(await heard(patched, { piece: { tuning: 'equal', root: 2 }, own: {} }), 66)).toBeCloseTo(at('blue', 2), 0)
    expect(cents(await heard(plain, own), 66)).toBeCloseTo(at('pythagorean', 9), 0)
    expect(cents(await heard(patched, own), 66)).toBeCloseTo(at('pythagorean', 9), 0)
    // Kept in Equal by hand, in a tuned piece and over a tuned patch.
    expect(cents(await heard(patched, inJustOnD({ [soundTuned(plain.sampleId)]: { tuning: 'equal' } })), 66)).toBeCloseTo(0, 0)
  }, 60_000)

  it('lands where the sums say in every tuning there is', async () => {
    for (const tuning of KEY_TUNINGS) {
      const key = 63
      const hz = await heard(made(key), { piece: { tuning, root: 0 }, own: {} })
      expect(Math.abs(cents(hz, key) - 100 * (tuneKey(key, { tuning, root: 0 }) - key)), tuning).toBeLessThan(0.5)
    }
  }, 120_000)
})
