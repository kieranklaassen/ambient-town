// @vitest-environment jsdom
//
// The key a signed-in account keeps for the agent, as the page of the Rails
// app holds it: what the server said of it, and what Keep and Forget ask the
// server. The key is in the one request that gives it and nowhere after, so
// the ones here are made up.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook } from '@testing-library/react'
import { useLayoutEffect } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  AGENT_KEY_PATH,
  railsAccountKeyServer,
  useAccountKey,
  type AccountKeyServer,
  type ServedAgent,
} from '@/pages/live/use-account-key'

afterEach(() => {
  cleanup()
  document.head.innerHTML = ''
})

const KEY = 'sk-ant-api03-made-up-for-the-tests-0005'

/** The site with no key of its own, as the page is served it. */
const NONE: ServedAgent = { available: false, model: 'claude-test', key: { source: null, hint: null } }
const OWN: ServedAgent = { available: true, model: 'claude-test', key: { source: 'account', hint: '…0005' } }
const SERVERS: ServedAgent = { available: true, model: 'claude-test', key: { source: 'server', hint: null } }

function server(overrides: Partial<AccountKeyServer> = {}) {
  return {
    keep: vi.fn<AccountKeyServer['keep']>(() => Promise.resolve(OWN)),
    forget: vi.fn<AccountKeyServer['forget']>(() => Promise.resolve(NONE)),
    ...overrides,
  } satisfies AccountKeyServer
}

