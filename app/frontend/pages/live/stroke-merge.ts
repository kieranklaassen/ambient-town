// Merging strokes: the selected strokes become one stroke of one new sound.
//
// With two strokes or more selected (`stroke-selection.ts`), Merge renders
// them to one piece of audio, keeps that as a take, and puts one stroke of
// the take where they were, on a field where a
// selection can hold strokes of any sounds at any height. The strokes that
// were merged go, the new one is selected, and the whole of it is one undo
// step. A muted stroke is not heard, so it is not merged: it stays where it is.
//
// The merged stroke is meant to sound as its parts did the moment before.
// What a stroke sounds like is three things in a row: its own audio (the part
// of the sound it plays, its level, its fades, backwards or not), its place on
// the field (`paint-depth.ts`: further back is quieter, duller, to a side and
// into the room) and the channel of the mix it plays through (level, pan and
// effects). The first is always in the merged audio. Of the other two the
// rule is one: what the parts share stays as it is, live, and what they do not
// share is printed into the audio.
//
//   the place   The parts are on one line (the same top row and the same size),
//               or the field is flat (Depth at 0): the merged stroke sits on
//               that line, and its place is still its row's. Otherwise each
//               part's place is in the audio, the room it rang in too, and the
//               merged stroke sits in front, where a place does nothing.
//   the channel The parts play through one channel: the take plays through it
//               as well (it joins the channel, as two channels are merged in
//               `channel-merge.ts`), so the level, the pan and the effects stay
//               on the mixer. Otherwise each part is rendered through its own
//               channel, and the take has a channel of its own with nothing set.
//
// A place can only stay live where it would do to the merged audio what it
// did to the parts. So it is printed as well when a channel that is printed
// has effects or a pan (they came after the place, and are in the audio
// before it now), and when the parts are of one channel and of two off the
// middle (the engine pans the two by different laws).
//
// The field cross-fades strokes that share a row where they overlap, and the
// fades each part has from that are in the audio, whoever the neighbour is.
// So the merged stroke must get none of its own, and it sits only where it
// cross-fades with nothing: on its parts' line when that is so (if not, the
// place is printed and it goes in front), in front at the usual size or one
// row tall, and in a flat field on any row that is open. A stroke that is not
// merged and had a fade from a part keeps it, written into the stroke, so it
// does not come in or leave harder for the part having gone (only the end a
// part faded: a cross-fade with a stroke that stays is still the field's). Only where no
// such line is open is the merge not quite its parts, and it says so. With a
// printed place and the front taken, the merged stroke sits on the first open
// line behind it, its level made up, and sounds that little further off. With
// nowhere open at all it lies over another stroke and cross-fades with it.
//
// A sound has one level lane for all its strokes, so the render plays each
// sound under its whole lane: a line drawn on a stroke that is not merged is
// in the audio where that stroke lies over a part.
//
// What a merged stroke no longer is: strokes that follow the tempo or the key,
// that sit some passes out, or that take chords in turn. It is audio, as a
// kept take is, and holds what its parts play on the first pass.
//
// This file works out what a merge is; `audio/merge-render.ts` renders it and
// the page (`use-stroke-merge.ts`) keeps the take and writes the stroke.

import {
  findTrack,
  groupDestination,
  type Clip,
  type Operation,
  type Score,
  type ScoreStrip,
} from '@kieranklaassen/live-mix'

import {
  brushTrackName,
  brushTrimId,
  channelGroupOf,
  channelOf,
  soundStripOwner,
} from '@/audio/arrangement-score'
import { isLaidDesk } from '@/audio/desk-strip'
import type { MergeSound, MergeThrough } from '@/audio/merge-render'

import { mergeOps } from './channel-merge'
import { strokePlace } from './paint-depth'
import { automationBreakpoints, regionToClip } from './regions-to-clips'
import { clipEndSec, effectiveFades, openRow, rowLimit, strokeGainDb, type ClipFades } from './timeline-clips'
import { DEFAULT_STROKE_ROWS, STROKE_GAIN_MAX_DB, createSampleRegion, type SampleRegion } from './timeline-model'

/** What a take made by Merge is called, ahead of its number. */
export const MERGED_LABEL = 'Merged'
/** A tail the end of the loop cuts off is faded over this long at the most, in seconds. */
export const MERGE_CUT_FADE_SEC = 2

