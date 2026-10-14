import { describe, expect, it } from 'vitest'

import { chordMoves } from '@kieranklaassen/live-mix/dsp'

import { FACTORY_SAMPLES, variantOnChord, variantSampleId } from '@/audio/factory-sounds'
import { strokeSounds } from '@/audio/passes'

import { MAX_CHORD_SOUNDS, chordNameOf, chordStepOnPass, strokeAudioIds, strokeAudioOnPass } from './stroke-chords'
import {
  MAX_PASS_CELLS,
  PASSES_AHEAD,
  cellLabel,
  cellLine,
  cellPasses,
  cellPlays,
  cellTitle,
  cleanStay,
  keptPlays,
  moving,
  passCells,
  playsAsWhenAsked,
  stayLine,
  stayOf,
  stayPass,
  stayRefusal,
  strokeMoves,
  strokeOnPass,
  strokeSoundsNow,
  strokesGivenStay,
  withStay,
} from './stroke-passes'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const SEED = 7
const pad = FACTORY_SAMPLES.find((each) => chordMoves(each.sound).length >= 3) ?? FACTORY_SAMPLES[0]
const [one, two, three] = chordMoves(pad.sound)

function laid(over: Partial<SampleRegion> = {}): SampleRegion {
  return { ...createSampleRegion({ sampleId: pad.id, name: pad.name, url: pad.url, startSec: 0, sourceDurationSec: pad.sound.durationSec }), id: 'a', ...over }
}
/** A stroke of a take: audio, with no chords to take. */
function take(over: Partial<SampleRegion> = {}): SampleRegion {
  return { ...createSampleRegion({ sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 10 }), id: 'r', ...over }
}
const four = { steps: [0, one, two, three], every: 4 }
const audioOf = (step: number, variant?: number) => variantOnChord(pad.id, variant, step) as number
/** The cells as their passes and whether they sound, for reading. */
const shape = (cells: ReturnType<typeof passCells>) => cells.map((cell) => `${cellPasses(cell)}${cell.sounds ? '' : ' out'}`)
/** The first pass a stroke left to chance sounds on, or sits out. */
function firstPass(stroke: SampleRegion, sounds: boolean): number {
  const found = Array.from({ length: 64 }, (_, pass) => pass).find((pass) => strokeSounds(stroke, pass, SEED) === sounds)
  if (found === undefined) throw new Error('the seed gives this stroke no such pass')
  return found
}

describe('what a stroke plays on a pass', () => {
  it('is the audio of the chord the pass is on, and it sounds, for a stroke that takes chords in turn', () => {
    const stroke = laid({ chords: four })
    expect(strokeOnPass(stroke, 0, SEED)).toEqual({ audio: pad.id, sounds: true, step: 0 })
    expect(strokeOnPass(stroke, 5, SEED)).toEqual({ audio: audioOf(one), sounds: true, step: one })
    expect(strokeOnPass(stroke, 15, SEED)).toEqual({ audio: audioOf(three), sounds: true, step: three })
    expect(strokeOnPass(stroke, 16, SEED)).toEqual({ audio: pad.id, sounds: true, step: 0 })
  })

  it('asks the seed whether a stroke left to chance sounds, as the scheduler does', () => {
    const stroke = take({ chance: 0.5 })
    for (let pass = 0; pass < 24; pass += 1) {
      expect(strokeOnPass(stroke, pass, SEED)).toEqual({ audio: 7, sounds: strokeSounds(stroke, pass, SEED), step: null })
    }
    // Both kinds of pass are among them, or this test says nothing.
    const heard = Array.from({ length: 24 }, (_, pass) => strokeOnPass(stroke, pass, SEED).sounds)
    expect(new Set(heard).size).toBe(2)
  })

  it('reads a stroke as it moves, also while it stays: what Stay would keep', () => {
    const stroke = laid({ chords: four, stay: 5 })
    expect(strokeOnPass(stroke, 9, SEED)).toEqual(strokeOnPass(moving(stroke), 9, SEED))
    expect(strokeOnPass(stroke, 9, SEED).step).toBe(two)
  })

  it('says a stroke that stays plays its kept pass on every pass, and always sounds', () => {
    const stroke = laid({ chords: four, chance: 0.25, stay: 5 })
    expect(keptPlays(stroke)).toEqual({ audio: audioOf(one), sounds: true, step: one })
    for (const pass of [0, 3, 9, 14, 40]) expect(strokeSoundsNow(stroke, pass, SEED)).toBe(true)
    // Let move, it stays on nothing and plays what each pass plays.
    expect(keptPlays(moving(stroke))).toBeNull()
    expect(strokeOnPass(moving(stroke), 9, SEED).step).toBe(two)
  })
})

