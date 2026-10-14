// The take recorder against the library's mocks: the worklet is stood in for
// by hand-delivering the chunks it would post.

import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  asAudioContext,
  asAudioNode,
  createMockContext,
  type MockAudioContext,
  type MockAudioWorkletNode,
} from '@kieranklaassen/live-mix/testing'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import {
  TAKE_CHUNK_FRAMES,
  TAKE_FLUSH_TIMEOUT_MS,
  TAKE_RECORDER_PROCESSOR_NAME,
  TakeRecorder,
  type TakeRecorderMessage,
} from './take-recorder'

vi.mock('./take-recorder-processor?worker&url', () => ({ default: '/take-recorder.js' }))

const createNode: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode

async function build() {
  const ctx = createMockContext({ sampleRate: 48000 })
  const recorder = await TakeRecorder.create(asAudioContext(ctx), { createNode })
  const node = ctx.workletNodes[0]!
  return { ctx, recorder, node }
}

/** A chunk whose left samples are their own frame numbers, and whose right are the negative. */
function chunk(startFrame: number, frames: number) {
  const left = Float32Array.from({ length: frames }, (_, index) => startFrame + index)
  return { type: 'chunk' as const, startFrame, channels: [left, left.map((value) => -value)] }
}

const posted = (node: MockAudioWorkletNode) =>
  node.port.posted.calls.map((call) => call[0] as TakeRecorderMessage)

afterEach(() => {
  vi.useRealTimers()
})

