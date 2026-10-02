// @vitest-environment jsdom
//
// The piece the app opens on is drawn before the plug-in host has answered.
// Once it has, that piece can still move to a hosted reverb: only while it is
// the piece that was drawn, with nothing done to it, and only for a moment.

import { cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it } from 'vitest'

import {
  PLUGIN_SPACE,
  isUntouchedStart,
  startedScore,
  type PieceStart,
  type StartPlugin,
} from '@/audio/piece-start'
import { setStartChance } from '@/audio/start-chance'

import { Arrangement } from './arrangement'
import { OPENING_WAIT_MS, useOpeningStart } from './use-opening-start'

afterEach(() => {
  cleanup()
  setStartChance(null)
})

const HALL: PieceStart = { space: 'hall', size: 0.8, key: { root: 4, scale: 'minor' }, seed: 4821 }
const ROOM: StartPlugin = { id: 'VST3-ValhallaRoom-1', name: 'ValhallaRoom', mixParam: 'p3' }

/** The draw lands on a hosted reverb: under the one-in-four. */
const WON = () => 0.1
/** The draw stays where it is. */
const LOST = () => 0.9

interface Props {
  hostListIn: boolean
  startPlugins: readonly StartPlugin[]
}

/** The app open on a piece drawn on a Hall, the host not heard from yet. */
function opened(options: { drawnAtOpen?: boolean; arrangement?: Arrangement } = {}) {
  const arrangement = options.arrangement ?? new Arrangement(startedScore(HALL))
  const clock = { ms: 1000 }
  const now = () => clock.ms
  const view = renderHook(
    (props: Props) =>
      useOpeningStart({ arrangement, drawnAtOpen: options.drawnAtOpen ?? true, now, ...props }),
    { initialProps: { hostListIn: false, startPlugins: [] } as Props },
  )
  return { arrangement, clock, host: (props: Props) => view.rerender(props) }
}

const hosted = (arrangement: Arrangement) => arrangement.snapshot.start?.plugin?.name ?? null

