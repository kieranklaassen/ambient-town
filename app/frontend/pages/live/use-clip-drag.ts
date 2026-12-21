import {
  useCallback,
  useRef,
  useState,
  type MouseEvent as ReactMouseEvent,
  type PointerEvent as ReactPointerEvent,
  type RefObject,
} from 'react'

import { dragCopies, dragMovesFree } from './keymap'
import {
  clipEndSec,
  fromTheTop,
  isClipTrimmable,
  moveClip,
  moveClipRows,
  setClipGain,
  setFadeIn,
  setFadeOut,
  trimClipEnd,
  trimClipStart,
  type ClipFades,
} from './timeline-clips'
import {
  LOOP_LENGTH_SEC,
  ROOM_ROWS,
  ROW_PX,
  createRegionId,
  dragSnapSec,
  gridSec,
  STROKE_GAIN_MIN_DB,
  snapSec,
  type SampleRegion,
} from './timeline-model'

/** The part of a stroke a press takes hold of; `gain` is the grip on its level line. */
export type ClipDragTarget = 'move' | 'trim-start' | 'trim-end' | 'fade-in' | 'fade-out' | 'gain'

/** Width of the trim strip on each edge of a clip: it reaches as far in as the grip drawn there. */
export const EDGE_ZONE_PX = 10
/** Grab radius of a fade handle, and the height of the band it lives in. */
export const FADE_HANDLE_PX = 10
/** Half the width of the grip on a stroke's level line. */
export const LEVEL_GRIP_HALF_PX = 7
/** Height of the grip on the level line, as tall as a fade knob. */
export const LEVEL_GRIP_HEIGHT_PX = 9
const LEVEL_GRIP_RISE_PX = LEVEL_GRIP_HEIGHT_PX / 2
/** How far above and below the level line a press still takes the grip. */
export const LEVEL_GRAB_PX = 4
/** How far the level line keeps from the stroke's top and bottom edge. */
export const LEVEL_PAD_PX = 4
/** Clear space between a stroke's name and the level grip beside it. */
export const LEVEL_NAME_GAP_PX = 3
/** A name with less room than this beside the grip says nothing: a letter or two. */
const LEAST_NAME_PX = 44
/** How much further than a mouse a finger reaches for a handle, in px: a fingertip covers what it points at. */
export const FINGER_REACH_PX = 8
/** What one px of drag on the grip adds to the level, in dB: the same on a stroke of any height. */
export const LEVEL_DB_PER_PX = 0.5

export interface ClipHit {
  offsetXPx: number
  offsetYPx: number
  widthPx: number
  fadeInPx: number
  fadeOutPx: number
  trimmable: boolean
  /** Radius of the stroke's rounded ends; nothing can be pressed in the corners outside them. */
  capPx?: number
  /** The stroke's height and its own level: where its level line is. Without a height it has none. */
  heightPx?: number
  gainDb?: number
  /** Where the name the stroke shows ends, in px from its left edge; without one it shows none. */
  nameEndPx?: number
  /** And its rows, in px from the stroke's top; without them it is taken to lie on every one. */
  nameTopPx?: number
  nameBottomPx?: number
  /** How much further out than drawn each handle is taken hold of: none for a mouse or a pen. */
  reachPx?: number
  /** The press takes no handle, only the stroke itself: a finger on a stroke that shows none. */
  bodyOnly?: boolean
}

/** A stroke as it is drawn, as far as its handles go: everything of a `ClipHit` but the pointer. */
export type ClipShape = Omit<ClipHit, 'offsetXPx' | 'offsetYPx' | 'reachPx' | 'bodyOnly'>

/** How a pointer takes hold of a stroke: what of a `ClipHit` is the pointer's own and not where it is. */
export type ClipHand = Pick<ClipHit, 'reachPx' | 'bodyOnly'>

/**
 * A finger's hand on a stroke. It has no hover to show it the handles, so it
 * takes hold of them only on the stroke that is selected and shows them, and
 * reaches further for them there; any other stroke it moves.
 */
export function fingerHand(selected: boolean): ClipHand {
  return selected ? { reachPx: FINGER_REACH_PX } : { bodyOnly: true }
}

