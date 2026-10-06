// @vitest-environment jsdom

import { act, renderHook } from '@testing-library/react'
import { describe, expect, it, vi } from 'vitest'

import { planZoneLoad } from '@kieranklaassen/live-mix/dsp'

import type { LiveEngine } from '@/audio/live-engine'
import { ZONE_CAPACITY, instrumentSamples, instrumentSizes, type MadeInstrument } from '@/audio/made-instruments'
import { takeSampleId } from '@/audio/takes'
import { MadeLibrary } from './made-library'
import type { KeepOutcome } from './use-keep'
import { RING_DEAF_SEC, SAMPLE_COVERED, SAMPLE_INSTRUMENT_KEY, SAMPLE_NOTHING, readPlayedAgain, ringOf, useSampleInstrument } from './use-sample-instrument'

const RATE = 48000
const hz = (key: number) => 440 * 2 ** ((key - 69) / 12)

/** A plucked note with half a second of room after it. */
function pluck(key: number, level = 0.5, seconds = 1): Float32Array {
  const out = new Float32Array(Math.round((seconds + 0.5) * RATE))
  for (let i = 0; i < seconds * RATE; i += 1) {
    const t = i / RATE
    out[i] = level * Math.exp(-t * 6) * (Math.sin(2 * Math.PI * hz(key) * t) + 0.4 * Math.sin(4 * Math.PI * hz(key) * t)) * Math.min(1, i / 48)
  }
  return out
}

function rig({ input = true }: { input?: boolean } = {}) {
  let hear: ((chunk: { channels: Float32Array[] }) => void) | null = null
  const ear = {
    sampleRate: RATE,
    endFrame: 0,
    onChunk: vi.fn((heard: (chunk: { channels: Float32Array[] }) => void) => {
      hear = heard
      return () => {
        hear = null
      }
    }),
    start: vi.fn(),
    stop: vi.fn(async () => {}),
    release: vi.fn(),
  }
  const engine = {
    context: { sampleRate: RATE },
    modeEar: vi.fn(async () => ear),
    setModeSource: vi.fn(),
    playPreview: vi.fn(),
  }
  const kept: { audio: { sampleRate: number; channels: Float32Array[] }; label: string }[] = []
  const keep = {
    keep: vi.fn(async (_a: unknown, _b: unknown, how: { bring: () => Promise<{ audio: { sampleRate: number; channels: Float32Array[] }; label: string; durationSec: number }[]> }): Promise<KeepOutcome> => {
      const [section] = await how.bring()
      kept.push(section!)
      return { kept: true, takes: [{ soundId: takeSampleId(kept.length), name: section!.label, durationSec: section!.durationSec, strokes: [], notes: 0 }] }
    }),
  }
  const items = new Map<string, string>()
  const storage = { getItem: (key: string) => items.get(key) ?? null, setItem: (key: string, value: string) => void items.set(key, value), removeItem: (key: string) => void items.delete(key) }
  const made = new MadeLibrary(storage)
  const loadMadeInstrument = vi.fn(async (_id: string): Promise<string | null> => null)
  const ensureInput = vi.fn(async () => input)
  const engineRef = { current: engine as unknown as LiveEngine }
  const hook = renderHook(() =>
    useSampleInstrument({
      engineRef,
      started: true,
      storage,
      ensureInput,
      inputRefusal: (needs) => `${needs} No microphone was found.`,
      keep: keep as never,
      made,
      loadMadeInstrument,
    }),
  )
  /** The player plays: the ear hands the sound over in chunks. */
  const play = (sound: Float32Array) =>
    act(() => {
      for (let at = 0; at < sound.length; at += 2048) hear?.({ channels: [sound.subarray(at, at + 2048)] })
    })
  return { ...hook, engine, ear, keep, kept, made, storage, loadMadeInstrument, ensureInput, play }
}

