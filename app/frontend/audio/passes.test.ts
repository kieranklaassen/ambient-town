// The seed and the counted passes: everything left to chance is a function
// of the two, so it can be asked again and gives the same answer.

import { createScore, soundsOnPass } from '@kieranklaassen/live-mix'
import { afterEach, describe, expect, it } from 'vitest'

import { LOOP_LENGTH_SEC } from './arrangement-score'
import { playedLoop, setPlayedLoop } from './loop-brace'
import { DEFAULT_BARS, setFieldBars } from './tempo'
import {
  CHANCE_CHOICES,
  DEFAULT_SEED,
  MAX_EXPORT_PASSES,
  MAX_EXPORT_SEC,
  SEED_MAX,
  SEED_MIN,
  anotherSeed,
  chanceChoice,
  chanceLabel,
  clampChance,
  clampExportPasses,
  clampSeed,
  driftRandom,
  maxExportPasses,
  passOfLane,
  pieceSeconds,
  readStoredExportPasses,
  seedOf,
  soundPasses,
  soundingPasses,
  storeExportPasses,
  strokeSounds,
} from './passes'

describe('the seed', () => {
  it('is a whole number from 1 to 9999, whatever is typed', () => {
    expect(clampSeed(7)).toBe(7)
    expect(clampSeed(7.4)).toBe(7)
    expect(clampSeed(0)).toBe(SEED_MIN)
    expect(clampSeed(-3)).toBe(SEED_MIN)
    expect(clampSeed(123_456)).toBe(SEED_MAX)
    expect(clampSeed(Number.NaN)).toBe(DEFAULT_SEED)
    expect(clampSeed(Infinity)).toBe(DEFAULT_SEED)
  })

  it('is read from the score, and is 0 for a piece saved before it had one', () => {
    const score = createScore()
    expect(seedOf(score)).toBe(0)
    expect(seedOf({ ...score, transport: { ...score.transport, seed: 42 } })).toBe(42)
  })

  it('is replaced by another one, never the same, across the whole range', () => {
    for (const current of [SEED_MIN, 2, 5000, SEED_MAX]) {
      expect(anotherSeed(current, () => 0)).toBe(current === SEED_MIN ? SEED_MIN + 1 : SEED_MIN)
      expect(anotherSeed(current, () => 0.999999)).toBe(current === SEED_MAX ? SEED_MAX - 1 : SEED_MAX)
      for (let step = 0; step < 200; step += 1) {
        const picked = anotherSeed(current, () => step / 200)
        expect(picked).not.toBe(current)
        expect(picked).toBeGreaterThanOrEqual(SEED_MIN)
        expect(picked).toBeLessThanOrEqual(SEED_MAX)
        expect(Number.isInteger(picked)).toBe(true)
      }
    }
  })
})

describe('a stroke left to chance', () => {
  const stroke = (id: string, chance: number) => ({ id, chance })

  it('sounds on every pass at 1 and on none at 0', () => {
    expect(soundingPasses(stroke('a', 1), 7, 12)).toEqual([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])
    expect(soundingPasses(stroke('a', 0), 7, 12)).toEqual([])
  })

  it('sounds on about its share of the passes', () => {
    for (const { value } of CHANCE_CHOICES) {
      const heard = soundingPasses(stroke('share', value), 3, 4000).length
      expect(heard / 4000).toBeGreaterThan(value - 0.03)
      expect(heard / 4000).toBeLessThan(value + 0.03)
    }
  })

  it('is the same every time for one seed, and something else for another', () => {
    const one = soundingPasses(stroke('a', 0.5), 7, 64)
    expect(soundingPasses(stroke('a', 0.5), 7, 64)).toEqual(one)
    expect(soundingPasses(stroke('a', 0.5), 8, 64)).not.toEqual(one)
    // Two strokes of one piece do not move together.
    expect(soundingPasses(stroke('b', 0.5), 7, 64)).not.toEqual(one)
  })

  it('keeps the passes it had when its chance is raised', () => {
    const quarter = soundingPasses(stroke('a', 0.25), 7, 200)
    const half = soundingPasses(stroke('a', 0.5), 7, 200)
    const most = soundingPasses(stroke('a', 0.75), 7, 200)
    for (const pass of quarter) expect(half).toContain(pass)
    for (const pass of half) expect(most).toContain(pass)
  })

  it('asks what the scheduler asks: the page and the audio agree on every pass', () => {
    for (let pass = 0; pass < 100; pass += 1) {
      expect(strokeSounds(stroke('a', 2 / 3), pass, 11)).toBe(soundsOnPass({ id: 'a', chance: 2 / 3 }, pass, 11))
    }
  })

  it('has a chance from 0 to 1, shown as the nearest choice or a percentage', () => {
    expect(clampChance(1.4)).toBe(1)
    expect(clampChance(-1)).toBe(0)
    expect(clampChance(Number.NaN)).toBe(1)
    expect(chanceChoice(1).label).toBe('Every pass')
    expect(chanceChoice(0.66).label).toBe('2 in 3')
    expect(chanceChoice(0.1).label).toBe('1 in 4')
    expect(chanceLabel(1)).toBe('every pass')
    expect(chanceLabel(2 / 3)).toBe('2 in 3')
    expect(chanceLabel(0.25)).toBe('1 in 4')
    expect(chanceLabel(0.6)).toBe('60%')
  })
})

