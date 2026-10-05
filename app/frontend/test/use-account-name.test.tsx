// @vitest-environment jsdom
//
// The name of the signed-in account, as the page holds it: what the server
// said of it, and what Save asks the server. Other people are shown the name
// in place of the account's address.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { Account } from '@/pages/live/saved-sessions'
import { railsAccountNameServer, useAccountName, type AccountNameServer } from '@/pages/live/use-account-name'

afterEach(() => {
  cleanup()
  document.head.innerHTML = ''
})

const SAM: Account = { email: 'sam@example.com', name: 'Sam', id: 'a1b2c3d4e5f60718', invites: false }
const ROBIN: Account = { email: 'robin@example.com', name: 'Robin', id: '8170f6e5d4c3b2a1', invites: false }
/** An account from before there were names. */
const NAMELESS: Account = { ...SAM, name: null }

/** A server that keeps whatever name it is given. */
function server(rename?: AccountNameServer['rename']) {
  return {
    rename: vi.fn<AccountNameServer['rename']>(rename ?? ((name) => Promise.resolve({ ...SAM, name }))),
  } satisfies AccountNameServer
}

describe('useAccountName', () => {
  it('is nothing where there is no server behind the page, and while nobody is signed in', () => {
    expect(renderHook(() => useAccountName({ account: SAM, server: null })).result.current).toBeNull()
    expect(renderHook(() => useAccountName({ account: null, server: server() })).result.current).toBeNull()
  })

  it('says the name the account has, and none for an account that has given none', () => {
    const named = renderHook(() => useAccountName({ account: SAM, server: server() }))
    expect(named.result.current).toMatchObject({ name: 'Sam', busy: false, note: null })
    const nameless = renderHook(() => useAccountName({ account: NAMELESS, server: server() }))
    expect(nameless.result.current?.name).toBeNull()
  })

  it('gives the account a name, shows it as the server kept it, and tells the page whose it is now', async () => {
    // The server takes the spaces off the ends.
    const rails = server((name) => Promise.resolve({ ...SAM, name: name.trim() }))
    const onSaved = vi.fn()
    const { result } = renderHook(() => useAccountName({ account: SAM, server: rails, onSaved }))

    let refused: string | null | undefined
    await act(async () => {
      refused = await result.current!.save(' Sam B ')
    })
    expect(refused).toBeNull()
    expect(rails.rename).toHaveBeenCalledExactlyOnceWith(' Sam B ')
    // With no page load in between.
    expect(result.current).toMatchObject({ name: 'Sam B', busy: false, note: null })
    expect(onSaved).toHaveBeenCalledExactlyOnceWith({ ...SAM, name: 'Sam B' })
  })

  it('says why the server did not take a name, changes nothing, and lets go of that at the next press', async () => {
    const refusal = 'A name has no @ in it.'
    const rename = vi
      .fn<AccountNameServer['rename']>()
      .mockRejectedValueOnce(new Error(refusal))
      .mockResolvedValueOnce({ ...SAM, name: 'Sam B' })
    const onSaved = vi.fn()
    const { result } = renderHook(() => useAccountName({ account: SAM, server: { rename }, onSaved }))

    let refused: string | null | undefined
    await act(async () => {
      refused = await result.current!.save('sam@home')
    })
    expect(refused).toBe(refusal)
    expect(result.current).toMatchObject({ name: 'Sam', busy: false, note: refusal })
    expect(onSaved).not.toHaveBeenCalled()

    await act(async () => {
      await result.current!.save('Sam B')
    })
    expect(result.current).toMatchObject({ name: 'Sam B', note: null })
  })

  it('is busy while the server is asked', async () => {
    let answer: (account: Account) => void = () => {}
    const rails = server(() => new Promise((resolve) => (answer = resolve)))
    const { result } = renderHook(() => useAccountName({ account: SAM, server: rails }))
    let asked: Promise<string | null> = Promise.resolve(null)
    act(() => {
      asked = result.current!.save('Sam B')
    })
    expect(result.current?.busy).toBe(true)
    await act(async () => {
      answer({ ...SAM, name: 'Sam B' })
      await asked
    })
    expect(result.current?.busy).toBe(false)
  })

  it('takes the account served again as the newer word', async () => {
    const rails = server()
    const { result, rerender } = renderHook(({ account }) => useAccountName({ account, server: rails }), {
      initialProps: { account: SAM },
    })
    await act(async () => {
      await result.current!.save('Sam B')
    })
    expect(result.current?.name).toBe('Sam B')

    // The name was changed again from another browser, and the page asked who is signed in.
    rerender({ account: { ...SAM, name: 'Samuel' } })
    expect(result.current?.name).toBe('Samuel')
  })

  it('keeps the name the server answered while the page is told the same account over again', async () => {
    const rails = server()
    const { result, rerender } = renderHook(({ account }) => useAccountName({ account, server: rails }), {
      initialProps: { account: SAM },
    })
    await act(async () => {
      await result.current!.save('Sam B')
    })
    // The desktop app's shell says who is signed in each time its window comes to the front,
    // and knows the name it knew until it has looked.
    rerender({ account: { ...SAM } })
    expect(result.current?.name).toBe('Sam B')
  })

  it('does not show the next person the name the last one gave, nor an answer that was asked for before them', async () => {
    let answer: (account: Account) => void = () => {}
    const rails = server(() => new Promise((resolve) => (answer = resolve)))
    const onSaved = vi.fn()
    const { result, rerender } = renderHook(({ account }) => useAccountName({ account, server: rails, onSaved }), {
      initialProps: { account: SAM },
    })
    let asked: Promise<string | null> = Promise.resolve(null)
    act(() => {
      asked = result.current!.save('Sam B')
    })
    // Sam signs out and Robin signs in before the server has answered.
    rerender({ account: ROBIN })
    expect(result.current).toMatchObject({ name: 'Robin', busy: false })
    await act(async () => {
      answer({ ...SAM, name: 'Sam B' })
      await asked
    })
    expect(result.current).toMatchObject({ name: 'Robin', busy: false, note: null })
    expect(onSaved).not.toHaveBeenCalled()
  })
})

