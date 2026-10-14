import { describe, expect, it } from 'vitest'

import { NO_TAGS, TAG_COLOURS, TAG_COLOUR_LABELS, coloursAmong, fileTags, hasColour, hasTag, sameTags, tagColours, tagDots, tagsBySound, tagsInShort, tagsLine, type FileTag } from './file-tags'

const RED: FileTag = { name: 'Red', colour: 'red' }
const KEEP: FileTag = { name: 'Keepers', colour: 'blue' }
const PLAIN: FileTag = { name: 'To sort', colour: null }

describe('what the shell says a file’s tags are', () => {
  it('is taken as tags: a name, and a colour where it is one of the seven', () => {
    expect(fileTags([{ name: 'Red', colour: 'red' }, { name: 'To sort', colour: null }, { name: 'Odd', colour: 'pink' }, { name: 'Bare' }])).toEqual([
      RED,
      PLAIN,
      { name: 'Odd', colour: null },
      { name: 'Bare', colour: null },
    ])
  })

  it('leaves out what is no tag, and is none for what is no list', () => {
    expect(fileTags([null, 7, 'Red', { colour: 'red' }, { name: '   ', colour: 'red' }, { name: 5 }, RED])).toEqual([RED])
    for (const said of [undefined, null, 'Red', { name: 'Red', colour: 'red' }, 3]) expect(fileTags(said)).toEqual([])
  })

  it('is a handful at most, each name of a length a title can carry', () => {
    const many = fileTags(Array.from({ length: 40 }, (_, index) => ({ name: `Tag ${index}`, colour: 'green' })))
    expect(many).toHaveLength(12)
    expect(fileTags([{ name: `  ${'x'.repeat(200)}  `, colour: null }])[0].name).toHaveLength(80)
  })

  it('has a label for every colour', () => {
    expect(TAG_COLOURS.map((colour) => TAG_COLOUR_LABELS[colour])).toEqual(['Red', 'Orange', 'Yellow', 'Green', 'Blue', 'Purple', 'Gray'])
  })
})

describe('the dots a row shows', () => {
  it('are the colours of its tags, each once, in the order they were given', () => {
    expect(tagColours([RED, PLAIN, KEEP, { name: 'Also red', colour: 'red' }])).toEqual(['red', 'blue'])
    expect(tagColours(undefined)).toEqual([])
    expect(tagColours([PLAIN])).toEqual([])
  })

  it('are three at most: the ones given last', () => {
    const five: FileTag[] = (['red', 'orange', 'yellow', 'green', 'blue'] as const).map((colour) => ({ name: colour, colour }))
    expect(tagDots(five)).toEqual(['yellow', 'green', 'blue'])
    expect(tagDots([RED])).toEqual(['red'])
    expect(tagDots(undefined)).toEqual([])
    expect(tagDots([])).toEqual([])
  })

  it('are one hollow dot for a file whose tags have no colour, and its colours alone where it has any', () => {
    expect(tagDots([PLAIN])).toEqual(['none'])
    expect(tagDots([PLAIN, { name: 'Later', colour: null }])).toEqual(['none'])
    expect(tagDots([PLAIN, RED])).toEqual(['red'])
  })

  it('come with the names in words, for the row’s title', () => {
    expect(tagsLine([RED, KEEP, PLAIN])).toBe('Red, Keepers, To sort')
    expect(tagsLine(undefined)).toBe('')
  })

  it('come in short for the info view: the first four, a long name cut, and how many more', () => {
    expect(tagsInShort([RED, KEEP, PLAIN])).toBe('Red, Keepers, To sort')
    expect(tagsInShort(undefined)).toBe('')
    const twelve: FileTag[] = Array.from({ length: 12 }, (_, i) => ({ name: `${'n'.repeat(80)}${i}`, colour: null }))
    const short = tagsInShort(twelve)
    expect(short).toBe(`${Array.from({ length: 4 }, () => `${'n'.repeat(23)}…`).join(', ')} and 8 more`)
    expect(short.length).toBeLessThanOrEqual(120)
  })
})

describe('finding files by a tag', () => {
  it('is by colour for the chips', () => {
    expect(hasColour([RED, KEEP], 'blue')).toBe(true)
    expect(hasColour([RED, PLAIN], 'blue')).toBe(false)
    expect(hasColour(undefined, 'red')).toBe(false)
  })

  it('is by colour or by name, whatever the case, for a tool', () => {
    expect(hasTag([KEEP], 'blue')).toBe(true)
    expect(hasTag([KEEP], ' Keepers ')).toBe(true)
    expect(hasTag([KEEP], 'KEEPERS')).toBe(true)
    expect(hasTag([KEEP], 'red')).toBe(false)
    expect(hasTag([PLAIN], 'to sort')).toBe(true)
    expect(hasTag([KEEP], '')).toBe(false)
    expect(hasTag(undefined, 'red')).toBe(false)
  })

  it('counts the colours among the sounds listed, in the Mac’s order, and leaves out the ones no sound has', () => {
    const tags = new Map<number, FileTag[]>([
      [-1, [KEEP, RED]],
      [-2, [RED]],
      [-3, [PLAIN]],
      [-9, [{ name: 'Elsewhere', colour: 'green' }]],
    ])
    expect(coloursAmong(tags, [-1, -2, -3, -4])).toEqual([
      { colour: 'red', count: 2 },
      { colour: 'blue', count: 1 },
    ])
    expect(coloursAmong(NO_TAGS, [-1])).toEqual([])
  })
})

describe('the tags of the files listed, by sound', () => {
  const ids = new Map([
    ['a', -1],
    ['b', -2],
    ['c', -3],
  ])

  it('has each tagged file’s tags under its sound, and nothing for a file with none or with no sound', () => {
    const tags = tagsBySound(
      [
        { key: 'a', tags: [RED] },
        { key: 'b', tags: [] },
        { key: 'c' },
        { key: 'z', tags: [KEEP] },
      ],
      ids,
    )
    expect([...tags]).toEqual([[-1, [RED]]])
  })

  it('is the same as another when every sound has the same tags in the same order', () => {
    const one = new Map([[-1, [RED, KEEP]]])
    expect(sameTags(one, new Map([[-1, [{ ...RED }, { ...KEEP }]]]))).toBe(true)
    expect(sameTags(one, new Map([[-1, [KEEP, RED]]]))).toBe(false)
    expect(sameTags(one, new Map([[-1, [RED]]]))).toBe(false)
    expect(sameTags(one, new Map([[-2, [RED, KEEP]]]))).toBe(false)
    expect(sameTags(one, NO_TAGS)).toBe(false)
    expect(sameTags(NO_TAGS, new Map())).toBe(true)
    expect(sameTags(one, new Map([[-1, [RED, { name: 'Keepers', colour: 'green' as const }]]]))).toBe(false)
  })
})
