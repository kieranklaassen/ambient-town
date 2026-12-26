// Changing desks while the mix plays: the way out closes before the graph is
// touched and opens after, and a new strip is heard once it runs, over the
// one that was there before.

import { describe, expect, it } from 'vitest'

import { DESK_PLACE, allDevices, type Device, type DeviceDescriptor, type DeviceRegistry, type Score } from '@kieranklaassen/live-mix'
import { asAudioContext, createMockContext, type MockAudioContext, type MockAudioNode, type MockGainNode } from '@kieranklaassen/live-mix/testing'

import { Arrangement } from '@/pages/live/arrangement'
import { createSampleRegion } from '@/pages/live/timeline-model'

import { DeskChanges, GATE_SEC, SEAM_CROSS_SEC, changesDesk } from './desk-seam'
import { isLaidDesk } from './desk-strip'
import { desksHere, mixDeskOf } from './desks'
import { brushTrackName } from './live-engine'

const [FIRST, SECOND] = desksHere()
const RAIN = 7

function painted(sampleId: number, id: string) {
  return { ...createSampleRegion({ sampleId, name: `Sound ${sampleId}`, url: `/${sampleId}.wav`, startSec: 0, sourceDurationSec: 10 }), id }
}

function town(): Arrangement {
  const arrangement = new Arrangement()
  arrangement.commit([painted(RAIN, 'rain')], 'Paint')
  return arrangement
}

/** The score on either side of an edit. */
function around(arrangement: Arrangement, edit: () => void): [Score, Score] {
  const before = arrangement.document.score
  edit()
  return [before, arrangement.document.score]
}

describe('what counts as a change of desks', () => {
  it('is going on a desk, to another, off it, and one channel off or on', () => {
    const it_ = town()
    for (const edit of [
      () => it_.setDesk(FIRST),
      () => it_.setDesk(SECOND),
      () => it_.compareDesk(),
      () => it_.takeOffDesk(brushTrackName(RAIN)),
      () => it_.putBackOnDesk(),
      () => it_.setDesk(null),
      () => it_.undo(),
    ]) {
      expect(changesDesk(...around(it_, () => void edit()))).toBe(true)
    }
  })

  it('is not a turn of its values, an edit beside it, or the first stroke of a sound, whose strip comes with it', () => {
    const it_ = town()
    expect(changesDesk(...around(it_, () => it_.commit([...it_.strokes, painted(8, 'sea')], 'Paint')))).toBe(false)
    it_.setDesk(FIRST)
    expect(changesDesk(...around(it_, () => it_.setDeskValue('amount', 1.5)))).toBe(false)
    expect(changesDesk(...around(it_, () => it_.setVibe({ id: 'tape' })))).toBe(false)
    const [before, after] = around(it_, () => it_.commit([...it_.strokes, painted(9, 'wind')], 'Paint'))
    expect(after).not.toBe(before)
    expect(changesDesk(before, after)).toBe(false)
  })
})

/** An engine as far as a change of desks goes: its master's fader and its way out. */
function rig() {
  const mock = createMockContext()
  ;(mock as { state: string }).state = 'running'
  const context = asAudioContext(mock)
  const speakers = mock.createGain()
  const fader = mock.createGain()
  const routes: unknown[] = []
  const changes = new DeskChanges(context, {
    gain: fader.gain as unknown as AudioParam,
    targetLevel: 0.8,
    destinationNode: speakers as unknown as AudioNode,
    connectTo: (destination) => void routes.push(destination),
  })
  /** The switch both gates hang on, once there is one: when it was thrown, and to what. */
  const thrown = () => {
    const [source] = mock.sources
    const [gate] = source ? ([...source.outputs] as MockGainNode[]) : []
    return gate?.gain.events.filter((event) => event.method === 'setValueAtTime').map((event) => event.args) ?? []
  }
  return { mock, context, changes, speakers, fader, routes, thrown }
}

const settled = async (turns = 20) => {
  for (let turn = 0; turn < turns; turn++) await new Promise((resolve) => setTimeout(resolve, 1))
}