describe('whether a stroke moves, and the pass it stays on', () => {
  it('moves with a chance under every pass, or with more than one chord', () => {
    expect(strokeMoves(take())).toBe(false)
    expect(strokeMoves(laid())).toBe(false)
    expect(strokeMoves(laid({ chords: { steps: [two], every: 1 } }))).toBe(false)
    expect(strokeMoves(take({ chance: 0.5 }))).toBe(true)
    expect(strokeMoves(laid({ chords: four }))).toBe(true)
  })

  it('reads a pass to stay on as a whole number from 0, and anything else as none', () => {
    expect(cleanStay(0)).toBe(0)
    expect(cleanStay(12)).toBe(12)
    for (const odd of [-1, 1.5, Number.NaN, Number.POSITIVE_INFINITY, '3', null, undefined, {}, []]) expect(cleanStay(odd), String(odd)).toBeUndefined()
  })

  it('has no stay where nothing moves, whatever the stroke says', () => {
    expect(stayOf(laid({ chords: four, stay: 3 }))).toBe(3)
    expect(stayOf(take({ chance: 0.5, stay: 0 }))).toBe(0)
    expect(stayOf(take({ stay: 0 }))).toBeUndefined()
    expect(stayOf(laid({ chords: { steps: [two], every: 1 }, stay: 3 }))).toBeUndefined()
    expect(stayOf(laid({ chords: four }))).toBeUndefined()
    expect(stayOf(laid({ chords: four, stay: 1.5 }))).toBeUndefined()
  })

  it('keeps a pass inside one round of the chords, and 0 for a stroke with none to take in turn', () => {
    const stroke = laid({ chords: { steps: [0, one, two, three], every: 2 } })
    expect(stayPass(stroke, 3)).toBe(3)
    expect(stayPass(stroke, 9)).toBe(1)
    expect(stayPass(stroke, 8)).toBe(0)
    expect(stayPass(take({ chance: 0.5 }), 9)).toBe(0)
    expect(stayPass(laid({ chords: { steps: [two], every: 1 } }), 9)).toBe(0)
    // The same chord sounds on the pass kept as on the pass asked for.
    expect(chordStepOnPass(stroke, stayPass(stroke, 9))).toBe(chordStepOnPass(stroke, 9))
  })

  it('gives a stroke a stay and takes it off, and leaves the rest of it alone', () => {
    const stroke = laid({ chords: four })
    const kept = withStay(stroke, 21)
    expect(kept).toEqual({ ...stroke, stay: 5 })
    expect(withStay(kept, 8)).toEqual({ ...stroke, stay: 8 })
    expect(withStay(kept, undefined)).toEqual(stroke)
    expect('stay' in withStay(kept, undefined)).toBe(false)
    // A stroke that does not stay is the same stroke let move.
    expect(withStay(stroke, undefined)).toBe(stroke)
    expect(moving(stroke)).toBe(stroke)
  })

  it('makes a staying stroke one audio: the chord its kept pass is on', () => {
    const stroke = laid({ chords: four })
    expect(strokeAudioIds(stroke)).toEqual([pad.id, audioOf(one), audioOf(two), audioOf(three)])
    expect(strokeAudioIds(withStay(stroke, 9))).toEqual([audioOf(two)])
    expect(strokeAudioIds(withStay(stroke, 0))).toEqual([pad.id])
    // Whatever the pass, it plays that one, and is on that chord.
    const kept = withStay(stroke, 9)
    for (const pass of [0, 5, 9, 31]) {
      expect(strokeAudioOnPass(kept, pass)).toBe(audioOf(two))
      expect(chordStepOnPass(kept, pass)).toBe(two)
    }
    // Its variant on that chord, where it varies.
    const variant = variantSampleId(pad.sound, 471, { pattern: 35, touch: 25 })
    expect(strokeAudioIds(withStay(laid({ variant, chords: four }), 13))).toEqual([audioOf(three, variant)])
    // A stroke of a take says nothing of chords, staying or not.
    expect(strokeAudioIds(take({ chance: 0.5, stay: 0 }))).toEqual([7])
  })
})

