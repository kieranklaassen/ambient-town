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

  describe('where the cursor starts', () => {
    const CHORD_HARP = instrument('chord-harp', 'Chord Harp', ['Open fifths'])
    const HARP = instrument('harp', 'Harp', ['Nylon'])
    const STRINGS = instrument('strings', 'Chamber Strings', ['Slow dark bows', 'Slow swell', 'Fast bows'])
    const DUST = instrument('dust', 'Dust', ['Slow strings wide', 'Slow strings', 'Grain'])
    const among = (instruments: PickInstrument[], query: string, over: { filter?: SoundFilter; shownId?: string } = {}) =>
      soundResults({
        instruments,
        query,
        filter: over.filter ?? null,
        shownId: over.shownId ?? null,
        loadedId: 'sine',
        starred: new Set(),
        recent: [],
      })

    it('is the instrument whose name is what was typed, with the rows left in their order', () => {
      const harp = among([SINE, CHORD_HARP, HARP], ' HARP ')
      // Both have the word in their name and keep the list's order; the one named so is where the cursor goes.
      expect(names(harp.left)).toEqual(['Chord Harp', 'Harp', 'Sine'])
      expect(harp.shown).toBe(HARP)
      expect(presets(harp.own)).toEqual(['Harp · Nylon'])
      // Until the name is whole, the first that has what is typed.
      expect(among([SINE, CHORD_HARP, HARP], 'har').shown).toBe(CHORD_HARP)
      // A name of several words is the same name however its spaces and capitals were typed.
      expect(among([SINE, instrument('chords', 'Chord Harp Two', []), CHORD_HARP], 'chord  harp').shown).toBe(CHORD_HARP)
      // The instrument the person put the cursor on stays shown.
      expect(among([SINE, CHORD_HARP, HARP], 'harp', { shownId: 'chord-harp' }).shown).toBe(CHORD_HARP)
    })

    it('is the preset named as typed, where no instrument answers by name', () => {
      const slow = among([SINE, STRINGS, EMBER, DUST], 'Slow strings')
      // Chamber Strings leads the column with two presets that have a word each, and has none of that name.
      expect(names(slow.left.filter((row) => row.match))).toEqual(['Chamber Strings', 'Dust'])
      expect(slow.shown).toBe(DUST)
      // The presets keep their order too: the one named so is second, and the cursor starts there.
      expect(slow.own.map((row) => [row.preset, row.match])).toEqual([
        ['Slow strings wide', true],
        ['Slow strings', true],
        ['Grain', false],
      ])
      expect(slow.startAt).toBe(1)
      expect(presets(slow.others)).toEqual(['Chamber Strings · Slow dark bows', 'Chamber Strings · Slow swell'])
    })

    it('is the first preset found when none is named as typed, as before', () => {
      const slow = among([SINE, STRINGS, EMBER, DUST], 'slow')
      expect(slow.shown).toBe(STRINGS)
      expect(slow.startAt).toBe(0)
      // With the cursor put on another instrument, its own preset of that name and no other instrument's.
      const typed = among([SINE, STRINGS, EMBER, DUST], 'slow strings', { shownId: 'strings' })
      expect(typed.shown).toBe(STRINGS)
      expect(typed.startAt).toBe(0)
      // Nothing typed: the first preset; nothing found: none.
      expect(among([SINE, STRINGS], '', { shownId: 'strings' }).startAt).toBe(0)
      expect(among([SINE, STRINGS], 'qqzz').startAt).toBe(-1)
    })

    it('is no instrument when the search found nothing, unless the cursor was put on one that is listed', () => {
      // Not the first of the rows the search left under No match: Return there would load it.
      expect(among([SINE, STRINGS], 'qqzz').shown).toBeNull()
      expect(among([SINE, STRINGS], 'qqzz', { shownId: 'gone' }).shown).toBeNull()
      expect(among([SINE, STRINGS], 'qqzz', { shownId: 'strings' }).shown).toBe(STRINGS)
      // With nothing typed the first of the list is where the cursor starts, as before.
      expect(among([SINE, STRINGS], '', { shownId: 'gone' }).shown).toBe(SINE)
    })

    it('leaves an instrument found by name ahead of a preset named as typed', () => {
      // "glass" is in the name of Glass and is no instrument's whole preset name here; a preset called Glass would not take the cursor from it either.
      const glass = among([SINE, instrument('keys', 'Keys', ['Glass']), GLASS], 'glass')
      expect(glass.shown).toBe(GLASS)
      expect(glass.left[0].byName).toBe(true)
    })
  })
})
