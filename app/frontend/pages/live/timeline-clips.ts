// Every number a clip edit changes lives here, so the drawing and the audio
// can never disagree: the timeline renders from these helpers and the clip
// scheduler plays from them.

import { endsInTime } from '@/audio/factory-sounds'
import { TIME_BASE } from '@/audio/tempo'

import {
  DEFAULT_STROKE_ROWS,
  LOOP_LENGTH_SEC,
  ROOM_ROWS,
  clampRows,
  clampStrokeGainDb,
  createRegionId,
  gridFitsPiece,
  snapEndSec,
  snapInsideSec,
  stepAfterSec,
  type AutomationPoint,
  type SampleRegion,
} from './timeline-model'

/** A clip can never be trimmed shorter than this — below it there is nothing to grab. */
export const MIN_CLIP_SEC = 0.05

/**
 * Two things on the timeline that lie no further into each other than this
 * only touch. Beats in seconds leave float dust: at 100 bpm a stroke painted
 * up to a beat can end a hair past where the next one starts on it.
 */
export const TOUCH_SLACK_SEC = 1e-6

export interface ClipFades {
  fadeInSec: number
  fadeOutSec: number
}

export function clipEndSec(clip: SampleRegion): number {
  return clip.startSec + clip.durationSec
}

/** The lowest top row a stroke `rows` tall can have and still be whole inside the room. */
export function rowLimit(rows: number): number {
  return Math.max(0, ROOM_ROWS - rows)
}

/** The first row where a stroke of this span overlaps nothing; null when the field is full there. */
export function openRow(strokes: readonly SampleRegion[], startSec: number, endSec: number, rows: number, limit: number): number | null {
  const busy = strokes.filter((stroke) => stroke.startSec < endSec && clipEndSec(stroke) > startSec)
  for (let row = 0; row <= limit; row += 1) {
    if (busy.every((stroke) => stroke.row + stroke.rows <= row || stroke.row >= row + rows)) return row
  }
  return null
}

/** The first row where a stroke of this span overlaps nothing; the top when the field is full there. */
export function freeRow(strokes: readonly SampleRegion[], startSec: number, endSec: number, rows: number, limit: number): number {
  return openRow(strokes, startSec, endSec, rows, limit) ?? 0
}

/**
 * Length of one pass of the source: the part the stroke repeats, from
 * `offsetSec` to the source's end. A stroke enters it at the top, or
 * `phaseSec` into it. Null until decoded.
 */
export function passLengthSec(clip: SampleRegion): number | null {
  if (clip.sourceDurationSec == null) return null
  return Math.max(MIN_CLIP_SEC, clip.sourceDurationSec - clip.offsetSec)
}

/**
 * How close to a repeat is on it, in seconds: float dust (`TOUCH_SLACK_SEC`),
 * and no closer than `isClipLooping` tells a second pass by, a millionth of
 * the pass. So a stroke kept as one that comes round still comes round when
 * it is turned round: its first hair before a repeat is then its last hair
 * after one. The thousandth more keeps the two from disagreeing on the last
 * bit of a float. On a sound of five minutes that is 0.3 ms: a cut that
 * close to a repeat is on it, and the piece after it plays that much sooner
 * or later than the stroke did. Under about 20 s it is less than one frame
 * of the audio.
 */
function repeatSlackSec(pass: number): number {
  return Math.max(TOUCH_SLACK_SEC, pass * 1.001e-6)
}

/** How far into its first repeat the stroke begins, in seconds: 0 at the top. */
export function clipPhaseSec(clip: SampleRegion): number {
  return clip.phaseSec !== undefined && clip.phaseSec > 0 ? clip.phaseSec : 0
}

/**
 * How many passes of the source lie across the stroke: 1 until it outlives
 * the source, then it repeats. One that begins partway into a pass and
 * comes round to the top may be less than a pass long.
 */
export function clipRepeats(clip: SampleRegion): number {
  const pass = passLengthSec(clip)
  if (pass == null) return 1
  if (clipPhaseSec(clip) > 0) return isClipLooping(clip) ? clip.durationSec / pass : 1
  return Math.max(1, clip.durationSec / pass)
}

/** Whether the stroke comes round to the top of its sound: it is longer than what is left of its first pass. */
export function isClipLooping(clip: SampleRegion): boolean {
  const pass = passLengthSec(clip)
  if (pass == null) return false
  return Math.max(1, (clip.durationSec + clipPhaseSec(clip)) / pass) > 1 + 1e-6
}

/** How much of one pass of its sound the stroke plays: all of it once it repeats, and its own length until then. */
export function soundingPassSec(clip: SampleRegion): number | null {
  const pass = passLengthSec(clip)
  if (pass == null) return null
  return isClipLooping(clip) ? pass : Math.min(clip.durationSec, pass)
}

