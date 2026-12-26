import { describe, expect, it } from 'vitest'

import { instrumentFamily, instrumentFamilyById } from '@/audio/families'

import { PLUGIN_FAMILY, firstWords, instrumentSections, pickFamilies, pickInstruments, soundResults, type PickInstrument, type SoundFilter } from './instrument-picker'
import { instrumentChoices } from './instrument-rack'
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

const find = (query: string, over: { filter?: SoundFilter; family?: string | null; shownId?: string | null; starred?: string[]; recent?: string[] } = {}) =>
  soundResults({
    instruments: ALL,
    query,
    filter: over.filter ?? null,
    family: over.family ?? null,
    shownId: over.shownId ?? null,
    loadedId: 'ember',
    starred: new Set(over.starred ?? []),
    recent: over.recent ?? [],
  })

const names = (rows: readonly { instrument: PickInstrument }[]) => rows.map((row) => row.instrument.name)
const presets = (rows: readonly { instrument: PickInstrument; preset: string }[]) =>
  rows.map((row) => `${row.instrument.name} · ${row.preset}`)

describe('firstWords', () => {
  it('is the first clause of what an instrument says of itself, whole', () => {
    expect(firstWords('Pure tones: the built-in sine voices.')).toBe('Pure tones')
    expect(firstWords('Breath shapes any sound. This makes its own swell.')).toBe('Breath shapes any sound')
    // A mark inside a figure ends nothing.
    expect(firstWords('A filter at 1.5 kHz that opens: slowly.')).toBe('A filter at 1.5 kHz that opens')
  })

  it('is nothing where the clause does not stand whole on two lines, or there is none', () => {
    expect(firstWords(`${'long '.repeat(20)}clause: the rest.`)).toBeNull()
    expect(firstWords('')).toBeNull()
  })

  it('has a few words for most of the instruments there are', () => {
    const all = instrumentChoices()
    const said = all.filter(({ description }) => firstWords(description) !== null)
    expect(said.length).toBeGreaterThan(all.length * 0.75)
  })
})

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

  it('lists only what was loaded lately, and only one family', () => {
    const recent = find('', { filter: 'recent', recent: [presetKey('bow', 'Cello')] })
    expect(names(recent.left)).toEqual(['Bow'])
    expect(presets(recent.own)).toEqual(['Bow · Cello'])
    expect(names(find('', { family: PLUGIN_FAMILY.id }).left)).toEqual(['Hosted Synth'])
  })

  it('counts each family by what the search and the chip leave, whichever family is listed', () => {
    const counts = (over: Parameters<typeof find>[1] = {}, query = '') => Object.fromEntries(find(query, over).families)
    // The stand-ins have no family of their own: they are under Other, and the plug-in under Plug-ins.
    expect(counts()).toEqual({ other: 4, plugin: 1 })
    expect(counts({ family: PLUGIN_FAMILY.id })).toEqual({ other: 4, plugin: 1 })
    // With a word typed only what answers it is counted.
    expect(counts({}, 'glass')).toEqual({ other: 3 })
    expect(counts({ filter: 'starred', starred: [deviceKey('native:x')] })).toEqual({ plugin: 1 })
  })

  it('searches inside the family that is on, and says how much of it answers', () => {
    const under = find('glass', { family: 'other' })
    expect(names(under.left)).toEqual(['Glass', 'Ember', 'Bow', 'Sine'])
    expect([under.instrumentCount, under.presetCount]).toEqual([1, 5])
    const none = find('glass', { family: PLUGIN_FAMILY.id })
    expect(names(none.left)).toEqual(['Hosted Synth'])
    expect(none.left[0].match).toBe(false)
    expect([none.instrumentCount, none.presetCount]).toEqual([0, 0])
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

describe('the instruments under their families', () => {
  // The app's own instruments as the picker lists them, with no engine: the families come from the bank.
  const listed = pickInstruments(instrumentChoices(), null)
  const results = (query: string, filter: SoundFilter = null) =>
    soundResults({ instruments: listed, query, filter, shownId: null, loadedId: 'sine', starred: new Set(), recent: [] })

  it('has a column of the families beside the list, in the order of its heads', () => {
    const heads = instrumentSections(results('').left, false)
    const families = pickFamilies(listed)
    expect(families.map(({ id, label }) => [id, label])).toEqual(heads.map(({ key, label }) => [key, label]))
    // Each says how many instruments are under it.
    expect(families.map(({ id }) => results('').families.get(id))).toEqual(heads.map(({ rows }) => rows.length))
    expect(pickFamilies(ALL)).toEqual([{ id: 'other', label: 'Other' }, expect.objectContaining({ id: PLUGIN_FAMILY.id, label: 'Plug-ins' })])
  })

  it('lists them family by family in the bank’s order, the sine first and the drums last', () => {
    const sections = instrumentSections(results('').left, false)
    expect(sections.map((section) => section.label)).toEqual([
      'Pads', 'Keys', 'Bass', 'Bells', 'Strings', 'Plucked', 'Wind', 'Voices', 'Organs', 'Drones', 'Textures', 'Drums',
    ])
    expect(sections.reduce((count, section) => count + section.rows.length, 0)).toBe(listed.length)
    expect(sections[0].rows[0].instrument.id).toBe('sine')
    const drums = sections.find((section) => section.key === 'drum')!
    expect(names(drums.rows)).toEqual(['Club Kit', 'Drum Kit', 'Glitch Kit', 'Struck Filters'])
    // Inside a family the order is the list's own: by name.
    for (const section of sections) {
      const rest = names(section.rows).filter((name) => name !== 'Sine')
      expect(rest, section.label).toEqual([...rest].sort((a, b) => a.localeCompare(b)))
      for (const row of section.rows) expect(row.instrument.family?.id).toBe(section.key)
    }
    // The rows are in the order the heads are drawn in, so the arrow keys walk the column as it reads.
    expect(sections.flatMap((section) => section.rows)).toEqual(results('').left)
  })

  it('finds the drums by drums and by beat, which none is named', () => {
    for (const typed of ['drums', 'beat', 'percussion', 'DRUMS']) {
      const found = results(typed)
      const matched = found.left.filter((row) => row.match && row.byFamily)
      expect(names(matched), typed).toEqual(['Club Kit', 'Drum Kit', 'Glitch Kit', 'Struck Filters'])
      expect(found.shown?.id, typed).toBe('club-kit')
      // Percussion is asked of one more, which is a hand drum when it is set so: after them.
      const byWord = found.left.filter((row) => row.byWord)
      expect(names(byWord), typed).toEqual(typed === 'percussion' ? ['Two Gates'] : [])
      expect(found.instrumentCount, typed).toBe(4 + byWord.length)
    }
    // "drum" is in two names too: the ones named so lead the three found by their family alone.
    const drum = results('drum')
    expect(names(drum.left.slice(0, 5))).toEqual(['Drum Kit', 'Night Drum', 'Club Kit', 'Glitch Kit', 'Struck Filters'])
    expect(drum.left.slice(0, 5).map((row) => row.byFamily)).toEqual([undefined, undefined, true, true, true])
    const [match, rest] = instrumentSections(drum.left, true)
    expect([match.key, rest.key]).toEqual(['match', 'rest'])
    expect(names(match.rows).slice(0, 5)).toEqual(['Drum Kit', 'Night Drum', 'Club Kit', 'Glitch Kit', 'Struck Filters'])
  })

  it('finds a family’s instruments after the ones named by the word, each in the list’s own order', () => {
    // "piano" is a word the keys go by, and the name of three instruments: one of them is filed under Pads.
    const piano = results('piano')
    const answering = piano.left.filter((row) => row.byName)
    const named = answering.filter((row) => !row.byFamily)
    const family = answering.filter((row) => row.byFamily)
    expect(names(named)).toEqual(['Felt Piano', 'Magnet Piano', 'Prepared Piano'])
    expect(instrumentFamily('magnet-piano')?.id).toBe('pad')
    expect(family.length).toBeGreaterThan(0)
    for (const row of family) {
      expect(row.instrument.name.toLowerCase()).not.toContain('piano')
      expect(row.instrument.family?.id).toBe('keys')
    }
    // The named ones lead, then the rest of the family, and the first of them all is where the cursor starts.
    expect(names(piano.left.slice(0, answering.length))).toEqual([...names(named), ...names(family)])
    expect(piano.shown?.id).toBe('felt-piano')
    // Every instrument of a family answers its word, named so or not, and none of another family does by its family.
    const bass = results('bass').left.filter((row) => row.byName)
    expect(bass.map((row) => row.instrument.id).sort()).toEqual(
      listed.filter((instrument) => instrumentFamily(instrument.id)?.id === 'bass').map((instrument) => instrument.id).sort(),
    )
    // The Presets chip searches preset names alone: a family finds no instrument there.
    expect(results('drums', 'presets').left.filter((row) => row.byName)).toEqual([])
  })

  it('lists a plug-in under Plug-ins after the families, and one with no family last', () => {
    const hosted = { id: 'native:synth', name: 'A Hosted Synth', description: 'A plug-in.' }
    const unknown = { id: 'not-in-the-bank', name: 'Aardvark', description: 'No preset of it is in the bank.' }
    const picked = pickInstruments([...instrumentChoices(), hosted, unknown], null)
    expect(picked.slice(-2).map((instrument) => [instrument.id, instrument.family?.id])).toEqual([
      ['native:synth', PLUGIN_FAMILY.id],
      ['not-in-the-bank', undefined],
    ])
    const sections = instrumentSections(
      soundResults({ instruments: picked, query: '', filter: null, shownId: null, starred: new Set(), recent: [] }).left,
      false,
    )
    expect(sections.slice(-3).map((section) => [section.key, section.label])).toEqual([
      ['drum', 'Drums'],
      ['plugin', 'Plug-ins'],
      ['other', 'Other'],
    ])
  })

  it('keeps one head, Instruments, over rows that were given no family', () => {
    expect(instrumentSections(find('').left, false).map((section) => [section.key, section.label, section.rows.length])).toEqual([
      ['all', 'Instruments', 5],
    ])
    expect(instrumentSections([], false)).toEqual([])
  })
})

describe('where the cursor starts on a family’s word', () => {
  const of = (id: string, name: string, family: string, presets: string[]): PickInstrument => ({
    ...instrument(id, name, presets),
    family: instrumentFamilyById(family)!,
  })
  // In the list's own order: by name, the sine first.
  const LISTED = [
    of('sine', 'Sine', 'pad', []),
    of('bow', 'Bow', 'string', ['Beating strings', 'Cello']),
    of('clarinet', 'Clarinet', 'wind', ['Low reed']),
    of('drum-kit', 'Drum Kit', 'drum', ['Felt kit']),
    of('ember', 'Ember', 'pad', ['Warm pad', 'Brass', 'Keys']),
    of('felt-piano', 'Felt Piano', 'keys', ['Soft']),
    of('glitch-kit', 'Glitch Kit', 'drum', ['Faults']),
  ]
  const search = (query: string, loadedId = 'sine') =>
    soundResults({ instruments: LISTED, query, filter: null, shownId: null, loadedId, starred: new Set(), recent: [] })
  const cursor = (query: string, loadedId?: string) => {
    const found = search(query, loadedId)
    const at = [...found.own, ...found.others][found.startAt]
    return found.onPreset && at ? `${at.instrument.name} · ${at.preset}` : (found.shown?.name ?? null)
  }

  it('is on an instrument of the family that is not playing yet, so that Return loads one', () => {
    // The sine leads the pads and is what a new piece plays: Return on it would do nothing.
    expect(names(search('pad').left.filter((row) => row.byFamily))).toEqual(['Sine', 'Ember'])
    expect(cursor('pad')).toBe('Ember')
    expect(cursor('pad', 'ember')).toBe('Sine')
    expect(cursor('beat')).toBe('Drum Kit')
    expect(cursor('beat', 'drum-kit')).toBe('Glitch Kit')
    expect(cursor('drums')).toBe('Drum Kit')
    // A family of one that plays: the cursor is on it, as on any instrument found that plays.
    expect(cursor('wind', 'clarinet')).toBe('Clarinet')
  })

  it('is on a preset named just as typed before an instrument found by its family alone', () => {
    // Brass is a word the wind goes by and Keys the name of a family: each is a preset's whole name too.
    expect(cursor('brass')).toBe('Ember · Brass')
    expect(cursor('keys')).toBe('Ember · Keys')
    // The family still leads the instruments, over the one whose preset was found.
    expect(names(search('brass').left.slice(0, 2))).toEqual(['Clarinet', 'Ember'])
    // A preset that only has the word is not that: "beat" is the kits, not Beating strings.
    expect(search('beat').onPreset).toBe(false)
    // An instrument found by its own name comes before either.
    expect(cursor('ember')).toBe('Ember')
    expect(search('bow').onPreset).toBe(false)
  })

  it('lists the presets of other instruments in the order the instruments stand in, family by family, while nothing is typed', () => {
    const kept = [presetKey('clarinet', 'Low reed'), presetKey('felt-piano', 'Soft'), presetKey('ember', 'Warm pad')]
    const starred = soundResults({ instruments: LISTED, query: '', filter: 'starred', shownId: null, loadedId: 'sine', starred: new Set(kept), recent: [] })
    // By name the clarinet is before the piano; by family the pads, the keys, then the wind.
    expect(names(starred.left)).toEqual(['Ember', 'Felt Piano', 'Clarinet'])
    expect(presets(starred.own)).toEqual(['Ember · Warm pad'])
    expect(presets(starred.others)).toEqual(['Felt Piano · Soft', 'Clarinet · Low reed'])
  })

  it('is on the first preset found when no instrument answers by name or family', () => {
    expect(cursor('cello')).toBe('Bow · Cello')
    expect(search('cello').onPreset).toBe(true)
  })
})
