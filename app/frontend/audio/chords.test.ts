import { describe, expect, it } from 'vitest'

import {
  CHORD_FEELS,
  CHORD_LENGTHS,
  CHORD_RHYTHMS,
  DEFAULT_CHORDS,
  chordColours,
  chordKeyName,
  chordNames,
  chordPalette,
  chordDrift,
  chordParameters,
  chordRing,
  chordsFromJson,
  chordsToJson,
  driftChords,
  generateChords,
  keyMode,
  nudgeChord,
  sameChords,
  withChord,
  withColour,
  withFeel,
  type ChordSetup,
} from './chords'
import { modes } from './lilt/modes'
import { scales, voiceChords } from './lilt/music'
import { SCALES, inScale, type ScaleLock } from './play-tools'

const C_MAJOR: ScaleLock = { root: 0, scale: 'major' }
/** The twelve notes as a chord's detail spells them. */
const NAMES = ['C', 'C♯', 'D', 'E♭', 'E', 'F', 'F♯', 'G', 'A♭', 'A', 'B♭', 'B']

/** The generator of Lilt's own tests: repeatable, so a failure can be found again. */
function seeded(seed = 42): () => number {
  let state = seed
  return () => (state = (Math.imul(state, 1664525) + 1013904223) >>> 0) / 4294967296
}

describe('chordParameters', () => {
  it('takes the key from the scale bar and the rest of the feel from Lilt', () => {
    const p = chordParameters(DEFAULT_CHORDS, { root: 2, scale: 'minor' })
    expect(p).toMatchObject({
      enabled: 1,
      root: 2,
      scale: 0,
      style: 1,
      octave: 3,
      rhythm: 0,
      bars: 2,
      degree1: 0,
      degree2: 2,
      degree3: 5,
      degree4: 3,
      voiceLeading: 1,
      // Open, as Lilt defines it.
      width: 80,
      gate: 94,
      strum: 32,
      humanize: 12,
      velocity: 76,
    })
    // The panel's rhythm and length win over the feel's own.
    const house = chordParameters({ ...withFeel(DEFAULT_CHORDS, 0), rhythm: 3, length: 0 }, C_MAJOR)
    expect(house).toMatchObject({ style: 0, rhythm: 3, bars: 0, gate: 62, velocity: 100 })
  })

  it('gives each chord its own colour, also in the feel that ignores the shared one', () => {
    const part = chordParameters(withColour(withFeel(DEFAULT_CHORDS, 2), null, 3), C_MAJOR)
    expect(voiceChords(part).map((chord) => chord.length)).toEqual([5, 5, 5, 5])
    const ninths = chordParameters(withColour(DEFAULT_CHORDS, null, 3), C_MAJOR)
    expect(voiceChords(ninths).map((chord) => chord.length)).toEqual([5, 5, 5, 5])
    expect(voiceChords(chordParameters(DEFAULT_CHORDS, C_MAJOR)).map((chord) => chord.length)).toEqual(
      [3, 3, 3, 3],
    )
    // Triad, seventh, ninth, sus 2: three, four, five and three notes.
    const mixed = { ...DEFAULT_CHORDS, colours: [0, 2, 3, 4] }
    expect(chordParameters(mixed, C_MAJOR)).toMatchObject({
      chordColor1: 0,
      chordColor2: 2,
      chordColor3: 3,
      chordColor4: 4,
    })
    expect(voiceChords(chordParameters(mixed, C_MAJOR)).map((chord) => chord.length)).toEqual([
      3, 4, 5, 3,
    ])
    expect(chordNames(mixed, C_MAJOR).map(({ label }) => label)).toEqual(['C', 'Em7', 'Am9', 'Fsus2'])
    expect(withColour(DEFAULT_CHORDS, 2, 5).colours).toEqual([0, 0, 5, 0])
  })

  it('stays on one chord while it is held: all four places play it, in its colour', () => {
    const mixed = { ...DEFAULT_CHORDS, colours: [0, 2, 3, 4] }
    const held = chordParameters(mixed, C_MAJOR, 1)
    expect(held).toMatchObject({
      degree1: 2,
      degree2: 2,
      degree3: 2,
      degree4: 2,
      chordColor1: 2,
      chordColor2: 2,
      chordColor3: 2,
      chordColor4: 2,
    })
    const voiced = voiceChords(held)
    for (const chord of voiced) expect(chord).toEqual(voiced[0])
    // E G B D, wherever the voicing puts them.
    expect([...new Set(voiced[0].map((note) => note % 12))].sort((a, b) => a - b)).toEqual([
      2, 4, 7, 11,
    ])
    expect(chordParameters(mixed, C_MAJOR, null)).toEqual(chordParameters(mixed, C_MAJOR))
  })

  it('lasts 2, 4, 8 or 16 seconds a chord, the third filling the 32-second loop', () => {
    expect(CHORD_LENGTHS.map(({ seconds }) => seconds)).toEqual([2, 4, 8, 16])
    expect(CHORD_LENGTHS[DEFAULT_CHORDS.length].seconds * 4).toBe(32)
    expect(CHORD_RHYTHMS.map(({ value }) => value)).toEqual([0, 1, 2, 3, 4])
    expect(CHORD_FEELS.map(({ id, label }) => [id, label])).toEqual([
      [0, 'House'],
      [1, 'Open'],
      [2, 'Steps'],
    ])
  })
})

