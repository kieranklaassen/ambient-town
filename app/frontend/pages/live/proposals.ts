// Proposed strokes: what an agent suggests for the field before the person
// has said yes. A proposal is a whole stroke, as it would be painted, held
// beside the arrangement and not in it: it is drawn as a ghost, it does not
// sound, it is not saved and it is no undo step. Painting over a ghost keeps
// it, and it is then a stroke like any other, under the id the proposal had;
// the eraser drops it. Either answer is kept in a short list, so the agent
// that proposed can read what the person made of it.

import { keepsTime } from '@/audio/factory-sounds'
import { beatSecAt, roundBeat } from '@/audio/tempo'
import { TOUCH_SLACK_SEC, applySourceDuration, clipEndSec } from './timeline-clips'
import type { SampleRegion } from './timeline-model'

export interface Proposal {
  /** The id the stroke has once it is kept. */
  id: string
  /** The stroke as it would be painted. */
  stroke: SampleRegion
  /** Why, in the agent's words: one line the person reads on the ghost. */
  note: string | null
  /** Who proposed it, as the person knows them: "Claude Code". */
  by: string
  at: number
}

export type ProposalAnswer = 'kept' | 'dropped'

/** Who answered: the person on the field, or an agent's tool on their word. */
export type ProposalAnswerer = 'person' | 'agent'

export interface AnsweredProposal {
  id: string
  soundId: number
  name: string
  answer: ProposalAnswer
  by: ProposalAnswerer
  at: number
}

/** What the page draws from; a new object on every change. */
export interface ProposalsSnapshot {
  waiting: readonly Proposal[]
  /** The latest answers, oldest first. */
  answered: readonly AnsweredProposal[]
}

/** How many answers are remembered; an agent reads them soon after or not at all. */
export const ANSWERED_KEPT = 64
/** How many ghosts the field holds at once: past this it is a wall, not a suggestion. */
export const MAX_WAITING = 64

const EMPTY: ProposalsSnapshot = { waiting: [], answered: [] }

export class Proposals {
  private current: ProposalsSnapshot = EMPTY
  private readonly listeners = new Set<() => void>()

  get snapshot(): ProposalsSnapshot {
    return this.current
  }

