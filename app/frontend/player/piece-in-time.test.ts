// A piece with a sound that keeps time (a drum loop, a pulse), opened by the
// player at the tempo it was saved at: the sound is rendered there, so it is
// as long as the piece says it is. A file of its own beside piece.test.ts:
// that one stands a loader in that makes no audio, and this one needs the
// loader itself and the renders it makes.

import { describe, expect, it, vi } from 'vitest'

describe('a piece with a sound that keeps time, saved at a tempo of its own', () => {
  it('is opened with that sound played at the piece’s tempo: as long as the piece says it is', async () => {
    vi.resetModules()
    const { readFile } = await import('node:fs/promises')
    const { fileURLToPath } = await import('node:url')
    const { asAudioContext, createMockContext } = await import('@kieranklaassen/live-mix/testing')
    const { standInFor } = await import('@/agent/testing-engine')
    const { MASTER_LIMITER } = await import('@/audio/arrangement-score')
    const { FACTORY_SAMPLES } = await import('@/audio/factory-sounds')
    const { LiveEngine } = await import('@/audio/live-engine')
    const { DEFAULT_BPM, setFieldTempo } = await import('@/audio/tempo')
    const { Arrangement } = await import('@/pages/live/arrangement')
    const { MadeLibrary } = await import('@/pages/live/made-library')
    const { packSession } = await import('@/pages/live/saved-sessions')
    const { packSessionFile } = await import('@/pages/live/session-file')
    const { createSampleRegion } = await import('@/pages/live/timeline-model')
    const { openPiece } = await import('./piece')

    // Found by what it is: the bank's sounds that keep time (a pulse, a drum loop) are still being written.
    const pulse = FACTORY_SAMPLES.find((sample) => sample.sound.bpm !== undefined)!
    const length = pulse.sound.durationSec
    const plain = FACTORY_SAMPLES.find((sample) => sample.sound.bpm === undefined)!

    // The piece: one stroke of each, painted at the tempo a new piece has, then slowed to half of it and saved.
    const painted = new Arrangement()
    painted.commit(
      [pulse, plain].map((sample, row) =>
        createSampleRegion({
          sampleId: sample.id,
          name: sample.name,
          url: sample.url,
          startSec: 0,
          row: row * 2,
          rows: 2,
          sourceDurationSec: sample.sound.durationSec,
        }),
      ),
      'Paint',
    )
    expect(pulse.sound.bpm).toBe(DEFAULT_BPM)
    painted.setTempo(DEFAULT_BPM / 2)
    const bytes = await packSessionFile(
      { name: 'Slow pulse', ...packSession(painted.serialize(), new MadeLibrary(null)) },
      new Map(),
    )
    setFieldTempo(DEFAULT_BPM)

    // Node cannot load a device module into a worklet: the engine is built on the stand-ins the tools' tests use.
    const modules = await Promise.all(
      ['../audio/engine.wasm', '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm'].map(
        async (path) => WebAssembly.compile(await readFile(new URL(path, import.meta.url))),
      ),
    )
    const context = createMockContext({ sampleRate: 48_000 })
    const createNode = ((_: unknown, name: string, options: unknown) =>
      (context as unknown as { createWorkletNode(name: string, options: unknown): unknown }).createWorkletNode(
        name,
        options,
      )) as never
    const build = LiveEngine.build.bind(LiveEngine)
    vi.spyOn(LiveEngine, 'build').mockImplementation((engine, _devices, document) =>
      build(
        engine,
        {
          instrument: { wasm: modules[0], createNode },
          plate: { wasm: modules[1], createNode, processorUrl: '/wasm-device.js' },
          register: (devices) => standInFor(devices, MASTER_LIMITER),
        },
        document,
      ),
    )

    // Nor can it fetch a file: the modules the sounds are rendered with are read from where the library has them.
    vi.stubGlobal('fetch', async (url: string | URL) => new Response(await readFile(fileURLToPath(String(url)))))
    const opened = await openPiece(bytes, { context: asAudioContext(context) as AudioContext })
    try {
      expect(opened.silent).toEqual([])
      expect(opened.arrangement.bpm).toBe(DEFAULT_BPM / 2)
      // Twice as long as it is written, in the engine and in the piece, and its stroke with it.
      expect(opened.live.sample(pulse.id)?.durationSec).toBeCloseTo(2 * length, 3)
      const stroke = opened.arrangement.strokes.find((each) => each.sampleId === pulse.id)!
      expect(stroke.sourceDurationSec).toBeCloseTo(2 * length, 3)
      expect(stroke.durationSec).toBeCloseTo(2 * length, 3)
      // The sound with no beat to it is as long as it ever was.
      expect(opened.live.sample(plain.id)?.durationSec).toBeCloseTo(plain.sound.durationSec, 3)
    } finally {
      await opened.close()
      setFieldTempo(DEFAULT_BPM)
      vi.restoreAllMocks()
      vi.unstubAllGlobals()
    }
  })
})
