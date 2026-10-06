import { describe, expect, it } from 'vitest'

import { CLEAN_FADE_DEFAULT_MS, clampCleanFade, cleanCutFrames, cleanCuts, cleanedPlace, cleanedSec, findLoudParts } from './clean'

const RATE = 48000

/** A steady tone with whatever `add` puts on top of it. */
function tone(sec: number, level: number, add?: (out: Float32Array) => void): Float32Array {
  const out = new Float32Array(Math.round(sec * RATE))
  for (let index = 0; index < out.length; index += 1) out[index] = level * Math.sin((2 * Math.PI * 220 * index) / RATE)
  add?.(out)
  return out
}

/** A knock: a burst of noise that dies away in a tenth of a second. */
function knock(out: Float32Array, atSec: number, level = 0.8, sec = 0.1): void {
  let seed = 7
  const from = Math.round(atSec * RATE)
  for (let index = 0; index < Math.round(sec * RATE); index += 1) {
    seed = (seed * 16807) % 2147483647
    out[from + index]! += level * (seed / 1073741823.5 - 1) * Math.exp(-index / (0.03 * RATE))
  }
}

const peak = (channel: Float32Array, fromSec: number, toSec: number) => {
  let most = 0
  for (let index = Math.round(fromSec * RATE); index < Math.round(toSec * RATE); index += 1) most = Math.max(most, Math.abs(channel[index]!))
  return most
}

describe('findLoudParts', () => {
  it('finds a knock on a steady tone, from just ahead of it to where it has settled', () => {
    const audio = { sampleRate: RATE, channels: [tone(4, 0.05, (out) => knock(out, 2))] }
    const parts = findLoudParts(audio)
    expect(parts).toHaveLength(1)
    expect(parts[0]!.fromSec).toBeGreaterThan(1.95)
    expect(parts[0]!.fromSec).toBeLessThanOrEqual(2)
    expect(parts[0]!.toSec).toBeGreaterThan(2.03)
    expect(parts[0]!.toSec).toBeLessThan(2.3)
  })

  it('finds each of several, in order, and one in silence', () => {
    const audio = { sampleRate: RATE, channels: [tone(6, 0.04, (out) => [1, 2.5, 4.4].forEach((at) => knock(out, at)))] }
    expect(findLoudParts(audio).map((part) => Math.round(part.fromSec * 10) / 10)).toEqual([1, 2.5, 4.4])
    const silent = new Float32Array(3 * RATE)
    knock(silent, 1.2, 0.3)
    const found = findLoudParts({ sampleRate: RATE, channels: [silent] })
    expect(found).toHaveLength(1)
    expect(found[0]!.fromSec).toBeCloseTo(1.19, 1)
  })

  it('finds nothing in a steady sound, a slow swell, or a sound that is loud all along', () => {
    expect(findLoudParts({ sampleRate: RATE, channels: [tone(3, 0.3)] })).toEqual([])
    const swell = tone(6, 0.5)
    for (let index = 0; index < swell.length; index += 1) swell[index]! *= 0.05 + 0.95 * Math.sin((Math.PI * index) / swell.length) ** 2
    expect(findLoudParts({ sampleRate: RATE, channels: [swell] })).toEqual([])
    // Two seconds at full level in the middle of a quiet tone: that is the sound, not a part.
    const long = tone(8, 0.02)
    for (let index = 3 * RATE; index < 5 * RATE; index += 1) long[index]! *= 30
    expect(findLoudParts({ sampleRate: RATE, channels: [long] })).toEqual([])
    expect(findLoudParts({ sampleRate: RATE, channels: [] })).toEqual([])
  })

  it('hears a part in either channel', () => {
    const left = tone(3, 0.05)
    const right = tone(3, 0.05, (out) => knock(out, 1.5))
    expect(findLoudParts({ sampleRate: RATE, channels: [left, right] })).toHaveLength(1)
  })
})

