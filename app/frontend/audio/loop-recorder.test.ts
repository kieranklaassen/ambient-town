// The loop recorder against the library's mocks. The capture worklet is stood
// in for by a pump that posts what it would have, with every sample holding
// its own frame number, so a layer can be checked to the sample.

import { describe, expect, it, vi } from 'vitest'

import {
  asAudioContext,
  asAudioNode,
  createMockContext,
  type MockAudioContext,
  type MockAudioNode,
  type MockAudioWorkletNode,
} from '@kieranklaassen/live-mix/testing'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import {
  BRIDGE_FADE_IN_SEC,
  BRIDGE_LATE_LEAD_SEC,
  BRIDGE_LEAD_SEC,
  BRIDGE_MAX_SEC,
  HANDOVER_LEAD_SEC,
  HANDOVER_TIME_CONSTANT_SEC,
  LoopRecorder,
  TakeBridge,
  plainStandIn,
  type LoopTransport,
  type RecordedLayer,
  type RecordingProgress,
  type StandInOutput,
} from './loop-recorder'
import { TAKE_CHUNK_FRAMES, TakeRecorder, type TakeRecorderMessage } from './take-recorder'

vi.mock('./take-recorder-processor?worker&url', () => ({ default: '/take-recorder.js' }))

const RATE = 48000
const LOOP = 4
const LATENCY = 0.02
/** The transport was started at this audio-clock time, from the top. */
const STARTED_AT = 10

const createNode: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode

const settle = () => new Promise<void>((resolve) => setTimeout(resolve, 0))

/** What the worklet does, driven by the mock clock: full chunks as time passes, the rest on a flush. */
function pumpFor(ctx: MockAudioContext, node: MockAudioWorkletNode) {
  let recording = false
  let next = 0
  const frame = () => Math.round(ctx.currentTime * RATE)
  const post = (to: number) => {
    if (to <= next) return
    const left = Float32Array.from({ length: to - next }, (_, index) => next + index)
    node.port.receive({ type: 'chunk', startFrame: next, channels: [left, left.slice()] })
    next = to
  }
  let answers = true
  node.port.postMessage = (message: unknown) => {
    const asked = message as TakeRecorderMessage
    if (asked.type === 'start') {
      recording = true
      next = frame()
      return
    }
    if (!answers) return
    queueMicrotask(() => {
      if (recording) post(frame())
      if (asked.type === 'stop') recording = false
      node.port.receive({ type: 'flushed', id: asked.id, frame: frame() })
    })
  }
  return {
    run() {
      if (!recording) return
      while (next + TAKE_CHUNK_FRAMES <= frame()) post(next + TAKE_CHUNK_FRAMES)
    },
    goQuiet() {
      answers = false
    },
    answerAgain() {
      answers = true
    },
  }
}

function fakeTransport(positionSec = 0, loop = { enabled: true, lengthSec: LOOP }) {
  const listeners = new Set<(change: { reason: string }) => void>()
  const transport = {
    state: 'playing' as LoopTransport['state'],
    anchor: { contextTime: STARTED_AT, positionSec } as LoopTransport['anchor'],
    loop,
    onChange(listener: (change: { reason: string }) => void) {
      listeners.add(listener)
      return () => listeners.delete(listener)
    },
  }
  return {
    transport,
    change(reason: string) {
      // A start and a change of speed leave it playing; anything else has stopped or moved it.
      if (reason !== 'start' && reason !== 'rate') {
        transport.state = reason === 'pause' ? 'paused' : 'stopped'
        transport.anchor = null
      }
      for (const listener of [...listeners]) listener({ reason })
    },
    /** The playhead is put somewhere else and the transport plays on: a jump, a nudge, a change of the loop. */
    move(reason: 'seek' | 'loop', contextTime: number, positionSec: number) {
      transport.anchor = { contextTime, positionSec }
      for (const listener of [...listeners]) listener({ reason })
    },
  }
}

/** A stand-in played straight into `node`. */
const plain = (ctx: MockAudioContext, node: MockAudioNode) => plainStandIn(asAudioContext(ctx), asAudioNode(node))

async function build(
  options: {
    positionSec?: number
    loop?: { enabled: boolean; lengthSec: number }
    steady?: (transport: ReturnType<typeof fakeTransport>['transport']) => void
    beatSec?: () => number
    latencySec?: () => number
  } = {},
) {
  const ctx = createMockContext({ sampleRate: RATE, currentTime: STARTED_AT })
  const recorder = await TakeRecorder.create(asAudioContext(ctx), { createNode })
  const pump = pumpFor(ctx, ctx.workletNodes[0]!)
  const { transport, change, move } = fakeTransport(options.positionSec, options.loop)
  const ticks = new Set<() => void>()
  const output = ctx.createGain()
  const layers: RecordedLayer[] = []
  const progress: (RecordingProgress | null)[] = []
  const ended: (Error | null)[] = []
  // The pass each stand-in was made for, in order.
  const bridged: number[] = []
  const looper = new LoopRecorder({
    context: asAudioContext(ctx),
    transport,
    ticker: {
      onTick(listener) {
        ticks.add(listener)
        return () => ticks.delete(listener)
      },
    },
    recorder,
    latencySec: options.latencySec ?? (() => LATENCY),
    bridgeOutput: (pass) => {
      bridged.push(pass)
      return plain(ctx, output)
    },
    steady: options.steady && (() => options.steady!(transport)),
    beatSec: options.beatSec,
    onLayer: (layer) => layers.push(layer),
    onProgress: (now) => progress.push(now),
    onEnd: (error) => ended.push(error),
    // The tail of a recording arrives while the clock runs on.
    wait: async (ms) => {
      ctx.currentTime += ms / 1000
    },
  })
  /** Run the clock to `time` in scheduler-sized steps. */
  const runTo = async (time: number) => {
    while (ctx.currentTime < time - 1e-9) {
      ctx.currentTime = Math.min(time, ctx.currentTime + 0.04)
      pump.run()
      for (const tick of [...ticks]) tick()
      await settle()
    }
  }
  return { ctx, recorder, pump, transport, change, move, looper, layers, progress, ended, output, bridged, runTo }
}

