import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { afterEach, beforeAll, describe, it, vi } from 'vitest'

import { asAudioContext, createMockContext, type MockAudioContext } from '@kieranklaassen/live-mix/testing'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import { standInFor } from '@/agent/testing-engine'
import { Arrangement } from '@/pages/live/arrangement'
import { playedDocumentOf } from '@/pages/live/played-piece'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

import { MASTER_LIMITER } from './arrangement-score'
import { REJOIN_SETTLE_MS, type LiveEngine } from './live-engine'
import { loopFromSec, loopSecOf, pieceSecOf, playedLoop, setPlayedLoop } from './loop-brace'

vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('./take-recorder-processor?worker&url', () => ({ default: '/take-recorder.js' }))

const here = dirname(fileURLToPath(import.meta.url))
let engineModule: WebAssembly.Module
let plateModule: WebAssembly.Module
const mockNodeFactory: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode
beforeAll(async () => {
  engineModule = await WebAssembly.compile(await readFile(join(here, 'engine.wasm')))
  plateModule = await WebAssembly.compile(
    await readFile(join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm/plate-reverb.wasm')),
  )
})
const engines: LiveEngine[] = []
afterEach(async () => {
  for (const live of engines.splice(0)) await live.close()
  setPlayedLoop(null)
})
function stroke(id: string, startSec: number, overrides: Partial<SampleRegion> = {}): SampleRegion {
  return { ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec, sourceDurationSec: 30 }), id, durationSec: 4, ...overrides }
}
async function build(arrangement: Arrangement) {
  const { LiveEngine } = await import('./live-engine')
  const ctx = createMockContext({ sampleRate: 48000 })
  const live = await LiveEngine.create(
    asAudioContext(ctx) as AudioContext,
    {
      instrument: { wasm: engineModule, createNode: mockNodeFactory },
      plate: { wasm: plateModule, createNode: mockNodeFactory, processorUrl: '/wasm-device.js' },
      register: (devices) => standInFor(devices, MASTER_LIMITER),
      played: playedDocumentOf(arrangement),
    },
    arrangement.document,
  )
  engines.push(live)
  await live.whenRendered()
  return { ctx, live, transport: live.engine.transport }
}
const settled = () => new Promise((resolve) => setTimeout(resolve, REJOIN_SETTLE_MS + 60))
const r = (n: unknown) => +Number(n).toFixed(4)
const all = (ctx: MockAudioContext) =>
  ctx.sources.flatMap((source, index) =>
    source.startCalls.count === 0 ? [] : [{ index, when: r(source.startCalls.calls[0]![0]), offset: r(source.startCalls.calls[0]![1]), duration: r(source.startCalls.calls[0]![2]), stops: source.stopCalls.calls.map((call) => r(call[0])) }],
  )
const sounding = (ctx: MockAudioContext) => all(ctx).filter((voice) => voice.stops.length === 0 && voice.when + voice.duration > ctx.currentTime)

async function playing(atLoopSec: number, before?: (arrangement: Arrangement) => void) {
  const arrangement = new Arrangement(undefined, { bracePlays: true })
  arrangement.commit([stroke('a', 6, { durationSec: 20 })], 'Paint')
  before?.(arrangement)
  const built = await build(arrangement)
  await built.live.loadSample(7, new ArrayBuffer(30))
  await built.live.whenRendered()
  built.transport.seek(atLoopSec)
  built.transport.start()
  built.live.engine.scheduler.tick()
  built.ctx.currentTime += 1
  built.live.engine.scheduler.tick()
  return { arrangement, ...built }
}
async function measure(label: string, built: Awaited<ReturnType<typeof playing>>) {
  const { ctx, live, transport } = built
  await live.whenRendered()
  await settled()
  live.engine.scheduler.tick()
  const now = ctx.currentTime
  const pos = transport.position().positionSec
  const piece = pieceSecOf(pos)
  console.log(`${label}\n   transport ${r(pos)} of ${transport.loop.lengthSec} (enabled ${transport.loop.enabled}) = ${r(piece)} s on the piece; expected sound offset now ${r(piece - 6)}\n   all voices ${JSON.stringify(all(ctx))}\n   sounding ${JSON.stringify(sounding(ctx).map((v) => ({ ...v, atNow: r(v.offset - (v.when - now)), endsAt: r(v.offset + v.duration) })))}`)
  // and a little later nothing more starts
  ctx.currentTime += 0.5
  live.engine.scheduler.tick()
  await settled()
  console.log(`   half a second on: sounding ${JSON.stringify(sounding(ctx))}`)
}

describe('probe A', () => {
  it('measures', async () => {
    {
      const built = await playing(12)
      built.arrangement.loopAround(8, 24)
      await measure('A1 loopAround(8,24) at 13 s', built)
      built.arrangement.undo()
      await measure('A5 undo of that brace', built)
      built.arrangement.redo()
      await measure('A5b redo', built)
    }
    {
      const built = await playing(4, (arrangement) => void arrangement.loopAround(8, 24))
      built.arrangement.loopWhole()
      await measure('A2 loopWhole under [8,24) at 13 s', built)
    }
    {
      const built = await playing(4, (arrangement) => void arrangement.loopAround(8, 24))
      built.arrangement.setLoopEnabled(false)
      await measure('A3 loop off under [8,24) at 13 s', built)
      built.arrangement.setLoopEnabled(true)
      await measure('A3b loop on again', built)
    }
    {
      // as the page does: its effect tells the transport the switch ahead of the render
      const built = await playing(4, (arrangement) => void arrangement.loopAround(8, 24))
      built.arrangement.setLoopEnabled(false)
      built.transport.setLoop({ enabled: false })
      await measure('A3c loop off, the page telling the switch first', built)
      built.arrangement.setLoopEnabled(true)
      built.transport.setLoop({ enabled: true })
      await measure('A3d loop on again, the page telling the switch first', built)
    }
    {
      const built = await playing(4, (arrangement) => void arrangement.loopAround(8, 24))
      built.arrangement.loopAround(10, 22)
      await measure('A4 brace moved to [10,22) at 13 s', built)
    }
    {
      const built = await playing(28)
      built.arrangement.loopAround(8, 24)
      await measure('A6 loopAround(8,24) with the playhead outside at 29 s', built)
    }
  })
})
void loopFromSec, loopSecOf, playedLoop
