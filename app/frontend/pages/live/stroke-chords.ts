// The chords a stroke plays: a list of the key's chords and how many passes
// each lasts. A stroke of a factory sound loops with the piece, and by itself
// it plays one chord for as long as it is there. With chords it takes them in
// turn: the first for its first passes, the next for the ones after, round
// and round, so a pad laid once is a progression. One chord in the list is
// the sound moved to that chord and held there.
//
// A chord is steps along the key from the chord the sound is written on (0
// is its own): the library moves a factory sound's notes that far along the
// white keys before the piece's key is put on it, so every chord is one of
// the key's. Each chord is audio of its own, a variant of the stroke's sound
// (audio/factory-sounds.ts): the variant the stroke varies by, with the chord
// said in place of the one its seed would draw. The engine takes the turns
// (`Clip.turns` in live-mix): which one sounds is read from the counted pass
// of the stroke's lane and nothing else, so pass 9 plays the same chord
// every time, a bounce hears what a live pass heard, and a jump to a pass
// lands on its chord.
//
// A pass is one time round the stroke's lane: the piece's loop, or the
// sound's own length where Realign gave it one. Only factory sounds have
// chords: a made sound, a file or a take is audio and has no notes to move.
//
// A stroke can be kept on one of its passes (`stay`, `stroke-passes.ts`): it
// then plays the chord of that pass on every pass, and has that one audio.
//
// A stroke held on one chord may be played a way (`stroke-ways.ts`): the
// way reads the notes on that chord, and its different passes are the audio
// the stroke then takes in turn. Chords in turn and a way do not go together.
//
// Pure: `index.tsx` renders the audio and writes the strokes.

import { chordMoves, chordName, keyChord, soundDegree } from '@kieranklaassen/live-mix/dsp'
import type { JsonObject } from '@kieranklaassen/live-mix'

import {
  CHORD_STEP_REACH,
  clampChordStep,
  factorySample,
  isFactorySampleId,
  variantChanges,
  variantOnChord,
} from '@/audio/factory-sounds'

import { wayAudioIds, wayBaseAudio, wayTurnOnPass } from './stroke-ways'
import type { SampleRegion, StrokeChords } from './timeline-model'

export type { StrokeChords }

/** How many chords a stroke takes in turn at the most. */
export const MAX_STROKE_CHORDS = 8
/** How many passes a chord may last. */
export const MAX_CHORD_PASSES = 64
/** The lengths of a chord the menu offers, in passes. */
export const CHORD_PASS_CHOICES: readonly number[] = [1, 2, 4, 8]
/** How many passes a chord lasts until somebody says otherwise: the four he asked for. */
export const DEFAULT_CHORD_PASSES = 4
/**
 * How many chords of sounds a piece holds between all its strokes. Each is
 * rendered audio as long as its sound, kept while a stroke plays it; two
 * strokes on the same chord of the same variant share one.
 */
export const MAX_CHORD_SOUNDS = 32

/** How many passes a chord lasts, kept to what a stroke may say. */
export function clampChordPasses(every: number): number {
  if (!Number.isFinite(every)) return 1
  return Math.min(MAX_CHORD_PASSES, Math.max(1, Math.round(every)))
}

/**
 * Chords as a stroke keeps them, from whatever was given: whole steps inside
 * the reach, `MAX_STROKE_CHORDS` of them at the most, each lasting a whole
 * number of passes. Undefined for no chords at all, which is also what the
 * sound's own chord alone is, and for what is not a list of chords.
 */
export function cleanChords(given: unknown): StrokeChords | undefined {
  if (typeof given !== 'object' || given === null || Array.isArray(given)) return undefined
  const { steps, every } = given as { steps?: unknown; every?: unknown }
  if (!Array.isArray(steps) || steps.length === 0) return undefined
  if (steps.some((step) => typeof step !== 'number' || !Number.isFinite(step))) return undefined
  const kept = (steps as number[]).slice(0, MAX_STROKE_CHORDS).map(clampChordStep)
  // The same chord all through is that chord held: one step, and how long it lasts says nothing.
  if (kept.every((step) => step === kept[0])) return { steps: [kept[0]], every: 1 }
  return { steps: kept, every: clampChordPasses(typeof every === 'number' ? every : 1) }
}

