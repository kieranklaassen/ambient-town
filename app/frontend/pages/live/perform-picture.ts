// The performance as the picture follows it.
//
// The engine's visuals take a reading of where a performance stands and work the picture out from it
// (`@kieranklaassen/live-mix/visuals`, `perform.ts` there): fewer sounds in thin the picture out, Tone filters it
// and Space lets its light ring on. This file makes that reading from the rig's snapshot, which is all a station
// in control mode has of the performance too, and says in words what the performance is doing to the picture,
// for the Follow cell and for the agent.
//
// Pure: no React, no DOM, no audio.

import {
  DEFAULT_DIAL_GLIDE_SECONDS,
  DEFAULT_MORPH_BARS,
  DEFAULT_RESET_SECONDS,
  type StorageLike,
} from '@kieranklaassen/live-mix'
import {
  fullnessOf,
  paintsWholePiece,
  performMoves,
  staying,
  type PerformMove,
  type PerformReading,
  type VisualSet,
} from '@kieranklaassen/live-mix/visuals'

import { ENERGY_DIAL, SPACE_DIAL, TONE_DIAL, energyOf, type PerformSnapshot } from './perform'
import { morphOf } from './perform-view'
import { readStoredSwitch } from './workstation-layout'

/** Whether the picture follows the performance: kept in this browser, and on until it is switched off. */
export const PERFORM_PICTURE_STORAGE_KEY = 'ambient-live.visuals-perform'

/** The switch as the browser keeps it. */
export function pictureFollows(storage: StorageLike | null): boolean {
  return readStoredSwitch(storage, PERFORM_PICTURE_STORAGE_KEY) ?? true
}

const clamp01 = (value: number): number => (value > 0 ? (value < 1 ? value : 1) : 0)

/**
 * How much of the sounds that can leave are in, counted two ways over the tracks the Energy dial climbs through
 * (`ladderOf`): what the rides leave in, and what the Energy dial lets through. Each is counted above the one
 * sound that never leaves, so one sound left reads 0, and a piece with fewer than two painted sounds reads 1. The
 * keys do not count.
 */
export function performShares(state: PerformSnapshot, ladder: readonly string[]): Pick<PerformReading, 'rides' | 'ladder'> {
  const canLeave = ladder.length - 1
  if (canLeave < 1) return { rides: 1, ladder: 1 }
  let ridden = 0
  let through = 0
  for (const track of ladder) {
    ridden += clamp01(state.rides[track] ?? 1)
    through += clamp01(energyOf(state.set, state.dials, track))
  }
  return { rides: clamp01((ridden - 1) / canLeave), ladder: clamp01((through - 1) / canLeave) }
}

function sameRecord(a: Readonly<Record<string, number>>, b: Readonly<Record<string, number>>): boolean {
  if (a === b) return true
  const keys = Object.keys(a)
  return keys.length === Object.keys(b).length && keys.every((key) => a[key] === b[key])
}

/**
 * How long the move takes that led from one snapshot to the next, in seconds, as the sound takes it; null where
 * nothing the picture follows has changed. `barSec` is a bar of the piece. The snapshot says where a move is
 * heading and not what made it, so the move is read off what changed: the rides emptied is Reset, the only move
 * that empties them; else a scene gone to takes its morph; else a ride takes the set's; else a dial was turned.
 */
export function moveSeconds(before: PerformSnapshot | null, now: PerformSnapshot, barSec: number): number | null {
  if (!before) return null
  const rides = !sameRecord(before.rides, now.rides)
  if (rides && Object.keys(now.rides).length === 0) return DEFAULT_RESET_SECONDS
  const setMorph = now.set.morphBars ?? DEFAULT_MORPH_BARS
  if (before.scene !== now.scene) {
    if (now.scene === null) return DEFAULT_RESET_SECONDS
    const scene = now.set.scenes.find((candidate) => candidate.id === now.scene)
    return Math.max(0, scene ? morphOf(scene, now.set) : setMorph) * barSec
  }
  if (rides) return Math.max(0, setMorph) * barSec
  if (!sameRecord(before.dials, now.dials)) return DEFAULT_DIAL_GLIDE_SECONDS
  return null
}

const sameTracks = (a: readonly string[], b: readonly string[]): boolean =>
  a === b || (a.length === b.length && a.every((track, index) => track === b[index]))

/**
 * Reads the performance for the desk, frame after frame: the same reading while nothing changes, and the seconds
 * of the move that was made last until another is made. One of these lives as long as the desk does.
 */
export class PerformWatch {
  private state: PerformSnapshot | null = null
  private ladder: readonly string[] = []
  private reading: PerformReading = { rides: 1, ladder: 1, overSec: DEFAULT_DIAL_GLIDE_SECONDS }

