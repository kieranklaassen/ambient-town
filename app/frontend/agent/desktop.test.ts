import { afterEach, describe, expect, it, vi } from 'vitest'

import { ChatError, type TurnReply, type TurnRequest } from './chat'
import { desktopSendTurn, findDesktopAgent, type DesktopAgent } from './desktop'

const REQUEST: TurnRequest = { context: 'The guide.', tools: [], messages: [{ role: 'user', content: 'Hello' }] }
const REPLY: TurnReply = { message: { role: 'assistant', content: 'Hello.' }, usage: { input: 3, output: 2 }, model: 'claude-test' }

function shell(turn: DesktopAgent['turn']): DesktopAgent & { stopped: string[] } {
  const stopped: string[] = []
  return {
    key: () => Promise.resolve(null),
    model: () => Promise.resolve(null),
    turn,
    stop: (id) => void stopped.push(id),
    stopped,
  }
}

afterEach(() => {
  vi.unstubAllGlobals()
})

describe('findDesktopAgent', () => {
  it('finds nothing in a browser', () => {
    expect(findDesktopAgent()).toBeNull()
    vi.stubGlobal('ambientLiveDesktop', { platform: 'darwin' })
    expect(findDesktopAgent()).toBeNull()
  })

  it('finds what the desktop app’s preload script set', () => {
    const agent = shell(() => Promise.resolve(null))
    vi.stubGlobal('ambientLiveDesktop', { agent })
    expect(findDesktopAgent()).toBe(agent)
  })

  it('takes nothing that is only half there', () => {
    vi.stubGlobal('ambientLiveDesktop', { agent: { key: () => Promise.resolve(null) } })
    expect(findDesktopAgent()).toBeNull()
    // A shell from before the model could be picked: the page and the shell come as one, so it is not taken either.
    const { model: _model, ...older } = shell(() => Promise.resolve(null))
    vi.stubGlobal('ambientLiveDesktop', { agent: older })
    expect(findDesktopAgent()).toBeNull()
  })
})

describe('desktopSendTurn', () => {
  it('hands the shell the request and the page the model’s message', async () => {
    const turn = vi.fn<DesktopAgent['turn']>(() => Promise.resolve({ reply: REPLY }))
    const send = desktopSendTurn(shell(turn))
    expect(await send(REQUEST, new AbortController().signal)).toBe(REPLY)
    expect(turn).toHaveBeenCalledTimes(1)
    expect(turn.mock.calls[0][1]).toBe(REQUEST)
  })

  it('gives each request an id of its own', async () => {
    const turn = vi.fn<DesktopAgent['turn']>(() => Promise.resolve({ reply: REPLY }))
    const send = desktopSendTurn(shell(turn))
    await send(REQUEST, new AbortController().signal)
    await send(REQUEST, new AbortController().signal)
    expect(turn.mock.calls[0][0]).not.toBe(turn.mock.calls[1][0])
  })

  it('says what the shell said went wrong, in words fit to show', async () => {
    const send = desktopSendTurn(
      shell(() => Promise.resolve({ error: 'Anthropic did not accept the API key.', status: 401 })),
    )
    const failure = await send(REQUEST, new AbortController().signal).catch((error: unknown) => error)
    expect(failure).toBeInstanceOf(ChatError)
    expect(failure).toMatchObject({ message: 'Anthropic did not accept the API key.', status: 401 })
  })

  it('says so when the shell does not answer at all', async () => {
    for (const turn of [() => Promise.resolve(null), () => Promise.reject(new Error('No handler registered'))]) {
      const failure = await desktopSendTurn(shell(turn))(REQUEST, new AbortController().signal).catch(
        (error: unknown) => error,
      )
      expect(failure).toBeInstanceOf(ChatError)
      expect((failure as ChatError).message).toBe('The app could not ask the model. Try again.')
    }
  })

  it('stops the request in the shell when the person presses Stop', async () => {
    let answer: (value: { stopped: true }) => void = () => {}
    const agent = shell(() => new Promise((resolve) => (answer = resolve)))
    const stop = new AbortController()
    const asked = desktopSendTurn(agent)(REQUEST, stop.signal)
    stop.abort()
    expect(agent.stopped).toHaveLength(1)
    answer({ stopped: true })
    await expect(asked).rejects.toMatchObject({ name: 'AbortError' })
  })

  it('asks nothing once it was stopped', async () => {
    const turn = vi.fn<DesktopAgent['turn']>(() => Promise.resolve({ reply: REPLY }))
    const stop = new AbortController()
    stop.abort()
    await expect(desktopSendTurn(shell(turn))(REQUEST, stop.signal)).rejects.toMatchObject({ name: 'AbortError' })
    expect(turn).not.toHaveBeenCalled()
  })
})
