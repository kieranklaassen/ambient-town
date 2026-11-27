import { afterEach, describe, expect, it, vi } from 'vitest'

import { DEFAULT_BARS, DEFAULT_BPM, setFieldBars, setFieldTempo } from '@/audio/tempo'
import {
  addVisual,
  DEFAULT_PALETTE,
  emptyVisualSet,
  loadPresetWords,
  loadVisualPresets,
  setVisualKind,
  STYLE_KNOBS,
  VISUAL_BENDS,
  VISUAL_FIRST_BEATS,
  VISUAL_GROUPS,
  VISUAL_LANES,
  VISUAL_MAX,
  VISUAL_PALETTES,
  VISUAL_SHORTEST_BEATS,
  VISUAL_SOURCES,
  VISUAL_STYLES,
} from '@kieranklaassen/live-mix/visuals'

import { agentTool } from './index'
import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { PERFORM_AT_REST, PERFORM_NOT_COUNTED, PERFORM_OFF, VISUALS_NOT_DRAWN, visualTools } from './visuals'

type Row = Record<string, any>

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

/** A host whose piece has a visual of each of these kinds, each drawn for the whole piece. */
async function drawn(...kinds: string[]): Promise<TestHost> {
  const host = createTestHost()
  for (const kind of kinds) await call(host, 'add_visual', { kind })
  return host
}

/** A stroke of a factory sound, painted with the stroke tool. */
async function painted(host: TestHost, startSec = 0, durationSec = 8): Promise<Row> {
  const { sounds } = await call(host, 'list_sounds', { source: 'factory' })
  const sound = (sounds as Row[]).find((each) => each.durationSec >= 16)
  if (!sound) throw new Error('the factory bank has no sound long enough to paint with')
  const { painted: strokes } = await call(host, 'add_strokes', { strokes: [{ soundId: sound.soundId, startSec, durationSec, row: 2 }] })
  return strokes[0]
}

const stored = (host: TestHost) => host.arrangement.snapshot.visuals
const kinds = (result: Row): string[] => result.visuals.map((visual: Row) => visual.kind)

/** The knobs of a new visual of a style, as a tool tells them. */
const FIRST_STYLE_KNOBS = { level: { value: 0.9 }, size: { value: 0.5 }, glow: { value: 0.7, follows: 'energy' }, colour: { value: 0.5 } }
// The picture follows the performance until that is switched off.
const NOTHING_SHOWN = { tab: false, section: false, full: false, screen: false, sync: false, perform: true, behind: true, behindStays: false, behindStrength: 0.7 }
/** What get_visuals says of a performance that moves nothing. */
const NOT_PERFORMED = { follows: true, moves: [], note: PERFORM_AT_REST }

afterEach(() => {
  setFieldTempo(DEFAULT_BPM)
  setFieldBars(DEFAULT_BARS)
})

describe('list_visual_styles', () => {
  it('lists what there is to draw with', async () => {
    const result = await call(createTestHost(), 'list_visual_styles')
    expect(result.styles).toHaveLength(VISUAL_STYLES.length)
    expect(result.styles[0]).toEqual({
      id: 'dot-screen',
      name: 'Dot screen',
      group: 'Dots',
      a: 'Flat',
      b: 'Staggered, glowing',
    })
    expect(result.groups.map((group: Row) => group.id)).toEqual(VISUAL_GROUPS.map((group) => group.id))
    expect(result.groups.reduce((sum: number, group: Row) => sum + group.styles, 0)).toBe(VISUAL_STYLES.length)
    expect(result.bends.map((bend: Row) => bend.id)).toEqual(VISUAL_BENDS.map((bend) => bend.id))
    expect(result.bends[0]).toEqual({
      id: 'trails',
      name: 'Trails',
      what: VISUAL_BENDS[0].what,
      knobs: [
        { id: 'length', name: 'Length', what: 'How long what was drawn stays.', first: 0.5 },
        { id: 'push', name: 'Push', what: 'How fast the trail drifts outward as it fades.', first: 0.3 },
      ],
    })
    expect(result.styleKnobs.map((knob: Row) => knob.id)).toEqual(STYLE_KNOBS.map((knob) => knob.id))
    expect(result.styleKnobs[2]).toMatchObject({ id: 'glow', first: 0.7, follows: 'energy' })
    expect(result.palettes).toEqual(VISUAL_PALETTES.map(({ id, name }) => ({ id, name })))
    expect(result.sources).toEqual(VISUAL_SOURCES.map(({ id, name, what }) => ({ id, name, what })))
    expect(result.limits).toEqual({ visuals: VISUAL_MAX, rows: VISUAL_LANES, shortestBeats: VISUAL_SHORTEST_BEATS })
    expect(result.note).toBeUndefined()
  })

  it('narrows the styles to a group, or to the bends alone', async () => {
    const host = createTestHost()
    const nature = await call(host, 'list_visual_styles', { group: 'nature' })
    expect(nature.styles.length).toBeGreaterThan(0)
    expect(nature.styles.every((style: Row) => style.group === 'Earth and sky')).toBe(true)
    expect(nature.bends).toEqual([])
    // Asked for, a style comes with its words.
    const first = VISUAL_STYLES.find((style) => style.group === 'nature')!
    expect(nature.styles[0]).toEqual({
      id: first.id,
      name: first.name,
      group: 'Earth and sky',
      a: first.variations[0],
      b: first.variations[1],
      what: first.what,
      follows: first.follows,
    })
    // What goes with every visual is always there.
    expect(nature.palettes).toHaveLength(VISUAL_PALETTES.length)

    const bends = await call(host, 'list_visual_styles', { group: 'bends' })
    expect(bends.styles).toEqual([])
    expect(bends.bends).toHaveLength(VISUAL_BENDS.length)
  })

  it('finds the styles that have every word asked for', async () => {
    const host = createTestHost()
    const tunnels = await call(host, 'list_visual_styles', { query: 'Tunnel' })
    expect(tunnels.styles.map((style: Row) => style.id)).toEqual(expect.arrayContaining(['dot-tunnel', 'light-tunnel']))
    expect(tunnels.styles.length).toBeLessThan(VISUAL_STYLES.length)

    // Both words, wherever they stand: the name, a variation, the picture or what it follows.
    const one = await call(host, 'list_visual_styles', { query: 'square duct' })
    expect(one.styles.map((style: Row) => style.id)).toEqual(['dot-tunnel'])
    expect(one.bends).toEqual([])

    const folded = await call(host, 'list_visual_styles', { query: 'folds' })
    expect(folded.bends.map((bend: Row) => bend.id)).toContain('mirror')

    const within = await call(host, 'list_visual_styles', { query: 'tunnel', group: 'worlds' })
    expect(within.styles.map((style: Row) => style.id)).toEqual(['light-tunnel', 'toy-railway'])

    // The styles of all the groups by name alone, which is what a whole list weighs.
    const whole = await call(host, 'list_visual_styles')
    expect(whole.styles.every((style: Row) => style.what === undefined && style.follows === undefined)).toBe(true)
    expect(JSON.stringify(whole).length).toBeLessThan(30_000)

    // Words that say nothing narrow nothing.
    expect((await call(host, 'list_visual_styles', { query: '  ' })).styles).toHaveLength(VISUAL_STYLES.length)
  })

  it('says so when nothing has the words', async () => {
    const result = await call(createTestHost(), 'list_visual_styles', { query: 'tunnel teleport' })
    expect(result.styles).toEqual([])
    expect(result.bends).toEqual([])
    expect(result.note).toMatch(/fewer words/)
  })
})

