import { describe, expect, it } from 'vitest'

import {
  REEL_BLOCK,
  REEL_EDGE_SEC,
  REEL_SPEED_MAX,
  REEL_STILL,
  clampReelSpeed,
  movingBlocks,
  reelAt,
  renderReelPath,
  softenReelEnds,
  speedSemitones,
  stillGain,
} from './reel'

const ramp = (frames: number) => Float32Array.from({ length: frames }, (_, index) => index)

/** A path of `blocks` blocks from `at`, the head going `speed` reel frames a frame. */
function pathAt(at: number, speed: number, blocks: number): Float64Array {
  return Float64Array.from({ length: blocks + 1 }, (_, index) => at + index * speed * REEL_BLOCK)
}

describe('a reel', () => {
  it('is read between its frames, and comes round or is silent past its ends', () => {
    const reel = ramp(4)
    expect(reelAt(reel, 4, 1.5, true)).toBeCloseTo(1.5)
    // Past the last frame a reel that comes round is on its way back to the first.
    expect(reelAt(reel, 4, 3.5, true)).toBeCloseTo(1.5)
    expect(reelAt(reel, 4, -1, true)).toBe(3)
    expect(reelAt(reel, 4, 5, true)).toBe(1)
    expect(reelAt(reel, 4, -1, false)).toBe(0)
    expect(reelAt(reel, 4, 3.5, false)).toBe(0)
    expect(reelAt(reel, 4, 3, false)).toBe(3)
    expect(reelAt(new Float32Array(0), 0, 2, true)).toBe(0)
  })

  it('is silent under a head that stands still, and whole under one that moves', () => {
    expect(stillGain(0)).toBe(0)
    expect(stillGain(REEL_STILL / 2)).toBeCloseTo(0.5)
    expect(stillGain(-1)).toBe(1)
    expect(stillGain(2)).toBe(1)
  })

  it('read along a path at its own speed is the reel, once the first block has faded in', () => {
    const reel = [ramp(REEL_BLOCK * 4)]
    const [out] = renderReelPath(reel, pathAt(0, 1, 3), true, 1)
    expect(out).toHaveLength(REEL_BLOCK * 3)
    expect(out![0]).toBe(0)
    // Half way through the first block the level is half way up.
    expect(out![REEL_BLOCK / 2]).toBeCloseTo((REEL_BLOCK / 2) * 0.5)
    expect(out![REEL_BLOCK]).toBe(REEL_BLOCK)
    expect(out![REEL_BLOCK * 3 - 1]).toBe(REEL_BLOCK * 3 - 1)
  })

  it('read at half speed is twice as long, and read backwards is the reel reversed', () => {
    const reel = [ramp(REEL_BLOCK * 4)]
    const [slow] = renderReelPath(reel, pathAt(0, 0.5, 4), true, 1)
    expect(slow![REEL_BLOCK * 2]).toBe(REEL_BLOCK)
    expect(slow![REEL_BLOCK * 2 + 1]).toBeCloseTo(REEL_BLOCK + 0.5)
    const [back] = renderReelPath(reel, pathAt(REEL_BLOCK * 3, -1, 2), true, 1)
    expect(back![REEL_BLOCK]).toBe(REEL_BLOCK * 2)
    expect(back![REEL_BLOCK + 10]).toBe(REEL_BLOCK * 2 - 10)
  })

  it('fades out across the block after the head stops, and is silent while it stands', () => {
    const reel = [new Float32Array(REEL_BLOCK * 4).fill(1)]
    const path = Float64Array.from([0, REEL_BLOCK, REEL_BLOCK * 2, REEL_BLOCK * 2, REEL_BLOCK * 2])
    const [out] = renderReelPath(reel, path, true, 1)
    expect(out![REEL_BLOCK * 2 - 1]).toBe(1)
    expect(out![REEL_BLOCK * 2 + REEL_BLOCK / 2]).toBeCloseTo(0.5)
    expect(out!.subarray(REEL_BLOCK * 3).every((sample) => sample === 0)).toBe(true)
    expect(movingBlocks(path)).toEqual({ from: 0, to: 3 })
    expect(movingBlocks(Float64Array.from([5, 5, 5]))).toBeNull()
    // A head that creeps slower than `still` counts as standing: a drag ends where it is no longer heard.
    const creeping = Float64Array.from([0, 1, 129, 257, 258, 258.5])
    expect(movingBlocks(creeping)).toEqual({ from: 0, to: 5 })
    expect(movingBlocks(creeping, 0.02)).toEqual({ from: 1, to: 4 })
  })

  it('cuts a stretch out of a path at the level the block before left', () => {
    const reel = [new Float32Array(REEL_BLOCK * 8).fill(1), new Float32Array(REEL_BLOCK * 8).fill(-1)]
    const [left, right] = renderReelPath(reel, pathAt(0, 1, 6), true, 2, 2, 4)
    expect(left).toHaveLength(REEL_BLOCK * 2)
    // The head was already moving: there is no fade in.
    expect(left![0]).toBe(1)
    expect(right![0]).toBe(-1)
  })

  it('plays one channel from both sides', () => {
    const [left, right] = renderReelPath([ramp(REEL_BLOCK * 2)], pathAt(0, 1, 2), true, 2)
    expect(right![REEL_BLOCK + 3]).toBe(left![REEL_BLOCK + 3])
  })

  it('has its ends faded, so the seam does not click', () => {
    const rate = 48000
    const audio = softenReelEnds({ sampleRate: rate, channels: [new Float32Array(rate).fill(1)] })
    const fade = Math.round(REEL_EDGE_SEC * rate)
    expect(audio.channels[0]![0]).toBe(0)
    expect(audio.channels[0]![rate - 1]).toBe(0)
    expect(audio.channels[0]![fade]).toBe(1)
    expect(audio.channels[0]![rate - 1 - fade]).toBe(1)
  })

  it('holds a speed to twice either way, and says how far from its own pitch it is', () => {
    expect(clampReelSpeed(5)).toBe(REEL_SPEED_MAX)
    expect(clampReelSpeed(-5)).toBe(-REEL_SPEED_MAX)
    expect(clampReelSpeed(Number.NaN)).toBe(1)
    expect(clampReelSpeed(0.3)).toBe(0.3)
    expect(speedSemitones(2)).toBe(12)
    expect(speedSemitones(-0.5)).toBe(-12)
    expect(speedSemitones(0)).toBeNull()
  })
})
