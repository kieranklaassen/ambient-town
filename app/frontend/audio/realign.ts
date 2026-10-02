// Loops that never line up.
//
// The field is one loop wide, but each sound's lane can loop at a length of
// its own, the way tape loops of unequal length do: they start together,
// slide apart, and the piece only comes round to the same place when every
// lane is back at its start at once. The player does not choose the lengths.
// They choose one thing, how long before the piece comes round, and this
// module picks lane lengths that reach it.
//
// A lane is never shorter than the field: everything painted still plays,
// whole, once per pass of its lane, and a longer lane has blank tape after
// the field's end. The first sound's lane is exactly the field's length, so
// the main playhead is always one lane's playhead.
//
// A lane is at most a quarter longer than the field while a length that near
// is left. A time that holds few passes of the field (ten minutes of a slow
// or a long piece is nine passes, or five) has only one or two of them, so
// the sounds after those take the next longer ones, up to twice the field,
// before any two share a length.
//
//   off     every lane is the field's loop, as before
//   a time  the horizon is that time rounded to whole passes of the field
//           (H = M passes). A lane's length is H / n for a whole number n of
//           passes, so every lane is at its start at H. The n are chosen with
//           no factor in common, so no two lanes meet before then.
//   never   lengths are whole milliseconds with no factor in common, so the
//           lanes next meet after their product: days for two sounds, far
//           longer than anyone will listen for three.
//
// A lane's length depends only on the lanes before it, so using a new sound
// never moves the ones already playing.

export const REALIGN_CHOICES = ['off', '10m', '1h', '8h', 'never'] as const
/** How long before the piece comes round to the same place. */
export type Realign = (typeof REALIGN_CHOICES)[number]

export const DEFAULT_REALIGN: Realign = 'off'

/** What each choice is called on the transport bar. */
export const REALIGN_LABELS: Record<Realign, string> = {
  off: 'Every pass',
  '10m': '10 minutes',
  '1h': '1 hour',
  '8h': '8 hours',
  never: 'Never',
}

const REALIGN_SECONDS: Record<Exclude<Realign, 'off' | 'never'>, number> = {
  '10m': 600,
  '1h': 3600,
  '8h': 28800,
}

/** The longest a lane gets while a length that near is left, as a multiple of the field: at most a fifth of a lane is blank tape. */
export const LANE_STRETCH_MAX = 1.25
/** The longest a lane gets at all, once a time of few passes has no nearer length left: half of it is blank tape. */
export const LANE_STRETCH_WIDE = 2
/** Lengths are spread over the range by the golden ratio, so the first few lanes are well apart. */
const GOLDEN = (Math.sqrt(5) - 1) / 2

export function isRealign(value: unknown): value is Realign {
  return typeof value === 'string' && (REALIGN_CHOICES as readonly string[]).includes(value)
}

export interface RealignPlan {
  /** A length per lane in seconds, in the order the sounds were first used. */
  lengthsSec: readonly number[]
  /** How long it takes the lanes at these indexes to be at their start together again, in seconds. */
  meetsEverySec(lanes: readonly number[]): number
}

/**
 * The time the piece comes round in, for a choice that names one: the time
 * asked for, to the nearest whole pass of the field. Null for off and never.
 */
export function realignHorizonSec(realign: Realign, loopSec: number): number | null {
  if (realign === 'off' || realign === 'never') return null
  return passesOf(realign, loopSec) * loopSec
}

function passesOf(realign: Exclude<Realign, 'off' | 'never'>, loopSec: number): number {
  return Math.max(2, Math.round(REALIGN_SECONDS[realign] / loopSec))
}

function gcd(a: number, b: number): number {
  while (b !== 0) [a, b] = [b, a % b]
  return a
}

function bigGcd(a: bigint, b: bigint): bigint {
  while (b !== 0n) [a, b] = [b, a % b]
  return a
}

/** Where in the range lane `index` would like to be: 0 is the field's length, 1 the longest. */
function spread(index: number): number {
  const turns = index * GOLDEN
  return turns - Math.floor(turns)
}

function targetSec(index: number, loopSec: number): number {
  return loopSec * (1 + (LANE_STRETCH_MAX - 1) * spread(index))
}

/** Lengths for `lanes` lanes over a field `loopSec` long. */
export function realignPlan(realign: Realign, lanes: number, loopSec: number): RealignPlan {
  if (realign === 'off') return samePlan(lanes, loopSec)
  if (realign === 'never') return neverPlan(lanes, loopSec)
  return horizonPlan(passesOf(realign, loopSec), lanes, loopSec)
}

function samePlan(lanes: number, loopSec: number): RealignPlan {
  return {
    lengthsSec: Array.from({ length: lanes }, () => loopSec),
    meetsEverySec: () => loopSec,
  }
}

/**
 * Every lane makes a whole number of passes in `passes` passes of the field.
 * Each takes the count nearest the length it would like that shares no factor
 * with one already taken; when none is left, the nearest that is free. When
 * every count that near the field is taken, it takes the next longer length,
 * up to `LANE_STRETCH_WIDE` fields; when those are taken too, lanes share
 * lengths from the first again.
 */