export const MERGE_NEEDS_TWO = 'Merge takes two strokes or more: hold Shift and click each one, then Merge.'
export const MERGE_NEEDS_SOUND = 'Fewer than two of these strokes sound: a muted stroke is not merged.'
/** Said with a merge whose stroke found no line in front. */
export const MERGE_SET_BACK = 'The front of the field is taken there, so it sits a little way back and sounds a little further off than its parts did: move it to the top row when there is room.'
/** Said with a merge whose stroke found no line of its own. */
export const MERGE_LIES_OVER = 'It lies over another stroke there and cross-fades with it: move one of them to hear it as it was.'
export const MERGE_LOADING = 'A sound of these strokes is still loading. Try again in a moment.'

/** Where a merged stroke sits on the field. */
export interface MergeLine {
  row: number
  rows: number
  /** The stroke's own level there, in dB: what a size that is not in the audio adds is taken off again. */
  gainDb: number
}

/** A merge that can be made. */
export interface MergePlan {
  ok: true
  /** The strokes that are merged, in the order they start. */
  parts: SampleRegion[]
  /** The selected strokes that are left where they are: the muted ones. */
  left: SampleRegion[]
  /** Where the first part starts, and how long it is from there to the end of the last. */
  startSec: number
  spanSec: number
  /** Whether the merged stroke's place is still its row's, or each part's place is in the audio. */
  place: 'kept' | 'printed'
  /** Whether the take plays through the one channel its parts shared, or each part's channel is in the audio. */
  channel: 'joined' | 'printed'
  /** The channel the take joins, as the sound it is named after; null where the channels are printed. */
  join: number | null
  /** The lines the merged stroke may sit on, the best first: on each of them it sounds as its parts did. */
  lines: MergeLine[]
  /** Every row sounds the same (a flat field), so any open row will do as well. */
  anyRow: boolean
  /** How much the field's depth does, as the merge found it. */
  depth: number
  /** The fades other strokes have from a part, by stroke: written into them as the part goes. */
  held: Map<string, ClipFades>
  /** The take is one channel of audio: every part was, and nothing printed spread them. */
  mono: boolean
  /** The audio runs on past the last part for as long as it rings: the room and the effects that are printed. */
  tail: boolean
  /** How much of each sound's strip the render plays the parts through. */
  through: MergeThrough
  /** The parts as the render plays them, sound by sound, the first of them at second 0. */
  sounds: MergeSound[]
}

export type MergeOutcome = MergePlan | { ok: false; why: string }

export interface MergeInput {
  /** The selected strokes, as the field has them. */
  selected: readonly SampleRegion[]
  /** Every stroke of the field: the parts have the crossfades the field gives them. */
  strokes: readonly SampleRegion[]
  score: Score
  /** How much the field's depth does (0 is a flat field). */
  depth: number
  /** How many channels the audio a stroke plays has; null while it has none in the engine. */
  channelsOf: (stroke: SampleRegion) => number | null
}

/**
 * A strip that does nothing to a sound but turn it up or down: in the middle,
 * with no effect that is on. Its strip of the desk the mix is on does not
 * count: it is not in the audio, and the merged stroke's channel has one.
 */
function onlyALevel(strip: ScoreStrip, trim?: string): boolean {
  return strip.pan === 0 && strip.inserts.every((device) => device.id === trim || device.bypass || isLaidDesk(device))
}

/**
 * Whether what the render plays these sounds through only sets levels: their
 * own tracks, and with `channels` the buses of the merged channels they feed.
 */
function onlyLevels(score: Score, sounds: readonly number[], channels: boolean): boolean {
  return sounds.every((sampleId) => {
    const track = findTrack(score, brushTrackName(sampleId))
    if (track?.kind !== 'audio' || !onlyALevel(track.strip, brushTrimId(sampleId))) return false
    const bus = channels ? channelGroupOf(score, sampleId) : null
    return bus === null || onlyALevel(bus.strip)
  })
}

function sameLine(strokes: readonly SampleRegion[]): boolean {
  return strokes.every((stroke) => stroke.row === strokes[0].row && stroke.rows === strokes[0].rows)
}

