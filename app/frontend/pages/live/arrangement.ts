// The arrangement: every stroke on the paint field, held in a live-mix score
// document. The document is what the engine plays, what is saved, and what
// undo walks back through, so the field, the audio and the saved file cannot
// disagree.
//
// A stroke is a clip on its sound's brush track. The clip's own fields are
// what the engine plays; what only the field knows rides in `clip.meta.paint`:
//
//   row, rows   where the stroke sits and how tall the brush was
//   gain        the stroke's own level in dB (the clip's `gainDb` is this
//               with the brush size and the depth added)
//   z           stacking order, so the newest stroke draws on top
//   fadeIn/Out  the fades the user set (the clip's own fades also carry the
//               crossfades an overlap adds)
//   auto        level automation along the stroke
//   fixed       painted to a length, so decoding keeps it
//   off         a reversed stroke's offset into the sound as it plays (the
//               clip's own offset names the part of the source instead)
//   pending     laid down before the sound was decoded
//
// The key of the scale bar and the chord loop are in the document too, as
// entries of its own `meta`, so a chord swapped is saved and undone like a
// stroke moved. So is how much a stroke's height on the field does to its
// sound (the depth, `paint-depth.ts`), and how long before the piece comes
// round to the same place (the realign, `audio/realign.ts`).
//
// Some clip fields and one lane are derived from the strokes: the fades
// after crossfades, the gain from the brush size, the stroke's level and the
// depth, the stroke's place (pan, top end, room) from its row, `loop` and the
// part it repeats from the source length, and the level lane's breakpoints.
// Every edit goes through `arrangementOps`, which diffs the strokes it is
// given against the document and writes the derived parts along with the
// change, so the document is always playable as it stands. A sound's lane
// length (its track's `loopLengthSec`) is derived too, from the realign and
// the order the sounds were first used (`laneOps`).

import {
  CLIP_PLACEMENT_KEYS,
  ScoreDocument,
  sameJson,
  type Breakpoint,
  type Clip,
  type ClipPatch,
  type JsonObject,
  type JsonValue,
  type Operation,
  type Score,
  type ScoreSource,
} from '@kieranklaassen/live-mix'

import {
  CHORDS_META,
  DEPTH_META,
  KEY_META,
  LOOP_LENGTH_SEC,
  REALIGN_META,
  brushLaneId,
  brushTrackName,
  brushTracksOf,
  createArrangementScore,
  sampleSourceId,
  soundMeta,
  soundOps,
  type SoundSpec,
} from '@/audio/arrangement-score'
import { chordsFromJson, chordsToJson, type ChordSetup } from '@/audio/chords'
import { scaleLockFrom, type ScaleLock } from '@/audio/play-tools'
import { DEFAULT_REALIGN, isRealign, realignPlan, type Realign, type RealignPlan } from '@/audio/realign'
import { isTakeSampleId } from '@/audio/takes'
import { DEFAULT_DEPTH_AMOUNT, clampDepthAmount } from './paint-depth'
import { automationBreakpoints, regionToClip } from './regions-to-clips'
import { applySourceDuration, effectiveFades, type ClipFades } from './timeline-clips'
import {
  DEFAULT_STROKE_ROWS,
  clampRow,
  clampRows,
  clampStrokeGainDb,
  type AutomationPoint,
  type SampleRegion,
} from './timeline-model'

// Strokes out of the document ---------------------------------------------------

interface Paint {
  row: number
  rows: number
  /** The stroke's own level; 0 on a clip saved before strokes had one. */
  gainDb: number
  z: number
  fadeInSec: number
  fadeOutSec: number
  automation: readonly AutomationPoint[]
  fixedLength: boolean
  pending: boolean
  /** A reversed stroke's own offset; null on a clip that carries none. */
  offsetSec: number | null
}

function finite(value: JsonValue | undefined, fallback: number): number {
  return typeof value === 'number' && Number.isFinite(value) ? value : fallback
}