/**
 * The chord a stroke is on with no chords of its own, as steps from its
 * sound's: 0, or where it plays a variant the chord that variant drew.
 */
export function ownChordStep(stroke: Pick<SampleRegion, 'variant'>): number {
  const drawn = stroke.variant === undefined ? 0 : (variantChanges(stroke.variant)?.chordSteps ?? 0)
  return Math.abs(drawn) <= CHORD_STEP_REACH ? drawn : 0
}

/**
 * The stroke with these chords, or with none: held on the chord it is on
 * anyway is none. A stroke that stays (`stroke-passes.ts`) stays on the same
 * turn of the new list, however long each of its chords now lasts. One that
 * is played a way stays on a place of the way's list, which a change of the
 * one chord it is held on does not move (`withWay` in `stroke-ways.ts`).
 */
export function withChords<Stroke extends Pick<SampleRegion, 'variant' | 'chords' | 'stay' | 'way'>>(stroke: Stroke, chords: StrokeChords | undefined): Stroke {
  const { chords: was, ...rest } = stroke
  const kept = chords && cleanChords(chords)
  const plain = !kept || (kept.steps.length === 1 && kept.steps[0] === ownChordStep(stroke))
  const next = (plain ? rest : { ...rest, chords: kept }) as Stroke
  if (stroke.stay === undefined || (stroke.way && (kept?.steps.length ?? 0) <= 1)) return next
  if (!kept || plain) return { ...next, stay: 0 }
  // The turn it stays on, counted in the new list: the same turn, or the last where the list is shorter, and as far
  // into it as the turn's new length has room for.
  const turn = Math.min(was ? chordTurnOnPass(was, stroke.stay) : 0, kept.steps.length - 1)
  const into = Math.min(was ? stroke.stay % was.every : 0, kept.every - 1)
  return { ...next, stay: turn * kept.every + into }
}

/** The chords a stroke shows: its own, or the one chord it is on anyway. */
export function chordsShown(stroke: Pick<SampleRegion, 'variant' | 'chords'>): StrokeChords {
  return stroke.chords ?? { steps: [ownChordStep(stroke)], every: 1 }
}

export function sameChords(a: StrokeChords | undefined, b: StrokeChords | undefined): boolean {
  if (a === b) return true
  if (!a || !b) return false
  return a.every === b.every && a.steps.length === b.steps.length && a.steps.every((step, index) => step === b.steps[index])
}

/** Chords as a clip's paint carries them. */
export function strokeChordsToJson(chords: StrokeChords): JsonObject {
  return { steps: [...chords.steps], every: chords.every }
}

/** Whether a stroke takes chords in turn: it has more than one, so what it plays moves from pass to pass. */
export function takesTurns(stroke: Pick<SampleRegion, 'chords'>): boolean {
  return (stroke.chords?.steps.length ?? 0) > 1
}

/** Which chord of the list sounds on a counted pass of the stroke's lane, from 0. */
export function chordTurnOnPass(chords: StrokeChords, pass: number): number {
  const turn = Math.floor(Math.max(0, Math.floor(pass)) / chords.every)
  return turn % chords.steps.length
}

/**
 * The chord a stroke is on at a counted pass of its lane, as steps from its
 * sound's own: 0 for a stroke with no chords. A stroke that stays
 * (`stroke-passes.ts`) is on the chord of the pass it stays on, whatever the
 * pass.
 */
export function chordStepOnPass(stroke: Pick<SampleRegion, 'chords' | 'stay'>, pass: number): number {
  return stroke.chords ? stroke.chords.steps[chordTurnOnPass(stroke.chords, stroke.stay ?? pass)] : 0
}

