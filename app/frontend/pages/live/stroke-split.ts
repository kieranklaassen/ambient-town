// Split: strokes cut at a place on the timeline, as Split (Mod+E) cuts a clip
// in Ableton Live. The key cuts at the playhead; Split here, in a stroke's
// menu, cuts where the pointer asked for the menu; the agent names a second
// (`split_strokes`). Nothing is taken off a stroke: the pieces lie end to end
// and each plays the part of the sound it had (`splitClip`). What it is for
// comes after: a piece can be moved, deleted, muted, reversed, faded or
// levelled by itself. What of a cut is heard by itself is in `docs/split.md`,
// and where it is more than the join the line that passes says so
// (`splitAsides`).
//
// Which strokes a cut is about goes by what is selected, as Mute and Delete
// do. With strokes selected it is those of them the place lies on, and the
// others are left alone. With none selected it is every stroke the place lies
// on, whatever its sound and its row: the playhead crosses the whole field.
//
// After a cut the part after it is what is selected, where the stroke was:
// the next cut further on finds its stroke selected, so a sound can be cut up
// as it plays, and Delete takes off what was cut away. A stroke that was not
// selected is not selected for having been cut: the arrows then still move
// the playhead to the next place.
//
// Pure, so the page, the agent and the tests go by the same rules
// (`docs/split.md`).

import { TIME_BASE } from '@/audio/tempo'

import { selectAll, selectedIds, type StrokeSelection } from './stroke-selection'
import { MIN_CLIP_SEC, clipEndSec, effectiveFades, splitClip } from './timeline-clips'
import { snapSec, type SampleRegion } from './timeline-model'

/** One stroke that was cut: as it stood, and the pieces it is now, first to last. The first has its id. */
export interface SplitStroke {
  of: SampleRegion
  pieces: readonly SampleRegion[]
}

export interface SplitOutcome {
  /** The field with every stroke that was cut replaced by its pieces, where it stood in the order. */
  strokes: readonly SampleRegion[]
  /** The strokes that were cut. Empty when none was, and `strokes` is then the field as given. */
  cut: readonly SplitStroke[]
  /** Whether strokes that share a row fade into each other otherwise than they did (`crossfadesChange`). */
  recrossed: boolean
}

/** Fades this near each other in length are the same fade. */
const SAME_FADE_SEC = 1e-6

/**
 * Whether the cut changes how strokes that share a row fade into each other.
 * A cross-fade is not kept with a stroke: it is made from how two strokes on
 * a row overlap (`effectiveFades`), and the pieces of a stroke overlap its
 * neighbours otherwise than it did where the cut falls inside an overlap. A
 * cross-fade the cut is inside is then as long as the piece, and a stroke
 * that lay inside a longer one, with no cross-fade, fades into its pieces.
 */
export function crossfadesChange(before: readonly SampleRegion[], after: readonly SampleRegion[], cut: readonly SplitStroke[]): boolean {
  const was = effectiveFades(before)
  const now = effectiveFades(after)
  const same = (a: number | undefined, b: number | undefined) => a !== undefined && b !== undefined && Math.abs(a - b) < SAME_FADE_SEC
  const whole = new Set(cut.map(({ of }) => of.id))
  for (const stroke of before) {
    if (whole.has(stroke.id)) continue
    if (!same(was.get(stroke.id)?.fadeInSec, now.get(stroke.id)?.fadeInSec) || !same(was.get(stroke.id)?.fadeOutSec, now.get(stroke.id)?.fadeOutSec)) return true
  }
  for (const { of, pieces } of cut) {
    const first = pieces[0]
    const last = pieces[pieces.length - 1]
    const had = was.get(of.id)
    if (!had) continue
    // An end a cross-fade was on keeps it whole; any other end, and every new edge, has the piece's own fade and no more.
    const fadeIn = (piece: SampleRegion) => (piece === first && had.fadeInSec > of.fadeInSec ? had.fadeInSec : piece.fadeInSec)
    const fadeOut = (piece: SampleRegion) => (piece === last && had.fadeOutSec > of.fadeOutSec ? had.fadeOutSec : piece.fadeOutSec)
    for (const piece of pieces) {
      if (!same(now.get(piece.id)?.fadeInSec, fadeIn(piece)) || !same(now.get(piece.id)?.fadeOutSec, fadeOut(piece))) return true
    }
  }
  return false
}

/**
 * Cuts the strokes at `atSec`. `only` names the strokes the cut is about;
 * left out, or null, it is about every stroke on the field. A stroke the
 * place does not lie on stays as it is, and so does one the place only
 * touches at an end.
 */
export function splitStrokesAt(strokes: readonly SampleRegion[], atSec: number, only?: ReadonlySet<string> | null): SplitOutcome {
  const cut: SplitStroke[] = []
  const next = strokes.flatMap((stroke) => {
    if (only && !only.has(stroke.id)) return [stroke]
    const pieces = splitClip(stroke, atSec)
    if (pieces.length < 2) return [stroke]
    cut.push({ of: stroke, pieces })
    return pieces
  })
  if (cut.length === 0) return { strokes, cut, recrossed: false }
  return { strokes: next, cut, recrossed: crossfadesChange(strokes, next, cut) }
}

/**
 * The selection once strokes are cut: a selected stroke that was cut gives
 * its place to the part after the cut, and the others stay. The stroke picked
 * last is still the one picked last, as the piece that starts at the cut.
 */
