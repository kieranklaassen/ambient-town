// The paint field: strokes of sound on the timeline. Every edit here is a
// commit to the arrangement, one undo step per call, exactly as a drag or a
// key press is.

import { seededRandom } from '@kieranklaassen/live-mix'

import { VARY_KINDS, VARY_STEP, factorySample, keepsTime, variantChanges, variantOf, type VaryAmounts } from '@/audio/factory-sounds'
import { strokeAudio } from '@/audio/way-takes'
import { factoryShift } from '@/audio/generated-sounds'
import { LOOP_LENGTH_SEC } from '@/audio/live-engine'
import { clampChance, soundPasses, soundingPasses } from '@/audio/passes'
import { MAX_LOOP_LENGTH_SEC } from '@/audio/tempo'
import { CLEAN_VIBE, VIBES, type VibeSetting } from '@/audio/vibes'
import {
  DEPTH_FAR_HZ,
  DEPTH_LEVEL_DB,
  DEPTH_ROWS,
  PAN_WEAVE_ROWS,
  strokePlace,
} from '@/pages/live/paint-depth'
import { PAINT_TOOLS, type PaintTool } from '@/pages/live/paint-tools'
import { AGE_FADE_DB_PER_ROW, AGE_ROWS, passesLeft } from '@/pages/live/stroke-age'
import { loopOfferFor } from '@/pages/live/loop-offer'
import { MERGE_LIES_OVER, MERGE_SET_BACK } from '@/pages/live/stroke-merge'
import {
  CHORD_PASS_CHOICES,
  CHORD_STEP_RANGE,
  DEFAULT_CHORD_PASSES,
  MAX_CHORD_PASSES,
  MAX_STROKE_CHORDS,
  chordChoices,
  chordNameOf,
  chordStepOnPass,
  chordStepWords,
  chordsRefusal,
  cleanChords,
  randomChords,
  sameChords,
  strokeAudioIds,
  strokesGivenChords,
  takesTurns,
  withChords,
  type StrokeChords,
  MAX_CHORD_SOUNDS,
} from '@/pages/live/stroke-chords'
import {
  PART_SHORTEST,
  carryLifted,
  carveRange,
  changeRange,
  cropRange,
  duplicateRange,
  endsWithLoop,
  liftRange,
  partBoxes,
  rangeOf,
  removeRange,
  type GaveWay,
  type StrokeRange,
} from '@/pages/live/stroke-range'
import { marksOnPass } from '@/pages/live/stroke-pass-marks'
import { SPLIT_SHORTEST, splitAsides, splitHeld, splitStrokesAt } from '@/pages/live/stroke-split'
import {
  MAX_PASS_CELLS,
  PASSES_AHEAD,
  cellLine,
  cellPlays,
  passCells,
  keptPlays,
  playsAsWhenAsked,
  soundsAsWhenAsked,
  stayOf,
  strokeMoves,
  strokeOnPass,
  strokeSoundsNow,
  strokesGivenStay,
  withStay,
} from '@/pages/live/stroke-passes'
import { strokesVariedAgain } from '@/pages/live/stroke-variants'
import {
  ANOTHER_WAY,
  NO_WAY,
  MAX_WAY_HOLDS,
  MAX_WAY_PASSES,
  WAY_HOLD_CHOICES,
  WAY_ORDERS,
  sameWay,
  strokesGivenWay,
  strokesRecounted,
  wayChordsRefusal,
  wayTurnsRefusal,
  wayMoves,
  wayName,
  offeredOf,
  wayNow,
  waysListed,
  withWay,
  type WayAsk,
  type WaySounds,
  type WayOrder,
} from '@/pages/live/stroke-ways'
import {
  MIN_CLIP_SEC,
  clipEndSec,
  clipPhaseSec,
  duplicateClip,
  eraseSpan,
  freeRow,
  fromTheTop,
  heldToSound,
  isClipLooping,
  moveClip,
  moveClipRows,
  passLengthSec,
  reverseClip,
  rowLimit,
  settledPhase,
  setClipGain,
  setFadeIn,
  setFadeOut,
} from '@/pages/live/timeline-clips'
import {
  DEFAULT_STROKE_ROWS,
  MAX_STROKE_ROWS,
  ROOM_ROWS,
  SNAP_SEC,
  STROKE_GAIN_MAX_DB,
  STROKE_GAIN_MIN_DB,
  clampRows,
  createRegionId,
  createSampleRegion,
  gridSec,
  snapInsideSec,
  snapLengthSec,
  type AutomationPoint,
  type SampleRegion,
} from '@/pages/live/timeline-model'

import type { AgentHost, SoundEntry } from '../host'
import {
  NO_ARGUMENTS,
  boolean,
  choice,
  fail,
  integer,
  list,
  number,
  object,
  round,
  string,
  type AgentTool,
} from '../tool'
import {
  LOOP_OFFER_HINT,
  NOTHING_SOUNDS,
  PASS_MAX,
  SOUND_ID,
  VARY_OFF_ON_REMOTE,
  describeLoopOffer,
  describeVibe,
  isHeard,
  needEngine,
  paintSound,
  remoteOf,
  samePiece,
  stillThere,
  variantToLayHere,
  withinLoop,
} from './shared'

const STROKE_ID = string('A stroke id from list_strokes or add_strokes.')

const AUTOMATION = list(
  'Level automation across the stroke: points of [position, level], position 0 (its start) to 1 (its end) in ascending order, level 0 (silent) to 1 (full). Empty plays it flat.',
  { type: 'array', items: { type: 'number', minimum: 0, maximum: 1 }, minItems: 2, maxItems: 2 },
  { maxItems: 64 },
)

/** A stroke that never sounds is a muted one; a chance starts above that. */
const CHANCE_MIN = 0.05

/** How many passes ahead a stroke left to chance is told about. */
const PASSES_TOLD = 16

/** How many times random chords are drawn for a stroke before it keeps the ones it has (set_stroke_chords). */
const RANDOM_DRAWS = 8

export const STROKE_FIELDS = {
  startSec: number('Where it starts on the timeline, in seconds from 0 up to the loop\'s length (loopLengthSec).', {
    minimum: 0,
    maximum: MAX_LOOP_LENGTH_SEC,
  }),
  durationSec: number(
    'How long it sounds. Longer than the sound and it repeats; shorter and it is cut. Left out, a new stroke is one pass of the sound. A sound that keeps time and ends (ends in list_sounds: a fill, a rise) is not repeated: a stroke of it asked for longer ends with the sound, and comes back with that length.',
    { minimum: MIN_CLIP_SEC, maximum: MAX_LOOP_LENGTH_SEC },
  ),
  row: integer(
    'The top row it sits on, 0 at the top. The field has depth: a lower row plays further away (quieter, duller, off to a side, deeper in the room), by as much as set_depth says.',
    { minimum: 0 },
  ),
  rows: integer(`Brush size, 1 to ${MAX_STROKE_ROWS} rows: a thicker stroke plays louder (default ${DEFAULT_STROKE_ROWS}).`, {
    minimum: 1,
    maximum: MAX_STROKE_ROWS,
  }),
  offsetSec: number(
    "Where in the sound playback enters, in seconds (default 0); a longer stroke repeats the sound from there. Set without phaseSec, it drops the stroke's phaseSec.",
    { minimum: 0 },
  ),
  phaseSec: number(
    'How far into its first repeat the stroke begins, in seconds (default 0): what the piece after a cut inside a repeat has. It comes round to offsetSec. Kept only while the stroke repeats; else it is added to offsetSec.',
    { minimum: 0 },
  ),
  gainDb: number(
    `The stroke's own level in dB, ${STROKE_GAIN_MIN_DB} to ${STROKE_GAIN_MAX_DB} (default 0): the line across the stroke, and Level in the toolbar. It adds to what the brush size and the row give, and the stroke's waveform is drawn smaller the lower it is. The level of a whole sound is its mixer strip (set_sound_mix).`,
    { minimum: STROKE_GAIN_MIN_DB, maximum: STROKE_GAIN_MAX_DB },
  ),
  fadeInSec: number('Fade in, in seconds.', { minimum: 0 }),
  fadeOutSec: number('Fade out, in seconds.', { minimum: 0 }),
  muted: boolean('A muted stroke stays on the field and is left out of playback.'),
  reversed: boolean(
    'Play the sound backwards. A stroke turned round plays what it played, the other way: one that repeats begins as far short of the top as it ended into a repeat (phaseSec changes), unless offsetSec or phaseSec is given with it; one that repeats from an offsetSec plays a part as long, that much earlier.',
  ),
  chance: number(
    `How often it sounds: its chance on each pass of the loop, ${CHANCE_MIN} to 1 (default 1, every pass). At 0.67 it sounds on about two passes in three and sits the others out, whole. Which passes those are is drawn from the piece's seed (set_seed), so they are the same every time; Sounds in the toolbar, which offers 3 in 4, 2 in 3, 1 in 2, 1 in 3 and 1 in 4. Several strokes with a chance make a loop that never plays twice the same way, and still plays back exactly.`,
    { minimum: CHANCE_MIN, maximum: 1 },
  ),
  automation: AUTOMATION,
}

export type StrokeFields = Partial<{
  startSec: number
  durationSec: number
  row: number
  rows: number
  offsetSec: number
  phaseSec: number
  gainDb: number
  fadeInSec: number
  fadeOutSec: number
  muted: boolean
  reversed: boolean
  chance: number
  automation: [number, number][]
}>

export function describeStroke(stroke: SampleRegion) {
  return {
    strokeId: stroke.id,
    soundId: stroke.sampleId,
    name: stroke.name,
    startSec: round(stroke.startSec),
    durationSec: round(stroke.durationSec),
    endSec: round(clipEndSec(stroke)),
    row: stroke.row,
    rows: stroke.rows,
    ...(stroke.gainDb !== 0 ? { gainDb: stroke.gainDb } : {}),
    ...(stroke.offsetSec > 0 ? { offsetSec: round(stroke.offsetSec) } : {}),
    ...(clipPhaseSec(stroke) > 0 ? { phaseSec: round(clipPhaseSec(stroke)) } : {}),
    ...(stroke.fadeInSec > 0 ? { fadeInSec: round(stroke.fadeInSec) } : {}),
    ...(stroke.fadeOutSec > 0 ? { fadeOutSec: round(stroke.fadeOutSec) } : {}),
    ...(stroke.muted ? { muted: true } : {}),
    ...(stroke.reversed ? { reversed: true } : {}),
    ...(stroke.automation.length > 0
      ? { automation: stroke.automation.map(([t, value]) => [round(t), round(value)]) }
      : {}),
    ...(isClipLooping(stroke) ? { repeats: true } : {}),
    ...(stroke.sourceDurationSec == null ? { soundNotDecodedYet: true } : {}),
    ...describeVariant(stroke),
  }
}

/**
 * Which variant of its sound a stroke plays: the seed it was drawn with, how
 * far it is from the sound in each kind, in per cent, and what that comes to:
 * the chord it is on (steps along the scale from the sound's own, -2 a third
 * down), how fast it is played against the sound, how many notes rest.
 */
function describeVariant(stroke: SampleRegion) {
  const variant = stroke.variant === undefined ? null : variantOf(stroke.variant)
  if (!variant || stroke.variant === undefined) return {}
  const does = variantChanges(stroke.variant)
  const plays = does && {
    ...(does.chordSteps !== 0 ? { chordSteps: does.chordSteps } : {}),
    ...(does.octaves > 0 ? { notesAnOctaveAway: does.octaves } : {}),
    ...(does.rate !== 1 ? { speed: does.rate } : {}),
    ...(does.rests > 0 ? { rests: does.rests } : {}),
    ...(does.swaps > 0 ? { notesSwapped: does.swaps * 2 } : {}),
    ...(does.laterSec > 0 ? { takenUpLaterSec: round(does.laterSec) } : {}),
  }
  return { variant: { seed: variant.seed, ...variant.amounts, ...(plays && Object.keys(plays).length > 0 ? { plays } : {}) } }
}

/**
 * The strokes a new one is counted with when its variant is chosen: those on
 * the field and the ghosts that wait, each of which has its variant already.
 * So a stroke laid while ghosts wait takes none of theirs while the pool has room.
 */
export function laidAndOffered(host: AgentHost): SampleRegion[] {
  return [...host.arrangement.strokes, ...host.proposals.snapshot.waiting.map((proposal) => proposal.stroke)]
}

/**
 * Waits until the variants these strokes play have their audio: a stroke an
 * agent lays, a ghost it proposes and a sketch it fills are there when they
 * can sound. One that cannot be rendered is left to the page, as a sound is.
 */
