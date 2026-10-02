import { afterEach, describe, expect, it, vi } from 'vitest'

import type { Device } from '@kieranklaassen/live-mix'
import {
  createMockContext,
  createMockOfflineContext,
  type MockAudioContext,
  type MockAudioNode,
  type MockGainNode,
} from '@kieranklaassen/live-mix/testing'

import { VIBE_CROSSFADE_SEC, VIBE_STAGE_ID, VibeStage } from './vibe-stage'
import { vibeMedium, type MediumParams } from './vibes'

const TAPE = vibeMedium({ id: 'tape', amount: 1 })!
const DUST = vibeMedium({ id: 'dust', amount: 0.5 })!

const asNode = (node: AudioNode) => node as unknown as MockAudioNode
const asGain = (node: AudioNode) => node as unknown as MockGainNode

interface FakeMedium {
  device: Device
  node: MockGainNode
  made: MediumParams
  sets: [string, number][]
}

/** A stage on a mock context with a medium that records what it is told. */
function stageOn(ctx: MockAudioContext = createMockContext({ sampleRate: 48000 })) {
  const media: FakeMedium[] = []
  const gates: (() => void)[] = []
  let hold = false
  let fail: Error | null = null
  const stage = new VibeStage(ctx as unknown as BaseAudioContext, async (params) => {
    if (hold) await new Promise<void>((resolve) => gates.push(resolve))
    if (fail) throw fail
    const node = ctx.createGain()
    const values: Record<string, number> = { ...params }
    const sets: [string, number][] = []
    const device = {
      id: 'patina',
      input: node as unknown as AudioNode,
      output: node as unknown as AudioNode,
      params: {},
      setParam: (name: string, value: number) => {
        values[name] = value
        sets.push([name, value])
      },
      getParam: (name: string) => values[name] ?? 0,
      bypass: false,
      latencySec: 0.008,
      latencySamples: 384,
      dispose: vi.fn(),
    } satisfies Device
    media.push({ device, node, made: { ...params }, sets })
    return device
  })
  // The two paths are the gains the stage made after its input and output.
  const [input, output, direct, through] = ctx.gains.slice(-4)
  return {
    ctx,
    stage,
    media,
    input,
    output,
    direct,
    through,
    holdMaking: () => {
      hold = true
    },
    letMake: () => gates.splice(0).forEach((open) => open()),
    failWith: (error: Error | null) => {
      fail = error
    },
  }
}

afterEach(() => {
  vi.useRealTimers()
})