describe('the passes a stroke is coming to, as cells', () => {
  it('shows each chord once for a stroke that takes chords in turn, as many passes as it lasts', () => {
    const cells = passCells(laid({ chords: four }), 0, SEED)
    expect(shape(cells)).toEqual(['1–4', '5–8', '9–12', '13–16'])
    expect(cells.map((cell) => cell.step)).toEqual([0, one, two, three])
    expect(cells.map((cell) => cell.audio)).toEqual([pad.id, audioOf(one), audioOf(two), audioOf(three)])
    expect(cells.every((cell) => cell.sounds && !cell.every && !cell.kept)).toBe(true)
  })

  it('starts in the turn the pass is in, and still ends after each turn has been shown once', () => {
    const cells = passCells(laid({ chords: four }), 6, SEED)
    expect(shape(cells)).toEqual(['7–8', '9–12', '13–16', '17–20'])
    expect(cells.map((cell) => cell.step)).toEqual([one, two, three, 0])
  })

  it('has a cell for every pass where a chord lasts one, eight at the most', () => {
    const eight = { steps: [0, one, two, three, 0, two, one, three], every: 1 }
    expect(shape(passCells(laid({ chords: eight }), 0, SEED))).toEqual(['1', '2', '3', '4', '5', '6', '7', '8'])
    expect(shape(passCells(laid({ chords: { steps: [0, one], every: 1 } }), 3, SEED))).toEqual(['4', '5'])
  })

  it('folds two turns in a row on the same chord into one cell', () => {
    const cells = passCells(laid({ chords: { steps: [0, one, one, two], every: 2 } }), 0, SEED)
    expect(shape(cells)).toEqual(['1–2', '3–6', '7–8'])
    expect(cells.map((cell) => cell.step)).toEqual([0, one, two])
  })

  it('follows the seed for a stroke left to chance: runs that sound and runs that sit out, eight cells at the most', () => {
    const stroke = take({ chance: 0.5 })
    const cells = passCells(stroke, 0, SEED)
    expect(cells.length).toBeGreaterThan(1)
    expect(cells.length).toBeLessThanOrEqual(MAX_PASS_CELLS)
    // Each cell is a run of passes that all sound or all sit out, and the cells lie end to end.
    let at = 0
    for (const [index, cell] of cells.entries()) {
      expect(cell.pass).toBe(at)
      for (let pass = cell.pass; pass < cell.pass + cell.count; pass += 1) expect(strokeSounds(stroke, pass, SEED)).toBe(cell.sounds)
      if (index > 0) expect(cell.sounds).toBe(!cells[index - 1].sounds)
      at += cell.count
    }
    expect(at).toBeLessThanOrEqual(PASSES_AHEAD)
    // Another seed is another take.
    expect(shape(passCells(stroke, 0, SEED + 1))).not.toEqual(shape(cells))
  })

  it('looks no further than the passes ahead for a stroke that almost never changes', () => {
    const cells = passCells(take({ chance: 0.999 }), 0, SEED)
    const passes = cells.reduce((sum, cell) => sum + cell.count, 0)
    expect(passes).toBe(PASSES_AHEAD)
  })

  it('breaks a run where the chord or the chance changes', () => {
    const stroke = laid({ chords: { steps: [0, one], every: 4 }, chance: 0.5 })
    const cells = passCells(stroke, 0, SEED)
    expect(cells.length).toBeLessThanOrEqual(MAX_PASS_CELLS)
    for (const cell of cells) {
      for (let pass = cell.pass; pass < cell.pass + cell.count; pass += 1) {
        expect(strokeSounds(stroke, pass, SEED)).toBe(cell.sounds)
        if (cell.sounds) expect(strokeAudioOnPass(stroke, pass)).toBe(cell.audio)
      }
    }
    // A run that sits out goes on across a change of chord: nothing is heard of it.
    const quiet = laid({ chords: { steps: [0, one], every: 1 }, chance: 0 })
    expect(shape(passCells(quiet, 0, SEED))).toEqual([`1–${PASSES_AHEAD} out`])
  })

  it('has one cell that is every pass for a stroke that never moves', () => {
    for (const still of [take(), laid(), laid({ chords: { steps: [two], every: 1 } })]) {
      const cells = passCells(still, 4, SEED)
      expect(cells).toHaveLength(1)
      expect(cells[0]).toMatchObject({ pass: 4, count: 1, every: true, sounds: true, kept: false })
    }
    expect(passCells(laid({ chords: { steps: [two], every: 1 } }), 0, SEED)[0]).toMatchObject({ audio: audioOf(two), step: two })
    expect(passCells(take(), 0, SEED)[0]).toMatchObject({ audio: 7, step: null })
  })

  it('shows a staying stroke as it would move, and marks what it stays on', () => {
    const stroke = withStay(laid({ chords: four }), 9)
    const cells = passCells(stroke, 0, SEED)
    expect(shape(cells)).toEqual(['1–4', '5–8', '9–12', '13–16'])
    expect(cells.map((cell) => cell.kept)).toEqual([false, false, true, false])
    // Left to chance alone, every pass that sounds plays what it stays on.
    const chanced = passCells(take({ chance: 0.5, stay: 0 }), 0, SEED)
    expect(chanced.length).toBeGreaterThan(1)
    for (const cell of chanced) expect(cell.kept).toBe(cell.sounds)
  })
})

