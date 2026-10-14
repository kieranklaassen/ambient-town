import { describe, expect, it } from 'vitest'

import { clampParam, type Device, type ParamSpec } from '@kieranklaassen/live-mix'

import { PERFORM_SPACE_REST, PERFORM_SPACE_WET, isSpaced, performedMix, withSpace, type SpacedDevice } from './space-dial'

const knob = (id: number, name: string, fallback: number, max = 1): ParamSpec => ({
  id,
  name,
  min: 0,
  max,
  default: fallback,
  taper: 'linear',
  unit: '',
})

const MIX = knob(0, 'Mix', 0.35)
const DECAY = knob(1, 'Decay', 0.7)

/**
 * A reverb as far as its knobs go: it keeps what it is set to inside the
 * knob's range, as the library's devices do, and remembers what it was told.
 */
class Reverb {
  readonly id = 'reverb'
  readonly params: Readonly<Record<string, ParamSpec>>
  /** Every `setParam` it was given, in order, as it was given. */
  readonly told: [name: string, value: number][] = []
  private readonly values = new Map<string, number>()
  private off = false

  constructor(params: Record<string, ParamSpec>, values: Record<string, number> = {}) {
    this.params = params
    for (const [name, value] of Object.entries(values)) this.values.set(name, value)
  }

  setParam(name: string, value: number): void {
    this.told.push([name, value])
    this.values.set(name, clampParam(this.params[name], value))
  }

  getParam(name: string): number {
    return this.values.get(name) ?? this.params[name].default
  }

  /** Where the parameter is now, read off the device itself: what it sounds at. */
  paramAt(name: string): number {
    return this.getParam(name)
  }

  get bypass(): boolean {
    return this.off
  }

  set bypass(off: boolean) {
    this.off = off
  }

  /** Who a method is called on: the device, whoever it was read from. */
  self(): this {
    return this
  }
}

/** A plate with its mix at `mix`, as a `Device` and as itself. */
function plateAt(mix: number): { made: Reverb; device: Device } {
  const made = new Reverb({ mix: MIX, decay: DECAY }, { mix })
  return { made, device: made as unknown as Device }
}

/** A plate at `mix` with the dial under it: the plate itself, and what `withSpace` hands back for it. */
function spacedAt(mix: number): { made: Reverb; device: Device; spaced: SpacedDevice } {
  const { made, device } = plateAt(mix)
  const spaced = withSpace(device)
  if (!isSpaced(spaced)) throw new Error('the plate has no dial')
  return { made, device, spaced }
}

/** The mixes the device was told, in order. */
const mixes = (made: Reverb) => made.told.filter(([name]) => name === 'mix').map(([, value]) => value)