/** A clip without what only a piece that goes round has: it plays on every pass, and what it starts on. */
function onePass(clip: Clip, startSec: number): Clip {
  const { chance: _chance, turns: _turns, ...played } = clip
  return { ...played, startSec: clip.startSec - startSec }
}

function sameFades(a: ClipFades | undefined, b: ClipFades | undefined): boolean {
  return a?.fadeInSec === b?.fadeInSec && a?.fadeOutSec === b?.fadeOutSec
}

/** A stroke with the fades the field gave it written into it, where they are longer than its own. */
function withHeldFades(stroke: SampleRegion, held: ReadonlyMap<string, ClipFades>): SampleRegion {
  const fades = held.get(stroke.id)
  if (!fades) return stroke
  const fadeInSec = Math.max(stroke.fadeInSec, fades.fadeInSec)
  const fadeOutSec = Math.max(stroke.fadeOutSec, fades.fadeOutSec)
  return fadeInSec === stroke.fadeInSec && fadeOutSec === stroke.fadeOutSec ? stroke : { ...stroke, fadeInSec, fadeOutSec }
}

/**
 * Whether a stroke sits among others without a cross-fade: the field gives
 * it no fade it does not have, and gives none of them another fade for it.
 */
export function sitsClear(others: readonly SampleRegion[], stroke: SampleRegion): boolean {
  const alone = effectiveFades(others)
  const beside = effectiveFades([...others, stroke])
  return sameFades(beside.get(stroke.id), stroke) && others.every((other) => sameFades(alone.get(other.id), beside.get(other.id)))
}

/**
 * What merging the selected strokes comes to, or why they cannot be merged.
 * Nothing is changed: the page renders `sounds` and writes the stroke
 * (`mergedStroke`).
 */