function automationOf(value: JsonValue | undefined): AutomationPoint[] {
  if (!Array.isArray(value)) return []
  const points: AutomationPoint[] = []
  for (const point of value) {
    if (!Array.isArray(point) || point.length !== 2) continue
    const [t, level] = point
    if (typeof t === 'number' && typeof level === 'number') points.push([t, level])
  }
  return points
}

/** What the field knows about a clip. One nobody painted (no `paint`) sits on the top rows at the brush's default size. */
function paintOf(clip: Clip): Paint {
  const raw = clip.meta?.paint
  const paint: JsonObject =
    typeof raw === 'object' && raw !== null && !Array.isArray(raw) ? raw : {}
  const painted = raw !== undefined
  const rows = clampRows(finite(paint.rows, DEFAULT_STROKE_ROWS))
  return {
    // Inside the room: a stroke saved on a row under it, when the field had as
    // many rows as the window was tall, is brought up to the back wall.
    row: clampRow(finite(paint.row, 0), rows),
    rows,
    gainDb: clampStrokeGainDb(finite(paint.gain, 0)),
    z: finite(paint.z, 0),
    fadeInSec: Math.max(0, finite(paint.fadeIn, painted ? 0 : clip.fadeInSec)),
    fadeOutSec: Math.max(0, finite(paint.fadeOut, painted ? 0 : clip.fadeOutSec)),
    automation: automationOf(paint.auto),
    fixedLength: paint.fixed === true,
    pending: paint.pending === true,
    offsetSec: typeof paint.off === 'number' ? Math.max(0, paint.off) : null,
  }
}

function strokeOf(clip: Clip, sampleId: number, source: ScoreSource | undefined): SampleRegion {
  const paint = paintOf(clip)
  const reversed = clip.reversed === true
  return {
    id: clip.id,
    sampleId,
    name: soundMeta(source).name ?? `Sample ${sampleId}`,
    url: source?.url ?? '',
    startSec: clip.startSec,
    durationSec: clip.durationSec,
    offsetSec: reversed ? (paint.offsetSec ?? 0) : clip.offsetSec,
    sourceDurationSec: paint.pending ? null : (source?.durationSec ?? null),
    fadeInSec: paint.fadeInSec,
    fadeOutSec: paint.fadeOutSec,
    row: paint.row,
    rows: paint.rows,
    gainDb: paint.gainDb,
    muted: clip.muted === true,
    reversed,
    automation: paint.automation,
    fixedLength: paint.fixedLength,
  }
}

// A stroke is rebuilt only when its clip or its sound changed, so React keeps
// every other stroke as it was while one is dragged.
const strokeCache = new WeakMap<Clip, { source: ScoreSource | undefined; stroke: SampleRegion }>()

function cachedStroke(
  clip: Clip,
  sampleId: number,
  source: ScoreSource | undefined,
): SampleRegion {
  const cached = strokeCache.get(clip)
  if (cached && cached.source === source) return cached.stroke
  const stroke = strokeOf(clip, sampleId, source)
  strokeCache.set(clip, { source, stroke })
  return stroke
}

function sourceOf(score: Score, sampleId: number): ScoreSource | undefined {
  const id = sampleSourceId(sampleId)
  return score.sources.find((source) => source.id === id)
}

/** Every stroke in the document, in stacking order: the last one draws on top. */
export function strokesOf(score: Score): SampleRegion[] {
  const stacked: { z: number; stroke: SampleRegion }[] = []
  for (const { sampleId, track } of brushTracksOf(score)) {
    const source = sourceOf(score, sampleId)
    for (const clip of track.clips) {
      stacked.push({ z: paintOf(clip).z, stroke: cachedStroke(clip, sampleId, source) })
    }
  }
  return stacked
    .sort((a, b) => a.z - b.z || (a.stroke.id < b.stroke.id ? -1 : 1))
    .map((entry) => entry.stroke)
}

