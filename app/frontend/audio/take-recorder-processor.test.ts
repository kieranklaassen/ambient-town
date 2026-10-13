// The capture processor in Node, on the AudioWorkletGlobalScope's globals
// shimmed before the module registers itself: what it posts while it records,
// and that one that was let go of asks not to be run again.

import { describe, expect, it, vi } from 'vitest'

import type { TakeRecorderHostMessage, TakeRecorderMessage } from './take-recorder'
// Registers the processor with the shimmed `registerProcessor`.
import './take-recorder-processor'

interface Processor {
  port: { posted: TakeRecorderHostMessage[]; receive(data: TakeRecorderMessage): void }
  process(inputs: Float32Array[][], outputs: Float32Array[][]): boolean
}

const registry = vi.hoisted(() => {
  const processors = new Map<string, unknown>()
  class Port {
    posted: unknown[] = []
    onmessage: ((event: { data: unknown }) => void) | null = null
    postMessage(message: unknown): void {
      this.posted.push(message)
    }
    receive(data: unknown): void {
      this.onmessage?.({ data })
    }
  }
  class AudioWorkletProcessorShim {
    port = new Port()
  }
  Object.assign(globalThis, {
    AudioWorkletProcessor: AudioWorkletProcessorShim,
    registerProcessor: (name: string, ctor: unknown) => processors.set(name, ctor),
    sampleRate: 48000,
    currentFrame: 0,
  })
  return processors
})

function construct(chunkFrames = 256): Processor {
  const Ctor = registry.get('ambient-take-recorder') as new (options: unknown) => Processor
  return new Ctor({ processorOptions: { channelCount: 2, chunkFrames } })
}

/** One render quantum of a steady value on both sides. */
const block = (value: number) => [[new Float32Array(128).fill(value), new Float32Array(128).fill(-value)]]

describe('the take recorder processor', () => {
  it('posts nothing until it is started, then its input in chunks', () => {
    const processor = construct()
    expect(processor.process(block(0.5), [])).toBe(true)
    expect(processor.port.posted).toEqual([])
    processor.port.receive({ type: 'start' })
    expect(processor.process(block(0.5), [])).toBe(true)
    expect(processor.process(block(0.25), [])).toBe(true)
    expect(processor.port.posted).toHaveLength(1)
    const [chunk] = processor.port.posted
    expect(chunk).toMatchObject({ type: 'chunk', startFrame: 0 })
    if (chunk.type !== 'chunk') throw new Error('not a chunk')
    expect(chunk.channels).toHaveLength(2)
    expect(chunk.channels[0]).toHaveLength(256)
    expect([chunk.channels[0][0], chunk.channels[0][128], chunk.channels[1][0]]).toEqual([0.5, 0.25, -0.5])
  })

  it('goes on being run after a stop: it may be started again', () => {
    const processor = construct()
    processor.port.receive({ type: 'start' })
    processor.process(block(0.5), [])
    processor.port.receive({ type: 'stop', id: 3 })
    expect(processor.port.posted.at(-1)).toEqual({ type: 'flushed', id: 3, frame: 0 })
    expect(processor.process(block(0.5), [])).toBe(true)
  })

  it('asks not to be run again once its recorder is done with', () => {
    const processor = construct()
    processor.port.receive({ type: 'start' })
    processor.process(block(0.5), [])
    processor.port.receive({ type: 'end' })
    const posted = processor.port.posted.length
    expect(processor.process(block(0.5), [])).toBe(false)
    expect(processor.process(block(0.5), [])).toBe(false)
    expect(processor.port.posted).toHaveLength(posted)
  })
})
