// @vitest-environment jsdom
//
// The page's sample loader and the tempo of the piece: the hook hands the
// loader the tempo it is given, tells it when that tempo has moved, and passes
// on the tempo a sound that keeps time was rendered at. The loader's own
// tests (audio/sample-loader.test.ts) stand a host in; here the host is the
// hook's, on the real engine, and the sound is really rendered.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { readFile } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { createAudioTestHost } from '@/agent/testing-engine'
import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { renderJobKey, soundJob } from '@/audio/render-jobs'
import { SampleLoader } from '@/audio/sample-loader'
import { DEFAULT_BPM } from '@/audio/tempo'
import type { SampleInfo } from '@/pages/live/timeline'
import { useSampleLoader } from '@/pages/live/use-sample-loader'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

// Found by what they are: the bank's sounds that keep time (a pulse, a drum loop) are still being written.
const pulse = FACTORY_SAMPLES.find((sample) => sample.sound.bpm !== undefined)!
const plain = FACTORY_SAMPLES.find((sample) => sample.sound.bpm === undefined)!

const engines: LiveEngine[] = []

afterEach(async () => {
  cleanup()
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
  for (const engine of engines.splice(0)) await engine.close()
})

/** The hook as the page mounts it, at a tempo the test moves; with an engine where a sound is to be rendered. */
function mounted(
  engine: LiveEngine | null = null,
  told: Pick<Parameters<typeof useSampleLoader>[0], 'onAudio' | 'onHeard'> & Partial<Pick<Parameters<typeof useSampleLoader>[0], 'setSampleInfo'>> = { onAudio: () => {} },
) {
  const rendered: [number, number, number | undefined][] = []
  const noted = new Map<number, { shift: number; bpm?: number }>()
  const engineRef = { current: engine }
  const hook = renderHook(
    ({ tempo }: { tempo: number }) =>
      useSampleLoader({
        engineRef,
        // Not started: the page would make every factory sound ready, which is no part of this.
        started: false,
        made: () => undefined,
        sampleUrl: (sampleId) => FACTORY_SAMPLES.find((sample) => sample.id === sampleId)?.url ?? null,
        takeAudio: async () => null,
        inUse: () => true,
        setSampleInfo: () => {},
        setSampleFaults: () => {},
        ...told,
        factoryShift: 0,
        factoryShiftOf: (sampleId) => noted.get(sampleId)?.shift,
        factoryRendered: (sampleId, shift, bpm) => void rendered.push([sampleId, shift, bpm]),
        factoryTempo: tempo,
        factoryTempoOf: (sampleId) => noted.get(sampleId)?.bpm,
      }),
    { initialProps: { tempo: DEFAULT_BPM } },
  )
  return { hook, rendered, noted }
}

