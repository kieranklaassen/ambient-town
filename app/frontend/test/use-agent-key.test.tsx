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
    const { refused: _refused, failed: _failed, accountFailed: _accountFailed, ...status } = answer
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

  it('asks what the account keeps once someone is signed in, and says nothing of how that went', async () => {
    const { agent, key, answers } = shell(FOUND)
    answers.set('account', { ...FOUND, account: { kept: true, hint: '…0009' } })
    const { result, rerender } = renderHook(({ signedIn }) => useAgentKey(() => agent, signedIn), {
      initialProps: { signedIn: false },
    })
    await waitFor(() => expect(result.current.key?.status).toEqual(FOUND))
    // Signed out, the account is nobody's to ask about.
    expect(key).not.toHaveBeenCalledWith('account')

    rerender({ signedIn: true })
    await waitFor(() => expect(result.current.key?.status?.account).toEqual({ kept: true, hint: '…0009' }))
    expect(key.mock.calls.filter(([action]) => action === 'account')).toHaveLength(1)
    expect(result.current.key?.note).toBeNull()

    // Signed out again: what the account kept is not shown, whatever the shell still holds.
    rerender({ signedIn: false })
    expect(result.current.key?.status?.account).toBeNull()
    expect(result.current.server?.available).toBe(true)
  })

  it('does not show the next person what the last one’s account kept, while the server is asked about theirs', async () => {
    const { agent, key, answers } = shell(FOUND)
    answers.set('account', { ...FOUND, account: { kept: true, hint: '…0009' } })
    const { result, rerender } = renderHook(({ signedIn }) => useAgentKey(() => agent, signedIn), {
      initialProps: { signedIn: true },
    })
    await waitFor(() => expect(result.current.key?.status?.account).toEqual({ kept: true, hint: '…0009' }))

    rerender({ signedIn: false })
    // Someone else signs in, and their account's server takes its time to say what it keeps.
    key.mockImplementation(() => new Promise(() => {}))
    rerender({ signedIn: true })
    expect(key).toHaveBeenLastCalledWith('account')
    expect(result.current.key?.status?.account ?? null).toBeNull()
  })

  it('drops what an answer asked for the last person says of their account, when it comes after they signed out', async () => {
    const { agent, key, answers } = shell(FOUND)
    const theirs = { ...FOUND, account: { kept: true, hint: '…0009' } }
    answers.set('account', theirs)
    const { result, rerender } = renderHook(({ signedIn }) => useAgentKey(() => agent, signedIn), {
      initialProps: { signedIn: true },
    })
    await waitFor(() => expect(result.current.key?.status?.account).toEqual({ kept: true, hint: '…0009' }))
    await waitFor(() => expect(result.current.key?.busy).toBe(false))

    // Look again is pressed, and the shell is still looking when they sign out.
    let answer: (answer: AgentKeyAnswer) => void = () => {}
    key.mockImplementationOnce(() => new Promise<AgentKeyAnswer>((resolve) => (answer = resolve)))
    let pressed = Promise.resolve()
    act(() => void (pressed = result.current.key!.lookAgain()))
    rerender({ signedIn: false })
    await act(async () => {
      answer({ ...theirs, hint: '…0002' })
      await pressed
    })
    // What the shell said of its own key holds; what it said of that account does not.
    expect(result.current.key?.status?.hint).toBe('…0002')
    expect(result.current.key?.busy).toBe(false)

    // Someone else signs in, and their account's server takes its time to say what it keeps.
    key.mockImplementation(() => new Promise(() => {}))
    rerender({ signedIn: true })
    expect(key).toHaveBeenLastCalledWith('account')
    expect(result.current.key?.status?.account ?? null).toBeNull()
  })

  it('shows what the account keeps though a press was answered while its server was still being asked', async () => {
    const { agent, key } = shell(FOUND)
    const { result, rerender } = renderHook(({ signedIn }) => useAgentKey(() => agent, signedIn), {
      initialProps: { signedIn: false },
    })
    await waitFor(() => expect(result.current.key?.status).toEqual(FOUND))
    await waitFor(() => expect(result.current.key?.busy).toBe(false))

    // Signed in: the account's server takes its time to say what it keeps.
    let answer: (answer: AgentKeyAnswer) => void = () => {}
    key.mockImplementationOnce(() => new Promise<AgentKeyAnswer>((resolve) => (answer = resolve)))
    rerender({ signedIn: true })
    expect(key).toHaveBeenLastCalledWith('account')
    // Look again is pressed meanwhile, and the shell answers that at once, with nothing of the account yet.
    await act(() => result.current.key!.lookAgain())
    expect(result.current.key?.status?.account ?? null).toBeNull()
    // One ask is still out.
    expect(result.current.key?.busy).toBe(true)

    // The shell reads what the account keeps once its server has answered: that much of an older answer is taken.
    await act(async () => answer({ ...FOUND, account: { kept: true, hint: '…0009' } }))
    expect(result.current.key?.status?.account).toEqual({ kept: true, hint: '…0009' })
    expect(result.current.key?.busy).toBe(false)
  })

  it('says what came of a press whose answer comes after a later press was answered', async () => {
    const { agent, key, answers } = shell(FOUND)
    const { result } = renderHook(() => useAgentKey(() => agent, true))
    await waitFor(() => expect(key).toHaveBeenCalledWith('account'))
    await waitFor(() => expect(result.current.key?.busy).toBe(false))

    // The key is sent to the account, whose server is slow; Look again is pressed and answered first.
    let answer: (answer: AgentKeyAnswer) => void = () => {}
    key.mockImplementationOnce(() => new Promise<AgentKeyAnswer>((resolve) => (answer = resolve)))
    let sent = Promise.resolve()
    act(() => void (sent = result.current.key!.sendToAccount()))
    await act(() => result.current.key!.lookAgain())
    expect(result.current.key?.note).toBeNull()
    await act(async () => {
      answer({ ...FOUND, account: { kept: false, hint: null }, accountFailed: 'ambient.town could not be reached.' })
      await sent
    })
    expect(result.current.key?.note).toBe('Your account: ambient.town could not be reached.')
    expect(result.current.key?.status?.account).toEqual({ kept: false, hint: null })

    // An older press that went well has nothing to say, and leaves the line of the newer one.
    answers.set('clipboard', { ...FOUND, refused: 'nothing' })
    key.mockImplementationOnce(() => new Promise<AgentKeyAnswer>((resolve) => (answer = resolve)))
    act(() => void (sent = result.current.key!.sendToAccount()))
    await act(() => result.current.key!.useClipboard())
    expect(result.current.key?.note).toMatch(/^No API key on the clipboard/)
    await act(async () => {
      answer({ ...FOUND, account: { kept: true, hint: '…0001' } })
      await sent
    })
    expect(result.current.key?.note).toMatch(/^No API key on the clipboard/)
    expect(result.current.key?.status?.account).toEqual({ kept: true, hint: '…0001' })
  })

  it('keeps the key a quicker press was answered with when a slow look answers after it that there is none', async () => {
    const { agent, key, answers } = shell()
    const kept = { kept: true, hint: '…0009' }
    answers.set('account', { ...NONE, account: kept })
    const { result } = renderHook(() => useAgentKey(() => agent, true))
    await waitFor(() => expect(result.current.key?.status).toEqual({ ...NONE, account: kept }))
    await waitFor(() => expect(result.current.key?.busy).toBe(false))

    // Look again is pressed: the shell asks the login shell, which takes its time.
    let answer: (answer: AgentKeyAnswer) => void = () => {}
    key.mockImplementationOnce(() => new Promise<AgentKeyAnswer>((resolve) => (answer = resolve)))
    let looked = Promise.resolve()
    act(() => void (looked = result.current.key!.lookAgain()))
    // A key is copied and given meanwhile, and the shell answers that at once.
    const given: AgentKeyStatus = { ...FOUND, source: 'given', hint: '…0002', account: kept }
    answers.set('clipboard', { ...given, refused: null })
    await act(() => result.current.key!.useClipboard())
    expect(result.current.key?.status).toEqual(given)
    expect(result.current.key?.busy).toBe(true)

    // The look says of the key how it stood when it began, and nothing of the account: neither is taken.
    await act(async () => {
      answer(NONE)
      await looked
    })
    expect(result.current.key?.status).toEqual(given)
    expect(result.current.server).toEqual({ available: true, model: 'claude-test', key: given })
    expect(result.current.key?.note).toBeNull()
    expect(result.current.key?.busy).toBe(false)
  })

  it('leaves Automatic where the last press put it when the press before it is answered later', async () => {
    const off: AgentKeyStatus = { ...NONE, automatic: false }
    const { agent, key, answers } = shell(off)
    const { result } = renderHook(() => useAgentKey(() => agent))
    await waitFor(() => expect(result.current.key?.status).toEqual(off))
    await waitFor(() => expect(result.current.key?.busy).toBe(false))

    // Turned on, the shell looks in every place, which takes its time; it is turned off again at once.
    let answer: (answer: AgentKeyAnswer) => void = () => {}
    key.mockImplementationOnce(() => new Promise<AgentKeyAnswer>((resolve) => (answer = resolve)))
    let turnedOn = Promise.resolve()
    act(() => void (turnedOn = result.current.key!.setAutomatic(true)))
    answers.set('manual', off)
    await act(() => result.current.key!.setAutomatic(false))
    await act(async () => {
      answer(FOUND)
      await turnedOn
    })
    expect(key.mock.calls.slice(-2)).toEqual([['automatic'], ['manual']])
    expect(result.current.key?.status).toEqual(off)
    expect(result.current.server?.available).toBe(false)
    expect(result.current.key?.busy).toBe(false)
  })

  it('takes nothing of the account from an older answer that was asked for the last person', async () => {
    const { agent, key, answers } = shell(FOUND)
    const { result, rerender } = renderHook(({ signedIn }) => useAgentKey(() => agent, signedIn), {
      initialProps: { signedIn: true },
    })
    await waitFor(() => expect(key).toHaveBeenCalledWith('account'))
    await waitFor(() => expect(result.current.key?.busy).toBe(false))

    // Their key is on its way to their account when they sign out and someone else signs in.
    let answer: (answer: AgentKeyAnswer) => void = () => {}
    key.mockImplementationOnce(() => new Promise<AgentKeyAnswer>((resolve) => (answer = resolve)))
    let sent = Promise.resolve()
    act(() => void (sent = result.current.key!.sendToAccount()))
    rerender({ signedIn: false })
    answers.set('account', { ...FOUND, account: { kept: false, hint: null } })
    rerender({ signedIn: true })
    await waitFor(() => expect(result.current.key?.status?.account).toEqual({ kept: false, hint: null }))
    await act(async () => {
      answer({ ...FOUND, account: { kept: true, hint: '…0001' } })
      await sent
    })
    expect(result.current.key?.status?.account).toEqual({ kept: false, hint: null })
  })

  it('leaves the line of the last press alone when the account could not be asked', async () => {
    const { agent, key, answers } = shell()
    answers.set('clipboard', { ...NONE, refused: 'nothing' })
    answers.set('account', { ...NONE, account: null, accountFailed: 'ambient.town could not be reached.' })
    const { result, rerender } = renderHook(({ signedIn }) => useAgentKey(() => agent, signedIn), {
      initialProps: { signedIn: false },
    })
    await waitFor(() => expect(result.current.key?.status).not.toBeNull())
    await act(() => result.current.key!.useClipboard())
    const said = result.current.key?.note
    expect(said).toMatch(/^No API key on the clipboard/)

    rerender({ signedIn: true })
    await waitFor(() => expect(result.current.key?.busy).toBe(false))
    // The account was asked, and could not be: the line would be as it was had nobody asked at all.
    expect(key).toHaveBeenLastCalledWith('account')
    expect(result.current.key?.note).toBe(said)
  })

  it('has the shell send its key to the account and has the account forget it, and says when the account did not', async () => {
    const { agent, key, answers } = shell(FOUND)
    const { result } = renderHook(() => useAgentKey(() => agent, true))
    await waitFor(() => expect(key).toHaveBeenCalledWith('account'))
    await waitFor(() => expect(result.current.key?.busy).toBe(false))

    answers.set('send', { ...FOUND, account: { kept: true, hint: '…0001' } })
    await act(() => result.current.key!.sendToAccount())
    expect(key).toHaveBeenLastCalledWith('send')
    expect(result.current.key?.status?.account).toEqual({ kept: true, hint: '…0001' })
    expect(result.current.key?.note).toBeNull()

    answers.set('forget-account', { ...FOUND, account: { kept: true, hint: '…0001' }, accountFailed: 'ambient.town answered 500.' })
    await act(() => result.current.key!.forgetAccountKey())
    expect(key).toHaveBeenLastCalledWith('forget-account')
    expect(result.current.key?.note).toBe('Your account: ambient.town answered 500.')
    // The shell's word on the account is kept; why it failed is the note's alone.
    expect(result.current.key?.status).toEqual({ ...FOUND, account: { kept: true, hint: '…0001' } })

    answers.set('forget-account', { ...FOUND, account: { kept: false, hint: null } })
    await act(() => result.current.key!.forgetAccountKey())
    expect(result.current.key?.status?.account).toEqual({ kept: false, hint: null })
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
    // The app kept the key and the account did not: the account's sentence, said as the account's.
    expect(refusalNote({ refused: null, accountFailed: 'Sign in to keep an API key with the account.' })).toBe(
      'Your account: Sign in to keep an API key with the account.',
    )
    // What the app itself refused comes first: nothing was sent then.
    expect(refusalNote({ refused: 'login', accountFailed: 'never said' })).toMatch(/^That is a Claude Code login/)
  })
})
