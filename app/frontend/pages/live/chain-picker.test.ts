import { describe, expect, it } from 'vitest'

import { FACTORY_CHAIN_CATEGORIES } from '@kieranklaassen/live-mix/dsp'

import { MASTER_LIMITER } from '@/audio/arrangement-score'
import { CHAINS, type ChainPatch } from '@/audio/factory'

import { FOUND_GROUP, MADE_KIND, RECENT_GROUP, chainPicks, chainResults, chainStepsAdded, type ChainPick } from './chain-picker'
import { CHAIN_GROUPS_FOR } from './chain-rows'
import { chainKey } from './pick-prefs'

const MADE: ChainPatch = {
  id: 'made-dub-wash',
  name: 'Dub wash',
  description: 'Dark repeats into a plate.',
  category: 'delay',
  effects: [{ deviceId: 'tape-echo' }, { deviceId: 'plate-reverb' }],
}

const rows = chainPicks([MADE], [])
const NONE = { starred: new Set<string>(), recent: [] as string[] }
const ids = (found: { row: ChainPick }[]) => found.map((entry) => entry.row.patch.id)

describe('chainPicks', () => {
  it('lists the chains made here first, then the bank\'s, each with its effects by name', () => {
    expect(rows).toHaveLength(CHAINS.length + 1)
    expect(rows[0]).toMatchObject({ patch: MADE, made: true, kind: MADE_KIND, kindLabel: 'Made', pack: null })
    expect(rows[0].steps).toHaveLength(2)
    const plate = rows.find((row) => row.patch.id === 'long-plate')!
    expect(plate).toMatchObject({ made: false, kind: plate.patch.category, pack: null })
    expect(plate.kindLabel).toBe(FACTORY_CHAIN_CATEGORIES.find(({ id }) => id === plate.patch.category)!.label)
  })
})

describe('chainResults', () => {
  it('puts the made ones first, then the groups that suit the channel, then the others', () => {
    const { groups, shown, kinds } = chainResults({ rows, query: '', channel: 'sound', forChannel: true, context: 'all', kind: null, ...NONE })
    expect(groups[0]).toMatchObject({ key: MADE_KIND, label: 'Made' })
    expect(ids(groups[0].rows)).toEqual([MADE.id])
    // The groups that suit strokes come in the table's order and say so, and the others in the bank's.
    const lead = CHAIN_GROUPS_FOR.sound
    const present = new Set(CHAINS.map((chain) => chain.category))
    const others = FACTORY_CHAIN_CATEGORIES.map(({ id }) => id).filter((id) => present.has(id) && !lead.includes(id))
    expect(groups.slice(1).map((group) => group.key)).toEqual([...lead.filter((id) => present.has(id)), ...others].map((id) => `kind:${id}`))
    expect(groups.filter((group) => group.fits).map((group) => group.key)).toEqual(lead.filter((id) => present.has(id)).map((id) => `kind:${id}`))
    for (const group of groups.slice(1)) expect(group.rows.every((entry) => `kind:${entry.row.kind}` === group.key), group.key).toBe(true)
    // No chain is hidden, and each group is counted.
    expect(shown).toBe(rows.length)
    expect([...kinds.values()].reduce((sum, count) => sum + count, 0)).toBe(rows.length)
    expect(kinds.get(MADE_KIND)).toBe(1)
  })

  it('lists under the bank\'s groups, in its order, once For is off', () => {
    const { groups } = chainResults({ rows, query: '', channel: 'sound', forChannel: false, context: 'all', kind: null, ...NONE })
    const present = new Set(CHAINS.map((chain) => chain.category))
    expect(groups.map((group) => group.key)).toEqual([
      MADE_KIND,
      ...FACTORY_CHAIN_CATEGORIES.filter(({ id }) => present.has(id)).map(({ id }) => `kind:${id}`),
    ])
  })

  it('lists a search as one list, best match first, whatever the channel and the groups', () => {
    const search = (query: string, forChannel = true) =>
      chainResults({ rows, query, channel: 'sound', forChannel, context: 'all', kind: null, ...NONE })
    // The name typed leads, though chains of the groups that suit strokes have the words in what they say of themselves.
    const byName = search('long plate')
    expect(byName.groups.map((group) => group.key)).toEqual([FOUND_GROUP])
    expect(byName.groups[0].rows[0]).toEqual({ row: rows.find((row) => row.patch.id === 'long-plate') })
    expect(byName.groups[0].rows.length).toBe(byName.shown)
    expect(ids(search('long plate', false).groups[0].rows)).toEqual(ids(byName.groups[0].rows))
    // "tape echo" is in the made chain's effects, not in its name: the row names the effect that answered.
    const byEffect = search('tape echo').groups[0].rows.find((entry) => entry.row.patch === MADE)!
    expect(byEffect.step).toBe(rows[0].steps[0])
    // A chain with the words in its name stands before one found by an effect.
    const found = ids(search('tape echo').groups[0].rows)
    expect(found.indexOf('tape-echo-wash')).toBeLessThan(found.indexOf(MADE.id))
    expect(search('zzzzqqqq')).toMatchObject({ groups: [], shown: 0 })
  })

  it('narrows to one group, to the starred ones and to the recent ones', () => {
    const base = { rows, query: '', channel: 'instrument' as const, forChannel: true }
    const made = chainResults({ ...base, context: 'all', kind: MADE_KIND, ...NONE })
    expect(ids(made.groups.flatMap((group) => group.rows))).toEqual([MADE.id])
    // The counts of the other groups are of what the search and the first chips leave, not of the group picked.
    expect(made.kinds.get(CHAINS[0].category)).toBeGreaterThan(0)
    const starred = chainResults({ ...base, context: 'starred', kind: null, starred: new Set([chainKey('long-plate')]), recent: [] })
    expect(ids(starred.groups.flatMap((group) => group.rows))).toEqual(['long-plate'])
    // Recent is one list, newest first, of the chains among what was picked lately.
    const recent = chainResults({
      ...base,
      context: 'recent',
      kind: null,
      starred: new Set(),
      recent: [chainKey('long-plate'), 'device:tape-echo', chainKey(MADE.id), chainKey('tape-echo-wash')],
    })
    expect(recent.groups.map((group) => group.key)).toEqual([RECENT_GROUP])
    expect(ids(recent.groups[0].rows)).toEqual(['long-plate', MADE.id, 'tape-echo-wash'])
  })
})

describe('chainStepsAdded', () => {
  const ends = { ...MADE, effects: [{ deviceId: 'chorus' }, { deviceId: MASTER_LIMITER }] }
  const inside = { ...MADE, effects: [{ deviceId: MASTER_LIMITER }, { deviceId: 'chorus' }] }

  it('counts every effect, but the limiter a chain ends in where the master keeps its own last', () => {
    expect(chainStepsAdded(ends, false)).toBe(2)
    expect(chainStepsAdded(ends, true)).toBe(1)
    expect(chainStepsAdded(inside, true)).toBe(2)
    expect(chainStepsAdded(MADE, true)).toBe(2)
    // Only the master's kind of limiter is left out: one of another kind the chain ends in is counted.
    expect(chainStepsAdded({ ...MADE, effects: [{ deviceId: 'chorus' }, { deviceId: 'fet-limiter' }] }, true)).toBe(2)
  })
})