export async function variantsRendered(
  host: AgentHost,
  strokes: readonly (Pick<SampleRegion, 'variant' | 'url'> & Partial<Pick<SampleRegion, 'sampleId' | 'chords' | 'stay' | 'way'>>)[],
): Promise<void> {
  if (!host.engine()) return
  // A stroke that takes chords in turn plays one audio for each (stroke-chords.ts): all of them, where its sound is said,
  // or the one of the pass it stays on (stroke-passes.ts). One played a way plays each pass of the way (stroke-ways.ts).
  const wanted = new Map(
    strokes.flatMap((stroke) => {
      const ids = stroke.sampleId === undefined ? (stroke.variant === undefined ? [] : [stroke.variant]) : strokeAudioIds({ ...stroke, sampleId: stroke.sampleId })
      return ids.filter((id) => id !== stroke.sampleId).map((id) => [id, stroke] as const)
    }),
  )
  // The passes of ways among them are being made for this call until its turn has ended: the tool gives its strokes
  // what was rendered right after this resolves, and a pass no stroke names by then is let go of.
  const passesDone = host.makingPasses?.(strokes.flatMap((stroke) => (stroke.sampleId === undefined ? [] : [{ ...stroke, sampleId: stroke.sampleId }])))
  try {
    await Promise.all(
      [...wanted].map(([audio, stroke]) => {
        // Where its sound is not said the audio is the stroke's variant: any sound's id but that one will do.
        const from = strokeAudio({ sampleId: stroke.sampleId ?? NaN, url: stroke.url }, audio)
        return from ? host.loadSample(audio, from.url).catch(() => null) : null
      }),
    )
  } finally {
    if (passesDone) setTimeout(passesDone, 0)
  }
}

/**
 * The chords a stroke takes in turn (set_stroke_chords): each as steps along
 * the key from its sound's own chord, with its name in the piece's key, how
 * many passes each lasts, and the one it is on in the pass that is playing.
 * Nothing for a stroke that stays on one chord of its own.
 */
function describeChords(stroke: SampleRegion, pass: number, shift: number) {
  if (!stroke.chords) return {}
  const named = (step: number) => chordNameOf(stroke.sampleId, step, shift) ?? chordStepWords(step)
  return {
    chords: {
      steps: [...stroke.chords.steps],
      names: stroke.chords.steps.map(named),
      ...(stroke.chords.steps.length > 1 ? { everyPasses: stroke.chords.every, onThisPass: named(chordStepOnPass(stroke, pass)) } : {}),
    },
  }
}

/** What the ways model reads of this station: the piece's seed, and the recipes of the made sounds, where a generated sound's notes are. */
function waySounds(host: AgentHost): WaySounds {
  return { seed: host.arrangement.snapshot.seed, made: (sampleId) => host.made.sound(sampleId) }
}

/**
 * The way a stroke is played (set_stroke_way): the way's id and name, the
 * seed it draws from, how far it goes (0 to 1), the order its different
 * passes come in, how many passes of the lane a place of that order lasts,
 * and how many different passes it has. Nothing for a stroke with no way.
 */
function describeWay(stroke: SampleRegion) {
  const way = stroke.way
  if (!way) return {}
  return {
    way: { way: way.id, name: wayName(way.id), seed: way.seed, far: round(way.far / 100, 2), order: way.order, holdsPasses: way.holds, passes: way.takes },
  }
}

const STAYS_SAYS = 'It plays this on every pass and sits none out.'
const STAYS_CHANCE_SAYS = 'chance and soundsOnPasses are what it does once it moves again (set_stroke_stay with stay false).'

/**
 * What a stroke that stays on a pass plays there (set_stroke_stay): the
 * chord's name, which of its different passes for a stroke played a way, or
 * "plays" for a stroke with neither. A stroke that takes chords in turn, or
 * is played a way, also names the pass, as the screen numbers it, inside one
 * round of its list; one that is left to chance alone plays the same
 * whenever it sounds, and has no pass to name. Nothing for a stroke that
 * moves from pass to pass, or has nothing that moves.
 */
function describeStay(stroke: SampleRegion, shift: number) {
  const kept = stayOf(stroke)
  const plays = keptPlays(stroke)
  if (kept === undefined || !plays) return {}
  // A stroke left to chance still says its chance and the passes it sounds on: those are for when it moves again.
  const says = stroke.chance < 1 ? `${STAYS_SAYS} ${STAYS_CHANCE_SAYS}` : STAYS_SAYS
  return { stays: { ...(takesTurns(stroke) || wayMoves(stroke) ? { pass: kept + 1 } : {}), plays: cellPlays(plays, stroke.sampleId, shift), says } }
}

/**
 * What a stroke left to chance does: on the pass that is playing, and on the
 * first passes of the piece. `pass` is the pass its sound is on, which for a
 * sound whose lane has a length of its own is that lane's. A stroke that
 * stays on a pass sounds on every pass; the passes it is told are the ones
 * it sounds on once it moves again.
 */
function describeChance(stroke: SampleRegion, pass: number, seed: number) {
  if (stroke.chance >= 1) return {}
  return {
    chance: round(stroke.chance),
    soundsThisPass: strokeSoundsNow(stroke, pass, seed),
    soundsOnPasses: soundingPasses(stroke, seed, PASSES_TOLD),
  }
}

/** The counted pass each stroke's lane is on, 0 the first: the loop's, or its sound's own where its lane has a length of its own. */
function lanePassIn(host: AgentHost): (stroke: SampleRegion) => number {
  const { pass, elapsedSec } = host.state()
  const passes = soundPasses(host.arrangement.snapshot.sounds, pass, elapsedSec)
  return (stroke) => passes.get(stroke.sampleId) ?? pass
}

/**
 * What the field draws of a stroke's passes (pages/live/stroke-pass-marks.ts):
 * nothing for a stroke of a recording; for one played from notes how many
 * different passes it has, 1 where it plays the same every pass; and where
 * they differ which one sounds on the pass that is playing and which comes
 * next, counted from 1 as its pips stand, left to right.
 */
function describePasses(stroke: SampleRegion, pass: number): { differentPasses?: { count: number; sounding?: number; next?: number } } {
  const shown = marksOnPass(stroke, pass)
  if (!shown) return {}
  if (shown.next === null) return { differentPasses: { count: shown.count } }
  return { differentPasses: { count: shown.count, sounding: shown.on + 1, next: shown.next + 1 } }
}

/**
 * A stroke as the tools hand it over: what it is, where its row puts it in
 * the depth of the field, what a chance does to it, and what it stays on
 * where it stays on a pass. A stroke in front, or any stroke on a flat field,
 * has no place to speak of. While the piece ages its strokes, each also says
 * how many more times the loop comes round before it is gone if nobody
 * touches it.
 */
export function describeIn(host: AgentHost) {
  const { depth, seed, age } = host.arrangement.snapshot
  // A sound whose lane has a length of its own counts that lane's passes.
  const lanePass = lanePassIn(host)
  return (stroke: SampleRegion) => {
    const place = strokePlace(stroke, depth)
    const lasts = age > 0 ? { passesLeft: passesLeft(stroke, age) } : {}
    const on = lanePass(stroke)
    const shift = factoryShift(host.state().scale)
    const described = {
      ...describeStroke(stroke),
      ...describeChords(stroke, on, shift),
      ...describeWay(stroke),
      ...describeStay(stroke, shift),
      ...describePasses(stroke, on),
      ...describeChance(stroke, on, seed),
      ...lasts,
    }
    if (place.depth <= 0) return described
    return {
      ...described,
      place: {
        levelDb: place.levelDb,
        pan: place.pan,
        ...(place.lowpassHz === null ? {} : { lowpassHz: place.lowpassHz }),
        ...(place.spaceDb === null ? {} : { roomSendDb: place.spaceDb }),
      },
    }
  }
}

function findStroke(host: AgentHost, strokeId: string): SampleRegion {
  return (
    host.arrangement.strokes.find((stroke) => stroke.id === strokeId) ??
    fail(`There is no stroke "${strokeId}". Call list_strokes for the ids there are.`)
  )
}

/** What select_span and edit_span take: two times, and the strokes between them that are meant. */
interface SpanArgs {
  fromSec: number
  toSec: number
  strokeIds?: string[]
  soundId?: number
}

const SPAN_INPUT = {
  fromSec: number('Start of the part, in seconds on the timeline. It is taken as given: it does not snap.', { minimum: 0, maximum: MAX_LOOP_LENGTH_SEC }),
  toSec: number('End of the part.', { minimum: 0, maximum: MAX_LOOP_LENGTH_SEC }),
  strokeIds: list('Only these strokes.', STROKE_ID, { maxItems: 256 }),
  soundId: { ...SOUND_ID, description: 'Only strokes of this sound.' },
}

/**
 * The part a call names: between its two times, on the strokes it names, or of the sound it names, or with
 * neither on every stroke that lies there. It fails when no stroke has a part there.
 */
function spanOf(host: AgentHost, args: SpanArgs): StrokeRange {
  if (args.toSec <= args.fromSec) fail('toSec has to be after fromSec.')
  withinLoop('fromSec', args.fromSec)
  withinLoop('toSec', args.toSec)
  const named = args.strokeIds ? args.strokeIds.map((id) => findStroke(host, id)) : null
  const asked = (named ?? host.arrangement.strokes).filter((stroke) => args.soundId === undefined || stroke.sampleId === args.soundId)
  return (
    rangeOf(host.arrangement.strokes, args.fromSec, args.toSec, asked.map((stroke) => stroke.id)) ??
    fail(
      `None of ${named || args.soundId !== undefined ? 'those strokes' : 'the strokes on the field'} has ${PART_SHORTEST} or more between ${args.fromSec} and ${args.toSec} s. Call list_strokes for where each starts and ends.`,
    )
  )
}

/** Where a part lies on each of its strokes, for an answer. */
function describeParts(host: AgentHost, range: StrokeRange) {
  return partBoxes(host.arrangement.strokes, range).map((box) => ({ strokeId: box.id, fromSec: round(box.fromSec), toSec: round(box.toSec) }))
}

const SPAN_ACTIONS = ['delete', 'duplicate', 'crop', 'split', 'mute', 'unmute', 'reverse', 'move', 'copy'] as const
type SpanAction = (typeof SPAN_ACTIONS)[number]

function checkedAutomation(points: [number, number][]): AutomationPoint[] {
  for (let i = 1; i < points.length; i += 1) {
    if (points[i][0] < points[i - 1][0]) {
      fail('Automation points have to be in ascending order of position.')
    }
  }
  return points.map(([t, value]): AutomationPoint => [t, value])
}

// Where a stroke left without a row goes: the field's own rule, which Return on a browser row keeps too.
export { freeRow, rowLimit }

/** Applies what a call gave to a stroke, through the same limits the handles on the field keep. */
export function withFields(stroke: SampleRegion, fields: StrokeFields, snap: boolean): SampleRegion {
  withinLoop('startSec', fields.startSec)
  withinLoop('durationSec', fields.durationSec)
  // A call that says where the stroke begins says all of it: the phase it had is not folded into its offset
  // on the way (`settledPhase`, by a new length), and an offset given alone is where it begins.
  let next = fields.offsetSec !== undefined || fields.phaseSec !== undefined ? fromTheTop(stroke) : stroke
  // The step a call lands on: none where it asks for none, or where the grid's own snap is off.
  const stepSec = snap ? gridSec() : 0
  if (fields.startSec !== undefined) {
    // Whole and inside the loop, as a dragged stroke stays: there is always room for the shortest stroke.
    // Only a start the call gives is held to that: a stroke off the grid in the last beat is not moved by muting it.
    const startSec = stepSec > 0 ? snapInsideSec(fields.startSec, stepSec) : Math.min(fields.startSec, LOOP_LENGTH_SEC - MIN_CLIP_SEC)
    next = { ...next, startSec }
  }
  if (fields.durationSec !== undefined) {
    // From where the stroke now starts: on a grid that starts over at each bar a length is counted to a line.
    next = { ...next, durationSec: snapLengthSec(next.startSec, fields.durationSec, stepSec), fixedLength: true }
  }
  if ((fields.startSec !== undefined || fields.durationSec !== undefined) && clipEndSec(next) > LOOP_LENGTH_SEC) {
    next = { ...next, durationSec: LOOP_LENGTH_SEC - next.startSec, fixedLength: true }
  }
  // A sound that keeps time and ends is not repeated: a length past its end is cut there, as the handle on the field stops there.
  if (fields.durationSec !== undefined) next = heldToSound(next)
  if (fields.rows !== undefined) next = { ...next, rows: clampRows(fields.rows) }
  if (fields.row !== undefined || fields.rows !== undefined) {
    next = { ...next, row: Math.min(fields.row ?? next.row, rowLimit(next.rows)) }
  }
  if (fields.reversed !== undefined && fields.reversed !== next.reversed) next = reverseClip(next)
  if (fields.offsetSec !== undefined) {
    const source = next.sourceDurationSec
    if (source != null && fields.offsetSec >= source) {
      fail(`offsetSec ${fields.offsetSec} is past the end of "${next.name}" (${round(source, 2)} s).`)
    }
    // It begins where it enters: a phase is counted from the offset, and is given with it or not at all.
    next = { ...fromTheTop(next), offsetSec: fields.offsetSec }
  }
  if (fields.phaseSec !== undefined) {
    const pass = passLengthSec(next)
    if (pass != null && fields.phaseSec >= pass) {
      fail(`phaseSec ${fields.phaseSec} is not inside the part of "${next.name}" the stroke repeats (${round(pass, 2)} s).`)
    }
    next = fields.phaseSec > 0 ? { ...next, phaseSec: fields.phaseSec } : fromTheTop(next)
  }
  // A phase only where the stroke repeats, as the field keeps it.
  next = settledPhase(next)
  // Fades cannot overlap: set to zero first so a swap of the two is not clamped by the old values.
  if (fields.fadeInSec !== undefined || fields.fadeOutSec !== undefined) {
    const fadeIn = fields.fadeInSec ?? next.fadeInSec
    const fadeOut = fields.fadeOutSec ?? next.fadeOutSec
    next = setFadeOut(setFadeIn({ ...next, fadeInSec: 0, fadeOutSec: 0 }, fadeIn), fadeOut)
  } else {
    // A stroke made shorter keeps its fade in first, as one trimmed on the field does.
    const fadeInSec = Math.min(next.fadeInSec, next.durationSec)
    const fadeOutSec = Math.min(next.fadeOutSec, next.durationSec - fadeInSec)
    if (fadeInSec !== next.fadeInSec || fadeOutSec !== next.fadeOutSec) next = { ...next, fadeInSec, fadeOutSec }
  }
  if (fields.gainDb !== undefined) next = setClipGain(next, fields.gainDb)
  if (fields.muted !== undefined) next = { ...next, muted: fields.muted }
  if (fields.chance !== undefined) next = { ...next, chance: clampChance(fields.chance) }
  if (fields.automation !== undefined) next = { ...next, automation: checkedAutomation(fields.automation) }
  return next
}