/** What of a stroke says which audio it plays: `url` is its sound's address, which a way's passes are named from. */
export type Sounding = Pick<SampleRegion, 'sampleId' | 'variant' | 'chords' | 'stay' | 'way'> & { url?: string }

/**
 * The audio a stroke plays, as sample ids, one for each chord in turn. A
 * stroke with no chords plays one: its variant, or its sound. A stroke of
 * anything but a factory sound plays its sound whatever it says of chords.
 * A stroke that stays on a pass (`stroke-passes.ts`) plays one too: the
 * audio of the chord that pass is on. A stroke played a way
 * (`stroke-ways.ts`) plays the way's passes, one for each place of its
 * order, and the one of the pass it stays on where it stays.
 */
export function strokeAudioIds(stroke: Sounding): number[] {
  const plain = stroke.variant ?? stroke.sampleId
  const turns = wayAudioIds(stroke)
  if (turns && stroke.way) return stroke.stay === undefined ? turns : [turns[wayTurnOnPass(stroke.way, stroke.stay, turns.length)]]
  if (!stroke.chords || !isFactorySampleId(stroke.sampleId)) return [plain]
  if (stroke.stay !== undefined) return [strokeAudioOnPass(stroke, stroke.stay)]
  return stroke.chords.steps.map((step) => variantOnChord(stroke.sampleId, stroke.variant, step) ?? plain)
}

/** The audio a stroke starts on: what its first passes play, and what it is drawn with. */
export function strokeAudioId(stroke: Sounding): number {
  return strokeAudioIds(stroke)[0]
}

/** The audio a stroke plays on a counted pass of its lane. */
export function strokeAudioOnPass(stroke: Sounding, pass: number): number {
  const plain = stroke.variant ?? stroke.sampleId
  const turns = wayAudioIds(stroke)
  if (turns && stroke.way) return turns[wayTurnOnPass(stroke.way, stroke.stay ?? pass, turns.length)]
  if (!stroke.chords || !isFactorySampleId(stroke.sampleId)) return plain
  return variantOnChord(stroke.sampleId, stroke.variant, chordStepOnPass(stroke, pass)) ?? plain
}

/**
 * The chords of sounds the strokes play between them: every audio that is a
 * sound put on a said chord, each once. Under a way that is the chord the
 * way reads its notes on; the way's passes are counted by themselves
 * (`wayPassesInUse`).
 */
export function chordSoundsInUse(strokes: readonly Sounding[]): number[] {
  const seen = new Set<number>()
  for (const stroke of strokes) {
    if (!stroke.chords) continue
    for (const id of stroke.way ? [wayBaseAudio(stroke)] : strokeAudioIds(stroke)) seen.add(id)
  }
  return [...seen]
}

/**
 * Why a change to the strokes cannot be made for the chords of sounds it
 * asks for, in a line, or null where it can: the piece holds
 * `MAX_CHORD_SOUNDS` of them, and a change may not take it further past that
 * than it is.
 */
export function chordSoundsRefusal(before: readonly Sounding[], after: readonly Sounding[]): string | null {
  if (chordSoundsInUse(after).length <= Math.max(MAX_CHORD_SOUNDS, chordSoundsInUse(before).length)) return null
  return `The piece holds as many chords of sounds as it may (${MAX_CHORD_SOUNDS}): take chords off another stroke first.`
}

/**
 * The chords a sound can be put on, as steps from its own, lowest first, its
 * own (0) among them. Empty for anything that has no chord to move: a sound
 * that is not a factory sound, one that is not known yet, one made of another
 * sound's audio, one played on a kit, whose keys are drums. Never the chord on the seventh of the key, which has no
 * fifth above it, and none that would take the sound out of its range.
 *
 * These are the chords a stroke is offered. It may be on one that is not
 * among them (a piece saved when its sound was offered others, the chord a
 * variant drew): where the library still plays the sound there, the stroke
 * keeps it (`chordPlays`, `strokesGivenChords`).
 */
