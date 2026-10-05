// What the perform deck and the bar of focus mode draw, worked out from where
// a performance stands (`perform.ts`). Pure: no React, no engine.

import {
  DEFAULT_MORPH_BARS,
  describePerformFollow,
  freeId,
  sameQuantize,
  type LaunchQuantize,
  type PerformCue,
  type PerformFollow,
  type PerformFollowTarget,
  type PerformScene,
  type PerformSet,
  type SoundKind,
} from '@kieranklaassen/live-mix'

import { ENERGY_DIAL, KEYS_TRACK, energyOf, isIn, soundTrack, type PerformSnapshot } from './perform'

/** A sound of the piece as the deck lists it: a painted sound, or the keys. */
export interface DeckSound {
  /** The track a scene names it by. */
  track: string
  /** Null for the keys. */
  sampleId: number | null
  name: string
  /** The colour its strokes have on the field, 1 … 6; null where it has none. */
  colour: number | null
  kind: SoundKind | null
}

/** The keys' channel, last among the sounds a scene brings in and out. */
export const KEYS_SOUND: DeckSound = { track: KEYS_TRACK, sampleId: null, name: 'Keys', colour: null, kind: null }

/**
 * The sounds a scene brings in and out, as the deck lists them: every painted
 * sound with a stroke on the field, in the order they were first used, then
 * the keys. `colours` is the colour each sound's strokes have on the field.
 */
export function deckSounds(
  sounds: readonly { sampleId: number; name: string; colour: number | null; strokes: number }[],
  colours: ReadonlyMap<number, number>,
  kindOf: (sampleId: number) => SoundKind | null = () => null,
): DeckSound[] {
  return [
    ...sounds
      .filter((sound) => sound.strokes > 0)
      .map((sound) => ({
        track: soundTrack(sound.sampleId),
        sampleId: sound.sampleId,
        name: sound.name,
        colour: colours.get(sound.sampleId) ?? sound.colour,
        kind: kindOf(sound.sampleId),
      })),
    KEYS_SOUND,
  ]
}

/** Where a sound stands in a performance, as one word says it. */
export type SoundStand = 'in' | 'out' | 'coming' | 'going' | 'low'

export interface SoundCell extends DeckSound {
  stand: SoundStand
  /** The word on its cell. */
  word: string
  /** How far it is let through, all told: the scene's ride times what the Energy dial leaves of it. */
  level: number
}

/** The grids a move can wait for, as the deck offers them. */
export const QUANTIZE_CHOICES: readonly { value: LaunchQuantize; label: string; says: string }[] = [
  { value: 'none', label: 'Now', says: 'at once' },
  { value: 'beat', label: 'Beat', says: 'on the next beat' },
  { value: 'bar', label: 'Bar', says: 'on the next bar' },
  { value: 4, label: '4 bars', says: 'on the next fourth bar' },
]

/** How many bars a scene can take to come in, as the deck offers them. 0 is a cut. */
export const MORPH_CHOICES: readonly number[] = [0, 1, 2, 4, 8]

/** How a grid reads in a sentence: "on the next bar". */
export function lineWords(grid: LaunchQuantize): string {
  const known = QUANTIZE_CHOICES.find((choice) => sameQuantize(choice.value, grid))
  if (known) return known.says
  if (typeof grid !== 'number') return 'on the next line'
  return grid === 1 ? 'on the next bar' : `on the next ${grid} bars`
}

/** How a morph reads: "at once", "over 1 bar", "over 4 bars". */
export function morphWords(bars: number): string {
  if (bars <= 0) return 'at once'
  return bars === 1 ? 'over 1 bar' : `over ${bars} bars`
}

/** Every sound of the piece with where it stands, in the order the sounds were first used and the keys last. */
export function soundCells(state: PerformSnapshot, sounds: readonly DeckSound[]): SoundCell[] {
  return sounds.map((sound) => {
    const ride = state.rides[sound.track] ?? 1
    const waiting = state.queuedRides[sound.track]
    const energy = energyOf(state.set, state.dials, sound.track)
    const level = ride * energy
    let stand: SoundStand
    if (waiting !== undefined && isIn(waiting) !== isIn(ride)) stand = isIn(waiting) ? 'coming' : 'going'
    else if (!isIn(ride)) stand = 'out'
    else if (!isIn(energy)) stand = 'low'
    else stand = 'in'
    const word = { in: 'In', out: 'Out', coming: 'Coming in', going: 'Going out', low: 'Energy' }[stand]
    return { ...sound, stand, word, level }
  })
}

/**
 * The tracks nothing is heard of right now: ridden out by a scene or a hand,
 * or held down by the Energy dial. As one text, so whoever listens for it
 * hears of a change only when a sound crosses over.
 */
export function silentTracks(state: PerformSnapshot): string {
  const tracks = new Set([...Object.keys(state.rides)])
  const energy = state.set.dials.find((dial) => dial.id === ENERGY_DIAL)
  for (const target of energy?.targets ?? []) if (target.kind === 'ride') tracks.add(target.track)
  return [...tracks]
    .filter((track) => !isIn((state.rides[track] ?? 1) * energyOf(state.set, state.dials, track)))
    .sort()
    .join(' ')
}

/** A scene's sounds as a row of dots: which it brings in, which it takes out, which it leaves. */
export function sceneDots(
  scene: PerformScene,
  sounds: readonly DeckSound[],
): { track: string; colour: number | null; stand: 'in' | 'out' | 'leaves' }[] {
  return sounds.map((sound) => {
    const ride = scene.rides[sound.track]
    return {
      track: sound.track,
      colour: sound.colour,
      stand: ride === undefined ? 'leaves' : isIn(ride) ? 'in' : 'out',
    }
  })
}

