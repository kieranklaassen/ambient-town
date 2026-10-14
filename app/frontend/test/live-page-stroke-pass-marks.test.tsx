// @vitest-environment jsdom
//
// The whole page and a stroke's passes: the page counts the different passes
// of every stroke, says which one sounds on the pass the stroke's lane is on,
// and hands that to the field. Read here off the page itself: what a stroke
// on the field shows is what `list_strokes` tells an agent, on every pass,
// for a sound on the piece's passes and for one on a lane of its own.
//
// The rules are in pages/live/stroke-pass-marks.test.ts, and what the field draws
// of a stroke handed its passes in stroke-pass-marks-field.test.tsx.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { chordMoves } from '@kieranklaassen/live-mix/dsp'
import { act, cleanup, render, waitFor } from '@testing-library/react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { FACTORY_SAMPLES, variantNotes, variantOnChord } from '@/audio/factory-sounds'
import { Arrangement } from '@/pages/live/arrangement'
import { storeArrangement } from '@/pages/live/arrangement-storage'
import Live from '@/pages/live/index'
import { ROW_PX } from '@/pages/live/timeline-model'
import { testStroke } from '@/station/piece-testing'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/take-recorder-processor?worker&url', () => ({ default: '/take-recorder-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))
vi.mock('@inertiajs/react', () => import('../../../standalone/inertia-stub'))

/** What the page reads of its surroundings that jsdom does not have. */
class NothingToObserve {
  observe() {}
  unobserve() {}
  disconnect() {}
}

/** An answer of one of the agent's tools, read as it comes. */
type Row = Record<string, any>

const until = (holds: () => void, timeout = 4000) => waitFor(holds, { timeout, interval: 20 })

/** Two sounds of the bank that each play other notes on two chords beside their own. */
const [pad, other] = (() => {
  const found: { id: number; a: number; b: number }[] = []
  for (const each of FACTORY_SAMPLES) {
    const moves = chordMoves(each.sound)
    const pair = moves.flatMap((a) => moves.map((b) => [a, b] as const)).find(([a, b]) => {
      if (a === b) return false
      const notes = [each.id, variantOnChord(each.id, undefined, a), variantOnChord(each.id, undefined, b)].map((id) => (id === null ? null : variantNotes(id)))
      return notes.every((text) => text !== null) && new Set(notes).size === 3
    })
    if (pair) found.push({ id: each.id, a: pair[0], b: pair[1] })
    if (found.length === 2) return found
  }
  throw new Error('The bank has no two sounds that play other notes on two chords beside their own: this file needs them.')
})()