/**
 * The stroke with a phase only where it has a use for one. A stroke that
 * begins partway into its first repeat keeps `phaseSec` while it repeats
 * (`isClipLooping`). One that ends before its sound comes round plays the
 * sound once from where it begins, and that is its `offsetSec`: lengthened
 * later it repeats from there, as a stroke trimmed at its start does. Every
 * edit that makes or shortens a stroke comes through here.
 */
export function settledPhase(clip: SampleRegion): SampleRegion {
  if (clip.phaseSec === undefined) return clip
  const { phaseSec, ...top } = clip
  if (!(phaseSec > TOUCH_SLACK_SEC)) return top
  const pass = passLengthSec(clip)
  // Not decoded yet: there is no telling what it repeats.
  if (pass == null) return clip
  const phase = phaseSec % pass
  if (phase <= repeatSlackSec(pass) || pass - phase <= repeatSlackSec(pass)) return top
  const comesRound = !endsInTime(clip.sampleId) && isClipLooping({ ...clip, phaseSec: phase })
  if (comesRound) return phase === phaseSec ? clip : { ...top, phaseSec: phase }
  return { ...top, offsetSec: clip.offsetSec + phase }
}

/** The stroke with no phase: it begins at `offsetSec`, the top of what it repeats. */
export function fromTheTop(clip: SampleRegion): SampleRegion {
  if (clip.phaseSec === undefined) return clip
  const top = { ...clip }
  delete top.phaseSec
  return top
}

/**
 * The longest a stroke may be for its sound's sake, in seconds. A sound that
 * keeps time and ends (a fill, a rise: `endsInTime`) is whole bars played
 * once: a stroke of it is no longer than what is left of the sound from
 * where the stroke enters it, and ends with it. Any other sound has no such
 * limit, since a longer stroke repeats it, and nor has one that is not
 * decoded yet (`applySourceDuration` holds its stroke to it when it is).
 */
export function mostLengthSec(clip: SampleRegion): number {
  if (!endsInTime(clip.sampleId)) return Infinity
  return passLengthSec(clip) ?? Infinity
}

/**
 * Where in the source the part one pass plays begins, in source seconds. A
 * forward stroke enters there. A reversed stroke reads the same length from
 * its far end back to it, so its part lies `offsetSec` short of the source's
 * end. Null until the sample is decoded.
 */
export function passSourceStartSec(clip: SampleRegion): number | null {
  const pass = passLengthSec(clip)
  if (pass == null || clip.sourceDurationSec == null) return null
  if (!clip.reversed) return clip.offsetSec
  const audible = isClipLooping(clip) ? pass : Math.min(clip.durationSec, pass)
  return Math.max(0, clip.sourceDurationSec - clip.offsetSec - audible)
}

/**
 * Turns the stroke round: it plays what it played, the other way. One that
 * plays its sound once keeps the same part of it. One that repeats keeps its
 * trim, so it repeats as many times as before, and begins where it ended in
 * its repeat (`phaseSec`): a stroke that ended partway through a repeat
 * begins partway into one now, and one that began partway ends there.
 *
 * That is the same seconds of the sound for a stroke that repeats all of it.
 * One that repeats from an offset repeats, backwards, the sound's start up
 * to that offset short of its end (`passSourceStartSec`): as long a part,
 * that much earlier in the sound. A stroke has no word for where the part it
 * repeats ends, only for where it begins.
 */
export function reverseClip(clip: SampleRegion): SampleRegion {
  const reversed = !clip.reversed
  const pass = passLengthSec(clip)
  if (clip.sourceDurationSec == null || pass == null) return { ...clip, reversed }
  if (isClipLooping(clip)) {
    // How far into a repeat it ends is how far short of the top it begins, played the other way.
    const ends = (clipPhaseSec(clip) + clip.durationSec) % pass
    return settledPhase({ ...clip, reversed, phaseSec: pass - ends })
  }
  const offsetSec = Math.max(0, clip.sourceDurationSec - clip.offsetSec - clip.durationSec)
  return { ...clip, reversed, offsetSec }
}

/**
 * The brush size as loudness: the default two rows is the sample's own level,
 * and each doubling of the height is 6 dB.
 */
export function strokeGainDb(rows: number): number {
  return 6 * Math.log2(clampRows(rows) / DEFAULT_STROKE_ROWS)
}

/** Sets the stroke's own level, kept inside its range. */
export function setClipGain(clip: SampleRegion, gainDb: number): SampleRegion {
  const kept = clampStrokeGainDb(gainDb)
  if (kept === clip.gainDb) return clip
  return { ...clip, gainDb: kept }
}

/**
 * How tall a stroke draws its waveform for its own level, as a share of the
 * full height: half for every 10 dB down, the way loudness is heard. So −6 dB
 * is two thirds, −18 dB under a third, and −36 dB a twelfth: nearly flat, and
 * still there. Over 0 dB the quiet parts of the wave fill out.
 */