describe('a cell in words', () => {
  const shift = 0
  it('says its passes as the screen numbers them and what it plays', () => {
    const cells = passCells(laid({ chords: four }), 0, SEED)
    const names = [0, one, two, three].map((step) => chordNameOf(pad.id, step, shift) as string)
    expect(cells.map((cell) => cellLabel(cell, pad.id, shift))).toEqual([`1–4 ${names[0]}`, `5–8 ${names[1]}`, `9–12 ${names[2]}`, `13–16 ${names[3]}`])
    for (const name of names) expect(name).toMatch(/^[A-G]/)
    expect(cellPlays({ audio: 7, sounds: true, step: null }, 7, shift)).toBe('plays')
    expect(cellPlays({ audio: 7, sounds: false, step: null }, 7, shift)).toBe('sits out')
    expect(cellPlays({ audio: pad.id, sounds: false, step: one }, pad.id, shift)).toBe('sits out')
    expect(cellLabel(passCells(take(), 0, SEED)[0], 7, shift)).toBe('every pass')
    expect(cellPasses({ pass: 2, count: 1 })).toBe('3')
  })

  it('says the same in a sentence, with the chord as steps from the sound\'s own', () => {
    const [first, second] = passCells(laid({ chords: { steps: [0, 2], every: 4 } }), 0, SEED)
    expect(cellLine(first, pad.id, shift)).toBe(`On passes 1 to 4 the stroke plays ${chordNameOf(pad.id, 0, shift)}, the chord its sound is written on.`)
    expect(cellLine(second, pad.id, shift)).toBe(`On passes 5 to 8 the stroke plays ${chordNameOf(pad.id, 2, shift)}, a third up from the chord its sound is written on.`)
    expect(cellLine(passCells(take(), 0, SEED)[0], 7, shift)).toBe('On every pass the stroke plays the same.')
    const out = passCells(take({ chance: 0.5 }), 0, SEED).find((cell) => !cell.sounds)!
    expect(cellLine(out, 7, shift)).toContain('the stroke sits out')
    const sounds = passCells(take({ chance: 0.5 }), 0, SEED).find((cell) => cell.sounds)!
    expect(cellLine({ ...sounds, count: 1 }, 7, shift)).toBe(`On pass ${sounds.pass + 1} the stroke plays.`)
  })

  it('says what a staying stroke does in a line', () => {
    expect(stayLine(withStay(laid({ chords: four }), 9), shift)).toBe(`stays on ${chordNameOf(pad.id, two, shift)}, on every pass`)
    expect(stayLine(take({ chance: 0.5, stay: 0 }), shift)).toBe('stays: it sounds on every pass')
    expect(stayLine(laid({ chords: four }), shift)).toBe('moves again from pass to pass')
  })

  it('heads a cell\'s Info text with its passes in words', () => {
    expect(cellTitle({ pass: 2, count: 1, every: false })).toBe('Pass 3')
    expect(cellTitle({ pass: 4, count: 4, every: false })).toBe('Passes 5 to 8')
    expect(cellTitle({ pass: 0, count: 1, every: true })).toBe('Every pass')
  })
})

