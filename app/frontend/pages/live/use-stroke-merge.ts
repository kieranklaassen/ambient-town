// Merge, as the page makes it: the selected strokes rendered to one take, and
// one stroke of that take put where they were (`stroke-merge.ts` has what a
// merge is, `audio/merge-render.ts` the render).
//
// The render is a wait, and the piece does not stand still for it. A merge is
// made of what was rendered: where merging the strokes would come to something
// else by the time the render is back (one of them changed or gone after an
// undo, another hand or a pass of age; a line drawn on their sound; their
// channel merged or split; the depth of the field turned), or another piece
// has taken the field, nothing is written and the merge says so. No take is
// made for a merge that is not written. A merge that lands while something is
// in hand is still an undo step of its own.

import { useCallback, useRef, useState, type RefObject } from 'react'

import type { LoadedSample, PlanarAudio } from '@kieranklaassen/live-mix'

import type { LiveEngine } from '@/audio/live-engine'
import { renderMerge } from '@/audio/merge-render'
import type { TakeSummary } from '@/audio/take-store'
import { nextTakeSampleId, takeNumber, takeUrl } from '@/audio/takes'
import { LOOP_LENGTH_SEC } from '@/audio/tempo'

import type { Arrangement } from './arrangement'
import { hostsPlugin } from './channel-merge'
import { strokeAudioId } from './stroke-chords'
import { MERGED_LABEL, joinOps, mergeNote, mergedField, planMerge, type MergeOutcome, type MergePlan } from './stroke-merge'
import type { SampleRegion } from './timeline-model'

export const MERGE_NO_AUDIO = 'Audio has not started yet: click anywhere on the page once, then try again.'
export const MERGE_BUSY = 'A merge is under way. Try again when it is done.'
export const MERGE_MOVED = 'The strokes changed while they were being merged, so nothing was merged. Merge them again.'

/** What a merge came to. */
export type StrokeMergeOutcome =
  | {
      merged: true
      /** The stroke that stands where the merged ones were. */
      stroke: SampleRegion
      /** How many strokes went into it, and how many of the selection were left: the muted ones. */
      parts: number
      left: number
      /** What of the parts is in the audio and what is still on the field and the mixer (`MergePlan`). */
      place: MergePlan['place']
      channel: MergePlan['channel']
      /** Rows behind the front it sits where the front was taken (`MergedField.back`); 0 where it sounds as its parts did. */
      back: number
      /** No line was open for it: it lies over another stroke and cross-fades with it. */
      over: boolean
      /** What was done, in a sentence. */
      note: string
    }
  | { merged: false; reason: string }

interface UseStrokeMergeOptions {
  engineRef: RefObject<LiveEngine | null>
  arrangement: Arrangement
  /** Every take's sample id, so the merged take gets a number that is free (`use-takes.ts`). */
  takeIds: RefObject<Set<number>>
  /** Waits until the takes kept in this browser are listed. */
  takesReady: () => Promise<void>
  ensureSound: (sampleId: number, name: string, url: string) => void
  /** A take was made: the page lists it, keeps it, and shows its waveform. */
  onTake: (summary: TakeSummary, audio: PlanarAudio, loaded: LoadedSample) => void
  /** The render; a test stands in for it. */
  render?: typeof renderMerge
}

/** A merge as it was worked out, told apart from another: every stroke of it, and all that was decided of it. */
function stamp(plan: MergeOutcome): string {
  return JSON.stringify(plan, (_key, value: unknown) => (value instanceof Map ? [...value] : value))
}

