// A button that is held, under a key, a pad or a pedal: down as its source
// goes down, and let go as the last of its sources comes up.

import {
  ControlSurface,
  absoluteEvent,
  createMapping,
  triggerEvent,
  type ControlEvent,
  type ControlSource,
  type ControlTarget,
} from '@kieranklaassen/live-mix'
import { describe, expect, it } from 'vitest'

import { followHeldActions, isLift } from './map-holds'

const HOLD: ControlTarget = { kind: 'action', id: 'freeze.hold' }
const LOOP: ControlTarget = { kind: 'action', id: 'ui:transport-loop' }

const PEDAL: ControlSource = { kind: 'cc', channel: 1, controller: 64 }
const PAD: ControlSource = { kind: 'note', channel: 1, note: 36 }
const KEY: ControlSource = { kind: 'key', code: 'KeyF' }

/** A pedal's message: controller 64 at a value of 0 to 127. */
const pedal = (value: number, source: ControlSource = PEDAL): ControlEvent => absoluteEvent(source, value / 127, value)

/** A page with one held action and one that is pressed, and what each did. */
function page(count = 1) {
  const did: string[] = []
  const surfaces = Array.from(
    { length: count },
    () =>
      new ControlSurface({
        resolve: {
          action: (id) => (id === HOLD.id ? () => void did.push('press') : () => void did.push(`click ${id}`)),
        },
      }),
  )
  const holds = followHeldActions(surfaces, (id) =>
    id === HOLD.id ? { press: () => {}, release: () => void did.push('release') } : undefined,
  )
  return { did, surfaces, surface: surfaces[0], holds }
}

describe('a held action under a sustain pedal', () => {
  it('goes down with the pedal and is let go when the pedal comes up', () => {
    const { did, surface } = page()
    surface.map({ source: PEDAL, target: HOLD })
    surface.handle(pedal(127))
    expect(did).toEqual(['press'])
    surface.handle(pedal(0))
    expect(did).toEqual(['press', 'release'])
    surface.handle(pedal(127))
    surface.handle(pedal(0))
    expect(did).toEqual(['press', 'release', 'press', 'release'])
  })

  it('is one hold however much of its travel a pedal sends', () => {
    const { did, surface } = page()
    surface.map({ source: PEDAL, target: HOLD })
    for (const value of [0, 12, 40, 63, 64, 90, 127, 110, 80, 64]) surface.handle(pedal(value))
    expect(did).toEqual(['press'])
    for (const value of [63, 40, 9, 0, 0]) surface.handle(pedal(value))
    expect(did).toEqual(['press', 'release'])
  })

  it('answers a pedal on any channel when the mapping is for any', () => {
    const { did, surface } = page()
    surface.map({ source: { ...PEDAL, channel: 0 }, target: HOLD })
    surface.handle(pedal(127, { ...PEDAL, channel: 3 }))
    surface.handle(pedal(0, { ...PEDAL, channel: 3 }))
    expect(did).toEqual(['press', 'release'])
  })

  it('is not let go by a pedal that never went down on it', () => {
    const { did, surface } = page()
    surface.map({ source: PEDAL, target: HOLD })
    surface.handle(pedal(0))
    surface.handle(pedal(20))
    expect(did).toEqual([])
  })

  it('is not pressed by the press that gives it the pedal, nor let go by that press coming up', () => {
    const { did, surface } = page()
    surface.beginLearn(HOLD, { inferMode: true })
    expect(surface.handle(pedal(127)).learned?.source).toEqual(PEDAL)
    surface.handle(pedal(0))
    expect(did).toEqual([])
    surface.handle(pedal(127))
    expect(did).toEqual(['press'])
  })
})

