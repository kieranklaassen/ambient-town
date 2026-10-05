import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  AGENT_TURNS_PATH,
  AgentChat,
  ChatError,
  MAX_MESSAGES,
  MAX_REQUEST_CHARS,
  MAX_RESULT_CHARS,
  MAX_STEPS,
  STOP_GRACE_MS,
  sendTurn,
  type ChatEvent,
  type SendTurn,
  type TurnReply,
  type TurnRequest,
  type WireMessage,
  type WireToolCall,
} from './chat'
import { agentGuide } from './guide'
import { onToolActivity, runTool, toolDefinitions, type ToolActivity } from './run'
import { createTestHost } from './testing'
import { describeState } from './tools/session'
import { USE_TOOL, windowTools } from './window-tools'

type Reply = TurnReply | ((request: TurnRequest, signal: AbortSignal) => TurnReply | Promise<TurnReply>)

/**
 * The server, scripted: each request gets the next reply, and the last one
 * again once they run out. The chat sends its own list, which grows after
 * the request, so each request is kept as it was when it was sent.
 */
function fakeSend(...replies: Reply[]) {
  const requests: TurnRequest[] = []
  const send = vi.fn<SendTurn>(async (request, signal) => {
    requests.push({ ...request, messages: structuredClone(request.messages) as WireMessage[] })
    const next = replies.length > 1 ? replies.shift()! : replies[0]
    return typeof next === 'function' ? next(request, signal) : next
  })
  return { send, requests }
}

const says = (content: string, extra: Partial<TurnReply> = {}): TurnReply => ({
  message: { role: 'assistant', content },
  ...extra,
})

const asks = (...calls: WireToolCall[]): TurnReply => ({ message: { role: 'assistant', tool_calls: calls } })

const call = (id: string, name: string, args: Record<string, unknown> = {}): WireToolCall => ({
  id,
  name,
  arguments: args,
})

const noEvents = () => {}
const never = () => new AbortController().signal

/** A request that waits until the person presses Stop, as `fetch` does. */
const hangs: Reply = (_request, signal) =>
  new Promise<TurnReply>((_resolve, reject) => {
    signal.addEventListener('abort', () => reject(new DOMException('The request was aborted.', 'AbortError')))
  })

const toolResults = (messages: readonly WireMessage[]) =>
  messages.filter((message): message is Extract<WireMessage, { role: 'tool' }> => message.role === 'tool')

let stopListening: (() => void) | null = null

/** Every tool call made while the test runs, whoever asked. */
function toolCalls(): ToolActivity[] {
  const seen: ToolActivity[] = []
  stopListening = onToolActivity((activity) => seen.push(activity))
  return seen
}

afterEach(() => {
  stopListening?.()
  stopListening = null
})

