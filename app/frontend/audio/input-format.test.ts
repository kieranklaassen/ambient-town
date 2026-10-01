import { describe, expect, it } from 'vitest'

import {
  asAudioContext,
  asAudioNode,
  createMockContext,
  type MockAudioContext,
  type MockAudioNode,
  type MockGainNode,
} from '@kieranklaassen/live-mix/testing'

import { INPUT_MODE_RAMP_SEC, InputFormat, inputMatrix, isInputMode } from './input-format'

/** The library's mock has no splitter or merger: gains stand in, which is all the wiring test needs. */
function contextWithChannels() {
  const ctx = createMockContext({ sampleRate: 48000 })
  const made: { splitters: MockGainNode[]; mergers: MockGainNode[] } = { splitters: [], mergers: [] }
  Object.assign(ctx, {
    createChannelSplitter: () => {
      const node = ctx.createGain()
      made.splitters.push(node)
      return node
    },
    createChannelMerger: () => {
      const node = ctx.createGain()
      made.mergers.push(node)
      return node
    },
  })
  return { ctx: ctx as MockAudioContext, made }
}

function format(mode?: Parameters<typeof inputMatrix>[0]) {
  const { ctx, made } = contextWithChannels()
  const source = ctx.createMediaStreamSource({ getAudioTracks: () => [] })
  const shaped = new InputFormat(asAudioContext(ctx), asAudioNode(source), mode)
  return { ctx, made, source, shaped, output: shaped.output as unknown as MockAudioNode }
}

describe('inputMatrix', () => {
  it('passes a pair through', () => {
    expect(inputMatrix('stereo')).toEqual({ leftToLeft: 1, leftToRight: 0, rightToLeft: 0, rightToRight: 1 })
  })

  it('plays one input from both sides at its own level', () => {
    expect(inputMatrix('left')).toEqual({ leftToLeft: 1, leftToRight: 1, rightToLeft: 0, rightToRight: 0 })
    expect(inputMatrix('right')).toEqual({ leftToLeft: 0, leftToRight: 0, rightToLeft: 1, rightToRight: 1 })
  })

  it('sums the pair at half each, so a source on both keeps its level', () => {
    const mono = inputMatrix('mono')
    expect(mono.leftToLeft + mono.rightToLeft).toBe(1)
    expect(mono.leftToRight + mono.rightToRight).toBe(1)
  })

  it('knows its modes', () => {
    expect(isInputMode('left')).toBe(true)
    expect(isInputMode('surround')).toBe(false)
    expect(isInputMode(undefined)).toBe(false)
  })
})

describe('InputFormat', () => {
  it('feeds a stereo input straight through a two-channel entry, with no matrix', () => {
    const { made, source, output, ctx } = format()
    expect(made.splitters).toHaveLength(0)
    expect(source.reaches(output)).toBe(true)
    // Entry and output: the entry folds any device to a pair.
    const entry = ctx.gains[ctx.gains.length - 2]
    expect(entry.channelCount).toBe(2)
    expect(entry.channelCountMode).toBe('explicit')
    expect(entry.isConnectedTo(output)).toBe(true)
  })

  it('builds the matrix for any other mode and ramps its four gains to it', () => {
    const { made, source, output, shaped, ctx } = format()
    ctx.currentTime = 2
    shaped.setMode('left')
    expect(shaped.mode).toBe('left')
    expect(made.splitters).toHaveLength(1)
    const entry = ctx.gains.find((gain) => gain.isConnectedTo(made.splitters[0]))!
    expect(entry.isConnectedTo(output)).toBe(false)
    expect(source.reaches(output)).toBe(true)
    const cells = ctx.gains.filter((gain) => gain.isConnectedTo(made.mergers[0]))
    expect(cells).toHaveLength(4)
    const targets = cells.map((cell) => cell.gain.lastEvent('setTargetAtTime')?.args)
    expect(targets).toEqual([
      [1, 2, INPUT_MODE_RAMP_SEC],
      [1, 2, INPUT_MODE_RAMP_SEC],
      [0, 2, INPUT_MODE_RAMP_SEC],
      [0, 2, INPUT_MODE_RAMP_SEC],
    ])
    // The matrix came up passing the pair through, so putting it in is not heard.
    expect(cells.map((cell) => cell.gain.value)).toEqual([1, 0, 0, 1])
  })

  it('goes back to stereo through the matrix once it exists', () => {
    const { made, shaped, ctx } = format('mono')
    shaped.setMode('stereo')
    expect(made.splitters).toHaveLength(1)
    const cells = ctx.gains.filter((gain) => gain.isConnectedTo(made.mergers[0]))
    expect(cells.map((cell) => cell.gain.lastEvent('setTargetAtTime')?.args[0])).toEqual([1, 0, 0, 1])
  })

  it('unwires itself', () => {
    const { source, output, shaped } = format('right')
    shaped.dispose()
    expect(source.reaches(output)).toBe(false)
  })
})