  onChange(listener: () => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  /** How many more ghosts the field takes. */
  get room(): number {
    return MAX_WAITING - this.current.waiting.length
  }

  /** Puts strokes on the field as ghosts, in the order given: the last one draws on top. */
  propose(entries: readonly { stroke: SampleRegion; note: string | null }[], by: string): Proposal[] {
    const at = Date.now()
    const added = entries.map(({ stroke, note }): Proposal => ({ id: stroke.id, stroke, note, by, at }))
    if (added.length > 0) this.set({ ...this.current, waiting: [...this.current.waiting, ...added] })
    return added
  }

  /**
   * Takes proposals off the field with an answer and hands them back, in the
   * order they were proposed. Ids that are not waiting are passed over: a
   * ghost answered a moment ago is not answered twice.
   */
  answer(ids: Iterable<string>, answer: ProposalAnswer, by: ProposalAnswerer): Proposal[] {
    const named = new Set(ids)
    const taken = this.current.waiting.filter((proposal) => named.has(proposal.id))
    if (taken.length === 0) return []
    const at = Date.now()
    this.set({
      waiting: this.current.waiting.filter((proposal) => !named.has(proposal.id)),
      answered: [
        ...this.current.answered,
        ...taken.map(
          (proposal): AnsweredProposal => ({
            id: proposal.id,
            soundId: proposal.stroke.sampleId,
            name: proposal.stroke.name,
            answer,
            by,
            at,
          }),
        ),
      ].slice(-ANSWERED_KEPT),
    })
    return taken
  }

  /**
   * Keeps the ghosts among `ids` that are on a piece `loopSec` long
   * (`proposalOnField`), each as it was proposed. One that starts at the end
   * or past it is not answered: it waits for a longer piece or a drop.
   */
  keep(ids: Iterable<string>, by: ProposalAnswerer, loopSec: number): Proposal[] {
    const named = new Set(ids)
    const onField = this.current.waiting.filter(
      (proposal) => named.has(proposal.id) && proposalOnField(proposal, loopSec),
    )
    return this.answer(
      onField.map((proposal) => proposal.id),
      'kept',
      by,
    )
  }

  /** A sound was decoded: its ghosts take its real length, as its strokes do. */
  sourceLoaded(sampleId: number, durationSec: number): void {
    let changed = false
    const waiting = this.current.waiting.map((proposal) => {
      if (proposal.stroke.sampleId !== sampleId || proposal.stroke.sourceDurationSec != null) return proposal
      changed = true
      return { ...proposal, stroke: applySourceDuration(proposal.stroke, durationSec) }
    })
    if (changed) this.set({ ...this.current, waiting })
  }

  /**
   * The field's tempo changed: a ghost stays on its beat, as a stroke does,
   * and one of a sound that keeps time is as many beats long as it was, as a
   * stroke of it is (`Arrangement.setTempo`).
   */
  tempoChanged(fromBpm: number, toBpm: number): void {
    if (fromBpm === toBpm || this.current.waiting.length === 0) return
    const beat = beatSecAt(toBpm)
    const by = fromBpm / toBpm
    const waiting = this.current.waiting.map((proposal) => {
      const { stroke } = proposal
      const timed = keepsTime(stroke.sampleId)
        ? {
            durationSec: stroke.durationSec * by,
            offsetSec: stroke.offsetSec * by,
            ...(stroke.phaseSec !== undefined ? { phaseSec: stroke.phaseSec * by } : {}),
            fadeInSec: stroke.fadeInSec * by,
            fadeOutSec: stroke.fadeOutSec * by,
            sourceDurationSec: stroke.sourceDurationSec == null ? stroke.sourceDurationSec : stroke.sourceDurationSec * by,
          }
        : {}
      return {
        ...proposal,
        stroke: { ...stroke, ...timed, startSec: roundBeat(stroke.startSec / beatSecAt(fromBpm)) * beat },
      }
    })
    this.set({ ...this.current, waiting })
  }

  /** A sound was deleted: what was proposed with it goes too. */
  dropSound(sampleId: number): void {
    this.answer(
      this.current.waiting.filter((proposal) => proposal.stroke.sampleId === sampleId).map((proposal) => proposal.id),
      'dropped',
      'person',
    )
  }

  /** Resolves true once none of `ids` is waiting, or false when `timeoutMs` passes first. */
  answered(ids: readonly string[], timeoutMs: number): Promise<boolean> {
    const pending = () => this.current.waiting.some((proposal) => ids.includes(proposal.id))
    if (!pending()) return Promise.resolve(true)
    if (timeoutMs <= 0) return Promise.resolve(false)
    return new Promise((resolve) => {
      const finish = (done: boolean) => {
        clearTimeout(timer)
        stop()
        resolve(done)
      }
      const stop = this.onChange(() => {
        if (!pending()) finish(true)
      })
      const timer = setTimeout(() => finish(false), timeoutMs)
    })
  }

  private set(next: ProposalsSnapshot): void {
    this.current = next
    for (const listener of [...this.listeners]) listener()
  }
}

/**
 * Whether a ghost is on the field while the piece is `loopSec` long: it is
 * when it starts before the end. One that starts on the field and runs over
 * the end is on it whole, as a stroke is that a faster tempo left ringing
 * past the end (`Arrangement.setTempo`): kept, it is the stroke that was
 * proposed, tail and fade out and all. As with a sketch, a shorter piece
 * loses nothing of a ghost that starts past its end: made longer again, the
 * piece has it as it was proposed.
 */
export function proposalOnField(proposal: Proposal, loopSec: number): boolean {
  return proposal.stroke.startSec < loopSec
}

/** The ghost under a point of the field: the one drawn on top when several are. */
export function proposalAt(waiting: readonly Proposal[], sec: number, row: number): Proposal | null {
  for (let index = waiting.length - 1; index >= 0; index -= 1) {
    const { stroke } = waiting[index]
    if (row < stroke.row || row >= stroke.row + stroke.rows) continue
    if (sec >= stroke.startSec && sec < clipEndSec(stroke)) return waiting[index]
  }
  return null
}

/**
 * The ghosts an erase drag on `row` between two seconds passes over. One the
 * drag only touches is not among them, a hair into it or not.
 */
export function proposalsUnderErase(
  waiting: readonly Proposal[],
  row: number,
  fromSec: number,
  toSec: number,
  rows = 1,
): Proposal[] {
  const from = Math.min(fromSec, toSec)
  const to = Math.max(fromSec, toSec)
  return waiting.filter(
    ({ stroke }) =>
      row + rows > stroke.row &&
      row < stroke.row + stroke.rows &&
      stroke.startSec < to - TOUCH_SLACK_SEC &&
      clipEndSec(stroke) > from + TOUCH_SLACK_SEC,
  )
}

/**
 * What the toolbar says while ghosts wait: "3 proposed". The ones a piece made
 * shorter left past its end are not on the field, so the count says how many
 * of its ghosts those are: "3 proposed, 1 past the end".
 */
export function proposedLabel(count: number, pastEnd = 0): string {
  return pastEnd > 0 ? `${count} proposed, ${pastEnd} past the end` : `${count} proposed`
}

/** How many of the waiting ghosts start past the end of a piece `loopSec` long (`proposalOnField`). */
export function proposalsPastEnd(waiting: readonly Proposal[], loopSec: number): number {
  return waiting.filter((proposal) => !proposalOnField(proposal, loopSec)).length
}

/** The hint line over a ghost: who proposed it, why, and what the tool in hand does to it. */
export function proposalHint(proposal: Proposal, tool: 'select' | 'paint' | 'erase' | 'automate' | 'sketch'): string {
  // The note is the agent's own; its full stop, if it brought one, would double up.
  const note = proposal.note?.replace(/[.\s]+$/, '')
  const said = note ? `${proposal.by}: ${note}` : `Proposed by ${proposal.by}`
  const act =
    tool === 'paint'
      ? 'Click or drag over it to keep it.'
      : tool === 'erase'
        ? 'Click or drag over it to drop it.'
        : tool === 'select'
          ? 'Click to hear its sound. Paint over it to keep it, erase it to drop it.'
          : tool === 'sketch'
            ? 'A drag here draws a sketch. Paint over it to keep it, erase it to drop it.'
            : 'Paint over it to keep it, erase it to drop it.'
  return `${said}. ${act}`
}
