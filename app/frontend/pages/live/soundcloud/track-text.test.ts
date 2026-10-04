import { describe, expect, it } from 'vitest'

import {
  COVER_BYTE_LIMIT,
  COVER_SIZE,
  DESCRIPTION_LIMIT,
  MIN_SLICE_BYTES,
  SLICE_BYTES,
  TAG_COUNT_LIMIT,
  TAG_LIMIT,
  TITLE_LIMIT,
  cut,
  pieceFacts,
  textFromFacts,
  type TextPiece,
} from './track-text'

/** A piece in D dorian with two sounds on the field, saved as "Low tide". */
function piece(patch: Partial<TextPiece> = {}): TextPiece {
  return {
    sessionName: 'Low tide',
    key: { root: 2, scale: 'dorian' },
    chords: ['Dm', 'G', 'Am', 'C'],
    instrument: 'Glass Keys',
    preset: 'Warm Pad',
    sounds: [
      { name: 'Rain on glass', strokes: 3 },
      { name: 'Tape hiss', strokes: 1 },
    ],
    bars: 16,
    bpm: 120,
    passes: 4,
    seed: 1234,
    date: new Date(2026, 9, 2, 14, 30),
    ...patch,
  }
}

describe('the limits the server shares', () => {
  it('are the numbers of the contract', () => {
    expect(TITLE_LIMIT).toBe(100)
    expect(DESCRIPTION_LIMIT).toBe(4000)
    expect(TAG_COUNT_LIMIT).toBe(12)
    expect(TAG_LIMIT).toBe(30)
    expect(COVER_BYTE_LIMIT).toBe(2 * 1024 * 1024)
    expect(COVER_SIZE).toBe(1400)
    expect(SLICE_BYTES).toBe(8 * 1024 * 1024)
    expect(MIN_SLICE_BYTES).toBe(1024 * 1024)
  })
})

describe('the facts of a piece', () => {
  it('are its name, key, chords, instrument, sounds, length, seed and day', () => {
    expect(pieceFacts(piece())).toEqual({
      name: 'Low tide',
      key: 'D dorian',
      scale: 'dorian',
      chords: ['Dm', 'G', 'Am', 'C'],
      instrument: 'Glass Keys',
      preset: 'Warm Pad',
      sounds: [
        { name: 'Rain on glass', strokes: 3 },
        { name: 'Tape hiss', strokes: 1 },
      ],
      strokes: 4,
      bars: 16,
      bpm: 120,
      loopSec: 32,
      passes: 4,
      seed: 1234,
      date: '2026-10-02',
    })
  })

  it('have no name for a piece never saved, and only the sounds that are on the field', () => {
    const facts = pieceFacts(
      piece({
        sessionName: null,
        sounds: [
          { name: 'Rain on glass', strokes: 2 },
          { name: 'Erased since', strokes: 0 },
        ],
      }),
    )
    expect(facts.name).toBeNull()
    expect(facts.sounds).toEqual([{ name: 'Rain on glass', strokes: 2 }])
    expect(facts.strokes).toBe(2)
    expect(pieceFacts(piece({ sessionName: '   ' })).name).toBeNull()
  })
})