describe('where the piece is', () => {
  it('is the passes gone by and the place in this one', () => {
    expect(pieceSeconds(0, 0)).toBe(0)
    expect(pieceSeconds(0, 12.5)).toBe(12.5)
    expect(pieceSeconds(3, 12.5)).toBe(3 * LOOP_LENGTH_SEC + 12.5)
    expect(pieceSeconds(-1, 4)).toBe(4)
  })
})

describe('the pass a sound is on', () => {
  it('is the transport’s for a sound on the field’s loop, whatever the run says', () => {
    expect(passOfLane(LOOP_LENGTH_SEC, 5, 5 * LOOP_LENGTH_SEC + 3)).toBe(5)
    // Played through once with the loop off, the run is only the place: the pass is still the one counted.
    expect(passOfLane(LOOP_LENGTH_SEC, 5, 3)).toBe(5)
  })

  it('is the lane’s own for a sound that loops at a length of its own', () => {
    // 19 passes of the field are 16 of a 38 second lane.
    expect(passOfLane(38, 19, 19 * LOOP_LENGTH_SEC)).toBe(16)
    expect(passOfLane(38, 1, LOOP_LENGTH_SEC + 2)).toBe(0)
    expect(passOfLane(38, 1, LOOP_LENGTH_SEC + 6)).toBe(1)
  })

  it('is told per sound', () => {
    const sounds = [
      { sampleId: 3, laneSec: LOOP_LENGTH_SEC },
      { sampleId: 9, laneSec: 38 },
    ]
    expect([...soundPasses(sounds, 4, 4 * LOOP_LENGTH_SEC + 10)]).toEqual([
      [3, 4],
      [9, 3],
    ])
  })

  describe('with the loop around a part of the piece', () => {
    afterEach(() => setPlayedLoop(null))

    const sounds = [
      { sampleId: 3, laneSec: LOOP_LENGTH_SEC },
      { sampleId: 9, laneSec: 38 },
      { sampleId: 12, laneSec: 51.2 },
    ]

    it('is the transport’s for every sound: a lane of its own length comes round with the brace', () => {
      setPlayedLoop({ startSec: 8, endSec: 12 })
      expect([...soundPasses(sounds, 4, 4 * LOOP_LENGTH_SEC + 10)]).toEqual([
        [3, 4],
        [9, 4],
        [12, 4],
      ])
      // The run is counted in passes of the brace: forty of 4 s are 160 s, which a 38 s lane would call its fifth.
      expect(passOfLane(38, 40, 40 * 4 + 1)).toBe(4)
      expect([...soundPasses(sounds, 40, 40 * 4 + 1).values()]).toEqual([40, 40, 40])
      expect([...soundPasses(sounds, 0, 0).values()]).toEqual([0, 0, 0])
    })

    it('is each lane’s own again once the loop is the whole piece', () => {
      setPlayedLoop({ startSec: 8, endSec: 12 })
      expect(soundPasses(sounds, 4, 4 * LOOP_LENGTH_SEC + 10).get(9)).toBe(4)
      setPlayedLoop(null)
      expect(playedLoop()).toBeNull()
      expect([...soundPasses(sounds, 4, 4 * LOOP_LENGTH_SEC + 10)]).toEqual([
        [3, 4],
        [9, 3],
        [12, 2],
      ])
    })

    it('draws a stroke left to chance on the transport’s pass, where its lane would have drawn it on another', () => {
      const stroke = { id: 'maybe', chance: 0.5 }
      const lane = [{ sampleId: 9, laneSec: 38 }]
      let apart = 0
      for (let pass = 0; pass < 32; pass += 1) {
        const run = pass * LOOP_LENGTH_SEC + 1
        setPlayedLoop(null)
        const own = soundPasses(lane, pass, run).get(9)!
        setPlayedLoop({ startSec: 8, endSec: 12 })
        const together = soundPasses(lane, pass, run).get(9)!
        expect(together).toBe(pass)
        expect(strokeSounds(stroke, together, 7)).toBe(soundsOnPass(stroke, pass, 7))
        if (own !== together) apart += 1
      }
      // The lane had slid from the field, so the two are told apart.
      expect(apart).toBeGreaterThan(0)
    })
  })

  it('draws a stroke on a lane as the library draws it: on the lane’s counted pass', () => {
    const stroke = { id: 'maybe', chance: 0.5 }
    const lane = 38
    const drawn: boolean[] = []
    for (let run = 0; run < 16 * lane; run += lane) {
      const on = passOfLane(lane, Math.floor(run / LOOP_LENGTH_SEC), run + 1)
      expect(strokeSounds(stroke, on, 7)).toBe(soundsOnPass(stroke, drawn.length, 7))
      drawn.push(strokeSounds(stroke, on, 7))
    }
    expect(drawn.filter(Boolean).length).toBeGreaterThan(3)
    expect(drawn.filter(Boolean).length).toBeLessThan(13)
  })
})