function horizonPlan(passes: number, lanes: number, loopSec: number): RealignPlan {
  const horizonSec = passes * loopSec
  const lowest = Math.ceil(passes / LANE_STRETCH_MAX)
  const widest = Math.ceil(passes / LANE_STRETCH_WIDE)
  const counts: number[] = []
  const taken = new Set<number>()
  /** The free count from `from` up to `to` whose lane is nearest `wantedSec`, one that shares no factor first. */
  const nearest = (from: number, to: number, wantedSec: number): number | null => {
    let best: { count: number; coprime: boolean; apart: number } | null = null
    for (let count = from; count < to; count += 1) {
      if (taken.has(count)) continue
      const coprime = [...taken].every((other) => gcd(count, other) === 1)
      const apart = Math.abs(horizonSec / count - wantedSec)
      if (!best || (coprime && !best.coprime) || (coprime === best.coprime && apart < best.apart)) {
        best = { count, coprime, apart }
      }
    }
    return best ? best.count : null
  }
  for (let lane = 0; lane < lanes; lane += 1) {
    const count =
      lane === 0
        ? passes
        : (nearest(lowest, passes, targetSec(lane, loopSec)) ??
          nearest(widest, lowest, loopSec * LANE_STRETCH_MAX) ??
          counts[lane % taken.size])
    counts.push(count)
    taken.add(count)
  }
  return {
    // A lane that makes every pass with the field is the field's length to the
    // last bit, whatever the tempo makes of it: the horizon divided back down
    // can be a hair off.
    lengthsSec: counts.map((count) => (count === passes ? loopSec : horizonSec / count)),
    meetsEverySec: (indexes) => {
      const shared = indexes.reduce((found, index) => gcd(found, counts[index] ?? passes), 0)
      return shared === 0 ? loopSec : horizonSec / shared
    },
  }
}

/** Whole milliseconds, each sharing no factor with any other, so the lanes meet only after their product. */
function neverPlan(lanes: number, loopSec: number): RealignPlan {
  const loopMs = Math.round(loopSec * 1000)
  const lengthsMs: number[] = []
  for (let lane = 0; lane < lanes; lane += 1) {
    if (lane === 0) {
      lengthsMs.push(loopMs)
      continue
    }
    const wanted = Math.round(targetSec(lane, loopSec) * 1000)
    const fits = (ms: number) => ms > loopMs && lengthsMs.every((other) => gcd(ms, other) === 1)
    let found = wanted
    for (let away = 0; ; away += 1) {
      if (fits(wanted + away)) {
        found = wanted + away
        break
      }
      if (fits(wanted - away)) {
        found = wanted - away
        break
      }
    }
    lengthsMs.push(found)
  }
  return {
    // The first lane is the field's own length, not that length to the millisecond.
    lengthsSec: lengthsMs.map((ms, lane) => (lane === 0 ? loopSec : ms / 1000)),
    meetsEverySec: (indexes) => {
      let every = 1n
      for (const index of indexes) {
        const ms = BigInt(lengthsMs[index] ?? loopMs)
        every = (every * ms) / bigGcd(every, ms)
      }
      return indexes.length === 0 ? loopSec : Number(every) / 1000
    },
  }
}

/** How long until lanes that meet every `everySec` next do, `elapsedSec` after they started together. */
export function nextMeetSec(everySec: number, elapsedSec: number): number {
  if (!(everySec > 0) || !Number.isFinite(everySec)) return Infinity
  const into = elapsedSec % everySec
  return everySec - (into < 0 ? into + everySec : into)
}

// A run this close under a pass's start is at that start, worked out with
// another rounding: 17 lengths of 608 / 17 s is a hair under 608 s.
const PASS_EPSILON_SEC = 1e-9

/**
 * The counted pass (0 is the first) a lane `laneSec` long is on, `elapsedSec`
 * after the lanes started together. The scheduler counts a lane's passes the
 * same way, and draws what a stroke leaves to chance on the pass of its own
 * lane: a sound on a 38 second lane has come round 16 times when the field
 * has come round 19.
 */
export function lanePass(laneSec: number, elapsedSec: number): number {
  if (!(laneSec > 0) || !(elapsedSec > 0)) return 0
  const pass = Math.floor(elapsedSec / laneSec)
  return (pass + 1) * laneSec - elapsedSec <= PASS_EPSILON_SEC ? pass + 1 : pass
}

/** How many passes of a lane `laneSec` long begin in `totalSec`: the last may run past the end. */
export function lanePassesIn(laneSec: number, totalSec: number): number {
  if (!(laneSec > 0) || !(totalSec > 0)) return 0
  return Math.ceil(totalSec / laneSec - PASS_EPSILON_SEC)
}

const MINUTE = 60
const HOUR = 3600
const DAY = 86400
const YEAR = 365.25 * DAY

function two(value: number): string {
  return String(value).padStart(2, '0')
}

function counted(amount: number, unit: string): string {
  const whole = Math.max(1, Math.round(amount))
  return `${whole.toLocaleString('en-US')} ${unit}${whole === 1 ? '' : 's'}`
}

/**
 * A stretch of time as the transport bar shows it: a clock up to a day
 * (`9:41`, `1:02:07`), then days and years in words.
 */
export function formatSpan(sec: number): string {
  if (!Number.isFinite(sec)) return 'never'
  const whole = Math.max(0, Math.floor(sec))
  if (whole < HOUR) return `${Math.floor(whole / MINUTE)}:${two(whole % MINUTE)}`
  if (whole < DAY) {
    return `${Math.floor(whole / HOUR)}:${two(Math.floor((whole % HOUR) / MINUTE))}:${two(whole % MINUTE)}`
  }
  if (sec < YEAR) return counted(sec / DAY, 'day')
  const years = sec / YEAR
  if (years < 1e6) return counted(years, 'year')
  if (years < 1e9) return `${Math.max(1, Math.round(years / 1e6)).toLocaleString('en-US')} million years`
  return 'over a billion years'
}