/** Where a stroke's handles are, in px from its left edge. */
export interface ClipHandles {
  /** Where along the top edge each fade is grabbed. */
  fadeInX: number
  fadeOutX: number
  /** Width of the trim strip at each end. */
  edgePx: number
  /**
   * The level line and the middle of its grip, or null on a stroke of no
   * known height. `grip` is false where the grip would lie over a fade
   * handle or a trim strip: the line is drawn and nothing on it can be pressed.
   */
  level: { x: number; y: number; grip: boolean } | null
}

/**
 * Where 0 dB is on a stroke's level line, in px from its top. Under the band
 * the fade handles live in, so the grip is clear of them on a stroke of any
 * length; on a tall stroke under the name along its top as well. A stroke one
 * row tall has nothing under that band, so its line starts near the top.
 */
function levelZeroY(heightPx: number): number {
  if (heightPx >= 3 * ROW_PX) return ROW_PX + 2
  if (heightPx >= 2 * ROW_PX) return FADE_HANDLE_PX + LEVEL_GRAB_PX + 1
  return LEVEL_PAD_PX + 2
}

/**
 * Where a stroke's level line is drawn, in px from its top: lower is quieter,
 * and the quietest level is `LEVEL_PAD_PX` above the bottom edge.
 */
export function levelLineY(heightPx: number, gainDb: number): number {
  const bottom = heightPx - LEVEL_PAD_PX
  const zero = levelZeroY(heightPx)
  const y = zero + (gainDb * (bottom - zero)) / STROKE_GAIN_MIN_DB
  return Math.min(bottom, Math.max(LEVEL_PAD_PX, y))
}

/**
 * The one place that says where a stroke's handles are: a press is tested
 * against these numbers and the handles are drawn at them. A fade shorter
 * than the rounded end is grabbed where the end meets the top edge, so one
 * dragged to zero can still be picked up. A narrow clip shrinks its trim
 * strips so there is always an interior to grab. The level grip stands beside
 * the stroke's name, past a fade handle that stands there already, or in the
 * middle of a stroke whose name it does not touch. It never lies on the name,
 * and gives way to the fade handles and the trim strips: where it has no place
 * of its own it is not there.
 */
export function clipHandles(
  shape: Pick<
    ClipShape,
    'widthPx' | 'fadeInPx' | 'fadeOutPx' | 'capPx' | 'heightPx' | 'gainDb' | 'nameEndPx' | 'nameTopPx' | 'nameBottomPx'
  >,
): ClipHandles {
  const { fadeInX, fadeOutX, edgePx } = clipEnds(shape)
  if (shape.heightPx === undefined) return { fadeInX, fadeOutX, edgePx, level: null }

  const { y, free, overFade } = levelRoom(shape, shape.heightPx)
  const middle = shape.widthPx / 2
  const { nameEndPx, nameTopPx = -Infinity, nameBottomPx = Infinity } = shape
  const places: number[] = []
  if (nameEndPx !== undefined) {
    const beside = nameEndPx + LEVEL_NAME_GAP_PX + LEVEL_GRIP_HALF_PX
    // A fade handle that stands there is passed.
    places.push(beside, ...[fadeInX, fadeOutX].filter((x) => overFade(beside, x)).map((x) => x + PAST_FADE_PX))
  }
  if (nameEndPx === undefined || y + LEVEL_GRIP_RISE_PX <= nameTopPx || y - LEVEL_GRIP_RISE_PX >= nameBottomPx) places.push(middle)
  const x = places.find(free)
  return { fadeInX, fadeOutX, edgePx, level: { x: x ?? middle, y, grip: x !== undefined } }
}

/** How far a level grip keeps from a fade handle in its band, middle to middle. */
const PAST_FADE_PX = LEVEL_GRIP_HALF_PX + FADE_HANDLE_PX + 1

/** Where a stroke's fades are grabbed, and how wide its trim strips are. */
function clipEnds(shape: Pick<ClipShape, 'widthPx' | 'fadeInPx' | 'fadeOutPx' | 'capPx'>) {
  const cap = Math.min(shape.capPx ?? 0, shape.widthPx / 2)
  return {
    cap,
    fadeInX: Math.max(shape.fadeInPx, cap),
    fadeOutX: shape.widthPx - Math.max(shape.fadeOutPx, cap),
    edgePx: Math.min(EDGE_ZONE_PX, shape.widthPx / 3),
  }
}