describe('TakeRecorder', () => {
  it('loads its processor and makes a two-channel sink of it', async () => {
    const { ctx, recorder, node } = await build()
    expect(ctx.audioWorklet.modules).toEqual(['/take-recorder.js'])
    expect(node.name).toBe(TAKE_RECORDER_PROCESSOR_NAME)
    expect(node.options).toMatchObject({
      numberOfInputs: 1,
      numberOfOutputs: 0,
      channelCount: 2,
      channelCountMode: 'explicit',
      processorOptions: { channelCount: 2, chunkFrames: TAKE_CHUNK_FRAMES },
    })
    expect(recorder.sampleRate).toBe(48000)
    expect(recorder.channelCount).toBe(2)
  })

  it('taps one source at a time and never feeds anything on', async () => {
    const { ctx, recorder, node } = await build()
    const first = ctx.createGain()
    const second = ctx.createGain()
    recorder.connect(asAudioNode(first))
    expect(first.isConnectedTo(node)).toBe(true)
    recorder.connect(asAudioNode(second))
    expect(first.isConnectedTo(node)).toBe(false)
    expect(second.isConnectedTo(node)).toBe(true)
    expect(node.reaches(ctx.destination)).toBe(false)
    recorder.disconnect()
    expect(second.isConnectedTo(node)).toBe(false)
  })

  it('keeps the chunks of a recording and cuts any stretch of frames out of them', async () => {
    const { recorder, node } = await build()
    recorder.start()
    expect(posted(node)).toEqual([{ type: 'start' }])
    expect(recorder.firstFrame).toBeNull()
    expect(recorder.endFrame).toBe(0)
    node.port.receive(chunk(1000, 2048))
    node.port.receive(chunk(3048, 2048))
    expect(recorder.firstFrame).toBe(1000)
    expect(recorder.endFrame).toBe(5096)

    // Across the seam between two chunks.
    const [left, right] = recorder.slice(3040, 3056)
    expect(Array.from(left!)).toEqual(Array.from({ length: 16 }, (_, index) => 3040 + index))
    expect(right![0]).toBe(-3040)
  })

  it('reads what was never captured as silence', async () => {
    const { recorder, node } = await build()
    recorder.start()
    node.port.receive(chunk(1000, 8))
    const [left] = recorder.slice(996, 1012)
    expect(Array.from(left!)).toEqual([0, 0, 0, 0, 1000, 1001, 1002, 1003, 1004, 1005, 1006, 1007, 0, 0, 0, 0])
    expect(recorder.slice(50, 50)[0]).toHaveLength(0)
  })

  it('takes a one-channel chunk for both sides', async () => {
    const { recorder, node } = await build()
    recorder.start()
    node.port.receive({ type: 'chunk', startFrame: 0, channels: [Float32Array.from([0.5, 0.25])] })
    const [left, right] = recorder.slice(0, 2)
    expect(Array.from(right!)).toEqual(Array.from(left!))
  })

  it('tells listeners of every chunk as it arrives', async () => {
    const { recorder, node } = await build()
    const heard: number[] = []
    const off = recorder.onChunk((arrived) => heard.push(arrived.startFrame))
    recorder.start()
    node.port.receive(chunk(0, 2048))
    off()
    node.port.receive(chunk(2048, 2048))
    expect(heard).toEqual([0])
  })

  it('flushes: resolves with the frame the capture has reached once the worklet answers', async () => {
    const { recorder, node } = await build()
    recorder.start()
    const flushed = recorder.flush()
    const ask = posted(node)[1]!
    expect(ask).toMatchObject({ type: 'flush' })
    node.port.receive(chunk(0, 700))
    node.port.receive({ type: 'flushed', id: (ask as { id: number }).id, frame: 700 })
    await expect(flushed).resolves.toBe(700)
    expect(recorder.endFrame).toBe(700)
    expect(recorder.recording).toBe(true)
  })

  it('stops: takes in the last partial chunk, then ignores what comes after', async () => {
    const { recorder, node } = await build()
    recorder.start()
    node.port.receive(chunk(0, 2048))
    const stopped = recorder.stop()
    expect(recorder.recording).toBe(false)
    const ask = posted(node)[1] as { type: string; id: number }
    expect(ask.type).toBe('stop')
    // Still on its way when stop was asked for.
    node.port.receive(chunk(2048, 300))
    node.port.receive({ type: 'flushed', id: ask.id, frame: 2348 })
    await expect(stopped).resolves.toBe(2348)
    node.port.receive(chunk(2348, 2048))
    expect(recorder.endFrame).toBe(2348)
    // Stopping again asks nothing of the worklet.
    await expect(recorder.stop()).resolves.toBe(2348)
    expect(posted(node)).toHaveLength(2)
  })

  it('starting again drops the last recording', async () => {
    const { recorder, node } = await build()
    recorder.start()
    node.port.receive(chunk(0, 2048))
    recorder.start()
    expect(recorder.endFrame).toBe(0)
  })

  it('lets go of chunks that have been cut into a take', async () => {
    const { recorder, node } = await build()
    recorder.start()
    node.port.receive(chunk(0, 2048))
    node.port.receive(chunk(2048, 2048))
    recorder.release(2048)
    expect(recorder.firstFrame).toBe(2048)
    // A chunk that straddles the frame is kept whole.
    recorder.release(3000)
    expect(recorder.firstFrame).toBe(2048)
  })

  it('gives up on a worklet that does not answer', async () => {
    const { recorder } = await build()
    vi.useFakeTimers()
    recorder.start()
    const flushed = recorder.flush()
    const failed = expect(flushed).rejects.toThrow(/stopped answering/)
    await vi.advanceTimersByTimeAsync(TAKE_FLUSH_TIMEOUT_MS)
    await failed
  })

  it('dispose unwires the tap and forgets the recording', async () => {
    const { ctx, recorder, node } = await build()
    const source = ctx.createGain()
    recorder.connect(asAudioNode(source))
    recorder.start()
    node.port.receive(chunk(0, 2048))
    recorder.dispose()
    expect(source.isConnectedTo(node)).toBe(false)
    expect(recorder.endFrame).toBe(0)
    expect(node.port.onmessage).toBeNull()
    // The processor is told it may end, so the audio thread stops running it.
    expect(posted(node).at(-1)).toEqual({ type: 'end' })
  })
})
