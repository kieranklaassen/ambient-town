import { describe, expect, it } from 'vitest'

import {
  DESKS,
  MASTER_OWNER,
  allDevices,
  deskDeviceId,
  parseScore,
  validateScore,
  type Operation,
  type Score,
  type ScoreDevice,
} from '@kieranklaassen/live-mix'

import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'

import { INPUT_TRACK, MASTER_REVERB, SYNTH_TRACK, addedEffectIndex, brushTrackName, channelGroupName, chainOps, masterChainPinned } from '@/audio/arrangement-score'
import {
  DESK_META,
  compareOps,
  deskOps,
  deskParams,
  deskSeats,
  deskWord,
  deskLine,
  deskName,
  desksHere,
  isLaidDesk,
  laidDesk,
  lastDeskOf,
  mixDeskOf,
  putBackOps,
} from '@/audio/desks'

import { Arrangement, type StationEditHow } from './arrangement'
import { channelChoice } from './channel-merge'
import { renumberSounds } from './saved-sessions'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const RAIN = 7
const PIANO = 8
const WIND = 9
const IRON = 'iron-desk'
const VALVE = 'valve-desk'

function stroke(sampleId: number, id: string, startSec = 2): SampleRegion {
  return {
    ...createSampleRegion({ sampleId, name: `Sound ${sampleId}`, url: `/${sampleId}.wav`, startSec, sourceDurationSec: 10 }),
    id,
    durationSec: 4,
  }
}

/** Every strip and sum that is laid, by what it is on. */
function laid(score: Score): Record<string, string> {
  return Object.fromEntries(
    allDevices(score).flatMap(({ owner, device }) => (isLaidDesk(device) ? [[owner, device.deviceId]] : [])),
  )
}

const strip = (score: Score, owner: string): ScoreDevice => {
  const found = laidDesk(score, owner)
  if (!found) throw new Error(`no strip on ${owner}`)
  return found
}
const inserts = (score: Score, owner: string): string[] =>
  allDevices(score).flatMap((at) => (at.owner === owner && at.slot === 'insert' ? [at.device.id] : []))

function town(...sounds: number[]): Arrangement {
  const arrangement = new Arrangement()
  for (const [index, sampleId] of sounds.entries()) {
    arrangement.commit([...arrangement.strokes, stroke(sampleId, `s${sampleId}`, index)], 'Paint')
  }
  return arrangement
}

const rain = brushTrackName(RAIN)
const piano = brushTrackName(PIANO)
const wind = brushTrackName(WIND)

describe('the desks this build has', () => {
  it('are those of the engine\'s list it can play, in the engine\'s order', () => {
    const here = desksHere()
    expect(here.length).toBeGreaterThan(0)
    expect(here).toEqual(DESKS.filter((desk) => STOCK_WASM_DEVICES.some((device) => device.id === desk)))
  })

  it('leave out a desk the engine only has the name of, and take it in once it is there', () => {
    const of = (ids: readonly string[]) => ids.map((id) => ({ id, name: id, params: {} }))
    expect(desksHere(of([]))).toEqual([])
    expect(desksHere(of(['glue-desk', IRON, 'tape-delay']))).toEqual([IRON, 'glue-desk'])
    expect(desksHere(of(DESKS))).toEqual(DESKS)
  })

  it('each have a word and a line of their own, all seven, here or not', () => {
    expect(new Set(DESKS.map(deskWord)).size).toBe(7)
    for (const desk of DESKS) {
      expect(deskWord(desk)).toMatch(/^[A-Z][a-z]+$/)
      expect(deskLine(desk).length).toBeGreaterThan(30)
      expect(deskName(desk, [])).toMatch(/^[A-Z][a-z]+ (Desk|Mixer)$/)
    }
    expect(deskWord('some-desk')).toBe('')
  })

  it('take the hiss from none to all, whatever numbers a desk counts it in', () => {
    for (const desk of desksHere()) {
      const spec = STOCK_WASM_DEVICES.find((device) => device.id === desk)!.params.hiss
      expect(deskParams(desk, { hiss: 0 }).hiss).toBe(spec.min)
      expect(deskParams(desk, { hiss: 1 }).hiss).toBe(spec.max)
      expect(spec.default).toBe(spec.min)
    }
  })
})

