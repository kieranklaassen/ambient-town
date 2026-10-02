import { describe, expect, it } from 'vitest'

import { soundResults, type PickInstrument, type SoundFilter } from './instrument-picker'
import { deviceKey, presetKey } from './pick-prefs'

const instrument = (id: string, name: string, presets: string[], plugin = false): PickInstrument => ({
  id,
  name,
  description: `${name}.`,
  presets,
  plugin,
})

const SINE = instrument('sine', 'Sine', [])
const BOW = instrument('bow', 'Bow', ['Glass bow', 'Cello'])
const EMBER = instrument('ember', 'Ember', ['Warm pad', 'Glass pad', 'Glass pluck'])
const GLASS = instrument('glass', 'Glass', ['Glass bell', 'Vibes', 'Slow glass'])
const HOSTED = instrument('native:x', 'Hosted Synth', [], true)
const ALL = [SINE, BOW, EMBER, GLASS, HOSTED]

const find = (query: string, over: { filter?: SoundFilter; shownId?: string | null; starred?: string[]; recent?: string[] } = {}) =>
  soundResults({
    instruments: ALL,
    query,
    filter: over.filter ?? null,
    shownId: over.shownId ?? null,
    loadedId: 'ember',
    starred: new Set(over.starred ?? []),
    recent: over.recent ?? [],
  })

const names = (rows: readonly { instrument: PickInstrument }[]) => rows.map((row) => row.instrument.name)
const presets = (rows: readonly { instrument: PickInstrument; preset: string }[]) =>
  rows.map((row) => `${row.instrument.name} · ${row.preset}`)

describe('soundResults', () => {
  it('with nothing typed lists every instrument in order and counts instruments and presets together', () => {
    const all = find('', { shownId: 'ember' })
    expect(names(all.left)).toEqual(['Sine', 'Bow', 'Ember', 'Glass', 'Hosted Synth'])
    expect(all.left.every((row) => row.match)).toBe(true)
    expect(all.shown).toBe(EMBER)
    expect(presets(all.own)).toEqual(['Ember · Warm pad', 'Ember · Glass pad', 'Ember · Glass pluck'])
    expect(all.others).toEqual([])
    expect([all.instrumentCount, all.presetCount, all.total]).toEqual([5, 8, 13])
  })

  it('searches instruments and presets together: by name first, then by how many presets answer', () => {
    const glass = find('glass')
    // Glass by its own name; then Ember with two presets, then Bow with one; the rest do not match.
    expect(names(glass.left)).toEqual(['Glass', 'Ember', 'Bow', 'Sine', 'Hosted Synth'])
    expect(glass.left.map((row) => row.match)).toEqual([true, true, true, false, false])
    expect(glass.left.map((row) => row.found)).toEqual([2, 2, 1, 0, 0])
    expect(glass.left[0].byName).toBe(true)
    expect(glass.left[1].byName).toBe(false)
    // The first of the left column is shown: its matches lead, the rest of its presets follow.
    expect(glass.shown).toBe(GLASS)
    expect(glass.own.map((row) => [row.preset, row.match])).toEqual([
      ['Glass bell', true],
      ['Slow glass', true],
      ['Vibes', false],
    ])
    expect(presets(glass.others)).toEqual(['Bow · Glass bow', 'Ember · Glass pad', 'Ember · Glass pluck'])
    // One instrument and five presets answer, of thirteen things in all.
    expect([glass.instrumentCount, glass.presetCount, glass.total]).toEqual([1, 5, 13])
  })

  it('puts the instrument that plays first among those with as many presets found', () => {
    const pad = soundResults({
      instruments: [instrument('a', 'Alto', ['Soft pad']), EMBER],
      query: 'pad',
      filter: null,
      shownId: null,
      loadedId: 'ember',
      starred: new Set(),
      recent: [],
    })
    // Ember has two; with one each the one that plays would still lead.
    expect(names(pad.left)).toEqual(['Ember', 'Alto'])
    const one = soundResults({
      instruments: [instrument('a', 'Alto', ['Warm keys']), EMBER],
      query: 'warm',
      filter: null,
      shownId: null,
      loadedId: 'ember',
      starred: new Set(),
      recent: [],
    })
    expect(names(one.left)).toEqual(['Ember', 'Alto'])
  })

  it('finds a preset by words of its own name and its instrument’s together', () => {
    const both = find('ember warm')
    expect(names(both.left.filter((row) => row.match))).toEqual(['Ember'])
    expect(both.own.filter((row) => row.match).map((row) => row.preset)).toEqual(['Warm pad'])
    // The instrument's name alone is not a preset found.
    expect(find('ember').presetCount).toBe(0)
  })

  it('shows another instrument when the cursor is put on it', () => {
    const glass = find('glass', { shownId: 'ember' })
    expect(glass.shown).toBe(EMBER)
    expect(glass.own.filter((row) => row.match).map((row) => row.preset)).toEqual(['Glass pad', 'Glass pluck'])
    expect(presets(glass.others)).toEqual(['Bow · Glass bow', 'Glass · Glass bell', 'Glass · Slow glass'])
  })

  it('searches only instruments, or only presets, with their chips', () => {
    const instruments = find('glass', { filter: 'instruments' })
    expect(names(instruments.left.filter((row) => row.match))).toEqual(['Glass'])
    expect(instruments.others).toEqual([])
    expect([instruments.instrumentCount, instruments.presetCount]).toEqual([1, 0])
    const only = find('glass', { filter: 'presets' })
    expect(only.left[0].byName).toBe(false)
    expect([only.instrumentCount, only.presetCount]).toEqual([0, 5])
  })

  it('lists only what is starred, with the instrument a starred preset belongs to', () => {
    const starred = find('', { filter: 'starred', starred: [presetKey('ember', 'Glass pad'), deviceKey('sine'), 'device:shimmer'] })
    expect(names(starred.left)).toEqual(['Sine', 'Ember'])
    expect(starred.shown).toBe(SINE)
    expect(starred.own).toEqual([])
    expect(presets(starred.others)).toEqual(['Ember · Glass pad'])
    // One instrument and one preset are starred; Ember is there for its preset.
    expect([starred.instrumentCount, starred.presetCount]).toEqual([1, 1])
    expect(find('', { filter: 'starred' }).left).toEqual([])
  })

  it('lists only what was loaded lately, and only the plug-ins', () => {
    const recent = find('', { filter: 'recent', recent: [presetKey('bow', 'Cello')] })
    expect(names(recent.left)).toEqual(['Bow'])
    expect(presets(recent.own)).toEqual(['Bow · Cello'])
    expect(names(find('', { filter: 'plugins' }).left)).toEqual(['Hosted Synth'])
  })
})