/** The height of a stroke's level line, how far in its rounded end is there, and whether a grip has a place on it at `x`, whatever the name. */
function levelRoom(shape: Pick<ClipShape, 'widthPx' | 'fadeInPx' | 'fadeOutPx' | 'capPx' | 'gainDb'>, heightPx: number) {
  const { cap, fadeInX, fadeOutX, edgePx } = clipEnds(shape)
  const y = levelLineY(heightPx, shape.gainDb ?? 0)
  const inFadeBand = y - LEVEL_GRAB_PX <= FADE_HANDLE_PX
  const overFade = (x: number, fadeX: number) => inFadeBand && Math.abs(x - fadeX) <= LEVEL_GRIP_HALF_PX + FADE_HANDLE_PX
  // The end is a half circle: at the grip's far edge it is as far in as this.
  const fromMiddle = Math.min(cap, Math.abs(y - heightPx / 2) + LEVEL_GRIP_RISE_PX)
  const ends = Math.max(edgePx, cap - Math.sqrt(cap * cap - fromMiddle * fromMiddle))
  const free = (x: number) =>
    x - LEVEL_GRIP_HALF_PX > ends && x + LEVEL_GRIP_HALF_PX < shape.widthPx - ends && !overFade(x, fadeInX) && !overFade(x, fadeOutX)
  return { y, ends, free, overFade, fadeOutX }
}

/**
 * How much of a picked stroke's right end its name leaves to the level grip,
 * in px: 0 where the grip has a place under the name. `null` where the two
 * have no room beside each other: such a stroke shows its grip, and the row
 * of tools has its name.
 */
export function gripRoomPx(shape: Omit<ClipShape, 'trimmable'>): number | null {
  const { widthPx, heightPx } = shape
  if (heightPx === undefined) return 0
  const { y, ends, free, fadeOutX } = levelRoom(shape, heightPx)
  // A tall stroke has its name in the top row, a few px lower where it is not much longer than it is tall (`look/tools.css`).
  const nameBottom = heightPx < 3 * ROW_PX ? heightPx : widthPx < (heightPx * 9) / 4 ? 24 : 17
  if (y - LEVEL_GRIP_RISE_PX >= nameBottom) return 0
  const last = widthPx - ends - LEVEL_GRIP_HALF_PX - 1
  const x = [last, fadeOutX - PAST_FADE_PX].find(free)
  if (x === undefined) return 0
  const nameEnd = x - LEVEL_GRIP_HALF_PX - LEVEL_NAME_GAP_PX
  if (nameEnd >= LEAST_NAME_PX) return widthPx - nameEnd
  // With no name the grip stands in the middle: a stroke that has no place there keeps its name.
  return free(widthPx / 2) ? null : 0
}

/** Where the name a stroke shows is: where it ends, from the stroke's left edge, and its rows, from the stroke's top. */
export interface NamePlace {
  endPx: number
  topPx: number
  bottomPx: number
}

/** Where a stroke has its name; undefined when it shows none. */
export function strokeNamePlace(stroke: Element): NamePlace | undefined {
  // The kit's own element for the name and the readouts after it.
  const name = stroke.querySelector('.lm-stroke__tag')
  if (!name) return undefined
  const box = name.getBoundingClientRect()
  const from = stroke.getBoundingClientRect()
  return { endPx: box.right - from.left, topPx: box.top - from.top, bottomPx: box.bottom - from.top }
}

/**
 * The shape of a stroke `widthPx` by `heightPx` on a field of `secondsPerPixel`.
 * `fades` are the ones the stroke draws, crossfades included, so a handle an
 * overlap moved inward is still where the press lands. `name` is where the
 * name it shows is (`strokeNamePlace`), left out for a stroke with none.
 */