describe('chord scales', () => {
  it("leaves Lilt's three rows where they are and appends the rest", () => {
    expect(scales.slice(0, 3)).toEqual([
      [0, 2, 3, 5, 7, 8, 10],
      [0, 2, 4, 5, 7, 9, 11],
      [0, 2, 3, 5, 7, 9, 10],
    ])
    expect(scales).toHaveLength(6)
    for (const row of scales) expect(row).toHaveLength(7)
  })

  it('builds chords from a scale every locked key belongs to', () => {
    for (const { id, steps } of SCALES) {
      const row = scales[chordParameters(DEFAULT_CHORDS, { root: 0, scale: id }).scale]
      const outside = steps.filter((step) => !row.includes(step))
      // Whole tone is no mode's subset; Lydian shares four of its six notes.
      expect(outside).toEqual(id === 'whole-tone' ? [8, 10] : [])
    }
    expect(chordKeyName({ root: 2, scale: 'minor-pentatonic' })).toBe('D minor')
    expect(chordKeyName({ root: 10, scale: 'lydian' })).toBe('B♭ Lydian')
    expect(chordKeyName({ root: 4, scale: 'in-sen' })).toBe('E Phrygian')
  })
})

describe('generateChords', () => {
  it('composes four playable chords in every scale and feel, changing each one', () => {
    const random = seeded()
    for (const { id: scale } of SCALES) {
      for (const feel of modes) {
        const lock: ScaleLock = { root: 7, scale }
        let setup: ChordSetup = withFeel(DEFAULT_CHORDS, feel.id)
        const seen = new Set<string>()
        for (let trial = 0; trial < 15; trial += 1) {
          const next = generateChords(setup, lock, null, random)
          expect(next).toHaveLength(4)
          next.forEach((degree, i) => {
            expect(Number.isInteger(degree) && degree >= 0 && degree <= 6).toBe(true)
            expect(degree).not.toBe(setup.degrees[i])
            expect(degree).not.toBe(next[(i + 1) % 4])
          })
          const p = chordParameters({ ...setup, degrees: next }, lock)
          for (const chord of voiceChords(p)) {
            expect(chord.length).toBe(3)
            chord.forEach((note, i) => {
              expect(note).toBeGreaterThanOrEqual(0)
              expect(note).toBeLessThanOrEqual(127)
              if (i > 0) expect(note).toBeGreaterThan(chord[i - 1])
              // Every note of every chord is in the scale the chords are built from.
              expect(scales[p.scale]).toContain((((note - lock.root) % 12) + 12) % 12)
            })
          }
          seen.add(next.join(','))
          setup = { ...setup, degrees: next }
        }
        expect(seen.size).toBeGreaterThan(5)
      }
    }
  })

  it('keeps locked keys in tune with the chords: chord notes of a seven-note lock are scale notes', () => {
    const random = seeded(7)
    for (const scale of ['major', 'minor', 'dorian', 'lydian', 'mixolydian'] as const) {
      const lock: ScaleLock = { root: 3, scale }
      const degrees = generateChords(DEFAULT_CHORDS, lock, null, random)
      for (const chord of voiceChords(chordParameters({ ...DEFAULT_CHORDS, degrees }, lock))) {
        for (const note of chord) expect(inScale(note, lock)).toBe(true)
      }
    }
  })

  it('replaces one chord and leaves the other three', () => {
    const random = seeded(3)
    for (let index = 0; index < 4; index += 1) {
      for (let trial = 0; trial < 50; trial += 1) {
        const next = generateChords(DEFAULT_CHORDS, C_MAJOR, index, random)
        next.forEach((degree, i) => {
          if (i === index) expect(degree).not.toBe(DEFAULT_CHORDS.degrees[i])
          else expect(degree).toBe(DEFAULT_CHORDS.degrees[i])
        })
        expect(next[index]).not.toBe(next[(index + 1) % 4])
        expect(next[index]).not.toBe(next[(index + 3) % 4])
      }
    }
  })

  it('stays away from the diminished chord outside the Steps feel', () => {
    const random = seeded(11)
    // The degree whose triad is diminished, per scale row.
    const diminished = [1, 6, 5, 3, 2, 4]
    for (const { id: scale } of SCALES) {
      const lock: ScaleLock = { root: 0, scale }
      const row = chordParameters(DEFAULT_CHORDS, lock).scale
      let setup = DEFAULT_CHORDS
      for (let trial = 0; trial < 60; trial += 1) {
        const degrees = generateChords(setup, lock, null, random)
        expect(degrees).not.toContain(diminished[row])
        setup = { ...setup, degrees }
      }
    }
  })
})

