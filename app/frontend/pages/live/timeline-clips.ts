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

/** Length of one pass of the source from where the stroke enters it; null until decoded. */
export function passLengthSec(clip: SampleRegion): number | null {
  if (clip.sourceDurationSec == null) return null
  return Math.max(MIN_CLIP_SEC, clip.sourceDurationSec - clip.offsetSec)
}

/** How many passes of the source the stroke plays: 1 until it outlives the source, then it repeats. */
export function clipRepeats(clip: SampleRegion): number {
  const pass = passLengthSec(clip)
  if (pass == null) return 1
  return Math.max(1, clip.durationSec / pass)
}

export function isClipLooping(clip: SampleRegion): boolean {
  return clipRepeats(clip) > 1 + 1e-6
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
  const audible = Math.min(clip.durationSec, pass)
  return Math.max(0, clip.sourceDurationSec - clip.offsetSec - audible)
}

/**
 * Turns the stroke round. One that plays its sound once keeps the same part
 * of it and plays that the other way; one that repeats keeps its trim, so it
 * repeats as many times as before.
 */
export function reverseClip(clip: SampleRegion): SampleRegion {
  const reversed = !clip.reversed
  if (clip.sourceDurationSec == null || isClipLooping(clip)) return { ...clip, reversed }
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
  const into = intoSec % pass
  if (isClipLooping(clip) && pass - into < MIN_CLIP_SEC) return clip.offsetSec
  return clip.offsetSec + into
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
 * leaves does.
 */
export function trimClipStart(clip: SampleRegion, deltaSec: number): SampleRegion {
  if (!isClipTrimmable(clip)) return clip
  // Inward is limited by the minimum length, outward by the source start and
  // the timeline origin — whichever runs out first.
  const maxInward = clip.durationSec - MIN_CLIP_SEC
  const maxOutward = Math.min(clip.offsetSec, clip.startSec)
  const applied = clamp(deltaSec, -maxOutward, maxInward)
  if (applied === 0) return clip
  return withClampedFades({
    ...clip,
    startSec: clip.startSec + applied,
    offsetSec: applied > 0 ? sourceEntrySec(clip, applied) : clip.offsetSec + applied,
    durationSec: clip.durationSec - applied,
  })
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
  return withClampedFades({ ...clip, durationSec })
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
        ...clip,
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
 * of a repeating stroke restarts its repeats from its own first second.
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
      withClampedFades({
        ...clip,
        id: first ? clip.id : createRegionId(),
        startSec: pieceStart,
        durationSec,
        offsetSec: sourceEntrySec(clip, into),
        fadeInSec: pieceStart === start ? clip.fadeInSec : 0,
        fadeOutSec: pieceEnd === end ? clip.fadeOutSec : 0,
        automation: sliceAutomation(
          clip.automation,
          into / clip.durationSec,
          (pieceEnd - start) / clip.durationSec,
        ),
        fixedLength: true,
      }),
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
 * Cuts a stroke at a timeline second, as Split does to a clip in Ableton
 * Live. Nothing is taken off it: the pieces lie end to end, each with the
 * part of the sound it had. The first keeps
 * the stroke's id and its fade in, the last its fade out, and the level line
 * is cut where the stroke is, at the level that played there
 * (`automationHeardAt`).
 *
 * A stroke that repeats its sound and is cut inside a repeat comes out as
 * three: up to the cut, the rest of that repeat, and the repeats after it. A
 * piece repeats the sound from where it enters it (`passLengthSec`), so the
 * rest of a repeat left in one piece with what follows would start over from
 * the cut and no longer from the top. A cut a hair short of where the sound
 * comes round is made where it comes round.
 *
 * The stroke by itself when the cut is not inside it, when a piece would be
 * shorter than the shortest stroke, or while its sound is not decoded.
 */
export function splitClip(clip: SampleRegion, atSec: number): SampleRegion[] {
  const pass = passLengthSec(clip)
  if (pass == null || !Number.isFinite(atSec)) return [clip]
  const start = clip.startSec
  const end = clipEndSec(clip)
  const repeats = isClipLooping(clip)
  let cut = atSec
  // How far into its repeat the cut falls: on a stroke that plays its sound once, how far into the stroke.
  let along = repeats ? (cut - start) % pass : cut - start
  if (repeats) {
    // On the repeat, or a hair past it: beats in seconds leave float dust.
    if (along <= TOUCH_SLACK_SEC) along = 0
    else if (pass - along < MIN_CLIP_SEC) {
      cut += pass - along
      along = 0
    }
  }
  if (cut - start < MIN_CLIP_SEC || end - cut < MIN_CLIP_SEC) return [clip]

  // Where the pieces after the cut begin, and where in the sound each enters.
  const parts: { fromSec: number; offsetSec: number }[] = [{ fromSec: cut, offsetSec: clip.offsetSec + along }]
  if (repeats && along > 0) {
    const round = cut + (pass - along)
    // Only where the repeats after it are a stroke's length. A sliver shorter than the shortest stroke stays
    // with the piece before it, which comes round to the cut for it: less than `MIN_CLIP_SEC` of the stroke's
    // very end is then another part of the sound than it was.
    if (end - round >= MIN_CLIP_SEC) parts.push({ fromSec: round, offsetSec: clip.offsetSec })
  }
  // The rest of a repeat, as a piece of its own, plays the sound out once, as a stroke that never repeated does.
  const once = (index: number) => !repeats || (index === 0 && parts.length === 2)

  const piece = (fromSec: number, toSec: number, offsetSec: number, id: string, playsOnce: boolean): SampleRegion => {
    let durationSec = spanTo(fromSec, toSec)
    // One that plays its sound once ends with the sound at the latest: a hair over, it would start it again.
    if (playsOnce) durationSec = Math.min(durationSec, Math.max(MIN_CLIP_SEC, (clip.sourceDurationSec ?? Infinity) - offsetSec))
    return withClampedFades({
      ...clip,
      id,
      startSec: fromSec,
      durationSec,
      offsetSec,
      fadeInSec: fromSec === start ? clip.fadeInSec : 0,
      fadeOutSec: toSec === end ? clip.fadeOutSec : 0,
      // As it is heard: the level at a cut is what played there, so no piece is turned up or down by it.
      automation: sliceAutomation(clip.automation, (fromSec - start) / clip.durationSec, (toSec - start) / clip.durationSec, automationHeardAt),
      fixedLength: true,
    })
  }
  return [
    piece(start, cut, clip.offsetSec, clip.id, !repeats),
    ...parts.map((part, index) => piece(part.fromSec, parts[index + 1]?.fromSec ?? end, part.offsetSec, createRegionId(), once(index))),
  ]
}

/**
 * The stroke no longer than its sound lets it be (`mostLengthSec`): one of a
 * sound that keeps time and ends, made longer than what is left of the
 * sound, ends with the sound, and keeps the part of its level line that lay
 * over it. Every other stroke is given back as it is. Whatever lays or
 * lengthens a stroke comes through here (`Arrangement.commit`), so a fill or
 * a rise is never played twice by one stroke, however it was laid.
 */
export function heldToSound(clip: SampleRegion): SampleRegion {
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
