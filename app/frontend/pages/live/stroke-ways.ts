// The way a stroke plays its sound. The library has a table of named ways of
// playing (live-mix's `WAYS`): each is a rule that writes a few passes of
// notes from the sound's own, two to eight of them that differ. A stroke
// with a way plays those different passes in an order, one place of the
// order for each counted pass of its lane, round and round, so a phrase
// laid once does not say the same thing every time the loop comes by.
//
// The way reads the notes the stroke plays without it: its sound, or the
// variant it varies by, on the one chord it is held on. Each different pass
// is audio of its own (audio/way-takes.ts), rendered as a variant is, and
// the engine takes the turns (`Clip.turns` in live-mix): which one sounds is
// read from the counted pass of the stroke's lane, as a chord in turn is.
// So a stroke has chords in turn or a way, never both: a clip has one list
// of turns.
//
// A way deals a chord. A held sound of one note or two has none, so the
// library lends it notes of its key above the note it stands on (`lentNotes`
// in live-mix), and its ways play those too: they sound only while the
// stroke has a way. `WaysListed.lent` says how many, for the bar to say.
//
// A way needs notes to read. A factory sound has them, and so has a sound
// generated from a seed, which is read in the key it was generated in
// (`WaySounds.made` hands its recipe over). A file, a recording and a merged
// stroke are audio; a sound made by hand has notes and no key the app
// knows, and one made from another sound's audio has notes that say how far
// that audio is moved. None of those is played a way, and `askedOf` says why.
//
// What a stroke keeps is one word (`StrokeWay`): the way, the seed it draws
// from, how far it goes, the order, how long a place of the order lasts, and
// the count and the round the way gave when it was set. The list of turns
// is worked out from that word alone (`wayPlaces`), so a station that does
// not have the sound's notes, or does not have them yet, lays the same turns.
// The notes are read where the way is set, where How far moves, and where
// the notes under it change (`wayRecounted`).
//
// On screen a pass of a way is one of its "different passes": a "take" is a
// recording here. Code says `takes` where the library does.
//
// Pure: `index.tsx` and the agent's tools render the audio and write the
// strokes.

import { MAX_CLIP_TURNS, type JsonObject } from '@kieranklaassen/live-mix'
import {
  TAKE_ORDERS,
  WAYS,
  WAY_FAMILIES,
  lentNotes,
  playSound,
  takeOrder,
  wayTakes,
  type FactoryKey,
  type VariedPlaying,
  type WayRow,
} from '@kieranklaassen/live-mix/dsp'

