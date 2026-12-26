import { describe, expect, it } from 'vitest'

import { DEVICE_CATEGORIES } from '@kieranklaassen/live-mix'
import { STOCK_WASM_DEVICES } from '@kieranklaassen/live-mix/dsp'
import { isInsertDevice } from '@kieranklaassen/live-mix/react'

import { DEVICE_CHANNELS } from './device-strip'
import { queryWords } from './pick-search'
import { CHANNEL_FITS, effectResults, effectRows, findEffects, type EffectContext } from './effect-picker'
import { deviceKey } from './pick-prefs'

// The library's own effects: what the picker lists in a browser tab.
const ROWS = effectRows(STOCK_WASM_DEVICES.filter(isInsertDevice))
const ids = (rows: readonly { id: string }[]) => rows.map((row) => row.id)

const results = (
  over: Partial<Parameters<typeof effectResults>[0]> & { context?: EffectContext } = {},
) =>
  effectResults({
    rows: ROWS,
    query: '',
    channel: 'master',
    forChannel: true,
    context: 'all',
    kind: null,
    inPiece: new Set(),
    starred: new Set(),
    recent: [],
    ...over,
  })

describe('CHANNEL_FITS', () => {
  it('names kinds the kit has, for every channel, and never the instruments', () => {
    const kinds = new Set(DEVICE_CATEGORIES.map((category) => category.id))
    for (const { id } of DEVICE_CHANNELS) {
      expect(CHANNEL_FITS[id].length, id).toBeGreaterThan(0)
      for (const kind of CHANNEL_FITS[id]) {
        expect(kinds.has(kind), `${id}: ${kind}`).toBe(true)
        expect(kind).not.toBe('instrument')
      }
    }
  })

  it('finds a channel for every kind of effect the library has', () => {
    const fitted = new Set(DEVICE_CHANNELS.flatMap(({ id }) => CHANNEL_FITS[id]))
    const kinds = new Set(ROWS.map((row) => row.category))
    // Hosted plug-ins and whatever the kit files under "other" say nothing about where they belong.
    for (const kind of ['plugin', 'other'] as const) kinds.delete(kind)
    expect([...kinds].filter((kind) => !fitted.has(kind))).toEqual([])
  })
})

describe('effectRows', () => {
  it('lists every effect once, in the kit’s order, with its kind, controls and presets', () => {
    expect(ROWS).toHaveLength(STOCK_WASM_DEVICES.filter(isInsertDevice).length)
    expect(new Set(ids(ROWS)).size).toBe(ROWS.length)
    const order = DEVICE_CATEGORIES.map((category) => category.label)
    const places = ROWS.map((row) => order.indexOf(row.kind))
    expect(places).toEqual([...places].sort((a, b) => a - b))
    const shimmer = ROWS.find((row) => row.id === 'shimmer')!
    expect(shimmer).toMatchObject({ name: 'Shimmer', kind: 'Reverb', plugin: false, format: null, maker: null })
    expect(shimmer.controls).toContain('Mix')
    expect(shimmer.presets.length).toBeGreaterThan(0)
    // A row says what the library says of its device, and nothing where the library has no sentence.
    for (const row of ROWS) {
      const descriptor = STOCK_WASM_DEVICES.find((device) => device.id === row.id)!
      expect(row.description, row.id).toBe(descriptor.description ?? null)
    }
    expect(effectRows([{ ...STOCK_WASM_DEVICES.find(isInsertDevice)!, description: undefined }])[0].description).toBeNull()
  })
})

describe('findEffects', () => {
  it('finds everything for an empty search', () => {
    expect(findEffects(ROWS, '')).toEqual({ named: ROWS, deep: [] })
  })

  it('finds by name first, best first, and by kind', () => {
    const { named } = findEffects(ROWS, 'tape')
    // The name that is the word leads, then the names that start with it, in the list's order.
    expect(ids(named).slice(0, 3)).toEqual(['tape', 'tape-echo', 'tape-loop'])
    // Every reverb, and De-reverb, which takes one out and has the word in its name.
    const reverbs = ids(ROWS.filter((row) => row.kind === 'Reverb' || row.id === 'de-reverb'))
    expect(ids(findEffects(ROWS, 'reverb').named).sort()).toEqual([...reverbs].sort())
  })

  it('finds an effect by a control or a preset of its own, and says which', () => {
    const { named, deep } = findEffects(ROWS, 'feedback')
    expect(named).toEqual([])
    // Most have a Feedback control. One with none is found by a preset named for it, as Haze is.
    expect(deep.some(({ found }) => found!.where === 'control')).toBe(true)
    for (const { row, found } of deep) {
      expect(found!.text.toLowerCase()).toContain('feedback')
      expect(found!.where === 'control' ? row.controls : row.presets, row.id).toContain(found!.text)
      // A control leads: a preset is named only where no control answers.
      if (found!.where === 'preset') expect(row.controls.join(' ').toLowerCase(), row.id).not.toContain('feedback')
    }
    const byPreset = findEffects(ROWS, 'three heads').deep.find((entry) => entry.row.id === 'tape-echo')
    expect(byPreset?.found).toEqual({ where: 'preset', text: 'Three heads' })
  })

  it('names the preset that holds every typed word, not the first that holds one of them', () => {
    const found = (query: string, name: string) =>
      findEffects(ROWS, query).deep.find((entry) => entry.row.name === name)?.found
    // "Dark hall" comes first among the Ether's presets and has the first word only.
    expect(found('dark infinite', 'Ether Reverb')).toEqual({ where: 'preset', text: 'Dark infinite' })
    expect(found('slow lurch', 'Analog Delay')).toEqual({ where: 'preset', text: 'Slow lurch' })
    // Every preset of two words or more, typed whole: what its effect is said to be found by has all of them.
    let tried = 0
    for (const row of ROWS) {
      const lead = `${row.name} ${row.kind}`.toLowerCase()
      for (const preset of row.presets) {
        const words = queryWords(preset)
        const entry = words.length < 2 ? undefined : findEffects(ROWS, preset).deep.find((each) => each.row === row)
        if (!entry) continue
        tried += 1
        for (const word of words.filter((each) => !lead.includes(each)))
          expect(entry.found!.text.toLowerCase(), `${row.id}: ${preset}`).toContain(word)
      }
    }
    expect(tried).toBeGreaterThan(40)
    // One word is answered as before: a control before a preset, and of two the earlier.
    expect(found('three', 'Tape Echo')).toEqual({ where: 'preset', text: 'Three heads' })
  })

  it('finds nothing for a word nothing has', () => {
    expect(findEffects(ROWS, 'zzzz')).toEqual({ named: [], deep: [] })
  })
})