describe('railsAccountNameServer', () => {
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

  it('sends the name as the signed-in person, and reads the account back', async () => {
    csrf('token-of-the-page')
    const send = answers(200, { account: { email: 'sam@example.com', name: 'Sam B', id: 'a1b2c3d4e5f60718', invites: true } })
    expect(await railsAccountNameServer(send).rename('Sam B')).toEqual({
      email: 'sam@example.com',
      name: 'Sam B',
      id: 'a1b2c3d4e5f60718',
      invites: true,
    })
    expect(send).toHaveBeenCalledTimes(1)
    const [path, init] = send.mock.calls[0]
    expect(path).toBe('/account')
    expect(init).toMatchObject({ method: 'PATCH', credentials: 'same-origin', body: JSON.stringify({ name: 'Sam B' }) })
    expect(init?.headers).toMatchObject({ 'X-CSRF-Token': 'token-of-the-page', Accept: 'application/json' })
  })

  it('throws what the server said when it refused, and says so when it said nothing or could not be reached', async () => {
    const refused = answers(422, { error: 'A name is 1 to 40 characters.' })
    await expect(railsAccountNameServer(refused).rename('')).rejects.toThrow('A name is 1 to 40 characters.')
    await expect(railsAccountNameServer(answers(500, undefined)).rename('Sam')).rejects.toThrow('The server answered 500.')
    // A 2xx that names no account is not taken for "saved".
    await expect(railsAccountNameServer(answers(200, { ok: true })).rename('Sam')).rejects.toThrow(
      'The server did not say what the name is now.',
    )
    const down = vi.fn<typeof fetch>(() => Promise.reject(new TypeError('Failed to fetch')))
    await expect(railsAccountNameServer(down).rename('Sam')).rejects.toThrow(
      'The server could not be reached. Nothing was changed.',
    )
  })
})