export function chordChoices(sampleId: number): number[] {
  const sound = factorySample(sampleId)?.sound
  if (!sound || soundDegree(sound) === null) return []
  return [...chordMoves(sound), 0].sort((a, b) => a - b)
}

/**
 * Whether the stroke's sound is played on the chord `step` away when that
 * chord is said: the library moves its notes there. So it is for every chord
 * the sound is offered, and for one it is no longer offered that still plays
 * as it did. Where the library cannot put the sound there, the chord said
 * would be the sound's own under another name.
 */
export function chordPlays(stroke: Pick<SampleRegion, 'sampleId' | 'variant'>, step: number): boolean {
  const said = clampChordStep(step)
  if (said === 0) return true
  const audio = variantOnChord(stroke.sampleId, stroke.variant, said)
  return audio !== null && (variantChanges(audio)?.chordSteps ?? 0) !== 0
}

/**
 * Why a stroke of this sound has no chords, in a line, or null where it has:
 * for the menu, and for an agent that asked.
 */
export function chordsRefusal(stroke: Pick<SampleRegion, 'sampleId' | 'name'>): string | null {
  if (chordChoices(stroke.sampleId).length > 0) return null
  if (!isFactorySampleId(stroke.sampleId)) return `"${stroke.name}" is audio: only factory sounds have chords to change.`
  const sound = factorySample(stroke.sampleId)?.sound
  if (!sound) return `"${stroke.name}" is still arriving: its chords can be changed once it is here.`
  // A sound played on a kit (Drum Kit, Glitch Kit, Club Kit): its notes say which drum, so there is no chord under it.
  if (sound.kit) return `"${stroke.name}" is played on a kit: its keys are drums, so it has no chord to change.`
  return `"${stroke.name}" is made of another sound's audio and has no chord to move.`
}

/**
 * The name of the chord a sound is on, `step` steps from its own, in the
 * key the piece plays it in (`shift` is how far the factory sounds are moved
 * from their own key, in semitones): "Am", "F", "G". The chord a sound is
 * written on is the library's to say (`soundDegree`); the name here is that
 * chord moved `step` along the key. Null for a sound with no chord to name.
 */
export function chordNameOf(sampleId: number, step: number, shift: number): string | null {
  const sound = factorySample(sampleId)?.sound
  const degree = sound ? soundDegree(sound) : null
  if (degree === null) return null
  const root = (((Math.round(shift) % 12) + 12) % 12) as number
  return chordName(keyChord({ root, mode: 'major' }, degree + clampChordStep(step)))
}

const STEP_WORDS: Readonly<Record<number, string>> = {
  [-3]: 'a fourth down',
  [-2]: 'a third down',
  [-1]: 'a step down',
  0: 'its own chord',
  1: 'a step up',
  2: 'a third up',
  3: 'a fourth up',
}

/** A chord as steps, in words: "a third up", "its own chord". */
export function chordStepWords(step: number): string {
  return STEP_WORDS[clampChordStep(step)]
}

const passes = (n: number): string => (n === 1 ? 'every pass' : `every ${n} passes`)

/**
 * A stroke's chords in a line that passes: "Am, F, C, G, changing every 4
 * passes", "held on F", or that it plays its own chord.
 */
export function chordsLine(stroke: Pick<SampleRegion, 'sampleId' | 'chords'>, shift: number): string {
  const chords = stroke.chords
  if (!chords) return 'its own chord'
  const names = chords.steps.map((step) => chordNameOf(stroke.sampleId, step, shift) ?? chordStepWords(step))
  return names.length === 1 ? `held on ${names[0]}` : `${names.join(', ')}, changing ${passes(chords.every)}`
}