export function clipShape(
  clip: SampleRegion,
  fades: ClipFades,
  widthPx: number,
  heightPx: number,
  secondsPerPixel: number,
  name?: NamePlace,
): ClipShape {
  return {
    widthPx,
    fadeInPx: secondsPerPixel > 0 ? fades.fadeInSec / secondsPerPixel : 0,
    fadeOutPx: secondsPerPixel > 0 ? fades.fadeOutSec / secondsPerPixel : 0,
    trimmable: isClipTrimmable(clip),
    capPx: heightPx / 2,
    heightPx,
    gainDb: clip.gainDb,
    ...(name && { nameEndPx: name.endPx, nameTopPx: name.topPx, nameBottomPx: name.bottomPx }),
  }
}

/**
 * The two fade handles in the order a press at `x` tries them: the nearer one
 * first. Fades that meet have their handles within reach of one press, and a
 * stroke shorter than its two rounded ends has both on one spot: there the
 * press takes the one on its own side, the fade out to the right of the spot.
 * Tried in a fixed order, the fade in would take every press the two share.
 */
function fadeHandlesFrom(x: number, handles: ClipHandles): (readonly ['fade-in' | 'fade-out', number])[] {
  const fadeIn = ['fade-in', handles.fadeInX] as const
  const fadeOut = ['fade-out', handles.fadeOutX] as const
  const toIn = Math.abs(x - handles.fadeInX)
  const toOut = Math.abs(x - handles.fadeOutX)
  return toOut < toIn || (toOut === toIn && x > handles.fadeInX) ? [fadeOut, fadeIn] : [fadeIn, fadeOut]
}

/**
 * Which part of a clip a press landed on. Fade handles sit in the top band and
 * win over the trim strip they overlap; of two within reach the nearer is
 * taken (`fadeHandlesFrom`). The level grip never overlaps either
 * (`clipHandles`), and everything around it still moves the stroke.
 */
export function resolveClipDragTarget(hit: ClipHit): ClipDragTarget {
  if (!hit.trimmable || hit.bodyOnly) return 'move'

  const handles = clipHandles(hit)
  if ((hit.reachPx ?? 0) > 0) return reachedDragTarget(hit, handles, hit.reachPx ?? 0)
  if (hit.offsetYPx <= FADE_HANDLE_PX) {
    for (const [target, x] of fadeHandlesFrom(hit.offsetXPx, handles)) {
      if (Math.abs(hit.offsetXPx - x) <= FADE_HANDLE_PX) return target
    }
  }

  if (
    handles.level?.grip &&
    Math.abs(hit.offsetXPx - handles.level.x) <= LEVEL_GRIP_HALF_PX &&
    Math.abs(hit.offsetYPx - handles.level.y) <= LEVEL_GRAB_PX
  ) {
    return 'gain'
  }

  if (hit.offsetXPx <= handles.edgePx) return 'trim-start'
  if (hit.offsetXPx >= hit.widthPx - handles.edgePx) return 'trim-end'
  return 'move'
}

/**
 * The same for a finger, which reaches `reachPx` further for every handle.
 * Reached for like that the handles lie over each other, so the nearest one
 * to the press is the one taken; the trim strips are wider by as much, and a
 * third of the stroke is still left to move it by.
 */
function reachedDragTarget(hit: ClipHit, handles: ClipHandles, reachPx: number): ClipDragTarget {
  const near: { target: ClipDragTarget; distance: number }[] = []
  const fade = FADE_HANDLE_PX + reachPx
  if (hit.offsetYPx <= fade) {
    // A fade is taken hold of on the top edge. (Of two as near, the first of these is the one taken.)
    for (const [target, x] of fadeHandlesFrom(hit.offsetXPx, handles)) {
      if (Math.abs(hit.offsetXPx - x) > fade) continue
      near.push({ target, distance: Math.hypot(hit.offsetXPx - x, hit.offsetYPx) })
    }
  }
  if (
    handles.level?.grip &&
    Math.abs(hit.offsetXPx - handles.level.x) <= LEVEL_GRIP_HALF_PX + reachPx &&
    Math.abs(hit.offsetYPx - handles.level.y) <= LEVEL_GRAB_PX + reachPx
  ) {
    near.push({
      target: 'gain',
      distance: Math.hypot(hit.offsetXPx - handles.level.x, hit.offsetYPx - handles.level.y),
    })
  }
  if (near.length > 0) return near.reduce((best, next) => (next.distance < best.distance ? next : best)).target

  const edgePx = Math.min(handles.edgePx + reachPx, hit.widthPx / 3)
  if (hit.offsetXPx <= edgePx) return 'trim-start'
  if (hit.offsetXPx >= hit.widthPx - edgePx) return 'trim-end'
  return 'move'
}

