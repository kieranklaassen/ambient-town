import { describe, expect, it } from 'vitest'

import {
  LANE_STRETCH_MAX,
  LANE_STRETCH_WIDE,
  REALIGN_CHOICES,
  formatSpan,
  isRealign,
  lanePass,
  lanePassesIn,
  nextMeetSec,
  realignHorizonSec,
  realignPlan,
  type Realign,
} from './realign'

const LOOP = 32

function gcd(a: number, b: number): number {
  while (b !== 0) [a, b] = [b, a % b]
  return a
}

const all = (count: number) => Array.from({ length: count }, (_, index) => index)

describe('the horizon', () => {
  it('is the time asked for, to the nearest whole pass of the field', () => {
    expect(realignHorizonSec('10m', LOOP)).toBe(19 * LOOP) // 10:08
    expect(realignHorizonSec('1h', LOOP)).toBe(113 * LOOP) // 1:00:16
    expect(realignHorizonSec('8h', LOOP)).toBe(8 * 3600)
  })

  it('is nothing for off and for never', () => {
    expect(realignHorizonSec('off', LOOP)).toBeNull()
    expect(realignHorizonSec('never', LOOP)).toBeNull()
  })
})

describe('lane lengths', () => {
  it('are all the field with realign off', () => {
    const plan = realignPlan('off', 4, LOOP)
    expect(plan.lengthsSec).toEqual([LOOP, LOOP, LOOP, LOOP])
    expect(plan.meetsEverySec(all(4))).toBe(LOOP)
  })

  it.each(['1h', '8h', 'never'] as const)(
    'keep the first lane on the field and the rest between it and a quarter longer (%s)',
    (realign) => {
      const { lengthsSec } = realignPlan(realign, 12, LOOP)
      expect(lengthsSec[0]).toBe(LOOP)
      for (const lengthSec of lengthsSec) {
        expect(lengthSec).toBeGreaterThanOrEqual(LOOP)
        expect(lengthSec).toBeLessThanOrEqual(LOOP * LANE_STRETCH_MAX)
      }
    },
  )

  it('go past a quarter longer, up to twice the field, only when a short time has no nearer length left', () => {
    // Ten minutes is 19 passes: 16, 17 and 18 passes are within a quarter, 10 to 15 within twice.
    const { lengthsSec } = realignPlan('10m', 12, LOOP)
    expect(lengthsSec[0]).toBe(LOOP)
    for (const lengthSec of lengthsSec.slice(0, 4)) expect(lengthSec).toBeLessThanOrEqual(LOOP * LANE_STRETCH_MAX)
    for (const lengthSec of lengthsSec.slice(4, 10)) {
      expect(lengthSec).toBeGreaterThan(LOOP * LANE_STRETCH_MAX)
      expect(lengthSec).toBeLessThanOrEqual(LOOP * LANE_STRETCH_WIDE)
    }
    // As near the field: 13 passes shares no factor with 16 to 19, which 15 and 14 do.
    expect(lengthsSec[4]).toBe((19 * LOOP) / 13)
  })

  it.each(['10m', '1h', '8h', 'never'] as const)(
    'keep the first lane on the field to the last bit, at a tempo that makes it a length no float holds (%s)',
    (realign) => {
      // Sixteen bars at 98.5, 131.07 and 77 bpm.
      for (const loopSec of [3840 / 98.5, 3840 / 131.07, 3840 / 77]) {
        const { lengthsSec } = realignPlan(realign, 6, loopSec)
        expect(lengthsSec[0]).toBe(loopSec)
        // (A short horizon runs out of lengths near the field, and a later lane then takes a longer one.)
        const longest = realign === '10m' ? LANE_STRETCH_WIDE : LANE_STRETCH_MAX
        for (const lengthSec of lengthsSec.slice(1)) {
          expect(lengthSec).toBeGreaterThan(loopSec + 0.001)
          expect(lengthSec).toBeLessThanOrEqual(loopSec * longest + 1e-9)
        }
      }
    },
  )

  it.each(['10m', '1h', '8h'] as const)('all come round at the horizon (%s)', (realign) => {
    const horizonSec = realignHorizonSec(realign, LOOP) as number
    const plan = realignPlan(realign, 8, LOOP)
    for (const lengthSec of plan.lengthsSec) {
      const passes = horizonSec / lengthSec
      expect(Math.abs(passes - Math.round(passes))).toBeLessThan(1e-9)
    }
    expect(plan.meetsEverySec(all(8))).toBe(horizonSec)
  })

  it.each(['1h', '8h'] as const)('keep any two lanes apart until the horizon (%s)', (realign) => {
    const horizonSec = realignHorizonSec(realign, LOOP) as number
    const plan = realignPlan(realign, 8, LOOP)
    expect(new Set(plan.lengthsSec).size).toBe(8)
    for (let a = 0; a < 8; a += 1) {
      for (let b = a + 1; b < 8; b += 1) expect(plan.meetsEverySec([a, b])).toBe(horizonSec)
    }
  })

  it('spread the first few lanes well apart', () => {
    const { lengthsSec } = realignPlan('8h', 4, LOOP)
    const sorted = [...lengthsSec].sort((a, b) => a - b)
    for (let index = 1; index < sorted.length; index += 1) {
      expect(sorted[index] - sorted[index - 1]).toBeGreaterThan(1)
    }
  })

  it('share lengths from the first again when a short horizon runs out of them', () => {
    // Ten minutes is 19 passes: 10 to 18 passes are left for the other lanes, nine of them.
    const plan = realignPlan('10m', 12, LOOP)
    expect(new Set(plan.lengthsSec.slice(0, 10)).size).toBe(10)
    expect(plan.lengthsSec[10]).toBe(plan.lengthsSec[0])
    expect(plan.lengthsSec[11]).toBe(plan.lengthsSec[1])
    expect(plan.meetsEverySec(all(12))).toBe(19 * LOOP)
  })

  it('give each of the first sounds a length of its own in a slow piece too', () => {
    // Sixteen bars at 60 bpm are 64 s, and ten minutes of them 9 passes: only
    // 8 passes is within a quarter, so the third sound once shared the field's.
    const slow = realignPlan('10m', 5, 64)
    expect(slow.lengthsSec).toEqual([64, 72, (9 * 64) / 7, (9 * 64) / 5, 96])
    expect(slow.meetsEverySec(all(3))).toBe(9 * 64)
    // At 40 bpm, 96 s and 6 passes.
    expect(new Set(realignPlan('10m', 4, 96).lengthsSec).size).toBe(4)
  })

  it('give them one in a long piece, where the time holds only a few passes', () => {
    // 64 bars at 120 bpm are 128 s: ten minutes is 5 passes.
    const long = realignPlan('10m', 4, 128)
    expect(long.lengthsSec).toEqual([128, 160, (5 * 128) / 3, 128])
    expect(long.meetsEverySec(all(3))).toBe(5 * 128)
    // 256 bars are 512 s: the time is two passes at the least, and the second sound makes one of them.
    const longest = realignPlan('10m', 3, 512)
    expect(longest.lengthsSec).toEqual([512, 1024, 512])
    expect(longest.meetsEverySec(all(3))).toBe(1024)
    // An hour still has room near the field for six sounds.
    for (const lengthSec of realignPlan('1h', 6, 128).lengthsSec) {
      expect(lengthSec).toBeLessThanOrEqual(128 * LANE_STRETCH_MAX)
    }
  })

  it('do not move when another sound is used', () => {
    for (const realign of REALIGN_CHOICES) {
      const few = realignPlan(realign, 3, LOOP).lengthsSec
      const more = realignPlan(realign, 9, LOOP).lengthsSec
      expect(more.slice(0, 3)).toEqual(few)
    }
  })

  it('are whole milliseconds with no factor in common for never', () => {
    const { lengthsSec } = realignPlan('never', 8, LOOP)
    const ms = lengthsSec.map((lengthSec) => Math.round(lengthSec * 1000))
    ms.forEach((value, index) => expect(value / 1000).toBe(lengthsSec[index]))
    for (let a = 0; a < ms.length; a += 1) {
      for (let b = a + 1; b < ms.length; b += 1) expect(gcd(ms[a], ms[b])).toBe(1)
    }
  })

  it('meet after their product for never: days for two lanes, lifetimes for three', () => {
    const plan = realignPlan('never', 3, LOOP)
    const [first, second, third] = plan.lengthsSec
    expect(plan.meetsEverySec([0, 1])).toBeCloseTo(first * second * 1000, 3)
    expect(plan.meetsEverySec([0, 1])).toBeGreaterThan(10 * 86400)
    expect(plan.meetsEverySec([0, 1, 2])).toBeCloseTo(first * second * third * 1e6, -4)
    expect(plan.meetsEverySec([0, 1, 2])).toBeGreaterThan(100 * 365 * 86400)
  })

  it('count only the lanes asked about', () => {
    const plan = realignPlan('8h', 3, LOOP)
    expect(plan.meetsEverySec([])).toBe(LOOP)
    expect(plan.meetsEverySec([0])).toBe(LOOP)
    expect(plan.meetsEverySec([2])).toBeCloseTo(plan.lengthsSec[2], 9)
  })
})