describe('get_visuals', () => {
  it('reads a piece with none', async () => {
    expect(await call(createTestHost(), 'get_visuals')).toEqual({
      palette: DEFAULT_PALETTE,
      grain: 0.5,
      visuals: [],
      pedals: [],
      shown: NOTHING_SHOWN,
      drawn: true,
      performed: NOT_PERFORMED,
    })
  })

  it('says where the picture cannot be drawn, and reads the visuals all the same', async () => {
    const host = await drawn('dusk')
    host.page.visuals = { ...host.page.visuals, drawn: false }
    const result = await call(host, 'get_visuals')
    expect(result.drawn).toBe(false)
    expect(result.note).toBe(VISUALS_NOT_DRAWN)
    expect(kinds(result)).toEqual(['dusk'])
  })

  it('marks a kind this build cannot draw, and keeps it as it came', async () => {
    const host = createTestHost()
    const known = addVisual(emptyVisualSet(), 'dusk')
    host.arrangement.setVisuals(
      {
        ...known.set,
        list: [
          ...known.set.list,
          { id: 'visual-later', kind: 'later-style', variation: 0, stroke: null, lane: 1, beat: 4, beats: 8, knobs: { depth: { value: 0.25, follows: 'low' } } },
        ],
      },
      'Add visuals',
    )
    const { visuals } = await call(host, 'get_visuals')
    expect(visuals[0].unknown).toBeUndefined()
    expect(visuals[1]).toEqual({
      visual: 2,
      kind: 'later-style',
      name: 'later-style',
      where: { row: 2, startBeat: 4, lengthBeats: 8, startBar: 2 },
      knobs: { depth: { value: 0.25, follows: 'low' } },
      unknown: true,
    })
    // Its own knobs can still be turned; a knob it does not have cannot.
    const turned = await call(host, 'update_visual', { visual: 2, knobs: [{ knob: 'depth', value: 0.5 }] })
    expect(turned.visuals[1].knobs).toEqual({ depth: { value: 0.5, follows: 'low' } })
    expect(await refusal(host, 'update_visual', { visual: 2, variation: 'b' })).toMatch(/no style of this build/)
  })
})

describe('add_visual', () => {
  it('adds a style for the whole piece, and picks it', async () => {
    const host = createTestHost()
    const result = await call(host, 'add_visual', { kind: 'dot-screen' })
    expect(result).toEqual({
      visual: 1,
      palette: DEFAULT_PALETTE,
      grain: 0.5,
      visuals: [
        {
          visual: 1,
          kind: 'dot-screen',
          name: 'Dot screen',
          variation: 'a',
          variationName: 'Flat',
          where: { wholePiece: true, row: 1 },
          knobs: FIRST_STYLE_KNOBS,
          selected: true,
        },
      ],
      pedals: [],
      shown: NOTHING_SHOWN,
      drawn: true,
    })
    expect(host.page.visuals.selectedId).toBe(stored(host).list[0].id)
    // The whole piece needs no section to be seen in.
    expect(host.page.visuals.section).toBe(false)
  })

  it('gives each one for the whole piece the next free row', async () => {
    const host = await drawn('dot-screen', 'dusk')
    const result = await call(host, 'add_visual', { kind: 'star', variation: 'b' })
    expect(result.visual).toBe(3)
    expect(result.visuals.map((visual: Row) => visual.where)).toEqual([
      { wholePiece: true, row: 1 },
      { wholePiece: true, row: 2 },
      { wholePiece: true, row: 3 },
    ])
    expect(result.visuals[2]).toMatchObject({ variation: 'b', variationName: 'Eclipse', selected: true })
    expect(result.visuals[0].selected).toBeUndefined()
    // And a row that is named is taken as it is.
    expect((await call(host, 'add_visual', { kind: 'pond', row: 1 })).visuals[3].where).toEqual({ wholePiece: true, row: 1 })
    // A row alone is still the whole piece: the section is not brought up for it.
    expect(host.page.visuals.section).toBe(false)
  })

  it('draws one for a stretch of the piece, and shows the section', async () => {
    const host = createTestHost()
    const result = await call(host, 'add_visual', { kind: 'meadow', row: 3, startBeat: 8, lengthBeats: 4 })
    expect(result.visuals[0].where).toEqual({ row: 3, startBeat: 8, lengthBeats: 4, startBar: 3 })
    expect(result.shown.section).toBe(true)
    expect(host.page.visuals.section).toBe(true)
    expect(stored(host).list[0]).toMatchObject({ stroke: null, lane: 2, beat: 8, beats: 4 })
  })

  it('gives a stretch its first length, and holds a length to the end of the piece', async () => {
    const host = createTestHost()
    // Sixteen bars of four: 64 beats.
    const first = await call(host, 'add_visual', { kind: 'meadow', startBeat: 8 })
    expect(first.visuals[0].where).toEqual({ row: 1, startBeat: 8, lengthBeats: VISUAL_FIRST_BEATS, startBar: 3 })
    const late = await call(host, 'add_visual', { kind: 'pond', startBeat: 56 })
    expect(late.visuals[1].where).toMatchObject({ startBeat: 56, lengthBeats: 8, startBar: 15 })
    const long = await call(host, 'add_visual', { kind: 'leaf', startBeat: 60, lengthBeats: 100 })
    expect(long.visuals[2].where).toMatchObject({ startBeat: 60, lengthBeats: 4 })
    // A length alone starts at the start of the piece.
    const fromStart = await call(host, 'add_visual', { kind: 'hills', lengthBeats: 2.5 })
    expect(fromStart.visuals[3].where).toMatchObject({ startBeat: 0, lengthBeats: 2.5, startBar: 1 })
  })

  it('reads the length of the piece as it is when it runs', async () => {
    const host = createTestHost()
    await call(host, 'set_length', { bars: 4 })
    expect(await refusal(host, 'add_visual', { kind: 'dusk', startBeat: 16 })).toMatch(/at or past the end of the piece.*16 beats long \(4 bars\)/)
    const result = await call(host, 'add_visual', { kind: 'dusk', startBeat: 12 })
    expect(result.visuals[0].where).toEqual({ row: 1, startBeat: 12, lengthBeats: 4, startBar: 4 })
  })

  it('links one to a stroke, which takes its visual with it when it goes', async () => {
    const host = createTestHost()
    const stroke = await painted(host)
    const result = await call(host, 'add_visual', { kind: 'ripples', strokeId: stroke.strokeId })
    expect(result.visuals[0].where).toEqual({ stroke: stroke.strokeId, sound: stroke.name })
    expect(stored(host).list[0].stroke).toBe(stroke.strokeId)
    // Linked, it is drawn in no row: the section stays as it was.
    expect(host.page.visuals.section).toBe(false)

    await call(host, 'remove_strokes', { strokeIds: [stroke.strokeId] })
    expect((await call(host, 'get_visuals')).visuals).toEqual([])
    // And comes back with it.
    host.arrangement.undo()
    expect((await call(host, 'get_visuals')).visuals[0].where).toEqual({ stroke: stroke.strokeId, sound: stroke.name })
  })

  it('passes the visual of a stroke that is cut on to its first part', async () => {
    const host = createTestHost()
    const stroke = await painted(host, 0, 8)
    await call(host, 'add_visual', { kind: 'ripples', strokeId: stroke.strokeId })
    await call(host, 'split_strokes', { atSec: 4, strokeIds: [stroke.strokeId] })
    const { strokes } = await call(host, 'list_strokes')
    const firstPart = (strokes as Row[]).find((each) => each.startSec === 0)!
    const { visuals } = await call(host, 'get_visuals')
    expect(visuals).toHaveLength(1)
    expect(visuals[0].where).toEqual({ stroke: firstPart.strokeId, sound: stroke.name })
  })

  it('turns knobs in the same step, which one undo takes back whole', async () => {
    const host = createTestHost()
    const stroke = await painted(host)
    const steps = host.arrangement.snapshot.canUndo
    expect(steps).toBe(true)
    const result = await call(host, 'add_visual', {
      kind: 'night-sea',
      variation: 'b',
      strokeId: stroke.strokeId,
      knobs: [
        { knob: 'level', value: 0.4, follows: 'stroke' },
        { knob: 'glow', follows: 'none' },
        { knob: 'size', value: 0.123456 },
      ],
    })
    expect(result.visuals[0]).toMatchObject({
      variation: 'b',
      variationName: 'Heavy sea',
      knobs: { level: { value: 0.4, follows: 'stroke' }, size: { value: 0.123 }, glow: { value: 0.7 }, colour: { value: 0.5 } },
    })
    host.arrangement.undo()
    expect(stored(host).list).toEqual([])
    // The stroke was the step before, and is still there.
    expect(host.arrangement.strokes.map((each) => each.id)).toEqual([stroke.strokeId])
    host.arrangement.redo()
    expect(stored(host).list[0].knobs.level).toEqual({ value: 0.4, follows: 'stroke' })
  })

  it('adds a bend, which has knobs of its own and no variations', async () => {
    const host = await drawn('dusk')
    const result = await call(host, 'add_visual', { kind: 'trails', knobs: [{ knob: 'length', value: 0.8 }] })
    expect(result.visuals[1]).toEqual({
      visual: 2,
      kind: 'trails',
      name: 'Trails',
      where: { wholePiece: true, row: 2 },
      knobs: { length: { value: 0.8 }, push: { value: 0.3 } },
      selected: true,
    })
    expect(await refusal(host, 'add_visual', { kind: 'mirror', variation: 'b' })).toMatch(/Mirror is a bend and has no variations/)
    // The first variation is what a bend is anyway.
    expect((await call(host, 'add_visual', { kind: 'mirror', variation: 'a' })).visual).toBe(3)
  })

  it('refuses what it cannot add, and adds nothing', async () => {
    const host = createTestHost()
    const stroke = await painted(host)
    expect(await refusal(host, 'add_visual', { kind: 'fireworks' })).toMatch(/no style or bend "fireworks".*list_visual_styles/)
    expect(await refusal(host, 'add_visual', { kind: 'constructor' })).toMatch(/list_visual_styles/)
    expect(await refusal(host, 'add_visual', { kind: 'dusk', strokeId: 'region-none' })).toMatch(/no stroke "region-none".*list_strokes/)
    expect(await refusal(host, 'add_visual', { kind: 'dusk', strokeId: stroke.strokeId, row: 2 })).toMatch(/not both/)
    expect(await refusal(host, 'add_visual', { kind: 'dusk', strokeId: stroke.strokeId, startBeat: 2 })).toMatch(/not both/)
    expect(await refusal(host, 'add_visual', { kind: 'dusk', startBeat: 64 })).toMatch(/startBeat 64 is at or past the end of the piece.*64 beats long \(16 bars\)/)
    expect(await refusal(host, 'add_visual', { kind: 'dusk', startBeat: 63.9 })).toMatch(/too near the end.*63\.75 or before/)
    expect(await refusal(host, 'add_visual', { kind: 'dusk', knobs: [{ knob: 'length', value: 0.5 }] })).toMatch(
      /Dusk has no knob "length": it has level, size, glow, colour/,
    )
    expect(await refusal(host, 'add_visual', { kind: 'dusk', knobs: [{ knob: 'constructor', value: 0.5 }] })).toMatch(/no knob "constructor"/)
    expect(await refusal(host, 'add_visual', { kind: 'dusk', knobs: [{ knob: 'level' }] })).toMatch(/gave neither/)
    expect(await refusal(host, 'add_visual', { kind: 'dusk', knobs: [{ knob: 'level', follows: 'stroke' }] })).toMatch(/not linked to a stroke/)
    expect(stored(host).list).toEqual([])
    expect(host.page.visuals.selectedId).toBeNull()
  })

  it('refuses one more than a piece holds', async () => {
    const host = createTestHost()
    let set = emptyVisualSet()
    for (let index = 0; index < VISUAL_MAX; index += 1) set = addVisual(set, 'dusk').set
    host.arrangement.setVisuals(set, 'Add visuals')
    expect(await refusal(host, 'add_visual', { kind: 'pond' })).toMatch(new RegExp(`its ${VISUAL_MAX} visuals: remove one first`))
    expect(stored(host).list).toHaveLength(VISUAL_MAX)
  })
})

