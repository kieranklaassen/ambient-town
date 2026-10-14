// The piece's seed and its counted passes.
//
// A pass is one time round the timeline's loop. The transport counts them:
// the first time through is pass 1 on the screen (0 in the library), a
// pause or a click on the timeline stays in the pass, Stop goes back to the
// first. A sound whose lane loops at a length of its own (`audio/realign.ts`)
// counts the passes of that lane instead (`passOfLane`). Everything a piece leaves to chance is drawn from the seed saved in
// it and the pass, never from the clock: a stroke with a chance sounds on
// the passes the seed gives it, and the chords drift the same way each time.
// So pass 14 with seed 7 is the same on every playing and in every export,
// and another seed is another take of the same piece. Pure.

import { seededRandom, soundsOnPass, type Score } from '@kieranklaassen/live-mix'

import { LOOP_LENGTH_SEC, NEW_PIECE_SEED } from './arrangement-score'
import { playedLoop } from './loop-brace'
import { lanePass } from './realign'

/** The seed a new piece starts on. */
export const DEFAULT_SEED = NEW_PIECE_SEED
export const SEED_MIN = 1
/** Four digits: a seed is something to read out, write down and type back in. */
export const SEED_MAX = 9999

/** A seed the app offers, from anything typed: a whole number from 1 to 9999. */
export function clampSeed(seed: number): number {
  if (!Number.isFinite(seed)) return DEFAULT_SEED
  return Math.min(SEED_MAX, Math.max(SEED_MIN, Math.round(seed)))
}

/** The seed the document holds; a piece saved before it had one plays as the library does without: 0. */
export function seedOf(score: Score): number {
  return score.transport.seed ?? 0
}

/** Another seed than `current`, picked at random: this one draw is the only unseeded one. */
export function anotherSeed(current: number, random: () => number = Math.random): number {
  const span = SEED_MAX - SEED_MIN
  const pick = SEED_MIN + Math.min(span - 1, Math.floor(random() * span))
  // The seeds below `current` keep their number, the ones from it on move up one: `current` is never picked.
  return pick >= current ? pick + 1 : pick
}

/** How often a stroke can be asked to sound: every pass, or a share of them. */
export const CHANCE_CHOICES = [
  { value: 1, label: 'Every pass', short: '' },
  { value: 3 / 4, label: '3 in 4', short: '3/4' },
  { value: 2 / 3, label: '2 in 3', short: '2/3' },
  { value: 1 / 2, label: '1 in 2', short: '1/2' },
  { value: 1 / 3, label: '1 in 3', short: '1/3' },
  { value: 1 / 4, label: '1 in 4', short: '1/4' },
] as const

/** A chance kept from 0 to 1; anything that is not a number is 1, every pass. */
export function clampChance(chance: number): number {
  if (!Number.isFinite(chance)) return 1
  return Math.min(1, Math.max(0, chance))
}

/** The choice nearest a chance, for the field that shows it. */
export function chanceChoice(chance: number): (typeof CHANCE_CHOICES)[number] {
  const kept = clampChance(chance)
  return CHANCE_CHOICES.reduce((nearest, choice) =>
    Math.abs(choice.value - kept) < Math.abs(nearest.value - kept) ? choice : nearest,
  )
}

/** A chance in words: "2 in 3", "every pass", or its percentage when it is none of the choices. */
export function chanceLabel(chance: number): string {
  const kept = clampChance(chance)
  const choice = chanceChoice(kept)
  if (Math.abs(choice.value - kept) < 1e-6) return choice.value === 1 ? 'every pass' : choice.label
  return `${Math.round(kept * 100)}%`
}

/** Whether a stroke sounds on counted pass `pass` (0 is the first): the scheduler asks the same question. */
export function strokeSounds(
  stroke: { id: string; chance: number },
  pass: number,
  seed: number,
): boolean {
  return soundsOnPass(stroke, pass, seed)
}