describe('withSpace', () => {
  it('hands a device with no Mix back as it is', () => {
    const made = new Reverb({ decay: DECAY })
    const device = made as unknown as Device
    expect(withSpace(device)).toBe(device)
    expect(isSpaced(withSpace(device))).toBe(false)
    expect(made.told).toEqual([])
  })

  it('is the device as it was made while the dial rests: it reads and sounds as before, and nothing is written', () => {
    const { made, device } = plateAt(0.4)
    const spaced = withSpace(device)
    expect(spaced).not.toBe(device)
    // Putting the dial under the mix tells the device nothing.
    expect(made.told).toEqual([])
    expect(spaced.getParam('mix')).toBe(0.4)
    expect(made.getParam('mix')).toBe(0.4)
    expect(spaced.getParam('decay')).toBe(0.7)
    // In every other respect it is the device: its id, its knobs, what it is.
    expect(spaced.id).toBe('reverb')
    expect(spaced.params).toBe(made.params)
    expect(spaced).toBeInstanceOf(Reverb)

    // Set at rest, the mix it reads as and the mix it sounds at are one number.
    spaced.setParam('mix', 0.6)
    expect(made.told).toEqual([['mix', 0.6]])
    expect(spaced.getParam('mix')).toBe(0.6)
    expect(made.getParam('mix')).toBe(0.6)
  })

  it('sounds at the performed mix when it is set with the dial turned, and reads as it was set', () => {
    const { made, spaced } = spacedAt(0.4)
    spaced.performSpace(0.25)
    made.told.length = 0

    spaced.setParam('mix', 0.8)
    // The device is told the performed mix alone: the mix as it was set never reaches it.
    expect(made.told).toEqual([['mix', performedMix(0.8, 0.25)]])
    expect(made.getParam('mix')).toBeCloseTo(0.4)
    expect(spaced.getParam('mix')).toBe(0.8)
    // What it sounds at is read off the device itself.
    expect((spaced as unknown as Reverb).paramAt('mix')).toBeCloseTo(0.4)

    // Above the middle the dial wets it, up to as wet as the dial goes.
    spaced.performSpace(1)
    spaced.setParam('mix', 0.2)
    expect(made.getParam('mix')).toBe(performedMix(0.2, 1))
    expect(made.getParam('mix')).toBeCloseTo(PERFORM_SPACE_WET)
    expect(spaced.getParam('mix')).toBe(0.2)
    // A mix that is wetter than that already sounds as it is set.
    spaced.setParam('mix', 0.95)
    expect(made.getParam('mix')).toBe(0.95)
    expect(spaced.getParam('mix')).toBe(0.95)
  })

  it('keeps the mix it is set to inside the knob’s range, and takes what is no number as the knob’s default', () => {
    const { made, spaced } = spacedAt(0.4)
    spaced.performSpace(0.25)

    spaced.setParam('mix', 1.7)
    expect(spaced.getParam('mix')).toBe(1)
    expect(made.getParam('mix')).toBe(performedMix(1, 0.25))
    spaced.setParam('mix', -2)
    expect(spaced.getParam('mix')).toBe(0)
    expect(made.getParam('mix')).toBe(0)
    for (const value of [Number.NaN, Number.POSITIVE_INFINITY, Number.NEGATIVE_INFINITY]) {
      spaced.setParam('mix', 0.9)
      spaced.setParam('mix', value)
      expect(spaced.getParam('mix'), `${value}`).toBe(MIX.default)
      expect(made.getParam('mix'), `${value}`).toBe(performedMix(MIX.default, 0.25))
    }
    // The same at rest, where the device would have done it itself.
    spaced.performSpace(PERFORM_SPACE_REST)
    spaced.setParam('mix', 3)
    expect(spaced.getParam('mix')).toBe(1)
    expect(made.getParam('mix')).toBe(1)
    spaced.setParam('mix', Number.NaN)
    expect(spaced.getParam('mix')).toBe(MIX.default)
    expect(made.getParam('mix')).toBe(MIX.default)
  })

  it('passes every other knob straight through, wherever the dial is', () => {
    const { made, spaced } = spacedAt(0.4)
    spaced.performSpace(1)
    made.told.length = 0

    spaced.setParam('decay', 0.9)
    expect(made.told).toEqual([['decay', 0.9]])
    expect(spaced.getParam('decay')).toBe(0.9)
    expect(made.getParam('decay')).toBe(0.9)
    // As it was given: keeping it in range is the device's own business, as it was.
    spaced.setParam('decay', 4)
    expect(made.told).toEqual([
      ['decay', 0.9],
      ['decay', 4],
    ])
    expect(spaced.getParam('decay')).toBe(1)
    // The mix was not touched by any of it.
    expect(spaced.getParam('mix')).toBe(0.4)
    expect(made.getParam('mix')).toBe(performedMix(0.4, 1))
  })

  it('sounds again from the mix it is set to each time the dial moves, and writes nothing when the dial is put where it is', () => {
    const { made, spaced } = spacedAt(0.4)

    // Put at rest, where it starts: nothing.
    spaced.performSpace(PERFORM_SPACE_REST)
    expect(made.told).toEqual([])

    spaced.performSpace(1)
    spaced.performSpace(1)
    spaced.performSpace(0.25)
    spaced.performSpace(0.25)
    spaced.performSpace(0)
    spaced.performSpace(PERFORM_SPACE_REST)
    spaced.performSpace(PERFORM_SPACE_REST)
    // Each from the mix as it was set, never from where the turn before left the sound.
    expect(mixes(made)).toEqual([performedMix(0.4, 1), performedMix(0.4, 0.25), 0, 0.4])
    expect(mixes(made)).toEqual([expect.closeTo(PERFORM_SPACE_WET), expect.closeTo(0.2), 0, 0.4])
    expect(made.told).toHaveLength(4)
    // It read as the mix it was set to all the way through, and reads so now.
    expect(spaced.getParam('mix')).toBe(0.4)
    expect(made.getParam('mix')).toBe(0.4)

    // Set anew with the dial turned, the next move is from the new mix.
    spaced.performSpace(0.25)
    spaced.setParam('mix', 0.8)
    spaced.performSpace(0.75)
    expect(made.getParam('mix')).toBe(performedMix(0.8, 0.75))
    spaced.performSpace(PERFORM_SPACE_REST)
    expect(made.getParam('mix')).toBe(0.8)
  })

  it('reads as the mix it is set to wherever the dial has the sound', () => {
    const { made, spaced } = spacedAt(0.4)
    for (const space of [0, 0.1, 0.25, PERFORM_SPACE_REST, 0.75, 1]) {
      spaced.performSpace(space)
      expect(spaced.getParam('mix'), `${space}`).toBe(0.4)
      expect(made.getParam('mix'), `${space}`).toBe(performedMix(0.4, space))
    }
  })

  it('leaves a mix of 0 at 0 wherever the dial is', () => {
    const { made, spaced } = spacedAt(0)
    for (const space of [1, 0.75, 0.25, 0, PERFORM_SPACE_REST]) {
      spaced.performSpace(space)
      expect(spaced.getParam('mix'), `${space}`).toBe(0)
      expect(made.getParam('mix'), `${space}`).toBe(0)
    }
    // Turned down to 0 with the dial all the way up, it is out; turned up again, the dial has it.
    spaced.performSpace(1)
    spaced.setParam('mix', 0.3)
    expect(made.getParam('mix')).toBeCloseTo(PERFORM_SPACE_WET)
    spaced.setParam('mix', 0)
    expect(made.getParam('mix')).toBe(0)
    expect(spaced.getParam('mix')).toBe(0)
  })

  it('hands out a method as the same function from one read to the next, its own and the device’s', () => {
    const { device, spaced: dialled } = spacedAt(0.4)
    const spaced = dialled as SpacedDevice & Reverb
    expect(spaced.setParam).toBe(spaced.setParam)
    expect(spaced.getParam).toBe(spaced.getParam)
    expect(spaced.performSpace).toBe(spaced.performSpace)
    expect(spaced.paramAt).toBe(spaced.paramAt)
    expect(spaced.self).toBe(spaced.self)
    // Its own are not the device's: the mix goes through the dial.
    expect(spaced.setParam).not.toBe(device.setParam)
    expect(spaced.getParam).not.toBe(device.getParam)
    // What the device does, it does as itself.
    expect(spaced.self()).toBe(device)
    // Taken off it, they work as they do on it.
    const { setParam, getParam, performSpace } = spaced
    performSpace(0.25)
    setParam('mix', 0.8)
    expect(getParam('mix')).toBe(0.8)
    expect(device.getParam('mix')).toBeCloseTo(0.4)
  })

  it('sets on the device what is set on it: a bypass lands there', () => {
    const { made, device } = plateAt(0.4)
    const spaced = withSpace(device)
    expect(spaced.bypass).toBe(false)
    spaced.bypass = true
    expect(made.bypass).toBe(true)
    expect(spaced.bypass).toBe(true)
    made.bypass = false
    expect(spaced.bypass).toBe(false)
    // The mix it is set to is kept through it, and nothing was written for it.
    expect(spaced.getParam('mix')).toBe(0.4)
    expect(made.told).toEqual([])
  })

  it('keeps a dial for each device it is put under', () => {
    const one = spacedAt(0.4)
    const other = spacedAt(0.4)
    one.spaced.performSpace(0)
    expect(one.made.getParam('mix')).toBe(0)
    expect(one.spaced.getParam('mix')).toBe(0.4)
    expect(other.made.getParam('mix')).toBe(0.4)
    expect(other.made.told).toEqual([])
    expect(other.spaced.getParam('mix')).toBe(0.4)
  })
})

describe('isSpaced', () => {
  it('tells a device with the dial under its mix from one without', () => {
    const { device } = plateAt(0.4)
    expect(isSpaced(device)).toBe(false)
    expect(isSpaced(withSpace(device))).toBe(true)
    // A device with no Mix has no dial to turn.
    const dry = new Reverb({ decay: DECAY }) as unknown as Device
    expect(isSpaced(withSpace(dry))).toBe(false)
  })
})