/**
 * A pattern of chords nobody chose, for Random: `count` of the chords the
 * sound can be put on. It starts on the sound's own chord, so the stroke
 * comes in as it was laid, never has the same chord twice in a row, and
 * comes round to its start by another chord. `random` gives numbers from 0
 * up to 1; the same ones give the same pattern. Undefined for a sound that
 * has fewer than two chords to choose from.
 */
export function randomChords(
  sampleId: number,
  random: () => number,
  count: number = 4,
  every: number = DEFAULT_CHORD_PASSES,
): StrokeChords | undefined {
  const choices = chordChoices(sampleId)
  if (choices.length < 2) return undefined
  const length = Math.min(MAX_STROKE_CHORDS, Math.max(2, Math.round(count)))
  const steps = [0]
  while (steps.length < length) {
    const last = steps[steps.length - 1]
    // The last one meets the first when the list comes round.
    const closing = steps.length === length - 1
    const open = choices.filter((step) => step !== last && !(closing && step === steps[0]))
    const from = open.length > 0 ? open : choices.filter((step) => step !== last)
    steps.push(from[Math.min(from.length - 1, Math.floor(random() * from.length))])
  }
  return cleanChords({ steps, every })
}

/** A chord as a reach of steps: what an agent or a saved piece may say. */
export const CHORD_STEP_RANGE: readonly [number, number] = [-CHORD_STEP_REACH, CHORD_STEP_REACH]

/** A stroke that was not given the chords asked for it, and why. */
export interface ChordsRefused {
  strokeId: string
  name: string
  why: string
}

/**
 * Chords for strokes of the piece, each stroke with its own: which strokes
 * take them, as they then are, and which do not and why. A stroke takes none
 * where its sound has no chord to move, where a chord is one its sound
 * cannot be put on, and where the piece would hold more chords of sounds
 * than it may (`MAX_CHORD_SOUNDS`): the ones asked first are given first.
 * A chord the stroke is on already, on any of its turns, may stay in its
 * list though its sound is not offered it, as long as the library still
 * plays the sound there (`chordPlays`): so the other turns of such a stroke
 * can be changed. Once none of its turns is on it, it is not given it again.
 * `strokes` are the piece's; `shift` names the chords in the lines.
 */
export function strokesGivenChords(
  strokes: readonly SampleRegion[],
  asked: readonly { id: string; chords: StrokeChords | undefined }[],
  shift: number,
): { given: SampleRegion[]; refused: ChordsRefused[] } {
  let now = [...strokes]
  const given: SampleRegion[] = []
  const refused: ChordsRefused[] = []
  for (const { id, chords } of asked) {
    const stroke = now.find((each) => each.id === id)
    if (!stroke) continue
    const refuse = (why: string) => refused.push({ strokeId: id, name: stroke.name, why })
    const kept = chords && cleanChords(chords)
    if (kept) {
      const why = chordsRefusal(stroke)
      if (why) {
        refuse(why)
        continue
      }
      const choices = chordChoices(stroke.sampleId)
      // What the stroke plays now it may go on playing: a chord its sound was offered when the piece was saved.
      // Not one the library cannot put the sound on: said, that would be the sound's own chord under another name.
      const has = chordsShown(stroke).steps
      const out = kept.steps.find((step) => !choices.includes(step) && !(has.includes(step) && chordPlays(stroke, step)))
      if (out !== undefined) {
        const can = choices.map((step) => `${step} (${chordNameOf(stroke.sampleId, step, shift) ?? chordStepWords(step)})`).join(', ')
        refuse(`"${stroke.name}" cannot be put ${chordStepWords(out)} (${out}): its sound can take ${can}.`)
        continue
      }
    }
    const next = withChords(stroke, kept)
    const after = now.map((each) => (each.id === id ? next : each))
    const full = chordSoundsRefusal(now, after)
    if (full) {
      refuse(full)
      continue
    }
    now = after
    given.push(next)
  }
  return { given, refused }
}