describe('a mix on a desk', () => {
  it('has a strip on every channel a person sees and the sum first on the master', () => {
    const arrangement = town(RAIN, PIANO)
    expect(arrangement.snapshot.desk).toEqual({ desk: null, here: true, amount: 1, hiss: 0, off: [], strips: 0 })
    expect(arrangement.setDesk(IRON)).toBe(true)

    const { score } = arrangement
    expect(laid(score)).toEqual({ [SYNTH_TRACK]: IRON, [INPUT_TRACK]: IRON, [rain]: IRON, [piano]: IRON, [MASTER_OWNER]: IRON })
    expect(score.master.inserts[0].id).toBe(deskDeviceId(MASTER_OWNER))
    expect(inserts(score, rain).at(-1)).toBe(deskDeviceId(rain))
    expect(validateScore(score)).toEqual([])
    // The bus all painted sound runs through is no channel of the mix.
    expect(score.groups.flatMap((group) => group.strip.inserts)).toEqual([])
    const numbers = deskSeats(score).slice(0, -1).map((seat) => seat.laid?.params.strip)
    expect(new Set(numbers).size).toBe(4)
    expect(arrangement.snapshot.desk).toMatchObject({ desk: IRON, here: true, off: [], strips: 4, last: null })
  })

  it('is one step to undo, and leaves nothing behind', () => {
    const arrangement = town(RAIN)
    const before = arrangement.score
    arrangement.setDesk(IRON)
    arrangement.setDesk(VALVE)
    expect(arrangement.undo()).toBe(true)
    expect(arrangement.snapshot.desk.desk).toBe(IRON)
    arrangement.undo()
    expect(arrangement.score).toEqual(before)
  })

  it('stays as it is when the desk it is on is asked for, and refuses one that is none', () => {
    const arrangement = town(RAIN)
    expect(arrangement.setDesk(null)).toBe(false)
    arrangement.setDesk(IRON)
    const steps = arrangement.undoSteps.length
    expect(arrangement.setDesk(IRON)).toBe(false)
    expect(arrangement.undoSteps).toHaveLength(steps)
  })

  it('gives a new channel its strip in the step that brings it, and takes it along when it goes', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    arrangement.setDeskValue('amount', 1.5)
    const steps = arrangement.undoSteps.length
    arrangement.commit([...arrangement.strokes, stroke(PIANO, 'p')], 'Paint')
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    expect(strip(arrangement.score, piano).params.amount).toBe(1.5)
    arrangement.undo()
    expect(laid(arrangement.score)[piano]).toBeUndefined()
    arrangement.redo()
    expect(laid(arrangement.score)[piano]).toBe(IRON)

    arrangement.commit(arrangement.strokes.filter((one) => one.sampleId !== PIANO), 'Erase')
    expect(laid(arrangement.score)[piano]).toBeUndefined()
    expect(arrangement.snapshot.desk).toMatchObject({ desk: IRON, off: [] })
    arrangement.undo()
    expect(laid(arrangement.score)[piano]).toBe(IRON)
  })

  it('leaves a mix that is on none alone', () => {
    const arrangement = town(RAIN, PIANO, WIND)
    arrangement.mergeChannel(PIANO, RAIN)
    expect(laid(arrangement.score)).toEqual({})
  })

  it('has one strip for channels that are merged, as the channel they went into had it', () => {
    const arrangement = town(RAIN, PIANO)
    arrangement.setDesk(IRON)
    arrangement.document.apply({ type: 'device.setParams', device: deskDeviceId(rain), params: { low: 4 } })
    arrangement.document.apply({ type: 'device.setParams', device: deskDeviceId(piano), params: { low: -9 } })
    arrangement.document.endGesture()
    const number = strip(arrangement.score, rain).params.strip
    // The strips are no chains to choose between.
    expect(channelChoice(arrangement.score, PIANO, RAIN)?.ask).toBe(false)

    const steps = arrangement.undoSteps.length
    arrangement.mergeChannel(PIANO, RAIN)
    const bus = channelGroupName(RAIN)
    expect(laid(arrangement.score)).toEqual({ [SYNTH_TRACK]: IRON, [INPUT_TRACK]: IRON, [bus]: IRON, [MASTER_OWNER]: IRON })
    expect(strip(arrangement.score, bus).params).toMatchObject({ low: 4, place: 1, strip: number })
    expect(arrangement.undoSteps).toHaveLength(steps + 1)

    arrangement.splitChannel(PIANO)
    expect(laid(arrangement.score)).toMatchObject({ [rain]: IRON, [piano]: IRON })
    // Each sounds as it did: with what the channel they came out of had, and a number of its own.
    expect(strip(arrangement.score, piano).params).toMatchObject({ low: 4, place: 0 })
    expect(strip(arrangement.score, rain).params.strip).not.toBe(strip(arrangement.score, piano).params.strip)
    arrangement.undo()
    arrangement.undo()
    expect(strip(arrangement.score, piano).params).toMatchObject({ low: -9, place: 0 })
  })

  it('carries a lane drawn on a strip to the channel its sound is merged into', () => {
    const arrangement = town(RAIN, PIANO)
    arrangement.setDesk(IRON)
    arrangement.document.apply({
      type: 'lane.add',
      lane: { id: 'swell', target: { kind: 'device', device: deskDeviceId(rain), param: 'gain' }, breakpoints: [{ timeSec: 0, value: 3 }] },
    } as Operation)
    arrangement.document.endGesture()
    arrangement.mergeChannel(PIANO, RAIN)
    expect(arrangement.score.lanes.find((lane) => lane.id === 'swell')?.target).toMatchObject({ device: deskDeviceId(channelGroupName(RAIN)) })
    expect(validateScore(arrangement.score)).toEqual([])
  })
})