const frameOf = (contextTime: number) => Math.round((contextTime + LATENCY) * RATE)

describe('LoopRecorder', () => {
  it('only records while the transport plays', async () => {
    const { looper, transport, recorder } = await build()
    transport.state = 'stopped'
    expect(looper.start()).toBe(false)
    expect(looper.state).toBe('idle')
    expect(recorder.recording).toBe(false)
    transport.state = 'playing'
    expect(looper.start()).toBe(true)
    expect(looper.state).toBe('recording')
    // One recording at a time.
    expect(looper.start()).toBe(false)
  })

  it('lays a recording down where it was played, a round trip before it arrived', async () => {
    const { looper, layers, ended, runTo, progress } = await build()
    await runTo(STARTED_AT + 1)
    expect(looper.start()).toBe(true)
    await runTo(STARTED_AT + 2.5)
    await looper.stop()

    expect(layers).toHaveLength(1)
    const [{ layer, audio, bridge, last }] = layers
    expect(layer.pass).toBe(0)
    expect(layer.startSec).toBeCloseTo(1 - LATENCY, 4)
    expect(layer.durationSec).toBeCloseTo(1.5 + LATENCY, 4)
    expect(last).toBe(true)
    // The loop is not about to bring it round: no stand-in.
    expect(bridge).toBeNull()
    // Recording into a transport already running keeps what was captured from the press on,
    // and runs to what was played at the moment of the stop.
    expect(audio.sampleRate).toBe(RATE)
    expect(audio.channels).toHaveLength(2)
    expect(audio.channels[0]![0]).toBe(Math.round((STARTED_AT + 1) * RATE))
    expect(audio.channels[0]!.at(-1)).toBe(frameOf(STARTED_AT + 2.5) - 1)
    expect(ended).toEqual([null])
    expect(looper.state).toBe('idle')
    expect(progress.at(-1)).toBeNull()
  })

  it('drops what was played before the transport ran', async () => {
    // Record starts the transport and the recording in the same moment.
    const { looper, layers, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + 1)
    await looper.stop()
    expect(layers[0]!.layer.startSec).toBe(0)
    expect(layers[0]!.audio.channels[0]![0]).toBe(frameOf(STARTED_AT))
    expect(layers[0]!.layer.durationSec).toBeCloseTo(1, 4)
  })

  it('reports the layer being recorded as it grows', async () => {
    const { looper, progress, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + 1)
    const now = progress.at(-1)!
    expect(now.pass).toBe(0)
    expect(now.startSec).toBe(0)
    // Up to the last whole chunk in hand.
    expect(now.durationSec).toBeGreaterThan(0.9)
    expect(now.durationSec).toBeLessThanOrEqual(1)
    expect(now.peaks.max.length).toBe(now.peaks.min.length)
    expect(now.peaks.max.length).toBeGreaterThan(40)
    // The fake signal climbs, so the peaks do.
    expect(now.peaks.max.at(-1)!).toBeGreaterThan(now.peaks.max[0]!)
  })

  it('cuts a layer each time the loop comes round, sample to sample, and keeps recording', async () => {
    const { ctx, looper, layers, progress, runTo, recorder } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP + 0.3)

    expect(layers).toHaveLength(1)
    const first = layers[0]!
    expect(first.layer).toMatchObject({ pass: 0, startSec: 0, wrapped: true })
    expect(first.layer.durationSec).toBeCloseTo(LOOP, 4)
    expect(first.last).toBe(false)
    expect(first.audio.channels[0]).toHaveLength(LOOP * RATE)
    expect(first.audio.channels[0]![0]).toBe(frameOf(STARTED_AT))
    expect(first.audio.channels[0]!.at(-1)).toBe(frameOf(STARTED_AT + LOOP) - 1)
    expect(looper.state).toBe('recording')
    // What was cut has been let go of.
    expect(recorder.firstFrame).toBeGreaterThanOrEqual(frameOf(STARTED_AT + LOOP) - TAKE_CHUNK_FRAMES)
    // The next layer is already drawing from the top.
    expect(progress.at(-1)).toMatchObject({ pass: 1, startSec: 0 })
    expect(progress.at(-1)!.durationSec).toBeGreaterThan(0.1)

    await runTo(STARTED_AT + LOOP + 1.5)
    await looper.stop()
    expect(layers).toHaveLength(2)
    const second = layers[1]!
    expect(second.layer).toMatchObject({ pass: 1, startSec: 0, wrapped: false })
    expect(second.layer.durationSec).toBeCloseTo(1.5, 4)
    expect(second.audio.channels[0]![0]).toBe(frameOf(STARTED_AT + LOOP))
    expect(second.last).toBe(true)
    expect(ctx.currentTime).toBeCloseTo(STARTED_AT + LOOP + 1.5 + LATENCY, 6)
  })

  it('plays the head of a layer that starts at the top the moment the loop comes round', async () => {
    const { ctx, looper, layers, runTo, output, bridged } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP - BRIDGE_LEAD_SEC - 0.05)
    expect(ctx.sources).toHaveLength(0)
    await runTo(STARTED_AT + LOOP - BRIDGE_LEAD_SEC + 0.05)

    // Set ahead of time, for exactly when the stroke would have started.
    expect(ctx.sources).toHaveLength(1)
    const source = ctx.sources[0]!
    expect(source.startCalls.calls[0]!.slice(0, 2)).toEqual([STARTED_AT + LOOP, 0])
    expect(source.reaches(output)).toBe(true)
    // The same frames the layer will start with.
    expect(source.buffer!.getChannelData(0)[0]).toBe(frameOf(STARTED_AT))
    expect(source.buffer!.length).toBeGreaterThan(3 * RATE)

    await runTo(STARTED_AT + LOOP + 0.3)
    const bridge = layers[0]!.bridge!
    expect(bridge.startsAt).toBe(STARTED_AT + LOOP)
    expect(bridge.playingAt(ctx.currentTime)).toBe(true)
    // Each pass decides for itself: the second layer gets its own.
    await runTo(STARTED_AT + 2 * LOOP + 0.3)
    expect(ctx.sources).toHaveLength(2)
    expect(ctx.sources[1]!.startCalls.calls[0]!.slice(0, 2)).toEqual([STARTED_AT + 2 * LOOP, 0])
    expect(ctx.sources[1]!.buffer!.getChannelData(0)[0]).toBe(frameOf(STARTED_AT + LOOP))
    expect(layers[1]!.bridge).not.toBe(bridge)
    // Each was asked for by the pass it stands in for, so it can sit where that pass's stroke will.
    expect(bridged).toEqual([0, 1])
  })

  it('sets a head whose two sides are the same on one channel, as its take will be held', async () => {
    const { ctx, looper, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP - BRIDGE_LEAD_SEC + 0.05)
    // The capture here hears the same on both sides. Such a take is kept as one channel, and a
    // place off the middle pans one channel by another law than two: the head goes by the take's.
    expect(ctx.sources[0]!.buffer!.numberOfChannels).toBe(1)
    expect(ctx.sources[0]!.buffer!.getChannelData(0)[0]).toBe(frameOf(STARTED_AT))
  })

  it('sets the head of a last layer the same way', async () => {
    const { ctx, looper, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP - 0.7)
    await looper.stop()
    expect(ctx.sources[0]!.buffer!.numberOfChannels).toBe(1)
  })

  it('plays no more of a long layer than the stroke needs to take over', async () => {
    const lengthSec = BRIDGE_MAX_SEC + 4
    const { ctx, looper, runTo } = await build({ loop: { enabled: true, lengthSec } })
    looper.start()
    await runTo(STARTED_AT + lengthSec - BRIDGE_LEAD_SEC + 0.05)
    expect(ctx.sources[0]!.buffer!.length).toBe(BRIDGE_MAX_SEC * RATE)
  })

  it('leaves a layer that starts later in the loop to its stroke', async () => {
    const { ctx, looper, layers, runTo } = await build()
    await runTo(STARTED_AT + 2)
    looper.start()
    await runTo(STARTED_AT + LOOP + 0.3)
    expect(layers[0]!.layer.startSec).toBeCloseTo(2 - LATENCY, 4)
    expect(layers[0]!.bridge).toBeNull()
    expect(ctx.sources).toHaveLength(0)
  })

  it('stands in for a last layer the loop is about to bring round', async () => {
    const { ctx, looper, layers, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP - 0.3)
    // The stand-in set before the wrap is kept: the stop came inside its lead.
    expect(ctx.sources).toHaveLength(1)
    await looper.stop()
    expect(layers).toHaveLength(1)
    expect(layers[0]!.last).toBe(true)
    expect(layers[0]!.bridge?.startsAt).toBe(STARTED_AT + LOOP)
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0]!.stopCalls.count).toBe(0)
  })

  it('makes a stand-in at the stop when none was set and the top is under a second away', async () => {
    const { ctx, looper, layers, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP - 0.7)
    expect(ctx.sources).toHaveLength(0)
    await looper.stop()
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0]!.startCalls.calls[0]!.slice(0, 2)).toEqual([STARTED_AT + LOOP, 0])
    expect(layers[0]!.bridge?.startsAt).toBe(STARTED_AT + LOOP)
  })

  it('ends with the transport: a stop, a seek or a change of loop finishes the take where it was', async () => {
    for (const reason of ['stop', 'pause', 'seek', 'loop', 'end']) {
      const { ctx, looper, layers, ended, runTo, change } = await build()
      looper.start()
      await runTo(STARTED_AT + LOOP - 0.2)
      expect(ctx.sources).toHaveLength(1)
      change(reason)
      await settle()
      expect(looper.state).toBe('idle')
      expect(ended).toEqual([null])
      expect(layers).toHaveLength(1)
      expect(layers[0]!.layer.durationSec).toBeCloseTo(LOOP - 0.2, 4)
      // The playhead will not come round to it: the stand-in is silenced, not handed over.
      expect(layers[0]!.bridge).toBeNull()
      expect(ctx.sources[0]!.stopCalls.count).toBe(1)
    }
  })

  it('carries on from where the playhead is when it is moved under a recording', async () => {
    for (const reason of ['seek', 'loop'] as const) {
      const { ctx, recorder, looper, layers, ended, progress, move, runTo } = await build()
      await runTo(STARTED_AT + 1)
      looper.start()
      await runTo(STARTED_AT + 2)
      // A jump to a marker, a nudge that keeps the field in step with Link, a change of tempo.
      const movedAt = ctx.currentTime
      move(reason, movedAt, 3)
      await settle()
      // The layer in hand ended where the playhead left, and it is not the last.
      expect(layers).toHaveLength(1)
      expect(layers[0]!.layer).toMatchObject({ pass: 0, wrapped: false })
      expect(layers[0]!.layer.startSec).toBeCloseTo(1 - LATENCY, 4)
      expect(layers[0]!.layer.durationSec).toBeCloseTo(1 + LATENCY, 4)
      expect(layers[0]!.last).toBe(false)
      expect(layers[0]!.bridge).toBeNull()
      // Record is still on, the capture never stopped, and nobody was told it had ended.
      expect(looper.state).toBe('recording')
      expect(recorder.recording).toBe(true)
      expect(ended).toEqual([])
      // What was drawn of the first layer is let go of, and the next is drawn from where the playhead is.
      expect(progress.at(-2)).toBeNull()
      expect(progress.at(-1)).toMatchObject({ pass: 1, startSec: expect.closeTo(3, 4) })

      await runTo(movedAt + 1)
      await looper.stop()
      expect(layers).toHaveLength(2)
      // What was played from the move on lies where the playhead was put, under a pass number of its own.
      expect(layers[1]!.layer.pass).toBe(1)
      expect(layers[1]!.layer.startSec).toBeCloseTo(3, 4)
      expect(layers[1]!.layer.durationSec).toBeCloseTo(1, 2)
      expect(layers[1]!.last).toBe(true)
      // Not a frame of what was played before the move is in it, and none that came in since is missing:
      // it begins on the frame the first layer ended on.
      expect(layers[1]!.audio.channels[0]![0]).toBe(frameOf(movedAt))
      expect(layers[1]!.layer.fromFrame).toBe(layers[0]!.layer.toFrame)
      expect(layers[0]!.audio.channels[0]!.at(-1)).toBe(frameOf(movedAt) - 1)
      expect(ended).toEqual([null])
      expect(looper.state).toBe('idle')
      expect(recorder.recording).toBe(false)
    }
  })

  it('carries on with a layer of its own when what it listens to changes under a recording', async () => {
    // The input, a round trip behind; then the Keys as a voice plays them, each note a moment after it was sung.
    const SUNG = 0.1
    let latency = LATENCY
    const { ctx, recorder, looper, layers, ended, progress, runTo } = await build({ latencySec: () => latency })
    // Nothing to go over while nothing is recorded.
    looper.retake()
    expect(looper.state).toBe('idle')
    await runTo(STARTED_AT + 1)
    looper.start()
    await runTo(STARTED_AT + 2)
    const changedAt = ctx.currentTime
    latency = SUNG
    looper.retake()
    await settle()
    // The layer in hand ended on the frame the change came on, placed by the first thing's delay, and it is not the last.
    expect(layers).toHaveLength(1)
    expect(layers[0]!.layer).toMatchObject({ pass: 0, wrapped: false })
    expect(layers[0]!.layer.startSec).toBeCloseTo(1 - LATENCY, 4)
    expect(layers[0]!.layer.durationSec).toBeCloseTo(1, 4)
    expect(layers[0]!.layer.toFrame).toBe(Math.round(changedAt * RATE))
    expect(layers[0]!.last).toBe(false)
    expect(layers[0]!.bridge).toBeNull()
    // Its round trip was not waited out: nothing of the first thing arrives any more.
    expect(ctx.currentTime).toBe(changedAt)
    // Record is still on, the capture never stopped, and nobody was told it had ended.
    expect(looper.state).toBe('recording')
    expect(recorder.recording).toBe(true)
    expect(ended).toEqual([])
    expect(progress.at(-2)).toBeNull()
    expect(progress.at(-1)).toMatchObject({ pass: 1, startSec: expect.closeTo(2 - SUNG, 4) })

    await runTo(changedAt + 1)
    await looper.stop()
    expect(layers).toHaveLength(2)
    // What came in from the change on is a layer of its own, placed by the second thing's delay.
    expect(layers[1]!.layer.pass).toBe(1)
    expect(layers[1]!.layer.startSec).toBeCloseTo(2 - SUNG, 4)
    expect(layers[1]!.layer.durationSec).toBeCloseTo(1 + SUNG, 2)
    expect(layers[1]!.last).toBe(true)
    // Not a frame is in both, and none is missing.
    expect(layers[1]!.layer.fromFrame).toBe(layers[0]!.layer.toFrame)
    expect(layers[1]!.audio.channels[0]![0]).toBe(Math.round(changedAt * RATE))
    expect(layers[0]!.audio.channels[0]!.at(-1)).toBe(Math.round(changedAt * RATE) - 1)
    expect(ended).toEqual([null])
    expect(looper.state).toBe('idle')
    expect(recorder.recording).toBe(false)

    // Record pressed off while a layer was being cut: the recording ends there, and nothing carries on.
    const off = await build()
    await off.runTo(STARTED_AT + 1)
    off.looper.start()
    await off.runTo(STARTED_AT + 2)
    off.looper.retake()
    await off.looper.stop()
    await settle()
    expect(off.looper.state).toBe('idle')
    expect(off.ended).toEqual([null])
    expect(off.layers).toHaveLength(1)
    expect(off.layers[0]!.last).toBe(true)
  })

  it('hands a layer over on its beat when the tempo changed under it', async () => {
    // 120 bpm, then 100: every second of the timeline is 1.2 of the new ones.
    let beatSec = 0.5
    const { ctx, looper, layers, transport, move, runTo } = await build({ beatSec: () => beatSec })
    await runTo(STARTED_AT + 1)
    looper.start()
    await runTo(STARTED_AT + 2)
    beatSec = 0.6
    transport.loop = { enabled: true, lengthSec: LOOP * 1.2 }
    const movedAt = ctx.currentTime
    move('loop', movedAt, 2 * 1.2)
    await settle()
    expect(layers).toHaveLength(1)
    // Played from beat 2 (less the round trip), which is now 1.2 s in. It is as long as it sounded.
    expect(layers[0]!.layer.startSec).toBeCloseTo((1 - LATENCY) * 1.2, 4)
    expect(layers[0]!.layer.durationSec).toBeCloseTo(1 + LATENCY, 4)
    await runTo(movedAt + 1)
    await looper.stop()
    // The next was recorded at the new tempo and lies where the playhead was, as it is.
    expect(layers).toHaveLength(2)
    expect(layers[1]!.layer.startSec).toBeCloseTo(2.4, 4)
    expect(layers[1]!.layer.durationSec).toBeCloseTo(1, 2)
  })

  it('leaves a layer where it was played when only the length of the loop changed', async () => {
    const { ctx, looper, layers, transport, move, runTo } = await build({ beatSec: () => 0.5 })
    await runTo(STARTED_AT + 1)
    looper.start()
    await runTo(STARTED_AT + 2)
    transport.loop = { enabled: true, lengthSec: LOOP * 2 }
    move('loop', ctx.currentTime, 2)
    await settle()
    expect(layers[0]!.layer.startSec).toBeCloseTo(1 - LATENCY, 4)
  })

  it('ends for good when Record is pressed while a layer the playhead was moved under is handed over', async () => {
    const { ctx, recorder, looper, layers, ended, move, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + 1)
    move('seek', ctx.currentTime, 3)
    // Before that layer has arrived.
    const stopped = looper.stop()
    await settle()
    await stopped
    expect(layers).toHaveLength(1)
    expect(layers[0]!.last).toBe(true)
    expect(ended).toEqual([null])
    expect(looper.state).toBe('idle')
    expect(recorder.recording).toBe(false)
  })

  it('stops the capture when Record is pressed off as a moved layer\'s tail arrives', async () => {
    const { ctx, recorder, looper, layers, ended, move, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + 1)
    move('seek', ctx.currentTime, 3)
    // The round trip has been waited out and the tail asked for: Record goes off before it answers.
    await Promise.resolve()
    await Promise.resolve()
    const stopped = looper.stop()
    await settle()
    await stopped
    expect(layers).toHaveLength(1)
    expect(layers[0]!.last).toBe(true)
    expect(ended).toEqual([null])
    expect(looper.state).toBe('idle')
    expect(recorder.recording).toBe(false)
  })

  it('ends for good when the transport is stopped, though it is started again before the take has arrived', async () => {
    for (const reason of ['stop', 'pause', 'end']) {
      const { ctx, recorder, looper, layers, ended, transport, change, runTo } = await build()
      looper.start()
      await runTo(STARTED_AT + 1)
      change(reason)
      // Play is pressed again at once: what was played up to the stop is still on its way in.
      transport.state = 'playing'
      transport.anchor = { contextTime: ctx.currentTime, positionSec: 0 }
      change('start')
      await settle()
      expect(looper.state).toBe('idle')
      expect(ended).toEqual([null])
      expect(recorder.recording).toBe(false)
      expect(layers).toHaveLength(1)
      expect(layers[0]!.last).toBe(true)
      expect(layers[0]!.layer.durationSec).toBeCloseTo(1, 4)
    }
  })

  it('counts passes on through every recording, so two layers never share a number', async () => {
    const { looper, layers, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + 0.5)
    await looper.stop()
    looper.start()
    await runTo(STARTED_AT + 1.5)
    await looper.stop()
    expect(layers.map(({ layer }) => layer.pass)).toEqual([0, 1])
    // Both lie in the first pass of the loop.
    expect(layers[1]!.layer.startSec).toBeCloseTo(0.5, 1)
  })

  it('a transport start does not end a recording', async () => {
    const { looper, change, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + 0.5)
    change('start')
    expect(looper.state).toBe('recording')
  })

  it('a change of speed does not end one either', async () => {
    const { looper, change, runTo, ended } = await build()
    looper.start()
    await runTo(STARTED_AT + 0.5)
    change('rate')
    await settle()
    expect(looper.state).toBe('recording')
    expect(ended).toEqual([])
  })

  it('has the transport put back on the clock before it reads where the timeline is', async () => {
    // The tape was running fast: at the press it is further on than the clock alone would have it.
    const steadied: number[] = []
    const { ctx, looper, layers, runTo } = await build({
      steady: (transport) => {
        steadied.push(ctx.currentTime)
        transport.anchor = { contextTime: ctx.currentTime, positionSec: 1.5, iteration: 0 }
      },
    })
    await runTo(STARTED_AT + 1)
    expect(looper.start()).toBe(true)
    expect(steadied).toHaveLength(1)
    expect(steadied[0]).toBeCloseTo(STARTED_AT + 1, 9)
    await runTo(STARTED_AT + 2)
    await looper.stop()
    // Laid down from where the tape had got to, not from where a steady one
    // would be. What was played in the round trip before the press was played
    // at the other speed, and is left out.
    expect(layers[0]!.layer.startSec).toBeCloseTo(1.5, 4)
    expect(layers[0]!.layer.durationSec).toBeCloseTo(1, 4)
  })

  it('leaves the speed alone when it does not start', async () => {
    const steady = vi.fn()
    const { looper, transport } = await build({ steady })
    transport.state = 'stopped'
    expect(looper.start()).toBe(false)
    expect(steady).not.toHaveBeenCalled()
    transport.state = 'playing'
    expect(looper.start()).toBe(true)
    expect(steady).toHaveBeenCalledTimes(1)
    // Already recording: nothing to steady again.
    expect(looper.start()).toBe(false)
    expect(steady).toHaveBeenCalledTimes(1)
  })

  it('silences stand-ins it has handed over when the transport stops', async () => {
    const { ctx, looper, layers, runTo, change } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP + 0.3)
    expect(layers[0]!.bridge).not.toBeNull()
    change('stop')
    await settle()
    expect(ctx.sources[0]!.stopCalls.count).toBe(1)
  })

  it('silences the stand-in of a recording that is ending when the transport stops under it', async () => {
    const { ctx, looper, layers, runTo, change } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP - 0.3)
    expect(ctx.sources).toHaveLength(1)
    // Record is pressed again, and Stop before what was played has all come in.
    const ending = looper.stop()
    change('stop')
    await ending
    expect(layers).toHaveLength(1)
    expect(layers[0]!.bridge).toBeNull()
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0]!.stopCalls.count).toBe(1)
  })

  it('makes no stand-in for a last layer when the playhead was moved while the recording was ending', async () => {
    const { ctx, looper, layers, runTo, change, transport } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP - 0.7)
    const ending = looper.stop()
    // A seek: the transport plays on, from somewhere else.
    change('seek')
    transport.state = 'playing'
    transport.anchor = { contextTime: ctx.currentTime, positionSec: 2 }
    await ending
    expect(layers).toHaveLength(1)
    expect(layers[0]!.bridge).toBeNull()
    expect(ctx.sources).toHaveLength(0)
  })

  it('records one layer with the loop off, ending where the timeline does', async () => {
    const { ctx, looper, layers, runTo } = await build({
      positionSec: 3,
      loop: { enabled: false, lengthSec: LOOP },
    })
    looper.start()
    await runTo(STARTED_AT + 2)
    await looper.stop()
    expect(layers).toHaveLength(1)
    expect(layers[0]!.layer.startSec).toBe(3)
    expect(layers[0]!.layer.durationSec).toBeCloseTo(1, 4)
    expect(ctx.sources).toHaveLength(0)
  })

  it('reports a capture that stops answering and goes back to idle', async () => {
    vi.useFakeTimers()
    try {
      const ctx = createMockContext({ sampleRate: RATE, currentTime: STARTED_AT })
      const recorder = await TakeRecorder.create(asAudioContext(ctx), { createNode })
      const pump = pumpFor(ctx, ctx.workletNodes[0]!)
      const { transport } = fakeTransport()
      const ended: (Error | null)[] = []
      const looper = new LoopRecorder({
        context: asAudioContext(ctx),
        transport,
        ticker: { onTick: () => () => {} },
        recorder,
        latencySec: () => 0,
        bridgeOutput: () => plain(ctx, ctx.createGain()),
        onLayer: () => {},
        onEnd: (error) => ended.push(error),
        wait: async () => {},
      })
      looper.start()
      pump.goQuiet()
      const stopping = looper.stop()
      await vi.advanceTimersByTimeAsync(3000)
      await stopping
      expect(ended).toHaveLength(1)
      expect(ended[0]?.message).toMatch(/stopped answering/)
      expect(looper.state).toBe('idle')
    } finally {
      vi.useRealTimers()
    }
  })

  it('tells of one end when the flush at the loop\'s end and the stop after it both go unanswered', async () => {
    const { looper, pump, ended, runTo } = await build()
    looper.start()
    pump.goQuiet()
    // The loop comes round: the flush asked there is never answered.
    await runTo(STARTED_AT + LOOP + 0.1)
    // Each gives up two seconds after it was asked, the flush first.
    await looper.stop()
    await new Promise((resolve) => setTimeout(resolve, 200))
    expect(ended.map((error) => error?.message)).toEqual(['The recorder stopped answering.'])
    expect(looper.state).toBe('idle')
  })

  it('leaves a later recording alone when a flush of the one before it fails at last', async () => {
    const { looper, pump, layers, ended, runTo } = await build()
    looper.start()
    pump.goQuiet()
    // The flush asked as the loop comes round is lost; the capture answers again after it.
    await runTo(STARTED_AT + LOOP + 0.1)
    pump.answerAgain()
    await looper.stop()
    expect(ended).toEqual([null])
    const first = layers.length

    // Record is pressed again, and the lost flush gives up two seconds after it was asked.
    expect(looper.start()).toBe(true)
    await new Promise((resolve) => setTimeout(resolve, 2100))
    expect(looper.state).toBe('recording')
    expect(ended).toEqual([null])
    await runTo(STARTED_AT + LOOP + 1.5)
    await looper.stop()
    expect(ended).toEqual([null, null])
    expect(layers.length).toBeGreaterThan(first)
  })

  it('hands nothing over once it is disposed of, though a stop was under way', async () => {
    const { looper, layers, progress, ended, runTo } = await build()
    looper.start()
    await runTo(STARTED_AT + 1)
    const stopping = looper.stop()
    looper.dispose()
    const told = progress.length
    await stopping
    await settle()
    expect(layers).toHaveLength(0)
    expect(ended).toHaveLength(0)
    expect(progress).toHaveLength(told)
  })

  it('dispose stops listening and silences what it set', async () => {
    const { ctx, looper, runTo, recorder } = await build()
    looper.start()
    await runTo(STARTED_AT + LOOP - 0.2)
    looper.dispose()
    await settle()
    expect(ctx.sources[0]!.stopCalls.count).toBe(1)
    expect(looper.state).toBe('idle')
    expect(recorder.recording).toBe(false)
  })
})