describe('chordNames', () => {
  it('names the default loop in C major, with the notes that sound', () => {
    const names = chordNames(DEFAULT_CHORDS, C_MAJOR)
    expect(names.map(({ label }) => label)).toEqual(['C', 'Em', 'Am', 'F'])
    for (const { detail } of names) expect(detail).toMatch(/^\S+: (\S+ ){2}\S+$/)
  })

  it('colours the names, and names the Steps feel by its two notes', () => {
    expect(chordNames(withColour(DEFAULT_CHORDS, null, 2), C_MAJOR).map(({ label }) => label)).toEqual([
      'Cmaj7',
      'Em7',
      'Am7',
      'Fmaj7',
    ])
    const part = chordNames({ ...withFeel(DEFAULT_CHORDS, 2), degrees: [0, 1, 2, 3] }, { root: 2, scale: 'minor' })
    expect(part.map(({ label }) => label)).toEqual(['D · A', 'E · D', 'F · D', 'G · F'])
  })

  it('names a place of a held loop with the notes it sounds with while the loop stays on it', () => {
    const sevenths = withColour(DEFAULT_CHORDS, null, 2)
    const looped = chordNames(sevenths, C_MAJOR)
    for (const hold of [0, 1, 2, 3]) {
      const held = chordNames(sevenths, C_MAJOR, hold)
      // The chords are the same four; only how each one sits is another.
      expect(held.map(({ label }) => label)).toEqual(looped.map(({ label }) => label))
      const sounding = voiceChords(chordParameters(sevenths, C_MAJOR, hold))[0]
      const [, notes] = held[hold].detail.split(': ')
      expect(notes).toBe(sounding.map((note) => `${NAMES[note % 12]}${Math.floor(note / 12) - 1}`).join(' '))
    }
    // Em7 in the loop is led to from Cmaj7 and sits on its seventh; held, it sits on its fifth.
    expect(looped[1].detail).toBe('Em7/D: D2 E3 G4 B4')
    expect(chordNames(sevenths, C_MAJOR, 1)[1].detail).toBe('Em7/B: B1 E3 G4 D5')
  })
})

describe('withFeel', () => {
  it("brings the feel's rhythm and keeps a colour the feel has", () => {
    expect(withFeel(DEFAULT_CHORDS, 0)).toMatchObject({ feel: 0, rhythm: 4, colours: [0, 0, 0, 0] })
    expect(withFeel(withColour(DEFAULT_CHORDS, null, 2), 2)).toMatchObject({
      feel: 2,
      rhythm: 0,
      colours: [2, 2, 2, 2],
    })
    // Add 9 and sus 2 are not among the Steps feel's three; the seventh and the ninth are.
    expect(withFeel({ ...DEFAULT_CHORDS, colours: [1, 2, 3, 4] }, 2).colours).toEqual([0, 2, 3, 0])
    expect(chordColours(2).map(({ label }) => label)).toEqual(['Spare', 'Full', 'Bells'])
    expect(chordColours(1)).toHaveLength(6)
    // An id Lilt does not know falls back to Open.
    expect(chordParameters({ ...DEFAULT_CHORDS, feel: 9 }, C_MAJOR).style).toBe(1)
  })
})