/** One sound the arrangement knows: what the browser and the mixer show for it. */
export interface ArrangementSound {
  sampleId: number
  name: string
  /** Where it was fetched from when it was first used; empty for a local file. */
  url: string
  colour: number | null
  /** It came from the local folder, so only opening that folder again brings its audio back. */
  local: boolean
  durationSec: number | null
  strokes: number
  /** How long the sound's lane is: the field's loop, or a length of its own under a realign. */
  laneSec: number
}

/** Every sound that has a track, in the order they were first used. */
export function soundsOf(score: Score): ArrangementSound[] {
  return brushTracksOf(score).map(({ sampleId, track }) => {
    const source = sourceOf(score, sampleId)
    const meta = soundMeta(source)
    return {
      sampleId,
      name: meta.name ?? track.name,
      url: source?.url ?? '',
      colour: meta.colour ?? null,
      local: meta.local === true,
      durationSec: source?.durationSec ?? null,
      strokes: track.clips.length,
      laneSec: track.loopLengthSec ?? LOOP_LENGTH_SEC,
    }
  })
}

/** How much a stroke's height on the field does to its sound, 0..1: all of it until the user turns it down. */
export function depthAmountOf(score: Score): number {
  const entry = score.meta?.[DEPTH_META]
  if (typeof entry !== 'object' || entry === null || Array.isArray(entry)) {
    return DEFAULT_DEPTH_AMOUNT
  }
  return typeof entry.amount === 'number' ? clampDepthAmount(entry.amount) : DEFAULT_DEPTH_AMOUNT
}

// Lanes ------------------------------------------------------------------------------

/** How long before the piece comes round to the same place; every pass, until the user says otherwise. */
export function realignOf(score: Score): Realign {
  const entry = score.meta?.[REALIGN_META]
  if (typeof entry !== 'object' || entry === null || Array.isArray(entry)) return DEFAULT_REALIGN
  return isRealign(entry.every) ? entry.every : DEFAULT_REALIGN
}

/**
 * The sounds whose lanes take a length of their own, in the order they were
 * first used. A recorded take is not one: it was played against the field's
 * loop and stays on it, so a take always comes back where it was recorded.
 */
function laneSampleIds(score: Score): number[] {
  return brushTracksOf(score)
    .map(({ sampleId }) => sampleId)
    .filter((sampleId) => !isTakeSampleId(sampleId))
}

/** The lengths the realign gives the document's lanes, with the sounds they go to. */
function lanePlan(score: Score, realign: Realign): { sampleIds: number[]; plan: RealignPlan } {
  const sampleIds = laneSampleIds(score)
  // With the loop off the timeline plays through once: there is nothing to come round.
  const every = score.transport.loop.enabled ? realign : 'off'
  return { sampleIds, plan: realignPlan(every, sampleIds.length, LOOP_LENGTH_SEC) }
}

/**
 * The operations that give every sound's track the lane length `realign`
 * asks for. A lane as long as the field carries no length: it follows the
 * transport's loop, as every track does with no realign.
 */
export function laneOps(score: Score, realign: Realign = realignOf(score)): Operation[] {
  const { sampleIds, plan } = lanePlan(score, realign)
  const wanted = new Map(sampleIds.map((sampleId, index) => [sampleId, plan.lengthsSec[index]]))
  const ops: Operation[] = []
  for (const { sampleId, track } of brushTracksOf(score)) {
    const lengthSec = wanted.get(sampleId) ?? LOOP_LENGTH_SEC
    const next = lengthSec === LOOP_LENGTH_SEC ? null : lengthSec
    if ((track.loopLengthSec ?? null) !== next) {
      ops.push({ type: 'track.loop', id: track.id, lengthSec: next })
    }
  }
  return ops
}

/**
 * How long it takes the painted lanes to all be at their start together
 * again: the field's loop with no realign, the horizon with one, and for
 * "never" the product of the lengths in play.
 */
export function meetsEverySecOf(score: Score): number {
  const { sampleIds, plan } = lanePlan(score, realignOf(score))
  const painted = new Set(
    brushTracksOf(score)
      .filter(({ track }) => track.clips.length > 0)
      .map(({ sampleId }) => sampleId),
  )
  return plan.meetsEverySec(
    sampleIds.flatMap((sampleId, index) => (painted.has(sampleId) ? [index] : [])),
  )
}

