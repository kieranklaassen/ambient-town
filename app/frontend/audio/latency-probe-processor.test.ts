// Drives the latency probe's worklet processor in Node, on the
// AudioWorkletGlobalScope's globals shimmed before the module registers itself.

import { describe, expect, it, vi } from 'vitest'

import type { ProbeHostMessage, ProbeMessage } from './latency'
// Registers the processor with the shimmed `registerProcessor`.
import './latency-probe-processor'

interface Processor {
  port: { posted: ProbeHostMessage[]; receive(data: ProbeMessage): void }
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

function construct(): Processor {
  const Ctor = registry.get('ambient-latency-probe') as new () => Processor
  return new Ctor()
}

/** One render quantum of `value` in, silence out, at render frame `frame`. */
function render(processor: Processor, frame: number, value: number): boolean {
  Object.assign(globalThis, { currentFrame: frame })
  return processor.process([[new Float32Array(128).fill(value)]], [[new Float32Array(128)]])
}

describe('the latency probe processor', () => {
  it('captures the frames it was armed for, from the render frame it started on', () => {
    const processor = construct()
    // Not armed yet: it waits, and takes nothing.
    expect(render(processor, 0, 9)).toBe(true)
    processor.port.receive({ type: 'arm', frames: 200 })
    expect(render(processor, 128, 1)).toBe(true)
    expect(processor.port.posted).toEqual([])
    render(processor, 256, 2)
    expect(processor.port.posted).toHaveLength(1)
    const [captured] = processor.port.posted
    expect(captured.type).toBe('captured')
    expect(captured.startFrame).toBe(128)
    expect(captured.samples).toHaveLength(200)
    expect(captured.samples[0]).toBe(1)
    expect(captured.samples[127]).toBe(1)
    expect(captured.samples[128]).toBe(2)
    expect(captured.samples[199]).toBe(2)
  })

  it('ends its node once the capture has been handed over', () => {
    const processor = construct()
    processor.port.receive({ type: 'arm', frames: 128 })
    // The quantum that fills the capture is the last one it asks for.
    expect(render(processor, 0, 1)).toBe(false)
    expect(processor.port.posted).toHaveLength(1)
    expect(render(processor, 128, 1)).toBe(false)
    expect(processor.port.posted).toHaveLength(1)
  })

  it('counts time through an input that has gone, and captures silence', () => {
    const processor = construct()
    processor.port.receive({ type: 'arm', frames: 256 })
    Object.assign(globalThis, { currentFrame: 512 })
    expect(processor.process([[]], [[new Float32Array(128)]])).toBe(true)
    expect(processor.process([[]], [[new Float32Array(128)]])).toBe(false)
    const [captured] = processor.port.posted
    expect(captured.startFrame).toBe(512)
    expect(Array.from(captured.samples).every((sample) => sample === 0)).toBe(true)
  })
})