/** How long one pass of a sound is, decoding it when there is an engine to do it. */
export async function sourceDuration(host: AgentHost, sound: SoundEntry): Promise<number | undefined> {
  // A sound that keeps time is as long as its tempo makes it: the length it is listed with is the one
  // at the tempo the piece has now, where the audio that is loaded may still be the tempo before's.
  if (keepsTime(sound.id) && sound.durationSec != null) return sound.durationSec
  const known = host.state().sampleInfo.get(sound.id)?.durationSec
  if (known !== undefined) return known
  if (host.engine()) {
    const loaded = await host.loadSample(sound.id, sound.url).catch(() => null)
    if (loaded) return loaded.durationSec
  }
  // A factory or made sound's length is in its recipe.
  return sound.durationSec
}

function fieldOf(host: AgentHost) {
  return {
    bpm: host.arrangement.bpm,
    bars: host.arrangement.bars,
    loopLengthSec: round(LOOP_LENGTH_SEC, 4),
    snapSec: round(SNAP_SEC, 4),
    fieldRows: ROOM_ROWS,
    depth: host.arrangement.snapshot.depth,
    seed: host.arrangement.snapshot.seed,
    pass: host.state().pass + 1,
    ageRows: host.arrangement.snapshot.age,
  }
}

export const strokeTools: AgentTool[] = [
  {
    name: 'list_strokes',
    title: 'List strokes',
    description:
      `The strokes on the timeline: each with its id, sound, start, length, row and brush size, its own level in dB when that is not 0 (gainDb), fades, mute, reverse and level automation, and its place: what its row does to it in the depth of the field (level in dB, pan from -1 left to 1 right, top end in Hz, what it sends into the room in dB against its own level). A stroke in front has no place. A stroke left to chance also has its chance, whether it sounds on the pass that is playing (soundsThisPass; on screen one that sits out is drawn faint), and which of the first ${PASSES_TOLD} passes it sounds on with the seed the piece has (soundsOnPasses); for a sound whose lane has a length of its own (set_realign) both count that lane's passes. A stroke that takes chords in turn says them (chords: steps along the key from its sound's own chord, their names in the piece's key, everyPasses, and onThisPass; set_stroke_chords). Also the size of the field, its depth, the seed and the pass, and how fast its strokes age (ageRows, see set_age); while they do, each stroke says how many more passes of the loop it has left alone (passesLeft). The stroke that is selected, the strokes where there are several, and the part of them that is selected where one is (selectedPart; select_span). Filter by sound or time span.`,
    area: 'strokes',
    input: object({
      soundId: SOUND_ID,
      fromSec: number('Only strokes that sound at or after this time.', { minimum: 0 }),
      toSec: number('Only strokes that sound before this time.', { minimum: 0 }),
    }),
    readOnly: true,
    run: (args: { soundId?: number; fromSec?: number; toSec?: number }, host) => {
      const strokes = host.arrangement.strokes
        .filter((stroke) => args.soundId === undefined || stroke.sampleId === args.soundId)
        .filter((stroke) => args.fromSec === undefined || clipEndSec(stroke) > args.fromSec)
        .filter((stroke) => args.toSec === undefined || stroke.startSec < args.toSec)
        .map(describeIn(host))
      const { selectedId, selectedIds, selectedPart } = host.state()
      return {
        ...fieldOf(host),
        total: strokes.length,
        selectedStrokeId: selectedId,
        // Only where there are several: the strokes selected together, the one above picked last.
        ...(selectedIds.length > 1 ? { selectedStrokeIds: selectedIds } : {}),
        // Only while a part of strokes is selected (select_span): the time between two places, on those strokes.
        ...(selectedPart ? { selectedPart: { fromSec: round(selectedPart.fromSec), toSec: round(selectedPart.toSec), strokeIds: selectedPart.ids } } : {}),
        strokes,
      }
    },
  },
  {
    name: 'add_strokes',
    title: 'Paint strokes',
    description: `Paints strokes onto the timeline: what dragging the brush across the field, or dropping a sound on it, does. The timeline is a loop of bars (sixteen unless set_length changed it), loopLengthSec long at the tempo it has; starts and lengths snap to the beat (snapSec) unless snap is false. Each stroke names its sound; left without a row it takes the first free one. All strokes of one call are one undo step. A sound gets a mixer strip with its first stroke. A stroke of a factory sound plays a variant of it, as far from the sound in each kind as Vary says (set_brush, vary; all at 0 lays the sound itself): the result names the variant by its seed and amounts and says what it plays (plays: chordSteps along the scale, speed against the sound's, rests), and it stays with the stroke. On a station in control mode Vary is off, and a stroke takes the sound as it is listed.`,
    area: 'strokes',
    input: object(
      {
        strokes: list(
          'The strokes to paint.',
          object({ soundId: SOUND_ID, ...STROKE_FIELDS }, ['soundId', 'startSec']),
          { minItems: 1, maxItems: 64 },
        ),
        snap: boolean('Snap starts and lengths to the beat (default true).'),
        select: boolean('Select the last stroke painted, so the toolbar and the Strokes channel ("sound") show it.'),
      },
      ['strokes'],
    ),
    run: async (
      args: { strokes: (StrokeFields & { soundId: number; startSec: number })[]; snap?: boolean; select?: boolean },
      host,
    ) => {
      // The piece this call is made on: what it reads below is read for that one.
      const piece = host.arrangement.piece
      const snap = args.snap !== false
      /** The strokes of this call, each still without its row. */
      const rowless: SampleRegion[] = []
      const sounds = new Map<number, SoundEntry>()
      const { vary } = host.state()
      const { seed } = host.arrangement.snapshot
      for (const fields of args.strokes) {
        const sound = paintSound(host, fields.soundId)
        const base = createSampleRegion({
          sampleId: sound.id,
          name: sound.name,
          url: sound.url,
          startSec: fields.startSec,
          sourceDurationSec: await sourceDuration(host, sound),
          rows: fields.rows,
        })
        const stroke = withFields(base, { ...fields, row: undefined }, snap)
        // Each stroke plays a variant of its sound, as one laid by hand does (stroke-variants.ts). On a remote it takes the sound as it is listed.
        const variant = variantToLayHere(host, () => [...laidAndOffered(host), ...rowless], sound.id, seed, vary)
        sounds.set(sound.id, sound)
        rowless.push(variant === undefined ? stroke : { ...stroke, variant })
      }
      // The variants are rendered before the strokes are there, so none is laid silent into a loop that is playing.
      // That is a wait too, so it comes before the look at whether each sound is still there.
      await variantsRendered(host, rowless)
      // The variants and the lengths were read for the piece that was there: they are not laid on another.
      samePiece(host, piece, 'nothing was painted')
      for (const sound of sounds.values()) stillThere(host, sound, 'nothing was painted')
      // The rows come last, after every wait: a row that was free before one may hold a stroke the person
      // painted meanwhile, or one another call laid (calls run side by side), and a stroke left without a
      // row goes beside that one, not onto it.
      const painted: SampleRegion[] = []
      rowless.forEach((stroke, index) => {
        const row =
          args.strokes[index].row ??
          freeRow(
            [...host.arrangement.strokes, ...painted],
            stroke.startSec,
            clipEndSec(stroke),
            stroke.rows,
            rowLimit(stroke.rows),
          )
        painted.push({ ...stroke, row: Math.min(row, rowLimit(stroke.rows)) })
      })
      // Only once every stroke is good: a call that is refused leaves no mixer strip behind.
      for (const sound of sounds.values()) host.ensureSound(sound.id, sound.name, sound.url)
      host.arrangement.commit([...host.arrangement.strokes, ...painted], painted.length === 1 ? 'Paint stroke' : 'Paint strokes')
      if (args.select) host.select(painted[painted.length - 1].id)
      await host.settle()
      // In the order they were asked for, each as the arrangement now holds it.
      const held = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
      // A stroke laid whole, with no length given, is a sound dropped on the field: one longer than the loop is
      // cut at its end, and the window in the middle of the page asks the person whether to make the loop as long, as it does for a drop.
      const offer =
        painted
          .filter((_, index) => args.strokes[index].durationSec === undefined)
          .flatMap((stroke) => {
            const laid = held.get(stroke.id)
            return (laid && loopOfferFor(laid)) ?? []
          })
          .pop() ?? null
      if (offer) host.loopOffers.ask(offer.strokeId)
      const describe = describeIn(host)
      return {
        painted: painted.map((stroke) => describe(held.get(stroke.id) ?? stroke)),
        total: host.arrangement.strokes.length,
        ...(offer ? { loopOffer: describeLoopOffer(offer), ask: LOOP_OFFER_HINT } : {}),
        ...(isHeard(host) ? {} : { note: NOTHING_SOUNDS }),
      }
    },
  },
  {
    name: 'update_strokes',
    title: 'Edit strokes',
    description:
      'Changes strokes that are on the timeline: move (startSec, row), resize (durationSec, rows), enter the sound later (offsetSec), set its own level (gainDb), fade in and out, mute, reverse, leave it to chance (chance), and draw level automation. Give only what should change. All edits of one call are one undo step.',
    area: 'strokes',
    input: object(
      {
        updates: list(
          'One entry per stroke to change.',
          object({ strokeId: STROKE_ID, ...STROKE_FIELDS }, ['strokeId']),
          { minItems: 1, maxItems: 64 },
        ),
        snap: boolean('Snap starts and lengths to the beat (default true).'),
      },
      ['updates'],
    ),
    run: async (args: { updates: (StrokeFields & { strokeId: string })[]; snap?: boolean }, host) => {
      const snap = args.snap !== false
      const changed = new Map<string, SampleRegion>()
      for (const { strokeId, ...fields } of args.updates) {
        const stroke = changed.get(strokeId) ?? findStroke(host, strokeId)
        changed.set(strokeId, withFields(stroke, fields, snap))
      }
      host.arrangement.commit(
        host.arrangement.strokes.map((stroke) => changed.get(stroke.id) ?? stroke),
        changed.size === 1 ? 'Edit stroke' : 'Edit strokes',
      )
      await host.settle()
      // In the order they were named, so the answer lines up with the call.
      const now = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
      const describe = describeIn(host)
      return {
        strokes: [...changed.keys()].flatMap((id) => {
          const stroke = now.get(id)
          return stroke ? [describe(stroke)] : []
        }),
      }
    },
  },
  {
    name: 'vary_strokes',
    title: 'Vary strokes again',
    description:
      'Gives strokes another variant of their sound: Vary again under Randomize (the right-click menu of a stroke, and the first block of the chain of its sound) and the V key, which act on the selected stroke or, with none selected, on the strokes just laid. For a stroke that should sound different, or a take the person does not like: ask again until one fits, and undo steps back. Each stroke takes the next variant of its sound after the one it plays, at the amounts Vary is at (set_brush, vary), and one with other notes before one that differs by its touch alone. With Vary at 0 in every kind it uses the amounts the stroke\'s own variant has, or the ones Vary opens at. The answer names each variant by its seed and amounts and says what it plays (plays: chordSteps along the scale, speed against the sound\'s, rests). Only strokes of factory sounds vary: one of a made sound, a file or a take plays as it is and is listed under unchanged with why, as is one for which a full piece has no other variant. A stroke played a way (set_stroke_way) keeps its way, with its different passes counted anew on the new notes: where fewer than two are left the way is taken off and the stroke says so (wayTakenOff), and where the piece has no room for the new passes the stroke is listed under unchanged. The new audio is rendered before the strokes change, so one that is sounding does not fall silent. All strokes of one call are one undo step.',
    area: 'strokes',
    input: object({ strokeIds: list('The strokes to give another variant.', STROKE_ID, { minItems: 1, maxItems: 64 }) }, ['strokeIds']),
    run: async (args: { strokeIds: string[] }, host) => {
      // The piece this call is made on: the variants are chosen for that one.
      const piece = host.arrangement.piece
      const asked = [...new Set(args.strokeIds)].map((id) => findStroke(host, id))
      const varied = strokesVariedAgain(
        host.arrangement.strokes,
        asked.map((stroke) => stroke.id),
        host.arrangement.snapshot.seed,
        host.state().vary,
        host.proposals.snapshot.waiting.map((proposal) => proposal.stroke),
      )
      const given = new Map(varied.map((change) => [change.id, change]))
      // A stroke played a way (set_stroke_way) has its way counted anew on the notes of the new variant: the way is
      // taken off where fewer than two different passes are left, and the stroke is left where the piece has no room.
      const recounted = strokesRecounted(
        host.arrangement.strokes,
        asked.flatMap((stroke) => {
          const change = given.get(stroke.id)
          return change ? [{ ...stroke, variant: change.variant }] : []
        }),
      )
      const taking = new Map(recounted.given.map((stroke) => [stroke.id, stroke]))
      // Rendered before the strokes take them, so none falls silent in a loop that is playing.
      await variantsRendered(host, recounted.given)
      samePiece(host, piece, 'no stroke was varied')
      // A stroke edited or taken off meanwhile is left as it now is, as is one given other chords or another way: the
      // variant was rendered on the chords it had, and its passes for the way it had.
      const madeFor = new Map(asked.map((stroke) => [stroke.id, stroke]))
      const took = new Set<string>()
      const next = host.arrangement.strokes.map((stroke) => {
        const change = given.get(stroke.id)
        const to = taking.get(stroke.id)
        const from = madeFor.get(stroke.id)
        if (!change || !to || !from || stroke.variant !== change.was || !sameChords(stroke.chords, from.chords) || !sameWay(stroke.way, from.way)) return stroke
        took.add(stroke.id)
        return withWay({ ...stroke, variant: change.variant }, to.way)
      })
      if (took.size > 0) host.arrangement.commit(next, 'Vary again')
      await host.settle()
      const now = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
      const describe = describeIn(host)
      const full = new Map(recounted.refused.map((each) => [each.strokeId, each.why]))
      const off = new Map(recounted.off.map((each) => [each.strokeId, each.says]))
      return {
        // In the order they were named, so the answer lines up with the call.
        varied: asked.flatMap((stroke) => {
          const held = took.has(stroke.id) ? now.get(stroke.id) : undefined
          const wayOff = off.get(stroke.id)
          return held ? [{ ...describe(held), ...(wayOff ? { wayTakenOff: wayOff } : {}) }] : []
        }),
        unchanged: asked
          .filter((stroke) => !took.has(stroke.id))
          .map((stroke) => ({
            strokeId: stroke.id,
            name: stroke.name,
            why:
              full.get(stroke.id) ??
              (given.has(stroke.id)
                ? 'It was changed or taken off the field while its variant was rendered.'
                : factorySample(stroke.sampleId)
                  ? 'The piece holds as many variants as it may and has no other of this sound.'
                  : 'It is not of a factory sound: a made sound, a file or a take plays as it is.'),
          })),
        ...(isHeard(host) ? {} : { note: NOTHING_SOUNDS }),
      }
    },
  },
  {
    name: 'set_stroke_chords',
    title: 'Set the chords of strokes',
    description:
      `Sets the chords strokes play: the Chords part of a stroke's menu (a right-click on the stroke, or Chords on the selected stroke's row). A stroke of a factory sound loops on one chord; with steps it takes several in turn, the first for its first passes, the next for the ones after, round and round, so one stroke is a progression. A step is how far a chord is along the key from the chord the sound is written on: 0 its own, 2 a third up, 3 a fourth up, -2 a third down, -3 a fourth down, 1 and -1 a step (${CHORD_STEP_RANGE[0]} to ${CHORD_STEP_RANGE[1]}); every chord is one of the piece's key, and list_strokes and the answer name each one (C, Am, F). every is how many passes of the stroke's lane a chord lasts (default ${DEFAULT_CHORD_PASSES}; the menu offers ${CHORD_PASS_CHOICES.join(', ')}): a pass is one time round the loop, or round the sound's own lane where Repeats (set_realign) gave it one, counted from Stop, so which chord sounds on a pass is the same every time and an export of several passes has the changes in it. One step holds the stroke on that chord for good. random draws four chords nobody chose for each stroke, starting on its own, from the piece's seed. Empty steps, or neither steps nor random, takes the chords off. The chord inside one pass does not change: for a progression inside the loop, lay several strokes and hold each on its chord. Only factory sounds have chords: a made sound, a file or a take is audio, and such a stroke is listed under unchanged with why, as is one whose sound cannot be put on a chord asked for (the answer says which it can take). A chord a stroke is on already, on any turn, may stay in its steps though its sound is not offered it, where the library still plays the sound there (list_strokes shows such a step in a piece saved when the sound was offered others), so its other turns can be changed; a stroke none of whose turns is on it is not given it. A piece holds ${MAX_CHORD_SOUNDS} chords of sounds between all its strokes (two strokes on the same chord of the same sound share one): past that the strokes asked first are given theirs and the rest are listed under unchanged. The audio of each chord is rendered before the strokes change, so one that is sounding does not fall silent. Vary again (vary_strokes) keeps a stroke's chords. The answer and list_strokes say what the pips on a stroke show, under differentPasses: count is how many different passes the stroke has (two chords its sound plays the same notes on count once; 1 is a stroke that plays the same every pass, also one that stays on a pass (set_stroke_stay) while it stays; a file or a take has no differentPasses, and a made sound has them only while it is played a way), and where count is over 1, sounding is which of them sounds on this pass and next which different one comes after it. Both are places among the stroke's different passes, numbered from 1 in the order they first come, as the pips stand: they are not passes of the loop, and a stroke that sits this pass out (soundsThisPass false) still says which it would be on. list_stroke_passes says what each pass plays. list_sounds marks with passesCanDiffer the sounds whose strokes can take chords in turn. A stroke played a way (set_stroke_way) shows its way's different passes there the same way, and has a way or chords in turn: it can be held on one chord, where its way is counted anew on the new notes (and taken off, wayTakenOff, where fewer than two different passes are left), and steps of several chords or random leave it listed under unchanged. All strokes of one call are one undo step.`,
    area: 'strokes',
    input: object(
      {
        strokeIds: list('The strokes to give these chords.', STROKE_ID, { minItems: 1, maxItems: 64 }),
        steps: list(
          'The chords in turn, each as steps along the key from the sound\'s own chord. Empty takes the chords off.',
          integer('Steps along the key: 0 its own chord, 2 a third up, -2 a third down, 3 a fourth up.', { minimum: CHORD_STEP_RANGE[0], maximum: CHORD_STEP_RANGE[1] }),
          { maxItems: MAX_STROKE_CHORDS },
        ),
        every: integer(`How many passes each chord lasts (default ${DEFAULT_CHORD_PASSES}).`, { minimum: 1, maximum: MAX_CHORD_PASSES }),
        random: boolean('Draw four chords nobody chose for each stroke, in place of steps.'),
      },
      ['strokeIds'],
    ),
    run: async (args: { strokeIds: string[]; steps?: number[]; every?: number; random?: boolean }, host) => {
      // The piece this call is made on: the chords are worked out for that one.
      const piece = host.arrangement.piece
      const asked = [...new Set(args.strokeIds)].map((id) => findStroke(host, id))
      if (args.random && args.steps && args.steps.length > 0) fail('Give steps or random, not both.')
      const shift = factoryShift(host.state().scale)
      const every = args.every ?? DEFAULT_CHORD_PASSES
      const said = args.steps && args.steps.length > 0 ? cleanChords({ steps: args.steps, every }) : undefined
      const seed = host.arrangement.snapshot.seed
      const chordsOf = (stroke: SampleRegion): StrokeChords | undefined => {
        if (!args.random) return said
        // Drawn for the stroke from the piece's seed and what it now takes, so asking again draws others. A draw
        // that comes out as the chords it has is drawn again: left there, every call after would draw them too.
        let drawn: StrokeChords | undefined
        for (let again = 0; again < RANDOM_DRAWS; again += 1) {
          const from = seededRandom(seed, 'chords', stroke.id, JSON.stringify(stroke.chords ?? null), ...(again > 0 ? [again] : []))
          drawn = randomChords(stroke.sampleId, from, 4, every)
          if (!drawn || !sameChords(drawn, stroke.chords)) break
        }
        return drawn
      }
      // A stroke played a way (set_stroke_way) has a way or chords in turn: it is put on one chord, and given no more.
      const ofWay = new Map(
        asked.flatMap((stroke) => {
          // Random draws four chords to take in turn.
          const why = args.random ? wayTurnsRefusal(stroke) : wayChordsRefusal(stroke, said)
          return why ? [[stroke.id, why] as const] : []
        }),
      )
      // Random has nothing to draw from for a sound with fewer than two chords to stand on.
      const fewChords = asked.filter((stroke) => args.random && !ofWay.has(stroke.id) && chordChoices(stroke.sampleId).length < 2)
      const chorded = strokesGivenChords(
        host.arrangement.strokes,
        asked.filter((stroke) => !fewChords.includes(stroke) && !ofWay.has(stroke.id)).map((stroke) => ({ id: stroke.id, chords: chordsOf(stroke) })),
        shift,
      )
      // On another chord a stroke's way is counted anew: taken off under two different passes, kept to the piece's room.
      const recounted = strokesRecounted(host.arrangement.strokes, chorded.given)
      const { given } = recounted
      const refused = [...chorded.refused, ...recounted.refused]
      // Rendered before the strokes take them, so none falls silent in a loop that is playing.
      await variantsRendered(host, given)
      samePiece(host, piece, 'no chords were set')
      const taking = new Map(given.map((stroke) => [stroke.id, stroke]))
      const madeFrom = new Map(asked.map((stroke) => [stroke.id, stroke]))
      // A stroke given another sound, variant, chords or way meanwhile, or taken off, is left as it now is.
      const took = new Set<string>()
      const next = host.arrangement.strokes.map((stroke) => {
        const to = taking.get(stroke.id)
        const from = madeFrom.get(stroke.id)
        if (!to || !from || stroke.sampleId !== to.sampleId || stroke.variant !== to.variant || !sameChords(stroke.chords, from.chords) || !sameWay(stroke.way, from.way)) return stroke
        took.add(stroke.id)
        return withWay(withChords(stroke, to.chords), to.way)
      })
      if (took.size > 0) {
        host.arrangement.commit(next, next.some((stroke) => took.has(stroke.id) && stroke.chords) ? 'Set chords' : 'Take chords off')
      }
      await host.settle()
      const now = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
      const describe = describeIn(host)
      const why = new Map([...refused.map((each) => [each.strokeId, each.why] as const), ...ofWay])
      const off = new Map(recounted.off.map((each) => [each.strokeId, each.says]))
      return {
        // In the order they were named, so the answer lines up with the call.
        strokes: asked.flatMap((stroke) => {
          const held = took.has(stroke.id) ? now.get(stroke.id) : undefined
          const wayOff = off.get(stroke.id)
          return held ? [{ ...describe(held), ...(wayOff ? { wayTakenOff: wayOff } : {}) }] : []
        }),
        unchanged: asked
          .filter((stroke) => !took.has(stroke.id))
          .map((stroke) => ({
            strokeId: stroke.id,
            name: stroke.name,
            why:
              why.get(stroke.id) ??
              (fewChords.includes(stroke)
                ? (chordsRefusal(stroke) ?? 'Its sound has one chord it can be put on, so there is nothing to draw from.')
                : 'It was changed or taken off the field while the audio of its chords was rendered.'),
          })),
        ...(isHeard(host) ? {} : { note: NOTHING_SOUNDS }),
      }
    },
  },
  {
    name: 'list_stroke_ways',
    title: 'List the ways a stroke can be played',
    description:
      `The ways a stroke can be played: the Way part of a stroke's menu (a right-click on the stroke, or Find) and of Randomize in the bottom bar, at the head of the selected stroke's sound chain. A way is a rule that writes a few different passes of notes from the notes the stroke plays (its sound, or the variant it varies by, on the one chord it is held on): two to eight of them, played in an order, one place of the order for each pass of the stroke's lane, round and round, so a phrase laid once does not say the same thing every time the loop comes by. The answer lists the ways that have two different passes or more on this stroke, family by family: each with its id (way), its name, what it does (words), what far changes for it (farWords), where far stands when it is picked (far, 0 to 1), and how many different passes it has there (passes); comesRound false marks a way whose round does not lead back into its first pass. A way with fewer than two different passes on the stroke is not among them and cannot be set: held lists each of those with its id (way), name, family, what it does (words), what it needs of a sound (needs) and why it has nothing to play on this stroke (why), as the list in Randomize shows them held. lent is how many notes of its key the stroke's sound is lent for a way to deal, where it is lent any: a held sound of one note or two has no chord, so its ways play the third, the fifth and the octave above its lowest note as well, where it does not hold them, and those sound only while the stroke has a way. orders are the orders the different passes can come in, each with its id, name and what it does, and holds the lengths of a place the menu offers, in passes. A stroke that has a way says it (way, as list_strokes does), with nowPasses: how many different passes that way has on the notes the stroke plays now, 0 where it has nothing different to play there and the stroke plays as it does without the way. Only a sound whose notes and key the app has can be played a way: a factory sound, a variant of one, or a generated sound (generate_sound), which is read in the key it was generated in. A file or a take is audio, a sound made by hand (create_sound) or from another sound's audio says no key, and a stroke that takes chords in turn has its chords where a way would be. Such a stroke answers no families and no held, and why. Nothing is rendered and nothing changes.`,
    area: 'strokes',
    input: object({ strokeId: STROKE_ID }, ['strokeId']),
    readOnly: true,
    run: (args: { strokeId: string }, host) => {
      const stroke = findStroke(host, args.strokeId)
      const sounds = waySounds(host)
      const all = waysListed(stroke, sounds)
      const offered = offeredOf(all)
      // The ways with nothing to play on these notes, each for its own reason: a stroke with no notes to read says why once.
      const held = all.families.flatMap((family) => family.ways.filter((way) => way.why !== null && way.why !== all.why).map((way) => ({ way: way.id, name: way.name, family: family.id, words: way.words, needs: way.needs, why: way.why })))
      const now = wayNow(stroke, sounds)
      return {
        strokeId: stroke.id,
        name: stroke.name,
        ...describeWay(stroke),
        ...(now ? { nowPasses: now.passes, ...(now.why ? { says: now.why } : {}) } : {}),
        families: offered.families.map((family) => ({
          family: family.id,
          name: family.name,
          ways: family.ways.map((way) => ({
            way: way.id,
            name: way.name,
            words: way.words,
            farWords: way.farWords,
            far: round(way.far / 100, 2),
            passes: way.passes,
            ...(way.cut ? { comesRound: false } : {}),
          })),
        })),
        ...(held.length > 0 ? { held } : {}),
        ...(all.lent > 0 ? { lent: all.lent } : {}),
        ...(offered.why === null ? {} : { why: offered.why }),
        orders: WAY_ORDERS.map((order) => ({ order: order.id, name: order.name, words: order.words })),
        holds: [...WAY_HOLD_CHOICES],
      }
    },
  },
  {
    name: 'set_stroke_way',
    title: 'Set the way strokes are played',
    description:
      `Sets the way strokes are played: the Way part of a stroke's menu (a right-click on the stroke, or Find) and of Randomize in the bottom bar. way is a way's id from list_stroke_ways; "${ANOTHER_WAY}" gives each stroke the next of the ways listed for it, in an order drawn from the piece's seed, never the one it has; "${NO_WAY}", given alone, takes the way off, and the stroke plays the same notes on every pass again. far is how far the way goes, 0 to 1, kept to hundredths (left out with a new way, the way's own). order is the order its different passes come in: ${WAY_ORDERS.map((order) => `${order.id} (${order.name})`).join(', ')}; left out, the first, or the order the stroke has. holds is how many passes of the stroke's lane a place of the order lasts, 1 to ${MAX_WAY_HOLDS} (the menu offers ${WAY_HOLD_CHOICES.join(', ')}); left out, 1, or what the stroke has. seed is what the way draws from; left out with a new way, the piece's seed. far, order, holds or seed without way change the way a stroke has. A pass is one time round the loop, or round the sound's own lane where Repeats (set_realign) gave it one, counted from Stop, so which of the different passes sounds on a pass is the same every time and an export of several passes has them in it. The answer has each stroke as list_strokes gives it, with way: the way's id and name, seed, far, order, holdsPasses, and how many different passes it has (passes), and with differentPasses as list_strokes gives it: how many of them its order names, which sounds on this pass and which comes next, numbered from 1 as the stroke's pips stand, in the order the list first comes to them. A stroke that is not given the way is listed under unchanged with why: its sound has no notes and key to read (a file, a take, a sound made by hand or from another sound's audio); it takes chords in turn (a stroke has chords in turn or a way; one chord and a way go together); the way has fewer than two different passes on its notes; it is played that way already; it has no way for far, order, holds or seed to change, or for "${NO_WAY}" to take off; or the piece holds as many passes of ways as it may (${MAX_WAY_PASSES} between all its strokes; strokes that play the same notes the same way share theirs), where the strokes asked first are given theirs. The audio of each different pass is rendered before the strokes change, so one that is sounding does not fall silent. Vary again (vary_strokes) and another one chord (set_stroke_chords) keep a stroke's way and count its passes anew on the new notes; where fewer than two are left the way is taken off, and the answer says so (wayTakenOff). A generated sound that follows the key, or is changed (update_sound) or has another generated in its place (generate_sound with soundId), has its passes made again from the notes it then has, and its strokes keep the way as it was set: set it again to count the passes anew. All strokes of one call are one undo step.`,
    area: 'strokes',
    input: object(
      {
        strokeIds: list('The strokes to play this way.', STROKE_ID, { minItems: 1, maxItems: 64 }),
        way: string(`A way's id from list_stroke_ways, "${ANOTHER_WAY}" for the next of the ways listed for each stroke, or "${NO_WAY}" to take the way off.`, {
          minLength: 1,
          maxLength: 40,
        }),
        far: number('How far the way goes, 0 to 1.', { minimum: 0, maximum: 1 }),
        order: choice(
          'The order the different passes come in.',
          WAY_ORDERS.map((order) => order.id),
        ),
        holds: integer("How many passes of the stroke's lane a place of the order lasts.", { minimum: 1, maximum: MAX_WAY_HOLDS }),
        seed: integer('What the way draws from: any whole number from 0 to 4294967295.', { minimum: 0, maximum: 4294967295 }),
      },
      ['strokeIds'],
    ),
    run: async (args: { strokeIds: string[]; way?: string; far?: number; order?: WayOrder; holds?: number; seed?: number }, host) => {
      // The piece this call is made on: the passes are counted for that one.
      const piece = host.arrangement.piece
      const asked = [...new Set(args.strokeIds)].map((id) => findStroke(host, id))
      const { far, order, holds, seed } = args
      const more = far !== undefined || order !== undefined || holds !== undefined || seed !== undefined
      const off = args.way === NO_WAY
      if (off && more) fail(`Give "${NO_WAY}" alone: far, order, holds and seed are for a way.`)
      if (args.way === undefined && !more) fail(`Say a way, or far, order, holds or seed for the way the strokes have. "${NO_WAY}" takes the way off.`)
      const ask: WayAsk = off
        ? { way: null }
        : {
            ...(args.way === undefined ? {} : { way: args.way }),
            ...(far === undefined ? {} : { far: Math.round(far * 100) }),
            ...(order === undefined ? {} : { order }),
            ...(holds === undefined ? {} : { holds }),
            ...(seed === undefined ? {} : { seed }),
          }
      const { given, refused } = strokesGivenWay(
        host.arrangement.strokes,
        asked.map((stroke) => stroke.id),
        ask,
        waySounds(host),
      )
      // Rendered before the strokes take them, so none falls silent in a loop that is playing.
      await variantsRendered(host, given)
      samePiece(host, piece, off ? 'no way was taken off' : 'no way was set')
      const taking = new Map(given.map((stroke) => [stroke.id, stroke]))
      const was = new Map(asked.map((stroke) => [stroke.id, stroke]))
      // A stroke given another sound, variant, chords, way or pass to stay on meanwhile, or taken off, is left as it now
      // is: the passes were counted on the notes it had, and rendered for the pass it stayed on.
      const took = new Set<string>()
      const next = host.arrangement.strokes.map((stroke) => {
        const to = taking.get(stroke.id)
        const from = was.get(stroke.id)
        if (!to || !from || !soundsAsWhenAsked(stroke, from)) return stroke
        took.add(stroke.id)
        return withWay(stroke, to.way)
      })
      if (took.size > 0) host.arrangement.commit(next, off ? 'Take way off' : 'Set way')
      await host.settle()
      const now = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
      const describe = describeIn(host)
      const why = new Map(refused.map((each) => [each.strokeId, each.why]))
      return {
        // In the order they were named, so the answer lines up with the call.
        strokes: asked.flatMap((stroke) => {
          const held = took.has(stroke.id) ? now.get(stroke.id) : undefined
          return held ? [describe(held)] : []
        }),
        unchanged: asked
          .filter((stroke) => !took.has(stroke.id))
          .map((stroke) => ({
            strokeId: stroke.id,
            name: stroke.name,
            why: why.get(stroke.id) ?? 'It was changed or taken off the field while the audio of its passes was rendered.',
          })),
        ...(isHeard(host) ? {} : { note: NOTHING_SOUNDS }),
      }
    },
  },
  {
    name: 'list_stroke_passes',
    title: 'List a stroke\'s passes',
    description:
      `What a stroke plays on the passes it is coming to: the Passes part of a stroke's menu (a right-click on the stroke, Chords on the selected stroke's row, or Find). A stroke can move from pass to pass: it takes chords in turn (set_stroke_chords), it is played a way (set_stroke_way) and plays the way's different passes in an order, or it is left to chance (chance in update_strokes) and sits some passes out. A pass is one time round the loop, or round the sound's own lane where Repeats (set_realign) gave it one, counted from Stop; what a pass plays is read from that count and the piece's seed, so it is known before it sounds and is the same every time. The answer has the pass the stroke's lane is on now (pass, from 1 as the screen numbers it), whether the stroke moves, and its cells in the order they sound, from that pass on: passes in a row that play the same are one cell (fromPass to toPass), ${MAX_PASS_CELLS} cells at the most, read ${PASSES_AHEAD} passes ahead at the most. A stroke that only takes chords in turn shows each turn once, the one it is in from where it is, and so does a stroke played a way, whose turns are the places of its order. Each cell says whether the stroke sounds there, what it plays in a word (plays: the chord's name in the piece's key, which of its different passes for a stroke played a way ("third"), "plays" for a stroke with neither, "sits out" for passes a stroke left to chance sits out), the chord as steps along the key from its sound's own (chordSteps), which of the way's different passes it is, from 1 as the stroke's pips stand, in the order its list first comes to them (differentPass), and the same in a sentence (says). A stroke that plays the same on every pass has one cell, "every pass". A stroke that stays on a pass (set_stroke_stay) says what it stays on (stays: what it plays, and for a stroke that takes chords in turn or is played a way the pass, counted inside one round of its list); its cells are still the ones it would play if it moved, and those that play what it stays on are marked kept, so another can be heard (play_stroke_pass) and kept in its place. Nothing changes.`,
    area: 'strokes',
    input: object({ strokeId: STROKE_ID }, ['strokeId']),
    readOnly: true,
    run: (args: { strokeId: string }, host) => {
      const stroke = findStroke(host, args.strokeId)
      const seed = host.arrangement.snapshot.seed
      const shift = factoryShift(host.state().scale)
      const on = lanePassIn(host)(stroke)
      return {
        strokeId: stroke.id,
        name: stroke.name,
        pass: on + 1,
        // Whether it plays differently from pass to pass as it is: not while it stays, and not with nothing that moves.
        moves: stayOf(stroke) === undefined && strokeMoves(stroke),
        ...describeStay(stroke, shift),
        cells: passCells(stroke, on, seed).map((cell) => ({
          fromPass: cell.pass + 1,
          toPass: cell.pass + cell.count,
          sounds: cell.sounds,
          plays: cell.every ? 'every pass' : cellPlays(cell, stroke.sampleId, shift),
          ...(cell.step === null ? {} : { chordSteps: cell.step }),
          ...(cell.which === undefined ? {} : { differentPass: cell.which + 1 }),
          says: cellLine(cell, stroke.sampleId, shift),
          ...(cell.kept ? { kept: true } : {}),
        })),
      }
    },
  },
  {
    name: 'play_stroke_pass',
    title: 'Play a pass of a stroke',
    description:
      `Plays what a stroke plays on one pass, once, beside the piece: a press on a cell of the Passes part of a stroke's menu (a right-click on the stroke, Chords on the selected stroke's row, or Find). For hearing a chord, or a pass of its way, that a stroke has not come to yet, before the stroke is kept on it (set_stroke_stay). pass is as the screen numbers it, 1 the first, counted on the stroke's own lane (the loop, or the sound's own lane where Repeats gave it one); left out, it is the pass that lane is on now. The audio of that pass is heard by itself, at the preview volume, from where the stroke enters its sound to the sound's end (a stroke that plays backwards is heard forwards, from the top of its sound): without the stroke's level, fades, place in the field or effects. One thing is auditioned at a time, and stop_audition stops it. It plays what the stroke plays there as it moves, also while the stroke stays on another pass. A pass the stroke sits out has nothing to play and is refused: the stroke is left to chance, and the seed leaves it silent there (list_stroke_passes says which passes sound). The answer names the pass and says what plays, in a word (plays) and in a sentence (says). Nothing in the piece changes, and the transport stays where it is. The person hears it; you do not.`,
    area: 'strokes',
    input: object(
      {
        strokeId: STROKE_ID,
        pass: integer('The pass to play, as the screen numbers it: 1 is the first. Left out, the pass the stroke\'s lane is on now.', {
          minimum: 1,
          maximum: PASS_MAX,
        }),
      },
      ['strokeId'],
    ),
    needsAudio: true,
    run: async (args: { strokeId: string; pass?: number }, host) => {
      needEngine(host)
      const stroke = findStroke(host, args.strokeId)
      const shift = factoryShift(host.state().scale)
      const pass = args.pass === undefined ? lanePassIn(host)(stroke) : args.pass - 1
      // As the stroke moves: what Stay would keep, also while it stays on another pass.
      const plays = strokeOnPass(stroke, pass, host.arrangement.snapshot.seed)
      if (!plays.sounds) {
        fail(
          `"${stroke.name}" sits pass ${pass + 1} out: it is left to chance, and the seed leaves it silent there. list_stroke_passes says which passes it sounds on.`,
        )
      }
      // The audio of a pass is the stroke's sound, a variant of it (its own, or the sound put on the chord of the pass),
      // or a pass of its way.
      const url = strokeAudio(stroke, plays.audio)?.url ?? stroke.url
      // A stroke that plays backwards is heard forwards, from the top of its sound.
      let fromSec = stroke.reversed ? 0 : stroke.offsetSec
      if (fromSec > 0) {
        // A variant may be shorter than its sound: past its end there is nothing to hear, and it is played from its start.
        const loaded = await host.loadSample(plays.audio, url).catch(() => null)
        if (loaded && fromSec >= loaded.durationSec) fromSec = 0
      }
      await host.playSample({ id: plays.audio, name: stroke.name, url }, fromSec)
      await host.settle()
      if (host.state().playingSampleId !== plays.audio) fail(`Pass ${pass + 1} of "${stroke.name}" could not be loaded to play.`)
      return {
        playing: stroke.name,
        strokeId: stroke.id,
        pass: pass + 1,
        plays: cellPlays(plays, stroke.sampleId, shift),
        says: cellLine({ ...plays, pass, count: 1, every: false, kept: false }, stroke.sampleId, shift),
        ...(fromSec > 0 ? { fromSec: round(fromSec, 2) } : {}),
      }
    },
  },
  {
    name: 'set_stroke_stay',
    title: 'Keep strokes on a pass (Stay)',
    description:
      `Stay: keeps strokes on one pass, so each plays what that pass plays on every pass, and sounds on every pass. It is Stay in the Passes part of a stroke's menu (a right-click on the stroke, Chords on the selected stroke's row, or Find): a pass is listened to (play_stroke_pass), then kept. A stroke moves from pass to pass where it takes chords in turn (set_stroke_chords), is played a way (set_stroke_way) or is left to chance (chance in update_strokes); a pass is one time round the loop, or round the sound's own lane where Repeats (set_realign) gave it one, counted from Stop. pass is the pass to keep, as the screen numbers it (1 the first), counted on each stroke's own lane; left out, it is the pass each stroke's lane is on now, the one that sounds. A stroke with chords then plays the chord of that pass on every pass, a stroke played a way plays that one of its different passes on every pass, and a stroke left to chance no longer sits passes out. stay false lets the strokes move again, and takes no pass. A staying stroke keeps its chords and its chance for when it moves again. Vary again (vary_strokes) and other chords (set_stroke_chords) keep Stay. Under a way, another Order or Holds (set_stroke_way) keeps the same one of its different passes sounding where the new list names it; another way, another How far, or an order whose list does not name it leaves the stroke on a pass inside the new list. A stroke that stops moving (its chords and its way taken off and its chance set to every pass) no longer stays. The answer has each stroke as list_strokes gives it, with stays: what it plays, and for a stroke that takes chords in turn or is played a way the pass, counted inside one round of its list (pass 21 of four chords of four passes each is pass 5). A stroke that is not kept, or not let move, is listed under unchanged with why: a pass the stroke sits out is not kept, since Stay keeps a pass that sounds; a stroke that plays the same on every pass has no pass to stay on; one that stays on what the pass plays already, or that moves as it is, has nothing to change; and a stroke let move needs the audio of each of its chords, which is held to the piece's limit of ${MAX_CHORD_SOUNDS} chords of sounds. The audio is rendered before the strokes change, so one that is sounding does not fall silent. All strokes of one call are one undo step.`,
    area: 'strokes',
    input: object(
      {
        strokeIds: list('The strokes to keep on a pass, or to let move again.', STROKE_ID, { minItems: 1, maxItems: 64 }),
        pass: integer(
          'The pass to keep each stroke on, as the screen numbers it: 1 is the first, counted on each stroke\'s own lane. Left out, the pass each stroke\'s lane is on now.',
          { minimum: 1, maximum: PASS_MAX },
        ),
        stay: boolean('false lets the strokes move again from pass to pass, and is given without pass. Left out or true, the strokes are kept on the pass.'),
      },
      ['strokeIds'],
    ),
    run: async (args: { strokeIds: string[]; pass?: number; stay?: boolean }, host) => {
      // The piece this call is made on: the passes are read for that one.
      const piece = host.arrangement.piece
      const asked = [...new Set(args.strokeIds)].map((id) => findStroke(host, id))
      const letMove = args.stay === false
      if (letMove && args.pass !== undefined) fail('Give pass to keep the strokes on it, or stay false to let them move, not both.')
      const lanePass = lanePassIn(host)
      const { given, refused } = strokesGivenStay(
        host.arrangement.strokes,
        // Each on the pass of its own lane: the one asked for, or the one that sounds now.
        asked.map((stroke) => ({ id: stroke.id, pass: letMove ? null : args.pass === undefined ? lanePass(stroke) : args.pass - 1 })),
        host.arrangement.snapshot.seed,
      )
      // Rendered before the strokes take it, so none falls silent in a loop that is playing: the audio of the pass a
      // stroke is kept on, and of every chord of one that is let move.
      await variantsRendered(host, given)
      samePiece(host, piece, letMove ? 'no stroke was let move' : 'no stroke was kept on a pass')
      const taking = new Map(given.map((stroke) => [stroke.id, stroke]))
      const was = new Map(asked.map((stroke) => [stroke.id, stroke]))
      // A stroke given another sound, variant, chords, way, chance or pass to stay on meanwhile, or taken off, is left as it now is.
      const took = new Set<string>()
      const next = host.arrangement.strokes.map((stroke) => {
        const to = taking.get(stroke.id)
        const from = was.get(stroke.id)
        if (!to || !from || !playsAsWhenAsked(stroke, from)) return stroke
        took.add(stroke.id)
        return withStay(stroke, to.stay)
      })
      if (took.size > 0) {
        host.arrangement.commit(next, letMove ? 'Let it move' : 'Stay')
      }
      await host.settle()
      const now = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
      const describe = describeIn(host)
      const why = new Map(refused.map((each) => [each.strokeId, each.why]))
      return {
        // In the order they were named, so the answer lines up with the call.
        strokes: asked.flatMap((stroke) => {
          const held = took.has(stroke.id) ? now.get(stroke.id) : undefined
          return held ? [describe(held)] : []
        }),
        unchanged: asked
          .filter((stroke) => !took.has(stroke.id))
          .map((stroke) => ({
            strokeId: stroke.id,
            name: stroke.name,
            why: why.get(stroke.id) ?? 'It was changed or taken off the field while the audio of its pass was rendered.',
          })),
        ...(isHeard(host) ? {} : { note: NOTHING_SOUNDS }),
      }
    },
  },
  {
    name: 'remove_strokes',
    title: 'Delete strokes',
    description: 'Takes strokes off the timeline: Delete on a selected stroke. One undo step; undo brings them back.',
    area: 'strokes',
    input: object(
      { strokeIds: list('The strokes to remove.', STROKE_ID, { minItems: 1, maxItems: 256 }) },
      ['strokeIds'],
    ),
    run: async (args: { strokeIds: string[] }, host) => {
      const ids = new Set(args.strokeIds.map((id) => findStroke(host, id).id))
      host.arrangement.commit(
        host.arrangement.strokes.filter((stroke) => !ids.has(stroke.id)),
        ids.size === 1 ? 'Delete stroke' : 'Delete strokes',
      )
      const selected = host.state().selectedId
      if (selected !== null && ids.has(selected)) host.select(null)
      await host.settle()
      return { removed: ids.size, total: host.arrangement.strokes.length }
    },
  },
  {
    name: 'duplicate_strokes',
    title: 'Duplicate strokes',
    description:
      'Copies strokes, each with its level, fades and everything else it has; a copy plays through the same effects, which belong to the sound. Each copy lands right after its original (or at the start of its rows when there is no room), as Duplicate does. With shiftSec, shiftRows or both, every copy is placed that far from its original instead and the original stays where it is: what dragging a stroke with Option held (Ctrl off a Mac) does. One undo step.',
    area: 'strokes',
    input: object(
      {
        strokeIds: list('The strokes to copy.', STROKE_ID, { minItems: 1, maxItems: 64 }),
        shiftSec: number('Place each copy this many seconds after (or, negative, before) its original.', {
          minimum: -MAX_LOOP_LENGTH_SEC,
          maximum: MAX_LOOP_LENGTH_SEC,
        }),
        shiftRows: integer('Place each copy this many rows further down the field (or, negative, up): nearer or further away in the depth.', {
          minimum: -ROOM_ROWS,
          maximum: ROOM_ROWS,
        }),
      },
      ['strokeIds'],
    ),
    run: async (args: { strokeIds: string[]; shiftSec?: number; shiftRows?: number }, host) => {
      withinLoop('shiftSec', args.shiftSec)
      const placed = args.shiftSec !== undefined || args.shiftRows !== undefined
      const copies = args.strokeIds.map((id) => {
        const stroke = findStroke(host, id)
        return placed
          ? moveClipRows(moveClip({ ...stroke, id: createRegionId() }, args.shiftSec ?? 0), args.shiftRows ?? 0)
          : duplicateClip(stroke)
      })
      host.arrangement.commit(
        [...host.arrangement.strokes, ...copies],
        copies.length === 1 ? 'Duplicate stroke' : 'Duplicate strokes',
      )
      host.select(copies[copies.length - 1].id)
      await host.settle()
      return { copies: copies.map(describeIn(host)), total: host.arrangement.strokes.length }
    },
  },
  {
    name: 'erase_span',
    title: 'Erase part of the field',
    description:
      'Takes the paint between two times off strokes, as the eraser does: a stroke inside the span goes, one that crosses an edge is shortened, one that spans it is split in two. Limit it to some strokes or one sound, else every stroke in the span is erased. One undo step.',
    area: 'strokes',
    input: object(
      {
        fromSec: number('Start of the span.', { minimum: 0, maximum: MAX_LOOP_LENGTH_SEC }),
        toSec: number('End of the span.', { minimum: 0, maximum: MAX_LOOP_LENGTH_SEC }),
        strokeIds: list('Only these strokes.', STROKE_ID, { maxItems: 256 }),
        soundId: { ...SOUND_ID, description: 'Only strokes of this sound.' },
      },
      ['fromSec', 'toSec'],
    ),
    run: async (args: { fromSec: number; toSec: number; strokeIds?: string[]; soundId?: number }, host) => {
      if (args.toSec <= args.fromSec) fail('toSec has to be after fromSec.')
      withinLoop('fromSec', args.fromSec)
      withinLoop('toSec', args.toSec)
      const only = args.strokeIds ? new Set(args.strokeIds.map((id) => findStroke(host, id).id)) : null
      const before = host.arrangement.strokes
      const next = before.flatMap((stroke) =>
        (only === null || only.has(stroke.id)) &&
        (args.soundId === undefined || stroke.sampleId === args.soundId)
          ? eraseSpan(stroke, args.fromSec, args.toSec)
          : [stroke],
      )
      host.arrangement.commit(next, 'Erase')
      const selected = host.state().selectedId
      if (selected !== null && !next.some((stroke) => stroke.id === selected)) host.select(null)
      await host.settle()
      const beforeIds = new Set(before.map((stroke) => stroke.id))
      const after = host.arrangement.strokes
      return {
        erased: `${args.fromSec} to ${args.toSec} s`,
        removed: before.filter((stroke) => !after.some((entry) => entry.id === stroke.id)).length,
        changed: after
          .filter((stroke) => {
            const was = before.find((entry) => entry.id === stroke.id)
            return was !== undefined && (was.startSec !== stroke.startSec || was.durationSec !== stroke.durationSec)
          })
          .map(describeIn(host)),
        split: after.filter((stroke) => !beforeIds.has(stroke.id)).map(describeIn(host)),
        total: after.length,
      }
    },
  },
  {
    name: 'split_strokes',
    title: 'Split strokes',
    description:
      `Cuts strokes at a time on the timeline: Split (Mod+E, at the playhead; Split here in a stroke's menu, at the pointer). Nothing is taken off a stroke: its pieces lie end to end and each plays the part of the sound it played, at the level it played. It is what comes before moving, deleting, muting, reversing, fading or levelling a part of a stroke by itself (update_strokes, remove_strokes with the piece's id). The first piece keeps the stroke's id and its fade in, the last has its fade out, and level automation is cut where the stroke is, with the level that played at the cut. Each stroke is cut once, exactly at atSec, into two pieces. A stroke that repeats its sound and is cut inside a repeat gives a second piece that begins partway into that repeat (phaseSec in list_strokes) and comes round to the top of the sound as the stroke did; where that piece ends before the sound comes round, it plays the sound once from the cut (its offsetSec). Limit it to some strokes or one sound, else every stroke that sounds across atSec is cut. A stroke atSec does not lie on, or lies within ${SPLIT_SHORTEST} of an end of, is left as it is and listed under unchanged with why. A cut by itself leaves the sound as it was: where it falls partway through a sound the piece before it runs on for 5 ms, fading, and the piece after it comes up under it over the same 5 ms, so the two sum to the stroke. What does change, and the answer says so under heard: a fade a cut falls inside ends at the cut, strokes that share a row cross-fade with the pieces otherwise than they did with the stroke, and each piece of a stroke left to chance is drawn on its own from then on. And where the tempo is changed later, the pieces of a sound that does not keep time stay on their beats and no longer lie end to end. One undo step.`,
    area: 'strokes',
    input: object(
      {
        atSec: number('Where to cut, in seconds on the timeline. It is taken as given: it does not snap.', { minimum: 0, maximum: MAX_LOOP_LENGTH_SEC }),
        strokeIds: list('Only these strokes.', STROKE_ID, { maxItems: 256 }),
        soundId: { ...SOUND_ID, description: 'Only strokes of this sound.' },
      },
      ['atSec'],
    ),
    run: async (args: { atSec: number; strokeIds?: string[]; soundId?: number }, host) => {
      withinLoop('atSec', args.atSec)
      const named = args.strokeIds ? args.strokeIds.map((id) => findStroke(host, id)) : null
      const before = host.arrangement.strokes
      const asked = (named ?? before).filter((stroke) => args.soundId === undefined || stroke.sampleId === args.soundId)
      const only = new Set(asked.map((stroke) => stroke.id))
      const outcome = splitStrokesAt(before, args.atSec, only)
      const { strokes, cut } = outcome
      const why = (stroke: SampleRegion): string => {
        const held = splitHeld(stroke, args.atSec)
        if (held === 'away') return `It does not sound across ${args.atSec} s: it runs from ${round(stroke.startSec)} to ${round(clipEndSec(stroke))} s.`
        if (held === 'loading') return 'Its sound is still loading: it can be split once it is decoded (soundNotDecodedYet in list_strokes).'
        return `${args.atSec} s is within ${SPLIT_SHORTEST} of one of its ends (${round(stroke.startSec)} to ${round(clipEndSec(stroke))} s): a piece is ${SPLIT_SHORTEST} long at the least.`
      }
      // Nothing to cut is a refusal, with why: a call that changed nothing should not read as one that did.
      if (cut.length === 0) {
        const near = asked.find((stroke) => splitHeld(stroke, args.atSec) !== 'away')
        fail(
          near
            ? `Nothing was split. "${near.name}": ${why(near)}`
            : `Nothing was split: none of ${named || args.soundId !== undefined ? 'those strokes' : 'the strokes on the field'} sounds across ${args.atSec} s. Call list_strokes for where each starts and ends.`,
        )
      }
      host.arrangement.commit(strokes, cut.length === 1 ? 'Split stroke' : 'Split strokes')
      await host.settle()
      const now = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
      const describe = describeIn(host)
      const wasCut = new Set(cut.map(({ of }) => of.id))
      const heard = splitAsides(outcome)
      return {
        split: cut.map(({ of, pieces }) => ({
          strokeId: of.id,
          // Where the cut was made: atSec.
          splitAtSec: round(pieces[1].startSec),
          pieces: pieces.flatMap((piece) => {
            const held = now.get(piece.id)
            return held ? [describe(held)] : []
          }),
        })),
        // What of the cut changes the sound past the join: a fade or a cross-fade it fell inside, a stroke left to chance.
        ...(heard.length > 0 ? { heard } : {}),
        // Only the strokes that were named: with none named, a stroke the place does not lie on was not asked about.
        ...(named
          ? {
              unchanged: asked
                .filter((stroke) => !wasCut.has(stroke.id))
                .map((stroke) => ({ strokeId: stroke.id, name: stroke.name, why: why(stroke) })),
            }
          : {}),
        total: host.arrangement.strokes.length,
      }
    },
  },
  {
    name: 'select_span',
    title: 'Select a part of strokes',
    description:
      `Selects the part of strokes that lies between two times, as a drag from the open field across them does, or Shift and a drag along one: a selection of time. The part is tinted on each stroke, those strokes are the selection, and with the loop stopped the playhead goes to where the part starts. The person's Copy, Cut, Paste, Delete, Duplicate, Split, Crop, Mute and Reverse, the arrow keys and a drag then work on the part alone. By stroke ids, or by a sound, or with neither every stroke that lies there. An end within ${PART_SHORTEST} of an end of a stroke is taken as that end, and a stroke with less than ${PART_SHORTEST} between the two times has no part. Where the two times take in all of every stroke meant, it is those strokes that are selected and there is no part (whole in the answer). Selecting anything else lets go of the part: select_stroke, with null for nothing. Selection only points things out to the person; your own edit of a part is edit_span, which takes the two times and needs no selection.`,
    area: 'strokes',
    input: object(SPAN_INPUT, ['fromSec', 'toSec']),
    run: async (args: SpanArgs, host) => {
      const asked = spanOf(host, args)
      const held = host.selectPart(asked.fromSec, asked.toSec, asked.ids) ?? fail('No stroke lies there any more.')
      await host.settle()
      const { selectedPart, selectedIds } = host.state()
      return {
        ...(selectedPart
          ? { selectedPart: { fromSec: round(selectedPart.fromSec), toSec: round(selectedPart.toSec), parts: describeParts(host, selectedPart) } }
          : { whole: 'The two times take in all of each stroke: the strokes are selected, and there is no part.' }),
        selectedStrokeIds: selectedIds.length > 0 ? selectedIds : held.ids,
      }
    },
  },
  {
    name: 'edit_span',
    title: 'Edit a part of strokes',
    description:
      `Edits the part of strokes that lies between two times and leaves the rest of each stroke as it was: what the person's keys and drags do with a part selected (select_span). By stroke ids, or by a sound, or with neither every stroke that lies there; never by what is selected. action is one of: "delete", the part goes and leaves a gap (Delete, and Cut); "duplicate", the part again right after itself, up to the end of the piece (Mod+D); "crop", the part stays and the rest of those strokes goes (Mod+Shift+J); "split", cuts at both ends and takes nothing off (Mod+E with a part selected); "mute" and "unmute", the part alone; "reverse", the part alone is turned round and plays the same part of its sound the other way (R; of a stroke that repeats from an offsetSec, a part that much earlier in its sound); "move", the part comes out of its strokes and lands shiftSec later and shiftRows further down the field (a drag of the part, or the arrow keys by a step); "copy", a copy of it lands there and the strokes stay whole (the same drag with Option held, Ctrl off a Mac; Copy and Paste). Each stroke is cut at the two ends of the part as split_strokes cuts, so what holds there holds here: the pieces each play the part of the sound they played at the level that played, an end within ${PART_SHORTEST} of an end of a stroke is that end, a stroke that repeats its sound and is cut inside a repeat gives a piece that begins partway into that repeat (phaseSec in list_strokes) and comes round to the top of the sound as the stroke did, for 5 ms at a cut made partway through a sound the piece before it runs on, fading, while the next comes up under it so the two sum to the stroke, and the answer says under heard what else of the cuts changes the sound. A part that is laid somewhere (duplicate, move, copy) takes the place of what its own sound had there on the rows it shares: strokes of other sounds, and on other rows, are left as they are, and lie over it; the answer names what gave way (tookThePlaceOf), and a stroke that lost its middle is then two strokes, the second under a new id (list_strokes). move and copy go no further than keeps all of the part inside the piece and the field, and the answer says how far it went. A stroke whose sound is still loading cannot be cut and is left out (leftOut, with why). One undo step.`,
    area: 'strokes',
    input: object(
      {
        action: choice('What to do with the part.', SPAN_ACTIONS),
        ...SPAN_INPUT,
        shiftSec: number('For move and copy: how many seconds later (or, negative, earlier) the part lands.', {
          minimum: -MAX_LOOP_LENGTH_SEC,
          maximum: MAX_LOOP_LENGTH_SEC,
        }),
        shiftRows: integer('For move and copy: how many rows further down the field (or, negative, up) the part lands.', {
          minimum: -ROOM_ROWS,
          maximum: ROOM_ROWS,
        }),
      },
      ['action', 'fromSec', 'toSec'],
    ),
    run: async (args: SpanArgs & { action: SpanAction; shiftSec?: number; shiftRows?: number }, host) => {
      const range = spanOf(host, args)
      const before = host.arrangement.strokes
      const carved = carveRange(before, range)
      const leftOut = carved.loading.map((stroke) => ({
        strokeId: stroke.id,
        name: stroke.name,
        why: 'Its sound is still loading: a part of it can be taken once it is decoded (soundNotDecodedYet in list_strokes).',
      }))
      if (carved.inside.length === 0) {
        fail(
          carved.loading.length > 0
            ? `Nothing was changed. "${carved.loading[0].name}" is still loading: a part of it can be taken once its sound is decoded (soundNotDecodedYet in list_strokes).`
            : `Nothing was changed: no part of those strokes can be cut out between ${args.fromSec} and ${args.toSec} s.`,
        )
      }
      const carries = args.action === 'move' || args.action === 'copy'
      if (!carries && (args.shiftSec !== undefined || args.shiftRows !== undefined)) fail('shiftSec and shiftRows are for move and copy.')
      if (carries) withinLoop('shiftSec', args.shiftSec)

      // What the edit comes to: the field after it, the pieces that are the part now, what it is called in the
      // history, what of the cuts it made changes the sound, and for a part that was laid somewhere what it landed on.
      const made = splitAsides(carved)
      const edit = (): {
        strokes: readonly SampleRegion[]
        pieces: readonly SampleRegion[]
        label: string
        heard: readonly string[]
        gaveWay?: readonly GaveWay[]
        more?: object
      } => {
        switch (args.action) {
          case 'delete':
            return { strokes: removeRange(before, range).strokes, pieces: [], label: 'Delete part', heard: made, more: { removed: carved.inside.length } }
          case 'crop': {
            if (carved.cut.length === 0) fail('Nothing was cropped: the two times take in all of each of those strokes already.')
            const { strokes, kept } = cropRange(before, range)
            return { strokes, pieces: kept, label: 'Crop', heard: made }
          }
          case 'split':
            if (carved.cut.length === 0) fail('Nothing was split: the two times are at the ends of those strokes, or outside them.')
            return { strokes: carved.strokes, pieces: carved.inside, label: carved.cut.length === 1 ? 'Split stroke' : 'Split strokes', heard: made }
          case 'mute':
          case 'unmute': {
            const muted = args.action === 'mute'
            const { strokes, changed } = changeRange(before, range, (piece) => ({ ...piece, muted }))
            return { strokes, pieces: changed, label: muted ? 'Mute part' : 'Unmute part', heard: made }
          }
          case 'reverse': {
            const { strokes, changed } = changeRange(before, range, reverseClip)
            return { strokes, pieces: changed, label: 'Reverse part', heard: made }
          }
          case 'duplicate': {
            const laid =
              duplicateRange(before, range, LOOP_LENGTH_SEC) ??
              fail(
                endsWithLoop(range, LOOP_LENGTH_SEC)
                  ? 'Nothing was duplicated: the part ends where the piece does, and there is no room after it.'
                  : 'Nothing was duplicated.',
              )
            return {
              strokes: laid.strokes,
              pieces: laid.laid,
              label: 'Duplicate part',
              // The strokes are cut only where the copy landed: none is made at the start of the part.
              heard: laid.asides,
              gaveWay: laid.gaveWay,
              more: { laidFromSec: round(laid.fromSec), laidToSec: round(laid.toSec) },
            }
          }
          case 'move':
          case 'copy': {
            if (args.shiftSec === undefined && args.shiftRows === undefined) fail(`Give shiftSec, shiftRows or both: where the part is to ${args.action === 'move' ? 'go' : 'be copied to'}.`)
            const lifted = liftRange(before, range, true) ?? fail('Nothing was moved.')
            const carried = carryLifted(lifted, args.shiftSec ?? 0, args.shiftRows ?? 0, args.action === 'copy', LOOP_LENGTH_SEC, ROOM_ROWS)
            if (carried.deltaSec === 0 && carried.deltaRows === 0) {
              fail('Nothing was moved: the part has no room to go that way inside the piece and the field. list_strokes and get_state say how long the piece is and how many rows the field has.')
            }
            return {
              strokes: carried.strokes,
              pieces: carried.moved,
              label: args.action === 'copy' ? 'Copy part' : 'Move part',
              // A copy leaves its strokes whole where it came from: only where it landed is anything cut.
              heard: carried.asides,
              gaveWay: carried.gaveWay,
              // How far it went: less than was asked where the piece or the field ends sooner.
              more: { wentSec: round(carried.deltaSec), wentRows: carried.deltaRows },
            }
          }
        }
      }
      const { strokes, pieces, label, heard, gaveWay, more } = edit()
      host.arrangement.commit(strokes, label)
      const selected = host.state().selectedId
      if (selected !== null && !strokes.some((stroke) => stroke.id === selected)) host.select(null)
      await host.settle()
      const now = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
      const describe = describeIn(host)
      return {
        action: args.action,
        part: `${round(range.fromSec)} to ${round(range.toSec)} s`,
        of: carved.of.map((stroke) => stroke.id),
        // The part as it is now: the pieces that were changed, laid or kept. None after a delete.
        strokes: pieces.flatMap((piece) => {
          const held = now.get(piece.id)
          return held ? [describe(held)] : []
        }),
        ...more,
        // What strokes of the part's own sound gave up where it landed: their ids may have changed (list_strokes).
        ...(gaveWay && gaveWay.length > 0
          ? { tookThePlaceOf: gaveWay.map((gone) => ({ soundId: gone.sampleId, name: gone.name, row: gone.row, fromSec: round(gone.fromSec), toSec: round(gone.toSec) })) }
          : {}),
        ...(heard.length > 0 ? { heard } : {}),
        ...(leftOut.length > 0 ? { leftOut } : {}),
        total: host.arrangement.strokes.length,
      }
    },
  },
  {
    name: 'clear_strokes',
    title: 'Clear the field',
    description:
      'Takes every stroke off the timeline: the Clear button. The sounds keep their mixer strips and effects. One undo step, so undo brings everything back; still, ask the person before clearing work they made.',
    area: 'strokes',
    input: NO_ARGUMENTS,
    run: async (_args, host) => {
      const removed = host.arrangement.strokes.length
      host.arrangement.commit([], 'Clear field')
      host.select(null)
      await host.settle()
      return { removed, total: host.arrangement.strokes.length }
    },
  },
  {
    name: 'set_depth',
    title: 'Set the depth of the field',
    description: `Sets how much a stroke's height on the field does to its sound: Depth in the paint toolbar. A stroke on the top row is in front: at its own level, bright, dry and in the middle. Each row down moves it back, and ${DEPTH_ROWS} rows down it is fully back: ${-DEPTH_LEVEL_DB} dB quieter, its top end at ${DEPTH_FAR_HZ} Hz, more room than stroke, and off to one side or the other on the way (right, middle, left, middle, every ${PAN_WEAVE_ROWS} rows, wider the further back). amount scales all of it: 1 is the whole effect, 0 makes every row sound the same. Every stroke on the field is rewritten for it, in one undo step; depth changes that follow one another undo together. list_strokes gives each stroke's place.`,
    area: 'strokes',
    input: object(
      { amount: number('0 (every row sounds the same) to 1 (the whole effect).', { minimum: 0, maximum: 1 }) },
      ['amount'],
    ),
    run: async (args: { amount: number }, host) => {
      host.arrangement.setDepth(args.amount)
      await host.settle()
      return { depth: host.arrangement.snapshot.depth, strokes: host.arrangement.strokes.map(describeIn(host)) }
    },
  },
  {
    name: 'set_age',
    title: 'Set how fast strokes age',
    description: `Sets how fast the strokes on the field age: Age in the paint toolbar. While the loop plays, each time it comes round every stroke that was not painted or changed since the last time sinks this many rows back through the room, so it plays quieter, duller and further away as its row says (see set_depth). At the back wall (the last of the ${ROOM_ROWS} rows) it has nowhere to sink and fades instead, ${AGE_FADE_DB_PER_ROW} dB for each row it could not sink, and once its own level would pass ${STROKE_GAIN_MIN_DB} dB it is gone from the field. 0 keeps every stroke where it was put, which is how a new piece starts. Painting a stroke or changing one (update_strokes) keeps it where it is for the pass in which that was done, so what is being worked on stays in front; moving a stroke back up the field gives it its time again. Age itself is no undo step and undo does not bring back a stroke that aged away; setting the age is one. Nothing ages while the loop is stopped. list_strokes says how many passes each stroke has left.`,
    area: 'strokes',
    input: object(
      { rows: choice('Rows a stroke left alone sinks each time the loop comes round; 0 keeps the strokes.', AGE_ROWS) },
      ['rows'],
    ),
    run: async (args: { rows: number }, host) => {
      host.arrangement.setAge(args.rows)
      await host.settle()
      return { ageRows: host.arrangement.snapshot.age, strokes: host.arrangement.strokes.map(describeIn(host)) }
    },
  },
  {
    name: 'set_vibe',
    title: 'Set the vibe of the piece',
    description: `Sets the vibe: Vibe in the paint toolbar, the sound of the whole piece. One choice sets two things. The room: what a stroke further back on the field is sent into (see set_depth), so a vibe changes what the back of the field sounds like and leaves the front row alone. The medium: what the whole mix is put on after the master's reverb, with its saturation, wobble, narrowed band and its own noise. amount is how much of the vibe there is, 0 (none of it, the clean piece) to 1 (all of it); everything a vibe changes grows with it. The vibes: ${VIBES.map((vibe) => `"${vibe.id}": ${vibe.text}`).join(' ')} Give id, amount or both; what is left out stays. The vibe is saved with the piece and is in an export. Picking a vibe is one undo step; changes of the amount that follow one another undo together. A medium adds its noise only while there is sound and for a few seconds after, and delays what is heard by a few milliseconds.`,
    area: 'strokes',
    input: object({
      id: choice(
        'The vibe.',
        VIBES.map((vibe) => vibe.id),
      ),
      amount: number(`0 (none of it) to 1 (all of it). "${CLEAN_VIBE}" has nothing to turn up.`, { minimum: 0, maximum: 1 }),
    }),
    run: async (args: Partial<VibeSetting>, host) => {
      if (args.id === undefined && args.amount === undefined) fail('Give id, amount or both.')
      host.arrangement.setVibe(args)
      await host.settle()
      return describeVibe(host.arrangement.snapshot.vibe)
    },
  },
  {
    name: 'select_stroke',
    title: 'Select a stroke',
    description:
      'Selects a stroke on the field (or with null, nothing), as a click on it does: the toolbar then shows its mute, reverse and size, and the Strokes channel ("sound") shows its sound\'s effects. With add, the stroke joins what is selected, as Shift and a click on it does: it is then the one the toolbar shows, the others stay selected with it, and the person\'s Mute, Reverse, Delete, Copy, Cut, Duplicate, Split and Merge, the arrow keys and a drag on one of them, and Quantize in a piece read by BPM, work on all of them. Selection only points things out to the person; your own edits take stroke ids and need no selection.',
    area: 'strokes',
    input: object(
      {
        strokeId: { type: ['string', 'null'], description: 'The stroke to select, or null to select nothing.' },
        add: boolean('Add it to the strokes that are selected (true), instead of selecting it by itself.'),
      },
      ['strokeId'],
    ),
    run: async (args: { strokeId: string | null; add?: boolean }, host) => {
      host.select(args.strokeId === null ? null : findStroke(host, args.strokeId).id, args.add === true)
      await host.settle()
      const { selectedId, selectedIds } = host.state()
      // Several are named only where there are several: the one above is the last of them.
      return { selectedStrokeId: selectedId, ...(selectedIds.length > 1 ? { selectedStrokeIds: selectedIds } : {}) }
    },
  },
  {
    name: 'merge_strokes',
    title: 'Merge strokes into one',
    description:
      'Makes one stroke of several: Merge on the menu of a selected stroke (Mod+J). The strokes are rendered to one piece of audio, which is kept as a take ("Merged 3", source "take" in list_sounds), and one stroke of that take stands where they were, from the start of the first to the end of the last; the strokes that were merged go. One undo step. The merged stroke sounds as its parts did. What they share stays live, and what they do not is in the audio: strokes on one line of the field (the same row and size) leave a stroke on that line, whose place is still its row\'s, and otherwise each stroke\'s place and the room it rang in are in the audio and the merged stroke sits in front (row 0, where a place does nothing; one row tall when the usual two are taken); strokes that play through one channel of the mix leave a take that plays through that channel too, its level, pan and effects still on the mixer, and otherwise each channel is in the audio and the take has a channel of its own with nothing set (place and channel in the answer say which: kept or printed, joined or printed). The cross-fades the strokes had on the field are in the audio, and a stroke that is not merged keeps a fade it had from one that is: it is written into that stroke. The merged stroke is put where it cross-fades with nothing. Only then is it not quite its parts, and the answer says so: with a printed place and the front rows taken it sits on the first open line behind them, its level made up, and sounds a little further off (setBack); with no line open at all it lies over another stroke and cross-fades with it (liesOver). Muted strokes are not merged and stay where they are; a mute or a solo on the mixer is not in the audio. The result is audio: it no longer follows the tempo or the key, plays on every pass whatever the chance of its parts was, and holds the chord each part plays first. Fails with fewer than two strokes that sound, while a sound of them is still loading, and when a stroke changed while the audio was made.',
    area: 'strokes',
    input: object({ strokeIds: list('The strokes to merge: two or more.', STROKE_ID, { minItems: 2, maxItems: 256 }) }, ['strokeIds']),
    needsAudio: true,
    run: async (args: { strokeIds: string[] }, host) => {
      needEngine(host)
      const ids = [...new Set(args.strokeIds.map((id) => findStroke(host, id).id))]
      const outcome = await host.mergeStrokes(ids)
      await host.settle()
      if (!outcome.merged) fail(outcome.reason)
      return {
        merged: outcome.parts,
        ...(outcome.left > 0 ? { leftMuted: outcome.left } : {}),
        place: outcome.place,
        channel: outcome.channel,
        ...(outcome.back > 0 ? { setBack: MERGE_SET_BACK } : {}),
        ...(outcome.over ? { liesOver: MERGE_LIES_OVER } : {}),
        stroke: describeIn(host)(outcome.stroke),
        total: host.arrangement.strokes.length,
        ...(host.state().takesPersistent ? {} : { note: 'This browser is not keeping takes: they last until the page closes.' }),
      }
    },
  },
  {
    name: 'set_paint_tool',
    title: 'Pick the paint tool',
    description:
      'Sets the tool the person\'s pointer has on the field: select (move, resize, fade), paint (lay down the brush), erase, or automate (draw level). It changes what their next drag does, not what your tools do. pencil is their switch for a pen on a touch screen: on, once a pen has touched the screen it paints whatever tool is picked (erase and automate still take it) and a finger selects; off, pen and finger both use the tool.',
    area: 'strokes',
    input: object({
      tool: choice('The tool.', PAINT_TOOLS.map((entry) => entry.tool)),
      pencil: boolean('A pen paints and a finger selects (true), or both use the tool that is picked (false).'),
    }),
    run: async (args: { tool?: PaintTool; pencil?: boolean }, host) => {
      if (args.tool === undefined && args.pencil === undefined) fail('Give a tool, pencil, or both.')
      if (args.tool !== undefined) host.setTool(args.tool)
      if (args.pencil !== undefined) host.setPencil(args.pencil)
      await host.settle()
      const state = host.state()
      // The pencil is reported when it was asked about, so a plain pick answers as it always did.
      return args.pencil === undefined ? { tool: state.tool } : { tool: state.tool, pencil: state.pencil }
    },
  },
  {
    name: 'set_brush',
    title: 'Pick the brush',
    description: `Makes a sound the brush, as a click on its row in the browser does: the person's next stroke paints it, the paint tool is picked, and a sample instrument (granular synth, sampler) plays it. rows sets the brush size, 1 to ${MAX_STROKE_ROWS}. vary sets how far each new stroke of a factory sound is from the sound as listed (Vary, under Randomize in the right-click menu of a stroke or a sample and at the head of a sound's chain), kind by kind in per cent: chords (how often it is played on another chord of the piece's key, a third away first, and notes an octave away), speed (a phrase up to twice or half as fast; one that comes round at double or half time), pattern (rests spread evenly through a phrase, neighbours changing places, a chord without one upper note) and touch (each note a little harder or softer, early or late, a few cents off). Kinds left out stay as they are. Every such stroke, the person's or add_strokes', plays the sound once more that much differently and keeps it, so the piece plays back the same; with all four at 0 a stroke is the sound itself. Strokes already there do not change. On a station in control mode Vary is off: a stroke laid there takes the sound as it is listed, and the answer says so.`,
    area: 'strokes',
    input: object({
      soundId: SOUND_ID,
      rows: integer('Brush size in rows; thicker is louder.', { minimum: 1, maximum: MAX_STROKE_ROWS }),
      vary: object(
        Object.fromEntries(
          VARY_KINDS.map((kind) => [kind, integer(`How far a new stroke is from its sound in its ${kind}, in per cent, in steps of ${VARY_STEP}.`, { minimum: 0, maximum: 100 })]),
        ),
      ),
    }),
    run: async (args: { soundId?: number; rows?: number; vary?: Partial<VaryAmounts> }, host) => {
      if (args.soundId === undefined && args.rows === undefined && (args.vary === undefined || Object.keys(args.vary).length === 0)) {
        fail('Give a soundId, rows, vary, or any of them together.')
      }
      if (args.soundId !== undefined) host.pickBrush(paintSound(host, args.soundId))
      if (args.rows !== undefined) host.setBrushRows(args.rows)
      if (args.vary !== undefined) host.setVary(args.vary)
      await host.settle()
      const state = host.state()
      return {
        brush: state.brush ? { soundId: state.brush.id, name: state.brush.name } : null,
        brushRows: state.brushRows,
        vary: state.vary,
        tool: state.tool,
        // What the app says to the person in the place of Vary.
        ...(args.vary !== undefined && remoteOf(host) ? { note: VARY_OFF_ON_REMOTE } : {}),
      }
    },
  },
]