describe('swapping a chord by hand', () => {
  it('changes one place and leaves the rest of the setup as it was', () => {
    const swapped = withChord(DEFAULT_CHORDS, 2, 4)
    expect(swapped.degrees).toEqual([0, 2, 4, 3])
    expect({ ...swapped, degrees: DEFAULT_CHORDS.degrees }).toEqual(DEFAULT_CHORDS)
    // The chord that is there already is no change at all.
    expect(withChord(DEFAULT_CHORDS, 2, 5)).toBe(DEFAULT_CHORDS)
  })

  it('lays the key out as a ring of thirds with home in the middle', () => {
    const ring = chordRing(1)
    expect(ring).toEqual([3, 5, 0, 2, 4, 6, 1])
    expect(ring[3]).toBe(0 + 2)
    const choices = chordPalette(DEFAULT_CHORDS, C_MAJOR, 0)
    expect(choices.map(({ label }) => label)).toEqual(['F', 'Am', 'C', 'Em', 'G', 'Bdim', 'Dm'])
    expect(choices.map(({ numeral }) => numeral)).toEqual(['IV', 'vi', 'I', 'iii', 'V', 'vii°', 'ii'])
    // Next to each other on the ring means two notes in common, all the way round.
    const triads = choices.map(({ notes }) => notes.split(' '))
    triads.forEach((triad, index) => {
      const next = triads[(index + 1) % triads.length]
      expect(triad.filter((note) => next.includes(note))).toHaveLength(2)
    })
    expect(choices[2]).toMatchObject({ degree: 0, notes: 'C E G', current: true, used: false })
    expect(choices.filter(({ used }) => used).map(({ label }) => label)).toEqual(['F', 'Am', 'Em'])
  })

  it('names the ring in every scale of the lock', () => {
    const numerals = (scale: ScaleLock['scale']) =>
      chordPalette(DEFAULT_CHORDS, { root: 2, scale }, 0)
        .sort((a, b) => a.degree - b.degree)
        .map(({ label, numeral }) => `${label} ${numeral}`)
    expect(numerals('minor')).toEqual([
      'Dm i',
      'Edim ii°',
      'F III',
      'Gm iv',
      'Am v',
      'B♭ VI',
      'C VII',
    ])
    expect(numerals('lydian')).toEqual([
      'D I',
      'E II',
      'F♯m iii',
      'A♭dim iv°',
      'A V',
      'Bm vi',
      'C♯m vii',
    ])
  })

  it('counts the notes a chord shares with the one it follows', () => {
    // The first place follows the fourth: F. The ring is F Am C Em G Bdim Dm.
    expect(chordPalette(DEFAULT_CHORDS, C_MAJOR, 0).map(({ shared }) => shared)).toEqual([
      3, 2, 1, 0, 0, 1, 2,
    ])
    // The second follows the first: C.
    expect(chordPalette(DEFAULT_CHORDS, C_MAJOR, 1).map(({ shared }) => shared)).toEqual([
      1, 2, 3, 2, 1, 0, 0,
    ])
    // Held, a swap is heard against the chord it replaces: the second place's own Em.
    expect(chordPalette(DEFAULT_CHORDS, C_MAJOR, 1, 1).map(({ shared }) => shared)).toEqual([
      0, 1, 2, 3, 2, 1, 0,
    ])
    // Sevenths share more: after Fmaj7, Cmaj7 keeps C and E and Am7 keeps A, C and E.
    const sevenths = chordPalette(withColour(DEFAULT_CHORDS, null, 2), C_MAJOR, 0)
    expect(sevenths.map(({ shared }) => shared)).toEqual([4, 3, 2, 1, 1, 2, 3])
    expect(sevenths[2].notes).toBe('C E G B')
    expect(sevenths[2].label).toBe('C')
  })

  it('moves a chord one step round the ring, and round its end', () => {
    expect(nudgeChord(DEFAULT_CHORDS, 0, 1).degrees).toEqual([2, 2, 5, 3])
    expect(nudgeChord(DEFAULT_CHORDS, 0, -1).degrees).toEqual([5, 2, 5, 3])
    // F is the ring's first chord: a step down comes round to Dm.
    expect(nudgeChord(DEFAULT_CHORDS, 3, -1).degrees).toEqual([0, 2, 5, 1])
    expect(nudgeChord(nudgeChord(DEFAULT_CHORDS, 3, -1), 3, 1)).toEqual(DEFAULT_CHORDS)
  })

  it('steps through the scale in the Steps feel, named by the note that moves', () => {
    const part = withFeel(DEFAULT_CHORDS, 2)
    expect(chordRing(2)).toEqual([0, 1, 2, 3, 4, 5, 6])
    const choices = chordPalette(part, { root: 2, scale: 'minor' }, 0)
    expect(choices.map(({ label }) => label)).toEqual(['D', 'E', 'F', 'G', 'A', 'B♭', 'C'])
    expect(choices.map(({ numeral }) => numeral)).toEqual(['1', '2', '3', '4', '5', '6', '7'])
    expect(choices.every(({ shared }) => shared === null)).toBe(true)
    expect(nudgeChord(part, 1, 1).degrees).toEqual([0, 3, 5, 3])
    expect(nudgeChord(part, 0, -1).degrees).toEqual([6, 2, 5, 3])
  })
})