/** What a scene does when its time is up, in a few words; empty for one that stays. */
export function followWords(scene: PerformScene, set: PerformSet): string {
  return scene.follow ? describePerformFollow(scene.follow, set.scenes) : ''
}

/**
 * Reset has something to give back: a move that is heard, or one that still
 * waits for its line (a scene, or a single sound), which Reset calls off.
 */
export function resetHasWork(state: Pick<PerformSnapshot, 'performing' | 'queued' | 'queuedRides'>): boolean {
  return state.performing || state.queued !== null || Object.keys(state.queuedRides).length > 0
}

/**
 * One line on where the performance stands: the scene in play and what waits.
 * `between` is what stands between the two: the deck's dot, or an arrow where
 * the line has dots around it already.
 */
export function standingLine(state: PerformSnapshot, queuedInBeats: number | null, between = ' · '): string {
  const name = (id: string | null) => state.set.scenes.find((scene) => scene.id === id)?.name ?? null
  const playing = name(state.scene)
  const queued = name(state.queued)
  const parts = [playing ?? (state.performing ? 'By hand' : 'As composed')]
  if (queued) {
    parts.push(
      queuedInBeats === null
        ? `${queued} ${lineWords(state.set.quantize)}`
        : `${queued} in ${queuedInBeats} ${queuedInBeats === 1 ? 'beat' : 'beats'}`,
    )
  }
  return parts.join(between)
}

// Editing the set ---------------------------------------------------------------

/**
 * A name for the next scene that no scene has: "Scene 3". One typed
 * "scene 3" has it too: capitals do not tell two names apart (see `freeName`).
 */
export function nextSceneName(set: PerformSet): string {
  const taken = new Set(set.scenes.map((scene) => scene.name.trim().toLowerCase()))
  for (let n = set.scenes.length + 1; ; n += 1) {
    const name = `Scene ${n}`
    if (!taken.has(name.toLowerCase())) return name
  }
}

/**
 * A name none of `taken` is: the name itself, or the name with the first
 * number after it that is free ("Dusk 2", then "Dusk 3"). A name that ends in
 * a number counts on from it ("Dusk 2" gives "Dusk 3", not "Dusk 2 2").
 * Capitals do not tell two names apart: a scene is gone to by name, however
 * it is typed. A number too long to count on from (a date and a time to the
 * millisecond) is part of the name: past 2^53 one more is the same number
 * again, and the count would stand still on a name that is taken.
 */
export function freeName(taken: readonly string[], name: string): string {
  const used = new Set(taken.map((other) => other.toLowerCase()))
  if (!used.has(name.toLowerCase())) return name
  const numbered = /^(.*\S) (\d+)$/.exec(name)
  if (numbered) {
    for (let n = Number(numbered[2]) + 1; Number.isSafeInteger(n); n += 1) {
      const next = `${numbered[1]} ${n}`
      if (!used.has(next.toLowerCase())) return next
    }
  }
  for (let n = 2; ; n += 1) {
    const next = `${name} ${n}`
    if (!used.has(next.toLowerCase())) return next
  }
}

/** The sample a cue plays, as the number the page knows it by; null for one that names something else. */
export function cueSampleId(cue: PerformCue): number | null {
  return /^-?\d+$/.test(cue.sample) ? Number(cue.sample) : null
}

/** An id for a new scene of that name. */
export function sceneIdFor(set: PerformSet, name: string): string {
  return freeId(set.scenes, slug(name) || 'scene')
}

/** An id for a new cue of that name. */
export function cueIdFor(set: PerformSet, name: string): string {
  return freeId(set.cues, slug(name) || 'cue')
}

function slug(text: string): string {
  return text
    .toLowerCase()
    .normalize('NFKD')
    .replace(/[^a-z0-9]+/g, '-')
    .slice(0, 24)
    .replace(/^-+|-+$/g, '')
}

/** The bars a scene takes to come in: its own, or the set's. */
export function morphOf(scene: PerformScene, set: PerformSet): number {
  return scene.morphBars ?? set.morphBars ?? DEFAULT_MORPH_BARS
}

/** The targets a follow rule can name, as the editor lists them. */
export const FOLLOW_TARGETS: readonly { value: Exclude<PerformFollowTarget, { scene: string }>; label: string }[] = [
  { value: 'next', label: 'Next' },
  { value: 'previous', label: 'Previous' },
  { value: 'first', label: 'First' },
  { value: 'last', label: 'Last' },
  { value: 'any', label: 'Any' },
  { value: 'other', label: 'Any other' },
  { value: 'stay', label: 'Stay' },
]

/** A target as the text a `<select>` holds, and back. */
export function followTargetKey(target: PerformFollowTarget): string {
  return typeof target === 'string' ? target : `scene:${target.scene}`
}

export function followTargetOf(key: string): PerformFollowTarget {
  if (key.startsWith('scene:')) return { scene: key.slice('scene:'.length) }
  return (FOLLOW_TARGETS.find((entry) => entry.value === key)?.value ?? 'stay') as PerformFollowTarget
}

/** The rule a scene gets when it is first given one: on to the next scene after eight bars. */
export const DEFAULT_FOLLOW: PerformFollow = { a: 'next', b: 'stay', chance: 1, after: { unit: 'bars', value: 8 } }

/** How many bars a rule waits; a rule in seconds reads as the bars nearest to it at 120. */
export function followBars(rule: PerformFollow): number {
  return rule.after.unit === 'bars' ? rule.after.value : Math.max(1, Math.round(rule.after.value / 2))
}