describe('effectResults', () => {
  it('puts the kinds that suit the channel first and the others under them, hiding nothing', () => {
    const { groups, shown } = results({ channel: 'master' })
    const fits = new Set<string>(CHANNEL_FITS.master)
    // Each kind under its own name: the ones that suit a master lead, in the order of the table, and say so.
    const leads = groups.filter((group) => group.fits)
    expect(groups.slice(0, leads.length)).toEqual(leads)
    expect(leads.map((group) => group.rows[0].row.category)).toEqual(CHANNEL_FITS.master.filter((category) => ROWS.some((row) => row.category === category)))
    for (const group of groups) {
      expect(new Set(group.rows.map(({ row }) => row.kind)), group.label).toEqual(new Set([group.label]))
      expect(fits.has(group.rows[0].row.category), group.label).toBe(group.fits)
    }
    expect(new Set(groups.map((group) => group.label)).size).toBe(groups.length)
    expect(shown).toBe(ROWS.length)
    expect(groups.reduce((sum, group) => sum + group.rows.length, 0)).toBe(ROWS.length)
    // Another channel, another first kind.
    expect(results({ channel: 'instrument' }).groups[0].rows[0].row.category).toBe(CHANNEL_FITS.instrument[0])
  })

  it('keeps what suits the channel in one group while a word is typed or only a few are listed: best match first, whatever its kind', () => {
    const searched = results({ channel: 'master', query: 'comp' }).groups
    expect(searched[0]).toMatchObject({ key: 'fits', label: 'Fits a master' })
    const other = ROWS.find((row) => !CHANNEL_FITS.instrument.includes(row.category))!
    const few = results({ channel: 'instrument', context: 'piece', inPiece: new Set(['chorus', other.id]) }).groups
    expect(few.map((group) => group.label)).toEqual(['Fits keys', 'Everything else'])
    expect(few.map((group) => ids(group.rows.map((entry) => entry.row)))).toEqual([['chorus'], [other.id]])
  })

  it('lists the effects under their kinds once "For" is off', () => {
    const { groups } = results({ forChannel: false })
    expect(groups.map((group) => group.label)).toEqual([...new Set(ROWS.map((row) => row.kind))])
    expect(groups.find((group) => group.label === 'Delay')!.rows.every(({ row }) => row.category === 'delay')).toBe(true)
  })

  it('counts each kind for the search and the filter, before a kind narrows the rows', () => {
    const { kinds } = results({ query: 'tape' })
    // The two tape delays, Two Echoes, which is asked for by tape, and Analog Delay, which has a tape preset.
    expect(kinds.get('Delay')).toBe(4)
    // Tape itself, and Patina and Noise Floor, which have tape among their media.
    expect(kinds.get('Texture')).toBe(3)
    const narrowed = results({ query: 'tape', kind: 'Texture' })
    expect(narrowed.shown).toBe(3)
    // The counts are still those of the search, so another kind can be gone to.
    expect(narrowed.kinds.get('Delay')).toBe(4)
  })

  it('keeps what only a control or preset answers in a group of its own, last', () => {
    const { groups } = results({ query: 'feedback' })
    expect(groups.map((group) => group.key)).toEqual(['deep'])
    // The group says where its rows were found: the one place when it is one, both when it is both.
    const byControl = ROWS.filter((row) => row.controls.some((control) => control.toLowerCase().includes('feedback')))
    const byPreset = ROWS.filter((row) => !byControl.includes(row))
    expect(results({ query: 'feedback', rows: byControl }).groups[0].label).toBe('Found in a control')
    expect(results({ query: 'feedback', rows: byPreset }).groups[0].label).toBe('Found in a preset')
    expect(groups[0].label).toBe('Found in a control or preset')
  })

  it('narrows to what the piece uses, what is starred and what was picked lately', () => {
    const inPiece = new Set(['shimmer', 'tape'])
    expect(ids(results({ context: 'piece', inPiece }).groups.flatMap((g) => g.rows).map((e) => e.row)).sort()).toEqual([
      'shimmer',
      'tape',
    ])
    const starred = new Set([deviceKey('chorus')])
    expect(results({ context: 'starred', starred }).shown).toBe(1)
    expect(results({ context: 'starred' }).shown).toBe(0)
    expect(results({ context: 'recent', recent: [deviceKey('tape'), 'sound:7'] }).shown).toBe(1)
    // The library's own are all built in; no plug-in is among them.
    expect(results({ context: 'builtin' }).shown).toBe(ROWS.length)
    expect(results({ context: 'format:VST3' }).shown).toBe(0)
  })
})