describe('driftChords', () => {
  it('moves the second, third and fourth chord on in turn and keeps the first as home', () => {
    const random = seeded(5)
    let setup = DEFAULT_CHORDS
    const moved: number[] = []
    for (let pass = 1; pass <= 12; pass += 1) {
      const next = driftChords(setup, C_MAJOR, pass, random)
      const changed = next.degrees.flatMap((degree, slot) => (degree === setup.degrees[slot] ? [] : [slot]))
      expect(changed).toHaveLength(1)
      moved.push(changed[0])
      expect(next.degrees[0]).toBe(0)
      expect({ ...next, degrees: setup.degrees }).toEqual(setup)
      setup = next
    }
    expect(moved).toEqual([2, 3, 1, 2, 3, 1, 2, 3, 1, 2, 3, 1])
  })
})

describe('chordDrift', () => {
  const degrees = (drift: (round: number) => ChordSetup, rounds: number) =>
    Array.from({ length: rounds }, (_, round) => drift(round).degrees.join(' '))

  it('starts on the chords it is given and moves one on each round, the first staying home', () => {
    const drift = chordDrift(DEFAULT_CHORDS, C_MAJOR, 7)
    expect(drift(0)).toBe(DEFAULT_CHORDS)
    const moved: number[] = []
    for (let round = 1; round <= 9; round += 1) {
      const before = drift(round - 1).degrees
      const after = drift(round).degrees
      const changed = after.flatMap((degree, slot) => (degree === before[slot] ? [] : [slot]))
      expect(changed).toHaveLength(1)
      moved.push(changed[0])
      expect(after[0]).toBe(0)
    }
    expect(moved).toEqual([2, 3, 1, 2, 3, 1, 2, 3, 1])
  })

  it('is one sequence for one seed: asked again, in any order, or from a new start', () => {
    const drift = chordDrift(DEFAULT_CHORDS, C_MAJOR, 7)
    const forward = degrees(drift, 24)
    // Asked for a late round first, then the early ones.
    const again = chordDrift(DEFAULT_CHORDS, C_MAJOR, 7)
    expect(again(23).degrees.join(' ')).toBe(forward[23])
    expect(again(3).degrees.join(' ')).toBe(forward[3])
    expect(degrees(again, 24)).toEqual(forward)
    // The same round is the same object: a render and the panel can compare by identity.
    expect(drift(5)).toBe(drift(5))
  })

  it('is another sequence for another seed, and for other chords to start from', () => {
    const seven = degrees(chordDrift(DEFAULT_CHORDS, C_MAJOR, 7), 16)
    expect(degrees(chordDrift(DEFAULT_CHORDS, C_MAJOR, 8), 16)).not.toEqual(seven)
    const other = withChord(DEFAULT_CHORDS, 1, 5)
    expect(degrees(chordDrift(other, C_MAJOR, 7), 16).slice(1)).not.toEqual(seven.slice(1))
  })

  it('keeps what is not the chords: feel, rhythm, length and the Drift switch itself', () => {
    const setup: ChordSetup = { ...DEFAULT_CHORDS, length: 3, octave: 4, drift: true }
    const later = chordDrift(setup, C_MAJOR, 7)(5)
    expect({ ...later, degrees: setup.degrees }).toEqual(setup)
  })

  it('takes a round that is not a whole number from 0 as the one it is in', () => {
    const drift = chordDrift(DEFAULT_CHORDS, C_MAJOR, 7)
    expect(drift(-3)).toBe(drift(0))
    expect(drift(2.9)).toBe(drift(2))
    expect(drift(Number.NaN)).toBe(drift(0))
  })
})

