// @vitest-environment jsdom
//
// The agent's side of the live page: the host its tools act on, the doors for
// outside agents, and the model behind the agent window, with the server
// stood in for by a scripted `send`.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, render, waitFor } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  ChatError,
  MAX_STEPS,
  type SendTurn,
  type TurnReply,
  type TurnRequest,
  type WireMessage,
  type WireToolCall,
} from '@/agent/chat'
import type { AgentHost } from '@/agent/host'
import { runTool } from '@/agent/run'
import { createTestHost, memoryStorage } from '@/agent/testing'
import { describeState } from '@/agent/tools/session'
import {
  AGENT_WINDOW_KEY,
  useAgent,
  type Agent,
  type AgentServer,
  type TranscriptEntry,
} from '@/pages/live/use-agent'

afterEach(() => {
  cleanup()
  vi.useRealTimers()
})

type Reply = TurnReply | ((request: TurnRequest, signal: AbortSignal) => TurnReply | Promise<TurnReply>)

/** The server, scripted: each request gets the next reply, and the last one again once they run out. */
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

const call = (id: string, name: string, args: Record<string, unknown> = {}): WireToolCall => ({
  id,
  name,
  arguments: args,
})

/** A request that waits until it is stopped, as `fetch` does. */
const hangs: Reply = (_request, signal) =>
  new Promise<TurnReply>((_resolve, reject) => {
    signal.addEventListener('abort', () => reject(new DOMException('The request was aborted.', 'AbortError')))
  })

interface HarnessProps {
  page: AgentHost | null
  server: AgentServer | null
  storage: StorageLike | null
  send: SendTurn
  onRender: (agent: Agent) => void
}

/** The live page, as far as the agent is concerned: it hands over its host on every render. */
function Harness({ page, server, storage, send, onRender }: HarnessProps) {
  const agent = useAgent({ server, storage, send })
  agent.pageRef.current = page
  onRender(agent)
  return null
}

interface SetupOptions {
  page?: AgentHost | null
  server?: AgentServer | null
  storage?: StorageLike | null
  send?: SendTurn
}

function setup({
  page = createTestHost(),
  server = { available: true, model: 'claude-test' },
  storage = null,
  send = fakeSend(says('Done.')).send,
}: SetupOptions = {}) {
  let latest: Agent | null = null
  const harness = (shown: AgentHost | null) => (
    <Harness page={shown} server={server} storage={storage} send={send} onRender={(agent) => (latest = agent)} />
  )
  const view = render(harness(page))
  const mounted = {
    get agent(): Agent {
      return latest!
    },
    get model() {
      return latest!.window
    },
    /** The page renders again, with the host it has by then. */
    showPage: (next: AgentHost | null) => view.rerender(harness(next)),
    unmount: view.unmount,
    /** Sends a message and waits until the agent is done with it. */
    async say(text: string) {
      act(() => mounted.model.send(text))
      await waitFor(() => expect(mounted.model.busy).toBe(false))
    },
  }
  return mounted
}

/** A transcript without its row ids and with each tool call cut down to what the row shows. */
function rows(entries: readonly TranscriptEntry[]) {
  return entries.map((entry) =>
    entry.kind === 'tool'
      ? { kind: 'tool', tool: entry.activity.tool, caller: entry.activity.caller, ok: entry.activity.outcome.ok }
      : entry.kind === 'note'
        ? { kind: 'note', text: entry.text, tone: entry.tone }
        : { kind: entry.kind, text: entry.text },
  )
}