describe('VibeStage', () => {
  it('passes the mix straight across until a vibe asks for a medium, and makes nothing', () => {
    const { stage, media, input, output, direct, through } = stageOn()
    expect(stage.id).toBe(VIBE_STAGE_ID)
    expect(asNode(stage.input)).toBe(input)
    expect(asNode(stage.output)).toBe(output)
    expect(input.isConnectedTo(direct)).toBe(true)
    expect(direct.isConnectedTo(output)).toBe(true)
    expect(through.isConnectedTo(output)).toBe(true)
    expect(direct.gain.value).toBe(1)
    expect(through.gain.value).toBe(0)
    expect(media).toEqual([])
    expect(stage.medium).toBeNull()
    expect(stage.settings).toBeNull()
    expect(stage.latencySec).toBe(0)
    expect(stage.latencySamples).toBe(0)
    // It has no parameters and no bypass of its own to lean on.
    expect(stage.params).toEqual({})
    stage.setParam()
    expect(stage.getParam()).toBe(0)
  })

  it('makes the medium the first time one is asked for, with the vibe’s settings, and puts the mix through it', async () => {
    const { stage, media, input, direct, through } = stageOn()
    await stage.set(TAPE)
    expect(media).toHaveLength(1)
    expect(media[0].made).toEqual(TAPE)
    // Made as asked: nothing is left to set.
    expect(media[0].sets).toEqual([])
    expect(input.isConnectedTo(media[0].node)).toBe(true)
    expect(media[0].node.isConnectedTo(through)).toBe(true)
    // Nothing has sounded yet, so there is nothing to fade.
    expect(direct.gain.value).toBe(0)
    expect(through.gain.value).toBe(1)
    expect(stage.medium).toBe(media[0].device)
    expect(stage.settings).toEqual(TAPE)
    expect(stage.latencySec).toBe(0.008)
    expect(stage.latencySamples).toBe(384)
  })

  it('keeps the one medium for every vibe after, and only sets what differs', async () => {
    const { stage, media } = stageOn()
    await stage.set(TAPE)
    await stage.set(DUST)
    expect(media).toHaveLength(1)
    const changed = Object.entries(DUST).filter(([name, value]) => TAPE[name as keyof MediumParams] !== value)
    expect(media[0].sets).toEqual(changed)
    expect(changed.map(([name]) => name)).toContain('medium')
    expect(changed.map(([name]) => name)).not.toContain('mix')
    await stage.set(DUST)
    expect(media[0].sets).toEqual(changed)
  })

  it('crosses over in a short fade once the mix is sounding', async () => {
    const { ctx, stage, direct, through } = stageOn()
    ctx.currentTime = 2
    await stage.set(TAPE)
    expect(direct.gain.lastEvent('linearRampToValueAtTime')?.args).toEqual([0, 2 + VIBE_CROSSFADE_SEC])
    expect(through.gain.lastEvent('linearRampToValueAtTime')?.args).toEqual([1, 2 + VIBE_CROSSFADE_SEC])
    ctx.currentTime = 5
    await stage.set(null)
    expect(direct.gain.lastEvent('linearRampToValueAtTime')?.args).toEqual([1, 5 + VIBE_CROSSFADE_SEC])
    expect(through.gain.lastEvent('linearRampToValueAtTime')?.args).toEqual([0, 5 + VIBE_CROSSFADE_SEC])
  })

  it('cuts the medium off from the mix once it has faded out, so it falls asleep, and keeps it for next time', async () => {
    vi.useFakeTimers()
    const { ctx, stage, media, input } = stageOn()
    ctx.currentTime = 1
    await stage.set(TAPE)
    await stage.set(null)
    expect(stage.medium).toBeNull()
    expect(stage.settings).toBeNull()
    expect(stage.latencySec).toBe(0)
    // Still fed while it fades.
    expect(input.isConnectedTo(media[0].node)).toBe(true)
    vi.advanceTimersByTime(VIBE_CROSSFADE_SEC * 1000 * 2)
    expect(input.isConnectedTo(media[0].node)).toBe(false)
    expect(media[0].device.dispose).not.toHaveBeenCalled()

    await stage.set(DUST)
    expect(media).toHaveLength(1)
    expect(input.isConnectedTo(media[0].node)).toBe(true)
    expect(stage.medium).toBe(media[0].device)
  })

  it('stays fed when a vibe comes back before the fade is over', async () => {
    vi.useFakeTimers()
    const { ctx, stage, media, input } = stageOn()
    ctx.currentTime = 1
    await stage.set(TAPE)
    await stage.set(null)
    await stage.set(TAPE)
    vi.advanceTimersByTime(1000)
    expect(input.isConnectedTo(media[0].node)).toBe(true)
    expect(stage.medium).toBe(media[0].device)
  })

  it('cuts the medium off at once in a render that is not on the clock', async () => {
    const ctx = createMockOfflineContext({ sampleRate: 48000, length: 48000 })
    const { stage, media, input } = stageOn(ctx)
    await stage.set(TAPE)
    await stage.set(null)
    expect(input.isConnectedTo(media[0].node)).toBe(false)
  })

  it('takes whatever is wanted by the time the medium is made', async () => {
    const { stage, media, input, direct, holdMaking, letMake } = stageOn()
    holdMaking()
    const first = stage.set(TAPE)
    const second = stage.set(DUST)
    letMake()
    await Promise.all([first, second])
    // Made once, for the first that asked, then brought to the last.
    expect(media).toHaveLength(1)
    expect(media[0].made).toEqual(TAPE)
    expect(media[0].device.getParam('medium')).toBe(DUST.medium)
    expect(stage.settings).toEqual(DUST)
    expect(input.isConnectedTo(media[0].node)).toBe(true)

    // Asked for and let go of before it is made: the mix stays on the straight path.
    const late = stageOn()
    late.holdMaking()
    const asked = late.stage.set(TAPE)
    await late.stage.set(null)
    late.letMake()
    await asked
    expect(late.media).toHaveLength(1)
    expect(late.stage.medium).toBeNull()
    expect(late.input.isConnectedTo(late.media[0].node)).toBe(false)
    expect(late.direct.gain.value).toBe(1)
    expect(direct.gain.value).toBe(0)
  })

  it('leaves the mix on the straight path when the medium cannot be made, and tries again next time', async () => {
    const { stage, media, direct, through, failWith } = stageOn()
    failWith(new Error('no patina here'))
    await expect(stage.set(TAPE)).rejects.toThrow('no patina here')
    expect(stage.medium).toBeNull()
    expect(direct.gain.value).toBe(1)
    expect(through.gain.value).toBe(0)
    failWith(null)
    await stage.set(TAPE)
    expect(media).toHaveLength(1)
    expect(stage.medium).toBe(media[0].device)
  })

  it('takes its medium with it when it goes, and does nothing after', async () => {
    const { stage, media, input, output } = stageOn()
    await stage.set(TAPE)
    stage.dispose()
    expect(media[0].device.dispose).toHaveBeenCalledTimes(1)
    expect(input.isConnectedTo(media[0].node)).toBe(false)
    expect(asNode(stage.input).reaches(output)).toBe(false)
    stage.dispose()
    expect(media[0].device.dispose).toHaveBeenCalledTimes(1)
    await stage.set(DUST)
    expect(media).toHaveLength(1)
    expect(asGain(stage.input)).toBe(input)
  })

  it('disposes a medium that arrives after the stage has gone', async () => {
    const { stage, media, holdMaking, letMake } = stageOn()
    holdMaking()
    const asked = stage.set(TAPE)
    stage.dispose()
    letMake()
    await asked
    expect(media[0].device.dispose).toHaveBeenCalledTimes(1)
    expect(stage.medium).toBeNull()
  })
})
