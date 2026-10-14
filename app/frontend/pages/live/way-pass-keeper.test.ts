import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES, type FactorySample } from '@/audio/factory-sounds'

import { strokesGivenWay, wayAudioIds, waysOffered } from './stroke-ways'
import { createSampleRegion, type SampleRegion } from './timeline-model'
import { WayPassKeeper } from './way-pass-keeper'

const SEED = 7

function laid(sample: FactorySample, id = 'a'): SampleRegion {
  return { ...createSampleRegion({ sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, sourceDurationSec: sample.sound.durationSec }), id }
}
const listedOn = (stroke: SampleRegion): string[] => waysOffered(stroke, { seed: SEED }).families.flatMap((family) => family.ways.map((way) => way.id))
// A sound with a few ways to list, and the first two of them.
const phrase = FACTORY_SAMPLES.find((each) => listedOn(laid(each)).length >= 3)!
const [first, second] = listedOn(laid(phrase))
const given = (stroke: SampleRegion, way: string) => strokesGivenWay([stroke], [stroke.id], { way }, { seed: SEED }).given[0]
/** The passes a stroke names that are audio of their own: not its sound. */
const passesOf = (stroke: SampleRegion) => [...new Set(wayAudioIds(stroke)!)].filter((id) => id !== stroke.sampleId)

const plain = laid(phrase)
const one = given(plain, first)
const other = given(plain, second)

/** A keeper over a piece whose strokes the test sets, with what it forgot. */
function keeping(strokes: SampleRegion[] = [plain]) {
  const piece = { strokes }
  const forgot: number[] = []
  const keeper = new WayPassKeeper({ strokes: () => piece.strokes, forget: (id) => forgot.push(id) })
  return { piece, forgot, keeper }
}
/** A load that ends when it is told to. */
function load() {
  let end!: (ok: boolean) => void
  const promise = new Promise<null>((resolve, reject) => {
    end = (ok) => (ok ? resolve(null) : reject(new Error('no audio')))
  })
  return { promise, end }
}
const turn = () => new Promise<void>((resolve) => setTimeout(resolve, 0))

describe('the passes of ways a page keeps', () => {
  it('names two different sets of passes for two ways of one stroke', () => {
    expect(passesOf(one).length).toBeGreaterThan(0)
    expect(passesOf(other).length).toBeGreaterThan(0)
    expect(passesOf(one).some((id) => !passesOf(other).includes(id))).toBe(true)
  })

  it('keeps a pass a stroke names, also across a look, and lets it go once when no stroke names it', () => {
    const { piece, forgot, keeper } = keeping([one])
    for (const id of passesOf(one)) keeper.hold(id)
    keeper.letGo()
    expect(forgot).toEqual([])
    // An undo: the stroke has no way, and each of its passes is let go once.
    piece.strokes = [plain]
    keeper.letGo()
    expect(forgot.sort()).toEqual(passesOf(one).sort())
    keeper.letGo()
    expect(forgot).toHaveLength(passesOf(one).length)
    // A redo holds them again, and they are kept.
    piece.strokes = [one]
    for (const id of passesOf(one)) keeper.hold(id)
    keeper.letGo()
    expect(forgot).toHaveLength(passesOf(one).length)
  })

  it('keeps the passes a press is making while another press ends or the piece changes, and lets them go when the press ends without the stroke taking them', () => {
    const { piece, forgot, keeper } = keeping()
    const done = keeper.making([one])
    for (const id of passesOf(one)) keeper.hold(id)
    // Another press ends meanwhile, and the piece's audio changes: neither lets these go.
    keeper.making([other])()
    keeper.letGo()
    expect(forgot).toEqual([])
    // The press ends and the stroke did not take the way (a failed render, a newer press, a stroke changed meanwhile).
    done()
    expect(forgot.sort()).toEqual(passesOf(one).sort())
    // Where the stroke took it, nothing goes.
    const again = keeper.making([other])
    for (const id of passesOf(other)) keeper.hold(id)
    piece.strokes = [other]
    again()
    expect(forgot.sort()).toEqual(passesOf(one).sort())
  })

  it('does not let go of a pass whose load is on its way, and looks again when the load ends', async () => {
    const { piece, forgot, keeper } = keeping([one])
    const [id] = passesOf(one)
    const bringing = load()
    keeper.hold(id, bringing.promise)
    // An undo while the pass is still loading: letting go now would do nothing, and the audio would arrive after.
    piece.strokes = [plain]
    keeper.letGo()
    expect(forgot).toEqual([])
    bringing.end(true)
    await turn()
    expect(forgot).toEqual([id])
  })

  it('looks again when a load fails, and keeps a pass that a stroke names by then', async () => {
    const { piece, forgot, keeper } = keeping()
    const ids = passesOf(one)
    const loads = ids.map(() => load())
    // A press whose first pass fails while the others still load: the press ends at once.
    const done = keeper.making([one])
    ids.forEach((id, at) => keeper.hold(id, loads[at].promise))
    loads[0].end(false)
    await turn()
    done()
    expect(forgot).toEqual([ids[0]])
    // The others land later and are let go then, each once.
    for (const each of loads.slice(1)) each.end(true)
    await turn()
    expect(forgot.sort()).toEqual([...ids].sort())

    // Two loads of one pass: it is held until both have ended, and kept where a stroke names it by then.
    const [a, b] = [load(), load()]
    keeper.hold(ids[0], a.promise)
    keeper.hold(ids[0], b.promise)
    a.end(true)
    await turn()
    expect(forgot).toHaveLength(ids.length)
    piece.strokes = [one]
    b.end(true)
    await turn()
    expect(forgot).toHaveLength(ids.length)
  })
})
