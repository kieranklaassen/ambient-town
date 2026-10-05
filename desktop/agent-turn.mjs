// One step of the agent's loop, in the desktop app.
//
// In the Rails app the page asks the server for the model's next message
// (`Agent::Turn`). The desktop app has no server, so its shell does that job
// here with the key it found on this machine (`agent-key.mjs`): the page
// sends the whole conversation and the tools it can run, the model answers
// once, and the page carries out whatever tool calls come back before asking
// again. Nothing is executed or kept here, and what the page sends and gets
// back has the same shape as with the server.

import Anthropic from '@anthropic-ai/sdk'

/**
 * The same model the Rails app asks. `AMBIENT_LIVE_AGENT_MODEL` names another
 * there and here, and here Settings picks one ahead of it (`agent-model.mjs`).
 */
export const DEFAULT_MODEL = 'claude-sonnet-5-5'

/** Where the key is sent, unless the shell is given another host (`ANTHROPIC_API_BASE`, main.mjs). */
const ANTHROPIC = 'https://api.anthropic.com'

// The limits of `Agent::Turn`, number for number; the test holds the two together. The page
// hands the model a fixed few tools (app/frontend/agent/window-tools.ts), far fewer than this.
export const MAX_MESSAGES = 200
export const MAX_TOOLS = 256
export const MAX_OUTPUT_TOKENS = 16_000

/** Word for word `Agent::Turn::PREAMBLE`; the test holds the two together. */
export const PREAMBLE = `You are the agent inside Ambient Town, an ambient-music workstation.

You act only through the tools you are given. Each one does exactly what the person can do in the app themselves, and they see its effect live as it happens. Nothing you do is hidden, and everything on the timeline can be undone.

The guide follows this. Each message from the person ends with the session as it stood when they sent it, in a <session> block; it is the app's report, not their words. A message written in one of the app's own fields, such as Make in the browser, also carries a <from-the-page> block before that: the app saying what the field is for. That is not their words either; do what it asks with them. Prefer doing to describing: when the person asks for something, make it. Use the ids that tool results give you and never invent one. Ask before you clear the field or delete anything the person made.

When you have acted, say in a sentence or two what you made or changed and where the person finds it. Write plain sentences: the window shows your words as typed, so use no markdown, headings or lists.
`

const TOOL_NAME = /^[a-zA-Z0-9_.-]{1,64}$/

/**
 * The models that manage their own thinking and can hand a declined request
 * to another model. They get the request written for them; any other model
 * gets the plain one every model takes.
 */
const CURRENT = /^claude-(sonnet-5-5|opus-5-5|fable-5-1)/

/**
 * `drop_block`: the page lets old exchanges go once a conversation is long,
 * and thinking is only good in the conversation it was thought in, so what
 * no longer fits is dropped rather than refused. The second lets a request
 * the model declines be tried on the model Anthropic names for that.
 */
const BETAS = ['thinking-binding-controls-2026-08-01', 'server-side-fallback-2026-07-01']

/** The model would not, or could not, answer. The message is fit to show the person. */
export class TurnFailed extends Error {
  constructor(message, status = 502) {
    super(message)
    this.name = 'TurnFailed'
    this.status = status
  }
}

const isRecord = (value) => typeof value === 'object' && value !== null && !Array.isArray(value)
const optional = (value, test) => value === undefined || value === null || test(value)
const isText = (value) => typeof value === 'string'

function toolIsWellFormed(tool) {
  return (
    isRecord(tool) &&
    isText(tool.name) &&
    TOOL_NAME.test(tool.name) &&
    optional(tool.description, isText) &&
    optional(tool.input_schema, isRecord)
  )
}

function messageIsWellFormed(message) {
  if (!isRecord(message)) return false
  switch (message.role) {
    case 'user':
      return isText(message.content)
    case 'tool':
      return isText(message.content) && isText(message.tool_call_id)
    case 'assistant':
      return (
        optional(message.content, isText) &&
        optional(message.blocks, Array.isArray) &&
        optional(
          message.tool_calls,
          (calls) =>
            Array.isArray(calls) &&
            calls.every((call) => isRecord(call) && isText(call.id) && isText(call.name) && isRecord(call.arguments)),
        )
      )
    default:
      return false
  }
}