describe('update_visual', () => {
  it('turns knobs and says what they follow', async () => {
    const host = await drawn('dusk', 'pond')
    const result = await call(host, 'update_visual', {
      visual: 2,
      knobs: [
        { knob: 'level', value: 0.25 },
        { knob: 'size', follows: 'low' },
        { knob: 'glow', value: 1, follows: 'none' },
      ],
    })
    expect(result.visual).toBe(2)
    expect(result.visuals[1].knobs).toEqual({
      level: { value: 0.25 },
      size: { value: 0.5, follows: 'low' },
      glow: { value: 1 },
      colour: { value: 0.5 },
    })
    expect(result.visuals[1].selected).toBe(true)
    // The other visual is as it was.
    expect(result.visuals[0].knobs).toEqual(FIRST_STYLE_KNOBS)
  })

  it('makes everything given one undo step', async () => {
    const host = await drawn('dusk')
    const before = stored(host)
    const result = await call(host, 'update_visual', {
      visual: 1,
      kind: 'flock',
      variation: 'b',
      knobs: [
        { knob: 'colour', value: 0.75 },
        { knob: 'level', follows: 'place' },
      ],
      row: 4,
      startBeat: 16,
      lengthBeats: 32,
    })
    expect(result.visuals[0]).toEqual({
      visual: 1,
      kind: 'flock',
      name: 'Flock',
      variation: 'b',
      variationName: 'Fireflies',
      where: { row: 4, startBeat: 16, lengthBeats: 32, startBar: 5 },
      knobs: { level: { value: 0.9, follows: 'place' }, size: { value: 0.5 }, glow: { value: 0.7, follows: 'energy' }, colour: { value: 0.75 } },
      selected: true,
    })
    expect(result.shown.section).toBe(true)
    host.arrangement.undo()
    expect(stored(host)).toEqual(before)
    host.arrangement.redo()
    expect(stored(host).list[0]).toMatchObject({ kind: 'flock', variation: 1, lane: 3, beat: 16, beats: 32 })
  })

  it('gives a visual another kind where it is, with new knobs when the kind has others', async () => {
    const host = await drawn('dusk')
    await call(host, 'update_visual', { visual: 1, knobs: [{ knob: 'level', value: 0.3 }], startBeat: 4, lengthBeats: 4 })
    // Style to style: the knobs stay.
    const style = await call(host, 'update_visual', { visual: 1, kind: 'pond' })
    expect(style.visuals[0]).toMatchObject({ kind: 'pond', where: { startBeat: 4, lengthBeats: 4 }, knobs: { level: { value: 0.3 } } })
    // Style to bend: the bend's own, and the knob of the bend can be turned in the same call.
    const bend = await call(host, 'update_visual', { visual: 1, kind: 'spin', knobs: [{ knob: 'turn', value: 0.5 }] })
    expect(bend.visuals[0]).toMatchObject({ kind: 'spin', name: 'Spin', where: { startBeat: 4, lengthBeats: 4 }, knobs: { turn: { value: 0.5 } } })
    expect(bend.visuals[0].variation).toBeUndefined()
    expect(await refusal(host, 'update_visual', { visual: 1, variation: 'b' })).toMatch(/has no variations/)
    expect(await refusal(host, 'update_visual', { visual: 1, kind: 'pond', knobs: [{ knob: 'turn', value: 0.2 }] })).toMatch(/Pond has no knob "turn"/)
    expect(stored(host).list[0].kind).toBe('spin')
  })

  it('links a visual to a stroke, and lets a knob follow that stroke in the same call', async () => {
    const host = await drawn('dusk')
    const stroke = await painted(host)
    expect(await refusal(host, 'update_visual', { visual: 1, knobs: [{ knob: 'glow', follows: 'stroke' }] })).toMatch(/Visual 1 is not linked to a stroke/)
    const linked = await call(host, 'update_visual', { visual: 1, strokeId: stroke.strokeId, knobs: [{ knob: 'glow', follows: 'stroke' }] })
    expect(linked.visuals[0].where).toEqual({ stroke: stroke.strokeId, sound: stroke.name })
    expect(linked.visuals[0].knobs.glow).toEqual({ value: 0.7, follows: 'stroke' })
    host.arrangement.undo()
    expect(stored(host).list[0]).toMatchObject({ stroke: null, knobs: { glow: { value: 0.7, follows: 'energy' } } })
  })

  it('unlinks a visual for the whole piece or for a stretch, and says how when only a row is given', async () => {
    const host = createTestHost()
    const stroke = await painted(host)
    await call(host, 'add_visual', { kind: 'dusk', strokeId: stroke.strokeId })
    expect(await refusal(host, 'update_visual', { visual: 1, row: 2 })).toMatch(/linked to a stroke and has no row.*wholePiece true/)
    const whole = await call(host, 'update_visual', { visual: 1, wholePiece: true, row: 2 })
    expect(whole.visuals[0].where).toEqual({ wholePiece: true, row: 2 })
    expect(stored(host).list[0].stroke).toBeNull()

    await call(host, 'update_visual', { visual: 1, strokeId: stroke.strokeId })
    const stretch = await call(host, 'update_visual', { visual: 1, startBeat: 32 })
    expect(stretch.visuals[0].where).toEqual({ row: 1, startBeat: 32, lengthBeats: VISUAL_FIRST_BEATS, startBar: 9 })
  })

  it('moves a block and makes it longer or shorter, keeping what is left out', async () => {
    const host = createTestHost()
    await call(host, 'add_visual', { kind: 'dusk', row: 2, startBeat: 8, lengthBeats: 4 })
    const moved = await call(host, 'update_visual', { visual: 1, startBeat: 20 })
    expect(moved.visuals[0].where).toEqual({ row: 2, startBeat: 20, lengthBeats: 4, startBar: 6 })
    const longer = await call(host, 'update_visual', { visual: 1, lengthBeats: 12.5 })
    expect(longer.visuals[0].where).toEqual({ row: 2, startBeat: 20, lengthBeats: 12.5, startBar: 6 })
    await call(host, 'show_visuals', { section: false })
    const rowed = await call(host, 'update_visual', { visual: 1, row: 4 })
    expect(rowed.visuals[0].where).toEqual({ row: 4, startBeat: 20, lengthBeats: 12.5, startBar: 6 })
    // Another row is no new stretch: the section stays put away, and comes up again with the next stretch given.
    expect(rowed.shown.section).toBe(false)
    // Moved near the end, its length is held to the end of the piece.
    const late = await call(host, 'update_visual', { visual: 1, startBeat: 60 })
    expect(late.visuals[0].where).toMatchObject({ startBeat: 60, lengthBeats: 4 })
    expect(late.shown.section).toBe(true)
    expect(await refusal(host, 'update_visual', { visual: 1, startBeat: 80 })).toMatch(/at or past the end of the piece.*64 beats long/)

    const whole = await call(host, 'update_visual', { visual: 1, wholePiece: true })
    expect(whole.visuals[0].where).toEqual({ wholePiece: true, row: 4 })
    // From the whole piece, a length alone starts a stretch at the start.
    const again = await call(host, 'update_visual', { visual: 1, lengthBeats: 8 })
    expect(again.visuals[0].where).toEqual({ row: 4, startBeat: 0, lengthBeats: 8, startBar: 1 })
  })

  it('writes no step for a call that leaves the visual as it is', async () => {
    const host = await drawn('dusk')
    host.arrangement.undo()
    host.arrangement.redo()
    const before = stored(host)
    await call(host, 'update_visual', { visual: 1, kind: 'dusk', variation: 'a', knobs: [{ knob: 'level', value: 0.9 }], wholePiece: true })
    expect(stored(host)).toBe(before)
    // One step back is still the one that added it.
    host.arrangement.undo()
    expect(stored(host).list).toEqual([])
  })

  it('says what is missing', async () => {
    expect(await refusal(createTestHost(), 'update_visual', { visual: 1, variation: 'b' })).toMatch(/no visuals yet: add_visual/)
    const host = await drawn('dusk', 'pond')
    const stroke = await painted(host)
    expect(await refusal(host, 'update_visual', { visual: 3, variation: 'b' })).toMatch(/no visual 3.*visuals 1 to 2/)
    expect(await refusal(host, 'update_visual', { visual: 1 })).toMatch(/Give something to change/)
    expect(await refusal(host, 'update_visual', { visual: 1, knobs: [] })).toMatch(/Give something to change/)
    expect(await refusal(host, 'update_visual', { visual: 1, wholePiece: false })).toMatch(/Give something to change/)
    expect(await refusal(host, 'update_visual', { visual: 1, kind: 'fireworks' })).toMatch(/list_visual_styles/)
    expect(await refusal(host, 'update_visual', { visual: 1, strokeId: stroke.strokeId, wholePiece: true })).toMatch(/not both/)
    expect(await refusal(host, 'update_visual', { visual: 1, strokeId: stroke.strokeId, lengthBeats: 4 })).toMatch(/not both/)
    expect(await refusal(host, 'update_visual', { visual: 1, wholePiece: true, startBeat: 4 })).toMatch(/not both/)
    expect(await refusal(host, 'update_visual', { visual: 1, strokeId: 'region-none' })).toMatch(/no stroke "region-none"/)
    expect(await refusal(host, 'update_visual', { visual: 1, knobs: [{ knob: 'push', value: 1 }] })).toMatch(/Dusk has no knob "push"/)
    // A source that is none of the list's never reaches the tool.
    expect(await refusal(host, 'update_visual', { visual: 1, knobs: [{ knob: 'level', follows: 'moon' }] })).toMatch(/do not fit update_visual/)
    expect(await refusal(host, 'update_visual', { visual: 1, knobs: [{ knob: 'level', value: 1.5 }] })).toMatch(/do not fit update_visual/)
  })
})