describe('a channel off the desk', () => {
  it('stays off as others come and the desk changes, until it is put back', () => {
    const arrangement = town(RAIN, PIANO)
    arrangement.setDesk(IRON)
    expect(arrangement.takeOffDesk(rain)).toBe(true)
    expect(arrangement.takeOffDesk(rain)).toBe(false)
    expect(arrangement.snapshot.desk).toMatchObject({ desk: IRON, off: [rain] })

    arrangement.commit([...arrangement.strokes, stroke(WIND, 'w')], 'Paint')
    arrangement.setDesk(VALVE)
    expect(laid(arrangement.score)).toMatchObject({ [piano]: VALVE, [wind]: VALVE })
    expect(arrangement.snapshot.desk.off).toEqual([rain])

    arrangement.setDeskValue('amount', 0.5)
    expect(arrangement.putBackOnDesk()).toBe(true)
    expect(strip(arrangement.score, rain)).toMatchObject({ deviceId: VALVE, params: { amount: 0.5 } })
    expect(arrangement.putBackOnDesk()).toBe(false)
  })

  it('can be the master\'s sum, with the mix still on its desk', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    arrangement.takeOffDesk(MASTER_OWNER)
    expect(arrangement.snapshot.desk).toMatchObject({ desk: IRON, off: [MASTER_OWNER] })
    arrangement.putBackOnDesk([MASTER_OWNER])
    expect(arrangement.score.master.inserts[0].id).toBe(deskDeviceId(MASTER_OWNER))
    expect(arrangement.snapshot.desk.off).toEqual([])
  })

  it('keeps off a channel that comes out of it, and a bypassed strip bypassed', () => {
    const arrangement = town(RAIN, PIANO)
    arrangement.setDesk(IRON)
    arrangement.takeOffDesk(rain)
    arrangement.mergeChannel(PIANO, RAIN)
    expect(arrangement.snapshot.desk.off).toEqual([channelGroupName(RAIN)])

    const other = town(RAIN)
    other.setDesk(IRON)
    other.document.apply({ type: 'device.bypass', device: deskDeviceId(rain), bypass: true })
    other.setDesk(VALVE)
    expect(strip(other.score, rain)).toMatchObject({ deviceId: VALVE, bypass: true })
  })
})