describe('the way out', () => {
  it('is not in the graph until a desk changes', () => {
    const { mock, changes, routes } = rig()
    const it_ = town()
    const heard: Score[] = []
    const shown = changes.follow(it_.document, () => Promise.resolve())
    shown.onChange(() => heard.push(shown.score))
    const gains = mock.gains.length
    it_.setVibe({ id: 'tape' })
    expect(heard).toEqual([it_.document.score])
    expect([mock.gains.length, routes.length]).toEqual([gains, 0])
  })

  it('closes, lets the renderer have the piece, and opens once the graph stands', async () => {
    const { mock, changes, routes, thrown, fader } = rig()
    const it_ = town()
    let stand = () => {}
    const shown = changes.follow(it_.document, () => new Promise<void>((resolve) => (stand = resolve)))
    let told = 0
    shown.onChange(() => told++)
    const before = it_.document.score
    mock.currentTime = 2
    it_.setDesk(FIRST)
    // The page has the desk at once; the graph has not been told yet.
    expect(shown.score).toBe(before)
    await settled()
    expect(told).toBe(0)
    expect(thrown()).toEqual([[1, 2]])
    // One signal moves both: what is under the way out, and the fader the channels come together in, where the plate behind it would ring with the cut.
    const [source] = mock.sources
    expect(source.loop).toBe(true)
    expect([...source.buffer!.getChannelData(0)].every((value) => value === -1)).toBe(true)
    const [slope] = mock.filters
    expect(slope.type).toBe('lowpass')
    const into = (node: MockAudioNode) => node.connectCalls.calls.map(([to]) => to)
    const driven = into(slope)
    expect(driven).toContain((routes[0] as MockGainNode).gain)
    const level = driven.find((node) => node !== (routes[0] as MockGainNode).gain) as MockGainNode
    expect(level.gain.value).toBe(0.8)
    expect(into(level)).toEqual([fader.gain])
    // What is done meanwhile goes with it, in one telling.
    it_.setDeskValue('amount', 1.5)
    mock.currentTime = 2 + GATE_SEC + 0.001
    await settled()
    expect(told).toBe(1)
    expect(shown.score).toBe(it_.document.score)
    await settled()
    expect(thrown()).toEqual([[1, 2]])
    mock.currentTime = 3
    stand()
    await settled()
    // The audio thread has to have the graph as it is now before anything is heard of it.
    expect(thrown()).toHaveLength(1)
    mock.currentTime = 3.02
    await changes.whenChanged()
    expect(thrown()).toEqual([[1, 2], [0, 3.02]])
    // The next change goes through the same two.
    expect(routes).toHaveLength(1)
  })

  it('tells of another piece that was opened meanwhile as one', async () => {
    const { changes } = rig()
    const it_ = town()
    const kinds: string[] = []
    changes.follow(it_.document, () => Promise.resolve()).onChange((change) => kinds.push(change.kind))
    it_.setDesk(FIRST)
    it_.document.load(town().document.score)
    expect(kinds).toEqual([])
    await changes.whenChanged()
    expect(kinds).toEqual(['load'])
  })

  it('takes one change after the other where they come close', async () => {
    const { changes } = rig()
    const it_ = town()
    const seen: (string | null)[] = []
    let first = () => {}
    const shown = changes.follow(it_.document, () => (seen.length === 1 ? new Promise<void>((resolve) => (first = resolve)) : Promise.resolve()))
    shown.onChange(() => seen.push(mixDeskOf(shown.score).desk))
    it_.setDesk(FIRST)
    await new Promise((resolve) => setTimeout(resolve, 200))
    it_.setDesk(SECOND)
    await new Promise((resolve) => setTimeout(resolve, 200))
    expect(seen).toEqual([FIRST])
    first()
    await changes.whenChanged()
    expect(seen).toEqual([FIRST, SECOND])
  })

  it('is not waited for where the clock stands still, and not used where nothing plays', async () => {
    const { mock, changes, routes } = rig()
    const it_ = town()
    let told = 0
    changes.follow(it_.document, () => Promise.resolve()).onChange(() => told++)
    it_.setDesk(FIRST)
    await changes.whenChanged()
    expect(told).toBe(1)
    expect(routes.length).toBe(1)
    ;(mock as { state: string }).state = 'suspended'
    it_.setDesk(SECOND)
    expect(told).toBe(2)
  })

  it('opens again after a render that failed', async () => {
    const { changes, thrown } = rig()
    const it_ = town()
    changes.follow(it_.document, () => Promise.reject(new Error('no such device'))).onChange(() => {})
    it_.setDesk(FIRST)
    await changes.whenChanged().catch(() => {})
    expect(thrown().map(([value]) => value)).toEqual([1, 0])
  })
})