describe('remove_visual', () => {
  it('removes one, and the ones after it count one lower', async () => {
    const host = await drawn('dusk', 'pond', 'leaf')
    expect(host.page.visuals.selectedId).toBe(stored(host).list[2].id)
    const result = await call(host, 'remove_visual', { visual: 2 })
    expect(kinds(result)).toEqual(['dusk', 'leaf'])
    expect(result.visuals.map((visual: Row) => visual.visual)).toEqual([1, 2])
    // The one that was picked is another, and stays picked.
    expect(result.visuals[1].selected).toBe(true)
    // What was visual 3 is now changed as visual 2.
    const changed = await call(host, 'update_visual', { visual: 2, variation: 'b' })
    expect(changed.visuals[1]).toMatchObject({ kind: 'leaf', variation: 'b' })
    host.arrangement.undo()
    host.arrangement.undo()
    expect(stored(host).list.map((visual) => visual.kind)).toEqual(['dusk', 'pond', 'leaf'])
  })

  it('lets go of the one that was picked when it goes', async () => {
    const host = await drawn('dusk', 'pond')
    await call(host, 'remove_visual', { visual: 2 })
    expect(host.page.visuals.selectedId).toBeNull()
  })

  it('removes them all at once, and leaves the palette and the grain', async () => {
    const host = await drawn('dusk', 'pond', 'trails')
    await call(host, 'set_visual_look', { palette: 'sea', grain: 0.2 })
    const result = await call(host, 'remove_visual', { all: true })
    expect(result).toMatchObject({ palette: 'sea', grain: 0.2, visuals: [] })
    expect(host.page.visuals.selectedId).toBeNull()
    host.arrangement.undo()
    expect(stored(host).list).toHaveLength(3)
  })

  it('asks which', async () => {
    const host = await drawn('dusk')
    expect(await refusal(host, 'remove_visual')).toMatch(/which visual/)
    expect(await refusal(host, 'remove_visual', { visual: 1, all: true })).toMatch(/not both/)
    expect(await refusal(host, 'remove_visual', { visual: 2 })).toMatch(/no visual 2.*one visual/)
    expect(await refusal(createTestHost(), 'remove_visual', { visual: 1 })).toMatch(/no visuals yet/)
    // All of none is none, and no step.
    const empty = createTestHost()
    expect((await call(empty, 'remove_visual', { all: true })).visuals).toEqual([])
    expect(empty.arrangement.snapshot.canUndo).toBe(false)
  })
})