  read(state: PerformSnapshot, ladder: readonly string[], barSec: number): PerformReading {
    if (state === this.state && sameTracks(ladder, this.ladder)) return this.reading
    const overSec = moveSeconds(this.state, state, barSec) ?? this.reading.overSec
    this.state = state
    this.ladder = ladder
    this.reading = { ...performShares(state, ladder), overSec }
    return this.reading
  }
}

/** What took sounds out: the Energy dial, the scene in play, or a hand, the last two with the tracks each has out or held low. */
export type PictureCause = { by: 'energy' } | { by: 'scene'; name: string; tracks: string[] } | { by: 'hand'; tracks: string[] }

/** What the performance is doing to the picture: where it is heading, whether or not a picture is being painted. */
export interface PerformPicture {
  /** The picture follows the performance. Off, nothing below is moved. */
  on: boolean
  /** Each thing that is moved, with how far (`performMoves`); none for a piece as composed. */
  moves: PerformMove[]
  /** How full the piece stands: 0 with one painted sound left, 1 as composed. */
  full: number
  /** How many of the piece's visuals paint for the whole piece: the ones that leave as it empties. */
  whole: number
  /** How many of those show. */
  shown: number
  /** What took the sounds out, where any are. */
  causes: PictureCause[]
}

/** The performance in the picture, from where the performance stands, the Energy ladder and the piece's visuals. */
export function performPicture(state: PerformSnapshot, ladder: readonly string[], visuals: VisualSet, on: boolean): PerformPicture {
  const whole = visuals.list.filter(paintsWholePiece).length
  if (!on) return { on, moves: [], full: 1, whole, shown: whole, causes: [] }
  const shares = performShares(state, ladder)
  const moves = performMoves({
    ...shares,
    energy: state.dials[ENERGY_DIAL] ?? 1,
    space: state.dials[SPACE_DIAL] ?? 0.5,
    tone: state.dials[TONE_DIAL] ?? 0.5,
  })
  const full = fullnessOf(shares)
  const causes: PictureCause[] = []
  if (shares.ladder < 1) causes.push({ by: 'energy' })
  if (shares.rides < 1) {
    const scene = state.set.scenes.find((candidate) => candidate.id === state.scene)
    const byScene: string[] = []
    const byHand: string[] = []
    for (const track of ladder) {
      const ride = state.rides[track] ?? 1
      if (ride >= 1) continue
      // A sound stands where the scene put it, or somewhere a hand took it since.
      if (scene && scene.rides[track] === ride) byScene.push(track)
      else byHand.push(track)
    }
    if (scene && byScene.length > 0) causes.push({ by: 'scene', name: scene.name, tracks: byScene })
    if (byHand.length > 0) causes.push({ by: 'hand', tracks: byHand })
  }
  return { on, moves, full, whole, shown: staying(full, whole), causes }
}

/** The longest a scene's name is said. */
const NAME_MAX = 24

function causeWords(cause: PictureCause): string {
  if (cause.by === 'energy') return 'the Energy dial'
  if (cause.by === 'hand') return 'sounds taken out by hand'
  const name = cause.name.length > NAME_MAX ? `${cause.name.slice(0, NAME_MAX - 1).trimEnd()}…` : cause.name
  return `the scene ${name}`
}

function listed(words: readonly string[]): string {
  if (words.length < 3) return words.join(' and ')
  return `${words.slice(0, -1).join(', ')} and ${words[words.length - 1]}`
}

/**
 * One sentence on what the performance is doing to the picture now, and the way back; null while it does
 * nothing. It says "it" for the picture: the Follow cell's info puts it after a sentence that names the picture.
 */
export function pictureWords(picture: PerformPicture): string | null {
  if (!picture.on || picture.moves.length === 0) return null
  const parts: string[] = []
  for (const move of picture.moves) {
    if (move.does === 'thins') {
      const causes = picture.causes.map(causeWords)
      // One cause that is one thing takes "has"; sounds, or more than one cause, take "have".
      const have = causes.length === 1 && picture.causes[0].by !== 'hand' ? 'has' : 'have'
      const done =
        picture.shown < picture.whole ? `thinned it to ${picture.shown} of its ${picture.whole} visuals` : 'it dimmer and further off'
      parts.push(`${listed(causes)} ${have} ${done}`)
    } else if (move.does === 'softens') parts.push('Tone softens and dims it')
    else if (move.does === 'sharpens') parts.push('Tone takes its broad light away')
    else if (move.does === 'rings') parts.push('Space lets its light ring on')
    else parts.push('Space cuts its trails short')
  }
  const said = parts.length < 3 ? parts.join(', and ') : `${parts.slice(0, -1).join(', ')}, and ${parts[parts.length - 1]}`
  return `Now ${said}. Reset gives the picture back.`
}