describe('chords in the arrangement document', () => {
  it('keeps Drift with the chords, and only when it is on', () => {
    expect(chordsToJson(DEFAULT_CHORDS)).not.toHaveProperty('drift')
    const drifting: ChordSetup = { ...DEFAULT_CHORDS, drift: true }
    expect(chordsToJson(drifting)).toMatchObject({ drift: true })
    expect(chordsFromJson(JSON.parse(JSON.stringify(chordsToJson(drifting))))).toEqual(drifting)
    expect(chordsFromJson({ ...chordsToJson(DEFAULT_CHORDS), drift: 'yes' })).toEqual(DEFAULT_CHORDS)
    expect(sameChords(drifting, { ...DEFAULT_CHORDS, drift: true })).toBe(true)
    expect(sameChords(drifting, DEFAULT_CHORDS)).toBe(false)
    expect(sameChords({ ...DEFAULT_CHORDS, drift: false }, DEFAULT_CHORDS)).toBe(true)
    expect(sameChords(withChord(DEFAULT_CHORDS, 1, 5), DEFAULT_CHORDS)).toBe(false)
  })

  it('reads back what it wrote', () => {
    const setup: ChordSetup = {
      feel: 0,
      colours: [0, 2, 3, 4],
      rhythm: 3,
      length: 1,
      octave: 4,
      degrees: [5, 3, 0, 4],
    }
    expect(chordsFromJson(JSON.parse(JSON.stringify(chordsToJson(setup))))).toEqual(setup)
    expect(chordsFromJson(chordsToJson(DEFAULT_CHORDS))).toEqual(DEFAULT_CHORDS)
  })

  it('takes the default for whatever is missing or out of range', () => {
    expect(chordsFromJson(undefined)).toBe(DEFAULT_CHORDS)
    expect(chordsFromJson([1, 2])).toBe(DEFAULT_CHORDS)
    expect(chordsFromJson({})).toEqual(DEFAULT_CHORDS)
    expect(
      chordsFromJson({ feel: 9, colours: [1, 99], rhythm: -1, length: 7, octave: 12, degrees: [6, 7, 1.5] }),
    ).toEqual({ ...DEFAULT_CHORDS, colours: [1, 0, 0, 0], degrees: [6, 2, 5, 3] })
    // A feel brings its own rhythm and colours when the document names no others.
    expect(chordsFromJson({ feel: 0 })).toMatchObject({ feel: 0, rhythm: 4 })
    expect(chordsFromJson({ feel: 2, colours: [1, 2, 3, 4] }).colours).toEqual([0, 2, 3, 0])
  })
})

describe('keyMode', () => {
  it('is the seven-note mode a scale is, or the one the chords take for a scale of fewer notes', () => {
    expect(keyMode({ root: 0, scale: 'major' })).toBe('major')
    expect(keyMode({ root: 4, scale: 'minor' })).toBe('minor')
    expect(keyMode({ root: 2, scale: 'dorian' })).toBe('dorian')
    expect(keyMode({ root: 5, scale: 'lydian' })).toBe('lydian')
    expect(keyMode({ root: 7, scale: 'mixolydian' })).toBe('mixolydian')
    expect(keyMode({ root: 0, scale: 'major-pentatonic' })).toBe('major')
    expect(keyMode({ root: 0, scale: 'minor-pentatonic' })).toBe('minor')
    // The mode is the one the chords of that scale are named in: the same key by name.
    for (const { id, steps } of SCALES) {
      const mode = keyMode({ root: 0, scale: id })
      expect(chordKeyName({ root: 0, scale: id }).toLowerCase(), id).toBe(`c ${mode}`)
      if (steps.length === 7) expect(mode, id).toBe(id)
    }
  })
})