describe('how much of the desk', () => {
  it('is one value for every strip and the sum, held to its range, and one step while it is turned', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    const steps = arrangement.undoSteps.length
    for (const amount of [1.1, 1.4, 7]) arrangement.setDeskValue('amount', amount)
    expect(arrangement.snapshot.desk.amount).toBe(2)
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    for (const owner of [SYNTH_TRACK, rain, MASTER_OWNER]) expect(strip(arrangement.score, owner).params.amount).toBe(2)
    arrangement.setDeskValue('hiss', 0.25)
    expect(arrangement.undoSteps).toHaveLength(steps + 2)
    expect(arrangement.snapshot.desk.hiss).toBeCloseTo(0.25)
    arrangement.undo()
    arrangement.undo()
    expect(arrangement.snapshot.desk).toMatchObject({ amount: 1, hiss: 0 })
  })

  it('goes along to the next desk, in the numbers that one has', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON, { amount: 0.6, hiss: 0.5 })
    for (const desk of desksHere()) {
      arrangement.setDesk(desk)
      expect(arrangement.snapshot.desk.desk).toBe(desk)
      expect(arrangement.snapshot.desk.amount).toBe(0.6)
      expect(arrangement.snapshot.desk.hiss).toBeCloseTo(0.5)
    }
  })
})

describe('two desks held against each other', () => {
  it('change places with everything that was set on them by hand', () => {
    const arrangement = town(RAIN, PIANO)
    arrangement.setDesk(IRON)
    arrangement.document.apply({ type: 'device.setParams', device: deskDeviceId(rain), params: { low: 6 } })
    arrangement.document.endGesture()
    arrangement.takeOffDesk(piano)
    const iron = arrangement.score.tracks
    arrangement.setDesk(VALVE)
    arrangement.putBackOnDesk()
    expect(arrangement.snapshot.desk.last).toBe(IRON)

    expect(arrangement.compareDesk()).toBe(true)
    expect(arrangement.score.tracks).toEqual(iron)
    expect(arrangement.snapshot.desk).toMatchObject({ desk: IRON, off: [piano], last: VALVE })
    arrangement.compareDesk()
    expect(arrangement.snapshot.desk).toMatchObject({ desk: VALVE, off: [], last: IRON })
  })

  it('are one step however often they are pressed, and none back where they began', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    arrangement.setDesk(VALVE)
    const steps = arrangement.undoSteps.length
    arrangement.compareDesk()
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    arrangement.compareDesk()
    expect(arrangement.undoSteps).toHaveLength(steps)
    for (let press = 0; press < 5; press += 1) arrangement.compareDesk()
    expect(arrangement.snapshot.desk.desk).toBe(IRON)
    expect(arrangement.undoSteps).toHaveLength(steps + 1)
    arrangement.undo()
    expect(arrangement.snapshot.desk.desk).toBe(VALVE)
  })

  it('holds a desk against none, and puts a channel that has come since on it', () => {
    const arrangement = town(RAIN)
    expect(arrangement.compareDesk()).toBe(false)
    arrangement.setDesk(IRON, { amount: 1.7 })
    arrangement.compareDesk()
    expect(laid(arrangement.score)).toEqual({})
    expect(arrangement.snapshot.desk.last).toBe(IRON)
    arrangement.commit([...arrangement.strokes, stroke(PIANO, 'p')], 'Paint')
    expect(laid(arrangement.score)).toEqual({})
    arrangement.compareDesk()
    expect(strip(arrangement.score, piano).params.amount).toBe(1.7)
  })

  it('does nothing for a desk this build cannot play, or a note of it in another shape', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    arrangement.setDesk(null)
    expect(compareOps(arrangement.score, [])).toEqual([])
    for (const kept of ['iron-desk', { last: 3 }, { last: { desk: 4 } }, []] as never[]) {
      arrangement.document.apply({ type: 'score.setMeta', patch: { [DESK_META]: kept } })
      expect(lastDeskOf(arrangement.score)).toBeNull()
      expect(arrangement.compareDesk()).toBe(false)
    }
  })
})