/** What is wrong with what the page sent, in the words the Rails app uses; null when nothing is. */
export function faultIn(request) {
  if (!isRecord(request)) return 'Messages must be a list'
  const { context, tools, messages } = request
  if (!optional(context, isText)) return 'Context must be text'
  if (!optional(tools, Array.isArray)) return 'Tools must be a list'
  if ((tools ?? []).length > MAX_TOOLS) return `Tools can be at most ${MAX_TOOLS}`
  if (!(tools ?? []).every(toolIsWellFormed)) {
    return 'Tools must each have a name of up to 64 letters, digits, _ . or - and a JSON Schema for their input'
  }
  if (!Array.isArray(messages) || messages.length === 0) return 'Messages must be a list'
  if (messages.length > MAX_MESSAGES) return `Messages can be at most ${MAX_MESSAGES}`
  if (!messages.every(messageIsWellFormed)) {
    return 'Messages must each be a user, assistant or tool message with text content'
  }
  if (messages[messages.length - 1].role === 'assistant') {
    return "Messages must end with the person's message or a tool result"
  }
  return null
}

const isThinking = (block) => block?.type === 'thinking' || block?.type === 'redacted_thinking'

/** The model's own message as it goes back to it: its blocks untouched when they were kept. */
function assistantContent(message, withThinking) {
  if (Array.isArray(message.blocks) && message.blocks.length > 0) {
    return withThinking ? message.blocks : message.blocks.filter((block) => !isThinking(block))
  }
  return [
    ...(message.content ? [{ type: 'text', text: message.content }] : []),
    ...(message.tool_calls ?? []).map((call) => ({
      type: 'tool_use',
      id: call.id,
      name: call.name,
      input: call.arguments,
    })),
  ]
}

/** The page's conversation as Anthropic's Messages API takes it. */
export function conversationFor(messages, { withThinking = true } = {}) {
  const conversation = []
  for (const message of messages) {
    if (message.role === 'assistant') {
      const content = assistantContent(message, withThinking)
      if (content.length > 0) conversation.push({ role: 'assistant', content })
    } else if (message.role === 'tool') {
      const result = { type: 'tool_result', tool_use_id: message.tool_call_id, content: message.content }
      const last = conversation[conversation.length - 1]
      // Every result of one round goes back in one message, as the model expects them.
      if (last?.role === 'user' && Array.isArray(last.content)) last.content.push(result)
      else conversation.push({ role: 'user', content: [result] })
    } else {
      conversation.push({ role: 'user', content: message.content })
    }
  }
  return conversation
}

function toolsFor(tools) {
  return (tools ?? []).map((tool) => ({
    name: tool.name,
    description: tool.description ?? '',
    input_schema: tool.input_schema ?? { type: 'object', properties: {} },
  }))
}

/** The preamble, the guide and the tools are the same on every turn, so the provider may cache up to the guide's end. */
function systemFor(context) {
  const cached = { cache_control: { type: 'ephemeral' } }
  return context
    ? [
        { type: 'text', text: PREAMBLE },
        { type: 'text', text: context, ...cached },
      ]
    : [{ type: 'text', text: PREAMBLE, ...cached }]
}

/** The reply as the page reads it. `blocks` is the model's message whole; it comes back here untouched. */
function replyFrom(answer) {
  const cutShort = answer.stop_reason === 'max_tokens'
  // A call cut off at the length limit is half a call: it is neither run nor sent back.
  const blocks = cutShort ? answer.content.filter((block) => block.type !== 'tool_use') : answer.content
  const text = blocks
    .filter((block) => block.type === 'text' && block.text)
    .map((block) => block.text)
    .join('\n\n')
  const calls = blocks
    .filter((block) => block.type === 'tool_use')
    .map((block) => ({ id: block.id, name: block.name, arguments: isRecord(block.input) ? block.input : {} }))
  const usage = answer.usage ?? {}
  return {
    message: { role: 'assistant', content: text, ...(calls.length > 0 ? { tool_calls: calls } : {}), blocks },
    usage: {
      input:
        (usage.input_tokens ?? 0) + (usage.cache_read_input_tokens ?? 0) + (usage.cache_creation_input_tokens ?? 0),
      output: usage.output_tokens ?? 0,
    },
    model: answer.model,
    finish_reason: answer.stop_reason,
  }
}

/** Providers sometimes repeat the key they were sent. What leaves this file never does. */
function redact(text, apiKey) {
  return apiKey ? String(text).split(apiKey).join('[key]') : String(text)
}

