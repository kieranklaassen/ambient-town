// @vitest-environment jsdom

import { act, renderHook } from '@testing-library/react'
import { describe, expect, it, vi } from 'vitest'

import { planZoneLoad } from '@kieranklaassen/live-mix/dsp'

import type { LiveEngine, LoadedSample } from '@/audio/live-engine'
import { ZONE_CAPACITY, instrumentSizes, type MadeInstrument } from '@/audio/made-instruments'
import { takeSampleId } from '@/audio/takes'
import { MadeLibrary } from './made-library'
import type { KeepOutcome } from './use-keep'
import { PULL_MAX_SEC, PULL_NOTHING_KEPT, PULL_NO_MOMENT, momentName, usePullInstrument } from './use-pull-instrument'

const RATE = 48000
const hz = (key: number) => 440 * 2 ** ((key - 69) / 12)

/** A recording: plucked C2 G2 C3 C4 G4 two seconds apart, a knock after them, and a second, softer C4. */
function recording(): Float32Array {
  const out = new Float32Array(RATE * 16)
  let seed = 3
  for (let i = 0; i < out.length; i += 1) {
    seed = (seed * 16807) % 2147483647
    out[i] = 0.0005 * (seed / 1073741823.5 - 1)
  }
  const pluck = (at: number, key: number, level: number) => {
    for (let i = 0; i < RATE * 1.5; i += 1) {
      const t = i / RATE
      out[at * RATE + i]! += level * Math.exp(-t * 5) * (Math.sin(2 * Math.PI * hz(key) * t) + 0.4 * Math.sin(4 * Math.PI * hz(key) * t)) * Math.min(1, i / 48)
    }
  }
  ;[36, 43, 48, 60, 67].forEach((key, index) => pluck(0.5 + index * 2, key, 0.5))
  for (let i = 0; i < RATE / 2; i += 1) {
    seed = (seed * 16807) % 2147483647
    out[10.5 * RATE + i]! += 0.5 * (seed / 1073741823.5 - 1) * Math.exp((-i / RATE) * 18)
  }
  pluck(12, 60, 0.03)
  return out
}

function rig({ seconds }: { seconds?: number } = {}) {
  const sound = recording()
  const loaded = { durationSec: seconds ?? sound.length / RATE, buffer: { sampleRate: RATE, numberOfChannels: 1, getChannelData: () => sound } } as unknown as LoadedSample
  const engine = { playPreview: vi.fn(), stopPreview: vi.fn() }
  const kept: { audio: { channels: Float32Array[] }; label: string }[] = []
  const keep = {
    keep: vi.fn(async (_a: unknown, _b: unknown, how: { bring: () => Promise<{ audio: { channels: Float32Array[] }; label: string; durationSec: number }[]> }): Promise<KeepOutcome> => {
      const [section] = await how.bring()
      kept.push(section!)
      return { kept: true, takes: [{ soundId: takeSampleId(kept.length), name: section!.label, durationSec: section!.durationSec, strokes: [], notes: 0 }] }
    }),
  }
  const made = new MadeLibrary(null)
  const loadMadeInstrument = vi.fn(async (_id: string): Promise<string | null> => null)
  const load = vi.fn(async (soundId: number) => (soundId === 7 ? loaded : null))
  const engineRef = { current: engine as unknown as LiveEngine }
  const hook = renderHook(() => usePullInstrument({ engineRef, started: true, load, keep: keep as never, made, loadMadeInstrument }))
  const open = async () => {
    let opened = false
    await act(async () => void (opened = await hook.result.current.open(7, 'Strings take')))
    return opened
  }
  return { ...hook, engine, keep, kept, made, loadMadeInstrument, open }
}

