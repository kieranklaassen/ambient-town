import { describe, expect, it } from 'vitest'

import { ChordEngine, type ChordParameters } from './chord-engine'
import fixtures from './lilt/engine-fixtures.json'
import { defaults, voiceChords } from './lilt/music'

type Event = [beat: number, note: number, velocity: number, on: number]

interface Fixture {
  name: string
  startPpq: number
  bpm: number
  rate: number
  samples: number
  parameters: ChordParameters
  /** [sample, note, velocity, on] as Lilt's C++ engine emitted them in one block. */
  events: [number, number, number, number][]
}

function collect() {
  const events: Event[] = []
  return { events, emit: (beat: number, note: number, velocity: number, on: boolean) => events.push([beat, note, velocity, on ? 1 : 0]) }
}

/** Runs `engine` over `from`..`to` in windows of the given sizes, repeated. */
function run(engine: ChordEngine, p: ChordParameters, from: number, to: number, sizes: number[] = [to - from]) {
  const { events, emit } = collect()
  let at = from
  for (let i = 0; at < to; i += 1) {
    const next = Math.min(to, at + sizes[i % sizes.length])
    engine.process(p, at, next, emit)
    at = next
  }
  return events
}

const HELD: ChordParameters = { ...defaults, strum: 0, humanize: 0, gate: 50, color: 3 }

describe('ChordEngine against Lilt', () => {
  for (const fixture of fixtures as Fixture[]) {
    it(`emits what the C++ engine does: ${fixture.name}`, () => {
      const perSample = fixture.bpm / (60 * fixture.rate)
      const end = fixture.startPpq + fixture.samples * perSample
      // Uneven windows, as a timer would cut them.
      const events = run(new ChordEngine({ beatsPerMinute: fixture.bpm }), fixture.parameters, fixture.startPpq, end, [
        0.013, 0.2, 0.0071, 1.37,
      ])
      // The plugin emits on the first sample whose centre has passed the event.
      const sampled = events.map(([beat, note, velocity, on]) => [
        Math.ceil((beat - fixture.startPpq) / perSample - 0.5 - 1e-6) + 0,
        note,
        velocity,
        on,
      ])
      expect(sampled).toEqual(fixture.events)
    })
  }
})

describe('ChordEngine', () => {
  it('plays four chords a loop, each for its gate, and reports the step', () => {
    const engine = new ChordEngine()
    const p = { ...HELD, bars: 0 }
    const events = run(engine, p, 0, 16)
    const chords = voiceChords(p)
    expect(events.filter(([, , , on]) => on).map(([beat, note]) => [beat, note])).toEqual(
      chords.flatMap((chord, step) => chord.map((note) => [step * 4, note])),
    )
    expect(events.filter(([, , , on]) => !on).map(([beat]) => beat)).toEqual(
      chords.flatMap((chord, step) => chord.map(() => step * 4 + 2)),
    )
    expect(engine.step).toBe(3)
    // The loop comes round to the first chord.
    expect(run(engine, p, 16, 17).map(([, note]) => note)).toEqual(chords[0])
    expect(engine.step).toBe(0)
  })

  it('gives the same events however the windows are cut', () => {
    for (let rhythm = 0; rhythm < 5; rhythm += 1) {
      const p = { ...defaults, rhythm, strum: 27, swing: 37, gate: 81, color: 3, bars: 0 }
      const whole = run(new ChordEngine({ beatsPerMinute: 123 }), p, 0, 40)
      const cut = run(new ChordEngine({ beatsPerMinute: 123 }), p, 0, 40, [0.01, 0.37, 0.002, 2.5, 0.11])
      expect(cut).toEqual(whole)
      expect(whole.length).toBeGreaterThan(20)
    }
  })

  it('waits for the next chord when started between hits, as the plugin does', () => {
    const engine = new ChordEngine()
    expect(run(engine, HELD, 1.25, 3.9)).toEqual([])
    expect(engine.step).toBe(-1)
    expect(run(engine, HELD, 3.9, 4.1).every(([beat, , , on]) => beat === 4 && on)).toBe(true)
  })

  it('ends sounding notes and picks the grid up again after a jump', () => {
    const engine = new ChordEngine()
    const p = { ...HELD, gate: 100, bars: 0 }
    const chords = voiceChords(p)
    run(engine, p, 0, 1)
    const events = run(engine, p, 8, 9)
    expect(events.map(([beat, note, , on]) => [beat, note, on])).toEqual([
      ...chords[0].map((note) => [8, note, 0]),
      ...chords[2].map((note) => [8, note, 1]),
    ])
  })

  it('goes silent when disabled or handed a broken position, and stays so', () => {
    const engine = new ChordEngine()
    run(engine, HELD, 0, 1)
    const off = run(engine, { ...HELD, enabled: 0 }, 1, 1.1)
    expect(off).toHaveLength(5)
    expect(off.every(([beat, , , on]) => beat === 1 && !on)).toBe(true)
    expect(run(engine, { ...HELD, enabled: 0 }, 1.1, 9)).toEqual([])
    expect(run(new ChordEngine(), HELD, Number.NaN, 4)).toEqual([])
    expect(run(new ChordEngine(), HELD, 4, 4)).toEqual([])
  })

  it('takes a new harmony on the next hit', () => {
    const engine = new ChordEngine()
    const p = { ...HELD, rhythm: 2, bars: 0 }
    run(engine, p, 0, 0.9)
    const changed = { ...p, degree1: 3 }
    const events = run(engine, changed, 0.9, 1.1)
    expect(events.filter(([, , , on]) => on).map(([beat, note]) => [beat, note])).toEqual(
      voiceChords(changed)[0].map((note) => [1, note]),
    )
  })

  it('keeps every velocity in range and repeats its variation', () => {
    const p = { ...defaults, rhythm: 3, humanize: 127, velocity: 120, bars: 0 }
    const first = run(new ChordEngine(), p, 0, 16)
    const velocities = first.filter(([, , , on]) => on).map(([, , velocity]) => velocity)
    expect(Math.min(...velocities)).toBeGreaterThanOrEqual(1)
    expect(Math.max(...velocities)).toBe(127)
    expect(new Set(velocities).size).toBeGreaterThan(10)
    expect(run(new ChordEngine(), p, 0, 16)).toEqual(first)
  })
})