describe('set_visual_look', () => {
  it('sets the palette and the grain as one undo step', async () => {
    const host = await drawn('dusk')
    const result = await call(host, 'set_visual_look', { palette: 'ember', grain: 0.8 })
    expect(result).toMatchObject({ palette: 'ember', grain: 0.8 })
    expect(kinds(result)).toEqual(['dusk'])
    host.arrangement.undo()
    expect(stored(host)).toMatchObject({ palette: DEFAULT_PALETTE, grain: 0.5 })
    expect(stored(host).list).toHaveLength(1)
  })

  it('sets either alone, on a piece with no visuals too', async () => {
    const host = createTestHost()
    expect(await call(host, 'set_visual_look', { grain: 0 })).toMatchObject({ palette: DEFAULT_PALETTE, grain: 0, visuals: [] })
    expect(await call(host, 'set_visual_look', { palette: 'black-and-white' })).toMatchObject({ palette: 'black-and-white', grain: 0 })
    // As it is already: no step.
    host.arrangement.undo()
    host.arrangement.undo()
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    await call(host, 'set_visual_look', { palette: DEFAULT_PALETTE, grain: 0.5 })
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('says what it takes', async () => {
    const host = createTestHost()
    expect(await refusal(host, 'set_visual_look')).toMatch(/Give palette.*grain/)
    expect(await refusal(host, 'set_visual_look', { palette: 'neon' })).toMatch(/do not fit set_visual_look/)
    expect(await refusal(host, 'set_visual_look', { grain: 2 })).toMatch(/do not fit set_visual_look/)
  })
})

describe('show_visuals', () => {
  it('brings the Visuals tab of the browser up, and goes back to the samples', async () => {
    const host = createTestHost()
    host.page.browserShown = false
    const up = await call(host, 'show_visuals', { tab: true })
    expect(up).toEqual({ shown: { ...NOTHING_SHOWN, tab: true }, drawn: true })
    expect(host.page.browser.mode).toBe('visuals')
    expect(host.page.browserShown).toBe(true)
    expect((await call(host, 'get_state')).view.browser.mode).toBe('visuals')

    const back = await call(host, 'show_visuals', { tab: false })
    expect(back.shown.tab).toBe(false)
    expect(host.page.browser.mode).toBe('samples')
  })

  it('draws the picture behind the strokes or no longer, for how long and how strong, each alone', async () => {
    const host = createTestHost()
    expect((await call(host, 'show_visuals', { behind: false })).shown).toEqual({ ...NOTHING_SHOWN, behind: false })
    expect((await call(host, 'show_visuals', { behindStays: true })).shown).toEqual({ ...NOTHING_SHOWN, behind: false, behindStays: true })
    expect((await call(host, 'show_visuals', { behind: true, behindStrength: 0.4 })).shown).toEqual({ ...NOTHING_SHOWN, behindStays: true, behindStrength: 0.4 })
    expect(host.page.visuals.behind).toEqual({ on: true, stays: true, strength: 0.4 })
    // It is how the page looks: no part of the piece, and no undo step.
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    expect(await refusal(host, 'show_visuals', { behindStrength: 0 })).toMatch(/do not fit show_visuals/)
  })

  it('leaves another list of the browser where it is', async () => {
    const host = createTestHost()
    host.showBrowser({ mode: 'presets' })
    await call(host, 'show_visuals', { tab: false })
    expect(host.page.browser.mode).toBe('presets')
  })

  it('shows the section and the picture filling the window, each alone', async () => {
    const host = createTestHost()
    expect((await call(host, 'show_visuals', { section: true })).shown).toEqual({ ...NOTHING_SHOWN, section: true })
    expect(host.page.visuals).toMatchObject({ section: true, full: false })
    expect((await call(host, 'show_visuals', { full: true })).shown).toEqual({ ...NOTHING_SHOWN, section: true, full: true })
    expect(host.page.visuals).toMatchObject({ section: true, full: true })
    expect((await call(host, 'show_visuals', { section: false, full: false })).shown).toEqual(NOTHING_SHOWN)
    // With nothing given it only reads.
    expect(await call(host, 'show_visuals')).toEqual({ shown: NOTHING_SHOWN, drawn: true })
  })

  it('opens the picture in a window of its own, and closes it', async () => {
    const host = createTestHost()
    const opened = await call(host, 'show_visuals', { screen: true })
    expect(opened).toEqual({ shown: { ...NOTHING_SHOWN, screen: true }, drawn: true })
    expect(host.page.visuals.screen).toBe(true)
    // What else is shown stays as it is.
    expect((await call(host, 'show_visuals', { section: true })).shown).toEqual({ ...NOTHING_SHOWN, section: true, screen: true })
    expect((await call(host, 'show_visuals', { screen: false })).shown).toEqual({ ...NOTHING_SHOWN, section: true })
    expect(host.page.visuals.screen).toBe(false)
  })

  it('says so where the browser lets no window open without the person\'s own press', async () => {
    const host = createTestHost()
    host.showVisualScreen = () => false
    const kept = await call(host, 'show_visuals', { screen: true, section: true })
    expect(kept.shown).toEqual({ ...NOTHING_SHOWN, section: true })
    expect(kept.note).toMatch(/press Screen in the Visuals tab/)
    // Beside the other thing there is to say, where there is one.
    host.page.visuals = { ...host.page.visuals, drawn: false }
    const both = await call(host, 'show_visuals', { screen: true })
    expect(both.note).toContain(VISUALS_NOT_DRAWN)
    expect(both.note).toMatch(/press Screen in the Visuals tab/)
  })

  it('picks a visual by its number, and none', async () => {
    const host = await drawn('dusk', 'pond')
    const picked = await call(host, 'show_visuals', { select: 1 })
    expect(picked.selected).toBe(1)
    expect(host.page.visuals.selectedId).toBe(stored(host).list[0].id)
    expect((await call(host, 'get_visuals')).visuals.map((visual: Row) => visual.selected)).toEqual([true, undefined])
    const none = await call(host, 'show_visuals', { select: 0 })
    expect(none.selected).toBeUndefined()
    expect(host.page.visuals.selectedId).toBeNull()
  })

  it('changes nothing for a number that is no visual, and never the piece', async () => {
    const host = await drawn('dusk')
    const before = stored(host)
    expect(await refusal(host, 'show_visuals', { select: 2, section: true, tab: true })).toMatch(/no visual 2/)
    expect(host.page.visuals.section).toBe(false)
    expect(host.page.browser.mode).not.toBe('visuals')
    await call(host, 'show_visuals', { tab: true, section: true, full: true, select: 1 })
    expect(stored(host)).toBe(before)
    host.arrangement.undo()
    expect(stored(host).list).toEqual([])
    expect(host.arrangement.snapshot.canUndo).toBe(false)
  })

  it('says where no picture is drawn', async () => {
    const host = createTestHost()
    host.page.visuals = { ...host.page.visuals, drawn: false }
    expect(await call(host, 'show_visuals', { full: true })).toEqual({
      shown: { ...NOTHING_SHOWN, full: true },
      drawn: false,
      note: VISUALS_NOT_DRAWN,
    })
  })
})

describe('get_visual_sync', () => {
  const NO_LINE = { behindMs: null, sure: false }
  /** What the page measured, as the tool is handed it. */
  const measured = (more: Row = {}): Row => ({ on: true, hearing: true, speakersMs: 26, screenMs: 25, spanSec: 8, piece: NO_LINE, pictures: [], ...more })
  const tab = (more: Row = {}): Row => ({ where: 'tab', ...NO_LINE, afterPiece: NO_LINE, seen: NO_LINE, paintedPerSecond: 60, longestMs: 20, ...more })
  const reading = async (report: Row, playing = false) => {
    const host = createTestHost()
    vi.spyOn(host, 'visualSync').mockReturnValue(report as ReturnType<TestHost['visualSync']>)
    if (playing) host.page.transport = 'playing'
    return call(host, 'get_visual_sync')
  }

  it('is switched on and off by show_visuals, and says so while it is off', async () => {
    const host = createTestHost()
    const off = await call(host, 'get_visual_sync')
    expect(off.on).toBe(false)
    expect(off.note).toMatch(/show_visuals with sync true/)

    expect((await call(host, 'show_visuals', { sync: true })).shown).toEqual({ ...NOTHING_SHOWN, sync: true })
    expect(host.page.visuals.sync).toBe(true)
    expect((await call(host, 'get_visual_sync')).on).toBe(true)
    expect((await call(host, 'get_state')).visuals.sync).toBe(true)
    // The other things it shows stay as they are.
    expect((await call(host, 'show_visuals', { section: true })).shown).toEqual({ ...NOTHING_SHOWN, section: true, sync: true })
    expect((await call(host, 'show_visuals', { sync: false })).shown).toEqual({ ...NOTHING_SHOWN, section: true })
  })

  it('says why there is nothing to read: no audio, no picture, nothing playing, nothing coming in', async () => {
    expect((await reading(measured({ hearing: false }))).note).toMatch(/start_audio/)
    expect((await reading(measured())).note).toMatch(/No picture is painted/)
    const still = await reading(measured({ pictures: [tab()] }))
    expect(still.playing).toBe(false)
    expect(still.note).toMatch(/does not play/)
    const held = await reading(measured({ pictures: [tab()] }), true)
    expect(held.playing).toBe(true)
    expect(held.note).toMatch(/No sound came in/)
  })

  it('hands on what was measured, with no note', async () => {
    const piece = { behindMs: -22, sure: true }
    const picture = tab({ behindMs: -20, sure: true, afterPiece: { behindMs: 2, sure: true }, seen: { behindMs: 5, sure: true } })
    const read = await reading(measured({ piece, pictures: [picture] }), true)
    expect(read).toEqual({ ...measured({ piece, pictures: [picture] }), playing: true })
  })

  it('changes nothing of the piece and is no undo step', async () => {
    const host = await drawn('star')
    const before = stored(host)
    await call(host, 'show_visuals', { sync: true })
    await call(host, 'get_visual_sync')
    expect(stored(host)).toBe(before)
  })
})

describe('the performance in the picture', () => {
  /** Four sounds on the field, painted in this order, and three visuals for the whole piece. */
  async function performed() {
    const host = await drawn('dot-globe', 'dusk', 'liquid-metal')
    const sounds = host.state().sounds.slice(0, 4)
    await call(host, 'add_strokes', { strokes: sounds.map((sound, index) => ({ soundId: sound.id, startSec: index * 2 })) })
    return { host, sounds }
  }
  const reading = async (host: TestHost): Promise<Row> => (await call(host, 'get_visuals')).performed

  it('follows until it is switched off, which is no part of the piece and no undo step', async () => {
    const host = createTestHost()
    expect((await call(host, 'get_visuals')).shown.perform).toBe(true)
    const before = stored(host)
    const off = await call(host, 'show_visuals', { perform: false })
    expect(off).toEqual({ shown: { ...NOTHING_SHOWN, perform: false }, performed: { follows: false, moves: [], note: PERFORM_OFF }, drawn: true })
    expect(host.page.visuals.perform).toBe(false)
    expect(stored(host)).toBe(before)
    expect(host.arrangement.snapshot.canUndo).toBe(false)
    // What else is asked leaves it where it is, and an answer that did not ask has no reading.
    expect(await call(host, 'show_visuals', { section: true })).toEqual({ shown: { ...NOTHING_SHOWN, perform: false, section: true }, drawn: true })
    const on = await call(host, 'show_visuals', { perform: true })
    expect(on.shown.perform).toBe(true)
    expect(on.performed).toEqual(NOT_PERFORMED)
  })

  it('names Tone for a softened, dimmed picture, and says the picture is the piece’s again after a reset', async () => {
    const { host } = await performed()
    await call(host, 'set_dial', { dial: 'tone', value: 0 })
    expect(await reading(host)).toEqual({
      follows: true,
      moves: [{ from: 'tone', does: 'softens', amount: 100 }],
      says: 'Now Tone softens and dims it. Reset gives the picture back.',
    })
    await call(host, 'set_dial', { dial: 'tone', value: 100 })
    expect((await reading(host)).moves).toEqual([{ from: 'tone', does: 'sharpens', amount: 100 }])
    await call(host, 'set_dial', { dial: 'space', value: 100 })
    expect((await reading(host)).moves[1]).toEqual({ from: 'space', does: 'rings', amount: 100 })
    await call(host, 'reset_performance')
    expect(await reading(host)).toEqual(NOT_PERFORMED)
  })

  it('says how many visuals show with Energy all the way down, and that the dial took the sounds out', async () => {
    const { host } = await performed()
    await call(host, 'set_dial', { dial: 'energy', value: 0 })
    expect(await reading(host)).toEqual({
      follows: true,
      moves: [{ from: 'sounds', does: 'thins', amount: 100 }],
      full: 0,
      wholePiece: 3,
      showing: 1,
      out: [2, 3],
      tookOut: [{ by: 'the Energy dial' }],
      says: 'Now the Energy dial has thinned it to 1 of its 3 visuals. Reset gives the picture back.',
    })
  })

  it('says which visuals do not show: the last drawn, which go by the row and not by the number', async () => {
    const { host } = await performed()
    await call(host, 'set_sound_in', { soundId: host.state().sounds[1].id, in: false })
    await call(host, 'set_sound_in', { soundId: host.state().sounds[2].id, in: false })
    expect(await reading(host)).toMatchObject({ wholePiece: 3, showing: 2, out: [3] })
    // The first visual put in the bottom row is the last drawn, and now the first to leave.
    await call(host, 'update_visual', { visual: 1, row: 4 })
    expect(await reading(host)).toMatchObject({ wholePiece: 3, showing: 2, out: [1] })
    await call(host, 'set_dial', { dial: 'energy', value: 0 })
    expect(await reading(host)).toMatchObject({ showing: 1, out: [1, 3] })
  })

  it('tells an edit made while the picture is thinned that its visual may not show', async () => {
    const { host } = await performed()
    // As composed an edit's answer says nothing of the performance.
    expect(await call(host, 'update_visual', { visual: 1, knobs: [{ knob: 'level', value: 0.5 }] })).not.toHaveProperty('performed')
    await call(host, 'set_dial', { dial: 'energy', value: 0 })
    // A visual added for the whole piece is drawn last: it is added, and it is not in the picture.
    const added = await call(host, 'add_visual', { kind: 'ripples' })
    expect(added.visual).toBe(4)
    expect(added.performed).toMatchObject({ wholePiece: 4, showing: 1, out: [2, 3, 4] })
    expect(added.performed).toEqual(await reading(host))
    expect((await call(host, 'remove_visual', { visual: 4 })).performed).toMatchObject({ wholePiece: 3, out: [2, 3] })
    // With the link off there is nothing to tell.
    await call(host, 'show_visuals', { perform: false })
    expect(await call(host, 'update_visual', { visual: 1, knobs: [{ knob: 'level', value: 0.6 }] })).not.toHaveProperty('performed')
  })

  it('names the sounds a hand took out, and not Energy', async () => {
    const { host, sounds } = await performed()
    await call(host, 'set_sound_in', { soundId: sounds[1].id, in: false })
    await call(host, 'set_sound_in', { soundId: sounds[2].id, in: false })
    const read = await reading(host)
    expect(read).toMatchObject({ full: 33, wholePiece: 3, showing: 2 })
    expect(read.tookOut).toEqual([
      {
        by: 'a hand',
        sounds: [
          { soundId: sounds[1].id, name: sounds[1].name },
          { soundId: sounds[2].id, name: sounds[2].name },
        ],
      },
    ])
    // The keys are no part of it.
    await call(host, 'set_sound_in', { keys: true, in: false })
    expect((await reading(host)).full).toBe(33)
  })

  it('names the scene that took them out', async () => {
    const { host, sounds } = await performed()
    await call(host, 'set_sound_in', { soundId: sounds[3].id, in: false })
    await call(host, 'capture_scene', { name: 'Verse' })
    expect((await reading(host)).tookOut).toEqual([{ by: 'a scene', scene: 'Verse', sounds: [{ soundId: sounds[3].id, name: sounds[3].name }] }])
  })

  it('leaves a visual linked to a stroke out of the count, and says how such a one shows', async () => {
    const { host } = await performed()
    const stroke = host.arrangement.strokes[0]
    await call(host, 'add_visual', { kind: 'ripples', strokeId: stroke.id })
    // As composed there is nothing to say of it.
    expect(await reading(host)).toEqual(NOT_PERFORMED)
    await call(host, 'set_dial', { dial: 'energy', value: 0 })
    expect(await reading(host)).toMatchObject({ wholePiece: 3, showing: 1, note: PERFORM_NOT_COUNTED })
  })

  it('says nothing of visuals outside the count where the only other one is a bend', async () => {
    const { host } = await performed()
    await call(host, 'add_visual', { kind: 'trails' })
    await call(host, 'set_dial', { dial: 'energy', value: 0 })
    const read = await reading(host)
    expect(read).toMatchObject({ wholePiece: 3, showing: 1, out: [2, 3] })
    expect(read).not.toHaveProperty('note')
  })

  it('reports no move while the link is off', async () => {
    const { host } = await performed()
    await call(host, 'set_dial', { dial: 'energy', value: 0 })
    await call(host, 'show_visuals', { perform: false })
    expect(await reading(host)).toEqual({ follows: false, moves: [], note: PERFORM_OFF })
  })

  it('reads the same with the Visuals tab shown and put away', async () => {
    const { host } = await performed()
    await call(host, 'set_dial', { dial: 'energy', value: 30 })
    const away = await reading(host)
    await call(host, 'show_visuals', { tab: true, full: true })
    expect(await reading(host)).toEqual(away)
  })

  it('is pointed to from the performance', async () => {
    const { tools } = await call(createTestHost(), 'find_tools', { names: ['get_perform'] })
    expect(tools[0].description).toContain('get_visuals says what the performance is doing to it (performed)')
  })
})

describe('get_state', () => {
  it('says nothing of visuals while the piece has none and none is shown', async () => {
    expect((await call(createTestHost(), 'get_state')).visuals).toBeUndefined()
  })

  it('names the link to the performance only while it is off', async () => {
    const host = createTestHost()
    await call(host, 'show_visuals', { perform: false })
    expect((await call(host, 'get_state')).visuals).toEqual({ count: 0, palette: DEFAULT_PALETTE, grain: 0.5, section: false, full: false, screen: false, perform: false })
    await call(host, 'show_visuals', { perform: true })
    expect((await call(host, 'get_state')).visuals).toBeUndefined()
  })

  it('has the visuals in a line once the piece has any', async () => {
    const host = await drawn('dusk', 'trails')
    await call(host, 'set_visual_look', { palette: 'moss', grain: 0.3 })
    expect((await call(host, 'get_state')).visuals).toEqual({ count: 2, palette: 'moss', grain: 0.3, section: false, full: false, screen: false })
  })

  it('has them while the section or the whole picture is shown, with none in the piece', async () => {
    const host = createTestHost()
    await call(host, 'show_visuals', { section: true })
    expect((await call(host, 'get_state')).visuals).toEqual({ count: 0, palette: DEFAULT_PALETTE, grain: 0.5, section: true, full: false, screen: false })
    await call(host, 'show_visuals', { section: false, full: true })
    expect((await call(host, 'get_state')).visuals).toMatchObject({ count: 0, full: true })
    await call(host, 'show_visuals', { full: false, screen: true })
    expect((await call(host, 'get_state')).visuals).toMatchObject({ count: 0, full: false, screen: true })
  })
})

describe('presets', () => {
  it('lists the presets of a style, and refuses to list every one', async () => {
    const host = createTestHost()
    const presets = await loadVisualPresets('melt')
    const { found, presets: listed } = await call(host, 'list_visual_presets', { kind: 'melt' })
    expect(found).toBe(presets.length)
    expect(listed).toEqual(
      presets.map(({ id, name, variation, what }) => ({ kind: 'melt', preset: id, name, variation: variation === 1 ? 'b' : 'a', what })),
    )
    expect(await refusal(host, 'list_visual_presets')).toMatch(/Give kind .* or both/)
    expect(await refusal(host, 'list_visual_presets', { kind: 'trails' })).toMatch(/is a bend and has no presets/)
    expect(await refusal(host, 'list_visual_presets', { kind: 'nope' })).toMatch(/no style or bend "nope"/)
  })

  it('finds presets by their words in every style, with those named so first, and lists only so many', async () => {
    const host = createTestHost()
    const words = await loadPresetWords()
    const one = words[words.length - 1]
    const answer = await call(host, 'list_visual_presets', { query: one.name })
    expect(answer.presets[0]).toMatchObject({ kind: one.style, preset: one.id })
    const many = await call(host, 'list_visual_presets', { query: 'a' })
    expect(many.found).toBeGreaterThanOrEqual(many.presets.length)
    expect(many.presets.length).toBeLessThanOrEqual(40)
    expect((await call(host, 'list_visual_presets', { query: 'zzz qqq' })).note).toMatch(/No preset has all of that/)
  })

  it('adds a style in a preset, in its variation and with its knobs', async () => {
    const host = createTestHost()
    const presets = await loadVisualPresets('melt')
    const preset = presets.find((entry) => entry.variation === 1 && typeof entry.size === 'number') ?? presets.find((entry) => entry.variation === 1)!
    const result = await call(host, 'add_visual', { kind: 'melt', preset: preset.id, knobs: [{ knob: 'level', value: 0.4 }] })
    expect(result.visuals[0]).toMatchObject({ kind: 'melt', variation: 'b', preset: preset.id, presetName: preset.name })
    expect(result.visuals[0].knobs.level).toEqual({ value: 0.4 })
    if (typeof preset.size === 'number') expect(result.visuals[0].knobs.size).toEqual({ value: preset.size })
    expect(await refusal(host, 'add_visual', { kind: 'melt', preset: preset.id, variation: 'a' })).toMatch(/is of variation b/)
    expect(await refusal(host, 'add_visual', { kind: 'melt', preset: 'nope' })).toMatch(/has no preset "nope"\. It has /)
    expect(await refusal(host, 'add_visual', { kind: 'trails', preset: preset.id })).toMatch(/has no presets/)
    expect(stored(host).list).toHaveLength(1)
  })

  it('draws a visual in a preset in one step, and takes it off again', async () => {
    const host = await drawn('melt')
    const [preset] = await loadVisualPresets('melt')
    const before = stored(host)
    const put = await call(host, 'update_visual', { visual: 1, preset: preset.id, knobs: [{ knob: 'glow', value: 0.2, follows: 'none' }] })
    expect(put.visuals[0]).toMatchObject({ preset: preset.id, knobs: { glow: { value: 0.2 } } })
    host.arrangement.undo()
    expect(stored(host)).toEqual(before)
    await call(host, 'update_visual', { visual: 1, preset: preset.id })
    const off = await call(host, 'update_visual', { visual: 1, preset: 'none' })
    expect(off.visuals[0].preset).toBeUndefined()
    // It is of its style: another style takes it off.
    await call(host, 'update_visual', { visual: 1, preset: preset.id })
    expect((await call(host, 'update_visual', { visual: 1, kind: 'dot-wall' })).visuals[0].preset).toBeUndefined()
    // And with another kind in the same call it is that kind's.
    expect(await refusal(host, 'update_visual', { visual: 1, kind: 'mirror', preset: preset.id })).toMatch(/no presets/)
    expect((await call(host, 'update_visual', { visual: 1, kind: 'melt', preset: preset.id })).visuals[0]).toMatchObject({ kind: 'melt', preset: preset.id })
  })

  it('gives a preset to no other style than the one it was asked for', async () => {
    const host = await drawn('melt')
    const [preset] = await loadVisualPresets('melt')
    // Run as it is, up to where it waits for the presets.
    const tool = visualTools.find((entry) => entry.name === 'update_visual')!
    const asked = Promise.resolve(tool.run({ visual: 1, preset: preset.id }, host)).catch((error: Error) => error.message)
    const now = host.arrangement.snapshot.visuals
    host.arrangement.setVisuals(setVisualKind(now, now.list[0].id, 'dot-wall'), 'Change')
    expect(await asked).toMatch(/became Dot wall meanwhile/)
    expect(stored(host).list[0]).not.toHaveProperty('preset')
  })
})

describe('looks of a style that are no preset\'s', () => {
  it('randomizes a visual in one step, each time as another variation of the same thing, and goes back by id', async () => {
    const host = await drawn('melt')
    const [preset] = await loadVisualPresets('melt')
    await call(host, 'update_visual', { visual: 1, preset: preset.id, knobs: [{ knob: 'level', value: 0.4 }] })
    const before = stored(host)
    const first = await call(host, 'randomize_visual', { visual: 1 })
    expect(first.visuals[0].preset).toBeUndefined()
    expect(first.visuals[0].look).toMatchObject({ name: first.name, id: first.look, saved: false })
    expect(first.visuals[0].knobs.level).toEqual({ value: 0.4 })
    host.arrangement.undo()
    expect(stored(host)).toEqual(before)
    host.arrangement.redo()
    const second = await call(host, 'randomize_visual', { visual: 1 })
    expect(second.look).not.toBe(first.look)
    expect((await call(host, 'list_visual_looks', { kind: 'melt' })).justMade.map((made: Row) => made.look)).toEqual(expect.arrayContaining([first.look, second.look]))
    const back = await call(host, 'update_visual', { visual: 1, look: first.look })
    expect(back.visuals[0].look).toMatchObject({ id: first.look })
    expect(await refusal(await drawn('trails'), 'randomize_visual', { visual: 1 })).toMatch(/only a style can be randomized/)
  })

  it('saves what a visual is drawn in, lists it, adds another in it and deletes it', async () => {
    const host = await drawn('melt')
    await call(host, 'randomize_visual', { visual: 1 })
    const kept = await call(host, 'save_visual_look', { visual: 1, name: 'Copper dusk', star: true })
    expect(kept).toMatchObject({ kind: 'melt', name: 'Copper dusk', starred: true })
    expect(stored(host).list[0].called).toBe('Copper dusk')
    const { saved } = await call(host, 'list_visual_looks')
    expect(saved).toEqual([{ look: kept.look, kind: 'melt', name: 'Copper dusk', variation: kept.variation, what: kept.what, starred: true }])
    const added = await call(host, 'add_visual', { kind: 'melt', look: kept.look })
    expect(added.visuals[1].look).toMatchObject({ id: kept.look, name: 'Copper dusk', saved: true })
    expect(await refusal(host, 'add_visual', { kind: 'dot-screen', look: kept.look })).toMatch(/a look is one style's/)
    expect(await refusal(host, 'update_visual', { visual: 1, look: kept.look, preset: 'none' })).toMatch(/preset or look, not both/)
    expect(await refusal(host, 'update_visual', { visual: 1, look: 'look-nope' })).toMatch(/There is no look/)
    expect(agentTool('delete_visual_look')?.consequential).toBe(true)
    expect(await call(host, 'delete_visual_look', { look: kept.look })).toMatchObject({ deleted: 'Copper dusk', left: 0 })
    expect(host.picks.getSnapshot().starred.size).toBe(0)
    expect((await call(host, 'get_visuals')).visuals[1].look).toMatchObject({ name: 'Copper dusk', saved: false })
  })

  it('saves a preset with the knobs turned on it, and a look made in this visit by its id', async () => {
    const host = await drawn('melt')
    const [preset] = await loadVisualPresets('melt')
    await call(host, 'update_visual', { visual: 1, preset: preset.id, knobs: [{ knob: 'size', value: 0.91, follows: 'none' }] })
    const kept = await call(host, 'save_visual_look', { visual: 1 })
    expect(kept.name).toBe(preset.name)
    expect(host.made.look(kept.look)!.look).toMatchObject({ variation: preset.variation, size: 0.91 })
    const made = await call(host, 'randomize_visual', { visual: 1 })
    const other = await call(host, 'save_visual_look', { look: made.look })
    expect(other.name).toBe(made.name)
    expect(await refusal(host, 'save_visual_look', { look: other.look })).toMatch(/saved already/)
    expect(await refusal(host, 'save_visual_look', {})).toMatch(/one of them/)
    expect((await call(host, 'list_visual_looks', { kind: 'melt' })).justMade.map((entry: Row) => entry.look)).not.toContain(made.look)
  })
})
