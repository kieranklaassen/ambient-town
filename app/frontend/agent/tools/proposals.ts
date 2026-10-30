// Proposals: strokes an agent suggests instead of painting. A proposal shows
// on the field as a ghost stroke. It does not sound, is not saved and is no
// undo step until the person answers it on the field: painting over it keeps
// it, the eraser drops it. That is how an agent that comes from outside, with
// no chat window to ask in, puts a question to the person.

import { LOOP_LENGTH_SEC } from '@/audio/live-engine'
import { clipEndSec } from '@/pages/live/timeline-clips'
import type { AnsweredProposal, Proposal } from '@/pages/live/proposals'
import { MAX_WAITING, proposalOnField } from '@/pages/live/proposals'
import { createSampleRegion, type SampleRegion } from '@/pages/live/timeline-model'

import type { AgentHost, SoundEntry } from '../host'
import { agentName, boolean, choice, fail, integer, list, object, round, string, type AgentTool } from '../tool'
import { NOTHING_SOUNDS, SOUND_ID, isHeard, paintSound, samePiece, stillThere, variantToLayHere } from './shared'
import {
  STROKE_FIELDS,
  describeIn,
  freeRow,
  laidAndOffered,
  rowLimit,
  sourceDuration,
  variantsRendered,
  withFields,
  type StrokeFields,
} from './strokes'

/** The longest list_proposals waits for the person, in seconds. */
export const PROPOSAL_WAIT_MAX_SEC = 120

const PROPOSAL_ID = string('A proposal id from propose_strokes or list_proposals.')

const NOTE = string(
  'One short line on why, in plain words: the person reads it on the ghost ("a swell into the second half").',
  { maxLength: 140 },
)

const HOW_TO_ANSWER =
  'Nothing sounds or is saved yet. The person keeps a ghost by painting over it (or Keep all) and drops it with the eraser (or Drop all). list_proposals with waitSec waits for their answer.'

/** A proposal as the tools hand it over: the stroke it would be, under the id it would keep. */
function describeProposal(host: AgentHost) {
  const describe = describeIn(host)
  return (proposal: Proposal) => {
    const { strokeId, ...stroke } = describe(proposal.stroke)
    return {
      proposalId: strokeId,
      ...stroke,
      // A ghost is on no pass: it says how many different passes the stroke kept from it has, and not which sounds.
      ...(stroke.differentPasses ? { differentPasses: { count: stroke.differentPasses.count } } : {}),
      ...(proposal.note ? { note: proposal.note } : {}),
      proposedBy: proposal.by,
      ...(proposalOnField(proposal, LOOP_LENGTH_SEC)
        ? {}
        : {
            pastEnd:
              'It starts past the end of the piece as long as it is now, so it is not on the field and cannot be kept. A longer piece (set_length) has it again; resolve_proposals with drop lets it go.',
          }),
    }
  }
}

function describeAnswer(answer: AnsweredProposal) {
  return {
    proposalId: answer.id,
    soundId: answer.soundId,
    name: answer.name,
    answer: answer.answer,
    answeredBy: answer.by,
    // Kept, it is a stroke under the same id: update_strokes and the rest take it.
    ...(answer.answer === 'kept' ? { strokeId: answer.id } : {}),
  }
}

function waitingIds(host: AgentHost, ids: readonly string[] | undefined): string[] {
  const waiting = host.proposals.snapshot.waiting
  if (ids === undefined) return waiting.map((proposal) => proposal.id)
  const known = new Set(waiting.map((proposal) => proposal.id))
  for (const id of ids) {
    if (!known.has(id)) fail(`No proposal "${id}" is waiting. Call list_proposals for the ones that are, and what became of the rest.`)
  }
  // Named twice, a proposal is still one: it is answered once and counted once.
  return [...new Set(ids)]
}