import { factorySample, isFactorySampleId, soundNotesKey, variantOnChord } from '@/audio/factory-sounds'
import { isMadeSampleId, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { isWayTakeSampleId, madeWayNotes, strokeAudio, wayTakeNotes, wayTakeSampleId, wayTakeUrl } from '@/audio/way-takes'

import type { ChordsRefused } from './stroke-chords'
import { takesTurns, type SampleRegion, type StrokeWay, type WayOrder } from './timeline-model'

export type { StrokeWay, WayOrder }

/** How many places of an order the library is asked for: the list it gives comes round after about this many. */
const WAY_PLACES = 48
/** How many passes of ways a piece holds between all its strokes: each is rendered audio as long as its sound. */
export const MAX_WAY_PASSES = 48
/** How many passes of the lane a place of the order may last. */
export const MAX_WAY_HOLDS = 64
/** The lengths of a place the menu offers, in passes of the lane. */
export const WAY_HOLD_CHOICES: readonly number[] = [1, 2, 4, 8]
/** The amounts of How far the menu offers, in per cent. */
export const WAY_FAR_STOPS: readonly number[] = [0, 25, 50, 75, 100]
/** What a tool or a press says for the next of the listed ways in place of a way's id. */
export const ANOTHER_WAY = 'another'
/** What a tool is told in place of a way's id to take the way off. */
export const NO_WAY = 'none'
/** The most different passes a way gives. */
const MOST_TAKES = 8
/** The longest round a way gives. */
const LONGEST_ROUND = 32

/** The order a way's different passes come in until somebody says otherwise. */
export const DEFAULT_WAY_ORDER: WayOrder = 'in-turn'

/**
 * The orders, as the menu and the tools list them: the library's ids and
 * names, with a sentence of the app's own for each, since the library's say
 * "take".
 */
export const WAY_ORDERS: readonly { id: WayOrder; name: string; words: string }[] = [
  { id: 'in-turn', words: "The way's own order, round and round: each different pass where the way itself puts it." },
  { id: 'dealt', words: 'Every different pass once before any comes twice, in an order drawn anew each time round, and never the same one twice running.' },
  { id: 'mostly-stays', words: 'Stays on one of the different passes for a few turns, then moves to the one beside it, and finds its way back.' },
  { id: 'grows', words: 'The first of the different passes, then the first two, then the first three, until all of them have played.' },
].map((order) => ({ ...order, id: order.id as WayOrder, name: TAKE_ORDERS.find((each) => each.id === order.id)?.name ?? order.id }))

const isOrder = (order: unknown): order is WayOrder => WAY_ORDERS.some((each) => each.id === order)

const rowsById = new Map(WAYS.map((way) => [way.id, way]))

/** A way of the library's table, by its id. */
export function wayRow(id: string): WayRow | undefined {
  return rowsById.get(id)
}

/** A way's name, or its id where this build's table does not have it. */
export function wayName(id: string): string {
  return wayRow(id)?.name ?? id
}

/** An order's name. */
function wayOrderName(order: WayOrder): string {
  return WAY_ORDERS.find((each) => each.id === order)?.name ?? order
}

const whole = (value: unknown, fallback: number): number => (typeof value === 'number' && Number.isFinite(value) ? Math.round(value) : fallback)

/** How far as a stroke keeps it: whole per cent, 0 to 100. */
function clampWayFar(far: number): number {
  return Number.isFinite(far) ? Math.min(100, Math.max(0, Math.round(far))) : 0
}

/** How long a place lasts as a stroke keeps it: a whole number of passes, 1 to `MAX_WAY_HOLDS`. */
function clampWayHolds(holds: number): number {
  return Number.isFinite(holds) ? Math.min(MAX_WAY_HOLDS, Math.max(1, Math.round(holds))) : 1
}

/**
 * Whether a sound may be played a way at all, by its sample id: a factory
 * sound, or a made sound (a generated one has notes a way reads). A file and
 * a recorded take have no notes.
 */
export function soundMayHaveWay(sampleId: number): boolean {
  return isFactorySampleId(sampleId) || isMadeSampleId(sampleId)
}

/**
 * A way as a stroke keeps it, from whatever was given. Undefined for what is
 * no way: a way this build's table does not have, a count that is none a way
 * gives, and any way beside chords taken in turn, which stay. The rest is
 * read leniently: an order nobody knows is In turn, How far is brought
 * inside 0 to 100, a place lasts one pass at the least, a seed is a whole
 * number, and a round that names a pass the way does not have is the passes
 * in their own order.
 */
export function cleanWay(given: unknown, chords?: SampleRegion['chords']): StrokeWay | undefined {
  if (takesTurns({ chords })) return undefined
  if (typeof given !== 'object' || given === null || Array.isArray(given)) return undefined
  const { id, seed, far, order, holds, takes, round } = given as Record<string, unknown>
  if (typeof id !== 'string' || !wayRow(id)) return undefined
  if (typeof takes !== 'number' || !Number.isInteger(takes) || takes < 2 || takes > MOST_TAKES) return undefined
  const named = (place: unknown): boolean => typeof place === 'number' && Number.isInteger(place) && place >= 0 && place < takes
  const kept = Array.isArray(round) && round.length > 0 && round.length <= LONGEST_ROUND && round.every(named)
  return {
    id,
    seed: whole(seed, 0),
    far: clampWayFar(whole(far, 0)),
    order: isOrder(order) ? order : DEFAULT_WAY_ORDER,
    holds: clampWayHolds(whole(holds, 1)),
    takes,
    round: kept ? [...(round as number[])] : Array.from({ length: takes }, (_, take) => take),
  }
}

export function sameWay(a: StrokeWay | undefined, b: StrokeWay | undefined): boolean {
  if (a === b) return true
  if (!a || !b) return false
  return (
    a.id === b.id &&
    a.seed === b.seed &&
    a.far === b.far &&
    a.order === b.order &&
    a.holds === b.holds &&
    a.takes === b.takes &&
    a.round.length === b.round.length &&
    a.round.every((take, place) => take === b.round[place])
  )
}

/** A way as a clip's paint carries it. */
export function strokeWayToJson(way: StrokeWay): JsonObject {
  return { id: way.id, seed: way.seed, far: way.far, order: way.order, holds: way.holds, takes: way.takes, round: [...way.round] }
}

/**
 * The stroke with this way, or with none. A stroke that stays
 * (`stroke-passes.ts`) keeps the same different pass sounding where the new
 * word has the same passes and its list names that one: another order,
 * another length of a place. Else it stays on the same turn of the new list,
 * or on the last where the list is shorter. With its way taken off it stays
 * on its first pass, which holds only while something else moves it
 * (`stayOf`).
 */
export function withWay<Stroke extends Pick<SampleRegion, 'way' | 'stay'>>(stroke: Stroke, way: StrokeWay | undefined): Stroke {
  const { way: was, ...rest } = stroke
  const next = (way ? { ...rest, way } : rest) as Stroke
  if (stroke.stay === undefined || (!was && !way)) return next
  return { ...next, stay: way ? stayInWay(was, stroke.stay, way) : 0 }
}

/** The pass a stroke that stayed on `stay` under the way `was` stays on under `way`, counted inside the new list. */
function stayInWay(was: StrokeWay | undefined, stay: number, way: StrokeWay): number {
  const places = wayPlaces(way)
  if (!places) return 0
  const before = was ? wayPlaces(was) : null
  const turn = was && before ? wayTurnOnPass(was, stay, before.length) : 0
  const into = was ? Math.min(Math.max(0, Math.floor(stay)) % was.holds, way.holds - 1) : 0
  // The same passes laid another way: the first turn of the new list that names the one it stays on.
  const samePasses = was && before && was.id === way.id && was.seed === way.seed && was.far === way.far && was.takes === way.takes
  const named = samePasses ? places.indexOf(before[turn]) : -1
  return (named >= 0 ? named : Math.min(turn, places.length - 1)) * way.holds + into
}

/**
 * The order a way's different passes are played in, as pass numbers: one for
 * each turn until the list comes round, about `WAY_PLACES` of them. Worked
 * out from the word alone. Null where the list would be longer than a clip
 * holds turns: it is never cut, since a list cut short breaks the order's
 * rule where its end meets its start.
 */
export function wayPlaces(way: StrokeWay): number[] | null {
  const known = placesByWay.get(way)
  if (known !== undefined) return known
  const laid = takeOrder(way.order, { takes: way.takes, round: way.round }, { length: WAY_PLACES, seed: way.seed })
  const places = laid.length > 0 && laid.length <= MAX_CLIP_TURNS ? laid : null
  placesByWay.set(way, places)
  return places
}

// A way's places, worked out once for each word a stroke carries: a word is never changed in place.
const placesByWay = new WeakMap<StrokeWay, number[] | null>()

/**
 * The places of the order a stroke's way has it play, one pass number for
 * each turn. Null for a stroke with no way, one that takes chords in turn
 * (the chords stay), and an order with no list a clip can hold.
 */
export function wayTurns(stroke: Pick<SampleRegion, 'chords' | 'way'>): number[] | null {
  return stroke.way && !takesTurns(stroke) ? wayPlaces(stroke.way) : null
}

/** Whether a stroke's way has it play more than one of its different passes: read from the word alone. */
export function wayMoves(stroke: Pick<SampleRegion, 'chords' | 'way'>): boolean {
  const turns = wayTurns(stroke)
  return turns !== null && turns.some((take) => take !== turns[0])
}

// The number each different pass of a list has, worked out once for each list: a way's list is never changed in place.
const numbersByPlaces = new WeakMap<readonly number[], ReadonlyMap<number, number>>()

/**
 * The number each of a list's different passes has among them, from 0: the
 * order the list first comes to them. It is the order their pips stand in
 * (`stroke-pass-marks.ts`), so the pass cells, Stay's tag and an agent say
 * the number a person counts on the stroke.
 */
function passNumbers(places: readonly number[]): ReadonlyMap<number, number> {
  const known = numbersByPlaces.get(places)
  if (known) return known
  const numbers = new Map<number, number>()
  for (const take of places) if (!numbers.has(take)) numbers.set(take, numbers.size)
  numbersByPlaces.set(places, numbers)
  return numbers
}

/**
 * Which of its different passes a stroke played a way is on at a counted
 * pass of its lane, from 0 as its pips stand, or null with no way in force.
 */
export function wayPassOnPass(stroke: Pick<SampleRegion, 'chords' | 'way'>, pass: number): number | null {
  const turns = wayTurns(stroke)
  if (!turns || !stroke.way) return null
  return passNumbers(turns).get(turns[wayTurnOnPass(stroke.way, pass, turns.length)]) ?? null
}

const ORDINALS: readonly string[] = ['first', 'second', 'third', 'fourth', 'fifth', 'sixth', 'seventh', 'eighth']

/** One of a stroke's different passes in a word, by its number from 0: "first", "third". */
export function wayPassWord(which: number): string {
  return ORDINALS[which] ?? `number ${which + 1}`
}

/**
 * Which place of its order a stroke is on at a counted pass of its lane, from
 * 0, in a list of `turns` places: each place lasts as many passes as the
 * way's `holds` says, and the list comes round.
 */
export function wayTurnOnPass(way: Pick<StrokeWay, 'holds'>, pass: number, turns: number): number {
  return turns < 1 ? 0 : Math.floor(Math.max(0, Math.floor(pass)) / way.holds) % turns
}

/** What of a stroke says which audio it plays: `url` is its sound's address, where the stroke at hand has one. */
type Played = Pick<SampleRegion, 'sampleId' | 'variant' | 'chords' | 'way'> & { url?: string }

/**
 * The audio a stroke plays without its way, as a sample id: its sound, or
 * the variant it varies by, on the one chord it is held on. These are the
 * notes its way reads.
 */
export function wayBaseAudio(stroke: Pick<SampleRegion, 'sampleId' | 'variant' | 'chords'>): number {
  const plain = stroke.variant ?? stroke.sampleId
  if (stroke.chords?.steps.length !== 1 || !isFactorySampleId(stroke.sampleId)) return plain
  return variantOnChord(stroke.sampleId, stroke.variant, stroke.chords.steps[0]) ?? plain
}

/** Where that audio comes from: what a pass's url begins with. Undefined where the stroke's sound has no address here. */
function wayBaseUrl(stroke: Played): string | undefined {
  const url = stroke.url || factorySample(stroke.sampleId)?.url || (isMadeSampleId(stroke.sampleId) ? madeSoundUrl(stroke.sampleId) : undefined)
  return url === undefined ? undefined : strokeAudio({ sampleId: stroke.sampleId, url }, wayBaseAudio(stroke))?.url
}

// The audio of a way's turns, by the word a stroke carries and the audio it plays: worked out once for each. A word
// is never changed in place.
const turnsByWay = new WeakMap<StrokeWay, Map<string, number[] | null>>()

/**
 * The audio a stroke with a way plays, as sample ids, one for each turn of
 * its order. Null for a stroke with no way, one that takes chords in turn,
 * one whose order has no list a clip can hold, and one whose sound has no
 * address here: such a stroke plays as it does without the way.
 */
export function wayAudioIds(stroke: Played): number[] | null {
  const way = stroke.way
  if (!way || takesTurns(stroke)) return null
  const baseUrl = wayBaseUrl(stroke)
  if (baseUrl === undefined) return null
  let byUrl = turnsByWay.get(way)
  const known = byUrl?.get(baseUrl)
  if (known !== undefined) return known
  // Each different pass is named once, however many places it has.
  const passes = new Map<number, number | null>()
  const ids = wayPlaces(way)?.map((take) => {
    if (!passes.has(take)) passes.set(take, wayTakeSampleId(wayTakeUrl(baseUrl, { way: way.id, seed: way.seed, far: way.far, take })))
    return passes.get(take) ?? null
  })
  // A pass whose number another pass has (audio/way-takes.ts) has no audio to name: the stroke plays as written.
  const audio = ids && ids.every((id): id is number => id !== null) ? ids : null
  if (!byUrl) turnsByWay.set(way, (byUrl = new Map()))
  byUrl.set(baseUrl, audio)
  return audio
}

/**
 * The passes of ways among `held` (sample ids whose audio is kept) that no
 * stroke names: audio nobody plays, which may be let go. A pass a stroke
 * names again is rendered again, or read from where renders are kept.
 */
export function wayPassesUnnamed(strokes: readonly Played[], held: Iterable<number>): number[] {
  const named = new Set<number>()
  for (const stroke of strokes) for (const id of wayAudioIds(stroke) ?? []) named.add(id)
  return [...held].filter((id) => isWayTakeSampleId(id) && !named.has(id))
}

/** What the model reads of the sounds a station has. */
export interface WaySounds {
  /** The piece's seed: what a way set now draws from. */
  seed: number
  /**
   * The recipe of a made sound, where this station keeps the made sounds: a
   * generated sound's notes are read from it. Left out on a station that
   * has none of them (a remote), which then says where a way is set.
   */
  made?: (sampleId: number) => MadeSound | undefined
}

/** What of the sounds is read to find a stroke's notes. */
type NoteSounds = Pick<WaySounds, 'made'>

/** The notes a way is asked of, and the key they are in where that is not the white keys. */
interface Asked {
  playing: VariedPlaying
  key?: FactoryKey
}

type Named = Played & Pick<SampleRegion, 'name'>

/**
 * The notes a stroke's way reads, or why it has none to read, in a line:
 * for the menu, and for an agent that asked.
 */
function askedOf(stroke: Named, sounds: NoteSounds = {}): Asked | string {
  if (isMadeSampleId(stroke.sampleId)) return askedOfMade(stroke, sounds)
  if (!isFactorySampleId(stroke.sampleId)) return `"${stroke.name}" is audio: only a sound with notes of its own can be played a way.`
  if (takesTurns(stroke)) return `"${stroke.name}" has chords in turn: a stroke has chords in turn or a way. Put it on one chord first.`
  const baseUrl = wayBaseUrl(stroke)
  const playing = baseUrl === undefined ? undefined : wayTakeNotes(baseUrl)
  if (!playing) return `"${stroke.name}" is still arriving: its ways are listed once it is here.`
  return { playing }
}

/** The same for a stroke of a made sound: only a generated one has notes a way can read, and they are read where its recipe is kept. */
function askedOfMade(stroke: Named, sounds: NoteSounds): Asked | string {
  if (!sounds.made) return `"${stroke.name}" is a made sound, and its notes are kept on the main station: set its way there.`
  const sound = sounds.made(stroke.sampleId)
  if (!sound) return `"${stroke.name}" is no longer among the made sounds here, so there are no notes of it to read.`
  if (sound.source !== null) return `"${stroke.name}" is made from another sound's audio: only a sound with notes of its own can be played a way.`
  const asked = madeWayNotes(sound)
  if (!asked) return `"${stroke.name}" was made by hand: a way moves notes along a key, and only a generated sound or a factory sound says its key.`
  return asked
}

/** A way as the library is asked for it on these notes: How far as a share, and the key where the notes do not say theirs. */
function playingOn(asked: Asked, way: Pick<StrokeWay, 'id' | 'seed' | 'far'>): { way: string; seed: number; far: number; key?: FactoryKey } {
  return { way: way.id, seed: way.seed, far: way.far / 100, ...(asked.key ? { key: asked.key } : {}) }
}

/** The way a stroke has and the notes it reads, where both are here: null for a stroke with no way, and where its notes are not here to be read. */
function wayRead(stroke: Named, sounds: NoteSounds): { way: StrokeWay; asked: Asked } | null {
  const way = stroke.way
  const asked = way ? askedOf(stroke, sounds) : null
  return !way || !asked || typeof asked === 'string' ? null : { way, asked }
}

/** True for a stroke of a made sound that is kept here and has no notes a way can read: it was changed by hand, or is made from another sound's audio. */
function madeWithoutNotes(stroke: Named, sounds: NoteSounds): boolean {
  const sound = isMadeSampleId(stroke.sampleId) ? sounds.made?.(stroke.sampleId) : undefined
  return sound !== undefined && (sound.source !== null || madeWayNotes(sound) === null)
}

/** What the library says of a sound whose keys are hits of a kit or another sound's audio (`REFUSALS.notNotes` there), in words a person reads. */
const NOT_NOTES = 'It has no notes of its own.'

/** The library's reason a way has nothing to play, in the app's words where the library's say "take" or speak of keys. */
function inOurWords(refusal: string | undefined): string {
  if (!refusal || /\btakes?\b/i.test(refusal)) return 'Every pass of it comes out the same.'
  if (/\bkeys are not notes\b/i.test(refusal)) return NOT_NOTES
  return refusal
}

/** A row's reason without the way and the stroke it is said of: "Needs a phrase." of "Rising has nothing different to play on "Pad": Needs a phrase." */
export function reasonOf(why: string): string {
  const at = why.lastIndexOf('": ')
  return at < 0 ? why : why.slice(at + 3)
}

const nothingToPlay = (stroke: Pick<SampleRegion, 'name'>, way: string, refusal: string | undefined): string =>
  `${wayName(way)} has nothing different to play on "${stroke.name}": ${inOurWords(refusal)}`

/** A way a stroke can be given, as the menu and the tools list it. */
export interface WayChoice {
  id: string
  name: string
  /** What it does, in the library's words. */
  words: string
  /** What How far changes for it, in the library's words. */
  farWords: string
  /** Where How far stands when the way is picked, in per cent. */
  far: number
  /** How many different passes it has on this stroke's notes there. */
  passes: number
  /** Its round does not lead back into its first pass: the way was cut at eight passes, or does not come round. */
  cut: boolean
}

/** The ways a stroke can be given, family by family in the library's order; or none, and why. */
export interface WaysOffered {
  families: { id: string; name: string; ways: WayChoice[] }[]
  /** Why there is no way to pick, in a line; null where there is one. */
  why: string | null
}

/** A way of the library's table as a stroke meets it: one it can be given, or one that has nothing to play there. */
export interface WayListed extends WayChoice {
  /** What it needs of a sound, in the library's few words. */
  needs: string
  /** Why the stroke cannot be given it, in a line; null where it can. `passes` is then 0. */
  why: string | null
}

/** Every way of the library's table, family by family in its order, as one stroke meets each. */
export interface WaysListed {
  families: { id: string; name: string; ways: WayListed[] }[]
  /** Why the stroke can be given none of them, in a line; null where it can be given one. */
  why: string | null
  /**
   * True where it is the sound that no way can play, whatever is done to
   * the stroke: audio, a sound with no notes of its own, or notes no way has
   * two passes on. Another sound is then what to reach for. False for a
   * stroke that can be given a way, one with chords in turn, and one whose
   * notes are not here to be read yet.
   */
  ofSound: boolean
  /**
   * How many notes of its key the stroke's sound is lent, so that a way has
   * a chord to deal: a held sound of one note or two is lent the third, the
   * fifth and the octave above the note it stands on, where it does not
   * hold them. 0 for a sound with a chord of its own, for a phrase, and
   * where the stroke has no notes to read.
   */
  lent: number
}

/** What a sound is lent, said where a way's list is explained. */
export const LENT_WORDS = 'A sound that holds one note or two has no chord for a way to deal, so a way lends it notes of its key above its lowest note: the third, the fifth and the octave, where it does not hold them. They sound only while the stroke has a way.'

/**
 * Every way of the library's table as a stroke meets it: the ways it can be
 * given, each with how many different passes it has on the notes the stroke
 * plays (at the way's own How far and the seed a way set now would keep),
 * and the rest, each with why it has nothing to play there. A way is never
 * left out: a person looks through all of them whatever the sound. Nothing
 * is rendered.
 */
export function waysListed(stroke: Named, sounds: WaySounds): WaysListed {
  const asked = askedOf(stroke, sounds)
  const at = typeof asked === 'string' ? null : { seed: sounds.seed, ...(asked.key ? { key: asked.key } : {}) }
  const ways = WAYS.map((row): WayListed & { family: string } => {
    const listed = { id: row.id, name: row.name, family: row.family, words: row.words, farWords: row.far.words, far: clampWayFar(row.far.default * 100), needs: row.needs }
    if (typeof asked === 'string' || !at) return { ...listed, passes: 0, cut: false, why: asked as string }
    const counted = wayTakes(asked.playing, { ...at, way: row.id, far: row.far.default })
    if (counted.takes < 2) return { ...listed, passes: 0, cut: false, why: nothingToPlay(stroke, row.id, counted.refusal) }
    return { ...listed, passes: counted.takes, cut: counted.cut, why: null }
  })
  const families = WAY_FAMILIES.map((family) => ({
    id: family.id,
    name: family.name,
    ways: ways.filter((way) => way.family === family.id).map(({ family: _of, ...way }) => way),
  }))
  if (typeof asked === 'string') return { families, why: asked, ofSound: soundsOwn(stroke, sounds), lent: 0 }
  const lent = lentNotes(asked.playing, asked.key).length
  if (ways.some((way) => way.why === null)) return { families, why: null, ofSound: false, lent }
  return { families, why: noWayWhy(stroke, ways), ofSound: true, lent }
}

/** True where a stroke with no notes to read has none because of what its sound is: audio, or a made sound kept here that is cut from audio or was changed by hand. */
function soundsOwn(stroke: Named, sounds: NoteSounds): boolean {
  if (isMadeSampleId(stroke.sampleId)) return madeWithoutNotes(stroke, sounds)
  return !isFactorySampleId(stroke.sampleId)
}

/**
 * Why no way can play a stroke of a factory sound, in a line: that its keys
 * are not notes, where that is so, since it is why most ways have nothing
 * to move; the one reason every way gives, where they all give the same;
 * otherwise that the list says what each needs, since the ways ask for
 * different things.
 */
function noWayWhy(stroke: Pick<SampleRegion, 'name'>, ways: readonly Pick<WayListed, 'why'>[]): string {
  const reasons = new Set(ways.map((way) => reasonOf(way.why ?? '')))
  const said = reasons.has(NOT_NOTES) ? NOT_NOTES : reasons.size === 1 ? [...reasons][0] : ''
  if (said) return `No way can play "${stroke.name}": ${said.charAt(0).toLowerCase()}${said.slice(1)}`
  return `No way can play "${stroke.name}". The list says what each way needs.`
}

/** The list of every way as the bar draws it: what can be pressed first, then the rest under what each lacks. */
export interface WaysByPress {
  /** The ways the stroke can be given, in the table's order, and with them the way that is on. */
  can: WayListed[]
  /** The ways with nothing to play on the stroke, those that lack the same together, in the table's order. */
  held: { lacks: string; ways: WayListed[] }[]
}

/** What stands over ways that are all held for the stroke's one reason, which the line over the list gives. */
export const NOT_FOR_STROKE = 'Not for this stroke'

/**
 * Every way of a list as the bar draws it: the ways a press sets first, so
 * that what can be pressed is seen without looking through twenty rows, then
 * the others under what each lacks, in words. Where no way can be given and
 * all say the same, they stand under one plain heading: the line over the
 * list has the reason.
 */
export function waysByPress(listed: WaysListed, on: string | null = null): WaysByPress {
  const all = listed.families.flatMap((family) => family.ways)
  const can = all.filter((way) => way.why === null || way.id === on)
  const rest = all.filter((way) => way.why !== null && way.id !== on)
  const reasons = new Set(rest.map((way) => reasonOf(way.why ?? '')))
  const oneReason = listed.why !== null && (reasons.size === 1 || rest.every((way) => way.why === listed.why))
  const held: WaysByPress['held'] = []
  for (const way of rest) {
    const lacks = oneReason ? NOT_FOR_STROKE : reasonOf(way.why ?? '').replace(/\.$/, '')
    const group = held.find((each) => each.lacks === lacks)
    if (group) group.ways.push(way)
    else held.push({ lacks, ways: [way] })
  }
  return { can, held }
}

/**
 * The notes each way a stroke can be given would play on it, the first
 * `most` of its different passes, with the notes as written beside them:
 * what the pictures in the list of every way are drawn from, so that a way
 * that can be picked is seen on the stroke's own notes. At the way's own How
 * far and the seed a way set now would keep, as `waysListed` counts. Empty
 * where the stroke has no notes for a way.
 */
export function waysPlayedHere(stroke: Named, sounds: WaySounds, most: number): Map<string, { written: VariedPlaying; passes: VariedPlaying[] }> {
  const here = new Map<string, { written: VariedPlaying; passes: VariedPlaying[] }>()
  const asked = askedOf(stroke, sounds)
  if (typeof asked === 'string') return here
  for (const row of WAYS) {
    const playing = { seed: sounds.seed, ...(asked.key ? { key: asked.key } : {}), way: row.id, far: row.far.default }
    const { takes } = wayTakes(asked.playing, playing)
    if (takes < 2) continue
    here.set(row.id, { written: asked.playing, passes: Array.from({ length: Math.min(takes, most) }, (_, take) => playSound(asked.playing, { ...playing, take })) })
  }
  return here
}

/** The ways of a list a stroke can be given, as `waysOffered` answers. */
export function offeredOf(listed: WaysListed): WaysOffered {
  if (listed.why !== null) return { families: [], why: listed.why }
  const families = listed.families
    .map((family) => ({
      id: family.id,
      name: family.name,
      ways: family.ways.filter((way) => way.why === null).map(({ needs: _needs, why: _why, ...way }): WayChoice => way),
    }))
    .filter((family) => family.ways.length > 0)
  return { families, why: null }
}

/**
 * The ways a stroke can be given: every way that has two different passes or
 * more on the notes the stroke plays, at the way's own How far and the seed
 * a way set now would keep. Nothing is rendered.
 */
export function waysOffered(stroke: Named, sounds: WaySounds): WaysOffered {
  return offeredOf(waysListed(stroke, sounds))
}

/**
 * The notes a stroke's way plays, one playing for each of its different
 * passes as its pips stand (the order its list first comes to them), with
 * the notes as written beside them: what a picture of the way is drawn from.
 * Null for a stroke with no way, where its notes are not here to be read,
 * and where the way has nothing different to play on them now.
 */
export function wayPassesPlayed(stroke: Named, sounds: NoteSounds = {}): { written: VariedPlaying; passes: VariedPlaying[] } | null {
  const read = wayRead(stroke, sounds)
  if (!read) return null
  const { way, asked } = read
  const places = wayTurns(stroke)
  if (!places) return null
  const playing = playingOn(asked, way)
  if (wayTakes(asked.playing, playing).takes < 2) return null
  return { written: asked.playing, passes: [...passNumbers(places).keys()].map((take) => playSound(asked.playing, { ...playing, take })) }
}

/**
 * What a stroke's own way has to play on its notes as they are now: how many
 * different passes, and in a line why where that is fewer than two (also
 * where its made sound has no notes for a way any longer). Null where the
 * notes are not here to be read, and for a stroke with no way.
 */
export function wayNow(stroke: Named, sounds: NoteSounds = {}): { passes: number; why: string | null } | null {
  const read = wayRead(stroke, sounds)
  if (!read) {
    // A made sound that is here and has no notes for a way any longer plays the sound itself on every pass.
    const why = stroke.way && madeWithoutNotes(stroke, sounds) ? askedOf(stroke, sounds) : null
    return typeof why === 'string' ? { passes: 0, why: `${why} It plays as it does without the way.` } : null
  }
  const { way, asked } = read
  const counted = wayTakes(asked.playing, playingOn(asked, way))
  if (counted.takes >= 2) return { passes: counted.takes, why: null }
  return { passes: 0, why: `${nothingToPlay(stroke, way.id, counted.refusal)} It plays as it does without the way.` }
}

/**
 * The amounts of How far a stroke's way is offered, as cells: the amounts
 * among `WAY_FAR_STOPS` at which the way has two different passes or more,
 * where neighbouring amounts that give the same passes are one cell at the
 * lower. The cell that holds the stroke's amount is lit. Empty where there
 * are fewer than two cells: there is then nothing to choose.
 */
export function wayFarCells(stroke: Named, sounds: NoteSounds = {}): { far: number; lit: boolean }[] {
  const read = wayRead(stroke, sounds)
  if (!read) return []
  const { way, asked } = read
  // What the way plays at each amount, as one string: the same string is the same passes.
  const plays = WAY_FAR_STOPS.map((far) => {
    const playing = playingOn(asked, { ...way, far })
    const { takes } = wayTakes(asked.playing, playing)
    if (takes < 2) return null
    return Array.from({ length: takes }, (_, take) => soundNotesKey(playSound(asked.playing, { ...playing, take }))).join('|')
  })
  const cells: { far: number; upTo: number }[] = []
  plays.forEach((played, stop) => {
    if (played === null) return
    const before = stop > 0 && plays[stop - 1] === played ? cells[cells.length - 1] : undefined
    const upTo = stop + 1 < WAY_FAR_STOPS.length ? WAY_FAR_STOPS[stop + 1] : 101
    if (before) before.upTo = upTo
    else cells.push({ far: WAY_FAR_STOPS[stop], upTo })
  })
  if (cells.length < 2) return []
  return cells.map((cell) => ({ far: cell.far, lit: way.far >= cell.far && way.far < cell.upTo }))
}

/** What a stroke's menu and the bottom bar show of its way: the answers above, read together. */
export interface WayShown {
  /** Every way of the table as the stroke meets it, also the ones with nothing to play there (`waysListed`). */
  all: WaysListed
  /** The ways the stroke can be given, family by family; or none, and why (`waysOffered`). */
  offered: WaysOffered
  /** What the stroke's own way has to play on its notes as they are now (`wayNow`): null for a stroke with no way, and where its notes are not here to be read. */
  now: { passes: number; why: string | null } | null
  /** The amounts of How far the stroke's way is offered, with the one that holds its amount lit (`wayFarCells`): empty where there is nothing to choose. */
  far: { far: number; lit: boolean }[]
}

export function wayShown(stroke: Named, sounds: WaySounds): WayShown {
  const all = waysListed(stroke, sounds)
  return { all, offered: offeredOf(all), now: wayNow(stroke, sounds), far: wayFarCells(stroke, sounds) }
}

/** A number for a way under a seed, so the listed ways have an order that the seed draws. */
function rank(seed: number, id: string): number {
  let hash = 0x811c9dc5 ^ seed
  for (let index = 0; index < id.length; index += 1) hash = Math.imul(hash ^ id.charCodeAt(index), 0x01000193)
  return hash >>> 0
}

/**
 * The next of the listed ways after the one that is on, in an order drawn
 * from the piece's seed: never the one that is on, and asked again and again
 * it goes through every listed way before it comes back to one. Undefined
 * where there is no other way to give.
 */
export function anotherWay(listed: readonly string[], seed: number, on: string | undefined): string | undefined {
  const order = [...listed].sort((a, b) => rank(seed, a) - rank(seed, b) || a.localeCompare(b))
  const others = order.filter((id) => id !== on)
  if (others.length === 0) return undefined
  const at = on === undefined ? -1 : order.indexOf(on)
  return at < 0 ? order[0] : order[(at + 1) % order.length]
}

/** How many passes of ways the strokes hold between them: each different set once, however many strokes share it. */
export function wayPassesInUse(strokes: readonly Pick<SampleRegion, 'sampleId' | 'variant' | 'chords' | 'way'>[]): number {
  const sets = new Map<string, number>()
  for (const stroke of strokes) {
    const way = stroke.way
    if (!way) continue
    const set = `${wayBaseAudio(stroke)} ${way.id} ${way.seed} ${way.far}`
    sets.set(set, Math.max(sets.get(set) ?? 0, way.takes))
  }
  let passes = 0
  for (const takes of sets.values()) passes += takes
  return passes
}

type Counted = Pick<SampleRegion, 'sampleId' | 'variant' | 'chords' | 'way'>

/**
 * Why a change to the strokes cannot be made for the passes of ways it asks
 * for, in a line, or null where it can: the piece holds `MAX_WAY_PASSES` of
 * them, and a change may not take it further past that than it is.
 */
export function wayPassesRefusal(before: readonly Counted[], after: readonly Counted[]): string | null {
  if (wayPassesInUse(after) <= Math.max(MAX_WAY_PASSES, wayPassesInUse(before))) return null
  return `The piece holds as many passes of ways as it may (${MAX_WAY_PASSES}): remove a way from another stroke first.`
}

/**
 * Why a stroke with a way cannot be given these chords, in a line, or null
 * where it can: one chord and a way go together, chords in turn and a way do
 * not.
 */
export function wayChordsRefusal(stroke: Pick<SampleRegion, 'name' | 'way'>, chords: SampleRegion['chords']): string | null {
  return takesTurns({ chords }) ? wayTurnsRefusal(stroke) : null
}

/** The same for chords in turn that are still to be drawn or picked: why a stroke with a way takes none, or null for a stroke with no way. */
export function wayTurnsRefusal(stroke: Pick<SampleRegion, 'name' | 'way'>): string | null {
  if (!stroke.way) return null
  return `"${stroke.name}" is played ${wayName(stroke.way.id)}: a stroke has a way or chords in turn. It can be put on one chord.`
}

/**
 * A stroke's way counted anew on the notes the stroke now plays: after it
 * was given another variant, or put on another chord. The stroke with the
 * count and the round the way gives there; or with the way taken off, and a
 * line that says so, where fewer than two different passes are left. A
 * stroke with no way, and one whose notes are not here to be read, comes
 * back as it is.
 */
export function wayRecounted<Stroke extends Named>(stroke: Stroke, sounds: NoteSounds = {}): { stroke: Stroke; off: string | null } {
  const read = wayRead(stroke, sounds)
  if (!read) return { stroke, off: null }
  const { way, asked } = read
  const counted = wayTakes(asked.playing, playingOn(asked, way))
  if (counted.takes < 2) {
    return { stroke: withWay(stroke, undefined), off: `"${stroke.name}" is no longer played ${wayName(way.id)}: on its new notes the way has fewer than two different passes.` }
  }
  const next = { ...way, takes: counted.takes, round: [...counted.round] }
  return { stroke: sameWay(way, next) ? stroke : withWay(stroke, next), off: null }
}

/** A stroke whose way was taken off because its new notes leave it fewer than two different passes, and the line that says so. */
export interface WayOff {
  strokeId: string
  name: string
  says: string
}

/**
 * Strokes of the piece that were given other notes (another variant, another
 * one chord), each with its way counted anew on them (`wayRecounted`): which
 * take the change, as they then are, which lost their way to it and the line
 * for each, and which do not take it because the piece would hold more
 * passes of ways than it may. The ones named first are given first. A stroke
 * with no way is given as it came. `strokes` are the piece's; `changed` are
 * strokes of it as the change would leave them.
 */
export function strokesRecounted(
  strokes: readonly SampleRegion[],
  changed: readonly SampleRegion[],
  sounds: NoteSounds = {},
): { given: SampleRegion[]; off: WayOff[]; refused: WayRefused[] } {
  let now = [...strokes]
  const given: SampleRegion[] = []
  const off: WayOff[] = []
  const refused: WayRefused[] = []
  for (const to of changed) {
    if (!now.some((each) => each.id === to.id)) continue
    const counted = wayRecounted(to, sounds)
    const after = now.map((each) => (each.id === to.id ? counted.stroke : each))
    const full = counted.stroke.way ? wayPassesRefusal(now, after) : null
    if (full) {
      refused.push({ strokeId: to.id, name: to.name, why: full })
      continue
    }
    if (counted.off) off.push({ strokeId: to.id, name: to.name, says: counted.off })
    now = after
    given.push(counted.stroke)
  }
  return { given, off, refused }
}

/** What is asked of a stroke's way: each part that is said is set, and the rest stays. */
export interface WayAsk {
  /** A way's id; `ANOTHER_WAY` for the next of the listed ways; null for none. Left out, the stroke's way stays. */
  way?: string | null
  /** How far, in per cent. Left out with a new way, the way's own. */
  far?: number
  order?: WayOrder
  /** How many passes of the lane a place of the order lasts. */
  holds?: number
  /** What the way draws from. Left out with a new way, the piece's seed. */
  seed?: number
}

/** A stroke that was not given the way asked for it, and why. */
export type WayRefused = ChordsRefused

/**
 * A way for strokes of the piece: which strokes take it, as they then are,
 * and which do not and why. A new way comes at its own How far, In turn,
 * each place one pass long; on a stroke that has a way already the order and
 * the length of a place stay, and How far goes to the new way's own. The
 * notes are read, and the passes counted, only where the way, How far or the
 * seed is said: a change of the order or of how long a place lasts is made
 * from the word alone. A stroke takes no way where its sound has no notes to
 * read, where it takes chords in turn, where the way has fewer than two
 * different passes there, and where the piece would hold more passes of ways
 * than it may (`MAX_WAY_PASSES`): the ones asked first are given first.
 * `strokes` are the piece's.
 */
export function strokesGivenWay(
  strokes: readonly SampleRegion[],
  ids: readonly string[],
  ask: WayAsk,
  sounds: WaySounds,
): { given: SampleRegion[]; refused: WayRefused[] } {
  let now = [...strokes]
  const given: SampleRegion[] = []
  const refused: WayRefused[] = []
  for (const id of ids) {
    const stroke = now.find((each) => each.id === id)
    if (!stroke) continue
    const refuse = (why: string) => refused.push({ strokeId: id, name: stroke.name, why })
    const take = (next: SampleRegion) => {
      now = now.map((each) => (each.id === id ? next : each))
      given.push(next)
    }
    const has = stroke.way
    if (ask.way === null) {
      if (has) take(withWay(stroke, undefined))
      else refuse(`"${stroke.name}" has no way on it.`)
      continue
    }
    if (ask.way === undefined && !has) {
      refuse(`"${stroke.name}" has no way yet: say which way first.`)
      continue
    }
    let next: StrokeWay
    // The notes are read for a way, How far or a seed; not for the order or the length of a place.
    const read = !has || ask.way !== undefined || ask.far !== undefined || ask.seed !== undefined
    if (has && !read) {
      // The order and the length of a place: the same passes, laid another way.
      next = { ...has, order: ask.order ?? has.order, holds: clampWayHolds(ask.holds ?? has.holds) }
    } else {
      const asked = askedOf(stroke, sounds)
      if (typeof asked === 'string') {
        refuse(asked)
        continue
      }
      let wayId = ask.way ?? has?.id
      if (ask.way === ANOTHER_WAY) {
        const offered = waysOffered(stroke, sounds)
        if (offered.why !== null) {
          refuse(offered.why)
          continue
        }
        const listed = offered.families.flatMap((family) => family.ways.map((way) => way.id))
        wayId = anotherWay(listed, sounds.seed, has?.id)
        if (wayId === undefined) {
          refuse(`"${stroke.name}" has no other way to be played: ${wayName(listed[0])} is the only one with two different passes on it.`)
          continue
        }
      }
      const row = wayId === undefined ? undefined : wayRow(wayId)
      if (!row) {
        refuse(`There is no way "${String(wayId)}".`)
        continue
      }
      const other = !has || has.id !== row.id
      const seed = ask.seed !== undefined ? whole(ask.seed, 0) : other ? whole(sounds.seed, 0) : has.seed
      const far = ask.far !== undefined ? clampWayFar(ask.far) : other ? clampWayFar(row.far.default * 100) : has.far
      const counted = wayTakes(asked.playing, playingOn(asked, { id: row.id, seed, far }))
      if (counted.takes < 2) {
        refuse(nothingToPlay(stroke, row.id, counted.refusal))
        continue
      }
      next = {
        id: row.id,
        seed,
        far,
        order: ask.order ?? has?.order ?? DEFAULT_WAY_ORDER,
        holds: clampWayHolds(ask.holds ?? has?.holds ?? 1),
        takes: counted.takes,
        round: [...counted.round],
      }
    }
    if (sameWay(has, next)) {
      refuse(`"${stroke.name}" is played that way already.`)
      continue
    }
    if (wayPlaces(next) === null) {
      refuse(`${wayOrderName(next.order)} of ${wayName(next.id)} is longer than the ${MAX_CLIP_TURNS} turns a stroke holds: pick another order.`)
      continue
    }
    const after = withWay(stroke, next)
    // A stroke whose passes had no audio here before (its sound is not known to this station) is left to the word.
    if (wayAudioIds(after) === null && (read || wayAudioIds(stroke) !== null)) {
      refuse(`A pass of ${wayName(next.id)} on "${stroke.name}" has a number another pass in this browser has: set another How far, or reload the page.`)
      continue
    }
    const full = wayPassesRefusal(now, now.map((each) => (each.id === id ? after : each)))
    if (full) {
      refuse(full)
      continue
    }
    take(after)
  }
  return { given, refused }
}

/**
 * A way asked for one stroke as the tool that sets it is called
 * (set_stroke_way): what a remote station sends its main station.
 */
export function wayAskArgs(strokeId: string, ask: WayAsk): Record<string, unknown> {
  return {
    strokeIds: [strokeId],
    ...(ask.way === undefined ? {} : { way: ask.way ?? NO_WAY }),
    ...(ask.far === undefined ? {} : { far: clampWayFar(ask.far) / 100 }),
    ...(ask.order === undefined ? {} : { order: ask.order }),
    ...(ask.holds === undefined ? {} : { holds: clampWayHolds(ask.holds) }),
    ...(ask.seed === undefined ? {} : { seed: ask.seed }),
  }
}

/**
 * Why a stroke was left as it was, read from what the tool that sets a way
 * answered on the main station: null where the stroke took the way, and for
 * an answer that does not name it.
 */
export function wayAnswerWhy(answer: unknown, strokeId: string): string | null {
  const unchanged = typeof answer === 'object' && answer !== null ? (answer as { unchanged?: unknown }).unchanged : undefined
  if (!Array.isArray(unchanged)) return null
  for (const each of unchanged as unknown[]) {
    if (typeof each !== 'object' || each === null) continue
    const { strokeId: id, why } = each as { strokeId?: unknown; why?: unknown }
    if (id === strokeId && typeof why === 'string') return why
  }
  return null
}

const passesOf = (n: number): string => (n === 1 ? 'each for one pass' : `each for ${n} passes`)

/**
 * A stroke's way in a line that passes: "Leave one out: 4 different passes,
 * In turn, each for one pass", or that it plays the same on every pass.
 */
export function wayLine(stroke: Pick<SampleRegion, 'way'>): string {
  const way = stroke.way
  if (!way) return 'no way: the same notes on every pass'
  return `${wayName(way.id)}: ${way.takes} different passes, ${wayOrderName(way.order)}, ${passesOf(way.holds)}`
}

/** A stroke's way in a sentence, for the Info view; empty for a stroke with none. */
export function waySentence(stroke: Pick<SampleRegion, 'way'>): string {
  const way = stroke.way
  if (!way) return ''
  return `It is played ${wayName(way.id)}: ${way.takes} different passes, ${wayOrderName(way.order)}, ${passesOf(way.holds)} of its lane.`
}

/** What a place lasting `holds` passes means, in a sentence: the Info text of a Holds cell. */
export function wayHoldsWords(holds: number): string {
  return holds === 1
    ? 'Each place of the order lasts one pass of the stroke\'s lane: the stroke plays another of its different passes every time round.'
    : `Each place of the order lasts ${holds} passes of the stroke's lane before the next one comes.`
}