export function secondsPerPixel(widthPx: number, loopLengthSec: number = LOOP_LENGTH_SEC): number {
  if (widthPx <= 0) return 0
  return loopLengthSec / widthPx
}

export interface ClipDragOptions {
  /** Rows the pointer moved; only a move follows it. */
  deltaRows?: number
  /** Px the pointer moved down; only the level grip follows it. */
  deltaYPx?: number
  /** Rows of the field, so a move stays inside it: the whole room unless told otherwise. */
  fieldRows?: number
  /** Grid the dragged edge lands on, in seconds; 0 leaves it free. */
  snapStepSec?: number
}

/**
 * Applies a drag of `deltaSec` from where the clip stood when the press
 * landed. A move and the trims land the edge they carry on the snap grid;
 * fades stay free. The level grip follows the pointer up and down only.
 */
export function applyClipDrag(
  origin: SampleRegion,
  target: ClipDragTarget,
  deltaSec: number,
  loopLengthSec: number = LOOP_LENGTH_SEC,
  { deltaRows = 0, deltaYPx = 0, fieldRows = ROOM_ROWS, snapStepSec = 0 }: ClipDragOptions = {},
): SampleRegion {
  const snappedDelta = (edgeSec: number) => snapSec(edgeSec + deltaSec, snapStepSec) - edgeSec
  switch (target) {
    case 'move':
      return moveClipRows(
        moveClip(origin, snappedDelta(origin.startSec), loopLengthSec),
        deltaRows,
        fieldRows,
      )
    case 'trim-start':
      return trimClipStart(origin, snappedDelta(origin.startSec))
    case 'trim-end':
      return trimClipEnd(origin, snappedDelta(clipEndSec(origin)), loopLengthSec)
    case 'fade-in':
      return setFadeIn(origin, origin.fadeInSec + deltaSec)
    case 'fade-out':
      return setFadeOut(origin, origin.fadeOutSec - deltaSec)
    case 'gain':
      return setClipGain(origin, origin.gainDb - deltaYPx * LEVEL_DB_PER_PX)
    default: {
      const _exhaustive: never = target
      return _exhaustive
    }
  }
}

/**
 * The grid step of a drag on a stroke. A move reads the usual keys for it:
 * the one that carries a copy does not also let go of the grid. Every other
 * part is dragged as anything else on the field is.
 */
export function clipDragSnapSec(
  target: ClipDragTarget,
  event: { altKey: boolean; metaKey?: boolean; ctrlKey?: boolean },
  isMac?: boolean,
): number {
  if (target !== 'move') return dragSnapSec(event)
  return dragMovesFree(event, isMac) ? 0 : gridSec()
}

/**
 * Whether a drag carries a copy: only a move does, with the copy key held,
 * and only once it has gone somewhere. A copy laid exactly over the stroke it
 * was taken from would be a second stroke nobody can see.
 */
export function carriesCopy(
  target: ClipDragTarget,
  origin: SampleRegion,
  moved: SampleRegion,
  event: { altKey: boolean; metaKey?: boolean; ctrlKey?: boolean },
  isMac?: boolean,
): boolean {
  if (target !== 'move' || !dragCopies(event, isMac)) return false
  return moved.startSec !== origin.startSec || moved.row !== origin.row
}

/**
 * The stroke a drag starts from at each move: `now`, the stroke as it is on
 * the field, with the part the drag has hold of as it stood at the press
 * (`origin`). The rest of a stroke can change while it is held (its sound is
 * decoded and it takes the sound's length, a key mutes it), and none of that
 * is the drag's to put back. A trim of the start sets where the stroke enters
 * its sound, which means nothing without the way round it plays, so the two
 * are held together.
 */