describe('TakeBridge', () => {
  const head = (frames: number) => ({ sampleRate: RATE, channels: [new Float32Array(frames).fill(0.5)] })
  const layer = (ctx: MockAudioContext, seconds: number) =>
    ctx.createBuffer(1, seconds * RATE, RATE) as unknown as AudioBuffer

  it('plays from its first frame when set ahead of time', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const output = ctx.createGain()
    const bridge = new TakeBridge(asAudioContext(ctx), plain(ctx, output), head(RATE), 5.4)
    const source = ctx.sources[0]!
    expect(source.startCalls.calls[0]).toEqual([5.4, 0, 1])
    expect(bridge.endsAt).toBeCloseTo(6.4, 9)
    expect(bridge.playingAt(6)).toBe(true)
    expect(bridge.playingAt(6.4)).toBe(false)
    const gain = ctx.gains[1]!
    expect(gain.gain.events).toHaveLength(0)
  })

  it('starts on a whole frame, so the rest of the layer can follow it to the sample', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const bridge = new TakeBridge(asAudioContext(ctx), plain(ctx, ctx.createGain()), head(RATE), 5.40000791)
    expect(bridge.startsAt * RATE).toBeCloseTo(Math.round(5.40000791 * RATE), 6)
    expect(ctx.sources[0]!.startCalls.calls[0]![0]).toBe(bridge.startsAt)
  })

  it('joins in step with a short fade when it is set late', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5.25 })
    const output = ctx.createGain()
    new TakeBridge(asAudioContext(ctx), plain(ctx, output), head(RATE), 5)
    // A moment from now, on a whole frame, as far into the head as that is late.
    const joins = 5.25 + BRIDGE_LATE_LEAD_SEC
    const [when, offset, duration] = ctx.sources[0]!.startCalls.calls[0]!
    expect(when).toBeCloseTo(joins, 9)
    expect(when * RATE).toBeCloseTo(Math.round(when * RATE), 6)
    expect(offset).toBeCloseTo(joins - 5, 9)
    expect(duration).toBeCloseTo(1 - (joins - 5), 9)
    const gain = ctx.gains[1]!
    expect(gain.gain.value).toBe(0)
    expect(gain.gain.eventsFor('setValueAtTime')[0]?.args).toEqual([0, when])
    expect(gain.gain.eventsFor('linearRampToValueAtTime')[0]?.args).toEqual([1, when + BRIDGE_FADE_IN_SEC])
  })

  it('plays nothing once its head has run out', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 9 })
    const bridge = new TakeBridge(asAudioContext(ctx), plain(ctx, ctx.createGain()), head(RATE), 5)
    expect(ctx.sources).toHaveLength(0)
    expect(bridge.playingAt(9)).toBe(false)
    bridge.stop()
  })

  it('takes the rest of the layer on behind the head, both in step, crossfaded a little ahead', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const clips = ctx.createGain()
    const track = ctx.createGain()
    const bridge = new TakeBridge(asAudioContext(ctx), plain(ctx, clips), head(2 * RATE), 5)
    ctx.currentTime = 5.3
    bridge.continueWith(layer(ctx, 30), plain(ctx, track), 30)

    const [first, rest] = ctx.sources
    const at = 5.3 + HANDOVER_LEAD_SEC
    // The rest starts where the head has got to, and runs to the layer's end.
    expect(rest!.startCalls.calls[0]![0]).toBeCloseTo(at, 9)
    expect(rest!.startCalls.calls[0]![1]).toBeCloseTo(at - 5, 9)
    expect(rest!.startCalls.calls[0]![2]).toBeCloseTo(30 - (at - 5), 9)
    expect(rest!.reaches(track)).toBe(true)
    expect(rest!.reaches(clips)).toBe(false)
    // One rises as the other falls, from the same moment at the same rate.
    const headGain = ctx.gains[2]!
    const restGain = ctx.gains[3]!
    expect(headGain.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(0)
    expect(headGain.gain.lastEvent('setTargetAtTime')?.args[1]).toBeCloseTo(at, 9)
    // Silent before it starts, so no frame of it can slip out at full level.
    expect(restGain.gain.value).toBe(0)
    expect(restGain.gain.eventsFor('setValueAtTime')).toHaveLength(0)
    expect(restGain.gain.lastEvent('setTargetAtTime')?.args[0]).toBe(1)
    expect(restGain.gain.lastEvent('setTargetAtTime')?.args[1]).toBeCloseTo(at, 9)
    expect(restGain.gain.lastEvent('setTargetAtTime')?.args[2]).toBe(HANDOVER_TIME_CONSTANT_SEC)
    expect(first!.stopCalls.calls[0]![0]).toBeCloseTo(at + 12 * HANDOVER_TIME_CONSTANT_SEC, 9)
    expect(bridge.endsAt).toBeCloseTo(35, 9)
    expect(bridge.playingAt(20)).toBe(true)
  })

  it('plays the layer from its top when the head has not begun', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const output = ctx.createGain()
    const bridge = new TakeBridge(asAudioContext(ctx), plain(ctx, output), head(2 * RATE), 5.2)
    bridge.continueWith(layer(ctx, 10), plain(ctx, output), 10)
    const [first, rest] = ctx.sources
    expect(rest!.startCalls.calls[0]).toEqual([5.2, 0, 10])
    // The head is stopped before it would have started.
    expect(first!.stopCalls.calls[0]![0]).toBeLessThan(5.2)
    expect(ctx.gains[2]!.gain.eventsFor('setTargetAtTime')).toHaveLength(0)
  })

  it('leaves a layer its head holds whole alone', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const bridge = new TakeBridge(asAudioContext(ctx), plain(ctx, ctx.createGain()), head(2 * RATE), 5)
    bridge.continueWith(layer(ctx, 2), plain(ctx, ctx.createGain()), 2)
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0]!.stopCalls.count).toBe(0)
  })

  it('takes on nothing more once it has been stopped', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const output = ctx.createGain()
    const bridge = new TakeBridge(asAudioContext(ctx), plain(ctx, output), head(2 * RATE), 5)
    ctx.currentTime = 5.1
    // The transport stopped while the layer was still being made a sound.
    bridge.stop()
    bridge.continueWith(layer(ctx, 30), plain(ctx, output), 30)
    expect(ctx.sources).toHaveLength(1)
    expect(bridge.playingAt(5.2)).toBe(false)
  })

  it('moves both halves to where the stroke now sits, when they play somewhere that has places', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const moved: unknown[] = []
    const placed = (name: string) => {
      const play = plain(ctx, ctx.createGain())
      return (...args: Parameters<typeof play>) => {
        const voice = play(...args)
        return voice && { ...voice, place: (to: unknown) => void moved.push([name, to]) }
      }
    }
    const bridge = new TakeBridge(asAudioContext(ctx), placed('head'), head(2 * RATE), 5)
    bridge.place({ gainDb: -3 })
    ctx.currentTime = 5.3
    bridge.continueWith(layer(ctx, 30), placed('rest'), 30)
    bridge.place({ gainDb: -6, pan: 0.2 })
    expect(moved).toEqual([
      ['head', { gainDb: -3 }],
      ['head', { gainDb: -6, pan: 0.2 }],
      ['rest', { gainDb: -6, pan: 0.2 }],
    ])
    // A stand-in played straight into a node has no place to move to.
    const flat = new TakeBridge(asAudioContext(ctx), plain(ctx, ctx.createGain()), head(RATE), 6)
    expect(() => flat.place({ pan: 1 })).not.toThrow()
  })

  it('leaves the head playing when the rest could not be started', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const bridge = new TakeBridge(asAudioContext(ctx), plain(ctx, ctx.createGain()), head(2 * RATE), 5)
    ctx.currentTime = 5.3
    bridge.continueWith(layer(ctx, 30), () => null, 30)
    expect(ctx.sources).toHaveLength(1)
    expect(ctx.sources[0]!.stopCalls.count).toBe(0)
    expect(bridge.endsAt).toBeCloseTo(7, 9)
  })

  it('still stops the rest when the head will not be stopped a second time', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const output = ctx.createGain()
    // A source that throws on a second stop, as older browsers' did.
    const strict: StandInOutput = (...args) => {
      const voice = plain(ctx, output)(...args)!
      let stops = 0
      return {
        ...voice,
        source: {
          stop(when?: number) {
            stops += 1
            if (stops > 1) throw new DOMException('cannot call stop more than once', 'InvalidStateError')
            voice.source.stop(when)
          },
        },
      }
    }
    const bridge = new TakeBridge(asAudioContext(ctx), strict, head(2 * RATE), 5)
    ctx.currentTime = 5.3
    // The handover stops the head once.
    bridge.continueWith(layer(ctx, 30), plain(ctx, output), 30)
    expect(ctx.sources[0]!.stopCalls.count).toBe(1)
    ctx.currentTime = 6
    expect(() => bridge.stop()).not.toThrow()
    expect(ctx.sources[1]!.stopCalls.calls.at(-1)![0]).toBeCloseTo(6 + 12 * HANDOVER_TIME_CONSTANT_SEC, 9)
    expect(bridge.playingAt(6)).toBe(false)
  })

  it('stops both halves at once, without a click', () => {
    const ctx = createMockContext({ sampleRate: RATE, currentTime: 5 })
    const output = ctx.createGain()
    const bridge = new TakeBridge(asAudioContext(ctx), plain(ctx, output), head(2 * RATE), 5)
    ctx.currentTime = 5.3
    bridge.continueWith(layer(ctx, 30), plain(ctx, output), 30)
    ctx.currentTime = 9
    bridge.stop()
    for (const source of ctx.sources) {
      expect(source.stopCalls.calls.at(-1)![0]).toBeCloseTo(9 + 12 * HANDOVER_TIME_CONSTANT_SEC, 9)
    }
    expect(ctx.gains[2]!.gain.lastEvent('setTargetAtTime')?.args.slice(0, 2)).toEqual([0, 9])
    expect(bridge.playingAt(9)).toBe(false)
    // Out of the graph once they have ended.
    ctx.sources[1]!.finish()
    expect(ctx.gains[2]!.isConnectedTo(output)).toBe(false)
  })
})
