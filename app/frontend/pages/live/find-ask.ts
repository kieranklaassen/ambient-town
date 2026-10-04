// Find's way to the agent. What is typed in Find and is no command's name is
// handed to the agent as a message of the conversation, with a brief saying
// where it came from, and the agent does it with its tools. Its window stays
// as it is: shut, it stays shut. What the person sees is the piece changing
// and one line in the status bar (`agent-line.tsx`): the step the agent is
// on, then what it did, with the way to take it back.
//
// Nothing here imports React: the words, the brief and the line are plain
// functions (`use-find-ask.ts` holds the state).

import type { ToolActivity } from '@/agent/run'
import { agentTool } from '@/agent/tools'

import type { AgentOut, AgentServer, SendResult } from './use-agent'
import { agentOut } from './use-agent'

/** What Find hands over: the words as typed, on one line; null when nothing is typed. */
export function askWords(query: string): string | null {
  const words = query.replace(/\s+/g, ' ').trim()
  return words === '' ? null : words
}

/**
 * What goes to the model with the words, and is not the person's: where they
 * were typed, that nothing can be asked back, and that its last sentence is
 * all the person reads of the answer.
 */
export const FIND_BRIEF = [
  'This came from Find, the list of everything the app does by name: the person typed these words there and Enter handed them to you.',
  'They may not have the agent window open, so write as if they cannot see this conversation: what they see is the piece changing, and one line in the status bar.',
  'Do what the words ask, with your tools. They asked for it to be done, so do it rather than propose it: the line in the status bar has an Undo for what you change.',
  'Do not ask back: where the words leave something open, decide, and take the reading that changes least.',
  'Leave alone what no undo brings back (a new session, opening one, a delete): say that it wants their word in the agent window.',
  'If the words are a question, answer it.',
  'End with one plain sentence of at most 100 characters, without markdown: what you did, or why you did nothing. The status bar shows that sentence and cuts what is longer.',
].join(' ')

const UNAVAILABLE: Record<AgentOut, string> = {
  'signed-out': 'Sign in to ask the agent: its model is reached through your account.',
  looking: 'Looking for an API key on this computer…',
  'no-key-here': 'The agent has no API key yet. Agent key, in Settings, takes one.',
  'no-own-key': 'The agent has no API key yet. Agent key, in Settings, takes one of your own.',
  'no-key': 'The agent has no model key yet. Agent, in the top bar, says what to set.',
  'no-model': 'This build runs without the agent’s model, so there is nothing to hand the words to.',
}

/** Why Find cannot hand words to the agent here, or null when it can. */
export function askUnavailable(server: AgentServer | null): string | null {
  const out = agentOut(server)
  return out && UNAVAILABLE[out]
}

/** Find's row while the agent works on what Find handed it last. */
export const ASK_STILL_WORKING = 'The agent is still at work on what you asked last. Stop, in the status bar, ends that.'
/** And while it works on something else: a message in its window, a Make, a sketch. */
export const ASK_BUSY_ELSEWHERE = 'The agent is at work on something else. Ask again when it is done.'

/**
 * How an ask ended. `done`: the agent changed something. `said`: it answered
 * and changed nothing. `failed`: it could not be reached, or broke off.
 * `stopped`: the person stopped it, or it ran out of steps.
 */
export type AskTone = 'done' | 'said' | 'failed' | 'stopped'

/** The calls of a run that did something: reading and looking tools up changes nothing. */
export function askChanges(did: readonly ToolActivity[]): ToolActivity[] {
  return did.filter((activity) => activity.outcome.ok && !agentTool(activity.tool)?.readOnly)
}

function titles(changes: readonly ToolActivity[]): string {
  const names = [...new Set(changes.map((activity) => activity.title))]
  const shown = names.slice(0, 3).join(', ')
  return names.length > 3 ? `${shown} and ${names.length - 3} more` : shown
}

/**
 * What the status bar says once the agent is done with what Find handed it:
 * its own last sentence where it said one, and else what its calls came to.
 */
export function askSaid(
  result: Exclude<SendResult, { outcome: 'held' }>,
  did: readonly ToolActivity[],
): { tone: AskTone; text: string } {
  const changes = askChanges(did)
  const steps = `${changes.length} ${changes.length === 1 ? 'step' : 'steps'}`
  if (result.outcome === 'failed') {
    const kept = changes.length > 0 ? ` What it had done by then stays: ${titles(changes)}.` : ''
    return { tone: 'failed', text: `${result.error}${kept}` }
  }
  if (result.outcome === 'stopped') {
    return {
      tone: 'stopped',
      text: changes.length > 0 ? `Stopped after ${steps}: ${titles(changes)}.` : 'Stopped before anything was changed.',
    }
  }
  if (result.outcome === 'out-of-steps') {
    return {
      tone: 'stopped',
      text: `The agent was still working after ${steps} and was paused. Press here and say “carry on” to let it continue.`,
    }
  }
  const said = result.said ? askWords(result.said) : null
  if (said) return { tone: changes.length > 0 ? 'done' : 'said', text: said }
  return changes.length > 0
    ? { tone: 'done', text: `Done: ${titles(changes)}.` }
    : { tone: 'said', text: 'The agent answered without changing anything.' }
}