describe('pulling an instrument out of a recording', () => {
  it('opens a sound with every note and hit in it marked and named, and nothing kept', async () => {
    const { result, open } = rig()
    expect(await open()).toBe(true)
    expect(result.current.sound).toMatchObject({ soundId: 7, name: 'Strings take', durationSec: 16 })
    expect(result.current.moments.map(momentName)).toEqual(['C2', 'G2', 'C3', 'C4', 'G4', 'hit', 'C4'])
    expect(result.current.moments.map((moment) => Math.round(moment.fromSec * 2) / 2)).toEqual([0.5, 2.5, 4.5, 6.5, 8.5, 10.5, 12])
    expect(result.current.moments.every((moment) => !moment.kept)).toBe(true)
    // A note lands on its key; a hit lands nowhere until it is kept.
    expect(result.current.moments.map((moment) => moment.landsOn)).toEqual([36, 43, 48, 60, 67, null, 60])
    expect(result.current.usedBytes).toBe(0)
  })

  it('hears a moment at the first press and keeps it at the next; the same again lets it go', async () => {
    const { result, open, engine } = rig()
    await open()
    const id = result.current.moments[2]!.id
    act(() => result.current.press(id))
    expect(engine.playPreview).toHaveBeenCalledTimes(1)
    expect(result.current).toMatchObject({ armed: id, hearing: id })
    expect(result.current.moments[2]!.kept).toBe(false)
    act(() => result.current.press(id))
    expect(engine.playPreview).toHaveBeenCalledTimes(1)
    expect(result.current.moments[2]!.kept).toBe(true)
    expect(result.current.armed).toBeNull()
    expect(result.current.usedBytes).toBeGreaterThan(RATE * 2)
    act(() => result.current.press(id))
    expect(engine.playPreview).toHaveBeenCalledTimes(2)
    expect(result.current.moments[2]!.kept).toBe(true)
    act(() => result.current.press(id))
    expect(result.current.moments[2]!.kept).toBe(false)
    // A press on another moment hears that one: nothing is kept by it.
    act(() => result.current.press(id))
    act(() => result.current.press(result.current.moments[0]!.id))
    expect(result.current.moments.some((moment) => moment.kept)).toBe(false)
    expect(result.current.armed).toBe(result.current.moments[0]!.id)
  })

  it('puts kept hits on keys of their own from C1 up, or from the key that is chosen', async () => {
    const { result, open } = rig()
    await open()
    const hit = result.current.moments[5]!.id
    act(() => void result.current.keepMoment(hit, true))
    expect(result.current.moments[5]).toMatchObject({ kept: true, landsOn: 24 })
    act(() => result.current.setHitsFrom(36))
    expect(result.current.moments[5]!.landsOn).toBe(36)
    // A kept note has that key: the hit goes on the next.
    act(() => void result.current.keepMoment(result.current.moments[0]!.id, true))
    expect(result.current.moments[5]!.landsOn).toBe(37)
    let done = true
    act(() => void (done = result.current.keepMoment(99, true)))
    expect(done).toBe(false)
    expect(result.current.note).toBe(PULL_NO_MOMENT)
  })

  it('makes an instrument of what is kept: notes on their keys, a soft and a loud take as layers, the hit on its key', async () => {
    const { result, open, made, kept, loadMadeInstrument } = rig()
    await open()
    let count = 0
    act(() => void (count = result.current.keepAll(true)))
    expect(count).toBe(6)
    expect(result.current.moments.map((moment) => moment.kept)).toEqual([true, true, true, true, true, false, true])
    act(() => void result.current.keepMoment(result.current.moments[5]!.id, true))
    let outcome: Awaited<ReturnType<typeof result.current.make>> | null = null
    await act(async () => void (outcome = await result.current.make()))
    expect(outcome!.made).toBe(true)
    const [instrument] = made.snapshot.instruments as MadeInstrument[]
    expect(instrument).toMatchObject({ name: 'Strings take instrument', from: 'pulled', take: takeSampleId(1) })
    expect(kept[0]!.label).toBe('Strings take instrument')
    expect(instrument!.zones.map((zone) => [zone.sample, zone.rootKey, zone.loKey, zone.hiKey, zone.loVel, zone.hiVel, zone.pitchTrack])).toEqual([
      ['C2', 36, 25, 39, undefined, undefined, undefined],
      ['G2', 43, 40, 45, undefined, undefined, undefined],
      ['C3', 48, 46, 54, undefined, undefined, undefined],
      ['C4 soft', 60, 55, 63, 0, 63, undefined],
      ['C4 loud', 60, 55, 63, 64, 127, undefined],
      ['G4', 67, 64, 127, undefined, undefined, undefined],
      ['hit C1', 24, 24, 24, undefined, undefined, 0],
    ])
    const plan = planZoneLoad({ zones: [...instrument!.zones] }, instrumentSizes(instrument!, RATE), ZONE_CAPACITY)
    expect(plan.ok && plan.missing).toEqual([])
    expect(loadMadeInstrument).toHaveBeenCalledWith(instrument!.id)
    // The window shuts.
    expect(result.current.sound).toBeNull()
    expect(result.current.moments).toEqual([])
  })

  it('takes the name that was typed, and makes nothing of nothing', async () => {
    const { result, open, made } = rig()
    await open()
    let outcome: Awaited<ReturnType<typeof result.current.make>> | null = null
    await act(async () => void (outcome = await result.current.make()))
    expect(outcome).toEqual({ made: false, reason: PULL_NOTHING_KEPT })
    expect(result.current.note).toBe(PULL_NOTHING_KEPT)
    act(() => {
      result.current.setName('Cello')
      result.current.keepMoment(result.current.moments[0]!.id, true)
    })
    await act(async () => void (await result.current.make()))
    expect(made.snapshot.instruments[0]!.name).toBe('Cello')
  })

  it('lets everything go with None, and shuts without making anything', async () => {
    const { result, open, made, keep } = rig()
    await open()
    act(() => void result.current.keepAll(true))
    act(() => void result.current.keepAll(false))
    expect(result.current.moments.some((moment) => moment.kept)).toBe(false)
    act(() => result.current.close())
    expect(result.current.sound).toBeNull()
    expect(made.snapshot.instruments).toEqual([])
    expect(keep.keep).not.toHaveBeenCalled()
  })

  it('says why a sound did not open: it cannot be read, or it is too long', async () => {
    const { result } = rig()
    let opened = true
    await act(async () => void (opened = await result.current.open(8, 'Gone')))
    expect(opened).toBe(false)
    expect(result.current.note).toBe('"Gone" could not be read, so there is nothing to pull an instrument out of.')
    const long = rig({ seconds: PULL_MAX_SEC + 30 })
    expect(await long.open()).toBe(false)
    expect(long.result.current.note).toBe('"Strings take" is 630 s long: Pull instrument opens sounds of up to 600 s.')
    expect(long.result.current.sound).toBeNull()
  })
})
