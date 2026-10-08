// A piece playing by itself: where the wander takes it bar by bar. The hands
// are a stand-in that keeps what was asked of it, with a dial arriving where
// it was sent, as it has by the next bar.

import { describe, expect, it } from 'vitest'

import {
  DRIFT,
  DRIFT_BARS,
  STAY_BARS,
  createWander,
  driftedDials,
  followsRules,
  sceneAfter,
  stayBars,
  type WanderDial,
  type WanderHands,
  type WanderScene,
} from './wander'

const scene = (id: string, init: Partial<WanderScene> = {}): WanderScene => ({ id, rule: false, dials: [], ...init })

const THREE = [scene('dawn'), scene('noon'), scene('night')]
const RESTING: WanderDial[] = [
  { id: 'energy', value: 1 },
  { id: 'space', value: 0.5 },
  { id: 'tone', value: 0.5 },
]

interface Piece {
  scenes?: WanderScene[]
  scene?: string | null
  dials?: WanderDial[]
  loopBars?: number
  /** What chance answers, one after another, and then the last of them again. */
  draws?: number[]
}

function piece(init: Piece = {}) {
  const went: string[] = []
  const moved: { id: string; value: number; seconds: number }[] = []
  const state = { scene: init.scene ?? null, dials: (init.dials ?? RESTING).map((dial) => ({ ...dial })) }
  const draws = [...(init.draws ?? [0.5])]
  const hands: WanderHands = {
    scenes: () => init.scenes ?? [],
    scene: () => state.scene,
    dials: () => state.dials,
    loopBars: () => init.loopBars ?? 16,
    barSeconds: () => 4,
    go(to) {
      went.push(to)
      state.scene = to
    },
    dial(id, value, seconds) {
      moved.push({ id, value, seconds })
      const dial = state.dials.find((candidate) => candidate.id === id)
      if (dial) dial.value = value
    },
  }
  const wander = createWander(hands, () => (draws.length > 1 ? draws.shift()! : draws[0]!))
  const bars = (count: number) => {
    for (let bar = 0; bar < count; bar += 1) wander.bar()
  }
  return { wander, bars, went, moved, state }
}

describe('how long the wander stays in a scene', () => {
  it('is one pass of the loop, and never under eight bars nor over thirty-two', () => {
    expect(stayBars(16)).toBe(16)
    expect(stayBars(4)).toBe(STAY_BARS.min)
    expect(stayBars(256)).toBe(STAY_BARS.max)
    expect(stayBars(Number.NaN)).toBe(STAY_BARS.min)
  })
})

describe('the scene the wander goes to next', () => {
  it('is the one after in the row, the first after the last, and the first from none', () => {
    expect(sceneAfter(THREE, null)).toBe('dawn')
    expect(sceneAfter(THREE, 'dawn')).toBe('noon')
    expect(sceneAfter(THREE, 'night')).toBe('dawn')
    expect(sceneAfter(THREE, 'gone')).toBe('dawn')
  })

  it('is nowhere in a piece with no scenes, or from the only one', () => {
    expect(sceneAfter([], null)).toBeNull()
    expect(sceneAfter([scene('only')], 'only')).toBeNull()
    expect(sceneAfter([scene('only')], null)).toBe('only')
  })
})

describe('a piece with scenes and no rules', () => {
  it('goes through its scenes in the order of their row, each for one pass of the loop', () => {
    const { bars, went } = piece({ scenes: THREE, scene: 'dawn', loopBars: 16 })
    bars(16)
    expect(went).toEqual([])
    bars(1)
    expect(went).toEqual(['noon'])
    // The bar that asked is the bar it lands on: every stay is as long as the first.
    bars(15)
    expect(went).toEqual(['noon'])
    bars(1)
    expect(went).toEqual(['noon', 'night'])
    bars(15)
    expect(went).toEqual(['noon', 'night'])
    bars(1)
    expect(went).toEqual(['noon', 'night', 'dawn'])
  })

  it('goes to the first scene at once when the music is in none', () => {
    const { bars, went } = piece({ scenes: THREE, scene: null })
    bars(1)
    expect(went).toEqual(['dawn'])
  })

  it('counts a stay again from a scene a hand left it in', () => {
    const { bars, went, state, wander } = piece({ scenes: THREE, scene: 'dawn', loopBars: 8 })
    bars(6)
    // A hand went to another scene and handed the piece back.
    state.scene = 'night'
    wander.rest()
    bars(8)
    expect(went).toEqual([])
    bars(1)
    expect(went).toEqual(['dawn'])
  })

  it('stays in a piece’s only scene', () => {
    const { bars, went } = piece({ scenes: [scene('only')], scene: 'only', loopBars: 8 })
    bars(40)
    expect(went).toEqual([])
  })
})