describe('the next meeting', () => {
  it('is the whole stretch at the start and counts down from there', () => {
    expect(nextMeetSec(608, 0)).toBe(608)
    expect(nextMeetSec(608, 8)).toBe(600)
    expect(nextMeetSec(608, 608)).toBe(608)
    expect(nextMeetSec(608, 700)).toBe(516)
  })

  it('never comes when there is nothing to meet on', () => {
    expect(nextMeetSec(0, 10)).toBe(Infinity)
    expect(nextMeetSec(Infinity, 10)).toBe(Infinity)
  })
})

describe('lanePass', () => {
  it('is how many times the lane has come round, from 0', () => {
    expect(lanePass(38, 0)).toBe(0)
    expect(lanePass(38, 37.9)).toBe(0)
    expect(lanePass(38, 38)).toBe(1)
    expect(lanePass(38, 100)).toBe(2)
    expect(lanePass(32, 608)).toBe(19)
    expect(lanePass(38, 608)).toBe(16)
  })

  it('gives the start of a pass to that pass, with a length a float cannot hold', () => {
    const lane = 608 / 17
    // Seventeen of these lanes is a hair under 608 s as a float sum, and still pass 17.
    let run = 0
    for (let pass = 1; pass <= 17; pass += 1) {
      run += lane
      expect(lanePass(lane, run)).toBe(pass)
      expect(lanePass(lane, pass * lane)).toBe(pass)
      expect(lanePass(lane, pass * lane - 0.001)).toBe(pass - 1)
    }
    expect(lanePass(35.765, 6 * 35.765)).toBe(6)
    expect(lanePass(35.765, 5 * 35.765 + 35.765)).toBe(6)
  })

  it('is the first pass before the run began and for a lane with no length', () => {
    expect(lanePass(38, -4)).toBe(0)
    expect(lanePass(0, 50)).toBe(0)
  })
})