export function levelWaveScale(gainDb: number): number {
  return 2 ** (gainDb / 10)
}

/** True when two strokes share at least one row of the field. */
export function rowsOverlap(a: SampleRegion, b: SampleRegion): boolean {
  return a.row < b.row + b.rows && b.row < a.row + a.rows
}

/** True once the sample has decoded and the source bounds are known. */
export function isClipTrimmable(clip: SampleRegion): boolean {
  return clip.sourceDurationSec != null
}

function clamp(value: number, min: number, max: number): number {
  if (max < min) return min
  return Math.min(Math.max(value, min), max)
}

/**
 * Keeps the fades inside the clip after its length changed. The pair has to
 * fit as well as each fade on its own — the player ramps to full gain between
 * them, so overlapping fades would play a shape the timeline never drew.
 */
function withClampedFades(clip: SampleRegion): SampleRegion {
  const fadeInSec = clamp(clip.fadeInSec, 0, clip.durationSec)
  const fadeOutSec = clamp(clip.fadeOutSec, 0, clip.durationSec - fadeInSec)
  if (fadeInSec === clip.fadeInSec && fadeOutSec === clip.fadeOutSec) return clip
  return { ...clip, fadeInSec, fadeOutSec }
}

/**
 * Where in the source a stroke enters once `intoSec` is cut off its start. One
 * that repeats enters where the repeat had got to, and at the top of the pass
 * when less than the shortest pass is left of this one. A cut on a repeat lands
 * a hair short of it as often as on it (beats in seconds leave float dust), and
 * entered there the pass would run on past the end of the source.
 */
function sourceEntrySec(clip: SampleRegion, intoSec: number): number {
  const pass = passLengthSec(clip)
  if (pass == null) return clip.offsetSec
  // Counted from where the stroke begins, which is the top of a pass or `phaseSec` into it.
  const into = (clipPhaseSec(clip) + intoSec) % pass
  if (isClipLooping(clip) && pass - into < MIN_CLIP_SEC) return clip.offsetSec
  return clip.offsetSec + into
}

/**
 * The stroke as it enters its sound once `intoSec` is cut off its start: from
 * there on it repeats from where it enters (`sourceEntrySec`), so it begins
 * at the top of what it repeats. With nothing cut off it is as it was.
 *
 * One that begins partway into a repeat and comes round is a piece of what
 * it repeats, and stays one: it enters that much later in its repeat and
 * comes round to the same top, so what it plays after is as it was. Entered
 * anew it would repeat only what is left of the repeat: a hair of the sound,
 * over and over, where it began near the end of one. The caller settles it
 * (`settledPhase`).
 */
function enteredAt(clip: SampleRegion, intoSec: number): SampleRegion {
  if (!(intoSec > 0)) return clip
  const pass = passLengthSec(clip)
  const phase = clipPhaseSec(clip)
  if (pass != null && phase > 0 && isClipLooping(clip)) return { ...clip, phaseSec: (phase + intoSec) % pass }
  return { ...fromTheTop(clip), offsetSec: sourceEntrySec(clip, intoSec) }
}

/** Slides the clip along the timeline, keeping it whole and inside the loop. */
export function moveClip(
  clip: SampleRegion,
  deltaSec: number,
  loopLengthSec: number = LOOP_LENGTH_SEC,
): SampleRegion {
  const startSec = clamp(clip.startSec + deltaSec, 0, Math.max(0, loopLengthSec - clip.durationSec))
  if (startSec === clip.startSec) return clip
  return { ...clip, startSec }
}

/**
 * Drags the left edge: the clip's start moves and playback enters the source
 * later, while the right edge stays where it is. Dragged in past a repeat, a
 * stroke that repeats enters where the repeat had got to, as a piece an erase
 * leaves does. One that begins partway into a repeat keeps the part it
 * repeats while the edge moves in (`enteredAt`), or out as far as the top of
 * that repeat. Dragged out past the top, it enters the sound sooner than the
 * part it repeated, as any stroke does, and repeats from there: with nothing
 * before that part (an offset of 0) the edge stops at the top of the repeat.
 */
export function trimClipStart(clip: SampleRegion, deltaSec: number): SampleRegion {
  if (!isClipTrimmable(clip)) return clip
  // Inward is limited by the minimum length, outward by the source start and
  // the timeline origin — whichever runs out first.
  const maxInward = clip.durationSec - MIN_CLIP_SEC
  const phase = clipPhaseSec(clip)
  const maxOutward = Math.min(clip.offsetSec + phase, clip.startSec)
  const applied = clamp(deltaSec, -maxOutward, maxInward)
  if (applied === 0) return clip
  if (applied < 0 && phase > 0) {
    // One that begins partway into a repeat takes back what lies before it in that repeat, and
    // past the top of the repeat it enters the sound that much sooner.
    const sooner =
      -applied <= phase
        ? { ...clip, phaseSec: phase + applied }
        : { ...fromTheTop(clip), offsetSec: clip.offsetSec + phase + applied }
    return settledPhase(
      withClampedFades({ ...sooner, startSec: clip.startSec + applied, durationSec: clip.durationSec - applied }),
    )
  }
  return settledPhase(
    withClampedFades({
      ...(applied > 0 ? enteredAt(clip, applied) : { ...clip, offsetSec: clip.offsetSec + applied }),
      startSec: clip.startSec + applied,
      durationSec: clip.durationSec - applied,
    }),
  )
}