export function planMerge({ selected, strokes, score, depth, channelsOf }: MergeInput): MergeOutcome {
  if (selected.length < 2) return { ok: false, why: MERGE_NEEDS_TWO }
  const parts = selected.filter((stroke) => !stroke.muted).sort((a, b) => a.startSec - b.startSec)
  if (parts.length < 2) return { ok: false, why: MERGE_NEEDS_SOUND }
  const counts = parts.map((stroke) => (stroke.sourceDurationSec == null ? null : channelsOf(stroke)))
  if (counts.some((count) => count === null)) return { ok: false, why: MERGE_LOADING }

  const startSec = parts[0].startSec
  const spanSec = Math.max(...parts.map(clipEndSec)) - startSec
  const sampleIds = [...new Set(parts.map((stroke) => stroke.sampleId))]

  // The channel: one strip for all of them, or each its own.
  const joined = new Set(sampleIds.map((sampleId) => soundStripOwner(score, sampleId))).size === 1
  const onBus = channelGroupOf(score, sampleIds[0]) !== null
  // A channel that stays live is not rendered. Under a bus a sound's own track is still its own, and is.
  const through: MergeThrough = joined ? (onBus ? 'track' : 'nothing') : 'channel'

  // The crossfades of the field as it stands are in the audio. A stroke that stays and had a fade
  // from a part keeps that fade.
  const fades = effectiveFades(strokes)
  const merged = new Set(parts.map((stroke) => stroke.id))
  const staying = strokes.filter((stroke) => !merged.has(stroke.id))
  const without = effectiveFades(staying)
  const held = new Map<string, ClipFades>()
  for (const stroke of staying) {
    const had = fades.get(stroke.id)
    const has = without.get(stroke.id)
    if (!had || !has || sameFades(had, has)) continue
    // Only the end that had its fade from a part: a cross-fade with a stroke that stays is still the field's to give.
    held.set(stroke.id, {
      fadeInSec: had.fadeInSec === has.fadeInSec ? stroke.fadeInSec : had.fadeInSec,
      fadeOutSec: had.fadeOutSec === has.fadeOutSec ? stroke.fadeOutSec : had.fadeOutSec,
    })
  }
  const others = staying.map((stroke) => withHeldFades(stroke, held))

  // The place: live where it does to the merged audio what it did to each part.
  const flat = depth <= 0
  const oneLine = sameLine(parts)
  // The line of the parts takes the merged stroke only where it cross-fades with nothing there.
  const lineIsClear =
    oneLine && sitsClear(others, { ...parts[0], id: '', startSec, durationSec: spanSec, fadeInSec: 0, fadeOutSec: 0 })
  const allOne = counts.every((count) => count === 1)
  const allTwo = counts.every((count) => count !== 1)
  // One law of panning for all of them: all of one channel, all of two, or a line in the middle, where the two laws agree.
  const oneLaw = allOne || allTwo || (!flat && strokePlace(parts[0], depth).pan === 0)
  const kept =
    (flat || lineIsClear) &&
    oneLaw &&
    (through === 'nothing' || onlyLevels(score, sampleIds, through === 'channel'))
  // The size of the parts is the merged stroke's where it stays on their line; otherwise it is in the audio.
  const sized = kept && oneLine

  const lines: MergeLine[] = sized
    ? [{ row: parts[0].row, rows: parts[0].rows, gainDb: 0 }]
    : flat
      ? // Every row sounds the same: by its parts, at the size that adds nothing, and no lower than that size has room.
        [
          {
            row: Math.min(...parts.map((stroke) => stroke.row), rowLimit(DEFAULT_STROKE_ROWS)),
            rows: DEFAULT_STROKE_ROWS,
            gainDb: 0,
          },
        ]
      : // In front, where a place does nothing: at the size that adds nothing, or one row tall with what that takes off given back.
        [
          { row: 0, rows: DEFAULT_STROKE_ROWS, gainDb: 0 },
          { row: 0, rows: 1, gainDb: -strokeGainDb(1) },
        ]

  const clipOf = (stroke: SampleRegion): Clip => {
    const stands = fades.get(stroke.id) ?? stroke
    if (!kept) return onePass(regionToClip(stroke, stands, depth), startSec)
    const clip = regionToClip(stroke, stands, 0)
    return onePass(
      {
        ...clip,
        // Named in the middle: the engine plays it at its level whatever that is, and one channel as loud as two.
        pan: 0,
        // The size is the merged stroke's too where the line is, and is not printed twice.
        gainDb: stroke.gainDb + (sized ? 0 : strokeGainDb(stroke.rows)),
      },
      startSec,
    )
  }
  const sounds = sampleIds.map((sampleId): MergeSound => {
    const own = parts.filter((stroke) => stroke.sampleId === sampleId)
    return {
      sampleId,
      clips: own.map(clipOf),
      // The level lines, on the render's clock. A sound has one lane for all its strokes, so a line drawn on a
      // stroke that is not merged is heard on the parts it lies over: the lane is every stroke's of the sound.
      automation: automationBreakpoints(
        strokes.filter((stroke) => stroke.sampleId === sampleId),
        startSec,
      ).map((point) => ({ ...point, timeSec: point.timeSec - startSec })),
    }
  })

  return {
    ok: true,
    parts,
    left: selected.filter((stroke) => stroke.muted),
    startSec,
    spanSec,
    place: kept ? 'kept' : 'printed',
    channel: joined ? 'joined' : 'printed',
    join: joined ? channelOf(score, sampleIds[0]) : null,
    lines,
    anyRow: flat,
    depth,
    held,
    mono: kept && allOne,
    tail: !kept,
    through,
    sounds,
  }
}

/** The take a merge made, as the stroke needs it. */
export interface MergedTake {
  sampleId: number
  name: string
  url: string
  durationSec: number
}

/** The field once a merge is written. */
export interface MergedField {
  /** Every stroke of the field: the parts gone, the merged stroke there. */
  strokes: SampleRegion[]
  /** The stroke that stands where the parts were. */
  stroke: SampleRegion
  /** How many rows behind the front the merged stroke sits where the front was taken; 0 where it sounds as its parts did. */
  back: number
  /** No line was open: the merged stroke lies over another stroke and cross-fades with it. */
  over: boolean
}

/**
 * The first line behind the front where a stroke sits clear, with its level
 * made up for how far back that is: for a merged stroke whose place is in
 * its audio, and should have been in front. Null where none is open as far
 * back as a stroke's own level can make up for.
 */
function lineBehind(others: readonly SampleRegion[], laid: SampleRegion, depth: number): SampleRegion | null {
  for (let row = 1; row <= rowLimit(1); row += 1) {
    for (const rows of [DEFAULT_STROKE_ROWS, 1]) {
      if (row > rowLimit(rows)) continue
      const gainDb = -strokeGainDb(rows) - strokePlace({ row, rows }, depth).levelDb
      if (gainDb > STROKE_GAIN_MAX_DB) continue
      const stroke = { ...laid, row, rows, gainDb }
      if (sitsClear(others, stroke)) return stroke
    }
  }
  return null
}

