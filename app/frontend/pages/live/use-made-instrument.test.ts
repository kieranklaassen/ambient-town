// @vitest-environment jsdom

import { act, renderHook, waitFor } from '@testing-library/react'
import { describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'
import type { ZonePlan } from '@kieranklaassen/live-mix/dsp'

import type { LiveEngine, ZoneInstrument } from '@/audio/live-engine'
import { ZONE_INSTRUMENT, type MadeInstrument } from '@/audio/made-instruments'
import { takeSampleId } from '@/audio/takes'

import { NO_MADE_INSTRUMENT, madeInstrumentLine, notInLibrary, recordingGone, thinnedLine, useMadeInstrument } from './use-made-instrument'

const FELT: MadeInstrument = {
  kind: 'instrument',
  id: 'felt',
  name: 'Felt',
  from: 'played',
  take: takeSampleId(4),
  sounds: [{ name: 'C3', start: 0, frames: 1000, channels: 1 }],
  zones: [{ sample: 'C3', rootKey: 48, loKey: 0, hiKey: 127 }],
  createdAt: 1,
}

const SOUND: PlanarAudio = { sampleRate: 48000, channels: [new Float32Array(1000)] }

const fits: ZonePlan = { ok: true, zones: [], samples: ['C3'], mono: false, bytes: 4000, budgetBytes: 64_000_000, thinned: [], missing: [], problems: [] }

function fakeEngine(plan: ZonePlan | null = fits) {
  let held: ZoneInstrument | null = null
  const setZoneInstrument = vi.fn((zones: ZoneInstrument | null) => {
    held = zones
    return zones?.load ? plan : null
  })
  const engine = {
    get zoneInstrument() {
      return held
    },
    setZoneInstrument,
  }
  return { engine: engine as unknown as LiveEngine, setZoneInstrument }
}

function mount(engine: LiveEngine, start: Partial<Parameters<typeof useMadeInstrument>[0]> = {}) {
  const takeAudio = vi.fn(async (_id: number): Promise<PlanarAudio | null> => SOUND)
  const props = {
    engineRef: { current: engine },
    started: true,
    rendered: 0,
    instrumentId: ZONE_INSTRUMENT,
    named: { id: 'felt', name: 'Felt' },
    instruments: [FELT],
    takeAudio,
    ...start,
  }
  const hook = renderHook((given: typeof props) => useMadeInstrument(given), { initialProps: props })
  return { ...hook, props, takeAudio }
}

describe('the made instrument a piece plays', () => {
  it('is read from its take and handed to the engine, with how much memory it takes', async () => {
    const { engine, setZoneInstrument } = fakeEngine()
    const { result, takeAudio } = mount(engine)
    await waitFor(() => expect(result.current.usedBytes).toBe(4000))
    expect(takeAudio).toHaveBeenCalledWith(FELT.take)
    const handed = setZoneInstrument.mock.calls.at(-1)![0]!
    expect(handed.id).toBe('felt')
    expect(handed.load!.map).toEqual({ name: 'Felt', zones: FELT.zones })
    expect(handed.load!.samples.C3!.channels[0]).toHaveLength(1000)
    expect(result.current).toMatchObject({ named: { id: 'felt', name: 'Felt' }, instrument: FELT, missing: null, budgetBytes: 64_000_000, thinned: null })
    expect(madeInstrumentLine(result.current)).toBe('Felt: 0.0 of 61.0 MB of sample memory.')
  })

  it('is not read again when the graph renders, and is handed to the engine again', async () => {
    const { engine, setZoneInstrument } = fakeEngine()
    const { result, rerender, props, takeAudio } = mount(engine)
    await waitFor(() => expect(result.current.usedBytes).toBe(4000))
    const first = setZoneInstrument.mock.calls.at(-1)![0]
    rerender({ ...props, rendered: 1 })
    expect(takeAudio).toHaveBeenCalledTimes(1)
    expect(setZoneInstrument.mock.calls.at(-1)![0]).toBe(first)
  })

  it('says the instrument is not in the library, and leaves the device its own tones', async () => {
    const { engine, setZoneInstrument } = fakeEngine()
    const { result, takeAudio } = mount(engine, { instruments: [] })
    expect(result.current.missing).toBe(notInLibrary('Felt'))
    expect(result.current.missing).toMatch(/“Felt” is not in this library/)
    expect(setZoneInstrument).toHaveBeenLastCalledWith({ id: 'felt', load: null })
    expect(takeAudio).not.toHaveBeenCalled()
    expect(madeInstrumentLine(result.current)).toBe(result.current.missing)
  })

  it('says the recording is gone when its take has no audio here', async () => {
    const { engine, setZoneInstrument } = fakeEngine()
    const { result } = mount(engine, { takeAudio: async () => null })
    await waitFor(() => expect(result.current.missing).toBe(recordingGone('Felt')))
    expect(setZoneInstrument).toHaveBeenLastCalledWith({ id: 'felt', load: null })
  })

  it('says so when a take cannot be read at all, and does not throw', async () => {
    const { engine } = fakeEngine()
    const { result } = mount(engine, {
      takeAudio: async () => {
        throw new Error('The take store refused a request')
      },
    })
    await waitFor(() => expect(result.current.missing).toBe(recordingGone('Felt')))
  })

  it('says why an instrument does not fit, and what was left out of one that was thinned', async () => {
    const refused: ZonePlan = { ok: false, reason: 'it needs 81.2 MB of sample memory and the budget is 61.0 MB', bytes: 85_000_000, budgetBytes: 64_000_000, missing: [], problems: [] }
    const one = mount(fakeEngine(refused).engine)
    await waitFor(() => expect(one.result.current.missing).toMatch(/does not fit: it needs 81.2 MB/))
    const thinned: ZonePlan = { ...fits, mono: true, thinned: [{ step: 'mono', zones: 0, bytes: 10 }, { step: 'keys', zones: 4, bytes: 20 }] }
    const other = mount(fakeEngine(thinned).engine)
    await waitFor(() => expect(other.result.current.thinned).toBe('To fit 61.0 MB of sample memory, stereo was folded to mono, every other sampled key was left out.'))
    expect(thinnedLine(fits)).toBeNull()
    expect(thinnedLine(null)).toBeNull()
  })

  it('plays the piece\'s own edits of its sounds in place of the library\'s, and says so', async () => {
    const { engine, setZoneInstrument } = fakeEngine()
    // The library's sound fades in; the piece's own is cut to its second half and has no fade.
    const library: MadeInstrument = { ...FELT, sounds: [{ ...FELT.sounds[0]!, edit: { fadeIn: 100 } }] }
    const named = { id: 'felt', name: 'Felt', edits: [{ sound: 'C3', start: 500 }] }
    const { result, rerender, props, takeAudio } = mount(engine, { instruments: [library], named })
    await waitFor(() => expect(result.current.usedBytes).toBe(4000))
    const handed = setZoneInstrument.mock.calls.at(-1)![0]!
    expect(handed.load!.samples.C3!.channels[0]).toHaveLength(500)
    expect(result.current.instrument?.sounds[0]!.edit).toEqual({ start: 500 })
    expect(result.current).toMatchObject({ own: true, differs: 1 })
    expect(madeInstrumentLine(result.current)).toBe('Felt: 0.0 of 61.0 MB of sample memory. This piece keeps its own edits of its sounds: 1 plays otherwise here than in your library.')
    // The library's instrument changes: the piece, which keeps its own, plays on as it did, and its
    // sounds are not read or handed over again (a load fades what is sounding).
    const louder: MadeInstrument = { ...library, sounds: [{ ...FELT.sounds[0]!, edit: { fadeIn: 100, gainDb: 3 } }], editedAt: 9 }
    rerender({ ...props, instruments: [louder], named })
    expect(setZoneInstrument.mock.calls.at(-1)![0]).toBe(handed)
    expect(result.current.instrument?.sounds[0]!.edit).toEqual({ start: 500 })
    // Saved to the instrument, the library's is the same as the piece's.
    const same: MadeInstrument = { ...library, sounds: [{ ...FELT.sounds[0]!, edit: { start: 500 } }], editedAt: 12 }
    rerender({ ...props, instruments: [same], named })
    await waitFor(() => expect(result.current.differs).toBe(0))
    expect(setZoneInstrument.mock.calls.at(-1)![0]).toBe(handed)
    expect(takeAudio).toHaveBeenCalledTimes(1)
    expect(madeInstrumentLine(result.current)).toBe('Felt: 0.0 of 61.0 MB of sample memory. This piece keeps its own edits of its sounds; they are the same as the instrument\'s in your library.')
  })

  it('follows the library\'s instrument while the piece keeps no edits of its own', async () => {
    const { engine, setZoneInstrument } = fakeEngine()
    const { result, rerender, props } = mount(engine)
    await waitFor(() => expect(result.current.usedBytes).toBe(4000))
    expect(result.current).toMatchObject({ own: false, differs: 0, instrument: FELT })
    const cut: MadeInstrument = { ...FELT, sounds: [{ ...FELT.sounds[0]!, edit: { end: 250 } }] }
    rerender({ ...props, instruments: [cut] })
    await waitFor(() => expect(setZoneInstrument.mock.calls.at(-1)![0]!.load!.samples.C3!.channels[0]).toHaveLength(250))
    expect(result.current).toMatchObject({ own: false, differs: 0, instrument: cut })
    // Reverted from edits of its own, it is the library's again.
    rerender({ ...props, instruments: [cut], named: { id: 'felt', name: 'Felt', edits: [] } })
    await waitFor(() => expect(result.current.own).toBe(true))
    expect(setZoneInstrument.mock.calls.at(-1)![0]!.load!.samples.C3!.channels[0]).toHaveLength(1000)
    rerender({ ...props, instruments: [cut], named: { id: 'felt', name: 'Felt' } })
    await waitFor(() => expect(result.current.own).toBe(false))
    expect(setZoneInstrument.mock.calls.at(-1)![0]!.load!.samples.C3!.channels[0]).toHaveLength(250)
  })

  it('lets go of the instrument when the piece names none, or another device is under the keys', async () => {
    const { engine, setZoneInstrument } = fakeEngine()
    const { result, rerender, props } = mount(engine)
    await waitFor(() => expect(result.current.usedBytes).toBe(4000))
    rerender({ ...props, instrumentId: 'sampler' })
    expect(setZoneInstrument).toHaveBeenLastCalledWith(null)
    expect(result.current).toBe(NO_MADE_INSTRUMENT)
    rerender({ ...props, named: null as never })
    expect(result.current).toBe(NO_MADE_INSTRUMENT)
    expect(madeInstrumentLine(result.current)).toBeNull()
  })

  it('does nothing until audio has started', () => {
    const { engine, setZoneInstrument } = fakeEngine()
    const { result } = mount(engine, { started: false })
    expect(setZoneInstrument).not.toHaveBeenCalled()
    expect(result.current).toBe(NO_MADE_INSTRUMENT)
    void act(() => {})
  })
})