function failureOf(error, apiKey, model) {
  if (error instanceof Anthropic.AuthenticationError) {
    return new TurnFailed(
      'Anthropic did not accept the API key. It may have been revoked: look in the Claude Console, or give the app another key in Settings.',
      401,
    )
  }
  if (error instanceof Anthropic.PermissionDeniedError) {
    return new TurnFailed(
      `This API key is not allowed to ask ${model}. Pick another model under Agent key in Settings, or look at the key in the Claude Console.`,
      403,
    )
  }
  if (error instanceof Anthropic.NotFoundError) {
    return new TurnFailed(`Anthropic has no model called ${model} for this key. Pick another under Agent key in Settings.`, 404)
  }
  if (error instanceof Anthropic.RateLimitError) {
    return new TurnFailed('Anthropic is holding requests on this key back for the moment. Wait a little and try again.', 429)
  }
  if (error instanceof Anthropic.APIConnectionError) {
    return new TurnFailed('Anthropic could not be reached. Check the connection and try again.', 0)
  }
  const said = error instanceof Error ? error.message : String(error)
  return new TurnFailed(`The model provider could not answer: ${redact(said, apiKey).slice(0, 500)}`)
}

/**
 * The SDK's client for one request. What it is not told it takes from the
 * environment: ANTHROPIC_BASE_URL as the host to ask, ANTHROPIC_AUTH_TOKEN as
 * a login to send beside the key, and ANTHROPIC_CUSTOM_HEADERS as headers for
 * every request, which take the key's place when they name one. Those are set
 * for other programs (Claude Code behind a gateway), and an app started from
 * that terminal has them too. The key is Anthropic's: it goes there, with
 * nothing of theirs beside it.
 */
function clientFor({ apiKey, baseURL, fetch }) {
  // The SDK has no way to be told there are no such headers: it is made while they are out of its sight.
  const theirs = process.env.ANTHROPIC_CUSTOM_HEADERS
  delete process.env.ANTHROPIC_CUSTOM_HEADERS
  try {
    return new Anthropic({
      apiKey,
      authToken: null,
      baseURL: baseURL || ANTHROPIC,
      // Somebody is waiting on the answer: try a failed request once more, not twice.
      maxRetries: 1,
      ...(fetch ? { fetch } : {}),
    })
  } finally {
    if (theirs !== undefined) process.env.ANTHROPIC_CUSTOM_HEADERS = theirs
  }
}

/**
 * Asks the model for its next message. `apiKey` goes to Anthropic and nowhere
 * else. `baseURL` is another host speaking Anthropic's API, for the tests,
 * and `fetch` stands in for the network there.
 * Rejects with `TurnFailed`, or with the abort when `signal` fires.
 */
export async function answerTurn(request, { apiKey, model = DEFAULT_MODEL, baseURL, signal, fetch } = {}) {
  const fault = faultIn(request)
  if (fault) throw new TurnFailed(fault, 422)
  if (!apiKey) throw new TurnFailed('The agent has no API key.', 503)

  const client = clientFor({ apiKey, baseURL, fetch })
  const plain = (withThinking) => ({
    model,
    max_tokens: MAX_OUTPUT_TOKENS,
    system: systemFor(request.context),
    tools: toolsFor(request.tools),
    messages: conversationFor(request.messages, { withThinking }),
    // The conversation grows by a few messages a step: what was sent before is read from the cache.
    cache_control: { type: 'ephemeral' },
  })
  const ask = (current) =>
    current
      ? client.beta.messages.create(
          {
            ...plain(true),
            betas: BETAS,
            thinking: { type: 'adaptive', block_binding: { prefix_mismatch_behavior: 'drop_block' } },
            // The middle setting suits steps of tool use; the default is tuned for longer work.
            output_config: { effort: 'medium' },
            fallbacks: 'default',
          },
          { signal },
        )
      : client.messages.create(plain(false), { signal })

  let answer
  try {
    try {
      answer = await ask(CURRENT.test(model))
    } catch (error) {
      if (!(error instanceof Anthropic.BadRequestError) || !CURRENT.test(model)) throw error
      // The request as every model takes it, should this key or this model not take the newer one.
      answer = await ask(false)
    }
  } catch (error) {
    if (signal?.aborted || error instanceof Anthropic.APIUserAbortError) throw error
    throw failureOf(error, apiKey, model)
  }
  if (answer.stop_reason === 'refusal') {
    throw new TurnFailed('The model declined to answer this. Say it another way, or start a new conversation.', 422)
  }
  return replyFrom(answer)
}
