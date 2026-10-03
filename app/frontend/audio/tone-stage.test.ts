import { describe, expect, it } from 'vitest'

import {
  createMockContext,
  type MockAudioContext,
  type MockAudioNode,
  type MockBiquadFilterNode,
  type MockGainNode,
} from '@kieranklaassen/live-mix/testing'

import {
  TONE_CLOSED_HZ,
  TONE_CROSSFADE_SEC,
  TONE_DEAD,
  TONE_FLOOR_HZ,
  TONE_GLIDE_SEC,
  TONE_OPEN_HZ,
  TONE_REST,
  TONE_STAGE_ID,
  TONE_THIN_HZ,
  ToneStage,
  toneFilters,
} from './tone-stage'

const asNode = (node: AudioNode) => node as unknown as MockAudioNode

/** A stage on a mock context, with the nodes it starts with. */
function stageOn(ctx: MockAudioContext = createMockContext({ sampleRate: 48000 })) {
  const stage = new ToneStage(ctx as unknown as BaseAudioContext)
  const [input, output, direct] = ctx.gains.slice(-3) as MockGainNode[]
  return { ctx, stage, input, output, direct }
}

/** The filtered path, once a move of the dial has made it. */
function pathOf(ctx: MockAudioContext) {
  const through = ctx.gains.at(-1) as MockGainNode
  const [lowpass, highpass] = ctx.filters.slice(-2) as MockBiquadFilterNode[]
  return { through, lowpass, highpass }
}

describe('toneFilters', () => {
  it('is out of the way at rest, and a little either side of it', () => {
    for (const tone of [TONE_REST, TONE_REST - TONE_DEAD, TONE_REST + TONE_DEAD]) {
      expect(toneFilters(tone)).toEqual({ through: false, lowpassHz: TONE_OPEN_HZ, highpassHz: TONE_FLOOR_HZ })
    }
  })

  it('closes the low-pass by octaves on the way down, and leaves the high-pass on the floor', () => {
    expect(toneFilters(0)).toEqual({ through: true, lowpassHz: TONE_CLOSED_HZ, highpassHz: TONE_FLOOR_HZ })
    const half = toneFilters((TONE_REST - TONE_DEAD) / 2)
    expect(half.through).toBe(true)
    // Half way down the dial is half way between the two corners, counted in octaves.
    expect(half.lowpassHz).toBeCloseTo(Math.sqrt(TONE_CLOSED_HZ * TONE_OPEN_HZ), 3)
    expect(toneFilters(0.3).lowpassHz).toBeLessThan(toneFilters(0.4).lowpassHz)
  })

  it('raises the high-pass on the way up, and leaves the low-pass open', () => {
    expect(toneFilters(1).through).toBe(true)
    expect(toneFilters(1).highpassHz).toBeCloseTo(TONE_THIN_HZ, 6)
    expect(toneFilters(1).lowpassHz).toBe(TONE_OPEN_HZ)
    expect(toneFilters(0.7).highpassHz).toBeLessThan(toneFilters(0.9).highpassHz)
  })

  it('reads anything that is not a number between 0 and 1 as the nearest that is', () => {
    expect(toneFilters(-3)).toEqual(toneFilters(0))
    expect(toneFilters(7)).toEqual(toneFilters(1))
    expect(toneFilters(Number.NaN)).toEqual(toneFilters(TONE_REST))
  })
})