describe('useAgent: the agent window', () => {
  it('starts with an empty conversation and says what the server is', () => {
    const server = { available: false, model: 'claude-test' }
    const page = setup({ server })
    expect(page.model).toMatchObject({
      open: false,
      server,
      entries: [],
      busy: false,
      canResume: false,
      usage: { input: 0, output: 0 },
    })
    expect(setup({ server: null }).model.server).toBeNull()
  })

  it('adds what the person said, what the agent said and each tool call as rows', async () => {
    const host = createTestHost()
    const { send, requests } = fakeSend(
      {
        message: {
          role: 'assistant',
          content: 'Looking.',
          tool_calls: [call('call_1', 'set_theme', { theme: 'paper' })],
        },
        usage: { input: 100, output: 10 },
      },
      says('It is paper now.', { usage: { input: 120, output: 8 } }),
    )
    const page = setup({ page: host, send })

    act(() => page.model.send('  Make it light  '))
    expect(page.model.busy).toBe(true)
    expect(rows(page.model.entries)).toEqual([{ kind: 'person', text: 'Make it light' }])

    await waitFor(() => expect(page.model.busy).toBe(false))
    expect(rows(page.model.entries)).toEqual([
      { kind: 'person', text: 'Make it light' },
      { kind: 'agent', text: 'Looking.' },
      { kind: 'tool', tool: 'set_theme', caller: 'window', ok: true },
      { kind: 'agent', text: 'It is paper now.' },
    ])
    const ids = page.model.entries.map((entry) => entry.id)
    expect(new Set(ids).size).toBe(ids.length)
    expect([...ids].sort((a, b) => a - b)).toEqual(ids)

    expect(host.page.scheme).toBe('paper')
    expect(page.model.usage).toEqual({ input: 220, output: 18 })
    expect(page.model.canResume).toBe(false)
    // The words go trimmed, with the session under them.
    expect(requests[0].messages).toHaveLength(1)
    expect((requests[0].messages[0] as { content: string }).content.startsWith('Make it light\n\n<session>\n')).toBe(
      true,
    )
  })

  it('carries the conversation on from one message to the next', async () => {
    const { send, requests } = fakeSend(says('A pad.'), says('A bell.'))
    const page = setup({ page: null, send })
    await page.say('First')
    await page.say('Second')
    expect(requests[1].messages).toEqual([
      { role: 'user', content: 'First' },
      { role: 'assistant', content: 'A pad.' },
      { role: 'user', content: 'Second' },
    ])
    expect(rows(page.model.entries).map((row) => row.kind)).toEqual(['person', 'agent', 'person', 'agent'])
  })

  it('ignores a message with no words, and one sent while the agent is still working', async () => {
    const { send } = fakeSend(hangs)
    const page = setup({ send })
    act(() => page.model.send('   '))
    expect(page.model.entries).toEqual([])
    expect(page.model.busy).toBe(false)
    expect(send).not.toHaveBeenCalled()

    act(() => page.model.send('Make a pad'))
    act(() => page.model.send('And a bell'))
    expect(rows(page.model.entries)).toEqual([{ kind: 'person', text: 'Make a pad' }])
    expect(send).toHaveBeenCalledTimes(1)

    act(() => page.model.stop())
    await waitFor(() => expect(page.model.busy).toBe(false))
  })

  it('shows a tool call made from outside the window as a row too', async () => {
    const host = createTestHost()
    const page = setup({ page: host })

    await act(async () => {
      await runTool(host, 'get_state', {}, 'webmcp')
    })
    await act(async () => {
      await window.ambientLive!.call('set_theme', { theme: 'water' })
    })
    await act(async () => {
      await window.ambientLive!.call('set_theme', { theme: 'neon' })
    })
    expect(rows(page.model.entries)).toEqual([
      { kind: 'tool', tool: 'get_state', caller: 'webmcp', ok: true },
      { kind: 'tool', tool: 'set_theme', caller: 'script', ok: true },
      { kind: 'tool', tool: 'set_theme', caller: 'script', ok: false },
    ])
    const [, done] = page.model.entries
    expect(done.kind === 'tool' && done.activity.arguments).toEqual({ theme: 'water' })
    expect(host.page.scheme).toBe('water')
    // An outside agent's calls are not the window's conversation.
    expect(page.model.busy).toBe(false)
    expect(page.model.canResume).toBe(false)
  })

  it('keeps the last four hundred rows of a long session', async () => {
    const page = setup({ page: null })
    await act(async () => {
      for (let n = 0; n < 405; n += 1) await runTool(null, 'get_state', {}, 'script')
    })
    expect(page.model.entries).toHaveLength(400)
    expect(page.model.entries[0].id).toBe(6)
    expect(page.model.entries[399].id).toBe(405)
  })

  it('turns an error from the server into a note and offers to try again', async () => {
    const { send, requests } = fakeSend(
      () => Promise.reject(new ChatError('The agent has no API key. Set ANTHROPIC_API_KEY.', 503)),
      says('Here now.'),
    )
    const page = setup({ page: null, send })
    await page.say('Are you there?')
    expect(rows(page.model.entries)).toEqual([
      { kind: 'person', text: 'Are you there?' },
      { kind: 'note', text: 'The agent has no API key. Set ANTHROPIC_API_KEY.', tone: 'error' },
    ])
    expect(page.model.canResume).toBe(true)

    act(() => page.model.resume())
    expect(page.model.busy).toBe(true)
    expect(page.model.canResume).toBe(false)
    await waitFor(() => expect(page.model.busy).toBe(false))
    // The person is not made to say it again, and it is not sent twice.
    expect(requests[1].messages).toEqual([{ role: 'user', content: 'Are you there?' }])
    expect(rows(page.model.entries)).toEqual([
      { kind: 'person', text: 'Are you there?' },
      { kind: 'note', text: 'The agent has no API key. Set ANTHROPIC_API_KEY.', tone: 'error' },
      { kind: 'agent', text: 'Here now.' },
    ])
    expect(page.model.canResume).toBe(false)
  })

  it('says something went wrong for a failure that is not the server’s own words', async () => {
    const { send } = fakeSend(
      () => Promise.reject(new Error('Unexpected end of JSON input')),
      () => Promise.reject('offline'),
    )
    const page = setup({ page: null, send })
    await page.say('Hello')
    act(() => page.model.resume())
    await waitFor(() => expect(page.model.busy).toBe(false))
    expect(rows(page.model.entries).slice(1)).toEqual([
      { kind: 'note', text: 'Something went wrong: Unexpected end of JSON input', tone: 'error' },
      { kind: 'note', text: 'Something went wrong: offline', tone: 'error' },
    ])
    expect(page.model.canResume).toBe(true)
  })

  it('has nothing to try again once the last message was answered', async () => {
    const { send } = fakeSend(says('Done.'))
    const page = setup({ page: null, send })
    await page.say('Hello')
    act(() => page.model.resume())
    expect(page.model.busy).toBe(false)
    expect(send).toHaveBeenCalledTimes(1)
  })

  it('stops the request on Stop, says so, and can pick the message back up', async () => {
    const { send, requests } = fakeSend(hangs, says('A pad it is.'))
    const page = setup({ page: null, send })
    act(() => page.model.send('Make a pad'))
    const signal = send.mock.calls[0][1]
    expect(signal.aborted).toBe(false)

    act(() => page.model.stop())
    expect(signal.aborted).toBe(true)
    await waitFor(() => expect(page.model.busy).toBe(false))
    expect(rows(page.model.entries)).toEqual([
      { kind: 'person', text: 'Make a pad' },
      { kind: 'note', text: 'Stopped.', tone: 'plain' },
    ])
    expect(page.model.canResume).toBe(true)

    act(() => page.model.resume())
    await waitFor(() => expect(page.model.busy).toBe(false))
    expect(requests[1].messages).toEqual([{ role: 'user', content: 'Make a pad' }])
    expect(rows(page.model.entries)[2]).toEqual({ kind: 'agent', text: 'A pad it is.' })
    expect(page.model.canResume).toBe(false)
  })

  it('does nothing on Stop when nothing is running', () => {
    const page = setup()
    act(() => page.model.stop())
    expect(page.model.entries).toEqual([])
    expect(page.model.busy).toBe(false)
  })

  it('notes an answer that was cut off, which there is no trying again for', async () => {
    const { send } = fakeSend(says('It starts with a long', { finish_reason: 'max_tokens' }))
    const page = setup({ page: null, send })
    await page.say('Tell me everything')
    expect(rows(page.model.entries)).toEqual([
      { kind: 'person', text: 'Tell me everything' },
      { kind: 'agent', text: 'It starts with a long' },
      { kind: 'note', text: 'The answer was cut off at the model’s length limit.', tone: 'plain' },
    ])
    expect(page.model.canResume).toBe(false)
  })

  it('notes an agent paused after too many steps, and how to let it go on', async () => {
    let round = 0
    const { send } = fakeSend(() => ({
      message: { role: 'assistant', tool_calls: [call(`call_${(round += 1)}`, 'get_state')] },
    }))
    const page = setup({ send })
    await page.say('Keep looking')
    expect(send).toHaveBeenCalledTimes(MAX_STEPS)
    const transcript = rows(page.model.entries)
    expect(transcript).toHaveLength(MAX_STEPS + 2)
    expect(transcript[transcript.length - 1]).toEqual({
      kind: 'note',
      text: 'The agent was still working after many steps and was paused. Say “carry on” to let it continue.',
      tone: 'plain',
    })
    expect(page.model.canResume).toBe(false)
  })

  it('starts a new conversation on clear: no rows, no cost, nothing to try again, nothing remembered', async () => {
    const { send, requests } = fakeSend(
      says('A pad.', { usage: { input: 100, output: 10 } }),
      () => Promise.reject(new ChatError('The server could not be reached.', 0)),
      says('Hello.'),
    )
    const page = setup({ page: null, send })
    await page.say('First')
    await page.say('Second')
    expect(page.model.entries).toHaveLength(4)
    expect(page.model.canResume).toBe(true)

    act(() => page.model.clear())
    expect(page.model.entries).toEqual([])
    expect(page.model.usage).toEqual({ input: 0, output: 0 })
    expect(page.model.canResume).toBe(false)
    act(() => page.model.resume())
    expect(page.model.busy).toBe(false)

    await page.say('Hello')
    expect(requests[2].messages).toEqual([{ role: 'user', content: 'Hello' }])
    // Row ids go on counting, so a row of the new conversation is never taken for an old one.
    expect(page.model.entries[0].id).toBeGreaterThan(4)
  })

  it('stops the work in hand on clear, and the next message begins afresh', async () => {
    const { send, requests } = fakeSend(hangs, says('Hello.'))
    const page = setup({ page: null, send })
    act(() => page.model.send('Make a pad'))
    act(() => page.model.clear())
    expect(send.mock.calls[0][1].aborted).toBe(true)
    await waitFor(() => expect(page.model.busy).toBe(false))
    expect(page.model.canResume).toBe(false)
    // Nothing of the conversation that was left: no "Stopped." either.
    expect(rows(page.model.entries)).toEqual([])

    await page.say('Hello')
    expect(requests[1].messages).toEqual([{ role: 'user', content: 'Hello' }])
  })

  it('keeps the new conversation clean when clear comes while a tool is running', async () => {
    const host = createTestHost()
    const { send, requests } = fakeSend(
      {
        message: {
          role: 'assistant',
          tool_calls: [call('call_1', 'set_theme', { theme: 'paper' }), call('call_2', 'get_state')],
        },
      },
      says('Hello.'),
    )
    const page = setup({ page: host, send })
    // New is pressed while the first tool is at work.
    host.setScheme = (scheme) => {
      host.page.scheme = scheme
      act(() => page.model.clear())
    }
    await page.say('Brighter')
    expect(page.model.canResume).toBe(false)

    await page.say('Hello')
    expect(requests[1].messages.map((message) => message.role)).toEqual(['user'])
  })

  it('stops the request when the page goes away', () => {
    const { send } = fakeSend(hangs)
    const page = setup({ page: null, send })
    act(() => page.model.send('Make a pad'))
    const signal = send.mock.calls[0][1]
    page.unmount()
    expect(signal.aborted).toBe(true)
  })
})