describe('the drift’s draws', () => {
  const draws = (seed: number, round: number, count = 6) => {
    const random = driftRandom(seed, round)
    return Array.from({ length: count }, () => random())
  }

  it('are the same for a seed and a round, and others for another of either', () => {
    expect(draws(7, 3)).toEqual(draws(7, 3))
    expect(draws(7, 4)).not.toEqual(draws(7, 3))
    expect(draws(8, 3)).not.toEqual(draws(7, 3))
    for (const draw of draws(7, 3, 200)) {
      expect(draw).toBeGreaterThanOrEqual(0)
      expect(draw).toBeLessThan(1)
    }
  })
})

describe('the passes of an export', () => {
  it('are a whole number from 1 to the most there may be', () => {
    expect(clampExportPasses(10)).toBe(10)
    expect(clampExportPasses(0)).toBe(1)
    expect(clampExportPasses(2.6)).toBe(3)
    expect(clampExportPasses(1000)).toBe(MAX_EXPORT_PASSES)
    expect(clampExportPasses(Number.NaN)).toBe(1)
  })

  it('are kept as they were chosen, whatever the piece that is open has room for', () => {
    const kept = new Map<string, string>()
    const storage = {
      getItem: (key: string) => kept.get(key) ?? null,
      setItem: (key: string, value: string) => void kept.set(key, value),
    }
    storeExportPasses(storage, 20)
    // 256 bars at 120 bpm have room for seven: the twenty are still what the browser keeps.
    setFieldBars(256)
    try {
      expect(readStoredExportPasses(storage)).toBe(20)
      expect(clampExportPasses(readStoredExportPasses(storage))).toBe(7)
      storeExportPasses(storage, 30)
      expect(kept.size).toBe(1)
      expect([...kept.values()]).toEqual(['30'])
    } finally {
      setFieldBars(DEFAULT_BARS)
    }
    expect(clampExportPasses(readStoredExportPasses(storage))).toBe(30)
  })

  it('are fewer for a long piece: an export is never longer than forty passes were at the slowest tempo', () => {
    // Sixteen bars at any tempo: forty, as before.
    expect(maxExportPasses(32)).toBe(40)
    expect(maxExportPasses(96)).toBe(40)
    expect(MAX_EXPORT_SEC).toBe(40 * 96)
    // 64 bars at 120 bpm are 128 s: thirty of them fit.
    expect(maxExportPasses(128)).toBe(30)
    // 256 bars at 120 bpm, and at the slowest tempo: seven, and two.
    expect(maxExportPasses(512)).toBe(7)
    expect(maxExportPasses(1536)).toBe(2)
    // Always the one pass, and a float length a hair over a whole division does not lose one.
    expect(maxExportPasses(5000)).toBe(1)
    expect(maxExportPasses(3840 / 30 + 1e-12)).toBe(30)
    expect(clampExportPasses(40, maxExportPasses(512))).toBe(7)
    // Left out, the length is the field's as it is now.
    expect(maxExportPasses()).toBe(maxExportPasses(LOOP_LENGTH_SEC))
  })

  it('are kept in the browser, and are 1 where nothing is kept or can be', () => {
    const kept = new Map<string, string>()
    const storage = {
      getItem: (key: string) => kept.get(key) ?? null,
      setItem: (key: string, value: string) => void kept.set(key, value),
    }
    expect(readStoredExportPasses(storage)).toBe(1)
    storeExportPasses(storage, 12)
    expect(readStoredExportPasses(storage)).toBe(12)
    storeExportPasses(storage, 400)
    expect(readStoredExportPasses(storage)).toBe(MAX_EXPORT_PASSES)
    kept.set([...kept.keys()][0], 'lots')
    expect(readStoredExportPasses(storage)).toBe(1)
    expect(readStoredExportPasses(null)).toBe(1)
    const broken = {
      getItem: (): string | null => {
        throw new Error('no storage')
      },
      setItem: (): void => {
        throw new Error('no storage')
      },
    }
    expect(readStoredExportPasses(broken)).toBe(1)
    expect(() => storeExportPasses(broken, 3)).not.toThrow()
  })
})