// Strokes into the document -------------------------------------------------------

function paintMeta(stroke: SampleRegion, z: number): JsonObject {
  const paint: JsonObject = { row: stroke.row, rows: stroke.rows, z }
  if (stroke.gainDb !== 0) paint.gain = stroke.gainDb
  if (stroke.fadeInSec > 0) paint.fadeIn = stroke.fadeInSec
  if (stroke.fadeOutSec > 0) paint.fadeOut = stroke.fadeOutSec
  if (stroke.automation.length > 0) {
    paint.auto = stroke.automation.map(([t, value]): JsonValue => [t, value])
  }
  if (stroke.fixedLength) paint.fixed = true
  if (stroke.reversed) paint.off = stroke.offsetSec
  if (stroke.sourceDurationSec == null) paint.pending = true
  return paint
}

/** The clip a stroke is in the document: what it plays, and what the field knows about it. */
export function strokeClip(stroke: SampleRegion, fades: ClipFades, z: number, depth = 0): Clip {
  const clip = regionToClip(stroke, fades, depth)
  if (stroke.muted) clip.muted = true
  clip.meta = { paint: paintMeta(stroke, z) }
  return clip
}

const PLAYED_FIELDS = [
  'startSec',
  'offsetSec',
  'durationSec',
  'fadeInSec',
  'fadeOutSec',
  'gainDb',
] as const

/** The fields of `wanted` that differ from `current`, or null when the clip already matches. */
function clipPatch(current: Clip, wanted: Clip): ClipPatch | null {
  const patch: ClipPatch = {}
  for (const field of PLAYED_FIELDS) {
    if (current[field] !== wanted[field]) patch[field] = wanted[field]
  }
  // A stroke's place: a part of it the stroke no longer has is taken off the clip.
  for (const field of CLIP_PLACEMENT_KEYS) {
    if (current[field] !== wanted[field]) patch[field] = wanted[field] ?? null
  }
  if (current.fadeCurve !== wanted.fadeCurve) patch.fadeCurve = wanted.fadeCurve
  if ((current.loop ?? false) !== (wanted.loop ?? false)) patch.loop = wanted.loop ?? false
  if ((current.muted ?? false) !== (wanted.muted ?? false)) patch.muted = wanted.muted ?? false
  if ((current.reversed ?? false) !== (wanted.reversed ?? false)) {
    patch.reversed = wanted.reversed ?? false
  }
  // The engine reads the repeated part only while the clip loops, so one left
  // over from when it did is not worth an edit.
  if (wanted.loop) {
    if (current.loopStartSec !== wanted.loopStartSec) patch.loopStartSec = wanted.loopStartSec
    if (current.loopEndSec !== wanted.loopEndSec) patch.loopEndSec = wanted.loopEndSec
  }
  if (!sameJson(current.meta, wanted.meta)) patch.meta = wanted.meta ?? {}
  return Object.keys(patch).length > 0 ? patch : null
}

/** A lane keeps one breakpoint per second mark, the last one given, in time order. */
function laneOrder(points: readonly Breakpoint[]): Breakpoint[] {
  const byTime = new Map<number, Breakpoint>()
  for (const point of points) byTime.set(point.timeSec, point)
  return [...byTime.values()].sort((a, b) => a.timeSec - b.timeSec)
}

function sameBreakpoints(a: readonly Breakpoint[], b: readonly Breakpoint[]): boolean {
  return (
    a.length === b.length &&
    a.every(
      (point, index) =>
        point.timeSec === b[index].timeSec &&
        point.value === b[index].value &&
        (point.curve ?? 'linear') === (b[index].curve ?? 'linear'),
    )
  )
}

/**
 * The operations that make the document hold exactly `next`: strokes added,
 * removed and changed on their sounds' tracks, with the crossfades and level
 * lanes that follow from them. Empty when the document already does. Every
 * sound in `next` needs its track first (`soundOps`); strokes of a sound
 * without one are left out. `depth` is the depth the clips are written for:
 * the document's own, unless the same edit is changing it.
 */
