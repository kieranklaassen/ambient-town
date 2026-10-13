// A part of strokes: the time between two places on the timeline, on the
// strokes it was dragged across, as a time selection is in Ableton Live. A
// drag from the open field across strokes makes one, and so does Shift and a
// drag along a stroke; the agent names its two seconds (`select_span`). What
// then works on a stroke works on the part of it: Copy, Cut, Paste, Delete,
// Duplicate, Split, Crop, Mute and Reverse, and a drag carries the part away,
// or with the copy key a copy of it.
//
// Every edit here is Split's cut, made at the two ends of the part
// (`stroke-split.ts`): the pieces lie end to end and each plays the part of
// the sound it had, at the level it had. So what holds for a cut holds for
// these: a level line is cut at the level that played (`automationHeardAt`),
// a stroke that repeats its sound and is cut inside a repeat comes out with
// the rest of that repeat as a piece of its own, and an end of the part
// nearer an end of a stroke than the shortest stroke is that end.
//
// A part that is laid somewhere (duplicated, pasted, carried) takes the place
// of what its sound had there on the rows it shares: as a clip laid in Live
// replaces what its track had. A whole stroke that is copied or moved does
// not: it lies over what is there and cross-fades with it, as it always did.
//
// Pure, so the page, the agent and the tests go by the same rules
// (`docs/select-part.md`).

import { crossfadesChange, splitAsides, splitStrokesAt, type SplitStroke } from './stroke-split'
import { MIN_CLIP_SEC, clipEndSec, cropStrokes, rowsOverlap } from './timeline-clips'
import { createRegionId, type SampleRegion } from './timeline-model'

/** A part of strokes: from one second of the timeline to another, on the strokes named. */
export interface StrokeRange {
  fromSec: number
  toSec: number
  /** The strokes it is a part of. One that does not lie between the two seconds has no part in it. */
  ids: readonly string[]
}

/** Where a part lies on one stroke. */
export interface StrokePart {
  fromSec: number
  toSec: number
  /** The part is all of the stroke. */
  whole: boolean
}

/** The shortest part there is, as it is said: "50 ms". */
export const PART_SHORTEST = `${MIN_CLIP_SEC * 1000} ms`

/** What Crop says with no part selected: it is about one. */
export const CROP_NEEDS_PART =
  'Crop keeps a selected part and takes the rest of its strokes away: drag from the open field across a stroke to select a part first.'
/** What Merge says of a part with less than two pieces that sound: one piece is a stroke already. */
export const MERGE_PART_NEEDS_TWO =
  'Merge makes one stroke of two or more: a part of one stroke is a stroke of its own once it is split or cropped.'

/** The room up to the very end of the loop is room: lengths added up can land a hair past it. */
const FIELD_END_SLACK_SEC = 1e-6

/**
 * The part of a stroke that lies between two seconds of the timeline, or
 * null when less than the shortest stroke of it does. An end of the part
 * nearer an end of the stroke than the shortest stroke is that end: nothing
 * shorter can be cut off (`splitClip`).
 */
export function partOn(stroke: SampleRegion, fromSec: number, toSec: number): StrokePart | null {
  const start = stroke.startSec
  const end = clipEndSec(stroke)
  let from = Math.max(start, Math.min(fromSec, toSec))
  let to = Math.min(end, Math.max(fromSec, toSec))
  if (from - start < MIN_CLIP_SEC) from = start
  if (end - to < MIN_CLIP_SEC) to = end
  if (to - from < MIN_CLIP_SEC) return null
  return { fromSec: from, toSec: to, whole: from === start && to === end }
}

/**
 * The part between two seconds on the strokes named: the two in order, and
 * only the strokes that have a part there, in the order of the field. Null
 * when none has.
 */
