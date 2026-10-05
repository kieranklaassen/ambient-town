// The agent window's conversation with the model.
//
// The model lives behind the Rails app (`POST /agent/turns`, RubyLLM); the
// tools live here. One request is one completion: the server returns the
// model's next message, the tool calls in it are run in the page through
// `runTool`, and their results go back with the next request, until the model
// answers in words alone. The server keeps nothing, so the conversation is
// held here and sent whole each time.
//
// The model is not sent every tool the app has: it is handed a fixed few and
// finds and runs the rest through two of them (`window-tools.ts`).
//
// The system prompt is the guide, which does not change while the page is
// open, and neither do the tools, so the provider can cache both. What does change, the
// session, rides on each of the person's messages as it stood when they sent
// it; the tools report every change after that.

import { agentGuide } from './guide'
import type { AgentHost } from './host'
import { fieldMoved, fieldOf, fieldReplaced, type ToolDefinition } from './run'
import type { ToolOutcome } from './tool'
import { describeState } from './tools/session'
import { runWindowCall, toolOf, windowTools } from './window-tools'

/** A tool call as the model made it; whatever else the provider put on it is sent back untouched. */
export interface WireToolCall {
  id: string
  name: string
  arguments: Record<string, unknown>
  [extra: string]: unknown
}

/** The model's message, kept exactly as the server gave it: a replay has to carry its reasoning back. */
export interface AssistantMessage {
  role: 'assistant'
  content?: string
  tool_calls?: WireToolCall[]
  [extra: string]: unknown
}

export type WireMessage =
  | { role: 'user'; content: string }
  | AssistantMessage
  | { role: 'tool'; tool_call_id: string; content: string }

export interface TurnRequest {
  context: string
  tools: ToolDefinition[]
  messages: WireMessage[]
}

export interface TurnReply {
  message: AssistantMessage
  usage?: { input: number; output: number }
  model?: string
  /** `max_tokens` when the answer was cut short. */
  finish_reason?: string
}

/** Asks the server for the model's next message. */
export type SendTurn = (request: TurnRequest, signal: AbortSignal) => Promise<TurnReply>

/** The server said no, in words fit to show: no key, signed out, the provider failed. */
export class ChatError extends Error {
  constructor(
    message: string,
    readonly status: number,
  ) {
    super(message)
    this.name = 'ChatError'
  }
}

export const AGENT_TURNS_PATH = '/agent/turns'

function csrfToken(): string {
  return document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? ''
}

/** The Rails endpoint, as the signed-in person. */
export const sendTurn: SendTurn = async (request, signal) => {
  let response: Response
  try {
    response = await fetch(AGENT_TURNS_PATH, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json',
        'X-CSRF-Token': csrfToken(),
      },
      credentials: 'same-origin',
      body: JSON.stringify(request),
      signal,
    })
  } catch (error) {
    if (signal.aborted) throw error
    throw new ChatError('The server could not be reached. Check the connection and try again.', 0)
  }
  const body = (await response.json().catch(() => null)) as (TurnReply & { error?: string }) | null
  if (!response.ok || !body?.message) {
    throw new ChatError(
      body?.error ?? `The server answered ${response.status} and no message.`,
      response.status,
    )
  }
  return body
}

/** How many times the model may come back for more tool calls on one message. */
export const MAX_STEPS = 40
/** The server takes 200 messages and a megabyte; older exchanges are let go before that. */
export const MAX_MESSAGES = 160
export const MAX_REQUEST_CHARS = 600_000
/** One tool result; a longer one is cut and says so. */
export const MAX_RESULT_CHARS = 48_000
/**
 * How long Stop waits for the tool that runs. Most take milliseconds and one that renders a
 * sound a second or two, so they finish and say what they did; one that waits for the person
 * (list_proposals with waitSec) takes minutes, and Stop does not wait with it.
 */
export const STOP_GRACE_MS = 3_000

export type ChatEvent =
  /** Words from the model, with or without tool calls after them. */
  | { type: 'text'; text: string }
  /** The model asked for these tools; each then shows up through `onToolActivity`. */
  | { type: 'calls'; calls: readonly WireToolCall[] }
  | { type: 'usage'; input: number; output: number; model: string | null }