export function arrangementOps(
  score: Score,
  next: readonly SampleRegion[],
  depth: number = depthAmountOf(score),
): Operation[] {
  const ops: Operation[] = []
  const fades = effectiveFades(next)

  const stacking = new Map<string, number>()
  let top = 0
  for (const { track } of brushTracksOf(score)) {
    for (const clip of track.clips) {
      const { z } = paintOf(clip)
      stacking.set(clip.id, z)
      top = Math.max(top, z)
    }
  }

  const bySample = new Map<number, SampleRegion[]>()
  for (const stroke of next) {
    const list = bySample.get(stroke.sampleId)
    if (list) list.push(stroke)
    else bySample.set(stroke.sampleId, [stroke])
  }

  for (const { sampleId, track } of brushTracksOf(score)) {
    const strokes = bySample.get(sampleId) ?? []
    const wanted = strokes.map((stroke) =>
      strokeClip(stroke, fades.get(stroke.id) ?? stroke, stacking.get(stroke.id) ?? ++top, depth),
    )
    const wantedIds = new Set(wanted.map((clip) => clip.id))
    const current = new Map(track.clips.map((clip) => [clip.id, clip]))
    for (const clip of track.clips) {
      if (!wantedIds.has(clip.id)) ops.push({ type: 'clip.remove', track: track.id, id: clip.id })
    }
    for (const clip of wanted) {
      const existing = current.get(clip.id)
      if (!existing) {
        ops.push({ type: 'clip.add', track: track.id, clip })
        continue
      }
      const patch = clipPatch(existing, clip)
      if (patch) ops.push({ type: 'clip.update', track: track.id, id: clip.id, patch })
    }

    const lane = score.lanes.find((candidate) => candidate.id === brushLaneId(sampleId))
    if (!lane) continue
    const breakpoints = laneOrder(automationBreakpoints(strokes))
    if (!sameBreakpoints(lane.breakpoints, breakpoints)) {
      ops.push({ type: 'lane.setBreakpoints', id: lane.id, breakpoints })
    }
  }
  return ops
}

/**
 * The strokes with everything that can be worked out, worked out: one laid
 * down before its sound was decoded takes the sound's length now that the
 * document knows it.
 */
export function settledStrokes(score: Score): SampleRegion[] {
  return strokesOf(score).map((stroke) => {
    if (stroke.sourceDurationSec != null) return stroke
    const durationSec = sourceOf(score, stroke.sampleId)?.durationSec
    return durationSec == null ? stroke : applySourceDuration(stroke, durationSec)
  })
}

// The store ---------------------------------------------------------------------

/** What the page draws from; a new object only when one of these changed. */
export interface ArrangementSnapshot {
  strokes: readonly SampleRegion[]
  sounds: readonly ArrangementSound[]
  loopEnabled: boolean
  /** The key of the scale bar: the chords are in it, and the scale lock snaps to it. */
  key: ScaleLock
  /** The chord loop. */
  chords: ChordSetup
  /** How much a stroke's height on the field does to its sound, 0..1. */
  depth: number
  /** How long before the piece comes round to the same place. */
  realign: Realign
  /** How long it takes the painted lanes to all be at their start together again, in seconds. */
  meetsEverySec: number
  canUndo: boolean
  canRedo: boolean
}

/** A value read from a `meta` entry, rebuilt only when the entry's JSON changed. */
class MetaEntry<T> {
  private json: JsonValue | undefined
  private value: T | null = null

  constructor(
    private readonly entry: string,
    private readonly read: (json: JsonValue | undefined) => T,
  ) {}

  of(score: Score): T {
    const json = score.meta?.[this.entry]
    if (this.value === null || !(json === this.json || sameJson(json, this.json))) {
      this.value = this.read(json)
    }
    this.json = json
    return this.value
  }
}