/** A stand-in for a desk's device: two gains, and a port that says when it runs. */
function strips(mock: MockAudioContext, context: AudioContext) {
  const made: { id: string; run: () => void; disposed: boolean; input: MockGainNode; output: MockGainNode }[] = []
  const list = new Map<string, DeviceDescriptor>()
  for (const id of desksHere()) {
    list.set(id, {
      id,
      name: id,
      params: {},
      create: async () => {
        let amount = 1
        const input = mock.createGain()
        const output = mock.createGain()
        input.connect(output)
        const port = new EventTarget() as unknown as MessagePort
        const record = {
          id,
          input,
          output,
          disposed: false,
          run: () => void (port as unknown as EventTarget).dispatchEvent(new MessageEvent('message', { data: { type: 'ready' } })),
        }
        made.push(record)
        return { id, input, output, node: { port }, params: { amount: {} }, getParam: () => amount, setParam: (_name: string, value: number) => void (amount = value), dispose: () => void (record.disposed = true) } as unknown as Device
      },
    } as unknown as DeviceDescriptor)
  }
  const registry = {
    get: (id: string) => list.get(id),
    register: (descriptor: DeviceDescriptor) => void list.set(descriptor.id, descriptor),
  } as unknown as DeviceRegistry
  const make = (id: string, params: Record<string, number> = { place: DESK_PLACE.channel, strip: 2 }) =>
    registry.get(id)!.create(context, { params }) as Promise<Device>
  return { made, registry, make }
}

const reaches = (from: unknown, to: unknown) => (from as MockGainNode).reaches(to as MockGainNode)

describe('a strip that is new', () => {
  it('lets the sound through as it came until it runs, and is heard from then on', async () => {
    const { mock, context, changes } = rig()
    const { made, registry, make } = strips(mock, context)
    changes.register(registry)
    const strip = await make(FIRST)
    const [{ input, run }] = made
    const wet = mock.gains.find((gain) => reaches(made[0].output, gain) && gain !== strip.output && gain !== made[0].output)!
    expect(wet.gain.value).toBe(0)
    expect(reaches(strip.input, strip.output)).toBe(true)
    expect(reaches(strip.input, input)).toBe(true)
    mock.currentTime = 5
    run()
    await settled()
    expect(wet.gain.events.map((event) => event.args)).toEqual([
      [0, expect.closeTo(5.06)],
      [1, expect.closeTo(5.06 + SEAM_CROSS_SEC)],
    ])
    strip.dispose()
    expect(made[0].disposed).toBe(true)
    expect(reaches(strip.input, strip.output)).toBe(false)
  })

  it('is made and runs before the gates close, and the graph takes it as it is asked for then', async () => {
    const { mock, context, changes, thrown } = rig()
    const { made, registry, make } = strips(mock, context)
    changes.register(registry)
    const it_ = town()
    const taken: Device[] = []
    const shown = changes.follow(it_.document, async () => {
      // As the renderer has it: each strip of the piece, by what it is set to.
      for (const { device } of allDevices(it_.document.score)) {
        if (isLaidDesk(device)) taken.push(await registry.get(device.deviceId)!.create(context, { params: { ...device.params } }))
      }
    })
    shown.onChange(() => {})
    it_.setDesk(FIRST)
    await settled()
    // One at a time, and nothing is closed while they start.
    expect([made.length, thrown().length]).toEqual([1, 0])
    it_.setDeskValue('amount', 1.75)
    for (let turn = 0; turn < 4; turn++) {
      made[made.length - 1].run()
      await settled()
    }
    await changes.whenChanged()
    const strip = made.length
    expect(strip).toBe(4)
    expect(taken.map((device) => device.id)).toEqual([FIRST, FIRST, FIRST, FIRST])
    // The strips themselves, with no seam round them, turned to where the piece has them by now.
    expect(taken.map((device) => device.input)).toEqual(expect.arrayContaining(made.map((one) => one.input as unknown)))
    expect(taken.every((device) => device.getParam('amount') === 1.75)).toBe(true)
    expect(made.some((one) => one.disposed)).toBe(false)
    expect((await make(FIRST)).input).not.toBe(made[4].input)
  })

  it('goes again where the piece was changed back before the graph took it', async () => {
    const { mock, context, changes } = rig()
    const { made, registry } = strips(mock, context)
    changes.register(registry)
    const it_ = town()
    changes.follow(it_.document, () => Promise.resolve()).onChange(() => {})
    it_.setDesk(FIRST)
    it_.undo()
    for (let turn = 0; turn < 4; turn++) {
      await settled()
      made[made.length - 1]?.run()
    }
    await changes.whenChanged()
    expect(made.every((one) => one.disposed)).toBe(true)
  })

  it('is made as it is for a render, from the same registry', async () => {
    const { mock, context, changes } = rig()
    const { registry } = strips(mock, context)
    changes.register(registry)
    changes.register(registry)
    const other = asAudioContext(createMockContext())
    const plain = await registry.get(FIRST)!.create(other, {})
    const gains = mock.gains.length
    expect((plain as unknown as { node: unknown }).node).toBeDefined()
    expect(mock.gains.length).toBe(gains)
    const render = { startRendering: () => {} } as unknown as BaseAudioContext
    expect(DeskChanges.of(render, { gain: null as never, targetLevel: 1, destinationNode: null as never, connectTo: () => {} })).toBeNull()
  })
})