describe('ChordEngine joining a held chord', () => {
  const p = { ...defaults, rhythm: 0, bars: 1, gate: 90, strum: 0, humanize: 0 }
  const chords = voiceChords(p)

  it('sounds the chord in progress at once, until its own end', () => {
    const engine = new ChordEngine({ join: true })
    // Eight beats a chord: beat 11 is three beats into the second one.
    const events = run(engine, p, 11, 24)
    expect(engine.step).toBe(2)
    expect(events.map(([beat, note, , on]) => [beat, note, on])).toEqual([
      ...chords[1].map((note) => [11, note, 1]),
      ...chords[1].map((note) => [8 + 7.2, note, 0]),
      ...chords[2].map((note) => [16, note, 1]),
      ...chords[2].map((note) => [16 + 7.2, note, 0]),
    ])
  })

  it('strums the joined chord from where it joins', () => {
    const engine = new ChordEngine({ join: true })
    const ons = run(engine, { ...p, strum: 40 }, 11, 12).map(([beat]) => beat)
    expect(ons[0]).toBe(11)
    expect(ons[ons.length - 1]).toBeCloseTo(11 + 0.08, 9)
  })

  it('leaves a chord about to end alone, and never joins a pulse', () => {
    expect(run(new ChordEngine({ join: true }), p, 14.5, 15.9)).toEqual([])
    expect(run(new ChordEngine({ join: true }), { ...p, rhythm: 1 }, 0.5, 1.9)).toEqual([])
  })

  it('answers a new harmony for the chord being held at once, and only then', () => {
    const engine = new ChordEngine({ join: true })
    run(engine, p, 0, 2)
    // Another fourth chord: voice leading may move its neighbours, the held first chord here stays.
    const later = { ...p, degree3: 4 }
    expect(voiceChords(later)[0]).toEqual(chords[0])
    expect(run(engine, later, 2, 3)).toEqual([])
    const now = { ...later, degree1: 3 }
    const revoiced = voiceChords(now)
    expect(run(engine, now, 3, 4).map(([beat, note, , on]) => [beat, note, on])).toEqual([
      ...chords[0].map((note) => [3, note, 0]),
      ...revoiced[0].map((note) => [3, note, 1]),
    ])
    expect(engine.step).toBe(0)
    // The grid has not moved: the second chord still lands on beat 8.
    const next = run(engine, now, 4, 9).filter(([, , , on]) => on)
    expect(next.map(([beat, note]) => [beat, note])).toEqual(revoiced[1].map((note) => [8, note]))
  })

  it('lets a held chord ring on when a neighbour changes how it would be spaced', () => {
    // A swap elsewhere in the loop that makes the voice leading respace the first chord.
    const swap = [1, 2, 3, 4, 5, 6]
      .flatMap((degree) => [
        { ...p, degree2: degree },
        { ...p, degree4: degree },
      ])
      .find((candidate) => voiceChords(candidate)[0].some((note, i) => note !== chords[0][i]))
    if (!swap) throw new Error('no neighbour respaces the first chord')
    const engine = new ChordEngine({ join: true })
    run(engine, p, 0, 2)
    // Still the same chord in the same place: it is not struck again.
    expect(run(engine, swap, 2, 7)).toEqual([])
    // Its own end is the old spacing's; the next chord is the new loop's.
    const rest = run(engine, swap, 7, 9).map(([beat, note, , on]) => [beat, note, on])
    expect(rest).toEqual([
      ...chords[0].map((note) => [7.2, note, 0]),
      ...voiceChords(swap)[1].map((note) => [8, note, 1]),
    ])
    // The chord itself moving, here by an octave, is heard at once.
    const higher = { ...swap, octave: swap.octave + 1 }
    const moved = run(engine, higher, 9, 10).map(([beat, note, , on]) => [beat, note, on])
    expect(moved).toEqual([
      ...voiceChords(swap)[1].map((note) => [9, note, 0]),
      ...voiceChords(higher)[1].map((note) => [9, note, 1]),
    ])
  })
})