describe('AgentChat', () => {
  it('sends what the person said with the guide and the tools the model is handed, and keeps the answer', async () => {
    const { send, requests } = fakeSend(says('A slow pad would suit it.'))
    const chat = new AgentChat({ host: () => null, send })
    expect(chat.messages).toEqual([])
    expect(chat.unanswered).toBe(false)

    await expect(chat.ask('What should I add?', never(), noEvents)).resolves.toBe('answered')
    expect(send).toHaveBeenCalledTimes(1)
    expect(requests[0].context).toBe(agentGuide())
    // Not every tool: the few the model is handed, and the two that reach the rest.
    expect(requests[0].tools).toEqual(windowTools())
    expect(requests[0].tools.length).toBeLessThan(toolDefinitions().length / 2)
    expect(requests[0].messages).toEqual([{ role: 'user', content: 'What should I add?' }])
    expect(chat.messages).toEqual([
      { role: 'user', content: 'What should I add?' },
      { role: 'assistant', content: 'A slow pad would suit it.' },
    ])
    expect(chat.unanswered).toBe(false)
  })

  it('hands the request the signal it was given', async () => {
    const { send } = fakeSend(says('Yes.'))
    const chat = new AgentChat({ host: () => null, send })
    const controller = new AbortController()
    await chat.ask('Hello', controller.signal, noEvents)
    expect(send.mock.calls[0][1]).toBe(controller.signal)
  })

  it('puts the session as it stood under each of the person’s messages', async () => {
    const host = createTestHost()
    const { send, requests } = fakeSend(says('Yes.'))
    const chat = new AgentChat({ host: () => host, send })

    const before = JSON.stringify(describeState(host))
    await chat.ask('Is it dark?', never(), noEvents)
    const first = `Is it dark?\n\n<session>\n${before}\n</session>`
    expect(requests[0].messages).toEqual([{ role: 'user', content: first }])
    expect(JSON.parse(before)).toMatchObject({ view: { theme: 'graphite' } })

    // The next message carries the session as it is by then; the earlier one is not rewritten.
    host.page.scheme = 'paper'
    await chat.ask('And now?', never(), noEvents)
    const after = JSON.stringify(describeState(host))
    expect(after).not.toBe(before)
    expect(requests[1].messages[0]).toEqual({ role: 'user', content: first })
    expect(requests[1].messages[2]).toEqual({
      role: 'user',
      content: `And now?\n\n<session>\n${after}\n</session>`,
    })
  })

  it('puts what the page adds to a message between the words and the session, and only on that message', async () => {
    const host = createTestHost()
    const { send, requests } = fakeSend(says('Made.'))
    const chat = new AgentChat({ host: () => host, send })
    const session = JSON.stringify(describeState(host))

    await chat.ask('Make an effect preset: a dark echo', never(), noEvents, 'This came from the Make row.')
    expect(requests[0].messages).toEqual([
      {
        role: 'user',
        content: `Make an effect preset: a dark echo\n\n<from-the-page>\nThis came from the Make row.\n</from-the-page>\n\n<session>\n${session}\n</session>`,
      },
    ])
    // The next message, with nothing added, is the words and the session as before.
    await chat.ask('Darker', never(), noEvents)
    expect(requests[1].messages[2]).toEqual({ role: 'user', content: `Darker\n\n<session>\n${JSON.stringify(describeState(host))}\n</session>` })
    // An empty brief adds nothing.
    await chat.ask('Darker still', never(), noEvents, '')
    expect((requests[2].messages[4] as { content: string }).content).not.toContain('<from-the-page>')
  })

  it('carries what the page adds while the page is still opening, too', async () => {
    const { send, requests } = fakeSend(says('Hello.'))
    const chat = new AgentChat({ host: () => null, send })
    await chat.ask('Make a sample: rain', never(), noEvents, 'From Make.')
    expect(requests[0].messages).toEqual([
      { role: 'user', content: 'Make a sample: rain\n\n<from-the-page>\nFrom Make.\n</from-the-page>' },
    ])
  })

  it('sends the words alone while the page is still opening', async () => {
    const { send, requests } = fakeSend(says('Hello.'))
    const chat = new AgentChat({ host: () => null, send })
    await chat.ask('Hello', never(), noEvents)
    expect(requests[0].messages).toEqual([{ role: 'user', content: 'Hello' }])
  })

  it('runs the tool the model asks for and sends its result back under the call’s id', async () => {
    const host = createTestHost()
    const seen = toolCalls()
    const { send, requests } = fakeSend(asks(call('call_1', 'get_state')), says('Nothing is painted yet.'))
    const chat = new AgentChat({ host: () => host, send })

    await expect(chat.ask('What is on the timeline?', never(), noEvents)).resolves.toBe('answered')
    expect(send).toHaveBeenCalledTimes(2)
    expect(requests[1].messages).toHaveLength(3)
    expect(requests[1].messages[1]).toEqual({
      role: 'assistant',
      tool_calls: [{ id: 'call_1', name: 'get_state', arguments: {} }],
    })
    expect(requests[1].messages[2]).toEqual({
      role: 'tool',
      tool_call_id: 'call_1',
      content: JSON.stringify(describeState(host)),
    })
    expect(chat.messages).toHaveLength(4)
    expect(chat.messages[3]).toEqual({ role: 'assistant', content: 'Nothing is painted yet.' })
    expect(chat.unanswered).toBe(false)

    // The call went through the one path every caller takes, as the window's own.
    expect(seen).toHaveLength(1)
    expect(seen[0]).toMatchObject({ caller: 'window', tool: 'get_state', arguments: {}, outcome: { ok: true } })
  })

  it('acts on the page as it is when each tool runs', async () => {
    const early = createTestHost()
    const late = createTestHost()
    let page = early
    const { send } = fakeSend(asks(call('call_1', 'set_theme', { theme: 'water' })), says('Done.'))
    const chat = new AgentChat({ host: () => page, send })
    page = late
    await chat.ask('Make it blue', never(), noEvents)
    expect(late.page.scheme).toBe('water')
    expect(early.page.scheme).toBe('graphite')
  })

  it('runs several calls of one message in order, each with its own result', async () => {
    const host = createTestHost()
    const { send, requests } = fakeSend(
      asks(call('call_a', 'set_theme', { theme: 'paper' }), call('call_b', 'set_theme', { theme: 'water' })),
      says('Done.'),
    )
    const chat = new AgentChat({ host: () => host, send })
    await chat.ask('Try the themes', never(), noEvents)
    expect(toolResults(requests[1].messages)).toEqual([
      { role: 'tool', tool_call_id: 'call_a', content: '{"theme":"paper"}' },
      { role: 'tool', tool_call_id: 'call_b', content: '{"theme":"water"}' },
    ])
    expect(host.page.scheme).toBe('water')
  })

  it('puts the model’s message back exactly as it came, with what the provider added to it', async () => {
    const host = createTestHost()
    const message: TurnReply['message'] = {
      role: 'assistant',
      content: 'Let me look.',
      reasoning: { text: 'The person wants to know the theme.', signature: 'sig-1' },
      tool_calls: [{ id: 'call_1', name: 'get_state', arguments: {}, thought_signature: 'opaque-bytes' }],
    }
    const expected = structuredClone(message)
    const { send, requests } = fakeSend({ message }, says('Graphite.'))
    const chat = new AgentChat({ host: () => host, send })
    await chat.ask('Which theme?', never(), noEvents)

    expect(chat.messages[1]).toBe(message)
    expect(message).toEqual(expected)
    expect(requests[1].messages[1]).toEqual(expected)
  })

  it('finds a tool the model was not handed and runs it through use_tool, as that tool', async () => {
    const host = createTestHost()
    const made = toolCalls()
    const events: ChatEvent[] = []
    const { send, requests } = fakeSend(
      asks(call('call_1', 'find_tools', { query: 'colour scheme' })),
      asks(call('call_2', USE_TOOL, { name: 'set_theme', arguments: { theme: 'paper' } })),
      says('The page is paper now.'),
    )
    const chat = new AgentChat({ host: () => host, send })
    await expect(chat.ask('Make it paper', never(), (event) => events.push(event))).resolves.toBe('answered')

    // What it was sent has no set_theme in it; what find_tools answered has all of it.
    expect(requests[0].tools.some((tool) => tool.name === 'set_theme')).toBe(false)
    const [found] = toolResults(requests[1].messages)
    expect(JSON.parse(found.content).tools[0]).toMatchObject({ name: 'set_theme', arguments: { type: 'object' } })

    expect(toolResults(requests[2].messages)[1]).toEqual({
      role: 'tool',
      tool_call_id: 'call_2',
      content: '{"theme":"paper"}',
    })
    expect(host.page.scheme).toBe('paper')
    // The model's own message goes back as it made it; the window is told the tool that ran.
    expect(requests[2].messages[3]).toMatchObject({ tool_calls: [{ id: 'call_2', name: USE_TOOL }] })
    expect(made.map((activity) => activity.tool)).toEqual(['find_tools', 'set_theme'])
    expect(events.filter((event) => event.type === 'calls').map((event) => event.calls)).toEqual([
      [{ id: 'call_1', name: 'find_tools', arguments: { query: 'colour scheme' } }],
      [{ id: 'call_2', name: 'set_theme', arguments: { theme: 'paper' } }],
    ])
  })

  it('tells the model when a tool fails and goes on', async () => {
    const host = createTestHost()
    const { send, requests } = fakeSend(
      asks(call('call_1', 'set_theme', { theme: 'neon' }), call('call_2', 'paint_it_black')),
      asks(call('call_3', 'set_theme', { theme: 'paper' })),
      says('Paper it is.'),
    )
    const chat = new AgentChat({ host: () => host, send })
    await expect(chat.ask('Brighter', never(), noEvents)).resolves.toBe('answered')

    const [unfit, unknown] = toolResults(requests[1].messages)
    expect(unfit.tool_call_id).toBe('call_1')
    expect(Object.keys(JSON.parse(unfit.content))).toEqual(['error'])
    expect(JSON.parse(unfit.content).error).toContain('Those arguments do not fit set_theme')
    expect(unknown.tool_call_id).toBe('call_2')
    expect(JSON.parse(unknown.content).error).toContain('There is no tool "paint_it_black"')

    expect(toolResults(requests[2].messages)[2]).toEqual({
      role: 'tool',
      tool_call_id: 'call_3',
      content: '{"theme":"paper"}',
    })
    expect(host.page.scheme).toBe('paper')
  })

  it('tells the model the page is still opening when a tool is asked for before there is one', async () => {
    const { send, requests } = fakeSend(asks(call('call_1', 'get_state')), says('One moment.'))
    const chat = new AgentChat({ host: () => null, send })
    await chat.ask('What is there?', never(), noEvents)
    expect(toolResults(requests[1].messages)).toEqual([
      {
        role: 'tool',
        tool_call_id: 'call_1',
        content: JSON.stringify({ error: 'Ambient Town is still opening. Try again in a moment.' }),
      },
    ])
  })

  it('cuts a long tool result at the limit and says so', async () => {
    const library = Array.from({ length: 200 }, (_, index) => ({
      id: index + 1,
      name: `Field recording ${index + 1} ${'long name '.repeat(40)}`,
      url: `/samples/${index + 1}.wav`,
    }))
    const host = createTestHost({ library })
    const seen = toolCalls()
    const { send, requests } = fakeSend(
      asks(call('call_1', 'list_sounds', { source: 'library', limit: 200 })),
      says('That is a lot.'),
    )
    const chat = new AgentChat({ host: () => host, send })
    await chat.ask('List my library', never(), noEvents)

    const outcome = seen[0].outcome
    const whole = JSON.stringify(outcome.ok ? outcome.result : null)
    expect(whole.length).toBeGreaterThan(MAX_RESULT_CHARS)
    const [result] = toolResults(requests[1].messages)
    const advice = 'Ask for less at a time: filter, or name what you need.'
    expect(result.content).toBe(
      `${whole.slice(0, MAX_RESULT_CHARS)}\n[The result was cut here: it was ${whole.length} characters. ${advice}]`,
    )
  })

  it('cuts a long tool result between two characters, never through one', async () => {
    // A name of characters two units long, wherever the limit falls in it: with one of these two paddings
    // the limit lies in the middle of a character, with the other at its end.
    for (const pad of ['', 'a']) {
      const name = `${pad}${'\u{1F327}'.repeat(MAX_RESULT_CHARS)}`
      const host = createTestHost({ library: [{ id: 1, name, url: '/samples/1.wav' }] })
      const { send, requests } = fakeSend(asks(call('call_1', 'list_sounds', { source: 'library' })), says('Long.'))
      const chat = new AgentChat({ host: () => host, send })
      await chat.ask('List my library', never(), noEvents)

      const [result] = toolResults(requests[1].messages)
      const kept = result.content.slice(0, result.content.indexOf('\n[The result was cut here'))
      expect(kept.length).toBeGreaterThanOrEqual(MAX_RESULT_CHARS - 1)
      expect(kept.length).toBeLessThanOrEqual(MAX_RESULT_CHARS)
      // Half a character is not text: the request would carry a unit no server reads as a letter.
      expect(/[\uD800-\uDBFF]$/.test(kept), `a result cut with the padding "${pad}" ends in half a character`).toBe(false)
    }
  })

  it('leaves a result that fits as it is', async () => {
    const host = createTestHost()
    const { send, requests } = fakeSend(asks(call('call_1', 'get_guide')), says('Read.'))
    const chat = new AgentChat({ host: () => host, send })
    await chat.ask('Read the guide', never(), noEvents)
    expect(toolResults(requests[1].messages)[0].content).toBe(JSON.stringify({ guide: agentGuide() }))
  })

  it('reports what the model said, what it asked for and what it cost, in that order', async () => {
    const host = createTestHost()
    const lookup = call('call_1', 'get_state')
    const { send } = fakeSend(
      {
        message: { role: 'assistant', content: '  Looking.\n', tool_calls: [lookup] },
        usage: { input: 1200, output: 30 },
        model: 'claude-test',
      },
      { message: { role: 'assistant', content: 'Nothing yet.' }, usage: { input: 1300, output: 12 } },
    )
    const chat = new AgentChat({ host: () => host, send })
    const events: ChatEvent[] = []
    await chat.ask('What is there?', never(), (event) => events.push(event))
    expect(events).toEqual([
      { type: 'usage', input: 1200, output: 30, model: 'claude-test' },
      { type: 'text', text: 'Looking.' },
      { type: 'calls', calls: [lookup] },
      { type: 'usage', input: 1300, output: 12, model: null },
      { type: 'text', text: 'Nothing yet.' },
    ])
  })

  it('reports no words for a message that has none, and no cost the server did not give', async () => {
    const host = createTestHost()
    const lookup = call('call_1', 'get_state')
    const { send } = fakeSend(
      { message: { role: 'assistant', content: ' \n', tool_calls: [lookup] } },
      { message: { role: 'assistant' } },
    )
    const chat = new AgentChat({ host: () => host, send })
    const events: ChatEvent[] = []
    await expect(chat.ask('Look', never(), (event) => events.push(event))).resolves.toBe('answered')
    expect(events).toEqual([{ type: 'calls', calls: [lookup] }])
  })

  it('stops when the person presses Stop during a request, with their message still unanswered', async () => {
    const { send } = fakeSend(hangs)
    const chat = new AgentChat({ host: () => null, send })
    const controller = new AbortController()
    const asked = chat.ask('Make a pad', controller.signal, noEvents)
    controller.abort()
    await expect(asked).resolves.toBe('stopped')
    expect(chat.messages).toEqual([{ role: 'user', content: 'Make a pad' }])
    expect(chat.unanswered).toBe(true)
  })

  it('does not keep an answer that arrives after Stop', async () => {
    let answer: (reply: TurnReply) => void = () => {}
    const { send } = fakeSend(() => new Promise<TurnReply>((resolve) => (answer = resolve)))
    const chat = new AgentChat({ host: () => null, send })
    const controller = new AbortController()
    const events: ChatEvent[] = []
    const asked = chat.ask('Make a pad', controller.signal, (event) => events.push(event))
    controller.abort()
    answer(says('Too late.', { usage: { input: 1, output: 1 } }))
    await expect(asked).resolves.toBe('stopped')
    expect(chat.messages).toHaveLength(1)
    expect(events).toEqual([])
  })

  it('sends nothing when it was stopped before it began', async () => {
    const { send } = fakeSend(says('Never sent.'))
    const chat = new AgentChat({ host: () => null, send })
    const controller = new AbortController()
    controller.abort()
    await expect(chat.ask('Hello', controller.signal, noEvents)).resolves.toBe('stopped')
    expect(send).not.toHaveBeenCalled()
    expect(chat.unanswered).toBe(true)
  })

  it('gives every call a result when Stop comes between tool calls, and picks up from there', async () => {
    const host = createTestHost()
    const controller = new AbortController()
    stopListening = onToolActivity(() => controller.abort())
    const { send, requests } = fakeSend(
      asks(
        call('call_1', 'set_theme', { theme: 'paper' }),
        call('call_2', 'set_theme', { theme: 'water' }),
        call('call_3', 'get_state'),
      ),
      says('Paper it is.'),
    )
    const chat = new AgentChat({ host: () => host, send })

    await expect(chat.ask('Try the themes', controller.signal, noEvents)).resolves.toBe('stopped')
    expect(send).toHaveBeenCalledTimes(1)
    const notRun = JSON.stringify({ error: 'Not run: the person pressed Stop.' })
    expect(toolResults(chat.messages)).toEqual([
      { role: 'tool', tool_call_id: 'call_1', content: '{"theme":"paper"}' },
      { role: 'tool', tool_call_id: 'call_2', content: notRun },
      { role: 'tool', tool_call_id: 'call_3', content: notRun },
    ])
    // The second theme was never set.
    expect(host.page.scheme).toBe('paper')
    expect(chat.unanswered).toBe(true)

    stopListening()
    await expect(chat.resume(never(), noEvents)).resolves.toBe('answered')
    expect(requests[1].messages).toHaveLength(5)
    expect(requests[1].messages.filter((message) => message.role === 'user')).toHaveLength(1)
    expect(chat.unanswered).toBe(false)
  })

  it('stops while a tool still waits for the person, and does not wait with it', async () => {
    const host = createTestHost()
    const listed = await runTool(host, 'list_sounds', { source: 'factory' }, 'script')
    if (!listed.ok) throw new Error(listed.error)
    const [sound] = (listed.result as { sounds: { soundId: number }[] }).sounds
    const strokes = [{ soundId: sound.soundId, startSec: 0, durationSec: 2 }]
    const proposed = await runTool(host, 'propose_strokes', { strokes }, 'script')
    if (!proposed.ok) throw new Error(proposed.error)
    const waiting = () => host.proposals.snapshot.waiting.map((proposal) => proposal.id)
    expect(waiting()).toHaveLength(1)

    const controller = new AbortController()
    const { send, requests } = fakeSend(
      asks(call('call_1', 'list_proposals', { waitSec: 120 }), call('call_2', 'set_theme', { theme: 'paper' })),
      says('Still one waiting.'),
    )
    const chat = new AgentChat({ host: () => host, send, stopGraceMs: 50 })
    const asked = chat.ask('What did I keep?', controller.signal, (event) => {
      // The person presses Stop a moment into the wait.
      if (event.type === 'calls') setTimeout(() => controller.abort(), 20)
    })
    const stillWaiting = new Promise<'still waiting'>((resolve) => setTimeout(() => resolve('still waiting'), 4000))
    try {
      await expect(Promise.race([asked, stillWaiting])).resolves.toBe('stopped')
      // Both calls have a result, and neither says a thing that did not happen.
      const [left, notRun] = toolResults(chat.messages)
      expect(left.tool_call_id).toBe('call_1')
      expect(JSON.parse(left.content).error).toMatch(/pressed Stop while this ran/)
      expect(notRun).toEqual({
        role: 'tool',
        tool_call_id: 'call_2',
        content: JSON.stringify({ error: 'Not run: the person pressed Stop.' }),
      })
      expect(host.page.scheme).toBe('graphite')
      expect(chat.unanswered).toBe(true)
    } finally {
      // The wait the tool is still in ends with the person's answer.
      host.dropProposals(waiting(), 'person')
      await asked
    }

    // What the tool comes back with later is not put into the conversation.
    await new Promise((resolve) => setTimeout(resolve, 20))
    expect(toolResults(chat.messages)).toHaveLength(2)
    await expect(chat.resume(never(), noEvents)).resolves.toBe('answered')
    expect(requests[1].messages.map((message) => message.role)).toEqual(['user', 'assistant', 'tool', 'tool'])
  })

  it('gives a tool that is nearly done the moment it needs after Stop, and keeps what it says', async () => {
    expect(STOP_GRACE_MS).toBeGreaterThanOrEqual(1_000)
    const host = createTestHost()
    const settle = host.settle
    // A tool that is still at work when Stop comes, and done well inside the wait Stop allows it.
    host.settle = async () => {
      await new Promise((resolve) => setTimeout(resolve, 40))
      await settle()
    }
    const controller = new AbortController()
    const { send } = fakeSend(asks(call('call_1', 'set_theme', { theme: 'paper' })), says('Paper it is.'))
    const chat = new AgentChat({ host: () => host, send })
    const asked = chat.ask('Brighter', controller.signal, (event) => {
      if (event.type === 'calls') setTimeout(() => controller.abort(), 5)
    })
    await expect(asked).resolves.toBe('stopped')
    expect(toolResults(chat.messages)).toEqual([{ role: 'tool', tool_call_id: 'call_1', content: '{"theme":"paper"}' }])
  })

  it('rejects with what went wrong, and resume asks again without the person repeating themselves', async () => {
    const failure = new ChatError('The agent has no API key.', 503)
    const { send, requests } = fakeSend(() => Promise.reject(failure), says('Here now.'))
    const chat = new AgentChat({ host: () => null, send })

    await expect(chat.ask('Are you there?', never(), noEvents)).rejects.toBe(failure)
    expect(chat.messages).toEqual([{ role: 'user', content: 'Are you there?' }])
    expect(chat.unanswered).toBe(true)

    await expect(chat.resume(never(), noEvents)).resolves.toBe('answered')
    expect(requests[1].messages).toEqual([{ role: 'user', content: 'Are you there?' }])
    expect(chat.messages).toEqual([
      { role: 'user', content: 'Are you there?' },
      { role: 'assistant', content: 'Here now.' },
    ])
    expect(chat.unanswered).toBe(false)
  })

  it('keeps the tool results it has when a later request fails', async () => {
    const host = createTestHost()
    const { send, requests } = fakeSend(
      asks(call('call_1', 'set_theme', { theme: 'paper' })),
      () => Promise.reject(new Error('The connection dropped.')),
      says('Paper it is.'),
    )
    const chat = new AgentChat({ host: () => host, send })
    await expect(chat.ask('Brighter', never(), noEvents)).rejects.toThrow('The connection dropped.')
    expect(chat.unanswered).toBe(true)

    await expect(chat.resume(never(), noEvents)).resolves.toBe('answered')
    // The same three messages go again: the tool is not run twice.
    expect(requests[2].messages).toEqual(requests[1].messages)
    expect(toolResults(chat.messages)).toHaveLength(1)
  })

  it('pauses a model that is still calling tools after the steps it is allowed', async () => {
    const host = createTestHost()
    let round = 0
    const { send } = fakeSend(() => asks(call(`call_${(round += 1)}`, 'get_state')))
    const chat = new AgentChat({ host: () => host, send, maxSteps: 3 })

    await expect(chat.ask('Keep looking', never(), noEvents)).resolves.toBe('out-of-steps')
    expect(send).toHaveBeenCalledTimes(3)
    expect(chat.messages).toHaveLength(7)
    expect(toolResults(chat.messages).map((message) => message.tool_call_id)).toEqual([
      'call_1',
      'call_2',
      'call_3',
    ])
    // The next request can go as it is: "carry on" picks the work back up.
    expect(chat.unanswered).toBe(true)
  })

  it('allows forty steps unless told otherwise', async () => {
    expect(MAX_STEPS).toBe(40)
    let round = 0
    const { send } = fakeSend(() => asks(call(`call_${(round += 1)}`, 'get_state')))
    const chat = new AgentChat({ host: () => null, send })
    await expect(chat.ask('Keep looking', never(), noEvents)).resolves.toBe('out-of-steps')
    expect(send).toHaveBeenCalledTimes(MAX_STEPS)
  })

  it('says so when the answer was cut off at the model’s length limit', async () => {
    const { send } = fakeSend(says('It starts with a long', { finish_reason: 'max_tokens' }))
    const chat = new AgentChat({ host: () => null, send })
    await expect(chat.ask('Tell me everything', never(), noEvents)).resolves.toBe('cut-short')
    expect(chat.messages[1]).toEqual({ role: 'assistant', content: 'It starts with a long' })
    expect(chat.unanswered).toBe(false)
  })

  it('does not run tool calls that came with an answer cut off at the length limit', async () => {
    const host = createTestHost()
    const seen = toolCalls()
    const events: ChatEvent[] = []
    // The last call of a message cut off there is half a call: its arguments stop where the answer did.
    const { send, requests } = fakeSend(
      {
        message: {
          role: 'assistant',
          content: 'Paper, then back three steps.',
          tool_calls: [call('call_1', 'set_theme', { theme: 'paper' }), call('call_2', 'undo')],
        },
        finish_reason: 'max_tokens',
      },
      says('Shorter this time.'),
    )
    const chat = new AgentChat({ host: () => host, send })

    await expect(chat.ask('Brighter', never(), (event) => events.push(event))).resolves.toBe('cut-short')
    expect(send).toHaveBeenCalledTimes(1)
    expect(seen).toEqual([])
    expect(host.page.scheme).toBe('graphite')
    expect(events.some((event) => event.type === 'calls')).toBe(false)
    // Each call still has a result, so the conversation can go on, and the model reads that nothing ran.
    const results = toolResults(chat.messages)
    expect(results.map((result) => result.tool_call_id)).toEqual(['call_1', 'call_2'])
    for (const result of results) expect(JSON.parse(result.content).error).toMatch(/^Not run: .*cut off/)

    await expect(chat.ask('Go on', never(), noEvents)).resolves.toBe('answered')
    expect(requests[1].messages.map((message) => message.role)).toEqual(['user', 'assistant', 'tool', 'tool', 'user'])
  })

  it('takes any other reason for finishing as an answer', async () => {
    const { send } = fakeSend(says('Done.', { finish_reason: 'stop' }))
    const chat = new AgentChat({ host: () => null, send })
    await expect(chat.ask('Hello', never(), noEvents)).resolves.toBe('answered')
  })

  it('forgets the conversation on reset', async () => {
    const { send, requests } = fakeSend(says('Yes.'))
    const chat = new AgentChat({ host: () => null, send })
    await chat.ask('First', never(), noEvents)
    chat.reset()
    expect(chat.messages).toEqual([])
    expect(chat.unanswered).toBe(false)

    await chat.ask('Second', never(), noEvents)
    expect(requests[1].messages).toEqual([{ role: 'user', content: 'Second' }])
  })

  it('leaves the new conversation empty when it is reset while a tool of the old one runs', async () => {
    const host = createTestHost()
    const controller = new AbortController()
    const { send, requests } = fakeSend(
      asks(call('call_1', 'set_theme', { theme: 'paper' }), call('call_2', 'get_state')),
      says('Hello.'),
    )
    const chat = new AgentChat({ host: () => host, send })
    // What New does in the agent window, while the first tool is still at work.
    stopListening = onToolActivity(() => {
      controller.abort()
      chat.reset()
    })

    await expect(chat.ask('Brighter', controller.signal, noEvents)).resolves.toBe('stopped')
    expect(chat.messages).toEqual([])
    expect(chat.unanswered).toBe(false)

    stopListening()
    await chat.ask('Hello', never(), noEvents)
    expect(requests[1].messages.map((message) => message.role)).toEqual(['user'])
  })

  it('does not put an answer to the old conversation into the new one', async () => {
    let answer: (reply: TurnReply) => void = () => {}
    const { send } = fakeSend(() => new Promise<TurnReply>((resolve) => (answer = resolve)))
    const chat = new AgentChat({ host: () => null, send })
    const asked = chat.ask('First', never(), noEvents)
    chat.reset()
    answer(says('An answer to First.'))
    await asked
    expect(chat.messages).toEqual([])
  })

  it('lets the oldest whole exchanges go once the conversation is longer than the server takes', async () => {
    const { send, requests } = fakeSend(asks(call('call_1', 'get_state')), says('Yes.'))
    const chat = new AgentChat({ host: () => null, send })
    const lastSent = () => requests[requests.length - 1].messages

    // The first exchange is four messages long: the person, the call, its result, the answer.
    await chat.ask('Message 1', never(), noEvents)
    expect(chat.messages.map((message) => message.role)).toEqual(['user', 'assistant', 'tool', 'assistant'])
    for (let n = 2; chat.messages.length < MAX_MESSAGES; n += 1) {
      await chat.ask(`Message ${n}`, never(), noEvents)
    }
    // At the limit nothing has gone yet.
    expect(chat.messages).toHaveLength(MAX_MESSAGES)
    expect(lastSent()[0]).toEqual({ role: 'user', content: 'Message 1' })

    await chat.ask('One more', never(), noEvents)
    const sent = lastSent()
    expect(sent).toHaveLength(MAX_MESSAGES - 3)
    expect(sent[0]).toEqual({ role: 'user', content: 'Message 2' })
    expect(sent[sent.length - 1]).toEqual({ role: 'user', content: 'One more' })
    // The call and its result went with the message that led to them.
    expect(toolResults(sent)).toEqual([])
    expect(sent.some((message) => message.role === 'assistant' && message.tool_calls)).toBe(false)
    expect(chat.messages).toHaveLength(MAX_MESSAGES - 2)
  })

  it('never cuts the exchange in progress, however long it grows', async () => {
    let round = 0
    const rounds = 39
    const { send, requests } = fakeSend(says('Earlier answer.'), () => {
      round += 1
      if (round > rounds) return says('Done.')
      return asks(...[1, 2, 3, 4].map((n) => call(`call_${round}_${n}`, 'get_state')))
    })
    const chat = new AgentChat({ host: () => null, send })
    await chat.ask('Earlier', never(), noEvents)
    await expect(chat.ask('A long job', never(), noEvents)).resolves.toBe('answered')

    const longest = requests[requests.length - 1].messages
    expect(longest.length).toBeGreaterThan(MAX_MESSAGES)
    // The earlier exchange went; the long one is whole, from the person's message on.
    expect(longest[0]).toEqual({ role: 'user', content: 'A long job' })
    expect(longest).toHaveLength(1 + rounds * 5)
    expect(longest.filter((message) => message.role === 'user')).toHaveLength(1)
    expect(toolResults(longest)).toHaveLength(rounds * 4)
  })

  it('lets old exchanges go by size as well as by count', async () => {
    const { send, requests } = fakeSend(says('Yes.'))
    const chat = new AgentChat({ host: () => null, send })
    const long = 'x'.repeat(MAX_REQUEST_CHARS)
    await chat.ask(long, never(), noEvents)
    // On its own it is the exchange in progress, and is sent whole.
    expect(requests[0].messages).toEqual([{ role: 'user', content: long }])

    await chat.ask('Short', never(), noEvents)
    expect(requests[1].messages).toEqual([{ role: 'user', content: 'Short' }])
    expect(chat.messages).toHaveLength(2)
  })
})