export function useStrokeMerge(options: UseStrokeMergeOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const [merging, setMerging] = useState(false)
  // Set as a merge begins, before anything is waited for: two asks in one tick would both find the state false.
  const busyRef = useRef(false)

  /**
   * Merges the strokes with these ids into one, as one undo step. The ids
   * are a selection: fewer than two that sound, and nothing is merged.
   */
  const merge = useCallback(async (ids: readonly string[]): Promise<StrokeMergeOutcome> => {
    const refuse = (reason: string): StrokeMergeOutcome => ({ merged: false, reason })
    const { engineRef, arrangement, takeIds, takesReady, ensureSound, onTake, render = renderMerge } = optionsRef.current
    const engine = engineRef.current
    if (!engine) return refuse(MERGE_NO_AUDIO)
    if (busyRef.current) return refuse(MERGE_BUSY)
    const wanted = new Set(ids)
    /** What merging them comes to, from the piece as it stands. */
    const planned = () =>
      planMerge({
        selected: arrangement.strokes.filter((stroke) => wanted.has(stroke.id)),
        strokes: arrangement.strokes,
        score: arrangement.score,
        depth: arrangement.snapshot.depth,
        // The audio it plays on the first pass; a variant that has none yet plays the sound as it is listed.
        channelsOf: (stroke) =>
          (engine.sample(strokeAudioId(stroke)) ?? engine.sample(stroke.sampleId))?.buffer.numberOfChannels ?? null,
      })
    const plan = planned()
    if (!plan.ok) return refuse(plan.why)

    busyRef.current = true
    setMerging(true)
    const { piece } = arrangement
    const rendered = stamp(plan)
    /**
     * The piece is the one that was rendered, and merging the strokes still comes to what was rendered: the
     * strokes as they were, the fades other strokes had from them, the lines of their sounds, the channels
     * they play through and the depth of the field. Whatever else changed meanwhile is no matter to it.
     */
    const stands = () => arrangement.piece === piece && stamp(planned()) === rendered
    try {
      const audio = await render(engine, {
        sounds: plan.sounds,
        through: plan.through,
        spanSec: plan.spanSec,
        tail: plan.tail,
        mono: plan.mono,
      })
      await takesReady()
      // What a hosted plug-in holds besides its knobs is read in before its chain changes strip (`afterPluginState`).
      if (plan.join !== null && hostsPlugin(arrangement.score, plan.join)) {
        await engine.capturePluginState().catch(() => undefined)
      }
      if (!stands()) return refuse(MERGE_MOVED)

      const sampleId = nextTakeSampleId(takeIds.current)
      takeIds.current.add(sampleId)
      const name = `${MERGED_LABEL} ${takeNumber(sampleId) ?? ''}`.trim()
      const url = takeUrl(sampleId)
      const loaded = await engine.adoptSample(sampleId, audio).catch((failure: unknown) => {
        // Nothing was made of it: its number goes back, as a kept take's does.
        takeIds.current.delete(sampleId)
        throw failure
      })
      if (!stands()) {
        takeIds.current.delete(sampleId)
        engine.forgetSample(sampleId)
        return refuse(MERGE_MOVED)
      }
      onTake(
        {
          id: sampleId,
          name,
          durationSec: loaded.durationSec,
          channelCount: audio.channels.length,
          sampleRate: audio.sampleRate,
          createdAt: Date.now(),
        },
        audio,
        loaded,
      )
      ensureSound(sampleId, name, url)
      const field = mergedField(
        plan,
        { sampleId, name, url, durationSec: loaded.durationSec },
        arrangement.strokes,
        LOOP_LENGTH_SEC,
      )
      // One step, and a step of its own: the parts go, the merged stroke stands, and the take joins the channel
      // they shared. Whatever is in hand (a drag of another stroke while this rendered) goes on after it.
      arrangement.commitApart(field.strokes, 'Merge strokes', joinOps(arrangement.score, plan, sampleId))
      return {
        merged: true,
        stroke: field.stroke,
        parts: plan.parts.length,
        left: plan.left.length,
        place: plan.place,
        channel: plan.channel,
        back: field.back,
        over: field.over,
        note: mergeNote(plan, name, field),
      }
    } catch (failure) {
      return refuse(failure instanceof Error ? failure.message : String(failure))
    } finally {
      busyRef.current = false
      setMerging(false)
    }
  }, [])

  return { merge, merging }
}
