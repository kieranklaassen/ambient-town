// Drives the instrument's worklet processor in Node, on the AudioWorkletGlobalScope's
// globals shimmed before the module registers itself.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { beforeAll, describe, expect, it, vi } from 'vitest'

import type { ProcessorMessage } from './messages'
// Registers the processor with the shimmed `registerProcessor`.
import './instrument-processor'

interface Processor {
  port: { posted: unknown[]; receive(data: ProcessorMessage): void }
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
  })
  return processors
})

let module: WebAssembly.Module

beforeAll(async () => {
  const here = dirname(fileURLToPath(import.meta.url))
  module = await WebAssembly.compile(await readFile(join(here, 'engine.wasm')))
})

function construct(): Processor {
  const Ctor = registry.get('ambient-instrument') as new (options: unknown) => Processor
  return new Ctor({ processorOptions: { module, deviceId: 'ambient-instrument', params: [] } })
}

function outputs(frames = 128): Float32Array[][] {
  return [[new Float32Array(frames), new Float32Array(frames)]]
}

function peak(output: Float32Array[][]): number {
  return Math.max(...output[0].map((channel) => channel.reduce((max, v) => Math.max(max, Math.abs(v)), 0)))
}

describe('the instrument processor', () => {
  it('plays a held note', () => {
    const processor = construct()
    processor.port.receive({ type: 'note-on', noteId: 1, frequency: 220, gain: 0.5 })
    let loudest = 0
    for (let block = 0; block < 40; block += 1) {
      const out = outputs()
      expect(processor.process([[]], out)).toBe(true)
      loudest = Math.max(loudest, peak(out))
    }
    expect(loudest).toBeGreaterThan(0.001)
  })

  // An export's context never renders again once its file is made, and its
  // processors live as long as the page: one that kept its core kept a WASM
  // memory, and a browser has room for about 120 of them. The twentieth export
  // on a page came out silent.
  it('lets go of its core when it is disposed, without being rendered again', () => {
    const processor = construct()
    const held = processor as unknown as { engine: unknown; outLeft: Float32Array }
    processor.process([[]], outputs())
    expect(held.engine).not.toBeNull()
    expect(held.outLeft.buffer.byteLength).toBeGreaterThan(0)

    processor.port.receive({ type: 'dispose' })
    expect(held.engine).toBeNull()
    // No view into the core's memory is left to keep it.
    expect(held.outLeft.buffer.byteLength).toBe(0)

    // Rendered again after all (the live context), it ends the node and writes nothing.
    const out = outputs()
    expect(processor.process([[]], out)).toBe(false)
    expect(peak(out)).toBe(0)
    // What is still on its way to a disposed device is dropped.
    expect(() => {
      processor.port.receive({ type: 'note-on', noteId: 2, frequency: 330, gain: 0.5 })
      processor.port.receive({ type: 'set-param', paramId: 0, value: 0.5 })
      processor.port.receive({ type: 'dispose' })
    }).not.toThrow()
  })
})