describe('cleanCuts', () => {
  const knocked = () => ({ sampleRate: RATE, channels: [tone(4, 0.05, (out) => knock(out, 2))] })

  it('closes up: the copy is shorter by the cut and the fade, and the knock is gone', () => {
    const audio = knocked()
    const [part] = findLoudParts(audio)
    const copy = cleanCuts(audio, [part!], 'close', 0.03)
    const cut = Math.round(part!.toSec * RATE) - Math.round(part!.fromSec * RATE)
    expect(copy.channels[0]!.length).toBe(audio.channels[0]!.length - cut - Math.round(0.03 * RATE))
    expect(peak(copy.channels[0]!, 0, copy.channels[0]!.length / RATE)).toBeLessThan(0.08)
    // The sound itself is as it was.
    expect(peak(audio.channels[0]!, 1.9, 2.2)).toBeGreaterThan(0.4)
    expect(cleanedSec(4, [part!], 'close', 0.03, RATE)).toBeCloseTo(copy.channels[0]!.length / RATE, 5)
  })

  it('fills: the copy is as long as the sound, the knock is gone, and what is beside it stands in', () => {
    const audio = knocked()
    const [part] = findLoudParts(audio)
    const copy = cleanCuts(audio, [part!], 'fill', 0.03)
    expect(copy.channels[0]!.length).toBe(audio.channels[0]!.length)
    // Two tones that agree add up to a little more than either through the crossfade.
    expect(peak(copy.channels[0]!, part!.fromSec, part!.toSec)).toBeLessThan(0.1)
    expect(peak(copy.channels[0]!, part!.fromSec, part!.toSec)).toBeGreaterThan(0.03)
    // No step at either join: the fill carries on from the sound beside it.
    const from = Math.round(part!.fromSec * RATE)
    const to = Math.round(part!.toSec * RATE)
    expect(Math.abs(copy.channels[0]![from]! - copy.channels[0]![from - 1]!)).toBeLessThan(0.005)
    expect(Math.abs(copy.channels[0]![to]! - copy.channels[0]![to - 1]!)).toBeLessThan(0.005)
    expect(cleanedSec(4, [part!], 'fill', 0.03, RATE)).toBe(4)
    // Outside the cut nothing changed.
    expect(copy.channels[0]!.subarray(0, from)).toEqual(audio.channels[0]!.subarray(0, from))
  })

  it('leaves no click where it closes up: a steady level stays about steady across the join', () => {
    const noise = new Float32Array(2 * RATE)
    let seed = 3
    for (let index = 0; index < noise.length; index += 1) {
      seed = (seed * 16807) % 2147483647
      noise[index] = 0.2 * (seed / 1073741823.5 - 1)
    }
    const copy = cleanCuts({ sampleRate: RATE, channels: [noise] }, [{ fromSec: 0.8, toSec: 1.1 }], 'close', 0.05)
    const rms = (from: number, to: number) => {
      let sum = 0
      for (let index = Math.round(from * RATE); index < Math.round(to * RATE); index += 1) sum += copy.channels[0]![index]! ** 2
      return Math.sqrt(sum / Math.round((to - from) * RATE))
    }
    // Equal power: unrelated sound keeps its level through the crossfade.
    expect(rms(0.75, 0.8) / rms(0.2, 0.7)).toBeGreaterThan(0.85)
    expect(rms(0.75, 0.8) / rms(0.2, 0.7)).toBeLessThan(1.15)
  })

  it('fades in from a cut at the very start and out to one at the very end', () => {
    const audio = { sampleRate: RATE, channels: [new Float32Array(RATE).fill(0.5)] }
    const copy = cleanCuts(audio, [{ fromSec: 0, toSec: 0.2 }, { fromSec: 0.8, toSec: 1 }], 'close', 0.02).channels[0]!
    expect(copy.length).toBe(Math.round(0.6 * RATE))
    expect(Math.abs(copy[0]!)).toBeLessThan(0.01)
    expect(Math.abs(copy[copy.length - 1]!)).toBeLessThan(0.01)
    expect(copy[copy.length >> 1]).toBeCloseTo(0.5)
    const filled = cleanCuts(audio, [{ fromSec: 0, toSec: 0.2 }, { fromSec: 0.8, toSec: 1 }], 'fill', 0.02).channels[0]!
    expect(filled.length).toBe(RATE)
    expect(filled[10]).toBeCloseTo(0.5)
    expect(filled[RATE - 10]).toBeCloseTo(0.5)
  })

  it('takes cuts in any order, makes those that touch one, and with none copies the sound', () => {
    expect(cleanCutFrames([{ fromSec: 2, toSec: 1.5 }, { fromSec: 0.5, toSec: 1 }, { fromSec: 0.9, toSec: 1.6 }, { fromSec: 9, toSec: 12 }, { fromSec: 3, toSec: 3 }], 4 * RATE, RATE)).toEqual([
      { from: 0.5 * RATE, to: 2 * RATE },
    ])
    const audio = { sampleRate: RATE, channels: [tone(1, 0.1), tone(1, 0.2)] }
    const copy = cleanCuts(audio, [], 'close', 0.03)
    expect(copy.channels).toEqual(audio.channels)
    expect(copy.channels[0]).not.toBe(audio.channels[0])
    const both = cleanCuts(audio, [{ fromSec: 0.4, toSec: 0.6 }], 'close', 0.03)
    expect(both.channels[0]!.length).toBe(both.channels[1]!.length)
  })

  it('says where a place in the sound is in the copy, and holds Fade to its range', () => {
    const cuts = [{ fromSec: 1, toSec: 1.5 }, { fromSec: 3, toSec: 3.2 }]
    expect(cleanedPlace(0.5, cuts, 'close')).toBe(0.5)
    expect(cleanedPlace(1.2, cuts, 'close')).toBe(1)
    expect(cleanedPlace(2, cuts, 'close')).toBe(1.5)
    expect(cleanedPlace(4, cuts, 'close')).toBeCloseTo(3.3)
    expect(cleanedPlace(4, cuts, 'fill')).toBe(4)
    expect(clampCleanFade(30.4)).toBe(30)
    expect(clampCleanFade(0)).toBe(2)
    expect(clampCleanFade(9000)).toBe(500)
    expect(clampCleanFade('x')).toBe(CLEAN_FADE_DEFAULT_MS)
  })
})