describe('useAccountKey', () => {
  it('is nothing where there is no server behind the page', () => {
    const { result } = renderHook(() => useAccountKey({ served: undefined, server: null, signedIn: false }))
    expect(result.current).toEqual({ agent: undefined, key: null })
  })

  it('is nothing while nobody is signed in, and where the server’s model takes no key of a person’s own', () => {
    const rails = server()
    const signedOut = renderHook(() => useAccountKey({ served: SERVERS, server: rails, signedIn: false }))
    expect(signedOut.result.current.key).toBeNull()
    expect(signedOut.result.current.agent).toBe(SERVERS)

    const other: ServedAgent = { available: true, model: 'gpt-test', key: null }
    const { result } = renderHook(() => useAccountKey({ served: other, server: rails, signedIn: true }))
    expect(result.current.key).toBeNull()
  })

  it('says whose key the agent asks with, as the page was served it', () => {
    const { result } = renderHook(() => useAccountKey({ served: SERVERS, server: server(), signedIn: true }))
    expect(result.current.key).toMatchObject({ status: { source: 'server', hint: null }, busy: false, note: null })
  })

  it('gives the account a key, and takes the server’s answer as how things stand', async () => {
    const rails = server()
    const { result } = renderHook(() => useAccountKey({ served: NONE, server: rails, signedIn: true }))
    expect(result.current.agent?.available).toBe(false)

    let kept: boolean | undefined
    await act(async () => {
      kept = await result.current.key!.keep(KEY)
    })
    expect(kept).toBe(true)
    expect(rails.keep).toHaveBeenCalledExactlyOnceWith(KEY)
    // The agent can talk from here on, with no page load in between.
    expect(result.current.agent).toEqual(OWN)
    expect(result.current.key?.status).toEqual({ source: 'account', hint: '…0005' })
    expect(result.current.key?.busy).toBe(false)
    // What the page holds of the key is how it ends.
    expect(JSON.stringify(result.current)).not.toContain(KEY)
  })

  it('says why the server did not keep it, changes nothing, and lets go of that at the next press', async () => {
    const refusal = 'That is not an Anthropic API key. One starts with sk-ant-.'
    const keep = vi
      .fn<AccountKeyServer['keep']>()
      .mockRejectedValueOnce(new Error(refusal))
      .mockResolvedValueOnce(OWN)
    const { result } = renderHook(() => useAccountKey({ served: NONE, server: server({ keep }), signedIn: true }))

    let kept: boolean | undefined
    await act(async () => {
      kept = await result.current.key!.keep('not-a-key')
    })
    expect(kept).toBe(false)
    expect(result.current.key?.note).toBe(refusal)
    expect(result.current.key?.status).toEqual({ source: null, hint: null })
    expect(result.current.agent).toBe(NONE)

    await act(async () => {
      await result.current.key!.keep(KEY)
    })
    expect(result.current.key?.note).toBeNull()
    expect(result.current.key?.status.source).toBe('account')
  })

  it('is busy while the server is asked', async () => {
    let answer: (agent: ServedAgent) => void = () => {}
    const keep = vi.fn<AccountKeyServer['keep']>(() => new Promise((resolve) => (answer = resolve)))
    const { result } = renderHook(() => useAccountKey({ served: NONE, server: server({ keep }), signedIn: true }))
    let asked: Promise<boolean> = Promise.resolve(false)
    act(() => {
      asked = result.current.key!.keep(KEY)
    })
    expect(result.current.key?.busy).toBe(true)
    await act(async () => {
      answer(OWN)
      await asked
    })
    expect(result.current.key?.busy).toBe(false)
  })

  it('has the account forget its key, and is back on the server’s', async () => {
    const rails = server({ forget: vi.fn<AccountKeyServer['forget']>(() => Promise.resolve(SERVERS)) })
    const { result } = renderHook(() => useAccountKey({ served: OWN, server: rails, signedIn: true }))
    await act(() => result.current.key!.forget())
    expect(rails.forget).toHaveBeenCalledTimes(1)
    expect(result.current.key?.status).toEqual({ source: 'server', hint: null })
  })

  it('takes the page served again as the newer word, and drops an answer that was asked for before it', async () => {
    let answer: (agent: ServedAgent) => void = () => {}
    const keep = vi.fn<AccountKeyServer['keep']>(() => new Promise((resolve) => (answer = resolve)))
    const rails = server({ keep })
    const { result, rerender } = renderHook(
      ({ served, signedIn }) => useAccountKey({ served, server: rails, signedIn }),
      { initialProps: { served: NONE, signedIn: true } },
    )
    let asked: Promise<boolean> = Promise.resolve(false)
    act(() => {
      asked = result.current.key!.keep(KEY)
    })
    // Signed out meanwhile: the page is served again, for nobody.
    const signedOut: ServedAgent = { ...NONE }
    rerender({ served: signedOut, signedIn: false })
    await act(async () => {
      answer(OWN)
      await asked
    })
    expect(result.current.key).toBeNull()
    expect(result.current.agent).toBe(signedOut)
  })

  it('does not show the next person the key the last one gave, where the page was not served again in between', async () => {
    const { result, rerender } = renderHook(
      ({ signedIn }) => useAccountKey({ served: NONE, server: server(), signedIn }),
      { initialProps: { signedIn: true } },
    )
    await act(async () => {
      await result.current.key!.keep(KEY)
    })
    expect(result.current.key?.status).toEqual({ source: 'account', hint: '…0005' })

    // Signed out, and the page could not be served again (the network was down); then someone else signs in.
    rerender({ signedIn: false })
    expect(result.current.key).toBeNull()
    rerender({ signedIn: true })
    expect(result.current.key?.status).toEqual({ source: null, hint: null })
    expect(result.current.agent).toBe(NONE)
  })

  it('does not show the next person the key the page was served with for the last one, until it is served again', () => {
    const rails = server()
    const { result, rerender } = renderHook(
      ({ served, signedIn }) => useAccountKey({ served, server: rails, signedIn }),
      { initialProps: { served: OWN, signedIn: true } },
    )
    expect(result.current.key?.status).toEqual({ source: 'account', hint: '…0005' })

    // Signed out, and someone else signs in before the page has been served again.
    rerender({ served: OWN, signedIn: false })
    expect(result.current.key).toBeNull()
    rerender({ served: OWN, signedIn: true })
    // Whose key it was and how it ends was the last person's, and so was the agent it made available.
    expect(result.current.key?.status).toEqual({ source: null, hint: null })
    expect(result.current.agent).toEqual({ available: false, model: 'claude-test', key: { source: null, hint: null } })

    // Served again, for the one who is signed in now.
    const theirs: ServedAgent = { available: true, model: 'claude-test', key: { source: 'account', hint: '…0007' } }
    rerender({ served: theirs, signedIn: true })
    expect(result.current.key?.status).toEqual({ source: 'account', hint: '…0007' })
    expect(result.current.agent).toBe(theirs)
  })

  it('keeps the key the page was served for the person signing in, where the serve came first', () => {
    const rails = server()
    const { result, rerender } = renderHook(
      ({ served, signedIn }) => useAccountKey({ served, server: rails, signedIn }),
      { initialProps: { served: SERVERS, signedIn: false } },
    )
    // Served again for the owner, as development signs them back in after a sign-out: the props
    // say so first, and who is signed in catches up on the render after.
    rerender({ served: OWN, signedIn: false })
    rerender({ served: OWN, signedIn: true })
    expect(result.current.key?.status).toEqual({ source: 'account', hint: '…0005' })
    expect(result.current.agent).toBe(OWN)
  })

  it('keeps what the page was served of the server’s own key, which is nobody’s, across a sign-in', () => {
    const { result, rerender } = renderHook(
      ({ signedIn }) => useAccountKey({ served: SERVERS, server: server(), signedIn }),
      { initialProps: { signedIn: false } },
    )
    rerender({ signedIn: true })
    expect(result.current.key?.status).toEqual({ source: 'server', hint: null })
    expect(result.current.agent).toBe(SERVERS)
  })

  it('never puts the last answer on the screen once the page is served again, not for one frame', async () => {
    const rails = server()
    // What reached the screen: the key's ending at each commit.
    const shown: (string | null)[] = []
    const { result, rerender } = renderHook(
      ({ served }) => {
        const held = useAccountKey({ served, server: rails, signedIn: true })
        const hint = held.key?.status.hint ?? null
        useLayoutEffect(() => void shown.push(hint))
        return held
      },
      { initialProps: { served: NONE } },
    )
    await act(async () => {
      await result.current.key!.keep(KEY)
    })
    expect(shown.at(-1)).toBe('…0005')

    // The page is served again, for someone else who signed in in another tab.
    shown.length = 0
    rerender({ served: SERVERS })
    expect(shown.length).toBeGreaterThan(0)
    expect(shown).not.toContain('…0005')
  })
})