export function rangeOf(strokes: readonly SampleRegion[], fromSec: number, toSec: number, ids: Iterable<string>): StrokeRange | null {
  const from = Math.min(fromSec, toSec)
  const to = Math.max(fromSec, toSec)
  if (!Number.isFinite(from) || !Number.isFinite(to)) return null
  const asked = new Set(ids)
  const there = strokes.filter((stroke) => asked.has(stroke.id) && partOn(stroke, from, to) !== null).map((stroke) => stroke.id)
  return there.length === 0 ? null : { fromSec: from, toSec: to, ids: there }
}

/**
 * The strokes a box dragged over the field crosses: between its two seconds,
 * on any of the rows from the one it began on to the one it has reached.
 */
export function strokesInBox(strokes: readonly SampleRegion[], fromSec: number, toSec: number, rowA: number, rowB: number): string[] {
  const top = Math.min(rowA, rowB)
  const bottom = Math.max(rowA, rowB)
  return strokes
    .filter((stroke) => stroke.row <= bottom && stroke.row + stroke.rows > top && partOn(stroke, fromSec, toSec) !== null)
    .map((stroke) => stroke.id)
}

/** The range as the field has it now: without the strokes that have left it or lie outside it. Null when none is left. */
export function rangeOnField(range: StrokeRange | null, strokes: readonly SampleRegion[]): StrokeRange | null {
  if (!range) return null
  const kept = rangeOf(strokes, range.fromSec, range.toSec, range.ids)
  if (!kept) return null
  return kept.ids.length === range.ids.length ? range : kept
}

/**
 * The range while its strokes are what is selected, as the field has it now: any other selection lets go of it.
 * `selected` is the strokes of the selection that are on the field.
 */
export function rangeOfSelection(
  range: StrokeRange | null,
  selected: readonly { id: string }[],
  strokes: readonly SampleRegion[],
): StrokeRange | null {
  const kept = rangeOnField(range, strokes)
  if (!kept || kept.ids.length !== selected.length) return null
  const ids = new Set(kept.ids)
  return selected.every((stroke) => ids.has(stroke.id)) ? kept : null
}

/**
 * Where the strokes of a range lie and what of their sound they play, as one string: while it is the same the
 * range is about the strokes it was made on. An undo, or an edit by anyone else, that moves or trims one of them
 * makes it another, and the range is then let go of rather than left lying over other audio.
 */
export function rangeStamp(range: StrokeRange, strokes: readonly SampleRegion[]): string {
  const ids = new Set(range.ids)
  return strokes
    .filter((stroke) => ids.has(stroke.id))
    .map((stroke) => [stroke.id, stroke.startSec, stroke.durationSec, stroke.offsetSec, stroke.reversed ? 1 : 0].join(':'))
    .sort()
    .join('|')
}

/** Whether the range cuts into a stroke: whether any of its strokes is in it only in part. */
export function cutsInto(range: StrokeRange, strokes: readonly SampleRegion[]): boolean {
  const ids = new Set(range.ids)
  return strokes.some((stroke) => ids.has(stroke.id) && partOn(stroke, range.fromSec, range.toSec)?.whole === false)
}

/** Whether a place on a stroke is inside the range: a press there takes hold of the part. */
export function rangeCovers(range: StrokeRange | null, stroke: SampleRegion, sec: number): boolean {
  if (!range || !range.ids.includes(stroke.id)) return false
  const part = partOn(stroke, range.fromSec, range.toSec)
  return part !== null && sec >= part.fromSec && sec <= part.toSec
}

/** The range that is all of these strokes: from where the first starts to where the last ends. Null with none. */
export function wholeRange(strokes: readonly SampleRegion[]): StrokeRange | null {
  if (strokes.length === 0) return null
  return {
    fromSec: Math.min(...strokes.map((stroke) => stroke.startSec)),
    toSec: Math.max(...strokes.map(clipEndSec)),
    ids: strokes.map((stroke) => stroke.id),
  }
}

/** Where a part lies on one stroke of the field: what is drawn over the stroke, and carried as a ghost. */
export interface PartBox {
  id: string
  fromSec: number
  toSec: number
  row: number
  rows: number
}

