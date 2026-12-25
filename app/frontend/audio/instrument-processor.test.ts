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

/** Loads a mono sound of one value all through, so every frame of it says how loud it is put out. */
function loadSteady(processor: Processor, frames: number, value = 0.5): void {
  processor.port.receive({ type: 'load-sample', frames, channels: 1, pcm: new Float32Array(frames).fill(value) })
}

/** Renders so many blocks and gives the left channel of all of them, end to end. */
function run(processor: Processor, blocks: number): number[] {
  const frames: number[] = []
  for (let block = 0; block < blocks; block += 1) {
    const out = outputs()
    processor.process([[]], out)
    frames.push(...out[0][0])
  }
  return frames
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
  describe('the level of its sample voice', () => {
    it('is the sound’s from its first frame: a sample started at a level is that much of itself all through', () => {
      const plain = construct()
      const quiet = construct()
      for (const processor of [plain, quiet]) loadSteady(processor, 1024)
      plain.port.receive({ type: 'play-sample' })
      quiet.port.receive({ type: 'play-sample', level: 0.25 })
      const whole = run(plain, 10)
      const quarter = run(quiet, 10)
      // The first frame is sound already: it is what a level set late would let through.
      expect(Math.abs(whole[0])).toBeGreaterThan(0.01)
      expect(quarter).toEqual(whole.map((frame) => Math.fround(frame * Math.fround(0.25))))
    })

    it('starts a sample at nothing in silence, the one after a loud one too', () => {
      const processor = construct()
      loadSteady(processor, 1024)
      processor.port.receive({ type: 'play-sample' })
      expect(Math.max(...run(processor, 2).map(Math.abs))).toBeGreaterThan(0.01)
      processor.port.receive({ type: 'stop-sample' })
      run(processor, 4)
      processor.port.receive({ type: 'play-sample', level: 0 })
      expect(run(processor, 10).every((frame) => frame === 0)).toBe(true)
    })

    it('takes the sample that is sounding to a new level in 10 ms, with no step', () => {
      const processor = construct()
      loadSteady(processor, 48000)
      processor.port.receive({ type: 'play-sample' })
      const before = run(processor, 4)
      const steady = before.at(-1)!
      processor.port.receive({ type: 'sample-level', level: 0 })
      const glide = run(processor, 4)
      // 480 frames at 48 kHz: each one a 480th of the sound lower than the one before.
      const steps = glide.slice(0, 480).map((frame, index) => (index === 0 ? steady : glide[index - 1]) - frame)
      expect(Math.max(...steps)).toBeLessThan((steady / 480) * 1.01)
      expect(Math.min(...steps)).toBeGreaterThan(0)
      expect(glide.slice(480).every((frame) => frame === 0)).toBe(true)
      // And up again, to above the sound as it is.
      processor.port.receive({ type: 'sample-level', level: 2 })
      const up = run(processor, 8)
      expect(up.at(-1)).toBeCloseTo(steady * 2, 5)
    })

    it('is let go once the sample is silent: a note after a quiet preview is as loud as it is struck', () => {
      const plain = construct()
      const quiet = construct()
      for (const processor of [plain, quiet]) loadSteady(processor, 300)
      plain.port.receive({ type: 'play-sample' })
      quiet.port.receive({ type: 'play-sample', level: 0 })
      // The sound runs out in the third block, which is still the sample’s.
      const sounded = run(plain, 4)
      expect(run(quiet, 4).every((frame) => frame === 0)).toBe(true)
      expect(sounded.slice(384).every((frame) => frame === 0)).toBe(true)
      for (const processor of [plain, quiet]) processor.port.receive({ type: 'note-on', noteId: 1, frequency: 220, gain: 0.5 })
      const note = run(plain, 20)
      expect(Math.max(...note.map(Math.abs))).toBeGreaterThan(0.001)
      expect(run(quiet, 20)).toEqual(note)
    })

    it('is let go when the sample is stopped, and the next one played without a level is the sound as it is', () => {
      const plain = construct()
      const levelled = construct()
      for (const processor of [plain, levelled]) loadSteady(processor, 4096)
      levelled.port.receive({ type: 'play-sample', level: 0.1 })
      run(levelled, 2)
      levelled.port.receive({ type: 'stop-sample' })
      expect(run(levelled, 2).every((frame) => frame === 0)).toBe(true)
      for (const processor of [plain, levelled]) processor.port.receive({ type: 'play-sample' })
      expect(run(levelled, 6)).toEqual(run(plain, 6))
    })

    it('is nothing to a core whose sample voice is silent, and takes no level that is no number', () => {
      const plain = construct()
      const told = construct()
      told.port.receive({ type: 'sample-level', level: 0 })
      for (const processor of [plain, told]) processor.port.receive({ type: 'note-on', noteId: 1, frequency: 220, gain: 0.5 })
      const note = run(plain, 10)
      expect(run(told, 10)).toEqual(note)

      const odd = construct()
      const whole = construct()
      for (const processor of [odd, whole]) loadSteady(processor, 1024)
      odd.port.receive({ type: 'play-sample', level: Number.NaN })
      whole.port.receive({ type: 'play-sample' })
      expect(run(odd, 4)).toEqual(run(whole, 4))
      // Under nothing is nothing.
      const under = construct()
      loadSteady(under, 1024)
      under.port.receive({ type: 'play-sample', level: -1 })
      expect(run(under, 4).every((frame) => frame === 0)).toBe(true)
    })
  })

  it('moves a note under a finger, and leaves a note no finger has moved as it was', () => {
    const plain = construct()
    const bent = construct()
    for (const processor of [plain, bent]) processor.port.receive({ type: 'note-on', noteId: 1_000_000_001, frequency: 220, gain: 0.5 })
    expect(run(bent, 4)).toEqual(run(plain, 4))
    bent.port.receive({ type: 'note-finger', noteId: 7, axis: 0, value: 12 })
    expect(run(bent, 4)).toEqual(run(plain, 4))
    bent.port.receive({ type: 'note-finger', noteId: 1_000_000_001, axis: 0, value: 12 })
    expect(run(bent, 4)).not.toEqual(run(plain, 4))
  })
})