/**
 * The counted pass a stroke's chance is drawn on. A sound on the field's loop
 * is on the transport's pass. A sound whose lane has a length of its own
 * (`audio/realign.ts`) has come round another number of times since Stop, and
 * its strokes are drawn on the passes of that lane, as the scheduler draws
 * them: `elapsedSec` is how long the timeline has run in all.
 */
export function passOfLane(laneSec: number, pass: number, elapsedSec: number): number {
  return laneSec === LOOP_LENGTH_SEC ? pass : lanePass(laneSec, elapsedSec)
}

/**
 * The counted pass each sound is on as the piece plays now: the transport's,
 * or its own lane's where it has one. With the loop around a part of the
 * piece (`loop-brace.ts`) every lane is on that loop, and on the transport's
 * pass.
 */
export function soundPasses(
  sounds: readonly { sampleId: number; laneSec: number }[],
  pass: number,
  elapsedSec: number,
): Map<number, number> {
  const together = playedLoop() !== null
  return new Map(sounds.map((sound) => [sound.sampleId, together ? pass : passOfLane(sound.laneSec, pass, elapsedSec)]))
}

/** The passes out of the first `count` that a stroke sounds on, as the screen numbers them (from 1). */
export function soundingPasses(
  stroke: { id: string; chance: number },
  seed: number,
  count: number,
): number[] {
  const passes: number[] = []
  for (let pass = 0; pass < count; pass += 1) {
    if (strokeSounds(stroke, pass, seed)) passes.push(pass + 1)
  }
  return passes
}

/** Seconds since the piece began: the passes gone by, and where the playhead is in this one. */
export function pieceSeconds(pass: number, positionSec: number): number {
  return Math.max(0, pass) * LOOP_LENGTH_SEC + positionSec
}

/** The random source for one round of the chords' drift: the same draws for the same seed and round. */
export function driftRandom(seed: number, round: number): () => number {
  return seededRandom(seed, 'drift', round)
}

/** How many passes one export may hold: the render is one buffer in memory. */
export const MAX_EXPORT_PASSES = 40
/**
 * How long one export may be, the tail aside: what forty passes of sixteen
 * bars come to at the slowest tempo, which was the longest there was before a
 * piece could be made longer.
 */
export const MAX_EXPORT_SEC = 3840

/**
 * The most passes an export of a piece this long may hold: forty, or as many
 * as fit the longest export when the piece is long. Always at least the one.
 */
export function maxExportPasses(loopSec: number = LOOP_LENGTH_SEC): number {
  if (!(loopSec > 0)) return MAX_EXPORT_PASSES
  return Math.min(MAX_EXPORT_PASSES, Math.max(1, Math.floor(MAX_EXPORT_SEC / loopSec + 1e-9)))
}

/** A number of passes to export, from anything typed: a whole number from 1 to the most there may be. */
export function clampExportPasses(passes: number, most: number = maxExportPasses()): number {
  if (!Number.isFinite(passes)) return 1
  return Math.min(most, Math.max(1, Math.round(passes)))
}

const EXPORT_PASSES_KEY = 'ambient-live.export-passes'

interface PassStorage {
  getItem(key: string): string | null
  setItem(key: string, value: string): void
}

/** The number of passes the last export was set to, in this browser; 1 where nothing is kept. */
export function readStoredExportPasses(storage: PassStorage | null): number {
  try {
    const kept = storage?.getItem(EXPORT_PASSES_KEY)
    // What was chosen, not what the piece that is open has room for: the page shows the fewer of the two.
    return kept == null ? 1 : clampExportPasses(Number(kept), MAX_EXPORT_PASSES)
  } catch {
    return 1
  }
}

export function storeExportPasses(storage: PassStorage | null, passes: number): void {
  try {
    storage?.setItem(EXPORT_PASSES_KEY, String(clampExportPasses(passes, MAX_EXPORT_PASSES)))
  } catch {
    // Storage that cannot be written (a private window): the field keeps its value for the session.
  }
}
