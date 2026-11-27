// Looks of the visual styles that are no preset's: made by chance, saved, named, and put on a visual.

import { describe, expect, it, vi } from 'vitest'

import { addVisual, emptyVisualSet, loadVisualPresets, LOOK_NAME_MAX, setVisualKnob, setVisualPreset, type VisualLook, visualById, visualsFromJson, visualsToJson } from '@kieranklaassen/live-mix/visuals'

import { parseVisualDrag } from './visual-drag'
import {
  createFreshLooks,
  FRESH_KEPT,
  freeLookName,
  madeVisualLook,
  namedLook,
  randomLook,
  savedLookOf,
  withRandomLook,
  wornBy,
  wornName,
  type MadeVisualLook,
  type WornLook,
} from './visual-looks'

const lookOf = (called: string, light = 0.5): VisualLook => ({ variation: 1, called, size: 0.3, world: { light } })
const saved = (id: string, name: string, light = 0.5, kind = 'melt'): MadeVisualLook => ({ id: `look-${id}`, kind, name, look: lookOf(name, light) })
const PLAIN: WornLook = { kind: 'melt', variation: 0, preset: null, look: null }

describe('a saved look', () => {
  it('is read back from storage with its name, and left out where it is none', () => {
    const kept = saved('a', 'Copper dusk')
    expect(madeVisualLook(JSON.parse(JSON.stringify(kept)))).toEqual(kept)
    for (const wrong of [null, 'look', { ...kept, id: 'other' }, { ...kept, kind: 3 }, { ...kept, name: '  ' }, { ...kept, look: { variation: 0 } }]) {
      expect(madeVisualLook(wrong)).toBeNull()
    }
  })

  it('is found by its picture, under its name where two are one picture, and only in its own style', () => {
    const all = [saved('a', 'One'), saved('b', 'Two'), saved('c', 'Three', 0.2), saved('d', 'Four', 0.9, 'aurora')]
    expect(savedLookOf(all, 'melt', { world: { light: 0.5 } })?.name).toBe('One')
    expect(savedLookOf(all, 'melt', { world: { light: 0.5 }, called: 'two' })?.name).toBe('Two')
    expect(savedLookOf(all, 'melt', { world: { light: 0.9 } })).toBeNull()
  })

  it('takes a name no look of its style has', () => {
    const all = [saved('a', 'Copper dusk'), saved('b', 'Copper dusk 2')]
    expect(freeLookName(all, 'melt', 'Slow teal')).toBe('Slow teal')
    expect(freeLookName(all, 'melt', 'COPPER DUSK')).toBe('COPPER DUSK 3')
    expect(freeLookName(all, 'aurora', 'Copper dusk')).toBe('Copper dusk')
    expect(freeLookName([], 'melt', '   ')).toBe('Look')
    expect(freeLookName([saved('c', 'x'.repeat(LOOK_NAME_MAX))], 'melt', 'x'.repeat(LOOK_NAME_MAX)).length).toBeLessThanOrEqual(LOOK_NAME_MAX)
  })
})

describe('a look by chance', () => {
  it('is a variation of the same thing press after press, and of a saved look itself', async () => {
    const [preset] = await loadVisualPresets('melt')
    let count = 0
    const make = vi.fn(async () => lookOf(`Made ${(count += 1)}`, count / 10))
    const fresh = createFreshLooks()
    const worn = { ...PLAIN, variation: preset.variation, preset: preset.id }
    const first = (await randomLook(worn, [], fresh, make))!
    expect(make).toHaveBeenLastCalledWith({ kind: 'melt', base: preset, variation: preset.variation })
    const second = (await randomLook({ ...PLAIN, look: first }, [], fresh, make))!
    expect(make).toHaveBeenLastCalledWith({ kind: 'melt', base: preset, variation: 0 })
    const keeping = { id: 'look-a', kind: 'melt', name: 'Kept', look: second }
    await randomLook({ ...PLAIN, look: second }, [keeping], fresh, make)
    expect(make).toHaveBeenLastCalledWith({ kind: 'melt', base: second, variation: 0 })
    expect(fresh.getSnapshot().map((entry) => entry.id)).toEqual(['made-1', 'made-2', 'made-3'])
  })

  it('is made of a style alone, and the visit keeps only so many', async () => {
    const make = vi.fn(async () => lookOf('Made'))
    const fresh = createFreshLooks()
    expect(await randomLook({ ...PLAIN, kind: 'trails' }, [], fresh, make)).toBeNull()
    expect(make).not.toHaveBeenCalled()
    for (let count = 0; count < FRESH_KEPT + 3; count += 1) await randomLook(PLAIN, [], fresh, make)
    expect(fresh.getSnapshot()).toHaveLength(FRESH_KEPT)
    expect(fresh.getSnapshot().at(-1)!.id).toBe(`made-${FRESH_KEPT + 3}`)
  })

  it('keeps the knobs the person turned, and puts those that stand where what it was drawn in had put them', async () => {
    const [preset] = await loadVisualPresets('melt')
    for (const put of [null, preset, lookOf('Other')]) {
      const edit = addVisual(emptyVisualSet(), 'melt', {}, 0, put)
      const id = edit.visual!.id
      const look: VisualLook = { variation: 1, called: 'New', size: 0.11, colour: 0.77, world: { light: 0.3 } }
      const kept = put !== null && 'world' in put && !('id' in put) ? [{ id: 'look-a', kind: 'melt', name: 'Other', look: put }] : []
      const untouched = visualById(withRandomLook(edit.set, id, look, [], kept), id)!
      expect(untouched).toMatchObject({ variation: 1, called: 'New', world: { light: 0.3 } })
      expect(untouched.knobs.size.value).toBe(0.11)
      const turned = visualById(withRandomLook(setVisualKnob(edit.set, id, 'size', { value: 0.92 }), id, look, [], kept), id)!
      expect(turned.knobs.size.value).toBe(0.92)
      expect(turned.knobs.colour.value).toBe(0.77)
    }
  })

  it('goes with the piece, whole, and comes back as it was', () => {
    const edit = addVisual(emptyVisualSet(), 'melt', {}, 0, lookOf('Copper dusk'))
    const back = visualsFromJson(JSON.parse(JSON.stringify(visualsToJson(edit.set))))
    expect(back.list[0]).toEqual(edit.visual)
    const worn = wornBy(back.list[0])
    expect(worn).toMatchObject({ preset: null, look: { world: { light: 0.5 }, called: 'Copper dusk' } })
    expect(wornName(worn)).toBe('Copper dusk')
    const off = setVisualPreset(back, back.list[0].id, null)
    expect(off.list[0].world).toBeUndefined()
  })

  it('takes the name it is saved under, with nothing else of the visual changed', () => {
    const edit = addVisual(emptyVisualSet(), 'melt', {}, 0, lookOf('Copper dusk'))
    const set = setVisualKnob(edit.set, edit.visual!.id, 'glow', { value: 0.1 })
    const named = namedLook(set, edit.visual!.id, lookOf('Mine'))
    expect(named.list[0]).toEqual({ ...set.list[0], called: 'Mine' })
  })

  it('is carried by a drag, and one that cannot be read is dropped without the rest', () => {
    const payload = { kind: 'melt', variation: 1 as const, look: lookOf('Copper dusk'), name: 'Melt: Copper dusk' }
    expect(parseVisualDrag(JSON.stringify(payload))).toEqual(payload)
    const { look: _look, ...rest } = payload
    expect(parseVisualDrag(JSON.stringify({ ...payload, look: { variation: 1 } }))).toEqual(rest)
  })
})
