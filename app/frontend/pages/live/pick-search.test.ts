import { describe, expect, it } from 'vitest'

import { matchRanges, queryWords, searchRows, searchScore } from './pick-search'

describe('pick-search', () => {
  it('splits a query into lower-case words', () => {
    expect(queryWords('  Glass  PAD ')).toEqual(['glass', 'pad'])
    expect(queryWords('   ')).toEqual([])
  })

  it('finds each word in a name and merges stretches that touch', () => {
    expect(matchRanges('Warm chorus pad', 'pad warm')).toEqual([
      [0, 4],
      [12, 15],
    ])
    expect(matchRanges('ValhallaVintageVerb', 'val valh')).toEqual([[0, 4]])
    expect(matchRanges('Tape Echo', 'glass')).toEqual([])
  })

  it('ranks a name that starts with the word over one that holds it, over a match elsewhere', () => {
    expect(searchScore({ name: 'Glass pad' }, 'glass')).toBe(0)
    expect(searchScore({ name: 'Slow glass' }, 'glass')).toBe(1)
    expect(searchScore({ name: 'Crystal pad', more: ['Glass'] }, 'glass')).toBe(2)
    expect(searchScore({ name: 'Tape Echo', more: ['Delay'] }, 'glass')).toBeNull()
    expect(searchScore({ name: 'Anything' }, '')).toBe(0)
  })

  it('needs every word, each from the name or the rest', () => {
    expect(searchScore({ name: 'Glass pad', more: ['Ember'] }, 'ember glass')).toBe(2)
    expect(searchScore({ name: 'Glass pad', more: ['Ember'] }, 'ember bell')).toBeNull()
  })

  it('returns the matches best first and otherwise in their own order', () => {
    const rows = [
      { name: 'Slow glass' },
      { name: 'Crystal pad', more: ['Glass'] },
      { name: 'Glass bell' },
      { name: 'Tine keys' },
      { name: 'Glass pad' },
    ]
    expect(searchRows(rows, 'glass').map((row) => row.name)).toEqual([
      'Glass bell',
      'Glass pad',
      'Slow glass',
      'Crystal pad',
    ])
    expect(searchRows(rows, '')).toEqual(rows)
  })
})