describe('a held action under a pad or a key', () => {
  it('is down while the pad is, and let go by its note-off', () => {
    const { did, surface } = page()
    surface.map({ source: PAD, target: HOLD })
    surface.handle(triggerEvent(PAD, true, 0.8))
    expect(did).toEqual(['press'])
    surface.handle(triggerEvent(PAD, false))
    expect(did).toEqual(['press', 'release'])
  })

  it('is down while the key is', () => {
    const { did, surface } = page()
    surface.map({ source: KEY, target: HOLD })
    surface.handle(triggerEvent(KEY, true))
    surface.handle(triggerEvent(KEY, false))
    expect(did).toEqual(['press', 'release'])
  })

  it('is let go when the last of a key and a pedal comes up', () => {
    const { did, surfaces } = page(2)
    const [midi, keys] = surfaces
    midi.map({ source: PEDAL, target: HOLD })
    keys.map({ source: KEY, target: HOLD })
    midi.handle(pedal(127))
    keys.handle(triggerEvent(KEY, true))
    midi.handle(pedal(0))
    expect(did).toEqual(['press', 'press'])
    keys.handle(triggerEvent(KEY, false))
    expect(did).toEqual(['press', 'press', 'release'])
  })
})

describe('what is not a hold', () => {
  it('leaves an action that is pressed alone: its source coming up means nothing', () => {
    const { did, surface } = page()
    surface.map({ source: PEDAL, target: LOOP })
    surface.handle(pedal(127))
    surface.handle(pedal(0))
    expect(did).toEqual(['click ui:transport-loop'])
  })

  it('reads a lift by the travel the mapping reads', () => {
    const mapping = createMapping({ source: PEDAL, target: HOLD })
    expect(isLift(mapping, pedal(63))).toBe(true)
    expect(isLift(mapping, pedal(64))).toBe(false)
    expect(isLift(mapping, triggerEvent(PAD, false))).toBe(true)
    expect(isLift(mapping, triggerEvent(PAD, true))).toBe(false)
    // A source that sends its travel the other way round: up is at the top.
    const turned = createMapping({ source: PEDAL, target: HOLD, input: { min: 1, max: 0 } })
    expect(isLift(turned, pedal(127))).toBe(true)
    expect(isLift(turned, pedal(0))).toBe(false)
  })
})

describe('a source that can no longer say it came up', () => {
  it('lets go when it is taken off the action while it is down', () => {
    const { did, surface } = page()
    surface.map({ source: PEDAL, target: HOLD })
    surface.handle(pedal(127))
    surface.unmap(HOLD)
    expect(did).toEqual(['press', 'release'])
    // Its coming up afterwards is nobody's.
    surface.handle(pedal(0))
    expect(did).toEqual(['press', 'release'])
  })

  it('lets go when the action is given to another source, and when the map is cleared', () => {
    const { did, surface } = page()
    surface.map({ source: PEDAL, target: HOLD })
    surface.handle(pedal(127))
    surface.map({ source: PAD, target: HOLD })
    expect(did).toEqual(['press', 'release'])
    surface.handle(triggerEvent(PAD, true))
    surface.clear()
    expect(did).toEqual(['press', 'release', 'press', 'release'])
  })

  it('keeps hold through a change of the map that leaves it its source', () => {
    const { did, surface } = page()
    surface.map({ source: PEDAL, target: HOLD })
    surface.handle(pedal(127))
    surface.map({ source: PAD, target: LOOP })
    expect(did).toEqual(['press'])
    surface.handle(pedal(0))
    expect(did).toEqual(['press', 'release'])
  })

  it('lets go of what one surface holds when asked: the keys, as the window stops hearing them', () => {
    const { did, surfaces, holds } = page(2)
    const [midi, keys] = surfaces
    midi.map({ source: PEDAL, target: HOLD })
    keys.map({ source: KEY, target: HOLD })
    keys.handle(triggerEvent(KEY, true))
    midi.handle(pedal(127))
    holds.liftAll(keys)
    // The pedal is still down.
    expect(did).toEqual(['press', 'press'])
    holds.liftAll()
    expect(did).toEqual(['press', 'press', 'release'])
    holds.liftAll()
    expect(did).toEqual(['press', 'press', 'release'])
  })

  it('hears nothing once it is stopped', () => {
    const { did, surface, holds } = page()
    surface.map({ source: PEDAL, target: HOLD })
    surface.handle(pedal(127))
    holds.stop()
    surface.handle(pedal(0))
    expect(did).toEqual(['press'])
  })
})