/** Where a range lies on each of its strokes, in the order of the field. */
export function partBoxes(strokes: readonly SampleRegion[], range: StrokeRange | null): PartBox[] {
  if (!range) return []
  const ids = new Set(range.ids)
  return strokes.flatMap((stroke) => {
    const part = ids.has(stroke.id) ? partOn(stroke, range.fromSec, range.toSec) : null
    return part ? [{ id: stroke.id, fromSec: part.fromSec, toSec: part.toSec, row: stroke.row, rows: stroke.rows }] : []
  })
}

/** How far something can be carried: the furthest that keeps all of it inside the loop and the field. */
export interface CarryRoom {
  minSec: number
  maxSec: number
  minRows: number
  maxRows: number
}

/** The room these boxes have to be carried in. */
export function carryRoom(
  boxes: readonly { fromSec: number; toSec: number; row: number; rows: number }[],
  loopLengthSec: number,
  fieldRows: number,
): CarryRoom {
  const start = Math.min(...boxes.map((box) => box.fromSec))
  const end = Math.max(...boxes.map((box) => box.toSec))
  const top = Math.min(...boxes.map((box) => box.row))
  const bottom = Math.max(...boxes.map((box) => box.row + box.rows))
  // `0 - x`, not `-x`: what lies at the very start or on the top row can go 0 back, never -0.
  return { minSec: 0 - start, maxSec: Math.max(0 - start, loopLengthSec - end), minRows: 0 - top, maxRows: Math.max(0 - top, fieldRows - bottom) }
}

/** A carry held inside its room: whole rows, and no further than the room goes. */
export function heldInRoom(room: CarryRoom, deltaSec: number, deltaRows: number): { deltaSec: number; deltaRows: number } {
  return {
    deltaSec: Math.min(room.maxSec, Math.max(room.minSec, deltaSec)),
    deltaRows: Math.min(room.maxRows, Math.max(room.minRows, Math.round(deltaRows))),
  }
}

/**
 * The range with its ends at two other seconds. Strokes of the sounds it is
 * on, on the rows it is on, join it where it now reaches them: a part that
 * was cut free and is then made longer takes in the rest of the stroke it
 * came from, as a time selection in Live runs on along its track.
 */
export function resizeRange(range: StrokeRange, strokes: readonly SampleRegion[], fromSec: number, toSec: number): StrokeRange | null {
  const ids = new Set(range.ids)
  const of = strokes.filter((stroke) => ids.has(stroke.id))
  const lane = strokes.filter((stroke) => ids.has(stroke.id) || of.some((mine) => mine.sampleId === stroke.sampleId && rowsOverlap(mine, stroke)))
  return rangeOf(strokes, fromSec, toSec, lane.map((stroke) => stroke.id))
}

/** The strokes of a range cut at its two ends. */
export interface Carved {
  /** The strokes the range has a part of, as they stood, in the order of the field. */
  of: readonly SampleRegion[]
  /** The field with every stroke of the range that it cuts into replaced by its pieces, where it stood in the order. */
  strokes: readonly SampleRegion[]
  /** The pieces that lie inside the range, in the order of the field: whole strokes of it among them. */
  inside: readonly SampleRegion[]
  /** The strokes that were cut, each with all of its pieces. Empty when the ends of the range lie on the strokes' own. */
  cut: readonly SplitStroke[]
  /** Whether strokes that share a row fade into each other otherwise than they did (`crossfadesChange`). */
  recrossed: boolean
  /** The strokes the range reaches into whose sound is still loading: nothing can be cut off them yet, and they are left out. */
  loading: readonly SampleRegion[]
}

/**
 * Cuts the strokes of a range at its two ends (`splitStrokesAt`), so the part
 * is pieces of its own. Nothing is taken off a stroke. A stroke that lies
 * wholly inside is not cut and is inside as it is; one whose sound is not
 * decoded cannot be cut, and is left out unless all of it is inside.
 */
