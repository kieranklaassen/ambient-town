// What each cell that chooses a tuning is given: whose it is, what it hears a
// tuning on, and where a pick goes.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { createAudioTestHost } from '@/agent/testing-engine'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import { MADE_SAMPLE_ID_BASE, type MadeSound } from '@/audio/made-sounds'
import { KEYS_TUNED, instrumentOfSound, soundTuned, tunesSound } from '@/audio/own-tuning'
import { hearsTunings, type TuningPhraseAsk } from '@/audio/tuning-phrase'

import { tuningChoices } from './tuning-choices'

type Input = Parameters<typeof tuningChoices>[0]

const ASK: TuningPhraseAsk = { heard: 'chord', tuning: 'just', root: 2, scale: 'major' }
const TUNED = FACTORY_SAMPLES.find(({ id }) => tunesSound(id, undefined) === 'notes' && hearsTunings(instrumentOfSound(id, undefined)!.deviceId, false))!
const DRUMS = FACTORY_SAMPLES.find(({ id }) => tunesSound(id, undefined) === 'drums')!

const engines: { close(): Promise<void> }[] = []
afterEach(async () => {
  for (const engine of engines.splice(0)) await engine.close()
})

async function choices(over: Partial<Input> = {}) {
  const { engine } = await createAudioTestHost()
  const previewTuning = vi.fn()
  const input: Input = {
    tuning: 'just',
    tuningRoot: null,
    own: {},
    scale: { root: 2, scale: 'major' },
    live: engine,
    instrumentId: 'sine',
    instrumentName: 'Sine',
    sound: null,
    made: () => undefined,
    factory: { preview: { previewingId: null, renderingId: null, stop: vi.fn() } as unknown as Input['factory']['preview'], previewTuning, warmTuning: vi.fn() },
    setTuning: vi.fn(),
    setOwnTuning: vi.fn(),
    ...over,
  }
  engines.push(engine)
  return { ...tuningChoices(input), input, previewTuning }
}

describe('what a cell that chooses a tuning is given', () => {
  it('has the piece on its key, and on a root of its own where it was given one', async () => {
    const { piece, keys, sound } = await choices()
    expect(piece).toMatchObject({ of: null, picked: { tuning: 'just', root: null }, piece: { tuning: 'just', root: 2 } })
    // An instrument without its own follows the piece where that stands.
    expect(keys).toMatchObject({ of: 'Sine', picked: null, piece: { root: 2 }, tunes: 'notes', fromPreset: false })
    expect(sound).toBeNull()
    expect((await choices({ tuningRoot: 7 })).keys.piece.root).toBe(7)
  })

  it('sets and gives up each under its own holder', async () => {
    const { keys, sound, piece, input } = await choices({
      own: { [KEYS_TUNED]: { tuning: 'blue', preset: true } },
      sound: { sampleId: TUNED.id, name: TUNED.name } as Input['sound'],
    })
    expect(keys).toMatchObject({ picked: { tuning: 'blue', root: null }, fromPreset: true })
    keys.onPick({ tuning: 'rast', root: null })
    expect(input.setOwnTuning).toHaveBeenLastCalledWith(KEYS_TUNED, { tuning: 'rast' })
    keys.onPick(null)
    expect(input.setOwnTuning).toHaveBeenLastCalledWith(KEYS_TUNED, null)
    sound!.onPick({ tuning: 'rast', root: 4 })
    expect(input.setOwnTuning).toHaveBeenLastCalledWith(soundTuned(TUNED.id), { tuning: 'rast', root: 4 })
    piece.onPick({ tuning: 'well', root: 3 })
    expect(input.setTuning).toHaveBeenLastCalledWith({ tuning: 'well', root: 3 })
  })

  it('says which tuning a made sound was made in', async () => {
    const recipe = { sampleId: MADE_SAMPLE_ID_BASE, patch: { tuning: 'blue', instrument: { deviceId: 'sine' }, effects: [] }, notes: [{ note: 60, atSec: 0, durSec: 1 }] } as unknown as MadeSound
    const { sound } = await choices({ sound: { sampleId: recipe.sampleId, name: 'Mine' } as Input['sound'], made: () => recipe })
    expect(sound).toMatchObject({ madeIn: 'blue', tunes: 'notes', picked: null })
  })

  it('hears a tuning on the instrument, and on a plain tone where it does not show there', async () => {
    const sine = await choices()
    expect(sine.keys.hearing?.on).toBe('Sine')
    expect(sine.hear(ASK, 'keys')).toBe('instrument')
    expect(sine.previewTuning.mock.lastCall).toMatchObject([expect.stringContaining('instrument'), ASK, { deviceId: 'sine' }])
    expect(sine.hear(ASK, 'plain')).toBe('plain')
    expect(sine.previewTuning.mock.lastCall![2]).toBeNull()
    expect(sine.hear(ASK, TUNED.id)).toBe('instrument')
    expect(sine.hear(ASK, DRUMS.id)).toBe('plain')

    const felt = await choices({ instrumentId: 'felt-piano', instrumentName: 'Felt piano' })
    expect(felt.keys).toMatchObject({ tunes: 'whole-keys', hearing: { on: null } })
    expect(felt.hear(ASK, 'keys')).toBe('plain')
  })

  it('hears nothing before the audio runs', async () => {
    const { piece, keys } = await choices({ live: null })
    expect([piece.hearing, keys.hearing]).toEqual([null, null])
  })
})