describe('ToneStage', () => {
  it('passes the mix straight across, with no filter made, until the dial is moved', () => {
    const { ctx, stage, input, output, direct } = stageOn()
    expect(stage.id).toBe(TONE_STAGE_ID)
    expect(asNode(stage.input)).toBe(input)
    expect(asNode(stage.output)).toBe(output)
    expect(input.isConnectedTo(direct)).toBe(true)
    expect(direct.isConnectedTo(output)).toBe(true)
    expect(direct.gain.value).toBe(1)
    expect(ctx.gains).toHaveLength(3)
    expect(ctx.filters).toHaveLength(0)
    // Put at rest, as a performance that is reset puts it, it still makes nothing.
    stage.set(TONE_REST)
    stage.set(TONE_REST + TONE_DEAD / 2, { seconds: 4 })
    expect(ctx.filters).toHaveLength(0)
    expect(direct.gain.events).toHaveLength(0)
    expect(stage.tone).toBe(TONE_REST + TONE_DEAD / 2)
    stage.set(TONE_REST)
    expect(stage.tone).toBe(TONE_REST)
    expect(stage.filtering).toBe(false)
    expect(stage.latencySec).toBe(0)
    // It has no parameters and no bypass of its own to lean on.
    expect(stage.params).toEqual({})
    stage.setParam()
    expect(stage.getParam()).toBe(0)
  })

  it('makes the filters beside the straight path the first time the dial leaves the middle, and only then', () => {
    const { ctx, stage, input, output } = stageOn()
    stage.set(0.2)
    const { through, lowpass, highpass } = pathOf(ctx)
    expect(ctx.filters).toHaveLength(2)
    expect([lowpass.type, highpass.type]).toEqual(['lowpass', 'highpass'])
    expect(input.isConnectedTo(lowpass)).toBe(true)
    expect(lowpass.isConnectedTo(highpass)).toBe(true)
    expect(highpass.isConnectedTo(through)).toBe(true)
    expect(through.isConnectedTo(output)).toBe(true)
    // Open and silent as made: the mix is crossed into it, not switched.
    expect(through.gain.value).toBe(0)
    expect([lowpass.frequency.value, highpass.frequency.value]).toEqual([TONE_OPEN_HZ, TONE_FLOOR_HZ])
    stage.set(0.9)
    stage.set(TONE_REST)
    stage.set(0.1)
    expect(ctx.filters).toHaveLength(2)
    expect(ctx.gains).toHaveLength(4)
  })

  it('crosses into the filters at once and glides them to the dial', () => {
    const { ctx, stage, direct } = stageOn()
    ctx.currentTime = 2
    stage.set(0.2)
    const { through, lowpass, highpass } = pathOf(ctx)
    expect(stage.tone).toBe(0.2)
    expect(stage.filtering).toBe(true)
    const wanted = toneFilters(0.2)
    expect(lowpass.frequency.lastEvent('setTargetAtTime')?.args).toEqual([wanted.lowpassHz, 2, TONE_GLIDE_SEC / 4])
    expect(highpass.frequency.lastEvent('setTargetAtTime')?.args).toEqual([wanted.highpassHz, 2, TONE_GLIDE_SEC / 4])
    expect(through.gain.lastEvent('setTargetAtTime')?.args).toEqual([1, 2, TONE_CROSSFADE_SEC / 4])
    expect(direct.gain.lastEvent('setTargetAtTime')?.args).toEqual([0, 2, TONE_CROSSFADE_SEC / 4])
  })

  it('starts at the time it is given and takes as long as it is told, as a scene that morphs does', () => {
    const { ctx, stage } = stageOn()
    ctx.currentTime = 1
    stage.set(0.9, { at: 4, seconds: 8 })
    const { through, lowpass } = pathOf(ctx)
    expect(lowpass.frequency.lastEvent('setTargetAtTime')?.args).toEqual([TONE_OPEN_HZ, 4, 2])
    expect(through.gain.lastEvent('setTargetAtTime')?.args[1]).toBe(4)
    // A time that has passed is now.
    stage.set(0.8, { at: 0.5 })
    expect(lowpass.frequency.lastEvent('setTargetAtTime')?.args[1]).toBe(1)
  })

  it('opens the filters first on the way back to rest, and only then crosses to the straight path', () => {
    const { ctx, stage, direct } = stageOn()
    stage.set(0.1)
    const { through, lowpass } = pathOf(ctx)
    ctx.currentTime = 3
    stage.set(TONE_REST, { seconds: 0.5 })
    expect(stage.filtering).toBe(false)
    expect(lowpass.frequency.lastEvent('setTargetAtTime')?.args).toEqual([TONE_OPEN_HZ, 3, 0.125])
    expect(through.gain.lastEvent('setTargetAtTime')?.args).toEqual([0, 3.5, TONE_CROSSFADE_SEC / 4])
    expect(direct.gain.lastEvent('setTargetAtTime')?.args).toEqual([1, 3.5, TONE_CROSSFADE_SEC / 4])
  })

  it('moves nothing once it is disposed', () => {
    const { ctx, stage, input, direct } = stageOn()
    stage.set(0.1)
    const { lowpass, through } = pathOf(ctx)
    stage.dispose()
    expect(input.isConnectedTo(direct)).toBe(false)
    expect(input.isConnectedTo(lowpass)).toBe(false)
    expect(through.isConnectedTo(asNode(stage.output))).toBe(false)
    const before = lowpass.frequency.events.length
    stage.set(0)
    expect(lowpass.frequency.events.length).toBe(before)
    stage.dispose()
  })
})