describe('sampling an instrument', () => {
  it('catches each note that is played, names it for its key and spreads it toward its neighbours', async () => {
    const { result, play, engine, ear } = rig()
    await act(async () => void (await result.current.record()))
    expect(result.current.recording).toBe(true)
    expect(engine.setModeSource).toHaveBeenLastCalledWith('instrument', 'input')
    expect(ear.start).toHaveBeenCalled()
    for (const key of [48, 36, 60]) play(pluck(key))
    expect(result.current.keys).toEqual([
      { key: 36, name: 'C2', takes: 1, layers: 1, lo: 0, hi: 42 },
      { key: 48, name: 'C3', takes: 1, layers: 1, lo: 43, hi: 54 },
      { key: 60, name: 'C4', takes: 1, layers: 1, lo: 55, hi: 127 },
    ])
    expect(result.current.last).toMatchObject({ key: 60, name: 'C4' })
    expect(Math.abs(result.current.last!.cents)).toBeLessThan(6)
    expect(result.current.usedBytes).toBeGreaterThan(3 * 0.5 * RATE * 4)
    expect(result.current.usedBytes).toBeLessThan(3 * 1.1 * RATE * 4)
    // What the ear handed over is let go as it passes.
    expect(ear.release).toHaveBeenCalled()
  })

  it('makes an instrument on Stop: one take, a recipe in the library, and it goes under the keys', async () => {
    const { result, play, kept, made, loadMadeInstrument, engine } = rig()
    await act(async () => void (await result.current.record()))
    for (const key of [36, 43, 48, 60, 67]) play(pluck(key))
    act(() => result.current.setName('  Felt   piano '))
    let outcome: Awaited<ReturnType<typeof result.current.stop>> | null = null
    await act(async () => void (outcome = await result.current.stop()))
    expect(outcome!.made).toBe(true)
    const [instrument] = made.snapshot.instruments as MadeInstrument[]
    expect(instrument).toMatchObject({ kind: 'instrument', name: 'Felt piano', from: 'played', take: takeSampleId(1) })
    expect(instrument!.zones.map((zone) => [zone.rootKey, zone.loKey, zone.hiKey])).toEqual([
      [36, 0, 39],
      [43, 40, 45],
      [48, 46, 54],
      [60, 55, 63],
      [67, 64, 127],
    ])
    expect(kept[0]!.label).toBe('Felt piano')
    // The take is the sounds back to back, and the Zone Sampler takes the recipe with it.
    const samples = instrumentSamples(instrument!, kept[0]!.audio)
    expect(Object.keys(samples)).toEqual(['C2', 'G2', 'C3', 'C4', 'G4'])
    const plan = planZoneLoad({ zones: [...instrument!.zones] }, instrumentSizes(instrument!, RATE), ZONE_CAPACITY)
    expect(plan.ok && plan.missing).toEqual([])
    expect(loadMadeInstrument).toHaveBeenCalledWith(instrument!.id)
    expect(engine.setModeSource).toHaveBeenLastCalledWith('instrument', null)
    // The panel starts again.
    expect(result.current).toMatchObject({ recording: false, keys: [], last: null, name: '', usedBytes: 0, note: null })
  })

  it('makes nothing of nothing, and says so', async () => {
    const { result, made, keep } = rig()
    await act(async () => void (await result.current.record()))
    let outcome: Awaited<ReturnType<typeof result.current.stop>> | null = null
    await act(async () => void (outcome = await result.current.stop()))
    expect(outcome).toEqual({ made: false, reason: SAMPLE_NOTHING })
    expect(result.current.note).toBe(SAMPLE_NOTHING)
    expect(made.snapshot.instruments).toEqual([])
    expect(keep.keep).not.toHaveBeenCalled()
    act(() => result.current.clearNote())
    expect(result.current.note).toBeNull()
  })

  it('lets a key played again take the old one\'s place, or take turns with it, by the switch', async () => {
    const { result, play, storage } = rig()
    await act(async () => void (await result.current.record()))
    play(pluck(60))
    play(pluck(60, 0.45))
    expect(result.current.keys).toMatchObject([{ key: 60, takes: 1, layers: 1 }])
    const one = result.current.usedBytes
    act(() => result.current.setAgain('round-robin'))
    expect(readPlayedAgain(storage)).toBe('round-robin')
    expect(JSON.parse(storage.getItem(SAMPLE_INSTRUMENT_KEY)!)).toEqual({ again: 'round-robin' })
    play(pluck(60, 0.4))
    expect(result.current.keys).toMatchObject([{ key: 60, takes: 2, layers: 1 }])
    expect(result.current.usedBytes).toBeGreaterThan(one * 1.5)
    expect(readPlayedAgain(null)).toBe('replace')
  })

  it('makes a soft and a loud take of one key two velocity layers', async () => {
    const { result, play, made } = rig()
    await act(async () => void (await result.current.record()))
    play(pluck(60, 0.6))
    play(pluck(60, 0.03))
    expect(result.current.keys).toMatchObject([{ key: 60, takes: 2, layers: 2 }])
    await act(async () => void (await result.current.stop()))
    expect(made.snapshot.instruments[0]!.zones.map((zone) => [zone.sample, zone.loVel, zone.hiVel])).toEqual([
      ['C4 soft', 0, 63],
      ['C4 loud', 64, 127],
    ])
  })

  it('asks for a key only when Next key is pressed, rings it, and does not take the ring for a note', async () => {
    const { result, play, engine } = rig()
    await act(async () => void (await result.current.record()))
    play(pluck(48))
    expect(result.current.asked).toBeNull()
    expect(engine.playPreview).not.toHaveBeenCalled()
    let asked: number | null = null
    act(() => void (asked = result.current.ringNext()))
    expect(asked).toBe(36)
    expect(result.current.asked).toBe(36)
    expect(engine.playPreview).toHaveBeenCalledTimes(1)
    // The ring comes back through the microphone, and is passed over.
    const ring = ringOf(36, RATE).channels[0]!
    const heard = new Float32Array(Math.round(RING_DEAF_SEC * RATE))
    heard.set(ring.subarray(0, Math.min(ring.length, heard.length)))
    play(heard)
    expect(result.current.keys.map((one) => one.key)).toEqual([48])
    // The key that was asked for is played: nothing is asked for any more.
    play(pluck(36))
    expect(result.current.keys.map((one) => one.key)).toEqual([36, 48])
    expect(result.current.asked).toBeNull()
  })

  it('says so when no key is of more use', async () => {
    const { result, play } = rig()
    await act(async () => void (await result.current.record()))
    for (let key = 36; key <= 84; key += 4) play(pluck(key, 0.5, 0.3))
    expect(result.current.keys).toHaveLength(13)
    act(() => void result.current.ringNext())
    expect(result.current.asked).toBeNull()
    expect(result.current.note).toBe(SAMPLE_COVERED)
  })

  it('lets the last note go, or every take of a key', async () => {
    const { result, play } = rig()
    await act(async () => void (await result.current.record()))
    for (const key of [48, 60, 72]) play(pluck(key))
    act(() => void result.current.drop())
    expect(result.current.keys.map((one) => one.key)).toEqual([48, 60])
    expect(result.current.last).toMatchObject({ key: 60 })
    let went = true
    act(() => void (went = result.current.drop(55)))
    expect(went).toBe(false)
    act(() => void result.current.drop(48))
    expect(result.current.keys.map((one) => one.key)).toEqual([60])
  })

  it('counts a sound without a pitch and lets it go', async () => {
    const { result, play } = rig()
    await act(async () => void (await result.current.record()))
    const knock = new Float32Array(RATE)
    let seed = 7
    for (let i = 0; i < RATE / 2; i += 1) {
      seed = (seed * 16807) % 2147483647
      knock[i] = 0.5 * (seed / 1073741823.5 - 1) * Math.exp((-i / RATE) * 18)
    }
    play(knock)
    expect(result.current.keys).toEqual([])
    expect(result.current.skipped).toBe(1)
  })

  it('says why it did not start when there is no input, and does not open one for an agent', async () => {
    const none = rig({ input: false })
    let on = true
    await act(async () => void (on = await none.result.current.record()))
    expect(on).toBe(false)
    expect(none.result.current.note).toBe('Instrument listens to the live input for notes. No microphone was found.')
    expect(none.result.current.recording).toBe(false)
    const agent = rig({ input: false })
    await act(async () => void (await agent.result.current.record(false)))
    expect(agent.ensureInput).not.toHaveBeenCalled()
    expect(agent.result.current.recording).toBe(true)
  })

  it('starts a new recording with nothing caught', async () => {
    const { result, play, unmount, engine } = rig()
    await act(async () => void (await result.current.record()))
    play(pluck(60))
    await act(async () => void (await result.current.record()))
    expect(result.current.keys).toHaveLength(1)
    unmount()
    expect(engine.setModeSource).toHaveBeenLastCalledWith('instrument', null)
  })
})