describe('railsAccountKeyServer', () => {
  function csrf(token: string) {
    const meta = document.createElement('meta')
    meta.name = 'csrf-token'
    meta.content = token
    document.head.append(meta)
  }

  const answers = (status: number, body: unknown) =>
    vi.fn<typeof fetch>(() =>
      Promise.resolve(new Response(body === undefined ? null : JSON.stringify(body), { status })),
    )

  it('posts the key once, as the signed-in person, and reads the agent back without it', async () => {
    csrf('token-of-the-page')
    const send = answers(201, { ...OWN, more: 'ignored' })
    expect(await railsAccountKeyServer(send).keep(KEY)).toEqual(OWN)
    expect(send).toHaveBeenCalledTimes(1)
    const [path, init] = send.mock.calls[0]
    expect(path).toBe(AGENT_KEY_PATH)
    expect(init).toMatchObject({ method: 'POST', credentials: 'same-origin', body: JSON.stringify({ api_key: KEY }) })
    expect(init?.headers).toMatchObject({ 'X-CSRF-Token': 'token-of-the-page', Accept: 'application/json' })
  })

  it('asks for the key to be forgotten with no body', async () => {
    const send = answers(200, SERVERS)
    expect(await railsAccountKeyServer(send).forget()).toEqual(SERVERS)
    const [, init] = send.mock.calls[0]
    expect(init?.method).toBe('DELETE')
    expect(init?.body).toBeUndefined()
  })

  it('reads a server whose model takes no key, and one that can no longer read the key it kept', async () => {
    expect(await railsAccountKeyServer(answers(200, { available: true, model: 'gpt-test', key: null })).forget()).toEqual({
      available: true,
      model: 'gpt-test',
      key: null,
    })
    const unreadable = { available: false, model: 'claude-test', key: { source: null, hint: '…0005', unreadable: true } }
    expect(await railsAccountKeyServer(answers(200, unreadable)).forget()).toEqual(unreadable)
  })

  it('throws what the server said when it refused, and says so when it said nothing or could not be reached', async () => {
    const refused = answers(422, { error: 'That is an admin key. It cannot ask a model anything.' })
    await expect(railsAccountKeyServer(refused).keep(KEY)).rejects.toThrow('That is an admin key. It cannot ask a model anything.')
    await expect(railsAccountKeyServer(answers(500, undefined)).keep(KEY)).rejects.toThrow('The server answered 500.')
    // A 2xx that is not the agent is not taken for "kept".
    await expect(railsAccountKeyServer(answers(200, { ok: true })).keep(KEY)).rejects.toThrow('The server answered 200.')
    const down = vi.fn<typeof fetch>(() => Promise.reject(new TypeError('Failed to fetch')))
    await expect(railsAccountKeyServer(down).keep(KEY)).rejects.toThrow(
      'The server could not be reached. Nothing was changed.',
    )
  })
})