/**
 * Moves the stroke to other rows, keeping it whole inside the field.
 * `fieldRows` is how many rows the field has: the whole room.
 */
export function moveClipRows(
  clip: SampleRegion,
  deltaRows: number,
  fieldRows: number = ROOM_ROWS,
): SampleRegion {
  const row = clamp(clip.row + Math.round(deltaRows), 0, Math.max(0, fieldRows - clip.rows))
  if (row === clip.row) return clip
  return { ...clip, row }
}

/**
 * Drags the right edge: only the audible length changes. Past the end of the
 * source the stroke repeats it, so the only limit outward is the loop. A
 * sound that keeps time and ends is not repeated: the edge stops at its end
 * (`mostLengthSec`).
 */
export function trimClipEnd(
  clip: SampleRegion,
  deltaSec: number,
  loopLengthSec: number = LOOP_LENGTH_SEC,
): SampleRegion {
  if (clip.sourceDurationSec == null) return clip
  const maxDuration = Math.max(MIN_CLIP_SEC, Math.min(loopLengthSec - clip.startSec, mostLengthSec(clip)))
  const durationSec = clamp(clip.durationSec + deltaSec, MIN_CLIP_SEC, maxDuration)
  if (durationSec === clip.durationSec) return clip
  return settledPhase(withClampedFades({ ...clip, durationSec }))
}

export function setFadeIn(clip: SampleRegion, fadeSec: number): SampleRegion {
  const fadeInSec = clamp(fadeSec, 0, clip.durationSec - clip.fadeOutSec)
  if (fadeInSec === clip.fadeInSec) return clip
  return { ...clip, fadeInSec }
}

export function setFadeOut(clip: SampleRegion, fadeSec: number): SampleRegion {
  const fadeOutSec = clamp(fadeSec, 0, clip.durationSec - clip.fadeInSec)
  if (fadeOutSec === clip.fadeOutSec) return clip
  return { ...clip, fadeOutSec }
}

/**
 * Adopts the decoded length. A clip that has never seen its source takes the
 * whole thing; one the user already trimmed keeps its slice.
 */
export function applySourceDuration(
  clip: SampleRegion,
  sourceDurationSec: number,
  loopLengthSec: number = LOOP_LENGTH_SEC,
): SampleRegion {
  if (clip.sourceDurationSec != null) return withClampedFades({ ...clip, sourceDurationSec })
  // A source longer than the room left in the loop lands trimmed to fit.
  const room = Math.max(MIN_CLIP_SEC, loopLengthSec - clip.startSec)
  const forwards: SampleRegion = clip.fixedLength
    ? { ...clip, reversed: false, sourceDurationSec }
    : {
        // The whole sound from its top: where a stroke enters a sound it has never seen means nothing.
        ...fromTheTop(clip),
        reversed: false,
        sourceDurationSec,
        offsetSec: 0,
        durationSec: Math.max(MIN_CLIP_SEC, Math.min(sourceDurationSec, room)),
      }
  // One painted longer than a sound that keeps time and ends, while that was
  // still decoding, ends with the sound now.
  const held = heldToSound(forwards)
  // A stroke turned round while its sound was still decoding could only take
  // the flag. It turns round now, so it keeps the part it was painted over.
  // What it was told meanwhile of where it enters and begins (`offsetSec`,
  // `phaseSec`) is read as the forward stroke's, and turns round with it.
  return withClampedFades(clip.reversed ? reverseClip(held) : held)
}

/**
 * Fades after overlap crossfades are folded in. Where two strokes that share
 * a row overlap in time, both gain a fade covering the overlap; a longer
 * explicit fade wins. A stroke crossfades with every later neighbour it meets,
 * so a tall stroke that is overlapped on two of its rows fades into both.
 * Strokes on separate rows layer without one, and so does a stroke that sits
 * wholly inside a longer one. Nothing is stored, so moving or trimming a clip
 * recomputes its crossfades for free.
 */