/** How one message from the person ended. */
export type AskOutcome =
  | 'answered'
  /** The person pressed Stop. */
  | 'stopped'
  /** The model was still calling tools after `MAX_STEPS` rounds. */
  | 'out-of-steps'
  /** The model's answer was cut off at its length limit. */
  | 'cut-short'

export interface AgentChatOptions {
  /** The page as it is now; null while it is still opening. */
  host: () => AgentHost | null
  send?: SendTurn
  maxSteps?: number
  stopGraceMs?: number
}

function resultText(outcome: ToolOutcome): string {
  const text = JSON.stringify(outcome.ok ? (outcome.result ?? null) : { error: outcome.error })
  if (text.length <= MAX_RESULT_CHARS) return text
  // A character of two units is not cut in two: the first half alone is no text the server can read.
  const last = text.charCodeAt(MAX_RESULT_CHARS - 1)
  const end = last >= 0xd800 && last <= 0xdbff ? MAX_RESULT_CHARS - 1 : MAX_RESULT_CHARS
  return `${text.slice(0, end)}\n[The result was cut here: it was ${text.length} characters. Ask for less at a time: filter, or name what you need.]`
}

const notRun = (why: string) => JSON.stringify({ error: `Not run: ${why}` })

/**
 * A tool's result, or once the person has pressed Stop and the tool is still
 * at it a moment later, a line that says so. A tool cannot be called off, so
 * it is left to finish by itself and what it brings back is not kept.
 */
function unlessStopped(result: Promise<string>, signal: AbortSignal, graceMs: number): Promise<string> {
  return new Promise((resolve, reject) => {
    let grace: ReturnType<typeof setTimeout> | undefined
    const stop = () => {
      grace = setTimeout(
        () =>
          resolve(
            JSON.stringify({
              error:
                'The person pressed Stop while this ran. It was not called off and may still take effect: look at what it did before calling it again.',
            }),
          ),
        graceMs,
      )
    }
    signal.addEventListener('abort', stop, { once: true })
    result.then(resolve, reject).finally(() => {
      signal.removeEventListener('abort', stop)
      clearTimeout(grace)
    })
  })
}

/**
 * What the person said, with the session as it stood when they said it.
 * `brief` is what the control they said it through adds: a message from the
 * browser's Make row is a few words, and the row says what is wanted of them.
 */
function userMessage(text: string, host: AgentHost | null, brief?: string): string {
  const said = brief ? `${text}\n\n<from-the-page>\n${brief}\n</from-the-page>` : text
  if (!host) return said
  return `${said}\n\n<session>\n${JSON.stringify(describeState(host))}\n</session>`
}

export class AgentChat {
  private history: WireMessage[] = []
  /** Counts the resets: what a request or a tool of an earlier conversation brings back is not put into this one. */
  private conversation = 0
  private readonly host: () => AgentHost | null
  private readonly send: SendTurn
  private readonly maxSteps: number
  private readonly stopGraceMs: number

  constructor(options: AgentChatOptions) {
    this.host = options.host
    this.send = options.send ?? sendTurn
    this.maxSteps = options.maxSteps ?? MAX_STEPS
    this.stopGraceMs = options.stopGraceMs ?? STOP_GRACE_MS
  }

  /** The conversation as it is sent. */
  get messages(): readonly WireMessage[] {
    return this.history
  }

  /** True when the last exchange stopped short of an answer, so `resume` has something to pick up. */
  get unanswered(): boolean {
    const last = this.history[this.history.length - 1]
    return last !== undefined && last.role !== 'assistant'
  }

  reset(): void {
    this.history = []
    this.conversation += 1
  }

  /**
   * Sends what the person said and works until the model has answered.
   * Rejects with what went wrong. `brief` goes to the model with the words
   * and is not the person's: what the control they wrote in asks for.
   */
  ask(
    text: string,
    signal: AbortSignal,
    onEvent: (event: ChatEvent) => void,
    brief?: string,
  ): Promise<AskOutcome> {
    this.history.push({ role: 'user', content: userMessage(text, this.host(), brief) })
    return this.run(signal, onEvent)
  }

  /** Picks up after an error or a stop, without the person saying it again. */
  resume(signal: AbortSignal, onEvent: (event: ChatEvent) => void): Promise<AskOutcome> {
    return this.run(signal, onEvent)
  }