describe('what else edits a chain', () => {
  it('puts an effect in front of a channel\'s strip and leaves the strip and the sum under a chain', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    const at = addedEffectIndex(arrangement.score, rain)
    expect(at).toBe(inserts(arrangement.score, rain).length - 1)
    const effects = [{ deviceId: 'tape' }, { deviceId: 'ambient-eq' }]
    const load = (owner: string, pinned: number) =>
      arrangement.document.apply({ type: 'batch', ops: chainOps(arrangement.score, owner, { effects }, pinned) })
    load(rain, 1)
    load(rain, 1)
    expect(inserts(arrangement.score, rain).at(-1)).toBe(deskDeviceId(rain))
    expect(inserts(arrangement.score, rain)).toHaveLength(4)
    expect(masterChainPinned(arrangement.score)).toBe(2)
    load(MASTER_OWNER, masterChainPinned(arrangement.score))
    expect(inserts(arrangement.score, MASTER_OWNER).slice(0, 2)).toEqual([deskDeviceId(MASTER_OWNER), MASTER_REVERB])
    expect(arrangement.snapshot.desk).toMatchObject({ desk: IRON, off: [] })
  })

  it('keeps the sum first through a start, a plain start and a start again', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    for (let draw = 0; draw < 12; draw += 1) {
      if (draw % 4 === 3) arrangement.plainStart()
      else arrangement.anotherStart()
      expect(arrangement.score.master.inserts[0].id).toBe(deskDeviceId(MASTER_OWNER))
      expect(validateScore(arrangement.score)).toEqual([])
    }
  })

  it('merges a chain in front of the strip of the bus it goes to', () => {
    const arrangement = town(RAIN, PIANO, WIND)
    arrangement.setDesk(IRON)
    arrangement.mergeChannel(PIANO, RAIN)
    arrangement.document.apply({
      type: 'device.add',
      owner: wind,
      index: addedEffectIndex(arrangement.score, wind),
      device: { id: 'tape-1', deviceId: 'tape', params: {}, bypass: false },
    })
    arrangement.document.endGesture()
    arrangement.mergeChannel(WIND, RAIN)
    const chain = inserts(arrangement.score, channelGroupName(RAIN))
    expect(chain).toHaveLength(2)
    expect(chain[1]).toBe(deskDeviceId(channelGroupName(RAIN)))
  })
})

