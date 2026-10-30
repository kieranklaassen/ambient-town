// The render worker in Node: the worker's own scope is shimmed before the
// module takes it, and the render itself is replaced, so a test says what a
// job comes to and reads what the worker answers.

import { describe, expect, it, vi } from 'vitest'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import type { RenderAnswer, RenderAsk } from './render-worker'
// Takes the shimmed scope and listens on it.
import './render-worker'

const scope = vi.hoisted(() => {
  const made = {
    onmessage: null as ((event: { data: unknown }) => void) | null,
    posted: [] as unknown[],
    /** Thrown by the next hand-back, once: what a browser does with a message it cannot send. */
    refuses: null as Error | null,
    postMessage(message: unknown): void {
      const refused = made.refuses
      made.refuses = null
      if (refused) throw refused
      made.posted.push(message)
    },
  }
  Object.assign(globalThis, { self: made })
  return made
})

const rendering = vi.hoisted(() => ({ run: (): Promise<unknown> => Promise.reject(new Error('No render was set up.')) }))

vi.mock('./render-jobs', async (original) => ({
  ...(await original<typeof import('./render-jobs')>()),
  runRenderJob: () => rendering.run(),
}))
vi.mock('./instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('./engine.wasm?url', () => ({ default: '/engine.wasm' }))

const tick = () => new Promise<void>((resolve) => setTimeout(resolve, 0))
const audio = (): PlanarAudio => ({ sampleRate: 48000, channels: [Float32Array.of(0.5, -0.5, 0.25, 0)] })
const ask = (id: number): RenderAsk => ({ id, job: { kind: 'sound', soundId: 'a-sound' }, sampleRate: 48000 })

async function answerTo(message: RenderAsk): Promise<RenderAnswer[]> {
  scope.posted.length = 0
  scope.onmessage?.({ data: message })
  await tick()
  return scope.posted as RenderAnswer[]
}

describe('the render worker', () => {
  it('answers a render with its audio and what is drawn of it', async () => {
    rendering.run = async () => audio()
    const [answer] = await answerTo(ask(1))
    expect(answer).toMatchObject({ id: 1, ok: true, sampleRate: 48000 })
    expect(answer.ok && 'channels' in answer ? [...answer.channels[0]] : null).toEqual([0.5, -0.5, 0.25, 0])
    expect(answer.ok && 'channels' in answer ? answer.look?.durationSec : null).toBeCloseTo(4 / 48000)
  })

  it('answers a render that failed with why', async () => {
    rendering.run = () => Promise.reject(new Error('The render went wrong.'))
    expect(await answerTo(ask(2))).toEqual([{ id: 2, ok: false, error: 'The render went wrong.' }])
  })

  it('answers a render it made and could not hand back as one that failed: the pool is not left waiting', async () => {
    rendering.run = async () => audio()
    scope.refuses = new Error('The audio could not be sent.')
    expect(await answerTo(ask(3))).toEqual([{ id: 3, ok: false, error: 'The audio could not be sent.' }])
    // The worker goes on to the next job.
    rendering.run = async () => audio()
    expect(await answerTo(ask(4))).toMatchObject([{ id: 4, ok: true }])
  })
})