  private async run(signal: AbortSignal, onEvent: (event: ChatEvent) => void): Promise<AskOutcome> {
    const context = agentGuide()
    const tools = windowTools()
    const conversation = this.conversation
    const stopped = () => signal.aborted || conversation !== this.conversation
    // The piece the model was told of: the one on the field when the person wrote, and after a switch of its own (set_station) the one that left there.
    let field = fieldOf(this.host())
    /** What a call is answered with when another piece has taken the field since the model was told of one; null while it is the same piece. The model is told by that answer, so the next asking compares with the piece there is now. */
    const surprise = (): string | null => {
      const now = fieldOf(this.host())
      if (!fieldReplaced(field, now)) return null
      const content = JSON.stringify({ error: fieldMoved(field, now) })
      field = now
      return content
    }
    for (let step = 0; step < this.maxSteps; step += 1) {
      if (stopped()) return 'stopped'
      this.letGoOfOldExchanges()
      let reply: TurnReply
      try {
        reply = await this.send({ context, tools, messages: this.history }, signal)
      } catch (error) {
        if (signal.aborted) return 'stopped'
        throw error
      }
      if (stopped()) return 'stopped'
      this.history.push(reply.message)
      if (reply.usage) {
        onEvent({ type: 'usage', ...reply.usage, model: reply.model ?? null })
      }
      const text = reply.message.content?.trim()
      if (text) onEvent({ type: 'text', text })
      const calls = reply.message.tool_calls ?? []
      const cutShort = reply.finish_reason === 'max_tokens'
      if (calls.length === 0) return cutShort ? 'cut-short' : 'answered'
      // A call cut off at the length limit is half a call, with arguments that stop where the
      // answer did: none of that message's calls is run. Each still gets a result, as below.
      if (cutShort) {
        const content = notRun(
          'the message that asked for this was cut off at the model’s length limit, so its arguments may not be whole. Call it again, in a shorter message.',
        )
        for (const call of calls) this.history.push({ role: 'tool', tool_call_id: call.id, content })
        return 'cut-short'
      }
      // The station entered or left control mode, or follows another main station, while the model wrote: its calls were meant for another piece. Refused once, and the next message is written knowing.
      let moved = surprise()
      // The window shows the tool that runs: for use_tool, the one it names.
      if (moved === null) onEvent({ type: 'calls', calls: calls.map((call) => ({ ...call, ...toolOf(call) })) })
      // Every call gets a result, or the next request is one the provider refuses.
      for (const [at, call] of calls.entries()) {
        // Or while the call before this one ran: a call that waits for the person (list_proposals) runs for minutes, which is when they may press something else. What the message still had to run is refused the same way.
        if (moved === null && at > 0) {
          moved = surprise()
          // None of the calls the window was shown is still to come.
          if (moved !== null) onEvent({ type: 'calls', calls: [] })
        }
        if (moved !== null) {
          this.history.push({ role: 'tool', tool_call_id: call.id, content: moved })
          continue
        }
        const content = signal.aborted
          ? notRun('the person pressed Stop.')
          : await unlessStopped(runWindowCall(this.host(), call).then(resultText), signal, this.stopGraceMs)
        if (conversation !== this.conversation) return 'stopped'
        this.history.push({ role: 'tool', tool_call_id: call.id, content })
        // A switch the model made itself is no surprise to it. Only that one: the field is not read again after any other call, or a switch the person made while it ran would pass for the model's own.
        if (toolOf(call).name === 'set_station') {
          const now = fieldOf(this.host())
          if (fieldReplaced(field, now)) field = now
        }
      }
    }
    return signal.aborted ? 'stopped' : 'out-of-steps'
  }

  /**
   * Drops the oldest whole exchanges (a message from the person and all that
   * followed it) while the conversation is larger than the server takes. The
   * one in progress is never cut.
   */
  private letGoOfOldExchanges(): void {
    const tooLarge = () =>
      this.history.length > MAX_MESSAGES || JSON.stringify(this.history).length > MAX_REQUEST_CHARS
    while (tooLarge()) {
      const next = this.history.findIndex((message, index) => index > 0 && message.role === 'user')
      if (next < 0) return
      this.history = this.history.slice(next)
    }
  }
}