export const proposalTools: AgentTool[] = [
  {
    name: 'propose_strokes',
    title: 'Propose strokes',
    description: `Suggests strokes without painting them: each shows on the field as a ghost stroke, in place and at size, with your note on it. Nothing sounds, is saved or is an undo step until the person answers on the field: painting over a ghost keeps it (it is then a stroke under the same id), the eraser drops it. Use this whenever the person has not told you outright to paint: when they ask for ideas, when you come from outside the app, when you are unsure. Strokes take the same fields as add_strokes; left without a row each takes the first free one. A ghost of a factory sound has its variant from the moment it is proposed, as Vary stands then (set_brush, vary), and plays that one when it is kept. Up to ${MAX_WAITING} can wait at once.`,
    area: 'strokes',
    input: object(
      {
        strokes: list(
          'The strokes to propose.',
          object({ soundId: SOUND_ID, ...STROKE_FIELDS, note: NOTE }, ['soundId', 'startSec']),
          { minItems: 1, maxItems: MAX_WAITING },
        ),
        note: { ...NOTE, description: `${NOTE.description} For every stroke of this call that has no note of its own.` },
        snap: boolean('Snap starts and lengths to the beat (default true).'),
      },
      ['strokes'],
    ),
    run: async (
      args: {
        strokes: (StrokeFields & { soundId: number; startSec: number; note?: string })[]
        note?: string
        snap?: boolean
      },
      host,
      context,
    ) => {
      // The piece this call is made on: what it reads below is read for that one.
      const piece = host.arrangement.piece
      const roomFor = () => {
        if (args.strokes.length <= host.proposals.room) return
        fail(
          `Only ${MAX_WAITING} proposals can wait at once and ${host.proposals.snapshot.waiting.length} do. Wait for the person's answer (list_proposals with waitSec) or take some back (resolve_proposals, drop).`,
        )
      }
      roomFor()
      const snap = args.snap !== false
      /** The ghosts of this call, each still without its row. */
      const rowless: { stroke: SampleRegion; note: string | null }[] = []
      const { vary } = host.state()
      const { seed } = host.arrangement.snapshot
      const sounds = new Map<number, SoundEntry>()
      for (const { note, ...fields } of args.strokes) {
        const sound: SoundEntry = paintSound(host, fields.soundId)
        sounds.set(sound.id, sound)
        const base = createSampleRegion({
          sampleId: sound.id,
          name: sound.name,
          url: sound.url,
          startSec: fields.startSec,
          sourceDurationSec: await sourceDuration(host, sound),
          rows: fields.rows,
        })
        const stroke = withFields(base, { ...fields, row: undefined }, snap)
        // A ghost is the stroke as it would be painted, so it has its variant already (stroke-variants.ts):
        // kept, it plays that one. The other ghosts count, so two of one sound are not offered the same.
        // On a remote it is the sound as it is listed.
        const taken = [...laidAndOffered(host), ...rowless.map((entry) => entry.stroke)]
        const variant = variantToLayHere(host, () => taken, sound.id, seed, vary)
        rowless.push({ stroke: variant === undefined ? stroke : { ...stroke, variant }, note: (note ?? args.note)?.trim() || null })
      }
      // Rendered before the ghosts are there: one painted over at once is heard on the next pass.
      await variantsRendered(host, rowless.map((entry) => entry.stroke))
      // What was proposed for a piece goes when the piece does: a ghost read for it is not offered on the next.
      samePiece(host, piece, 'nothing was proposed')
      for (const sound of sounds.values()) stillThere(host, sound, 'nothing was proposed')
      // Looked at again: another call may have filled the field while this one's sounds were read.
      roomFor()
      // The rows come last, after every wait: clear of what is painted and of what is already proposed as the
      // field stands now, so a ghost does not lie on a stroke the person painted meanwhile, and ghosts do not pile up.
      const proposed: typeof rowless = []
      rowless.forEach(({ stroke, note }, index) => {
        const taken = [...laidAndOffered(host), ...proposed.map((entry) => entry.stroke)]
        const row =
          args.strokes[index].row ?? freeRow(taken, stroke.startSec, clipEndSec(stroke), stroke.rows, rowLimit(stroke.rows))
        proposed.push({ stroke: { ...stroke, row: Math.min(row, rowLimit(stroke.rows)) }, note })
      })
      const added = host.proposals.propose(proposed, agentName(context))
      await host.settle()
      return {
        proposed: added.map(describeProposal(host)),
        waiting: host.proposals.snapshot.waiting.length,
        note: HOW_TO_ANSWER,
      }
    },
  },
  {
    name: 'list_proposals',
    title: 'Read the proposals',
    description: `The proposals waiting on the field as ghost strokes, and what became of the latest ones that were answered: kept (now a stroke under the same id) or dropped, and whether the person did it on the field or an agent did on their word. A ghost marked pastEnd starts past the end of the piece as long as it is now: it is not on the field and cannot be kept until the piece is longer. With waitSec it first waits, up to ${PROPOSAL_WAIT_MAX_SEC} seconds, until every proposal waiting now has an answer: call it after propose_strokes to hear what the person made of them, and again if it comes back with some still waiting.`,
    area: 'strokes',
    input: object({
      waitSec: integer('Wait up to this many seconds for the person to answer what is waiting now.', {
        minimum: 0,
        maximum: PROPOSAL_WAIT_MAX_SEC,
      }),
    }),
    readOnly: true,
    run: async (args: { waitSec?: number }, host) => {
      const before = host.proposals.snapshot.waiting.map((proposal) => proposal.id)
      const waited = args.waitSec !== undefined && args.waitSec > 0 && before.length > 0
      const allAnswered = waited ? await host.proposals.answered(before, args.waitSec! * 1000) : before.length === 0
      const { waiting, answered } = host.proposals.snapshot
      return {
        waiting: waiting.map(describeProposal(host)),
        answered: answered.map(describeAnswer),
        ...(waited ? { waited: allAnswered ? 'every proposal was answered' : 'the wait ran out with proposals still waiting' } : {}),
      }
    },
  },
  {
    name: 'resolve_proposals',
    title: 'Keep or drop proposals',
    description:
      'Answers proposals for the person: "keep" makes them strokes, in one undo step, as painting over the ghosts or Keep all does (a ghost that starts past the end of the piece, after the piece was made shorter, is not kept: it waits, marked pastEnd in list_proposals, for a longer piece or a drop; named among proposalIds it refuses the whole call and nothing is kept); "drop" takes the ghosts away, as the eraser or Drop all does. Name the proposals, or leave proposalIds out for every one that waits. The answer is the person\'s to give: keep only when they have said so in words, and never your own proposals unasked (paint with add_strokes when no answer is needed). Dropping your own is always fine: do it when a proposal is out of date.',
    area: 'strokes',
    input: object(
      {
        answer: choice('What becomes of them.', ['keep', 'drop']),
        proposalIds: list('Only these proposals; left out, every one that waits.', PROPOSAL_ID, { minItems: 1, maxItems: MAX_WAITING }),
      },
      ['answer'],
    ),
    run: async (args: { answer: 'keep' | 'drop'; proposalIds?: string[] }, host) => {
      const ids = waitingIds(host, args.proposalIds)
      if (ids.length === 0) fail('No proposals are waiting.')
      // A piece made shorter since has no place for a ghost that starts past its end: named, it is refused, as
      // fill_sketch refuses a sketch there; with none named, the ones on the field are kept and it waits.
      const pastEnd =
        args.answer === 'keep'
          ? host.proposals.snapshot.waiting.filter(
              (proposal) => ids.includes(proposal.id) && !proposalOnField(proposal, LOOP_LENGTH_SEC),
            )
          : []
      if (pastEnd.length > 0 && (args.proposalIds !== undefined || pastEnd.length === ids.length)) {
        const [first] = pastEnd
        fail(
          `Proposal "${first.id}" starts at ${round(first.stroke.startSec, 2)} s, past the end of the piece, which is ${round(LOOP_LENGTH_SEC, 2)} s long now: nothing was kept. Make the piece longer (set_length) and keep it again, or drop it.`,
        )
      }
      if (args.answer === 'keep') host.keepProposals(ids, 'agent')
      else host.dropProposals(ids, 'agent')
      await host.settle()
      const waiting = host.proposals.snapshot.waiting.length
      if (args.answer === 'drop') return { dropped: ids.length, waiting }
      const held = new Map(host.arrangement.strokes.map((stroke) => [stroke.id, stroke]))
      const describe = describeIn(host)
      return {
        kept: ids.flatMap((id) => {
          const stroke = held.get(id)
          return stroke ? [describe(stroke)] : []
        }),
        waiting,
        total: host.arrangement.strokes.length,
        ...(pastEnd.length > 0
          ? {
              pastEnd: `${pastEnd.length} ${pastEnd.length === 1 ? 'proposal starts' : 'proposals start'} past the end of the piece and still ${pastEnd.length === 1 ? 'waits' : 'wait'}: a longer piece (set_length) has ${pastEnd.length === 1 ? 'it' : 'them'} again, drop lets ${pastEnd.length === 1 ? 'it' : 'them'} go.`,
            }
          : {}),
        ...(isHeard(host) ? {} : { note: NOTHING_SOUNDS }),
      }
    },
  },
]