describe('a piece whose maker wrote follow rules', () => {
  const RULED = [scene('dawn', { rule: true }), scene('noon')]

  it('is left to its rules: the wander goes nowhere', () => {
    expect(followsRules(RULED)).toBe(true)
    expect(followsRules(THREE)).toBe(false)
    const { bars, went } = piece({ scenes: RULED, scene: 'noon', loopBars: 8 })
    bars(40)
    expect(went).toEqual([])
  })

  it('still has its dials drift', () => {
    const { bars, moved } = piece({ scenes: RULED, scene: 'dawn', draws: [0] })
    bars(1)
    expect(moved.map((move) => move.id)).toEqual(['energy', 'space', 'tone'])
  })
})

describe('the dials', () => {
  it('drift only where no scene sets them, and only the three the wander knows a stretch for', () => {
    const glow = { id: 'glow', value: 0.2 }
    expect(driftedDials([], [...RESTING, glow])).toEqual(['energy', 'space', 'tone'])
    expect(driftedDials([scene('dawn', { dials: ['space'] }), scene('noon', { dials: ['tone'] })], RESTING)).toEqual([
      'energy',
    ])
  })

  it('go a step a bar, each gliding for the bar, and land on the place that was drawn', () => {
    // Chance answers 0 every time: each dial heads for the low end of its stretch, over the fewest bars.
    const { bars, moved, state } = piece({ draws: [0] })
    bars(1)
    const first = moved.filter((move) => move.id === 'energy')
    expect(first).toHaveLength(1)
    expect(first[0]!.seconds).toBe(4)
    expect(first[0]!.value).toBeCloseTo(1 + (DRIFT.energy!.min - 1) / DRIFT_BARS.min)
    bars(DRIFT_BARS.min - 1)
    expect(state.dials.find((dial) => dial.id === 'energy')!.value).toBeCloseTo(DRIFT.energy!.min)
    expect(state.dials.find((dial) => dial.id === 'space')!.value).toBeCloseTo(DRIFT.space!.min)
    expect(state.dials.find((dial) => dial.id === 'tone')!.value).toBeCloseTo(DRIFT.tone!.min)
  })

  it('never leave their stretch, whatever chance answers', () => {
    let seed = 7
    const random = () => {
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    }
    const state = RESTING.map((dial) => ({ ...dial }))
    const wander = createWander(
      {
        scenes: () => [],
        scene: () => null,
        dials: () => state,
        loopBars: () => 16,
        barSeconds: () => 2,
        go: () => {},
        dial(id, value) {
          state.find((dial) => dial.id === id)!.value = value
        },
      },
      random,
    )
    for (let bar = 0; bar < 2000; bar += 1) {
      wander.bar()
      for (const dial of state) {
        expect(dial.value).toBeGreaterThanOrEqual(DRIFT[dial.id]!.min - 1e-9)
        expect(dial.value).toBeLessThanOrEqual(DRIFT[dial.id]!.max + 1e-9)
      }
    }
  })

  it('are carried on from where a hand left one, without a jump', () => {
    const { bars, moved, state, wander } = piece({ draws: [1] })
    bars(2)
    // A hand put Tone at its end and handed the piece back.
    state.dials.find((dial) => dial.id === 'tone')!.value = 1
    wander.rest()
    moved.length = 0
    bars(1)
    const tone = moved.find((move) => move.id === 'tone')!
    // Heading for the top of its stretch from where it was left: one step of the way, not all of it.
    expect(tone.value).toBeLessThan(1)
    expect(tone.value).toBeGreaterThan(DRIFT.tone!.max)
  })

  it('leave a dial alone that the piece has of its own', () => {
    const { bars, moved } = piece({ dials: [...RESTING, { id: 'glow', value: 0.2 }], draws: [0.3] })
    bars(12)
    expect(moved.some((move) => move.id === 'glow')).toBe(false)
  })
})