function sameList<T>(a: readonly T[], b: readonly T[]): boolean {
  return a.length === b.length && a.every((item, index) => item === b[index])
}

function sameSounds(a: readonly ArrangementSound[], b: readonly ArrangementSound[]): boolean {
  return (
    a.length === b.length &&
    a.every((sound, index) => {
      const other = b[index]
      return (
        sound.sampleId === other.sampleId &&
        sound.name === other.name &&
        sound.url === other.url &&
        sound.colour === other.colour &&
        sound.local === other.local &&
        sound.durationSec === other.durationSec &&
        sound.strokes === other.strokes &&
        sound.laneSec === other.laneSec
      )
    })
  )
}

/** The gesture depth changes share when no other one is open. */
const DEPTH_GESTURE = 'depth'

/**
 * The page's handle on the arrangement. Edits hand it the strokes as they
 * should be; it writes the difference to the document. A user's edit is an
 * undo step (one per gesture); what the app works out for itself, such as a
 * decoded sound's length, is written without one.
 */
export class Arrangement {
  readonly document: ScoreDocument
  private gesture: string | null = null
  private gestureCount = 0
  private snapshotValue: ArrangementSnapshot | null = null
  private snapshotScore: Score | null = null
  private readonly keyEntry = new MetaEntry(KEY_META, scaleLockFrom)
  private readonly chordsEntry = new MetaEntry(CHORDS_META, chordsFromJson)

  constructor(score: Score = createArrangementScore()) {
    this.document = new ScoreDocument(score)
    this.settle()
  }

  get score(): Score {
    return this.document.score
  }

  get strokes(): readonly SampleRegion[] {
    return this.snapshot.strokes
  }

  /** Stable between changes, so it can back `useSyncExternalStore`. */
  get snapshot(): ArrangementSnapshot {
    const score = this.document.score
    const { canUndo, canRedo } = this.document
    const previous = this.snapshotValue
    if (
      previous &&
      this.snapshotScore === score &&
      previous.canUndo === canUndo &&
      previous.canRedo === canRedo
    ) {
      return previous
    }
    const strokes = strokesOf(score)
    const sounds = soundsOf(score)
    const next: ArrangementSnapshot = {
      strokes: previous && sameList(previous.strokes, strokes) ? previous.strokes : strokes,
      sounds: previous && sameSounds(previous.sounds, sounds) ? previous.sounds : sounds,
      loopEnabled: score.transport.loop.enabled,
      key: this.keyEntry.of(score),
      chords: this.chordsEntry.of(score),
      depth: depthAmountOf(score),
      realign: realignOf(score),
      meetsEverySec: meetsEverySecOf(score),
      canUndo,
      canRedo,
    }
    this.snapshotScore = score
    const unchanged =
      previous &&
      previous.strokes === next.strokes &&
      previous.sounds === next.sounds &&
      previous.loopEnabled === next.loopEnabled &&
      previous.key === next.key &&
      previous.chords === next.chords &&
      previous.depth === next.depth &&
      previous.realign === next.realign &&
      previous.meetsEverySec === next.meetsEverySec &&
      previous.canUndo === canUndo &&
      previous.canRedo === canRedo
    this.snapshotValue = unchanged ? previous : next
    return this.snapshotValue
  }

  onChange(listener: () => void): () => void {
    return this.document.onChange(() => listener())
  }

  // Edits -----------------------------------------------------------------------

  /**
   * Gives a sound its source, track and level lane if it has none yet. Not an
   * undo step: the track stays once made, like the mixer row it backs.
   */
  ensureSound(sound: SoundSpec): void {
    this.addSound(soundOps(this.document.score, sound))
  }

  /** The mixer level of a sound's track (1 is unity), or null while the sound has no track. */
  soundLevel(sampleId: number): number | null {
    const id = brushTrackName(sampleId)
    const track = this.document.score.tracks.find((candidate) => candidate.id === id)
    return track ? track.strip.level : null
  }