describe('a stroke that stays, as the page and the tools read it', () => {
  it('plays what the kept pass plays, and always sounds; a stroke that moves has nothing kept', () => {
    expect(keptPlays(withStay(laid({ chords: four }), 9))).toEqual({ audio: audioOf(two), sounds: true, step: two })
    expect(keptPlays(take({ chance: 0.5, stay: 0 }))).toEqual({ audio: 7, sounds: true, step: null })
    expect(keptPlays(laid({ chords: four }))).toBeNull()
    // A stay left on a stroke with nothing that moves is not one.
    expect(keptPlays(take({ stay: 0 }))).toBeNull()
  })

  it('sounds on a pass the seed would have it sit out, while it stays', () => {
    const chancy = take({ chance: 0.5 })
    const out = firstPass(chancy, false)
    expect(strokeSoundsNow(chancy, out, SEED)).toBe(false)
    expect(strokeSoundsNow({ ...chancy, stay: 0 }, out, SEED)).toBe(true)
    expect(strokeSoundsNow(chancy, firstPass(chancy, true), SEED)).toBe(true)
    expect(strokeSoundsNow(take(), out, SEED)).toBe(true)
  })

  it('still plays what it played only while its sound, variant, chords, chance and stay are the same', () => {
    const was = laid({ chords: four, chance: 0.5 })
    expect(playsAsWhenAsked({ ...was, startSec: 4, muted: true }, was)).toBe(true)
    expect(playsAsWhenAsked({ ...was, chords: { steps: [0, one, two, three], every: 4 } }, was)).toBe(true)
    expect(playsAsWhenAsked({ ...was, chords: { steps: [0, one], every: 4 } }, was)).toBe(false)
    expect(playsAsWhenAsked({ ...was, chance: 1 }, was)).toBe(false)
    expect(playsAsWhenAsked({ ...was, stay: 0 }, was)).toBe(false)
    expect(playsAsWhenAsked({ ...was, variant: audioOf(one) }, was)).toBe(false)
    expect(playsAsWhenAsked({ ...was, sampleId: 7 }, was)).toBe(false)
  })
})

