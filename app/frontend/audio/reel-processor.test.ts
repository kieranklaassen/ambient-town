// Drives the reel's head in Node, on the AudioWorkletGlobalScope's globals
// shimmed before the module registers itself, and holds what it plays to
// what `renderReelPath` reads from the path it posts.

import { describe, expect, it, vi } from 'vitest'

import { REEL_BLOCK, REEL_PATH_BLOCKS, renderReelPath, type ReelHostMessage, type ReelMessage } from './reel'
// Registers the processor with the shimmed `registerProcessor`.
import './reel-processor'

const RATE = 48000

interface Processor {
  port: { posted: ReelHostMessage[]; receive(data: ReelMessage): void }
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
  const Ctor = registry.get('ambient-reel') as new () => Processor
  return new Ctor()
}

/** Renders `blocks` blocks from frame `from`; answers what came out of the left side. */
function render(processor: Processor, from: number, blocks: number): Float32Array {
  const out = new Float32Array(blocks * REEL_BLOCK)
  for (let block = 0; block < blocks; block += 1) {
    Object.assign(globalThis, { currentFrame: from + block * REEL_BLOCK })
    const left = new Float32Array(REEL_BLOCK)
    processor.process([], [[left, new Float32Array(REEL_BLOCK)]])
    out.set(left, block * REEL_BLOCK)
  }
  return out
}

/** The path the processor has posted so far for `run`, with where the head came to rest if it has stopped. */
function pathOf(processor: Processor, run: number): Float64Array {
  const starts = processor.port.posted.flatMap((message) => (message.type === 'path' && message.run === run ? [...message.positions] : []))
  const stopped = processor.port.posted.find((message) => message.type === 'stopped' && message.run === run)
  return Float64Array.from(stopped && stopped.type === 'stopped' ? [...starts, stopped.end] : starts)
}

const tone = (frames: number) => Float32Array.from({ length: frames }, (_, index) => Math.sin((2 * Math.PI * 220 * index) / RATE))

describe('the reel processor', () => {
  it('is silent until it is played', () => {
    const processor = construct()
    processor.port.receive({ type: 'load', channels: [tone(RATE)], loop: true })
    expect(render(processor, 0, 2).every((sample) => sample === 0)).toBe(true)
    expect(processor.port.posted).toEqual([])
  })

  it('plays what renderReelPath reads from the path it posts: a pass with a speed move, wobble and a turn', () => {
    const processor = construct()
    const reel = [tone(RATE / 2)]
    processor.port.receive({ type: 'load', channels: [reel[0]!.slice()], loop: true })
    processor.port.receive({ type: 'play', run: 1, at: 100, speed: 1, wobble: 0.5 })
    const heard: Float32Array[] = [render(processor, 1000, 40)]
    processor.port.receive({ type: 'set', speed: 0.5 })
    heard.push(render(processor, 1000 + 40 * REEL_BLOCK, 40))
    processor.port.receive({ type: 'set', speed: -1.5, wobble: 1 })
    heard.push(render(processor, 1000 + 80 * REEL_BLOCK, 60))
    processor.port.receive({ type: 'stop', id: 7 })
    heard.push(render(processor, 1000 + 140 * REEL_BLOCK, 2))
    const stopped = processor.port.posted.at(-1)!
    expect(stopped).toMatchObject({ type: 'stopped', id: 7, run: 1 })
    const first = processor.port.posted[0]!
    expect(first).toMatchObject({ type: 'path', run: 1, frame: 1000 })
    expect(first.type === 'path' && first.positions).toHaveLength(REEL_PATH_BLOCKS)
    const path = pathOf(processor, 1)
    // One block after the stop: the head stood still for it.
    expect(path).toHaveLength(142)
    expect(path[141]).toBe(path[140])
    const all = new Float32Array(142 * REEL_BLOCK)
    let at = 0
    for (const part of heard) {
      all.set(part, at)
      at += part.length
    }
    const [read] = renderReelPath(reel, path, true, 1)
    expect(read).toHaveLength(141 * REEL_BLOCK)
    let worst = 0
    for (let index = 0; index < read!.length; index += 1) worst = Math.max(worst, Math.abs(read![index]! - all[index]!))
    expect(worst).toBeLessThan(1e-6)
    // And silence after it.
    expect(all.subarray(141 * REEL_BLOCK).every((sample) => sample === 0)).toBe(true)
  })

  it('glides to a new speed, and turns round through a standstill', () => {
    const processor = construct()
    processor.port.receive({ type: 'load', channels: [tone(RATE)], loop: true })
    processor.port.receive({ type: 'play', run: 1, at: 0, speed: 1, wobble: 0 })
    render(processor, 0, 8)
    processor.port.receive({ type: 'set', speed: -1 })
    render(processor, 8 * REEL_BLOCK, 400)
    const path = pathOf(processor, 1)
    const steps = Array.from({ length: path.length - 1 }, (_, index) => (path[index + 1]! - path[index]!) / REEL_BLOCK)
    expect(steps[0]).toBeCloseTo(1)
    // Soon after the turn it is still going forwards, slower; in the end it runs backwards at its speed.
    expect(steps[10]).toBeGreaterThan(0)
    expect(steps[10]).toBeLessThan(1)
    expect(steps.at(-1)).toBeCloseTo(-1, 3)
    expect(steps.some((step) => Math.abs(step) < 0.05)).toBe(true)
  })

  it('chases a hand, and is silent once it has caught it up', () => {
    const processor = construct()
    const reel = [tone(RATE)]
    processor.port.receive({ type: 'load', channels: [reel[0]!.slice()], loop: false })
    processor.port.receive({ type: 'follow', run: 3, at: 1000 })
    expect(render(processor, 0, 4).every((sample) => sample === 0)).toBe(true)
    processor.port.receive({ type: 'set', target: 9000 })
    const moving = render(processor, 4 * REEL_BLOCK, 20)
    expect(moving.some((sample) => Math.abs(sample) > 0.1)).toBe(true)
    const settled = render(processor, 24 * REEL_BLOCK, 400)
    expect(settled.subarray(300 * REEL_BLOCK).every((sample) => Math.abs(sample) < 1e-3)).toBe(true)
    processor.port.receive({ type: 'stop', id: 1 })
    render(processor, 424 * REEL_BLOCK, 1)
    const path = pathOf(processor, 3)
    expect(path[0]).toBe(1000)
    expect(path.at(-1)).toBeCloseTo(9000, 0)
    // The head never passes the hand.
    expect(Math.max(...path)).toBeLessThanOrEqual(9000)
  })

  it('answers a stop at once when nothing is being played, and begins each pass afresh', () => {
    const processor = construct()
    processor.port.receive({ type: 'load', channels: [tone(RATE)], loop: true })
    processor.port.receive({ type: 'stop', id: 4 })
    expect(processor.port.posted).toEqual([{ type: 'stopped', id: 4, run: 0, end: 0, frame: expect.any(Number) }])
    processor.port.receive({ type: 'play', run: 1, at: 0, speed: 1, wobble: 0 })
    render(processor, 0, 3)
    processor.port.receive({ type: 'play', run: 2, at: 500, speed: 1, wobble: 0 })
    render(processor, 3 * REEL_BLOCK, 1)
    // What was left of the first pass was handed over before the second began.
    expect(pathOf(processor, 1)).toHaveLength(3)
    processor.port.receive({ type: 'stop', id: 5 })
    render(processor, 4 * REEL_BLOCK, 1)
    expect(pathOf(processor, 2)[0]).toBe(500)
  })
})