describe('ChordEngine and the chord that sounds', () => {
  // In C major: I, IV, V, ii, each a beat-long bar of four, every chord a plain triad.
  const LOOP: ChordParameters = { ...HELD, bars: 0, root: 0, scale: 1, color: 0, chordColor1: 0, chordColor2: 0, chordColor3: 0, chordColor4: 0, degree1: 0, degree2: 3, degree3: 4, degree4: 1 }

  it("names the root of the chord the last hit played, and none while silent", () => {
    const engine = new ChordEngine()
    expect(engine.chordRoot).toBeNull()
    const roots: (number | null)[] = []
    for (const beat of [0, 4, 8, 12]) {
      run(engine, LOOP, beat, beat + 1)
      roots.push(engine.chordRoot)
    }
    expect(roots).toEqual([0, 5, 7, 2])
    engine.stop(() => {}, 13)
    expect(engine.chordRoot).toBeNull()
  })

  // Every feel's gate ends a chord before the next hit (62, 78 and 94), and a full gate holds it to the hit.
  it.each([62, 78, 94, 100])('says which notes a hit strikes again that the hit before struck, at a gate of %i', (gate) => {
    const engine = new ChordEngine()
    const p = { ...LOOP, gate, voiceLeading: 1 }
    const again: number[] = []
    const fresh: number[] = []
    engine.process(p, 0, 4 + 1e-6, () => {})
    engine.process(p, 4 + 1e-6, 12 + 1e-6, (_beat, note, _velocity, on, struck) => {
      if (on && engine.chordRoot === 2) (struck ? again : fresh).push(note)
    })
    // From V to ii: the notes the two chords share are struck again, the rest are new.
    const [, , five, two] = voiceChords(p)
    const v = new Set(five)
    expect([...again, ...fresh].sort()).toEqual([...two].sort())
    expect(again.length).toBeGreaterThan(0)
    expect(again.every((note) => v.has(note))).toBe(true)
    expect(fresh.every((note) => !v.has(note))).toBe(true)
  })

  it('strikes nothing again after a jump or a stop', () => {
    const engine = new ChordEngine()
    const p = { ...LOOP, gate: 78, voiceLeading: 1 }
    const struck: boolean[] = []
    // I, then a stop just before IV, which shares a note with it; then IV from its own hit.
    engine.process(p, 0, 4 - 1e-6, () => {})
    engine.stop(() => {}, 4 - 1e-6)
    engine.process(p, 4, 8, (_beat, _note, _velocity, on, again) => {
      if (on && engine.chordRoot === 5) struck.push(again === true)
    })
    expect(struck.length).toBeGreaterThan(0)
    expect(struck.some(Boolean)).toBe(false)
  })
})