  /**
   * Makes the document hold exactly `next`. Outside a gesture this is one
   * undo step; inside one, every commit until `endGesture` is the same step.
   */
  commit(next: readonly SampleRegion[], label: string, also: readonly Operation[] = []): void {
    this.prepare(next)
    // `also` rides in the same step: what an edit changes besides the strokes.
    const ops = [...arrangementOps(this.document.score, next), ...also]
    if (ops.length === 0) return
    const op: Operation = ops.length === 1 ? ops[0] : { type: 'batch', ops, label }
    if (this.gesture) {
      this.document.apply(op, { gesture: this.gesture, label })
      return
    }
    this.document.apply(op, { label })
    // Two quick edits stay two undo steps.
    this.document.endGesture()
  }

  /** Everything committed until `endGesture` undoes in one go: a drag, a painted stroke, an erase. */
  beginGesture(): void {
    this.document.endGesture()
    this.gestureCount += 1
    this.gesture = `paint-${this.gestureCount}`
  }

  endGesture(): void {
    this.gesture = null
    this.document.endGesture()
  }

  /** A sound finished decoding: the document learns its length and strokes waiting on it take it. */
  sourceLoaded(sampleId: number, durationSec: number): void {
    const source = sourceOf(this.document.score, sampleId)
    if (!source) return
    if (source.durationSec !== durationSec) {
      this.amend(
        [{ type: 'source.update', id: source.id, patch: { durationSec } }],
        'Sound decoded',
      )
    }
    this.settle()
  }

  setLoopEnabled(enabled: boolean): void {
    if (this.document.score.transport.loop.enabled === enabled) return
    this.amend([{ type: 'transport.loop', enabled }], 'Loop')
    // Played through once, the lanes have nothing to come round to.
    this.amend(laneOps(this.document.score), 'Lane lengths')
  }

  /** The key of the scale bar, and with it of the chords: an undo step. */
  setKey(key: ScaleLock): void {
    const current = this.keyEntry.of(this.document.score)
    if (current.root === key.root && current.scale === key.scale) return
    this.setMeta(KEY_META, { root: key.root, scale: key.scale }, 'Change key', true)
  }

  /**
   * The chord loop. A change the user made is an undo step; one the app made
   * by itself (the chords drifting) passes `history: false` and is not.
   */
  setChords(chords: ChordSetup, label: string, options: { history?: boolean } = {}): void {
    const next = chordsToJson(chords)
    if (sameJson(chordsToJson(this.chordsEntry.of(this.document.score)), next)) return
    this.setMeta(CHORDS_META, next, label, options.history !== false)
  }

  /**
   * How much a stroke's height on the field does to its sound, 0..1. Every
   * stroke is rewritten for it in the same step, and changes that follow one
   * another with no other edit between them undo together, so stepping the
   * depth down to where it sounds right is one undo.
   */
  setDepth(amount: number): void {
    const score = this.document.score
    const depth = clampDepthAmount(amount)
    if (depth === depthAmountOf(score)) return
    const ops: Operation[] = [
      { type: 'score.setMeta', patch: { [DEPTH_META]: { amount: depth } } },
      ...arrangementOps(score, settledStrokes(score), depth),
    ]
    const label = 'Change depth'
    const op: Operation = ops.length === 1 ? ops[0] : { type: 'batch', ops, label }
    this.document.apply(op, { gesture: this.gesture ?? DEPTH_GESTURE, label })
  }

  /**
   * How long before the piece comes round to the same place. Every sound's
   * lane takes the length that choice gives it in the same step, so one undo
   * puts the lanes back as they were.
   */
  setRealign(realign: Realign): void {
    const score = this.document.score
    if (realign === realignOf(score)) return
    const ops: Operation[] = [
      { type: 'score.setMeta', patch: { [REALIGN_META]: { every: realign } } },
      ...laneOps(score, realign),
    ]
    const label = 'Change realign'
    const op: Operation = ops.length === 1 ? ops[0] : { type: 'batch', ops, label }
    this.document.endGesture()
    this.document.apply(op, { label })
    this.document.endGesture()
  }