describe('Stay', () => {
  it('is refused for a stroke that plays the same on every pass, and for a pass it sits out', () => {
    expect(stayRefusal(take(), 0, SEED)).toBe('"Rain" plays the same on every pass: it has no pass to stay on.')
    expect(stayRefusal(laid({ chords: { steps: [two], every: 1 } }), 0, SEED)).toContain('plays the same on every pass')
    const chanced = take({ chance: 0.5 })
    const out = firstPass(chanced, false)
    const on = firstPass(chanced, true)
    expect(stayRefusal(chanced, out, SEED)).toBe(`"Rain" sits pass ${out + 1} out: Stay keeps a pass it sounds on.`)
    expect(stayRefusal(chanced, on, SEED)).toBeNull()
    expect(stayRefusal(laid({ chords: four }), 9, SEED)).toBeNull()
    // A stroke that stays is asked as it moves: another pass of it can be kept.
    expect(stayRefusal({ ...chanced, stay: 0 }, out, SEED)).toContain('sits pass')
    expect(stayRefusal({ ...chanced, stay: 0 }, on, SEED)).toBeNull()
  })

  it('is given to strokes each on its own pass, and says which took none and why', () => {
    const sounding = take({ id: 'c', chance: 0.5 })
    const silent = take({ id: 'd', chance: 0.5 })
    const strokes = [laid({ id: 'a', chords: four }), laid({ id: 'b', startSec: 8 }), sounding, silent]
    const { given, refused } = strokesGivenStay(
      strokes,
      [
        { id: 'a', pass: 9 },
        { id: 'b', pass: 0 },
        { id: 'c', pass: firstPass(sounding, true) },
        { id: 'd', pass: firstPass(silent, false) },
        { id: 'nobody', pass: 0 },
      ],
      SEED,
    )
    expect(given.map((stroke) => [stroke.id, stroke.stay])).toEqual([['a', 9], ['c', 0]])
    expect(refused.map((each) => each.strokeId)).toEqual(['b', 'd'])
    expect(refused[0].why).toContain('plays the same on every pass')
    expect(refused[1].why).toContain('Stay keeps a pass it sounds on')
  })

  it('moves to another pass, lets a stroke move again, and says when there is nothing to change', () => {
    const kept = withStay(laid({ id: 'a', chords: four }), 9)
    // Another pass on the same chord is what it stays on already.
    expect(strokesGivenStay([kept], [{ id: 'a', pass: 10 }], SEED).refused[0].why).toBe(`"${pad.name}" stays on what that pass plays already.`)
    expect(strokesGivenStay([kept], [{ id: 'a', pass: 26 }], SEED).refused).toHaveLength(1)
    const moved = strokesGivenStay([kept], [{ id: 'a', pass: 13 }], SEED)
    expect(moved.refused).toEqual([])
    expect(moved.given[0].stay).toBe(13)
    const free = strokesGivenStay([kept], [{ id: 'a', pass: null }], SEED)
    expect(free.refused).toEqual([])
    expect(free.given).toEqual([laid({ id: 'a', chords: four })])
    expect(strokesGivenStay(free.given, [{ id: 'a', pass: null }], SEED).refused[0].why).toBe(`"${pad.name}" does not stay on a pass: it moves as it is.`)
    // Left to chance alone, any pass that sounds is what it stays on.
    const chanced = take({ chance: 0.5, stay: 0 })
    const on = firstPass(chanced, true)
    expect(strokesGivenStay([chanced], [{ id: 'r', pass: on }], SEED).refused[0].why).toContain('stays on what that pass plays already')
  })

  it('asks the piece\'s limit of chords of sounds before a stroke is let move', () => {
    // Enough sounds held on a chord each to fill the piece, and one stroke that stays on one of its four.
    const others = FACTORY_SAMPLES.filter((each) => each.id !== pad.id && chordMoves(each.sound).length >= 1).slice(0, MAX_CHORD_SOUNDS - 1)
    expect(others).toHaveLength(MAX_CHORD_SOUNDS - 1)
    const held = others.map((each, index) => ({
      ...createSampleRegion({ sampleId: each.id, name: each.name, url: each.url, startSec: 0, sourceDurationSec: each.sound.durationSec }),
      id: `h${index}`,
      chords: { steps: [chordMoves(each.sound)[0]], every: 1 },
    }))
    const kept = withStay(laid({ id: 'a', chords: four }), 9)
    const { given, refused } = strokesGivenStay([...held, kept], [{ id: 'a', pass: null }], SEED)
    expect(given).toEqual([])
    expect(refused[0].why).toBe(`The piece holds as many chords of sounds as it may (${MAX_CHORD_SOUNDS}): take chords off another stroke first.`)
    // Kept on another pass it holds as many as before, and takes it.
    expect(strokesGivenStay([...held, kept], [{ id: 'a', pass: 13 }], SEED).given[0].stay).toBe(13)
  })
})