describe('sendTurn', () => {
  const request: TurnRequest = {
    context: 'The guide.',
    tools: [{ name: 'get_state', description: 'Reads the session.', input_schema: { type: 'object' } }],
    messages: [{ role: 'user', content: 'Hello' }],
  }

  /** The page's head, as far as the request looks into it. */
  function stubPage(token: string | null) {
    vi.stubGlobal('document', {
      querySelector: (selector: string) =>
        selector === 'meta[name="csrf-token"]' && token !== null ? { content: token } : null,
    })
  }

  function stubFetch(answer: () => Response | Promise<Response>) {
    const fetch = vi.fn<typeof globalThis.fetch>(async () => answer())
    vi.stubGlobal('fetch', fetch)
    return fetch
  }

  const json = (body: unknown, status = 200) =>
    new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })

  afterEach(() => {
    vi.unstubAllGlobals()
  })

  it('posts the request as JSON to the Rails app with the page’s CSRF token', async () => {
    stubPage('token-from-the-page')
    const reply: TurnReply = {
      message: { role: 'assistant', content: 'Hello.' },
      usage: { input: 10, output: 2 },
      model: 'claude-test',
    }
    const fetch = stubFetch(() => json(reply))
    const controller = new AbortController()

    await expect(sendTurn(request, controller.signal)).resolves.toEqual(reply)
    expect(fetch).toHaveBeenCalledTimes(1)
    const [path, init] = fetch.mock.calls[0]
    expect(path).toBe(AGENT_TURNS_PATH)
    expect(path).toBe('/agent/turns')
    expect(init).toEqual({
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Accept: 'application/json',
        'X-CSRF-Token': 'token-from-the-page',
      },
      credentials: 'same-origin',
      body: JSON.stringify(request),
      signal: controller.signal,
    })
    expect(JSON.parse(init!.body as string)).toEqual(request)
  })

  it('sends an empty token when the page has none', async () => {
    stubPage(null)
    const fetch = stubFetch(() => json({ message: { role: 'assistant', content: 'Hello.' } }))
    await sendTurn(request, never())
    expect((fetch.mock.calls[0][1]!.headers as Record<string, string>)['X-CSRF-Token']).toBe('')
  })

  it('turns a refusal into a ChatError with the server’s words and status', async () => {
    stubPage('token')
    stubFetch(() => json({ error: 'The agent has no API key. Set ANTHROPIC_API_KEY.' }, 503))
    const failure = await sendTurn(request, never()).catch((error: unknown) => error)
    expect(failure).toBeInstanceOf(ChatError)
    expect(failure).toMatchObject({
      name: 'ChatError',
      message: 'The agent has no API key. Set ANTHROPIC_API_KEY.',
      status: 503,
    })
  })

  it('names the status when a refusal has no words', async () => {
    stubPage('token')
    stubFetch(() => new Response('<h1>Internal Server Error</h1>', { status: 500 }))
    const failure = await sendTurn(request, never()).catch((error: unknown) => error)
    expect(failure).toBeInstanceOf(ChatError)
    expect(failure).toMatchObject({ message: 'The server answered 500 and no message.', status: 500 })
  })

  it('refuses a reply that is OK and has no message in it', async () => {
    stubPage('token')
    stubFetch(() => json({ usage: { input: 1, output: 1 } }))
    const failure = await sendTurn(request, never()).catch((error: unknown) => error)
    expect(failure).toBeInstanceOf(ChatError)
    expect(failure).toMatchObject({ message: 'The server answered 200 and no message.', status: 200 })
  })

  it('turns a network failure into a ChatError with status 0', async () => {
    stubPage('token')
    stubFetch(() => Promise.reject(new TypeError('Failed to fetch')))
    const failure = await sendTurn(request, never()).catch((error: unknown) => error)
    expect(failure).toBeInstanceOf(ChatError)
    expect(failure).toMatchObject({
      message: 'The server could not be reached. Check the connection and try again.',
      status: 0,
    })
  })

  it('lets the abort through as it is when the person pressed Stop', async () => {
    stubPage('token')
    const aborted = new DOMException('The request was aborted.', 'AbortError')
    stubFetch(() => Promise.reject(aborted))
    const controller = new AbortController()
    controller.abort()
    await expect(sendTurn(request, controller.signal)).rejects.toBe(aborted)
  })
})
