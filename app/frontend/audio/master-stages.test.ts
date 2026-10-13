import { describe, expect, it } from 'vitest'

import type { Device } from '@kieranklaassen/live-mix'

import { placeInserts, stagedOrder, withMaster, withoutStages, type StagedHost } from './master-stages'

/** A device that is only told apart from another. */
const device = (id: string) => ({ id }) as unknown as Device

/** A bus as far as its inserts go: it adds at the end, as the library's does, and counts what it is asked. */
class Bus implements StagedHost {
  name = 'master'
  level = 0.8
  readonly asked: string[] = []
  private list: Device[]

  constructor(inserts: Device[] = []) {
    this.list = [...inserts]
  }

  get inserts(): readonly Device[] {
    return this.list
  }

  /** How many inserts there are, read off the bus itself and not off whoever asks. */
  get count(): number {
    return this.list.length
  }

  addInsert(insert: Device): void {
    this.asked.push(`add ${insert.id}`)
    this.list = [...this.list, insert]
  }

  removeInsert(insert: Device): void {
    this.asked.push(`remove ${insert.id}`)
    this.list = this.list.filter((other) => other !== insert)
  }

  ids(): string[] {
    return this.list.map((insert) => insert.id)
  }
}

const plate = device('plate')
const vibe = device('vibe')
const tone = device('tone')
const eq = device('eq')
const limiter = device('limiter')
const stages = [vibe, tone]
const ids = (devices: readonly Device[]) => devices.map((insert) => insert.id)

describe('stagedOrder', () => {
  it('puts the stages right behind the plate, wherever the renderer left them', () => {
    // A new piece as it is first rendered: the stages were there before the plate was made.
    expect(ids(stagedOrder([vibe, tone, plate, limiter], stages, plate))).toEqual(['plate', 'vibe', 'tone', 'limiter'])
    expect(ids(stagedOrder([plate, vibe, tone, eq, limiter], stages, plate))).toEqual([
      'plate',
      'vibe',
      'tone',
      'eq',
      'limiter',
    ])
  })

  it('follows a plate that was moved: what is in front of it is in front of the stages too', () => {
    expect(ids(stagedOrder([vibe, tone, eq, plate, limiter], stages, plate))).toEqual([
      'eq',
      'plate',
      'vibe',
      'tone',
      'limiter',
    ])
    expect(ids(stagedOrder([eq, limiter, plate, vibe, tone], stages, plate))).toEqual([
      'eq',
      'limiter',
      'plate',
      'vibe',
      'tone',
    ])
  })

  it('puts the stages first on a master with no plate, and with a plate that is not on it', () => {
    expect(ids(stagedOrder([eq, vibe, limiter, tone], stages, null))).toEqual(['vibe', 'tone', 'eq', 'limiter'])
    expect(ids(stagedOrder([eq, vibe, tone, limiter], stages, plate))).toEqual(['vibe', 'tone', 'eq', 'limiter'])
    expect(ids(stagedOrder([], stages, null))).toEqual([])
  })

  it('keeps the effects in the order they stand in among themselves', () => {
    const order = stagedOrder([limiter, vibe, eq, tone, plate], stages, plate)
    expect(ids(order.filter((insert) => !stages.includes(insert)))).toEqual(['limiter', 'eq', 'plate'])
  })
})

describe('placeInserts', () => {
  it('touches nothing when the inserts stand in order already', () => {
    const bus = new Bus([plate, vibe, tone, limiter])
    expect(placeInserts(bus, [plate, vibe, tone, limiter])).toBe(false)
    expect(bus.asked).toEqual([])
  })

  it('steps everything from the first insert out of place out and back in, and leaves what is in front alone', () => {
    const bus = new Bus([eq, plate, limiter, vibe, tone])
    expect(placeInserts(bus, [eq, plate, vibe, tone, limiter])).toBe(true)
    expect(bus.ids()).toEqual(['eq', 'plate', 'vibe', 'tone', 'limiter'])
    // The EQ and the plate were never off the bus: nothing in front of the first change is heard to move.
    expect(bus.asked).toEqual(['remove tone', 'remove vibe', 'remove limiter', 'add vibe', 'add tone', 'add limiter'])
  })

  it('puts a whole chain in order from its head', () => {
    const bus = new Bus([vibe, tone, plate, limiter])
    expect(placeInserts(bus, stagedOrder(bus.inserts, stages, plate))).toBe(true)
    expect(bus.ids()).toEqual(['plate', 'vibe', 'tone', 'limiter'])
    expect(placeInserts(bus, stagedOrder(bus.inserts, stages, plate))).toBe(false)
  })
})

describe('withoutStages', () => {
  const isStage = (insert: Device) => stages.includes(insert)

  it('is the bus with the stages left out of its inserts', () => {
    const bus = new Bus([plate, vibe, tone, limiter])
    const effects = withoutStages(bus, isStage)
    expect(ids(effects.inserts)).toEqual(['plate', 'limiter'])
    expect(bus.ids()).toEqual(['plate', 'vibe', 'tone', 'limiter'])
    expect(effects.name).toBe('master')
    expect(effects.level).toBe(0.8)
    // What the bus says of itself it says of all it has.
    expect(effects.count).toBe(4)
  })

  it('does on the bus what it is asked, and reads what the bus then has', () => {
    const bus = new Bus([plate, vibe, tone, limiter])
    const effects = withoutStages(bus, isStage)
    effects.addInsert(eq)
    effects.removeInsert(limiter)
    expect(bus.ids()).toEqual(['plate', 'vibe', 'tone', 'eq'])
    expect(ids(effects.inserts)).toEqual(['plate', 'eq'])
    effects.level = 0.5
    expect(bus.level).toBe(0.5)
  })

  it('hands out the same list while the effects are the same, also when a stage is put elsewhere', () => {
    const bus = new Bus([vibe, tone, plate, limiter])
    const effects = withoutStages(bus, isStage)
    const first = effects.inserts
    expect(effects.inserts).toBe(first)
    placeInserts(bus, stagedOrder(bus.inserts, stages, plate))
    expect(bus.ids()).toEqual(['plate', 'vibe', 'tone', 'limiter'])
    expect(effects.inserts).toBe(first)
    bus.addInsert(eq)
    expect(effects.inserts).not.toBe(first)
    expect(ids(effects.inserts)).toEqual(['plate', 'limiter', 'eq'])
  })

  it('hands out a method as the same function from one read to the next', () => {
    const effects = withoutStages(new Bus([plate]), isStage)
    expect(effects.addInsert).toBe(effects.addInsert)
  })
})

describe('withMaster', () => {
  it('is the engine with another master, and itself in every other respect', () => {
    const bus = new Bus([plate, vibe, tone])
    const effects = withoutStages(bus, (insert) => stages.includes(insert))
    const engine = {
      master: bus,
      started: 0,
      start() {
        this.started += 1
        return this.master
      },
    }
    const shown = withMaster(engine, effects)
    expect(shown.master).toBe(effects)
    expect(shown.master).toBe(shown.master)
    // What the engine does, it does as itself: with its own master.
    expect(shown.start()).toBe(bus)
    expect(engine.started).toBe(1)
    expect(shown.started).toBe(1)
    expect(shown.start).toBe(shown.start)
  })
})