export function carveRange(strokes: readonly SampleRegion[], range: StrokeRange): Carved {
  const ids = new Set(range.ids)
  const origin = new Map<string, { stroke: SampleRegion; part: StrokePart }>()
  const loading: SampleRegion[] = []
  for (const stroke of strokes) {
    if (!ids.has(stroke.id)) continue
    const part = partOn(stroke, range.fromSec, range.toSec)
    if (!part) continue
    if (!part.whole && stroke.sourceDurationSec == null) loading.push(stroke)
    else origin.set(stroke.id, { stroke, part })
  }
  // Each piece, by its id, to the stroke it is a piece of.
  const owner = new Map<string, string>([...origin.keys()].map((id) => [id, id]))
  let field = strokes
  const cutAt = (atSec: number, wanted: (of: { stroke: SampleRegion; part: StrokePart }) => boolean) => {
    const only = new Set<string>()
    for (const [piece, of] of owner) {
      const whose = origin.get(of)
      if (whose && wanted(whose)) only.add(piece)
    }
    if (only.size === 0) return
    const outcome = splitStrokesAt(field, atSec, only)
    field = outcome.strokes
    for (const { of, pieces } of outcome.cut) {
      const whose = owner.get(of.id)
      if (whose !== undefined) for (const piece of pieces) owner.set(piece.id, whose)
    }
  }
  cutAt(range.fromSec, ({ stroke, part }) => part.fromSec > stroke.startSec)
  cutAt(range.toSec, ({ stroke, part }) => part.toSec < clipEndSec(stroke))

  // By its middle: a cut on a repeat of the sound is made a hair after the place asked for.
  const within = (piece: SampleRegion, part: StrokePart) => {
    const middle = piece.startSec + piece.durationSec / 2
    return middle > part.fromSec && middle < part.toSec
  }
  const pieces = new Map<string, SampleRegion[]>()
  for (const stroke of field) {
    const of = owner.get(stroke.id)
    if (of !== undefined && origin.has(of)) pieces.set(of, [...(pieces.get(of) ?? []), stroke])
  }
  // A stroke none of whose pieces came to lie inside has no part after all, and stays as it stood: a cut that falls
  // a hair before a repeat of the sound is made on the repeat, which can leave a part shorter than that with nothing.
  const none = new Set([...origin].filter(([id, { part }]) => !(pieces.get(id) ?? []).some((piece) => within(piece, part))).map(([id]) => id))
  if (none.size > 0) {
    const back = new Set<string>()
    field = field.flatMap((stroke) => {
      const of = owner.get(stroke.id)
      if (of === undefined || !none.has(of)) return [stroke]
      if (back.has(of)) return []
      back.add(of)
      return [origin.get(of)!.stroke]
    })
    for (const id of none) {
      origin.delete(id)
      pieces.delete(id)
    }
  }
  const inside = field.filter((stroke) => {
    const whose = origin.get(owner.get(stroke.id) ?? '')
    return whose !== undefined && within(stroke, whose.part)
  })
  const cut: SplitStroke[] = []
  for (const [id, { stroke }] of origin) {
    const mine = pieces.get(id) ?? []
    if (mine.length > 1) cut.push({ of: stroke, pieces: mine })
  }
  return {
    of: [...origin.values()].map(({ stroke }) => stroke),
    strokes: field,
    inside,
    cut,
    recrossed: cut.length > 0 && crossfadesChange(strokes, field, cut),
    loading,
  }
}

/** The field without these strokes. */
function without(strokes: readonly SampleRegion[], gone: readonly SampleRegion[]): SampleRegion[] {
  const ids = new Set(gone.map((stroke) => stroke.id))
  return strokes.filter((stroke) => !ids.has(stroke.id))
}

/** What an edit of a part did, for whoever says it. */
export interface RangeEdit {
  /** The field after it. */
  strokes: readonly SampleRegion[]
  /** The cuts it made at the two ends of the part. */
  carved: Carved
}

