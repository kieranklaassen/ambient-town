// What Find hands to the agent, and what the status bar says of it
// (`find-ask.ts` has the words). The agent is asked through the window's own
// conversation, as the browser's Make row and a sketch ask it, so the steps
// are rows in the agent pane for whoever opens it; nothing here opens it.

import { useCallback, useEffect, useRef, useState } from 'react'

import { onToolActivity, type ToolActivity } from '@/agent/run'

import { ASK_BUSY_ELSEWHERE, ASK_STILL_WORKING, FIND_BRIEF, askSaid, askUnavailable, askWords, type AskTone } from './find-ask'
import type { AgentWindowModel } from './use-agent'
import { stepWords } from './use-make'

/** The line the status bar shows for what Find handed to the agent. */
export interface FindAskLine {
  /** `working` while the agent is at it; then how it ended, or `undone` once what it did was taken back from here. */
  state: 'working' | AskTone | 'undone'
  /** What the person typed. */
  words: string
  /** The step the agent is on, or what came of it. */
  text: string
  /** How many changes Undo would take back, the agent's and any made since; null where there is nothing of its to take back. */
  undo: number | null
}

export interface FindAsk {
  /** Null where Find can hand words over; else why not, in a line. */
  held: string | null
  /** Null while there is nothing to say. */
  line: FindAskLine | null
  /** Hands the words to the agent. Nothing is typed, the agent is out of reach or at work: nothing happens. */
  send: (words: string) => void
  stop: () => void
  /** Takes back what the agent changed for the last ask, and every change made after it. */
  undo: () => void
  /** Lets the line go. */
  dismiss: () => void
}

type Phase =
  | { state: 'idle' }
  | { state: 'working'; words: string }
  | { state: 'ended'; words: string; tone: AskTone | 'undone'; text: string; first: ToolActivity | null }

interface UseFindAskOptions {
  agent: AgentWindowModel
  /** The piece's edit mark, as `Arrangement.editMark` has it: the line goes when the person changes the piece again. */
  editMark: number
}

export function useFindAsk({ agent, editMark }: UseFindAskOptions): FindAsk {
  const [phase, setPhase] = useState<Phase>({ state: 'idle' })
  // The calls the agent has made since Find handed it the words; null while Find asked for nothing.
  const run = useRef<ToolActivity[] | null>(null)

  useEffect(
    () =>
      onToolActivity((activity) => {
        // The window's agent works on one message at a time: while Find waits, its calls are for Find.
        if (run.current && activity.caller === 'window') run.current.push(activity)
      }),
    [],
  )

  const unavailable = askUnavailable(agent.server)
  const { ask, busy, undo: undoStep, undoFor } = agent
  const working = phase.state === 'working'
  const held = unavailable ?? (busy ? (working ? ASK_STILL_WORKING : ASK_BUSY_ELSEWHERE) : null)

  const send = useCallback(
    (typed: string) => {
      const words = askWords(typed)
      if (!words || unavailable !== null || busy || run.current) return
      const did: ToolActivity[] = []
      run.current = did
      setPhase({ state: 'working', words })
      void ask(words, FIND_BRIEF).then((result) => {
        run.current = null
        // The agent took up something else in the same moment: nothing was sent.
        if (result.outcome === 'held') return setPhase({ state: 'idle' })
        // What Undo reaches back to: the first call that left a step in the piece's history.
        const first = did.find((activity) => (activity.steps?.length ?? 0) > 0) ?? null
        setPhase({ state: 'ended', words, ...askSaid(result, did), first })
      })
    },
    [ask, busy, unavailable],
  )

  // The line is about the piece as the agent left it: once the person changes the piece again, it goes.
  // The mark is kept with the phase it was read for: an effect of the phase before, run late, does not stand in for this one.
  const left = useRef<{ phase: Phase; mark: number } | null>(null)
  useEffect(() => {
    if (phase.state !== 'ended') {
      left.current = null
      return
    }
    if (left.current?.phase !== phase) left.current = { phase, mark: editMark }
    else if (left.current.mark !== editMark) setPhase({ state: 'idle' })
  }, [phase, editMark])

  const reach = phase.state === 'ended' && phase.first ? undoFor(phase.first) : null
  const changes = reach !== null && reach !== 'undone' && reach !== 'gone' ? reach.changes : null

  const undo = useCallback(() => {
    if (phase.state !== 'ended' || !phase.first) return
    undoStep(phase.first)
    // The history moves with this, and the line stays to say so: it is a phase of its own, with its own mark.
    setPhase({ state: 'ended', words: phase.words, tone: 'undone', text: 'Taken back.', first: null })
  }, [phase, undoStep])

  const dismiss = useCallback(() => setPhase((current) => (current.state === 'ended' ? { state: 'idle' } : current)), [])

  const line: FindAskLine | null =
    phase.state === 'working'
      ? { state: 'working', words: phase.words, text: stepWords(agent), undo: null }
      : phase.state === 'ended'
        ? { state: phase.tone, words: phase.words, text: phase.text, undo: changes }
        : null

  return { held, line, send, stop: agent.stop, undo, dismiss }
}
