// @vitest-environment jsdom
//
// The desktop app's key for the agent window, as the page holds it: what the
// shell said of it, and what each press asks the shell. The key itself is
// never in the page, so there is none here either.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook, waitFor } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { AgentKeyAction, AgentKeyAnswer, AgentKeyStatus, DesktopAgent } from '@/agent/desktop'
import { refusalNote, useAgentKey } from '@/pages/live/use-agent-key'

afterEach(cleanup)

const NONE: AgentKeyStatus = {
  available: false,
  source: null,
  hint: null,
  automatic: true,
  passed: [],
  model: 'claude-test',
  modelFrom: 'default',
  models: [
    { id: 'claude-test', name: 'Test', note: 'the one the tests ask' },
    { id: 'claude-other', name: 'Other', note: 'another, slower' },
  ],
}
const FOUND: AgentKeyStatus = { ...NONE, available: true, source: 'shell', hint: '…0001' }

/** A shell that answers each ask with what the test queued for it, else with where it stands. */
function shell(first: AgentKeyStatus = NONE) {
  let stands = first
  const answers = new Map<AgentKeyAction, AgentKeyAnswer>()
  const key = vi.fn<DesktopAgent['key']>((action) => {
    const answer = answers.get(action) ?? stands
    const { refused: _refused, failed: _failed, ...status } = answer
    stands = status
    return Promise.resolve(answer)
  })
  // As the shell picks: the model asked from then on, and said to be chosen.
  const model = vi.fn<DesktopAgent['model']>((id) => {
    stands = { ...stands, model: id, modelFrom: 'chosen' }
    return Promise.resolve(stands)
  })
  const agent: DesktopAgent = { key, model, turn: () => Promise.resolve(null), stop: () => {} }
  return { agent, key, model, answers }
}

describe('useAgentKey', () => {
  it('is nothing in a browser: the key is the server’s there', () => {
    const { result } = renderHook(() => useAgentKey(() => null))
    expect(result.current).toEqual({ key: null, server: null, send: undefined })
  })

  it('says it is looking until the shell has looked, and then where the key came from', async () => {
    const { agent, key } = shell(FOUND)
    const { result } = renderHook(() => useAgentKey(() => agent))
    expect(result.current.server).toEqual({ available: false, model: '', key: 'looking' })
    expect(result.current.key?.status).toBeNull()
    expect(typeof result.current.send).toBe('function')

    await waitFor(() => expect(result.current.key?.status).toEqual(FOUND))
    expect(key).toHaveBeenCalledWith('status')
    expect(result.current.server).toEqual({ available: true, model: 'claude-test', key: FOUND })
    expect(result.current.key?.busy).toBe(false)
  })

  it('tells the window there is no key when the shell found none', async () => {
    const { agent } = shell()
    const { result } = renderHook(() => useAgentKey(() => agent))
    await waitFor(() => expect(result.current.server?.key).toEqual(NONE))
    expect(result.current.server?.available).toBe(false)
  })

  it('asks the shell for each press, and shows what it answered', async () => {
    const { agent, key, answers } = shell()
    const { result } = renderHook(() => useAgentKey(() => agent))
    await waitFor(() => expect(result.current.key?.status).not.toBeNull())

    answers.set('manual', { ...NONE, automatic: false })
    await act(() => result.current.key!.setAutomatic(false))
    expect(key).toHaveBeenLastCalledWith('manual')
    expect(result.current.key?.status?.automatic).toBe(false)

    answers.set('automatic', NONE)
    await act(() => result.current.key!.setAutomatic(true))
    expect(key).toHaveBeenLastCalledWith('automatic')

    answers.set('look', FOUND)
    await act(() => result.current.key!.lookAgain())
    expect(key).toHaveBeenLastCalledWith('look')
    expect(result.current.server?.available).toBe(true)

    answers.set('clipboard', { ...FOUND, source: 'given', hint: '…0002', refused: null })
    await act(() => result.current.key!.useClipboard())
    expect(key).toHaveBeenLastCalledWith('clipboard')
    expect(result.current.key?.status).toEqual({ ...FOUND, source: 'given', hint: '…0002' })
    expect(result.current.key?.note).toBeNull()

    answers.set('forget', FOUND)
    await act(() => result.current.key!.forget())
    expect(key).toHaveBeenLastCalledWith('forget')
    expect(result.current.key?.status?.source).toBe('shell')
  })

  it('asks the shell for another model, and tells the window which one answers', async () => {
    const { agent, model } = shell(FOUND)
    const { result } = renderHook(() => useAgentKey(() => agent))
    await waitFor(() => expect(result.current.server?.model).toBe('claude-test'))

    await act(() => result.current.key!.setModel('claude-other'))
    expect(model).toHaveBeenCalledWith('claude-other')
    expect(result.current.key?.status).toEqual({ ...FOUND, model: 'claude-other', modelFrom: 'chosen' })
    expect(result.current.server?.model).toBe('claude-other')
    expect(result.current.key?.busy).toBe(false)
  })

  it('says why the clipboard was not kept, until the next press', async () => {
    const { agent, answers } = shell()
    const { result } = renderHook(() => useAgentKey(() => agent))
    await waitFor(() => expect(result.current.key?.status).not.toBeNull())

    answers.set('clipboard', { ...NONE, refused: 'login' })
    await act(() => result.current.key!.useClipboard())
    expect(result.current.key?.note).toBe('That is a Claude Code login, not an API key. The app does not use it.')
    expect(result.current.key?.status).toEqual(NONE)

    await act(() => result.current.key!.lookAgain())
    expect(result.current.key?.note).toBeNull()
  })

  it('says so when the shell does not answer', async () => {
    const agent: DesktopAgent = {
      key: () => Promise.reject(new Error('gone')),
      model: () => Promise.reject(new Error('gone')),
      turn: () => Promise.resolve(null),
      stop: () => {},
    }
    const { result } = renderHook(() => useAgentKey(() => agent))
    await waitFor(() => expect(result.current.key?.note).toBe('The app did not answer. Try again.'))
    expect(result.current.key?.busy).toBe(false)
  })
})

describe('refusalNote', () => {
  it('has a sentence for each thing that is not a key, and none when the key was kept', () => {
    expect(refusalNote({ refused: null })).toBeNull()
    expect(refusalNote({})).toBeNull()
    expect(refusalNote({ refused: 'admin' })).toBe('That is an admin key. It cannot ask a model anything.')
    expect(refusalNote({ refused: 'nothing' })).toBe(
      'No API key on the clipboard. Copy one that starts with sk-ant- first.',
    )
    expect(refusalNote({ failed: 'EACCES: permission denied' })).toBe(
      'The app could not keep that: EACCES: permission denied',
    )
  })
})