export function selectionAfterSplit(selection: StrokeSelection, cut: readonly SplitStroke[]): StrokeSelection {
  const after = new Map(cut.map(({ of, pieces }) => [of.id, pieces.slice(1).map((piece) => piece.id)]))
  if (!selectedIds(selection).some((id) => after.has(id))) return selection
  // The piece at the cut comes last of its stroke's, so it is the one picked last where its stroke was.
  return selectAll(selectedIds(selection).flatMap((id) => [...(after.get(id) ?? [id])].reverse()))
}

/** Where a cut was asked for, as the line that passes says it. */
export type SplitPlace = 'the playhead' | 'that place'

/**
 * Why a stroke is not cut at `atSec`: the place is not on it (`away`), its
 * sound is not decoded yet (`loading`), or the place is so near one of its
 * ends that a piece would be shorter than the shortest stroke (`edge`).
 */
export function splitHeld(stroke: SampleRegion, atSec: number): 'away' | 'loading' | 'edge' {
  if (!(stroke.startSec < atSec && clipEndSec(stroke) > atSec)) return 'away'
  return stroke.sourceDurationSec == null ? 'loading' : 'edge'
}

/** The shortest piece a cut leaves, as it is said: "50 ms". */
export const SPLIT_SHORTEST = `${MIN_CLIP_SEC * 1000} ms`

/**
 * Why nothing was cut at `atSec`, in a sentence for the person: no stroke
 * lies there, the strokes selected do not, the place is at a stroke's very
 * end, or the stroke's sound is still loading. `only` is what was selected.
 */
export function splitRefusal(strokes: readonly SampleRegion[], atSec: number, only: ReadonlySet<string> | null, place: SplitPlace = 'the playhead'): string {
  const asked = only ? strokes.filter((stroke) => only.has(stroke.id)) : strokes
  const under = asked.filter((stroke) => splitHeld(stroke, atSec) !== 'away')
  const At = place === 'the playhead' ? 'The playhead' : 'That place'
  if (under.length === 0) {
    // The way there is said for the key, which goes by the playhead.
    const hint = place === 'the playhead' ? ' A click on the ruler over a stroke puts it there.' : ''
    return only ? `${At} is not on ${only.size === 1 ? 'the selected stroke' : 'a selected stroke'}.${hint}` : `No stroke lies under ${place}.${hint}`
  }
  const loading = under.find((stroke) => splitHeld(stroke, atSec) === 'loading')
  if (loading) return `"${loading.name}" is still loading: it can be split once its sound is there.`
  return `${At} is at the very end of ${under.length === 1 ? `"${under[0].name}"` : 'these strokes'}: a piece is ${SPLIT_SHORTEST} long at the least.`
}

/**
 * What of a cut changes the sound past the join itself, in sentences; empty
 * for nearly every cut. A fade is a stroke's own, from its end: one the cut
 * fell inside is as long as its piece now, and the rest of it is gone. A
 * cross-fade is made from how strokes on a row overlap, and is made again
 * for the pieces (`crossfadesChange`). And a stroke left to chance is drawn
 * by its id (`audio/passes.ts`), so its pieces are drawn each by itself.
 */
export function splitAsides({ cut, recrossed }: Pick<SplitOutcome, 'cut' | 'recrossed'>): string[] {
  const asides: string[] = []
  const fade = cut.some(({ of, pieces }) => pieces[0].durationSec < of.fadeInSec || pieces[pieces.length - 1].durationSec < of.fadeOutSec)
  if (fade) asides.push('A fade the cut fell inside ends at the cut now.')
  if (recrossed) asides.push('The pieces cross-fade with the strokes on their rows otherwise than the stroke did.')
  if (cut.some(({ of }) => of.chance < 1)) asides.push('Each piece is left to chance by itself.')
  return asides
}

/** What a cut did, in a sentence for the line that passes. */
export function splitNote(outcome: Pick<SplitOutcome, 'cut' | 'recrossed'>, place: SplitPlace = 'the playhead'): string {
  const { cut } = outcome
  const said = (): string => {
    if (cut.length !== 1) return `${cut.length} strokes are split at ${place}.`
    const { of, pieces } = cut[0]
    // Three of a stroke that repeats its sound and was cut inside a repeat (`splitClip`).
    return pieces.length > 2
      ? `"${of.name}" is split at ${place}, in ${pieces.length} pieces: the cut fell inside a repeat of its sound, and the rest of that repeat is a piece of its own.`
      : `"${of.name}" is split at ${place}.`
  }
  return [said(), ...splitAsides(outcome)].join(' ')
}

/** Where on the timeline a stroke's menu was asked for: what Split here goes by. */
export interface StrokeMenuPlace {
  /** The second of the timeline under the pointer. */
  sec: number
  /** The step of the grid a cut there lands on: 0 with the snap off, or let go of for the press that asked. */
  stepSec: number
}

/**
 * Where Split here cuts, given where the pointer was. In a piece read by
 * tempo the cut goes to the line of the grid nearest the pointer, as a trim
 * does, where that line is inside the stroke far enough to leave two pieces;
 * `gridStepSec` is the step to land on, 0 with the snap off or let go of. A
 * piece read by time draws no grid, and the cut is where the pointer was.
 */
export function splitPlaceSec(stroke: SampleRegion, pointerSec: number, gridStepSec: number): number {
  if (TIME_BASE !== 'bpm' || !(gridStepSec > 0)) return pointerSec
  const line = snapSec(pointerSec, gridStepSec)
  return line - stroke.startSec >= MIN_CLIP_SEC && clipEndSec(stroke) - line >= MIN_CLIP_SEC ? line : pointerSec
}