/**
 * Delete: the part goes, and its strokes are left with a gap where it was.
 * A stroke that loses its start keeps its id on the first piece of it that is
 * left, so what was selected, or named by an agent, still is. The field as it
 * stood when the range has no part of a stroke that can be taken off.
 */
export function removeRange(strokes: readonly SampleRegion[], range: StrokeRange): RangeEdit {
  const carved = carveRange(strokes, range)
  if (carved.inside.length === 0) return { strokes, carved }
  const inside = new Set(carved.inside.map((stroke) => stroke.id))
  const named = new Map<string, string>()
  for (const { of, pieces } of carved.cut) {
    if (!inside.has(of.id)) continue
    const stays = pieces.find((piece) => !inside.has(piece.id))
    if (stays) named.set(stays.id, of.id)
  }
  const next = carved.strokes.flatMap((stroke) => {
    if (inside.has(stroke.id)) return []
    const id = named.get(stroke.id)
    return [id === undefined ? stroke : { ...stroke, id }]
  })
  return { strokes: next, carved }
}

/**
 * Crop, as Crop Clip in Live: the part stays and the rest of its strokes
 * goes. A stroke keeps its id on the first piece of it that stays, so what
 * was selected, or named by an agent, still is.
 */
export function cropRange(strokes: readonly SampleRegion[], range: StrokeRange): RangeEdit & { kept: readonly SampleRegion[] } {
  const carved = carveRange(strokes, range)
  if (carved.cut.length === 0) return { strokes, carved, kept: carved.inside }
  const inside = new Set(carved.inside.map((stroke) => stroke.id))
  const gone = new Set<string>()
  // The id of each stroke that was cut, for the first of its pieces that stays.
  const named = new Map<string, string>()
  for (const { of, pieces } of carved.cut) {
    const stays = pieces.filter((piece) => inside.has(piece.id))
    for (const piece of pieces) if (!inside.has(piece.id)) gone.add(piece.id)
    if (stays.length > 0 && stays[0].id !== of.id) named.set(stays[0].id, of.id)
  }
  const kept: SampleRegion[] = []
  const next = carved.strokes.flatMap((stroke) => {
    if (gone.has(stroke.id)) return []
    const id = named.get(stroke.id)
    const now = id === undefined ? stroke : { ...stroke, id }
    if (inside.has(stroke.id)) kept.push(now)
    return [now]
  })
  return { strokes: next, carved, kept }
}

/**
 * A change to the part alone (Mute, Reverse): its strokes are cut at its two
 * ends and each piece inside is changed. `changed` is those pieces as they
 * now are.
 */
export function changeRange(
  strokes: readonly SampleRegion[],
  range: StrokeRange,
  change: (piece: SampleRegion) => SampleRegion,
): RangeEdit & { changed: readonly SampleRegion[] } {
  const carved = carveRange(strokes, range)
  const inside = new Set(carved.inside.map((stroke) => stroke.id))
  const changed: SampleRegion[] = []
  const next = carved.strokes.map((stroke) => {
    if (!inside.has(stroke.id)) return stroke
    const now = change(stroke)
    changed.push(now)
    return now
  })
  return { strokes: carved.inside.length === 0 ? strokes : next, carved, changed }
}

/** What Copy or Cut took: strokes, or parts of strokes as strokes of their own, and the time they lay in. */
export interface CopiedStrokes {
  strokes: readonly SampleRegion[]
  /** Where what was copied began and ended: a stroke that started later inside it is laid that much later. */
  fromSec: number
  toSec: number
  /** It was a part of strokes: laid, it takes the place of what its sound had there. */
  part: boolean
}

/** The part of a range as Copy takes it: the field stays as it is. Null when there is nothing of it to take. */
export function copyRange(strokes: readonly SampleRegion[], range: StrokeRange): CopiedStrokes | null {
  const { inside } = carveRange(strokes, range)
  if (inside.length === 0) return null
  return { strokes: inside, fromSec: range.fromSec, toSec: range.toSec, part: true }
}