export function effectiveFades(clips: readonly SampleRegion[]): Map<string, ClipFades> {
  const fades = new Map<string, ClipFades>()
  for (const clip of clips) {
    fades.set(clip.id, { fadeInSec: clip.fadeInSec, fadeOutSec: clip.fadeOutSec })
  }

  const ordered = [...clips].sort((a, b) => a.startSec - b.startSec)
  for (let i = 0; i < ordered.length - 1; i++) {
    const earlier = ordered[i]
    for (let j = i + 1; j < ordered.length; j++) {
      const later = ordered[j]
      // In the order they start in: from here on none starts before this one is over.
      if (later.startSec >= clipEndSec(earlier)) break
      // Every neighbour that runs on past this stroke's end, not one inside it.
      if (!rowsOverlap(earlier, later) || clipEndSec(later) <= clipEndSec(earlier)) continue
      const overlap = Math.min(
        clipEndSec(earlier) - later.startSec,
        earlier.durationSec,
        later.durationSec,
      )
      if (overlap <= 0) continue

      const earlierFades = fades.get(earlier.id)
      const laterFades = fades.get(later.id)
      if (!earlierFades || !laterFades) continue
      earlierFades.fadeOutSec = Math.max(earlierFades.fadeOutSec, overlap)
      laterFades.fadeInSec = Math.max(laterFades.fadeInSec, overlap)
    }
  }

  return fades
}

/**
 * The same fades, with the ones that stayed as they were handed on as the very
 * objects they were in `before`: a stroke whose fades did not change is then
 * not drawn again for a change to another.
 */
export function fadesCarriedOver(before: ReadonlyMap<string, ClipFades>, fades: Map<string, ClipFades>): Map<string, ClipFades> {
  for (const [id, now] of fades) {
    const was = before.get(id)
    if (was && was.fadeInSec === now.fadeInSec && was.fadeOutSec === now.fadeOutSec) fades.set(id, was)
  }
  return fades
}

/** Ids of the strokes whose drawn fades come from a crossfade with a neighbour. */
export function crossfadedEdges(
  clips: readonly SampleRegion[],
  fades: ReadonlyMap<string, ClipFades>,
): { fadeIn: Set<string>; fadeOut: Set<string> } {
  const fadeIn = new Set<string>()
  const fadeOut = new Set<string>()
  for (const clip of clips) {
    const effective = fades.get(clip.id)
    if (!effective) continue
    if (effective.fadeInSec > clip.fadeInSec) fadeIn.add(clip.id)
    if (effective.fadeOutSec > clip.fadeOutSec) fadeOut.add(clip.id)
  }
  return { fadeIn, fadeOut }
}

// Automation -----------------------------------------------------------------

/** The level an automation line gives at `t` (0..1 along the stroke); flat at 1 without points. */
export function automationValueAt(points: readonly AutomationPoint[], t: number): number {
  if (points.length === 0) return 1
  if (t <= points[0][0]) return points[0][1]
  for (let i = 1; i < points.length; i++) {
    const [t0, v0] = points[i - 1]
    const [t1, v1] = points[i]
    if (t <= t1) return t1 === t0 ? v1 : v0 + ((v1 - v0) * (t - t0)) / (t1 - t0)
  }
  return points[points.length - 1][1]
}

function clamp01(value: number): number {
  return Math.min(1, Math.max(0, value))
}

/** Adds a breakpoint and says where it landed in the ordered list. */
export function addAutomationPoint(
  clip: SampleRegion,
  t: number,
  value: number,
): { clip: SampleRegion; index: number } {
  const point: AutomationPoint = [clamp01(t), clamp01(value)]
  const index = clip.automation.findIndex(([at]) => at > point[0])
  const at = index < 0 ? clip.automation.length : index
  const automation = [...clip.automation.slice(0, at), point, ...clip.automation.slice(at)]
  return { clip: { ...clip, automation }, index: at }
}

/** Moves a breakpoint; it cannot pass its neighbours, so the line never folds back. */
export function moveAutomationPoint(
  clip: SampleRegion,
  index: number,
  t: number,
  value: number,
): SampleRegion {
  if (index < 0 || index >= clip.automation.length) return clip
  const min = index > 0 ? clip.automation[index - 1][0] : 0
  const max = index < clip.automation.length - 1 ? clip.automation[index + 1][0] : 1
  const automation = clip.automation.map(
    (point, at): AutomationPoint => (at === index ? [clamp(t, min, max), clamp01(value)] : point),
  )
  return { ...clip, automation }
}

export function removeAutomationPoint(clip: SampleRegion, index: number): SampleRegion {
  if (index < 0 || index >= clip.automation.length) return clip
  return { ...clip, automation: clip.automation.filter((_, at) => at !== index) }
}

/** The dB an automation line spans below unity, so halfway down the stroke is −20 dB. */
export const AUTOMATION_RANGE_DB = 40

/** The gain a value on a level line plays at: unity at the top, the whole range down just over the bottom, silence on it. */
function automationGain(value: number): number {
  return value <= 0 ? 0 : 10 ** (((Math.min(1, value) - 1) * AUTOMATION_RANGE_DB) / 20)
}

