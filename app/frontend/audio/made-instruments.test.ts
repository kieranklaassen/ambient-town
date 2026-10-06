import { describe, expect, it } from 'vitest'

import { STOCK_WASM_DEVICES, planZoneLoad } from '@kieranklaassen/live-mix/dsp'

import {
  ZONE_BUDGET_BYTES,
  ZONE_CAPACITY,
  ZONE_INSTRUMENT,
  budgetLine,
  instrumentBytes,
  instrumentMap,
  instrumentName,
  instrumentSamples,
  instrumentSizes,
  instrumentSummary,
  isMadeInstrument,
  keyFileName,
  keyName,
  layInstrumentSheet,
  madeInstrumentRefFrom,
  type MadeInstrument,
} from './made-instruments'
import { takeSampleId } from './takes'

const tone = (frames: number, value: number) => new Float32Array(frames).fill(value)

function instrument(change: Partial<MadeInstrument> = {}): MadeInstrument {
  return {
    kind: 'instrument',
    id: 'felt',
    name: 'Felt',
    from: 'played',
    take: takeSampleId(3),
    sounds: [
      { name: 'C3', start: 0, frames: 100, channels: 1 },
      { name: 'G3', start: 100, frames: 60, channels: 2 },
    ],
    zones: [
      { sample: 'C3', rootKey: 48, loKey: 0, hiKey: 51 },
      { sample: 'G3', rootKey: 55, loKey: 52, hiKey: 127 },
    ],
    createdAt: 1,
    ...change,
  }
}

describe('the Zone Sampler as the app knows it', () => {
  it('is the library\'s zone-sampler, with the memory the app counts against', () => {
    const device = STOCK_WASM_DEVICES.find((one) => one.id === ZONE_INSTRUMENT) as { definition?: { zones?: unknown } } | undefined
    expect(device?.definition?.zones).toEqual(ZONE_CAPACITY)
    expect(ZONE_BUDGET_BYTES).toBe(64_000_000)
    expect(budgetLine(3_355_443)).toBe('3.2 of 61.0 MB')
  })
})

describe('a made instrument', () => {
  it('is told from anything else a saved piece lists', () => {
    expect(isMadeInstrument(instrument())).toBe(true)
    expect(isMadeInstrument({ ...instrument(), kind: 'sound' })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), id: '' })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), take: 7 })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), from: 'bought' })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), sounds: [{ name: 'C3', start: 0, frames: 0, channels: 1 }] })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), zones: [{ rootKey: 48 }] })).toBe(false)
    expect(isMadeInstrument({ ...instrument(), zones: [{ sample: 'C3', rootKey: 48, loKey: 'c' }] })).toBe(false)
    expect(isMadeInstrument(null)).toBe(false)
    // A made sound's recipe is not one.
    expect(isMadeInstrument({ sampleId: 2_000_000_001, name: 'Drone', kind: 'drone' })).toBe(false)
  })

  it('reads what a piece says of its instrument', () => {
    expect(madeInstrumentRefFrom({ id: 'felt', name: 'Felt' })).toEqual({ id: 'felt', name: 'Felt' })
    expect(madeInstrumentRefFrom({ id: 'felt' })).toEqual({ id: 'felt', name: 'Instrument' })
    expect(madeInstrumentRefFrom({ name: 'Felt' })).toBeNull()
    expect(madeInstrumentRefFrom(undefined)).toBeNull()
    expect(madeInstrumentRefFrom('felt')).toBeNull()
  })

  it('counts its memory as the device does: four bytes a frame a channel', () => {
    expect(instrumentBytes(instrument().sounds)).toBe(100 * 4 + 60 * 2 * 4)
    expect(instrumentSummary(instrument())).toBe('2 keys, 0.0 MB')
    const plan = planZoneLoad(instrumentMap(instrument()), instrumentSizes(instrument(), 48000), ZONE_CAPACITY)
    expect(plan.ok && plan.bytes).toBe(instrumentBytes(instrument().sounds))
  })

  it('names keys with middle C as C4', () => {
    expect([24, 36, 43, 48, 60, 61, 70].map(keyName)).toEqual(['C1', 'C2', 'G2', 'C3', 'C4', 'C♯4', 'B♭4'])
    expect([61, 70].map(keyFileName)).toEqual(['Cs4', 'Bb4'])
  })

  it('keeps a name short and tidy', () => {
    expect(instrumentName('  Felt   piano ')).toBe('Felt piano')
    expect(instrumentName('x'.repeat(80))).toHaveLength(48)
  })
})

describe('the take that holds an instrument\'s sounds', () => {
  it('lays the sounds back to back, and cuts them out again', () => {
    const { audio, sounds } = layInstrumentSheet(
      [
        { name: 'C3', channels: [tone(100, 0.1)] },
        { name: 'G3', channels: [tone(60, 0.2), tone(60, -0.2)] },
        { name: 'empty', channels: [new Float32Array(0)] },
      ],
      44100,
    )
    expect(audio.sampleRate).toBe(44100)
    expect(audio.channels).toHaveLength(2)
    expect(audio.channels[0]).toHaveLength(160)
    expect(sounds).toEqual([
      { name: 'C3', start: 0, frames: 100, channels: 1 },
      { name: 'G3', start: 100, frames: 60, channels: 2 },
    ])
    const samples = instrumentSamples({ sounds }, audio)
    expect(samples.C3!.channels).toHaveLength(1)
    expect([...samples.C3!.channels[0]!.slice(0, 2)]).toEqual([tone(1, 0.1)[0], tone(1, 0.1)[0]])
    expect(samples.G3!.channels).toHaveLength(2)
    expect(samples.G3!.channels[1]![0]).toBeCloseTo(-0.2)
    expect(samples.G3!.sampleRate).toBe(44100)
  })

  it('stays one channel when every sound has one', () => {
    const { audio } = layInstrumentSheet([{ name: 'a', channels: [tone(10, 1)] }, { name: 'b', channels: [tone(5, 1)] }], 48000)
    expect(audio.channels).toHaveLength(1)
    expect(audio.channels[0]).toHaveLength(15)
  })

  it('leaves out a sound that runs past the end of a take cut short', () => {
    const samples = instrumentSamples(instrument(), { sampleRate: 48000, channels: [tone(120, 0)] })
    expect(Object.keys(samples)).toEqual(['C3'])
    expect(instrumentSamples(instrument(), { sampleRate: 48000, channels: [] })).toEqual({})
  })
})