describe('the text written from the facts', () => {
  it('names the key, the chords, the instrument, both sounds, the length and the seed', () => {
    const text = textFromFacts(pieceFacts(piece()))
    expect(text.title).toBe('Low tide')
    for (const fact of [
      'D dorian',
      'Dm, G, Am, C',
      'Glass Keys',
      'Warm Pad',
      'Rain on glass (3 strokes)',
      'Tape hiss (1 stroke)',
      'Length: 4 passes of 0:32 each, at 120 bpm',
      '1234',
      '2 October 2026',
      'Ambient Town',
    ]) {
      expect(text.description).toContain(fact)
    }
    expect(text.tags).toEqual(expect.arrayContaining(['ambient', 'd dorian', 'rain on glass', 'tape hiss']))
  })

  it('is the same for the same facts', () => {
    expect(textFromFacts(pieceFacts(piece()))).toEqual(textFromFacts(pieceFacts(piece())))
  })

  it('leaves out what the piece does not have', () => {
    const text = textFromFacts(pieceFacts(piece({ chords: [], sounds: [], preset: null, passes: 1 })))
    expect(text.description).not.toContain('Chords')
    expect(text.description).not.toContain('Sounds')
    expect(text.description).not.toContain('preset')
    expect(text.description).not.toContain('null')
    expect(text.description).toContain('Instrument: Glass Keys')
    expect(text.description).toContain('Length: 1 pass of 0:32, at 120 bpm\n')
  })

  it('says the length in minutes and seconds at a tempo that does not divide evenly', () => {
    // Sixteen bars at 72 bpm are 53.333333333333336 seconds.
    const facts = pieceFacts(piece({ bpm: 72 }))
    expect(facts).toMatchObject({ bars: 16, bpm: 72, loopSec: 53.33 })
    const text = textFromFacts(facts)
    expect(text.description).toContain('Length: 4 passes of 0:53 each, at 72 bpm\n')

    // A tempo taken from a Link session, and a piece of one bar.
    const linked = pieceFacts(piece({ bpm: 98.5371, bars: 1, passes: 1 }))
    expect(linked).toMatchObject({ bars: 1, bpm: 98.54, loopSec: 2.44 })
    expect(textFromFacts(linked).description).toContain('Length: 1 pass of 0:02, at 98.54 bpm\n')
  })

  it('never prints a number further than two places, in the title, the description or the tags', () => {
    for (const bpm of [40, 72, 77.77, 98.5371, 133, 240]) {
      for (const bars of [1, 7, 16, 256]) {
        const text = textFromFacts(pieceFacts(piece({ bpm, bars, sessionName: null })))
        for (const words of [text.title, text.description, ...text.tags]) expect(words).not.toMatch(/\.\d{3}/)
      }
    }
  })

  it('takes its title from the key and the date when the piece has no saved name', () => {
    const text = textFromFacts(pieceFacts(piece({ sessionName: null })))
    expect(text.title).toBe('D dorian, 2 October 2026')
  })

  it('keeps the title to 100 characters even with a long session name', () => {
    const name = 'A very long evening by the water '.repeat(10).trim()
    const text = textFromFacts(pieceFacts(piece({ sessionName: name })))
    expect(text.title.length).toBeLessThanOrEqual(TITLE_LIMIT)
    expect(text.title.startsWith('A very long evening by the water A very long')).toBe(true)
  })

  it('keeps the description to its limit however many sounds there are', () => {
    const sounds = Array.from({ length: 300 }, (_, index) => ({ name: `Field recording number ${index}`, strokes: 2 }))
    const text = textFromFacts(pieceFacts(piece({ sounds })))
    expect(text.description.length).toBeLessThanOrEqual(DESCRIPTION_LIMIT)
  })

  it('never cuts through the middle of an emoji: half of one is no character', () => {
    // An emoji is two units long. The title is cut at 99, between the two.
    const name = `${'a'.repeat(98)}\u{1F327} and the rest`
    const text = textFromFacts(pieceFacts(piece({ sessionName: name })))
    expect(text.title).toBe(`${'a'.repeat(98)}…`)
    expect(cut(`${'a'.repeat(8)}\u{1F327}\u{1F327}`, 10)).toBe(`${'a'.repeat(8)}…`)
    // One that fits whole stays.
    expect(cut(`${'a'.repeat(7)}\u{1F327}\u{1F327}`, 10)).toBe(`${'a'.repeat(7)}\u{1F327}…`)
  })
})

describe('the tags', () => {
  it('are lower case, without duplicates, at most twelve, each at most 30 characters', () => {
    const sounds = [
      // The same words as the instrument, in another case.
      { name: 'GLASS KEYS', strokes: 1 },
      { name: 'A field recording with a name much longer than a tag may be', strokes: 1 },
      ...Array.from({ length: 20 }, (_, index) => ({ name: `Sound ${index}`, strokes: 1 })),
    ]
    const { tags } = textFromFacts(pieceFacts(piece({ sounds })))
    expect(tags).toHaveLength(TAG_COUNT_LIMIT)
    expect(new Set(tags).size).toBe(tags.length)
    for (const tag of tags) {
      expect(tag).toBe(tag.toLowerCase())
      expect(tag.length).toBeGreaterThan(0)
      expect(tag.length).toBeLessThanOrEqual(TAG_LIMIT)
    }
    expect(tags.filter((tag) => tag === 'glass keys')).toHaveLength(1)
  })

  it('are plain words: no quotes, no file ending, and a sharp or a flat spelled out', () => {
    const { tags } = textFromFacts(
      pieceFacts(
        piece({
          key: { root: 3, scale: 'major' },
          sounds: [{ name: 'Rain "close" mic_02.wav', strokes: 1 }],
        }),
      ),
    )
    expect(tags).toContain('rain close mic 02')
    expect(tags).toContain('e flat major')
  })

  it('are never cut through the middle of a letter that is two units long', () => {
    // A name in letters from beyond the first plane: the thirtieth unit is the first half of one.
    const { tags } = textFromFacts(
      pieceFacts(piece({ sounds: [{ name: `${'x'.repeat(29)}\u{1D51E}\u{1D51F}`, strokes: 1 }] })),
    )
    expect(tags).toContain('x'.repeat(29))
    expect(tags.join(' ')).not.toMatch(/[\uD800-\uDBFF](?![\uDC00-\uDFFF])/)
  })
})