/** The lowest gain a value over the bottom of a level line plays at. */
const AUTOMATION_LOWEST_GAIN = automationGain(Number.MIN_VALUE)
/** A value just over the bottom: it plays at the lowest gain, where the bottom itself is silence. */
const AUTOMATION_LOWEST_VALUE = 1e-6

/**
 * The value a level line is heard at, at `t` (0..1 along the stroke). The
 * picture joins two points with a straight line, which is one in dB
 * (`automationValueAt`); the engine moves the level between them in a
 * straight line in gain (the brush's trim ramps its gain from one breakpoint
 * to the next), and between two points far apart in level that is louder
 * than the picture. So a line cut at `t` plays what it played with this
 * value at the cut, where the drawn value would turn the stroke down on both
 * sides of it. The two are the same on a point and where the line lies flat.
 */
export function automationHeardAt(points: readonly AutomationPoint[], t: number): number {
  if (points.length === 0) return 1
  if (t <= points[0][0]) return points[0][1]
  for (let i = 1; i < points.length; i++) {
    const [t0, v0] = points[i - 1]
    const [t1, v1] = points[i]
    if (t > t1) continue
    if (t === t1 || t1 === t0 || v0 === v1) return v1
    const g0 = automationGain(v0)
    const gain = g0 + ((automationGain(v1) - g0) * (t - t0)) / (t1 - t0)
    // Under what any value over the bottom plays at: the nearer of silence and that.
    if (gain < AUTOMATION_LOWEST_GAIN) return gain < AUTOMATION_LOWEST_GAIN / 2 ? 0 : AUTOMATION_LOWEST_VALUE
    return Math.min(1, 1 + (20 * Math.log10(gain)) / AUTOMATION_RANGE_DB)
  }
  return points[points.length - 1][1]
}

/**
 * The part of an automation line between two positions, stretched back onto
 * 0..1. `at` reads the line at the two ends: as it is drawn, or as it is
 * heard (`automationHeardAt`).
 */
function sliceAutomation(
  points: readonly AutomationPoint[],
  from: number,
  to: number,
  at: (points: readonly AutomationPoint[], t: number) => number = automationValueAt,
): AutomationPoint[] {
  if (points.length === 0 || to <= from) return []
  const span = to - from
  const inside = points.filter(([t]) => t > from && t < to)
  return [
    [0, at(points, from)],
    ...inside.map(([t, value]): AutomationPoint => [(t - from) / span, value]),
    [1, at(points, to)],
  ]
}

// Erase ----------------------------------------------------------------------

/**
 * Takes the paint between two timeline seconds off a stroke. What is left is
 * nothing, the stroke shortened from one end, or two strokes either side of
 * the gap; each keeps playing the part of the sound it played before. A piece
 * of a repeating stroke restarts its repeats from its own first second; of
 * one that begins partway into a repeat, it comes round where the stroke did
 * (`enteredAt`).
 */
export function eraseSpan(clip: SampleRegion, fromSec: number, toSec: number): SampleRegion[] {
  const start = clip.startSec
  const end = clipEndSec(clip)
  const from = Math.max(start, Math.min(fromSec, toSec))
  const to = Math.min(end, Math.max(fromSec, toSec))
  // A span that only touches the stroke takes nothing off it, and no fade either.
  if (to - from <= TOUCH_SLACK_SEC) return [clip]

  const pieces: SampleRegion[] = []
  const keep = (pieceStart: number, pieceEnd: number, first: boolean) => {
    const durationSec = pieceEnd - pieceStart
    if (durationSec < MIN_CLIP_SEC) return
    const into = pieceStart - start
    pieces.push(
      settledPhase(
        withClampedFades({
          // The piece from the stroke's own start begins where the stroke did; one further on enters where the sound had got to.
          ...enteredAt(clip, into),
          id: first ? clip.id : createRegionId(),
          startSec: pieceStart,
          durationSec,
          fadeInSec: pieceStart === start ? clip.fadeInSec : 0,
          fadeOutSec: pieceEnd === end ? clip.fadeOutSec : 0,
          automation: sliceAutomation(
            clip.automation,
            into / clip.durationSec,
            (pieceEnd - start) / clip.durationSec,
          ),
          fixedLength: true,
        }),
      ),
    )
  }
  keep(start, from, true)
  keep(to, end, pieces.length === 0)
  return pieces
}

// Split ----------------------------------------------------------------------

/**
 * The length from `fromSec` that does not reach past `toSec`. The plain
 * difference added back to `fromSec` can land a hair over, and two pieces
 * that lie a hair into each other are given a cross-fade (`effectiveFades`).
 */
function spanTo(fromSec: number, toSec: number): number {
  let span = toSec - fromSec
  for (let tries = 0; tries < 4 && fromSec + span > toSec; tries += 1) span -= fromSec + span - toSec
  return span
}

