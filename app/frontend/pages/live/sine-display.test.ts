// The Sine's display is drawn from figures written out a second time in
// `sine-display.ts`. These tests hold them to the core itself: the compiled
// engine.wasm is played through its worklet processor in Node, and what comes
// out is set against what the display would draw.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'
import { beforeAll, describe, expect, it, vi } from 'vitest'

import type { DisplayFrame, DisplayNote } from '@kieranklaassen/live-mix/react'

import { SINE_GAIN } from '@/audio/key-gain'
import type { ProcessorMessage } from '@/audio/messages'
// Registers the processor with the shimmed `registerProcessor`.
import '@/audio/instrument-processor'
import {
  SINE_DISPLAY,
  SINE_EDGE,
  SINE_SKIN,
  SINE_VOICES,
  sineEdge,
  sineEnvelope,
  sineVoices,
} from './sine-display'

interface Processor {
  port: { receive(data: ProcessorMessage): void }
  process(inputs: Float32Array[][], outputs: Float32Array[][]): boolean
}

const RATE = 48000
const BLOCK = 128

const registry = vi.hoisted(() => {
  const processors = new Map<string, unknown>()
  class Port {
    onmessage: ((event: { data: unknown }) => void) | null = null
    postMessage(): void {}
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
  module = await WebAssembly.compile(await readFile(join(here, '../../audio/engine.wasm')))
})

function construct(): Processor {
  const Ctor = registry.get('ambient-instrument') as new (options: unknown) => Processor
  return new Ctor({ processorOptions: { module, deviceId: 'ambient-instrument', params: [] } })
}

/** Renders so many blocks and gives the left channel of all of them, end to end. */
function run(processor: Processor, blocks: number): number[] {
  const frames: number[] = []
  for (let block = 0; block < blocks; block += 1) {
    const out = [[new Float32Array(BLOCK), new Float32Array(BLOCK)]]
    processor.process([[]], out)
    frames.push(...out[0][0])
  }
  return frames
}

/** How much of one pitch is in a run of frames, as the height of its sine (Goertzel over a whole number of waves). */
function heightOf(frames: readonly number[], hz: number): number {
  let real = 0
  let imaginary = 0
  for (let index = 0; index < frames.length; index += 1) {
    const turn = (2 * Math.PI * hz * index) / RATE
    real += frames[index] * Math.cos(turn)
    imaginary += frames[index] * Math.sin(turn)
  }
  return (2 * Math.hypot(real, imaginary)) / frames.length
}

const note = (id: number, frequency: number, gain: number, age: number, released: number | null = null): DisplayNote => ({
  id,
  frequency,
  gain,
  age,
  released,
})

describe('the Sine’s envelope as the display has it', () => {
  it('comes up in a straight line over 8 ms and stays', () => {
    expect(sineEnvelope(0, null)).toBe(0)
    expect(sineEnvelope(0.004, null)).toBeCloseTo(0.5, 6)
    expect(sineEnvelope(0.008, null)).toBe(1)
    expect(sineEnvelope(3, null)).toBe(1)
  })

  it('falls to a thousandth in 0.4 s from where it was let go', () => {
    expect(sineEnvelope(1.4, 0.4)).toBeCloseTo(0.001, 5)
    // Let go half way up: it falls from there.
    expect(sineEnvelope(0.404, 0.4)).toBeCloseTo(0.0005, 5)
  })

  it('is the core’s: a note held and let go comes out of engine.wasm as tall as the display draws it', () => {
    const processor = construct()
    // A quarter of the rate: every other frame is the top of the wave, so the frames are the envelope.
    processor.port.receive({ type: 'note-on', noteId: 1, frequency: RATE / 4, gain: 0.8 })
    const held = run(processor, 8)
    processor.port.receive({ type: 'note-off', noteId: 1 })
    const letGo = held.length
    const frames = [...held, ...run(processor, 160)]
    let compared = 0
    for (let index = 0; index < frames.length; index += 2) {
      // Frame `index` is the voice's render number index + 1.
      const age = (index + 1) / RATE
      const released = index < letGo ? null : (index + 1 - letGo) / RATE
      const drawn = 0.8 * sineEnvelope(age, released)
      expect(Math.abs(Math.abs(frames[index]) - drawn)).toBeLessThan(0.002)
      compared += 1
    }
    expect(compared).toBeGreaterThan(10_000)
    // And it did fall: 0.4 s after it was let go it is a thousandth.
    expect(Math.abs(frames[letGo + 0.4 * RATE])).toBeLessThan(0.8 * 0.0011)
  })
})

describe('the Sine’s voices as the display has them', () => {
  // Pitches with a whole number of waves in a tenth of a second, so each is measured apart from the rest.
  const PITCHES = [200, 310, 420, 530, 640, 750, 860, 970, 1080]
  const TENTH = (0.1 * RATE) / BLOCK // 37.5: measured over 4800 frames of 38 blocks

  const sounding = (frames: readonly number[]): number[] =>
    PITCHES.filter((hz) => heightOf(frames.slice(0, 4800), hz) > 0.01)

  it('are eight: a ninth note takes the quietest, in the core and on the display', () => {
    const processor = construct()
    const gains = [0.5, 0.2, 0.9, 0.6, 0.7, 0.3, 0.8, 0.4]
    gains.forEach((gain, index) => {
      processor.port.receive({ type: 'note-on', noteId: index + 1, frequency: PITCHES[index], gain })
    })
    const before = run(processor, 64)
    processor.port.receive({ type: 'note-on', noteId: 9, frequency: PITCHES[8], gain: 0.5 })
    run(processor, 8)
    const after = run(processor, Math.ceil(TENTH))

    const notes = [
      ...gains.map((gain, index) => note(index + 1, PITCHES[index], gain, (before.length + 8 * BLOCK) / RATE)),
      note(9, PITCHES[8], 0.5, (8 * BLOCK) / RATE),
    ]
    const drawn = sineVoices(notes)
    expect(drawn).toHaveLength(SINE_VOICES)
    // The quietest was the second, at 0.2: it is gone from both.
    expect(sounding(after)).toEqual(PITCHES.filter((hz) => hz !== 310))
    expect(drawn.map((voice) => voice.frequency).sort((a, b) => a - b)).toEqual(sounding(after))
    for (const voice of drawn) {
      expect(heightOf(after.slice(0, 4800), voice.frequency)).toBeCloseTo(voice.level, 2)
    }
  })

  it('give a note let go to the next one while it still fades, since nothing is quieter', () => {
    const processor = construct()
    PITCHES.slice(0, 8).forEach((hz, index) => {
      processor.port.receive({ type: 'note-on', noteId: index + 1, frequency: hz, gain: 0.5 })
    })
    run(processor, 32)
    processor.port.receive({ type: 'note-off', noteId: 4 })
    run(processor, 16)
    processor.port.receive({ type: 'note-on', noteId: 9, frequency: PITCHES[8], gain: 0.5 })
    run(processor, 8)
    const after = run(processor, Math.ceil(TENTH))

    const since = (blocks: number): number => (blocks * BLOCK) / RATE
    const notes = [
      ...PITCHES.slice(0, 8).map((hz, index) =>
        note(index + 1, hz, 0.5, since(56), index === 3 ? since(24) : null),
      ),
      note(9, PITCHES[8], 0.5, since(8)),
    ]
    const drawn = sineVoices(notes)
    expect(sounding(after)).toEqual(PITCHES.filter((hz) => hz !== 530))
    expect(drawn.map((voice) => voice.frequency).sort((a, b) => a - b)).toEqual(sounding(after))
  })

  it('leave out what is no longer heard, and count a note sent again under its id once', () => {
    expect(sineVoices([note(1, 220, 0.5, 5, 0.5)])).toEqual([])
    const again = sineVoices([note(7, 220, 0.5, 2), note(7, 330, 0.5, 1)])
    expect(again).toEqual([{ frequency: 330, level: 0.5 }])
  })
})

describe('the Sine’s display', () => {
  interface Stroke {
    colour: string
    alpha: number
    ys: number[]
  }

  /** A canvas that keeps what was stroked and written, and nothing else. */
  function draw(notes: readonly DisplayNote[], gain = 1, powered = true) {
    const strokes: Stroke[] = []
    const words: string[] = []
    let ys: number[] = []
    const ctx = {
      globalAlpha: 1,
      strokeStyle: '',
      fillStyle: '',
      lineWidth: 1,
      lineJoin: '',
      lineCap: '',
      font: '',
      textAlign: '',
      textBaseline: '',
      beginPath: () => {
        ys = []
      },
      moveTo: (_x: number, y: number) => ys.push(y),
      lineTo: (_x: number, y: number) => ys.push(y),
      stroke() {
        strokes.push({ colour: this.strokeStyle, alpha: this.globalAlpha, ys })
      },
      fillText: (text: string) => words.push(text),
      setLineDash: () => {},
      fillRect: () => {},
      strokeRect: () => {},
      measureText: (text: string) => ({ width: text.length * 5 }),
    }
    const frame = {
      ctx: ctx as unknown as CanvasRenderingContext2D,
      colours: { plate: SINE_SKIN.plate, ink: SINE_SKIN.ink, accent: SINE_SKIN.accent },
      fontFamily: 'sans-serif',
      width: 204,
      height: 100,
      at: () => gain / 2,
      value: (param: string) => (param === 'gain' ? gain : 0),
      spec: () => undefined,
      meter: () => 0,
      hasMeter: () => false,
      signal: null,
      notes,
      sampleSeconds: null,
      now: 0,
      dt: 0,
      powered,
      sampleRate: RATE,
      hot: null,
      dragging: false,
      state: undefined,
    } satisfies DisplayFrame
    SINE_DISPLAY.draw(frame)
    const waves = strokes.filter((stroke) => stroke.ys.length > 2)
    return {
      ink: waves.filter((stroke) => stroke.colour === SINE_SKIN.ink),
      accent: waves.filter((stroke) => stroke.colour === SINE_SKIN.accent),
      words,
    }
  }

  const swing = (stroke: Stroke): number => (Math.max(...stroke.ys) - Math.min(...stroke.ys)) / 2

  it('shows one wave in ink while nothing sounds, as tall as Gain makes a note', () => {
    const one = draw([])
    expect(one.ink).toHaveLength(1)
    expect(one.accent).toHaveLength(0)
    expect(one.words).toEqual([])
    expect(swing(draw([], 2).ink[0])).toBeCloseTo(2 * swing(one.ink[0]), 5)
    expect(swing(draw([], 0).ink[0])).toBe(0)
  })

  it('draws each note that sounds, their sum in the accent, and names them from the lowest', () => {
    const played = draw([note(1, 329.63, 0.5, 1), note(2, 220, 0.5, 1)])
    expect(played.ink).toHaveLength(2)
    expect(played.accent).toHaveLength(1)
    expect(played.words).toEqual(['A3 E4'])
    // A note is as tall as it is loud: half of one played at 1.
    const loud = draw([note(1, 220, 1, 1)])
    const soft = draw([note(1, 220, 0.5, 1)])
    expect(swing(soft.ink[0])).toBeCloseTo(swing(loud.ink[0]) / 2, 5)
  })

  it('reaches its edge with a note played full at Gain 2 and never leaves the canvas', () => {
    const full = draw([note(1, 440, 1, 1)], SINE_EDGE)
    const half = draw([note(1, 440, 1, 1)], SINE_EDGE / 2)
    expect(swing(full.accent[0])).toBeCloseTo(2 * swing(half.accent[0]), 5)
    // Past the edge it is held there: three full notes at Gain 2 are no taller.
    const over = draw([note(1, 440, 1, 1), note(2, 550, 1, 1), note(3, 660, 1, 1)], SINE_EDGE)
    for (const y of over.accent[0].ys) {
      expect(y).toBeGreaterThanOrEqual(0)
      expect(y).toBeLessThanOrEqual(100)
    }
    // (The one note is drawn every half pixel and so stops a hair short of its own top.)
    expect(swing(over.accent[0]) - swing(full.accent[0])).toBeLessThan(0.01)
  })

  it('comes nearer as Gain goes down, so the level of a new piece is no thin line and turning it up is still seen', () => {
    // At the level a new piece has, one note as the keys play it.
    const drawn = swing(draw([note(1, 440, 0.5, 1)], SINE_GAIN).accent[0])
    const flat = swing(draw([note(1, 440, 0.5, 1)], SINE_EDGE).accent[0]) * (SINE_GAIN / SINE_EDGE)
    expect(drawn).toBeGreaterThan(3 * flat)
    let last = 0
    for (const gain of [0.02, 0.05, 0.1, 0.2, 0.5, 1, 1.5, 2]) {
      const tall = swing(draw([note(1, 440, 0.5, 1)], gain).accent[0])
      expect(tall, `Gain ${gain}`).toBeGreaterThan(last)
      last = tall
    }
    // From Gain 1 up the picture stands still and the wave alone grows.
    expect(sineEdge(1)).toBe(SINE_EDGE)
    expect(sineEdge(2)).toBe(SINE_EDGE)
  })

  it('stands still while the instrument is off: the one wave, whatever was played', () => {
    const off = draw([note(1, 440, 1, 1)], 1, false)
    expect(off.ink).toHaveLength(1)
    expect(off.accent).toHaveLength(0)
  })
})