  /**
   * The steps undo would take back, oldest first, each by the number the
   * document gave it. Whoever made a step can find it here again later, and
   * count how many undos reach it.
   */
  get undoSteps(): readonly number[] {
    return this.document.history.undoStack.map((entry) => entry.seq)
  }

  undo(): boolean {
    this.endGesture()
    const undone = this.document.undo() !== null
    if (undone) this.settle()
    return undone
  }

  redo(): boolean {
    this.endGesture()
    const redone = this.document.redo() !== null
    if (redone) this.settle()
    return redone
  }

  /** The saved form: the whole document as text. */
  serialize(): string {
    return this.document.serialize()
  }

  /**
   * Puts another arrangement in place of this one: a saved session opened,
   * or an empty one for a new session. History starts over, so undo does not
   * reach back into what was there before.
   */
  replace(score: Score = createArrangementScore()): void {
    this.gesture = null
    this.document.load(score)
    this.settle()
  }

  /**
   * Names the edit undo would take back next; 0 with nothing to undo. It
   * changes with every edit a person or an agent makes and comes back to what
   * it was when that edit is undone, so two readings that match mean nothing
   * was changed in between. What the app works out for itself (a decoded
   * length, the chords drifting) leaves it alone.
   */
  get editMark(): number {
    return this.document.history.peekUndo()?.lastSeq ?? 0
  }

  // Internals -------------------------------------------------------------------

  /** Sounds a stroke needs before it can be written: its track, and its length once a stroke knows it. */
  private prepare(next: readonly SampleRegion[]): void {
    const seen = new Set<number>()
    for (const stroke of next) {
      if (seen.has(stroke.sampleId)) continue
      seen.add(stroke.sampleId)
      const score = this.document.score
      const known = next.find(
        (candidate) =>
          candidate.sampleId === stroke.sampleId && candidate.sourceDurationSec != null,
      )
      const durationSec = known?.sourceDurationSec ?? null
      const ops = soundOps(score, {
        sampleId: stroke.sampleId,
        name: stroke.name,
        url: stroke.url,
        durationSec,
      })
      const source = sourceOf(score, stroke.sampleId)
      if (source && durationSec != null && source.durationSec == null) {
        ops.push({ type: 'source.update', id: source.id, patch: { durationSec } })
      }
      this.addSound(ops)
    }
  }

  /** Writes what a sound needs, and gives a sound that is new its lane length. */
  private addSound(ops: Operation[]): void {
    if (ops.length === 0) return
    this.amend(ops, 'Add sound')
    this.amend(laneOps(this.document.score), 'Lane lengths')
  }

  /**
   * Brings the derived parts of the document back in line with its strokes.
   * An undo or redo restores clips as they were written, which can predate
   * what the app has learned since (a decoded length, a neighbour's
   * crossfade); this re-derives them. It only ever updates clips and lanes
   * that exist, so it never gets in the way of a later undo.
   */
  private settle(): void {
    const score = this.document.score
    this.amend(arrangementOps(score, settledStrokes(score)), 'Settle')
    // A sound first used since the step undo went back to has a track that step
    // knew nothing of; a document from before lanes had lengths has none at all.
    this.amend(laneOps(this.document.score), 'Lane lengths')
  }

  private setMeta(entry: string, value: JsonObject, label: string, history: boolean): void {
    const op: Operation = { type: 'score.setMeta', patch: { [entry]: value } }
    if (!history) {
      this.amend([op], label)
    } else if (this.gesture) {
      this.document.apply(op, { gesture: this.gesture, label })
    } else {
      // Sealed on both sides: two quick swaps are two steps, and a swap right
      // after a drift is not folded into it.
      this.document.endGesture()
      this.document.apply(op, { label })
      this.document.endGesture()
    }
  }

  private amend(ops: Operation[], label: string): void {
    if (ops.length === 0) return
    const op: Operation = ops.length === 1 ? ops[0] : { type: 'batch', ops, label }
    this.document.apply(op, { history: false, label })
  }
}