/**
 * The field with a merge written into it: the parts gone, the other strokes
 * holding the fades they had from them, and one stroke of the take from
 * where the first part started, on the first line where it cross-fades with
 * nothing (`MergePlan.lines`; `back` and `over` say when there is none). It ends where the take does, or at the end of
 * the loop where the take's tail runs past it; a tail cut there is faded, so
 * the stroke does not stop dead. `strokes` is the field as it stands now.
 */
export function mergedField(
  plan: MergePlan,
  take: MergedTake,
  strokes: readonly SampleRegion[],
  loopSec: number,
): MergedField {
  const merged = new Set(plan.parts.map((stroke) => stroke.id))
  const others = strokes.filter((stroke) => !merged.has(stroke.id)).map((stroke) => withHeldFades(stroke, plan.held))
  const room = Math.max(0, loopSec - plan.startSec)
  // A place that stayed live is exactly as long as its parts were: what the take holds past them is how the last is let go.
  const whole = plan.tail ? take.durationSec : Math.min(plan.spanSec, take.durationSec)
  const durationSec = Math.min(whole, room)
  const cut = whole - durationSec
  const ringing = Math.max(0, durationSec - plan.spanSec)
  const first = plan.lines[0]
  const laid: SampleRegion = {
    ...createSampleRegion({
      sampleId: take.sampleId,
      name: take.name,
      url: take.url,
      startSec: plan.startSec,
      durationSec,
      sourceDurationSec: take.durationSec,
      row: first.row,
      rows: first.rows,
      fixedLength: true,
    }),
    gainDb: first.gainDb,
    fadeOutSec: cut > 1e-6 ? Math.min(MERGE_CUT_FADE_SEC, ringing) : 0,
  }
  const on = (line: MergeLine): SampleRegion => ({ ...laid, row: line.row, rows: line.rows, gainDb: line.gainDb })
  const tries = plan.lines.map(on)
  if (plan.anyRow) {
    const open = openRow(others, laid.startSec, clipEndSec(laid), first.rows, rowLimit(first.rows))
    if (open !== null) tries.push(on({ ...first, row: open }))
  }
  const clear = tries.find((stroke) => sitsClear(others, stroke))
  // A place that is in the audio can sit a little way back when the front is taken; one that is live is its line's.
  const behind = clear || plan.anyRow || plan.place !== 'printed' ? null : lineBehind(others, laid, plan.depth)
  const stroke = clear ?? behind ?? laid
  return { strokes: [...others, stroke], stroke, back: behind ? behind.row : 0, over: !clear && !behind }
}

/**
 * What it takes for the take of a merge to play through the channel its
 * parts shared, read from the arrangement once the take has its track: into
 * the bus of a merged channel, or with the one sound of a channel into a bus
 * made for the two (`mergeOps`). Nothing where the channels were printed.
 */
export function joinOps(score: Score, plan: MergePlan, takeId: number): Operation[] {
  if (plan.join === null) return []
  const bus = channelGroupOf(score, plan.join)
  if (bus) return [{ type: 'strip.route', id: brushTrackName(takeId), destination: groupDestination(bus.id) }]
  return mergeOps(score, takeId, plan.join, 'into')
}

/** What is said once a merge is made: how many strokes, what they are now, and what of them is in the audio. */
export function mergeNote(plan: MergePlan, name: string, field?: Pick<MergedField, 'back' | 'over'>): string {
  const printed =
    plan.place === 'printed' && plan.channel === 'printed'
      ? ' Their places on the field and their channels are in its audio.'
      : plan.place === 'printed'
        ? ' Their places on the field are in its audio.'
        : plan.channel === 'printed'
          ? ' Their channels are in its audio.'
          : ''
  const left = plan.left.length === 0 ? '' : ` ${plan.left.length === 1 ? 'The muted stroke' : `The ${plan.left.length} muted strokes`} stayed.`
  const lies = field?.over ? ` ${MERGE_LIES_OVER}` : field?.back ? ` ${MERGE_SET_BACK}` : ''
  return `Merged ${plan.parts.length} strokes into "${name}".${printed}${left}${lies}`
}