describe('the opening piece and a hosted reverb', () => {
  it('moves to a hosted reverb when the host answers and the draw lands there: no undo step', () => {
    setStartChance(WON)
    const { arrangement, host } = opened()
    expect(hosted(arrangement)).toBeNull()

    host({ hostListIn: true, startPlugins: [ROOM] })
    expect(arrangement.snapshot.start).toEqual({ ...HALL, space: PLUGIN_SPACE, plugin: ROOM })
    expect(arrangement.snapshot.canUndo).toBe(false)
    expect(isUntouchedStart(arrangement.score)).toBe(true)
  })

  it('stays where it is three times in four, also when more reverbs turn up later', () => {
    setStartChance(LOST)
    const { arrangement, host } = opened()
    host({ hostListIn: true, startPlugins: [] })
    host({ hostListIn: true, startPlugins: [ROOM] })
    expect(arrangement.snapshot.start).toEqual(HALL)
  })

  it('draws once: the chance is not taken again each time the list changes', () => {
    const rolls = [0.9, 0.1, 0.1, 0.1]
    setStartChance(() => rolls.shift() ?? 0.1)
    const { arrangement, host } = opened()
    host({ hostListIn: true, startPlugins: [] })
    host({ hostListIn: true, startPlugins: [ROOM] })
    host({ hostListIn: true, startPlugins: [ROOM, { ...ROOM, id: 'VST3-ValhallaPlate-1', name: 'ValhallaPlate' }] })
    expect(arrangement.snapshot.start).toEqual(HALL)
  })

  it('leaves a kept piece alone, and any piece where chance is taken away', () => {
    setStartChance(WON)
    const kept = opened({ drawnAtOpen: false })
    kept.host({ hostListIn: true, startPlugins: [ROOM] })
    expect(kept.arrangement.snapshot.start).toEqual(HALL)

    setStartChance(null)
    const plain = opened()
    plain.host({ hostListIn: true, startPlugins: [ROOM] })
    expect(plain.arrangement.snapshot.start).toEqual(HALL)
  })

  it('waits for a reverb the app is still looking at: the first visit lands on one too', () => {
    setStartChance(WON)
    const { arrangement, clock, host } = opened()
    // The host has answered; the Mix of its reverbs is not known yet.
    host({ hostListIn: true, startPlugins: [] })
    expect(arrangement.snapshot.start).toEqual(HALL)

    clock.ms += 1200
    host({ hostListIn: true, startPlugins: [ROOM] })
    expect(hosted(arrangement)).toBe('ValhallaRoom')
    expect(arrangement.snapshot.canUndo).toBe(false)
  })

  it('does not wait long: a reverb found after a while changes nothing', () => {
    setStartChance(WON)
    const { arrangement, clock, host } = opened()
    host({ hostListIn: true, startPlugins: [] })
    clock.ms += OPENING_WAIT_MS + 1
    host({ hostListIn: true, startPlugins: [ROOM] })
    expect(arrangement.snapshot.start).toEqual(HALL)
    // And it has given up for good.
    clock.ms = 1000
    host({ hostListIn: true, startPlugins: [ROOM, { ...ROOM, id: 'VST3-ValhallaPlate-1', name: 'ValhallaPlate' }] })
    expect(arrangement.snapshot.start).toEqual(HALL)
  })

  it('keeps the start someone drew with Another while the host was still connecting', () => {
    setStartChance(WON)
    const { arrangement, host } = opened()
    const chosen = arrangement.anotherStart({ random: () => 0.4 })
    // An empty piece on another start is still exactly a start.
    expect(isUntouchedStart(arrangement.score)).toBe(true)
    const before = arrangement.serialize()

    host({ hostListIn: true, startPlugins: [ROOM] })
    expect(arrangement.snapshot.start).toEqual(chosen)
    expect(arrangement.serialize()).toBe(before)

    // Undo still goes back to the piece as it opened.
    arrangement.undo()
    expect(arrangement.snapshot.start).toEqual(HALL)
  })

  it('keeps the opening start someone went back to with undo', () => {
    setStartChance(WON)
    const { arrangement, host } = opened()
    arrangement.anotherStart({ random: () => 0.4 })
    arrangement.undo()
    expect(arrangement.snapshot.start).toEqual(HALL)

    host({ hostListIn: true, startPlugins: [ROOM] })
    expect(arrangement.snapshot.start).toEqual(HALL)
    // Redo still lands on what was drawn.
    expect(arrangement.redo()).toBe(true)
    expect(hosted(arrangement)).toBeNull()
  })

  it('keeps a start someone drew while the app was still looking at its reverbs', () => {
    setStartChance(WON)
    const { arrangement, host } = opened()
    host({ hostListIn: true, startPlugins: [] })
    const chosen = arrangement.anotherStart({ random: () => 0.4 })
    host({ hostListIn: true, startPlugins: [ROOM] })
    expect(arrangement.snapshot.start).toEqual(chosen)
  })

  it('leaves a new piece made in the meantime as it was drawn', () => {
    setStartChance(WON)
    const { arrangement, host } = opened()
    const next: PieceStart = { space: 'wash', size: 0.2, key: { root: 9, scale: 'minor' }, seed: 77 }
    arrangement.replace(startedScore(next))

    host({ hostListIn: true, startPlugins: [ROOM] })
    expect(arrangement.snapshot.start).toEqual(next)
  })
})

describe('a redraw in the arrangement', () => {
  it('is refused once the piece has a step to undo or redo, and once it is touched', () => {
    const plugin: PieceStart = { ...HALL, space: PLUGIN_SPACE, plugin: ROOM }

    const stepped = new Arrangement(startedScore(HALL))
    const chosen = stepped.anotherStart({ random: () => 0.4 })
    expect(stepped.redrawStart(plugin)).toBe(false)
    expect(stepped.snapshot.start).toEqual(chosen)
    stepped.undo()
    expect(stepped.redrawStart(plugin)).toBe(false)
    expect(stepped.snapshot.start).toEqual(HALL)

    const plain = new Arrangement()
    expect(plain.redrawStart(plugin)).toBe(false)
    expect(plain.snapshot.start).toBeNull()

    const fresh = new Arrangement(startedScore(HALL))
    expect(fresh.redrawStart(plugin)).toBe(true)
    expect(fresh.snapshot.start).toEqual(plugin)
  })
})