export function heldStroke(now: SampleRegion, origin: SampleRegion, target: ClipDragTarget): SampleRegion {
  const { startSec, durationSec, offsetSec, reversed, fadeInSec, fadeOutSec, row, gainDb } = origin
  // How far into its first repeat it began, where it did (`phaseSec`).
  const phase = origin.phaseSec === undefined ? {} : { phaseSec: origin.phaseSec }
  switch (target) {
    case 'move':
      return { ...now, startSec, row }
    case 'trim-start':
      return { ...fromTheTop(now), startSec, durationSec, offsetSec, ...phase, reversed, fadeInSec, fadeOutSec }
    case 'trim-end':
      // A stroke that began partway into a repeat and was dragged shorter than the rest of it enters its
      // sound at another offset (`settledPhase`): where it began at the press comes back with its length,
      // and the way round with it, as for a trim of the start.
      return origin.phaseSec === undefined
        ? { ...now, durationSec, fadeInSec, fadeOutSec }
        : { ...now, durationSec, offsetSec, ...phase, reversed, fadeInSec, fadeOutSec }
    case 'fade-in':
      return { ...now, fadeInSec }
    case 'fade-out':
      return { ...now, fadeOutSec }
    case 'gain':
      return { ...now, gainDb }
    default: {
      const _exhaustive: never = target
      return _exhaustive
    }
  }
}

interface ClipDragSession {
  pointerId: number
  /** The stroke the press landed on, which holds the pointer. */
  element: HTMLElement
  target: ClipDragTarget
  origin: SampleRegion
  originClientX: number
  originClientY: number
  /** Where the field was on the screen when the press landed, and how it was drawn then. */
  laneLeft: number
  laneTop: number
  secondsPerPixel: number
  /** How tall a row of the field was drawn when the press landed. */
  rowPx: number
  /** Where the drag last put the stroke, or the copy it carries. */
  last: SampleRegion
  /** The copy this drag carries, once it has carried one: the same stroke for as long as the press is held. */
  copyId: string | null
  /** The copy is on the field now, and the stroke itself back where it stood. */
  copied: boolean
}

interface UseClipDragOptions {
  laneRef: RefObject<HTMLDivElement | null>
  loopLengthSec?: number
  /**
   * The stroke with this id as it is on the field now, if it is there. A
   * stroke can change while it is held, and the drag writes all of it back at
   * every move: asked here, it writes back what it finds and only sets its
   * own part (`heldStroke`). Left out, the stroke is taken as it was pressed.
   */
  strokeNow?: (id: string) => SampleRegion | undefined
  onClipChange: (clip: SampleRegion) => void
  /**
   * A move with the copy key held: the stroke is back where it stood, and
   * this copy of it is what the drag carries from here. Left out, no drag
   * carries a copy.
   */
  onClipCopy?: (copy: SampleRegion, of: SampleRegion) => void
  /** The copy key was let go, or the drag called off: the copy goes, and the drag carries the stroke itself again. */
  onClipCopyDrop?: (copyId: string, of: SampleRegion) => void
  /** A press on a stroke starts one edit, and letting go ends it. */
  onGestureStart?: () => void
  onGestureEnd?: () => void
}

/**
 * Pointer-captured stroke editing. Every move re-applies the total drag to the
 * stroke as it stood at press time, so a clamped edge does not drift; what the
 * drag has no hold of is the stroke's as it is now (`heldStroke`). `laneRef`
 * is the paint field: its width is the loop and its height the rows.
 *
 * A move with the copy key held carries a copy and leaves the stroke where it
 * stood. The key is read at every move and once more on letting
 * go, so it can be pressed or let go mid-drag: what is held at the end decides.
 */