describe('lanePassesIn', () => {
  it('counts the passes of a lane that begin in a stretch of time', () => {
    expect(lanePassesIn(32, 96)).toBe(3)
    expect(lanePassesIn(38, 96)).toBe(3)
    expect(lanePassesIn(38, 32)).toBe(1)
    expect(lanePassesIn(38, 76)).toBe(2)
    expect(lanePassesIn(38, 76.5)).toBe(3)
    expect(lanePassesIn(608 / 17, 608)).toBe(17)
    expect(lanePassesIn(38, 0)).toBe(0)
  })
})

describe('formatSpan', () => {
  it('is a clock up to a day', () => {
    expect(formatSpan(0)).toBe('0:00')
    expect(formatSpan(581.9)).toBe('9:41')
    expect(formatSpan(608)).toBe('10:08')
    expect(formatSpan(3727)).toBe('1:02:07')
    expect(formatSpan(28800)).toBe('8:00:00')
  })

  it('is days and years in words past that', () => {
    expect(formatSpan(86400)).toBe('1 day')
    expect(formatSpan(13.7 * 86400)).toBe('14 days')
    expect(formatSpan(1270 * 365.25 * 86400)).toBe('1,270 years')
    expect(formatSpan(4.2e6 * 365.25 * 86400)).toBe('4 million years')
    expect(formatSpan(1e30)).toBe('over a billion years')
    expect(formatSpan(Infinity)).toBe('never')
  })
})

describe('isRealign', () => {
  it('knows the choices and nothing else', () => {
    for (const choice of REALIGN_CHOICES) expect(isRealign(choice)).toBe(true)
    for (const other of ['', '2h', 10, null, undefined]) expect(isRealign(other)).toBe(false)
    const choice: Realign = 'never'
    expect(isRealign(choice)).toBe(true)
  })
})