/**
 * Cuts a stroke at a timeline second: one cut, where it is asked for, and
 * two pieces. Nothing is taken off the stroke: the pieces lie end to end,
 * each with the part of the sound it had. The first keeps the stroke's id
 * and its fade in, the second its fade out, and the level line is cut where
 * the stroke is, at the level that played there (`automationHeardAt`).
 *
 * A stroke that repeats its sound and is cut inside a repeat gives a second
 * piece that begins partway into that repeat (`phaseSec`) and comes round to
 * the top of the sound as the stroke did. Where it ends before the sound
 * comes round it plays the sound once from the cut (`settledPhase`).
 *
 * The stroke by itself when the cut is not inside it, when a piece would be
 * shorter than the shortest stroke, or while its sound is not decoded.
 */
export function splitClip(clip: SampleRegion, atSec: number): SampleRegion[] {
  const pass = passLengthSec(clip)
  if (pass == null || !Number.isFinite(atSec)) return [clip]
  if (atSec - clip.startSec < MIN_CLIP_SEC || clipEndSec(clip) - atSec < MIN_CLIP_SEC) return [clip]
  return cutAt(clip, pass, atSec)
}

/** The two pieces a cut at `atSec` leaves of a stroke whose sound is decoded (`splitClip`), however short either is. */
function cutAt(clip: SampleRegion, pass: number, atSec: number): [SampleRegion, SampleRegion] {
  const start = clip.startSec
  const end = clipEndSec(clip)
  const repeats = isClipLooping(clip)
  // How far into its repeat the cut falls: on a stroke that plays its sound once, how far into the stroke.
  let along = clipPhaseSec(clip) + (atSec - start)
  if (repeats) {
    along %= pass
    // On the repeat, or a hair either side of it: beats in seconds leave float dust.
    if (along <= repeatSlackSec(pass) || pass - along <= repeatSlackSec(pass)) along = 0
  }

  const piece = (from: SampleRegion, fromSec: number, toSec: number, id: string): SampleRegion => {
    let durationSec = spanTo(fromSec, toSec)
    // One that plays its sound once ends with the sound at the latest: a hair over, it would start it again.
    if (!repeats) durationSec = Math.min(durationSec, Math.max(MIN_CLIP_SEC, (clip.sourceDurationSec ?? Infinity) - from.offsetSec))
    return settledPhase(
      withClampedFades({
        ...from,
        id,
        startSec: fromSec,
        durationSec,
        fadeInSec: fromSec === start ? clip.fadeInSec : 0,
        fadeOutSec: toSec === end ? clip.fadeOutSec : 0,
        // As it is heard: the level at a cut is what played there, so no piece is turned up or down by it.
        automation: sliceAutomation(clip.automation, (fromSec - start) / clip.durationSec, (toSec - start) / clip.durationSec, automationHeardAt),
        fixedLength: true,
      }),
    )
  }
  // The piece after the cut goes on from where the cut fell. Of a stroke that repeats, it comes round to the
  // top of what the stroke repeats; of one that plays its sound once, the cut is where it enters the sound.
  const after: SampleRegion = repeats
    ? along > 0
      ? { ...clip, phaseSec: along }
      : fromTheTop(clip)
    : { ...fromTheTop(clip), offsetSec: clip.offsetSec + along }
  return [piece(clip, start, atSec, clip.id), piece(after, atSec, end, createRegionId())]
}

/**
 * The part of a stroke that lies between two timeline seconds, playing what
 * the stroke played there: the stroke cut at each of them as Split cuts it
 * (`splitClip`), and the piece between, under the stroke's own id. A cut may
 * fall nearer an end of the stroke than the shortest stroke is long: what
 * lies outside is not kept, so only the part between has to be a stroke. An
 * end of the stroke that lies between the two is left as it is, fade and all.
 *
 * Null where less than the shortest stroke lies between them, and while the
 * sound is not decoded: there is no telling yet what the stroke plays where.
 */
export function clipBetween(clip: SampleRegion, fromSec: number, toSec: number): SampleRegion | null {
  const pass = passLengthSec(clip)
  if (pass == null || !Number.isFinite(fromSec) || !Number.isFinite(toSec)) return null
  const from = Math.max(clip.startSec, fromSec)
  const to = Math.min(clipEndSec(clip), toSec)
  if (to - from < MIN_CLIP_SEC) return null
  let part = clip
  if (from - part.startSec > TOUCH_SLACK_SEC) part = cutAt(part, pass, from)[1]
  // What is left after the first cut may enter its sound further on, and repeat less of it.
  if (clipEndSec(part) - to > TOUCH_SLACK_SEC) part = cutAt(part, passLengthSec(part) ?? pass, to)[0]
  return part.id === clip.id ? part : { ...part, id: clip.id }
}

