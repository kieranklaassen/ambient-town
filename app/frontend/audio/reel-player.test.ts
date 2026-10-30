// The reel's player against the library's mocks: the head's processor is
// stood in for by hand-delivering what it would post.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { asAudioContext, asAudioNode, createMockContext, type MockAudioContext, type MockAudioWorkletNode } from '@kieranklaassen/live-mix/testing'
import type { WorkletNodeFactory } from '@kieranklaassen/live-mix/dsp'

import { REEL_BLOCK, REEL_PROCESSOR_NAME, type ReelMessage } from './reel'
import { REEL_STOP_TIMEOUT_MS, ReelPlayer } from './reel-player'

vi.mock('./reel-processor?worker&url', () => ({ default: '/reel.js' }))

const createNode: WorkletNodeFactory = (context, name, options) =>
  (context as unknown as MockAudioContext).createWorkletNode(name, options) as unknown as AudioWorkletNode

async function build() {
  const ctx = createMockContext({ sampleRate: 48000 })
  const master = ctx.createGain()
  const player = await ReelPlayer.create(asAudioContext(ctx), asAudioNode(master), { createNode })
  const node = ctx.workletNodes[0]!
  return { ctx, master, player, node }
}

const posted = (node: MockAudioWorkletNode) => node.port.posted.calls.map((call) => call[0] as ReelMessage)
const reel = () => ({ sampleRate: 48000, channels: [new Float32Array(48000).fill(0.5)] })
const starts = (from: number, count: number) => Float64Array.from({ length: count }, (_, index) => from + index * REEL_BLOCK)

afterEach(() => {
  vi.useRealTimers()
})

describe('ReelPlayer', () => {
  it('loads its processor and sends what it plays to where it was told', async () => {
    const { ctx, master, player, node } = await build()
    expect(ctx.audioWorklet.modules).toEqual(['/reel.js'])
    expect(node.name).toBe(REEL_PROCESSOR_NAME)
    expect(node.options).toMatchObject({ numberOfInputs: 0, numberOfOutputs: 1, outputChannelCount: [2] })
    expect(player.sampleRate).toBe(48000)
    expect(player.playing).toBe(false)
    expect(player.frames).toBe(0)
    // The node feeds the player's own level, and that the master.
    expect(node.isConnectedTo(ctx.gains.at(-1)!)).toBe(true)
    expect(ctx.gains.at(-1)!.isConnectedTo(master)).toBe(true)
  })

  it('hands the processor a copy of the reel, and keeps its own', async () => {
    const { player, node } = await build()
    const audio = reel()
    player.load(audio, true)
    const [load] = posted(node)
    expect(load).toMatchObject({ type: 'load', loop: true })
    expect(load!.type === 'load' && load.channels[0]).not.toBe(audio.channels[0])
    expect(player.loaded).toBe(audio)
    expect(player.frames).toBe(48000)
    expect(player.loops).toBe(true)
  })

  it('plays a pass, follows where the head is, and answers a stop with the path', async () => {
    const { player, node } = await build()
    player.load(reel(), true)
    player.play(200, 0.5, 0.25)
    expect(player.playing).toBe(true)
    const play = posted(node).at(-1)!
    expect(play).toMatchObject({ type: 'play', at: 200, speed: 0.5, wobble: 0.25 })
    const run = play.type === 'play' ? play.run : -1
    node.port.receive({ type: 'path', run, frame: 4096, positions: starts(200, 8) })
    node.port.receive({ type: 'path', run, frame: 4096 + 8 * REEL_BLOCK, positions: starts(200 + 8 * REEL_BLOCK, 4) })
    expect(player.head).toBe(200 + 11 * REEL_BLOCK)
    expect(player.heldSec).toBeCloseTo((12 * REEL_BLOCK) / 48000)
    player.set({ speed: 2 })
    expect(posted(node).at(-1)).toEqual({ type: 'set', speed: 2 })
    const stopping = player.stop()
    const stop = posted(node).at(-1)!
    expect(stop.type).toBe('stop')
    node.port.receive({ type: 'path', run, frame: 0, positions: Float64Array.from([5000]) })
    node.port.receive({ type: 'stopped', id: stop.type === 'stop' ? stop.id : -1, run, end: 5000, frame: 9999 })
    const pass = (await stopping)!
    expect(pass.frame).toBe(4096)
    expect(pass.positions).toHaveLength(14)
    expect(pass.positions[0]).toBe(200)
    expect(pass.positions[13]).toBe(5000)
    expect(player.playing).toBe(false)
    expect(player.head).toBe(5000)
    // Nothing is being played: there is no pass to answer with.
    expect(await player.stop()).toBeNull()
  })

  it('keeps only the last of a pass longer than it may be', async () => {
    const { player, node } = await build()
    player.load(reel(), true)
    // Room for about sixteen blocks.
    player.play(0, 1, 0, (16 * REEL_BLOCK) / 48000)
    const run = (posted(node).at(-1) as Extract<ReelMessage, { type: 'play' }>).run
    for (let chunk = 0; chunk < 6; chunk += 1) {
      node.port.receive({ type: 'path', run, frame: chunk * 8 * REEL_BLOCK, positions: starts(chunk * 8 * REEL_BLOCK, 8) })
    }
    expect(player.heldSec).toBeCloseTo((16 * REEL_BLOCK) / 48000)
    const stopping = player.stop()
    const stop = posted(node).at(-1) as Extract<ReelMessage, { type: 'stop' }>
    node.port.receive({ type: 'stopped', id: stop.id, run, end: 48 * REEL_BLOCK, frame: 0 })
    const pass = (await stopping)!
    // The four chunks that fell away are counted on in where the pass begins.
    expect(pass.positions).toHaveLength(17)
    expect(pass.positions[0]).toBe(32 * REEL_BLOCK)
    expect(pass.frame).toBe(32 * REEL_BLOCK)
  })

  it('takes a hand, and ignores what an earlier pass still had to say', async () => {
    const { player, node } = await build()
    player.load(reel(), false)
    player.play(0, 1, 0)
    const first = (posted(node).at(-1) as Extract<ReelMessage, { type: 'play' }>).run
    player.follow(1000)
    const follow = posted(node).at(-1)!
    expect(follow).toMatchObject({ type: 'follow', at: 1000 })
    expect(player.head).toBe(1000)
    node.port.receive({ type: 'path', run: first, frame: 0, positions: starts(0, 8) })
    expect(player.head).toBe(1000)
    expect(player.heldSec).toBe(0)
    player.set({ target: 4000 })
    expect(posted(node).at(-1)).toEqual({ type: 'set', target: 4000 })
  })

  it('gives up on a head that does not answer a stop', async () => {
    vi.useFakeTimers()
    const { player } = await build()
    player.load(reel(), true)
    player.play(0, 1, 0)
    const stopping = player.stop()
    await vi.advanceTimersByTimeAsync(REEL_STOP_TIMEOUT_MS + 1)
    expect(await stopping).toBeNull()
  })
})