describe('the page’s sample loader and the tempo of the piece', () => {
  it('tells the loader when the tempo has moved, once for each move and not when the page is only drawn again', () => {
    const moved = vi.spyOn(SampleLoader.prototype, 'tempoMoved')
    const key = vi.spyOn(SampleLoader.prototype, 'keyMoved')
    const { hook } = mounted()
    expect(moved).not.toHaveBeenCalled()
    hook.rerender({ tempo: DEFAULT_BPM })
    expect(moved).not.toHaveBeenCalled()
    hook.rerender({ tempo: 90 })
    expect(moved).toHaveBeenCalledTimes(1)
    hook.rerender({ tempo: 90 })
    expect(moved).toHaveBeenCalledTimes(1)
    hook.rerender({ tempo: DEFAULT_BPM })
    expect(moved).toHaveBeenCalledTimes(2)
    // The key did not move with it.
    expect(key).not.toHaveBeenCalled()
  })

  it('names a sound that keeps time by the tempo it has now, and by the tempo it was noted at once one was', () => {
    const { hook, noted } = mounted()
    const written = renderJobKey(soundJob(pulse.sound, 0))
    expect(hook.result.current.audioKey(pulse.id)).toBe(written)
    hook.rerender({ tempo: 90 })
    expect(hook.result.current.audioKey(pulse.id)).toBe(renderJobKey(soundJob(pulse.sound, 0, 90)))
    expect(hook.result.current.audioKey(pulse.id)).not.toBe(written)
    // One with no beat to it is the same audio at every tempo.
    expect(hook.result.current.audioKey(plain.id)).toBe(renderJobKey(soundJob(plain.sound, 0)))
    // What is in the engine was rendered at 75: it is named by that, whatever the tempo is now.
    noted.set(pulse.id, { shift: 0, bpm: 75 })
    expect(hook.result.current.audioKey(pulse.id)).toBe(renderJobKey(soundJob(pulse.sound, 0, 75)))
  })

  it('renders a sound that keeps time at the tempo the page has, and passes on which tempo that was', async () => {
    // Node cannot fetch a file: the modules the sound is rendered with are read from where the library has them.
    vi.stubGlobal('fetch', async (url: string | URL) => new Response(await readFile(fileURLToPath(String(url)))))
    const { engine } = await createAudioTestHost()
    engines.push(engine)
    const { hook, rendered } = mounted(engine)
    hook.rerender({ tempo: DEFAULT_BPM / 2 })

    const [slow, still] = await act(() =>
      Promise.all([
        hook.result.current.ensureSampleLoaded(pulse.id, pulse.url),
        hook.result.current.ensureSampleLoaded(plain.id, plain.url),
      ]),
    )
    // Twice as long as it is written at half the tempo; the one with no beat to it as long as it ever was.
    expect(slow?.durationSec).toBeCloseTo(2 * pulse.sound.durationSec, 3)
    expect(still?.durationSec).toBeCloseTo(plain.sound.durationSec, 3)
    expect(rendered).toContainEqual([pulse.id, 0, DEFAULT_BPM / 2])
    // No tempo is said for a sound with none.
    expect(rendered).toContainEqual([plain.id, 0, undefined])
  })

  it('says how many channels a sound has as its audio arrives, before its strokes are queued', async () => {
    vi.stubGlobal('fetch', async (url: string | URL) => new Response(await readFile(fileURLToPath(String(url)))))
    const { engine } = await createAudioTestHost()
    engines.push(engine)
    const told: string[] = []
    const { hook } = mounted(engine, {
      onHeard: (sampleId, channels) => void told.push(`heard ${sampleId} in ${channels}`),
      onAudio: () => void told.push('queued'),
    })
    await act(() => hook.result.current.ensureSampleLoaded(plain.id, plain.url))
    // A sound of an older piece is turned down before any stroke of it sounds (audio/one-channel.ts).
    expect(told).toEqual([`heard ${plain.id} in 2`, 'queued'])
  })

  it('shows a sound that keeps time as the kind its recipe names, where its render read alone is taken for another', async () => {
    vi.stubGlobal('fetch', async (url: string | URL) => new Response(await readFile(fileURLToPath(String(url)))))
    const { engine } = await createAudioTestHost()
    engines.push(engine)
    // A bar of swung hats on a kit: a beat by the bank's word, and no four hits on a straight grid for the analysis.
    const hats = FACTORY_SAMPLES.find((sample) => sample.sound.number === 423)!
    expect(hats.sound.kind).toBe('beat')
    let shown: ReadonlyMap<number, SampleInfo> = new Map()
    const { hook } = mounted(engine, {
      onAudio: () => {},
      setSampleInfo: (next) => {
        shown = typeof next === 'function' ? next(shown) : next
      },
    })
    const loaded = await act(() => hook.result.current.ensureSampleLoaded(hats.id, hats.url))
    // What the engine read from the render, and what the page shows of the sound.
    expect(loaded?.analysis?.kind).not.toBe('beat')
    expect(shown.get(hats.id)?.analysis?.kind).toBe('beat')
    expect(shown.get(hats.id)?.durationSec).toBeCloseTo(hats.sound.durationSec, 3)
    expect(shown.get(hats.id)?.peaks).toBe(loaded?.peaks)
  })
})