/** Whole strokes as Copy takes them, from where the first starts to where the last ends. Null with none. */
export function copyStrokes(strokes: readonly SampleRegion[]): CopiedStrokes | null {
  const range = wholeRange(strokes)
  return range && { strokes, fromSec: range.fromSec, toSec: range.toSec, part: false }
}

/** What a stroke gave up to a part that was laid over it: so much of it, between these two seconds. */
export interface GaveWay {
  sampleId: number
  name: string
  row: number
  fromSec: number
  toSec: number
}

/** What laying a part did to the strokes it landed on. */
export interface Landing {
  /** What strokes of its sound gave up where it landed, each as it lay there. Empty where it landed on none. */
  gaveWay: readonly GaveWay[]
  /** What the cuts made for it change in the sound past the joins (`splitAsides`), each said once. */
  asides: readonly string[]
}

const NO_LANDING: Landing = { gaveWay: [], asides: [] }

/**
 * The field with room made for these pieces: where one lands, every other
 * stroke of its sound that shares a row with it gives up what it had there,
 * as a clip laid in Live takes the place of what its track had.
 */
function clearedUnder(strokes: readonly SampleRegion[], pieces: readonly SampleRegion[]): Landing & { strokes: readonly SampleRegion[] } {
  let field = strokes
  const gaveWay: GaveWay[] = []
  const asides: string[] = []
  for (const piece of pieces) {
    const end = clipEndSec(piece)
    const under = field.filter(
      (stroke) => stroke.sampleId === piece.sampleId && rowsOverlap(stroke, piece) && partOn(stroke, piece.startSec, end) !== null,
    )
    if (under.length === 0) continue
    const { strokes: cleared, carved } = removeRange(field, { fromSec: piece.startSec, toSec: end, ids: under.map((stroke) => stroke.id) })
    if (carved.inside.length === 0) continue
    field = cleared
    for (const gone of carved.inside) {
      const before = gaveWay[gaveWay.length - 1]
      // Two pieces of the part that lie end to end take one stretch of the stroke under them: it is said once.
      if (before && before.sampleId === gone.sampleId && before.row === gone.row && Math.abs(before.toSec - gone.startSec) < FIELD_END_SLACK_SEC) {
        before.toSec = clipEndSec(gone)
      } else {
        gaveWay.push({ sampleId: gone.sampleId, name: gone.name, row: gone.row, fromSec: gone.startSec, toSec: clipEndSec(gone) })
      }
    }
    for (const aside of splitAsides(carved)) if (!asides.includes(aside)) asides.push(aside)
  }
  return { strokes: field, gaveWay, asides }
}

/** The field with these pieces laid on it: over what is there, or with `part` in its place (`clearedUnder`). */
function laidOn(strokes: readonly SampleRegion[], pieces: readonly SampleRegion[], part: boolean): Landing & { strokes: SampleRegion[] } {
  const under = part ? clearedUnder(strokes, pieces) : { strokes, ...NO_LANDING }
  return { strokes: [...under.strokes, ...pieces], gaveWay: under.gaveWay, asides: under.asides }
}

/** What was laid on the field: the strokes it is now, the time they lie in, and what they landed on. */
export interface Laid extends Landing {
  strokes: readonly SampleRegion[]
  laid: readonly SampleRegion[]
  fromSec: number
  toSec: number
}

/**
 * Paste: what was copied, laid so it begins at `atSec`, on the rows it came
 * from, or as near to there as keeps it whole inside the loop. Each stroke
 * of it is a new stroke. What reaches past the end of the loop all the same
 * (it is longer than the loop) is cut there.
 */
