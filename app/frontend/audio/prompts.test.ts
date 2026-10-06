import { describe, expect, it } from 'vitest'

import { SCALES, inScale, type ScaleLock } from './play-tools'
import {
  PROMPT_BEATS,
  PROMPT_HIGH,
  PROMPT_KINDS,
  PROMPT_LOW,
  PROMPT_SHAPES,
  anotherShape,
  chordOnKeys,
  makePrompt,
  scaleOnKeys,
  shapeNamed,
  staveNote,
} from './prompts'

const C_MAJOR: ScaleLock = { root: 0, scale: 'major' }

describe('the shapes', () => {
  it('are at least twelve of each kind, each with a name and one line of words', () => {
    for (const kind of PROMPT_KINDS) {
      const shapes = PROMPT_SHAPES[kind]
      expect(shapes.length).toBeGreaterThanOrEqual(12)
      for (const shape of shapes) {
        expect(shape.name.length).toBeGreaterThan(3)
        expect(shape.words).toMatch(/^[A-Z].*\.$/)
        expect(shape.words).not.toContain('\n')
        expect(shape.words.length).toBeLessThanOrEqual(70)
      }
    }
  })

  it('have names of their own, across every kind', () => {
    const names = PROMPT_KINDS.flatMap((kind) => PROMPT_SHAPES[kind].map((shape) => shape.name.toLowerCase()))
    expect(new Set(names).size).toBe(names.length)
  })

  it('fill eight steps where they are a run of notes', () => {
    for (const kind of ['pattern', 'phrase'] as const) {
      for (const shape of PROMPT_SHAPES[kind]) {
        expect(shape.rule.reduce((sum, [, steps]) => sum + steps, 0), shape.name).toBe(8)
      }
    }
  })

  it('never use an em-dash, and never say beats or bars', () => {
    for (const kind of PROMPT_KINDS) {
      for (const shape of PROMPT_SHAPES[kind]) expect(`${shape.name} ${shape.words}`).not.toMatch(/—|\bbeats?\b|\bbars?\b/i)
    }
  })
})

describe('a prompt', () => {
  it('lies on the keys shown and in the key, in every key, on every chord, for every shape', () => {
    for (const scale of SCALES) {
      for (const root of [0, 5, 9]) {
        const lock: ScaleLock = { root, scale: scale.id }
        for (const degree of [0, 3, 4]) {
          for (const kind of PROMPT_KINDS) {
            PROMPT_SHAPES[kind].forEach((shape, index) => {
              const prompt = makePrompt(kind, index, lock, degree)
              expect(prompt.notes.length, `${shape.name} in ${scale.id}`).toBeGreaterThan(0)
              for (const note of prompt.notes) {
                expect(note.note).toBeGreaterThanOrEqual(PROMPT_LOW)
                expect(note.note).toBeLessThanOrEqual(PROMPT_HIGH)
                expect(inScale(note.note, lock), `${shape.name}: ${note.note} in ${root} ${scale.id}`).toBe(true)
                expect(note.atBeat + note.beats).toBeLessThanOrEqual(PROMPT_BEATS + 1e-9)
              }
            })
          }
        }
      }
    }
  })

  it('is made of the chord that sounds: C major\'s own chord is C, E and G', () => {
    expect(chordOnKeys(C_MAJOR, 0)).toEqual([48, 52, 55, 60])
    expect(chordOnKeys(C_MAJOR, 3)).toEqual([48, 53, 57, 60])
    expect(scaleOnKeys(C_MAJOR)).toEqual([48, 50, 52, 53, 55, 57, 59, 60, 62])
    const still = makePrompt('chord', 0, C_MAJOR, 0)
    expect(still.name).toBe('Still water')
    expect(still.notes).toEqual([
      { note: 48, atBeat: 0, beats: 4 },
      { note: 52, atBeat: 0, beats: 4 },
      { note: 55, atBeat: 0, beats: 4 },
    ])
  })

  it('walks the chord as a pattern and the scale as a phrase', () => {
    const rain = makePrompt('pattern', 0, C_MAJOR, 0)
    expect(rain.notes.map((note) => note.note)).toEqual([48, 52, 55, 52, 48, 52, 55, 52])
    expect(rain.notes.map((note) => note.atBeat)).toEqual([0, 0.5, 1, 1.5, 2, 2.5, 3, 3.5])
    const uphill = makePrompt('phrase', 2, C_MAJOR, 0)
    expect(uphill.name).toBe('Path uphill')
    expect(uphill.notes.map((note) => note.note)).toEqual([48, 50, 52, 53, 55])
    expect(uphill.notes[4]).toEqual({ note: 55, atBeat: 2, beats: 2 })
  })

  it('leaves a rest where the shape has one', () => {
    const asleep = makePrompt('phrase', shapeNamed('phrase', 'Half asleep'), C_MAJOR, 0)
    expect(asleep.notes.map((note) => note.atBeat)).toEqual([0, 0.5, 2, 2.5])
  })

  it('is the same for the same shape, key and chord, and wraps past the last shape', () => {
    expect(makePrompt('chord', 3, C_MAJOR, 4)).toEqual(makePrompt('chord', 3, C_MAJOR, 4))
    expect(makePrompt('chord', PROMPT_SHAPES.chord.length, C_MAJOR, 0).name).toBe('Still water')
  })
})

describe('another shape', () => {
  it('is never the one shown, whatever the lot', () => {
    for (const kind of PROMPT_KINDS) {
      for (const lot of [0, 0.3, 0.999999]) {
        for (let index = 0; index < PROMPT_SHAPES[kind].length; index += 1) {
          const next = anotherShape(kind, index, () => lot)
          expect(next).not.toBe(index)
          expect(next).toBeGreaterThanOrEqual(0)
          expect(next).toBeLessThan(PROMPT_SHAPES[kind].length)
        }
      }
    }
  })

  it('is found by its name, whatever its case', () => {
    expect(shapeNamed('chord', 'still WATER')).toBe(0)
    expect(shapeNamed('chord', 'Steady rain')).toBe(-1)
  })
})

describe('a note on the stave', () => {
  it('stands on the bass stave: G2 on the bottom line, A3 on the top, middle C on a line of its own', () => {
    expect(staveNote(43)).toEqual({ step: 0, sign: '' })
    expect(staveNote(48)).toEqual({ step: 3, sign: '' })
    expect(staveNote(57)).toEqual({ step: 8, sign: '' })
    expect(staveNote(60)).toEqual({ step: 10, sign: '' })
  })

  it('carries its sign as the page spells notes', () => {
    expect(staveNote(49)).toEqual({ step: 3, sign: '♯' })
    expect(staveNote(51)).toEqual({ step: 5, sign: '♭' })
    expect(staveNote(63)).toEqual({ step: 12, sign: '♭' })
  })
})