describe('a piece on a desk that is opened again', () => {
  it('is as it was, its other desk included', () => {
    const arrangement = town(RAIN, PIANO)
    arrangement.setDesk(IRON)
    arrangement.setDesk(VALVE, { hiss: 0.5 })
    arrangement.takeOffDesk(rain)
    const opened = new Arrangement(parseScore(arrangement.serialize()))
    expect(opened.snapshot.desk).toEqual(arrangement.snapshot.desk)
    expect(opened.score.tracks).toEqual(arrangement.score.tracks)
    expect(opened.document.canUndo).toBe(false)
  })

  it('keeps its strips when its sounds are given other numbers', () => {
    const arrangement = town(RAIN, PIANO)
    arrangement.setDesk(IRON)
    const ids = new Map([[RAIN, 107], [PIANO, 108]])
    const opened = new Arrangement(parseScore(JSON.stringify(renumberSounds(JSON.parse(arrangement.serialize()), ids))))
    expect(laid(opened.score)).toMatchObject({ [brushTrackName(107)]: IRON, [brushTrackName(108)]: IRON })
    expect(opened.snapshot.desk.off).toEqual([])
  })

  it('gives strips back the names a build from before the desks left behind', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    // Such a build gives the sound its new number everywhere but in the name of the strip.
    const text = JSON.stringify(renumberSounds(JSON.parse(arrangement.serialize()), new Map([[RAIN, 107]]))).replaceAll(
      deskDeviceId(brushTrackName(107)),
      deskDeviceId(rain),
    )
    const opened = new Arrangement(parseScore(text))
    expect(laidDesk(opened.score, brushTrackName(107))?.deviceId).toBe(IRON)
    expect(opened.snapshot.desk.off).toEqual([])
  })

  it('says of a channel painted where the desks are not known that it is off the desk', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    const score = JSON.parse(arrangement.serialize()) as Score
    const other = JSON.parse(town(RAIN, PIANO).serialize()) as Score
    const opened = new Arrangement(
      parseScore(
        JSON.stringify({
          ...score,
          sources: other.sources,
          lanes: other.lanes,
          tracks: [...score.tracks, ...other.tracks.filter((track) => track.id === piano)],
        }),
      ),
    )
    expect(opened.snapshot.desk).toMatchObject({ desk: IRON, off: [piano] })
    opened.putBackOnDesk()
    expect(opened.snapshot.desk.off).toEqual([])
  })

  it('stays on a desk this build does not have, which can be left and not come back to', () => {
    const arrangement = town(RAIN)
    arrangement.setDesk(IRON)
    const { score } = arrangement
    // As a build without it reads the same piece.
    expect(mixDeskOf(score, [])).toMatchObject({ desk: IRON, here: false, off: [] })
    expect(putBackOps(score, undefined, [])).toEqual([])
    const lifted = deskOps(score, null, {}, [])
    expect(lifted.filter((op) => op.type === 'device.remove')).toHaveLength(4)
  })
})

describe('on two stations', () => {
  const how: StationEditHow = { history: true, gesture: null, label: 'Paint', beats: null, by: 'person', behind: false }

  it('lays the strip of a channel a remote paints where the piece is, in the remote\'s step', () => {
    const main = town(RAIN)
    main.setDesk(IRON)
    const remote = new Arrangement(parseScore(main.serialize()))
    const sent: Operation[] = []
    remote.follow({ canUndo: false, canRedo: false, undo() {}, redo() {}, edited: ({ op, history }) => void sent.push(...(history ? [op] : (main.applyFrom('phone', op, { ...how, history: false }), []))) })
    remote.commit([...remote.strokes, stroke(PIANO, 'p')], 'Paint')
    // The remote leaves the strip to the main station.
    expect(laid(remote.score)[piano]).toBeUndefined()
    const steps = main.undoSteps.length
    for (const op of sent) main.applyFrom('phone', op, how)
    expect(laid(main.score)[piano]).toBe(IRON)
    expect(main.undoSteps).toHaveLength(steps + 1)
    main.undo()
    expect(laid(main.score)[piano]).toBeUndefined()
    expect(main.strokes).toHaveLength(1)
  })

  it('has every strip on one desk after two stations changed the desk at once', () => {
    const main = town(RAIN, PIANO)
    main.setDesk(IRON)
    // A remote that had not seen the change puts one strip on another desk.
    main.applyFrom('phone', { type: 'device.replace', id: deskDeviceId(piano), device: { id: deskDeviceId(piano), deviceId: VALVE, params: { place: 0, strip: 4 }, bypass: false } }, { ...how, behind: true })
    expect(new Set(Object.values(laid(main.score)))).toEqual(new Set([IRON]))
  })
})