export function pasteCopied(strokes: readonly SampleRegion[], copied: CopiedStrokes, atSec: number, loopLengthSec: number): Laid {
  const length = copied.toSec - copied.fromSec
  const fromSec = Math.min(Math.max(0, atSec), Math.max(0, loopLengthSec - length))
  const shift = fromSec - copied.fromSec
  const laid = cropStrokes(
    copied.strokes.map((stroke) => ({ ...stroke, id: createRegionId(), startSec: Math.max(0, stroke.startSec + shift) })),
    loopLengthSec,
  )
  return { ...laidOn(strokes, laid, copied.part), laid, fromSec, toSec: Math.min(loopLengthSec, fromSec + length) }
}

/** Whether the range ends where the loop does: there is no room after it for anything. */
export function endsWithLoop(range: StrokeRange, loopLengthSec: number): boolean {
  return range.toSec > loopLengthSec - MIN_CLIP_SEC
}

/**
 * Duplicate: the part again, right after itself, in place of what its sound
 * had there. Up to the end of the loop: what would reach past it is cut
 * there. Null when the part ends where the loop does, or has nothing in it.
 */
export function duplicateRange(strokes: readonly SampleRegion[], range: StrokeRange, loopLengthSec: number): Laid | null {
  const length = range.toSec - range.fromSec
  if (endsWithLoop(range, loopLengthSec)) return null
  const { inside } = carveRange(strokes, range)
  if (inside.length === 0) return null
  const laid = cropStrokes(
    inside.map((stroke) => ({ ...stroke, id: createRegionId(), startSec: stroke.startSec + length })),
    loopLengthSec,
  )
  if (laid.length === 0) return null
  return { ...laidOn(strokes, laid, true), laid, fromSec: range.toSec, toSec: Math.min(loopLengthSec, range.toSec + length) }
}

/** A part taken hold of, to be carried somewhere: the field as it stood, and the part cut free of its strokes. */
export interface Lifted {
  base: readonly SampleRegion[]
  carved: Carved
  range: StrokeRange
  /** It takes the place of what its sound has where it lands: a part does, whole strokes carried together do not. */
  replaces: boolean
  /** The id each piece's copy has, should the copy key be held: the same copy for as long as the part is held. */
  copies: ReadonlyMap<string, string>
}

/** Takes hold of the part of a range. Null when there is nothing of it to carry. */
export function liftRange(strokes: readonly SampleRegion[], range: StrokeRange, replaces: boolean): Lifted | null {
  const carved = carveRange(strokes, range)
  if (carved.inside.length === 0) return null
  return { base: strokes, carved, range, replaces, copies: new Map(carved.inside.map((piece) => [piece.id, createRegionId()])) }
}

/** How far a part that was taken hold of can go: the furthest that keeps all of it inside the loop and the field. */
export function carryLimits(lifted: Lifted, loopLengthSec: number, fieldRows: number): CarryRoom {
  return carryRoom(
    lifted.carved.inside.map((piece) => ({ fromSec: piece.startSec, toSec: clipEndSec(piece), row: piece.row, rows: piece.rows })),
    loopLengthSec,
    fieldRows,
  )
}

/**
 * The part carried somewhere: the field with it there, the pieces it is, the range that is on them, and what it
 * landed on. Its `asides` are of every cut the carry made: at the two ends of the part where it was taken out of
 * its strokes (a copy makes none there), and where it landed.
 */
export interface Carried extends Landing {
  strokes: readonly SampleRegion[]
  moved: readonly SampleRegion[]
  range: StrokeRange
  /** How far it went, once held inside the loop and the field. */
  deltaSec: number
  deltaRows: number
}

/**
 * The part of `lifted` carried `deltaSec` along the loop and `deltaRows`
 * down the field, as far as keeps all of it inside both. With `copy` a copy
 * of it goes and the strokes stay whole, as a drag with the copy key held
 * does in Live. Carried nowhere, the field is as it stood: nothing is cut.
 */