describe('useAgent: open and closed', () => {
  it('is closed until it has been opened, and remembers which it was', () => {
    const storage = memoryStorage()
    const first = setup({ storage })
    expect(first.model.open).toBe(false)

    act(() => first.model.setOpen(true))
    expect(first.model.open).toBe(true)
    expect(storage.getItem(AGENT_WINDOW_KEY)).toBe('open')
    first.unmount()

    const second = setup({ storage })
    expect(second.model.open).toBe(true)
    act(() => second.model.setOpen(false))
    expect(second.model.open).toBe(false)
    expect(storage.getItem(AGENT_WINDOW_KEY)).toBe('closed')
    second.unmount()

    expect(setup({ storage }).model.open).toBe(false)
  })

  it('opens and closes without storage, and with storage that refuses', () => {
    const none = setup({ storage: null })
    expect(none.model.open).toBe(false)
    act(() => none.model.setOpen(true))
    expect(none.model.open).toBe(true)
    none.unmount()

    const blocked: StorageLike = {
      getItem: () => {
        throw new Error('Storage is blocked')
      },
      setItem: () => {
        throw new Error('Storage is blocked')
      },
      removeItem: () => {},
    }
    const refused = setup({ storage: blocked })
    expect(refused.model.open).toBe(false)
    act(() => refused.model.setOpen(true))
    expect(refused.model.open).toBe(true)
  })
})