describe('the page and a stroke’s passes', () => {
  beforeEach(() => {
    vi.stubGlobal('ResizeObserver', NothingToObserve)
    vi.stubGlobal('CompressionStream', undefined)
    // jsdom lays nothing out: the field is 800 px wide and 24 rows tall.
    vi.spyOn(HTMLElement.prototype, 'clientWidth', 'get').mockReturnValue(800)
    vi.spyOn(HTMLElement.prototype, 'clientHeight', 'get').mockReturnValue(24 * ROW_PX)
    // The piece the browser keeps: one stroke of a file.
    const kept = new Arrangement()
    kept.ensureSound({ sampleId: 7, name: 'Rain', url: '/rain.wav', colour: 1 })
    kept.commit([testStroke('rain', 20)], 'Paint')
    storeArrangement(window.localStorage, kept.serialize())
  })

  afterEach(() => {
    cleanup()
    window.localStorage.clear()
    window.sessionStorage.clear()
    vi.unstubAllGlobals()
    vi.restoreAllMocks()
  })

  const clips = () => [...document.querySelectorAll<HTMLElement>('[data-testid="timeline-clip"]')]
  const drawn = (id: string) => {
    const clip = clips().find((each) => each.dataset.region === id)
    if (!clip) throw new Error(`no stroke ${id} on the field`)
    return clip
  }
  /** What a stroke on the field shows of its passes, counted from 1 as an agent is told. */
  const shows = (id: string) => {
    const clip = drawn(id)
    const pips = [...clip.querySelectorAll('.lm-stroke__pip')].map((pip) => pip.classList.contains('lm-stroke__pip--lit'))
    return {
      count: clip.dataset.passes === undefined ? undefined : Number(clip.dataset.passes),
      sounding: clip.dataset.pass === undefined ? undefined : Number(clip.dataset.pass),
      pips: pips.length,
      lit: pips.indexOf(true) + 1,
    }
  }

  async function call(name: string, args: unknown = {}): Promise<Row> {
    let outcome: Awaited<ReturnType<NonNullable<typeof window.ambientLive>['call']>> | undefined
    await act(async () => {
      outcome = await window.ambientLive!.call(name, args)
    })
    if (!outcome?.ok) throw new Error(`${name} was refused: ${outcome ? outcome.error : 'no answer'}`)
    return outcome.result as Row
  }
  const listed = async (id: string) => ((await call('list_strokes')).strokes as Row[]).find((each) => each.strokeId === id) as Row

  async function open() {
    render(<Live samples={[]} />)
    await until(() => expect(window.ambientLive).toBeDefined(), 8000)
    await until(() => expect(clips().map((clip) => clip.dataset.region)).toEqual(['rain']), 8000)
  }

  it('draws on the field what list_strokes says of each stroke, on every pass', async () => {
    await open()
    const { painted } = await call('add_strokes', {
      strokes: [
        { soundId: pad.id, startSec: 0, durationSec: 4 },
        { soundId: pad.id, startSec: 8, durationSec: 4 },
      ],
    })
    const [turning, plain] = (painted as Row[]).map((each) => each.strokeId as string)
    // A file is a recording, and a factory sound as laid plays the same every pass.
    expect(shows('rain')).toEqual({ count: undefined, sounding: undefined, pips: 0, lit: 0 })
    await until(() => expect(shows(plain)).toEqual({ count: 1, sounding: undefined, pips: 1, lit: 1 }))
    // Four turns of one pass each, and three different passes: the sound's own chord comes twice.
    await call('set_stroke_chords', { strokeIds: [turning], steps: [0, pad.a, 0, pad.b], every: 1 })
    for (const [pass, sounding] of [[1, 1], [2, 2], [3, 1], [4, 3], [5, 1], [6, 2]]) {
      await call('set_pass', { pass })
      await until(() => expect(shows(turning), `pass ${pass}`).toEqual({ count: 3, sounding, pips: 3, lit: sounding }))
      expect((await listed(turning)).differentPasses, `pass ${pass}`).toMatchObject({ count: 3, sounding })
      // The stroke beside it stays as it was.
      expect(shows(plain)).toEqual({ count: 1, sounding: undefined, pips: 1, lit: 1 })
      expect(shows('rain').pips).toBe(0)
    }
    // Kept on its second pass (Stay), it plays the same every pass: one pip, whatever the pass.
    await call('set_stroke_stay', { strokeIds: [turning], pass: 2 })
    for (const pass of [1, 4]) {
      await call('set_pass', { pass })
      await until(() => expect(shows(turning), `stays, pass ${pass}`).toEqual({ count: 1, sounding: undefined, pips: 1, lit: 1 }))
      expect((await listed(turning)).differentPasses).toEqual({ count: 1 })
    }
    // Let move again, it has its passes back, on the pass its lane is on.
    await call('set_stroke_stay', { strokeIds: [turning], stay: false })
    await until(() => expect(shows(turning)).toEqual({ count: 3, sounding: 3, pips: 3, lit: 3 }))
    expect((await listed(turning)).differentPasses).toMatchObject({ count: 3, sounding: 3 })
  }, 60_000)

  it('lights the pass of the sound’s own lane where Realign gave it one', async () => {
    await open()
    const { painted } = await call('add_strokes', {
      strokes: [
        { soundId: pad.id, startSec: 0, durationSec: 4 },
        { soundId: other.id, startSec: 8, durationSec: 4 },
      ],
    })
    const turning = (painted as Row[])[1].strokeId as string
    await call('set_stroke_chords', { strokeIds: [turning], steps: [0, other.a], every: 1 })
    // The second sound used is given a lane longer than the field, so it falls behind the field's passes.
    await call('set_realign', { every: 'never' })
    const apart: number[] = []
    for (let pass = 1; pass <= 12; pass += 1) {
      await call('set_pass', { pass })
      const lanes = (await call('get_state')).realign.lanes as Row[]
      const lane = lanes.find((each) => each.soundId === other.id) as Row
      const sounding = ((lane.pass - 1) % 2) + 1
      await until(() => expect(shows(turning), `pass ${pass}, its lane's pass ${lane.pass}`).toEqual({ count: 2, sounding, pips: 2, lit: sounding }))
      expect((await listed(turning)).differentPasses).toEqual({ count: 2, sounding, next: 3 - sounding })
      if ((pass - lane.pass) % 2 !== 0) apart.push(pass)
    }
    // On some of those passes the field's own count would have lit the other pip.
    expect(apart.length).toBeGreaterThan(0)
  }, 60_000)
})