/**
 * The stroke no longer than its sound lets it be (`mostLengthSec`): one of a
 * sound that keeps time and ends, made longer than what is left of the
 * sound, ends with the sound, and keeps the part of its level line that lay
 * over it. Every other stroke is given back as it is. Whatever lays or
 * lengthens a stroke comes through here (`Arrangement.commit`), so a fill or
 * a rise is never played twice by one stroke, however it was laid.
 */
export function heldToSound(given: SampleRegion): SampleRegion {
  // And with a phase only where it repeats (`settledPhase`): whatever shortens a stroke comes through here too.
  const clip = settledPhase(given)
  const most = mostLengthSec(clip)
  if (clip.durationSec <= most + TOUCH_SLACK_SEC) return clip
  return withClampedFades({
    ...clip,
    durationSec: most,
    automation: sliceAutomation(clip.automation, 0, most / clip.durationSec),
  })
}

/** A stroke's start or end this close to the field's end is on it: beats in seconds leave float dust. */
const FIELD_END_SLACK_SEC = 1e-6

/**
 * The strokes that fit a field that ends at `endSec`. A stroke that starts at
 * the end or past it is left out; one that runs over the end is cut there, as
 * an erase from the end to its own end would cut it.
 */
export function cropStrokes(strokes: readonly SampleRegion[], endSec: number): SampleRegion[] {
  const kept: SampleRegion[] = []
  for (const stroke of strokes) {
    if (stroke.startSec >= endSec - FIELD_END_SLACK_SEC) continue
    const end = clipEndSec(stroke)
    if (end <= endSec + FIELD_END_SLACK_SEC) kept.push(stroke)
    else kept.push(...eraseSpan(stroke, endSec, end))
  }
  return kept
}

/** A copy of every stroke `bySec` further on: the second half of a piece that is doubled. */
export function repeatStrokes(strokes: readonly SampleRegion[], bySec: number): SampleRegion[] {
  return strokes.map((stroke) => ({ ...stroke, id: createRegionId(), startSec: stroke.startSec + bySec }))
}

/**
 * A copy put down so it starts at `atSec`, on the rows it came from, or as
 * near to there as keeps it whole inside the loop: what Paste lays down.
 */
export function pasteClip(
  clip: SampleRegion,
  atSec: number,
  loopLengthSec: number = LOOP_LENGTH_SEC,
): SampleRegion {
  return { ...moveClip(clip, atSec - clip.startSec, loopLengthSec), id: createRegionId() }
}

/** A copy placed right after the original, or back at the start of its rows when there is no room. */
export function duplicateClip(
  clip: SampleRegion,
  loopLengthSec: number = LOOP_LENGTH_SEC,
): SampleRegion {
  const after = clipEndSec(clip)
  // Room up to the very end of the loop is room: the lengths added up can land a hair past it.
  const startSec = after + clip.durationSec <= loopLengthSec + FIELD_END_SLACK_SEC ? after : 0
  return { ...clip, id: createRegionId(), startSec }
}

/**
 * A stroke put on a grid of `gridSec`: its start on the nearest line, and its
 * end on the nearest one after that, inside a piece `loopLengthSec` long. The
 * stroke itself when it stands there already, or the grid is none.
 *
 * A sound that plays once is not stretched to the line: it would start over
 * for the sliver past its own end. It keeps its length there, and only its
 * start moves.
 */
export function quantizeClip(stroke: SampleRegion, gridSec: number, loopLengthSec: number): SampleRegion {
  if (!(gridSec > 0) || !(loopLengthSec > 0)) return stroke
  // The last line a stroke can start on: a step before the end, or nearer it where the piece is no whole number of steps.
  const startSec = snapInsideSec(stroke.startSec, gridSec, loopLengthSec)
  // At least to the next line, which is nearer than a step where the grid starts over at a bar, or to the end of the
  // piece where that comes first. In a piece of whole steps the sum is the one it always was.
  const next = startSec + stepAfterSec(startSec, gridSec)
  const least = gridFitsPiece(gridSec, loopLengthSec) ? next : Math.min(next, loopLengthSec)
  let endSec = Math.max(least, Math.min(snapEndSec(clipEndSec(stroke), gridSec, loopLengthSec), loopLengthSec))
  const pass = passLengthSec(stroke)
  if (pass !== null && !isClipLooping(stroke) && endSec - startSec > pass + 1e-6) {
    endSec = Math.min(loopLengthSec, startSec + Math.min(stroke.durationSec, pass))
  }
  // On its lines already: nothing to move, and no step to undo. On a grid, which may be thirds, a hair off a line is on it.
  const hair = TIME_BASE === 'bpm' ? 1e-9 : 0
  return Math.abs(startSec - stroke.startSec) <= hair && Math.abs(endSec - clipEndSec(stroke)) <= hair
    ? stroke
    : { ...stroke, startSec, durationSec: endSec - startSec, fixedLength: true }
}