describe('useAgent: the host and the doors', () => {
  it('puts window.ambientLive there while the page is up and takes it away after', async () => {
    const host = createTestHost()
    expect(window.ambientLive).toBeUndefined()
    const page = setup({ page: host })
    expect(window.ambientLive).toBeDefined()
    expect(window.ambientLive!.state()).toEqual(describeState(host))
    await expect(window.ambientLive!.call('get_guide')).resolves.toMatchObject({ ok: true })

    page.unmount()
    expect(window.ambientLive).toBeUndefined()
  })

  it('keeps one door open across renders', () => {
    const page = setup()
    const door = window.ambientLive
    page.showPage(createTestHost())
    act(() => page.model.setOpen(true))
    expect(window.ambientLive).toBe(door)
  })

  it('says the app is still opening until the page has handed over its host', async () => {
    const page = setup({ page: null })
    expect(window.ambientLive!.state()).toBeNull()
    let outcome: unknown
    await act(async () => {
      outcome = await window.ambientLive!.call('get_state')
    })
    expect(outcome).toEqual({ ok: false, error: 'Ambient Live is still opening. Try again in a moment.' })
    expect(rows(page.model.entries)).toEqual([{ kind: 'tool', tool: 'get_state', caller: 'script', ok: false }])

    page.showPage(createTestHost())
    expect(window.ambientLive!.state()).not.toBeNull()
  })

  it('acts on the page as it is when a tool is called, not as it was when the door opened', async () => {
    const first = createTestHost()
    const second = createTestHost()
    const page = setup({ page: first })
    await act(async () => {
      await window.ambientLive!.call('set_theme', { theme: 'paper' })
    })
    expect(first.page.scheme).toBe('paper')

    page.showPage(second)
    let outcome: unknown
    await act(async () => {
      outcome = await window.ambientLive!.call('set_theme', { theme: 'water' })
    })
    expect(outcome).toEqual({ ok: true, result: { theme: 'water' } })
    expect(second.page.scheme).toBe('water')
    expect(first.page.scheme).toBe('paper')
    expect(window.ambientLive!.state()).toMatchObject({ view: { theme: 'water' } })
  })

  it('lets the agent in the window act on the page it has by then, too', async () => {
    const first = createTestHost()
    const second = createTestHost()
    const { send } = fakeSend(
      { message: { role: 'assistant', tool_calls: [call('call_1', 'set_theme', { theme: 'paper' })] } },
      says('Done.'),
    )
    const page = setup({ page: first, send })
    page.showPage(second)
    await page.say('Make it light')
    expect(second.page.scheme).toBe('paper')
    expect(first.page.scheme).toBe('graphite')
  })

  it('reads a change back from the page that rendered it, within one tool call', async () => {
    const before = createTestHost()
    const after = createTestHost()
    const page = setup({ page: before })
    // As on the live page: a change is a render away, that render builds the host anew, and a tool waits for it.
    before.settle = () => page.agent.settle()
    after.settle = () => page.agent.settle()
    before.setScheme = (scheme) => {
      after.page.scheme = scheme
      setTimeout(() => page.showPage(after), 0)
    }

    const called = window.ambientLive!.call('set_theme', { theme: 'paper' })
    await waitFor(() => expect(page.model.entries).toHaveLength(1))
    await expect(called).resolves.toEqual({ ok: true, result: { theme: 'paper' } })
    expect(before.page.scheme).toBe('graphite')
  })

  it('settles once the page has rendered again', async () => {
    const host = createTestHost()
    const page = setup({ page: host })
    const settled = vi.fn()
    void page.agent.settle().then(settled)
    await Promise.resolve()
    expect(settled).not.toHaveBeenCalled()

    page.showPage(host)
    await act(async () => {})
    expect(settled).toHaveBeenCalledTimes(1)
  })

  it('settles by itself after a moment when nothing changed and no render comes', async () => {
    vi.useFakeTimers()
    const page = setup()
    const settled = vi.fn()
    void page.agent.settle().then(settled)
    await vi.advanceTimersByTimeAsync(79)
    expect(settled).not.toHaveBeenCalled()
    await vi.advanceTimersByTimeAsync(1)
    expect(settled).toHaveBeenCalledTimes(1)
  })

  it('hands back the same pageRef and settle on every render', () => {
    const page = setup()
    const { pageRef, settle } = page.agent
    page.showPage(createTestHost())
    expect(page.agent.pageRef).toBe(pageRef)
    expect(page.agent.settle).toBe(settle)
  })
})