export function useClipDrag({
  laneRef,
  loopLengthSec = LOOP_LENGTH_SEC,
  strokeNow,
  onClipChange,
  onClipCopy,
  onClipCopyDrop,
  onGestureStart,
  onGestureEnd,
}: UseClipDragOptions) {
  const sessionRef = useRef<ClipDragSession | null>(null)
  const draggedRef = useRef(false)
  const [dragTarget, setDragTarget] = useState<ClipDragTarget | null>(null)
  // The stroke a copy is being carried from, by id, while one is.
  const [copyOf, setCopyOf] = useState<string | null>(null)

  /** The stroke in hand as it is now, with the part the drag has hold of as `from` has it. */
  const inHand = useCallback(
    (session: ClipDragSession, from: SampleRegion): SampleRegion => {
      const now = strokeNow?.(session.origin.id)
      return now ? heldStroke(now, from, session.target) : from
    },
    [strokeNow],
  )

  /** Puts what the drag has made of the stroke on the field: the stroke moved, or a copy of it there and the stroke back in its place. */
  const place = useCallback(
    (session: ClipDragSession, next: SampleRegion, copying: boolean) => {
      session.last = next
      if (!copying || !onClipCopy) {
        if (session.copied && session.copyId) {
          session.copied = false
          setCopyOf(null)
          onClipCopyDrop?.(session.copyId, session.origin)
        }
        onClipChange(next)
        return
      }
      session.copyId ??= createRegionId()
      const copyId = session.copyId
      if (session.copied) {
        // The copy is a stroke of its own by now: it goes where the drag takes it, as it is.
        const copy = strokeNow?.(copyId)
        onClipChange(copy ? heldStroke(copy, next, session.target) : { ...next, id: copyId })
        return
      }
      session.copied = true
      setCopyOf(session.origin.id)
      // The stroke goes back first, so the copy is laid beside it and never over a stroke half moved.
      onClipChange(inHand(session, session.origin))
      onClipCopy({ ...next, id: copyId }, session.origin)
    },
    [inHand, onClipChange, onClipCopy, onClipCopyDrop, strokeNow],
  )

  const onPointerDown = useCallback(
    (event: ReactPointerEvent<HTMLElement>, clip: SampleRegion, fades: ClipFades, hand: ClipHand = {}) => {
      const lane = laneRef.current?.getBoundingClientRect()
      const laneWidth = lane?.width ?? 0
      const bounds = event.currentTarget.getBoundingClientRect()
      if (laneWidth <= 0 || bounds.width <= 0) return

      const perPixel = secondsPerPixel(laneWidth, loopLengthSec)
      const target = resolveClipDragTarget({
        offsetXPx: event.clientX - bounds.left,
        offsetYPx: event.clientY - bounds.top,
        ...hand,
        ...clipShape(
          clip,
          fades,
          bounds.width,
          bounds.height,
          perPixel,
          strokeNamePlace(event.currentTarget),
        ),
      })

      try {
        event.currentTarget.setPointerCapture(event.pointerId)
      } catch {
        // No capture available for this pointer; the drag still tracks moves
        // over the clip itself.
      }
      event.preventDefault()
      sessionRef.current = {
        pointerId: event.pointerId,
        element: event.currentTarget,
        target,
        origin: clip,
        originClientX: event.clientX,
        originClientY: event.clientY,
        laneLeft: lane?.left ?? 0,
        laneTop: lane?.top ?? 0,
        secondsPerPixel: perPixel,
        // The field is the whole room, so its height is every row's.
        rowPx: (lane?.height ?? 0) > 0 ? (lane?.height ?? 0) / ROOM_ROWS : ROW_PX,
        last: clip,
        copyId: null,
        copied: false,
      }
      draggedRef.current = false
      setDragTarget(target)
      onGestureStart?.()
    },
    [laneRef, loopLengthSec, onGestureStart],
  )

  const onPointerMove = useCallback(
    (event: ReactPointerEvent<HTMLElement>) => {
      const session = sessionRef.current
      if (!session || session.pointerId !== event.pointerId) return
      // The field can move under a stroke that is held: the wheel carries the
      // loop along, a zoom draws it at another scale. So the drag is measured
      // from where the place that was pressed is on the screen now, at the
      // scale the field has now. With the field where it was that is the
      // press itself, to the last bit.
      const lane = laneRef.current?.getBoundingClientRect()
      const perPixel = lane && lane.width > 0 ? secondsPerPixel(lane.width, loopLengthSec) : session.secondsPerPixel
      const pressedPx = session.originClientX - session.laneLeft
      const carriedXPx =
        lane && perPixel > 0
          ? lane.left - session.laneLeft + pressedPx * (session.secondsPerPixel / perPixel - 1)
          : 0
      const carriedYPx = lane ? lane.top - session.laneTop : 0
      const deltaSec = (event.clientX - session.originClientX - carriedXPx) * perPixel
      const deltaYPx = event.clientY - session.originClientY - carriedYPx
      const deltaRows = Math.round(deltaYPx / session.rowPx)
      if (deltaSec !== 0 || deltaRows !== 0 || (session.target === 'gain' && deltaYPx !== 0)) {
        draggedRef.current = true
      }
      const held = inHand(session, session.origin)
      const next = applyClipDrag(held, session.target, deltaSec, loopLengthSec, {
        deltaRows,
        deltaYPx,
        // The key that lets go of the grid, for the length of the press.
        snapStepSec: clipDragSnapSec(session.target, event),
      })
      // A stroke off the grid goes onto it though the pointer went nowhere along the loop: that is the drag's
      // doing too, and a drag called off puts it back.
      if (next !== held) draggedRef.current = true
      place(session, next, carriesCopy(session.target, session.origin, next, event))
    },
    [inHand, laneRef, loopLengthSec, place],
  )

  const onPointerUp = useCallback(
    (event: ReactPointerEvent<HTMLElement>) => {
      const session = sessionRef.current
      if (!session || session.pointerId !== event.pointerId) return
      if (event.currentTarget.hasPointerCapture(event.pointerId)) {
        event.currentTarget.releasePointerCapture(event.pointerId)
      }
      // The copy key as it is held on letting go decides, where the last move left the stroke.
      if (draggedRef.current) {
        const copying = carriesCopy(session.target, session.origin, session.last, event)
        if (copying !== session.copied) place(session, inHand(session, session.last), copying)
      }
      sessionRef.current = null
      setDragTarget(null)
      setCopyOf(null)
      onGestureEnd?.()
    },
    [inHand, onGestureEnd, place],
  )

  /** What part of a stroke the pointer is over, by the same test a press there would take. */
  const targetAt = useCallback(
    (
      event: ReactPointerEvent<HTMLElement> | ReactMouseEvent<HTMLElement>,
      clip: SampleRegion,
      fades: ClipFades,
      hand: ClipHand = {},
    ): ClipDragTarget | null => {
      const laneWidth = laneRef.current?.getBoundingClientRect().width ?? 0
      const bounds = event.currentTarget.getBoundingClientRect()
      if (laneWidth <= 0 || bounds.width <= 0) return null
      const perPixel = secondsPerPixel(laneWidth, loopLengthSec)
      return resolveClipDragTarget({
        offsetXPx: event.clientX - bounds.left,
        offsetYPx: event.clientY - bounds.top,
        ...hand,
        ...clipShape(
          clip,
          fades,
          bounds.width,
          bounds.height,
          perPixel,
          strokeNamePlace(event.currentTarget),
        ),
      })
    },
    [laneRef, loopLengthSec],
  )

  /** True while a press on a stroke is held. */
  const isDragging = useCallback(() => sessionRef.current !== null, [])

  /** The pointer that holds a stroke, or null while none does. */
  const pointerId = useCallback(() => sessionRef.current?.pointerId ?? null, [])

  /** The stroke a press holds, by id, or null while none does. */
  const strokeId = useCallback(() => sessionRef.current?.origin.id ?? null, [])

  /**
   * Lets go of the stroke as if it had never been taken hold of: it goes back
   * to where it stood, and the edit ends with nothing changed. For a hand that
   * turns out to have been a palm.
   */
  const cancel = useCallback(() => {
    const session = sessionRef.current
    if (!session) return
    sessionRef.current = null
    try {
      session.element.releasePointerCapture(session.pointerId)
    } catch {
      // It was not held, or the pointer is gone already.
    }
    // A copy it carried goes with it.
    if (session.copied && session.copyId) onClipCopyDrop?.(session.copyId, session.origin)
    if (draggedRef.current) onClipChange(inHand(session, session.origin))
    draggedRef.current = false
    setDragTarget(null)
    setCopyOf(null)
    onGestureEnd?.()
  }, [inHand, onClipChange, onClipCopyDrop, onGestureEnd])

  /** True while a drag is in flight or just ended, so the surface skips its seek click. */
  const consumeDragClick = useCallback(() => {
    if (!draggedRef.current) return false
    draggedRef.current = false
    return true
  }, [])

  return {
    dragTarget,
    copyOf,
    targetAt,
    isDragging,
    pointerId,
    strokeId,
    cancel,
    onPointerDown,
    onPointerMove,
    onPointerUp,
    consumeDragClick,
  }
}