export function carryLifted(
  lifted: Lifted,
  deltaSec: number,
  deltaRows: number,
  copy: boolean,
  loopLengthSec: number,
  fieldRows: number,
): Carried {
  const { deltaSec: bySec, deltaRows: byRows } = heldInRoom(carryLimits(lifted, loopLengthSec, fieldRows), deltaSec, deltaRows)
  const pieces = lifted.carved.inside
  if (bySec === 0 && byRows === 0) {
    return { strokes: lifted.base, moved: pieces, range: lifted.range, deltaSec: 0, deltaRows: 0, ...NO_LANDING }
  }
  const moved = pieces.map((piece) => ({
    ...piece,
    id: copy ? (lifted.copies.get(piece.id) ?? piece.id) : piece.id,
    startSec: Math.max(0, piece.startSec + bySec),
    row: piece.row + byRows,
  }))
  const rest = copy ? lifted.base : without(lifted.carved.strokes, pieces)
  // Whole strokes that are moved stay where they stood in the order of the field, as one that is dragged does.
  const inPlace = !copy && !lifted.replaces ? new Map(moved.map((piece) => [piece.id, piece])) : null
  const landed = inPlace
    ? { strokes: lifted.carved.strokes.map((stroke) => inPlace.get(stroke.id) ?? stroke), ...NO_LANDING }
    : laidOn(rest, moved, lifted.replaces)
  // A copy leaves its strokes whole: only where it lands is anything cut.
  const lifting = copy ? [] : splitAsides(lifted.carved)
  return {
    strokes: landed.strokes,
    moved,
    range: { fromSec: lifted.range.fromSec + bySec, toSec: lifted.range.toSec + bySec, ids: moved.map((piece) => piece.id) },
    deltaSec: bySec,
    deltaRows: byRows,
    gaveWay: landed.gaveWay,
    asides: [...lifting, ...landed.asides.filter((aside) => !lifting.includes(aside))],
  }
}

/** How long a part is, as it is said: "2.5 s", or "250 ms" under a second. */
export function partLength(fromSec: number, toSec: number): string {
  const length = Math.max(0, toSec - fromSec)
  if (length < 1) return `${Math.round(length * 1000)} ms`
  const tenths = Math.round(length * 10) / 10
  return `${Number.isInteger(tenths) ? tenths.toFixed(0) : tenths.toFixed(1)} s`
}

/** The part as it is named in a line that passes: of one stroke by that stroke's name, of several by their count. */
export function partWords(of: readonly SampleRegion[], fromSec: number, toSec: number): string {
  const long = partLength(fromSec, toSec)
  return of.length === 1 ? `${long} of "${of[0].name}"` : `${long} of ${of.length} strokes`
}

/**
 * What an edit of a part did, for the line that passes: what was done to how much of which strokes, and what the
 * cuts at its two ends change in the sound past the joins (`splitAsides`).
 */
export function partNote(did: string, carved: Carved, fromSec: number, toSec: number): string {
  return [`${did} ${partWords(carved.of, fromSec, toSec)}.`, ...splitAsides(carved)].join(' ')
}

/** The same for a part that was carried: what its cuts change is of the cuts the carry made (`Carried.asides`). */
export function carriedNote(did: string, lifted: Lifted, carried: Carried): string {
  return [`${did} ${partWords(lifted.carved.of, lifted.range.fromSec, lifted.range.toSec)}.`, ...carried.asides].join(' ')
}

/** Why a range has no part to work on, in a sentence for the person. */
export function rangeRefusal(carved: Carved): string {
  if (carved.loading.length > 0) {
    return `"${carved.loading[0].name}" is still loading: a part of it can be taken once its sound is there.`
  }
  return 'No stroke has a part there.'
}

/** Whether the field is the room up to `loopLengthSec` for one more of this length after `toSec`. */
export function roomAfter(toSec: number, lengthSec: number, loopLengthSec: number): boolean {
  return toSec + lengthSec <= loopLengthSec + FIELD_END_SLACK_SEC
}
