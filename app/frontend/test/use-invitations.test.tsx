// @vitest-environment jsdom
//
// The invitations accounts are made by, as the page of the site's owner holds
// them: the ones the server lists, making one for an email address, and
// cancelling one that waits. The address of an invitation ends in a token and
// is said once, when it is made: it is held in memory and nowhere else. The
// one here is made up and opens nothing.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import type { Account } from '@/pages/live/saved-sessions'
import {
  railsInvitationServer,
  useInvitations,
  type Invitation,
  type InvitationServer,
  type MadeInvitation,
} from '@/pages/live/use-invitations'

afterEach(() => {
  cleanup()
  document.head.innerHTML = ''
  localStorage.clear()
  sessionStorage.clear()
})

const OWNER: Account = { email: 'owner@example.com', name: null, id: 'a1b2c3d4e5f60718', invites: true }
const SAM: Account = { email: 'sam@example.com', name: 'Sam', id: '8170f6e5d4c3b2a1', invites: false }

const TOKEN = 'made-up-for-the-tests-and-opens-nothing-0001'
const ADDRESS = `https://ambient.test/join#${TOKEN}`

const WAITING: Invitation = { id: 3, email: 'robin@example.com', state: 'waiting', expiresAt: '2026-10-12T09:00:00.000Z', name: null }
const ACCEPTED: Invitation = { id: 2, email: 'kim@example.com', state: 'accepted', expiresAt: '2026-10-01T09:00:00.000Z', name: 'Kim' }
const EXPIRED: Invitation = { id: 1, email: 'lee@example.com', state: 'expired', expiresAt: '2026-09-20T09:00:00.000Z', name: null }

/** An invitation as the server answers it when it is made. */
const made = (id: number, email: string): MadeInvitation => ({
  id,
  email,
  state: 'waiting',
  expiresAt: '2026-10-12T10:00:00.000Z',
  name: null,
  address: ADDRESS,
})

/** A server that lists three invitations, makes whatever it is asked for and cancels anything. */
function server(overrides: Partial<InvitationServer> = {}) {
  return {
    list: vi.fn<InvitationServer['list']>(() => Promise.resolve([WAITING, ACCEPTED, EXPIRED])),
    make: vi.fn<InvitationServer['make']>((email) => Promise.resolve(made(4, email))),
    cancel: vi.fn<InvitationServer['cancel']>(() => Promise.resolve()),
    ...overrides,
  } satisfies InvitationServer
}

describe('useInvitations', () => {
  it('is nothing for an account that makes none, for nobody, and where there is no server, and asks nothing', () => {
    const rails = server()
    expect(renderHook(() => useInvitations({ account: SAM, server: rails })).result.current).toBeNull()
    expect(renderHook(() => useInvitations({ account: null, server: rails })).result.current).toBeNull()
    expect(renderHook(() => useInvitations({ account: OWNER, server: null })).result.current).toBeNull()
    expect(rails.list).not.toHaveBeenCalled()
  })

  it('has no rows until it has looked, and then the server’s, in the server’s order', async () => {
    const rails = server()
    const { result } = renderHook(() => useInvitations({ account: OWNER, server: rails }))
    expect(result.current).toMatchObject({ rows: null, busy: false, note: null, made: null })

    let read: readonly Invitation[] | null | undefined
    await act(async () => {
      read = await result.current!.look()
    })
    expect(read).toEqual([WAITING, ACCEPTED, EXPIRED])
    expect(result.current?.rows).toEqual([WAITING, ACCEPTED, EXPIRED])
  })

  it('says why when the server will not list them', async () => {
    const closed = 'This site is set to be its owner’s alone, so there are no invitations here.'
    const rails = server({ list: () => Promise.reject(new Error(closed)) })
    const { result } = renderHook(() => useInvitations({ account: OWNER, server: rails }))
    let read: readonly Invitation[] | null | undefined
    await act(async () => {
      read = await result.current!.look()
    })
    expect(read).toBeNull()
    expect(result.current).toMatchObject({ rows: null, note: closed })
  })

  it('makes an invitation, holds its address, and puts its row first', async () => {
    const rails = server()
    const { result } = renderHook(() => useInvitations({ account: OWNER, server: rails }))
    await act(async () => void (await result.current!.look()))

    let refused: string | null | undefined
    await act(async () => {
      refused = await result.current!.make('pat@example.com')
    })
    expect(refused).toBeNull()
    expect(rails.make).toHaveBeenCalledExactlyOnceWith('pat@example.com')
    expect(result.current?.made).toMatchObject({ id: 4, email: 'pat@example.com', address: ADDRESS })
    expect(result.current?.rows?.map((row) => [row.id, row.email, row.state])).toEqual([
      [4, 'pat@example.com', 'waiting'],
      [3, 'robin@example.com', 'waiting'],
      [2, 'kim@example.com', 'accepted'],
      [1, 'lee@example.com', 'expired'],
    ])
    expect(result.current).toMatchObject({ busy: false, note: null })
    // The address is in `made` and nowhere else: not in the rows, and not in what the browser keeps.
    expect(JSON.stringify(result.current?.rows)).not.toContain(TOKEN)
    expect(localStorage.length + sessionStorage.length).toBe(0)
  })

  it('puts the one it made in place of the one that waited for the same address', async () => {
    const rails = server()
    const { result } = renderHook(() => useInvitations({ account: OWNER, server: rails }))
    await act(async () => void (await result.current!.look()))
    await act(async () => void (await result.current!.make('robin@example.com')))
    expect(result.current?.rows?.map((row) => row.id)).toEqual([4, 2, 1])
  })

  it('says why the server made none, holds no address, and lets go of that at the next press', async () => {
    const taken = 'That address has an account already, so it gets no invitation.'
    const make = vi
      .fn<InvitationServer['make']>()
      .mockRejectedValueOnce(new Error(taken))
      .mockResolvedValueOnce(made(4, 'pat@example.com'))
    const { result } = renderHook(() => useInvitations({ account: OWNER, server: server({ make }) }))
    await act(async () => void (await result.current!.look()))

    let refused: string | null | undefined
    await act(async () => {
      refused = await result.current!.make('kim@example.com')
    })
    expect(refused).toBe(taken)
    expect(result.current).toMatchObject({ note: taken, made: null, busy: false })
    expect(result.current?.rows).toEqual([WAITING, ACCEPTED, EXPIRED])

    await act(async () => void (await result.current!.make('pat@example.com')))
    expect(result.current?.note).toBeNull()
  })

  it('is busy while an invitation is being made', async () => {
    let answer: (invitation: MadeInvitation) => void = () => {}
    const rails = server({ make: () => new Promise((resolve) => (answer = resolve)) })
    const { result } = renderHook(() => useInvitations({ account: OWNER, server: rails }))
    let asked: Promise<string | null> = Promise.resolve(null)
    act(() => {
      asked = result.current!.make('pat@example.com')
    })
    expect(result.current?.busy).toBe(true)
    await act(async () => {
      answer(made(4, 'pat@example.com'))
      await asked
    })
    expect(result.current?.busy).toBe(false)
  })

  it('cancels one that waits: its row goes', async () => {
    const rails = server()
    const { result } = renderHook(() => useInvitations({ account: OWNER, server: rails }))
    await act(async () => void (await result.current!.look()))

    let refused: string | null | undefined
    await act(async () => {
      refused = await result.current!.cancel(3)
    })
    expect(refused).toBeNull()
    expect(rails.cancel).toHaveBeenCalledExactlyOnceWith(3)
    expect(result.current?.rows).toEqual([ACCEPTED, EXPIRED])
  })

  it('says why the server cancelled none, and leaves the rows as they were', async () => {
    const gone = 'No invitation waits there any more.'
    const rails = server({ cancel: () => Promise.reject(new Error(gone)) })
    const { result } = renderHook(() => useInvitations({ account: OWNER, server: rails }))
    await act(async () => void (await result.current!.look()))
    let refused: string | null | undefined
    await act(async () => {
      refused = await result.current!.cancel(3)
    })
    expect(refused).toBe(gone)
    expect(result.current).toMatchObject({ note: gone, rows: [WAITING, ACCEPTED, EXPIRED] })
  })

  it('puts the address away when asked, and with its invitation when that is cancelled', async () => {
    const rails = server()
    const { result } = renderHook(() => useInvitations({ account: OWNER, server: rails }))
    await act(async () => void (await result.current!.make('pat@example.com')))
    expect(result.current?.made?.address).toBe(ADDRESS)
    act(() => result.current!.dismiss())
    expect(result.current?.made).toBeNull()
    // Put away, the invitation still waits.
    expect(result.current?.rows?.map((row) => row.id)).toEqual([4])

    await act(async () => void (await result.current!.make('pat@example.com')))
    expect(result.current?.made?.address).toBe(ADDRESS)
    // Another invitation cancelled leaves it up; its own takes it down, since the address opens nothing now.
    await act(async () => void (await result.current!.cancel(3)))
    expect(result.current?.made?.address).toBe(ADDRESS)
    await act(async () => void (await result.current!.cancel(4)))
    expect(result.current?.made).toBeNull()
  })

  it('holds nothing of the owner once they have signed out, nor an answer that was asked for before', async () => {
    let answer: (invitation: MadeInvitation) => void = () => {}
    const make = vi
      .fn<InvitationServer['make']>()
      .mockResolvedValueOnce(made(4, 'pat@example.com'))
      .mockImplementationOnce(() => new Promise((resolve) => (answer = resolve)))
    const rails = server({ make })
    const { result, rerender } = renderHook(({ account }) => useInvitations({ account, server: rails }), {
      initialProps: { account: OWNER as Account | null },
    })
    await act(async () => void (await result.current!.look()))
    await act(async () => void (await result.current!.make('pat@example.com')))
    expect(result.current?.made).not.toBeNull()

    // Another is asked for, and the owner signs out before the server has answered.
    let asked: Promise<string | null> = Promise.resolve(null)
    act(() => {
      asked = result.current!.make('jo@example.com')
    })
    rerender({ account: null })
    expect(result.current).toBeNull()
    // Signed in again: what was held is gone, the address with it.
    rerender({ account: OWNER })
    expect(result.current).toMatchObject({ rows: null, made: null, note: null, busy: false })
    // And the answer to what was asked before the sign-out is not taken up.
    await act(async () => {
      answer(made(5, 'jo@example.com'))
      await asked
    })
    expect(result.current).toMatchObject({ rows: null, made: null, note: null, busy: false })
  })
})

describe('railsInvitationServer', () => {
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

  it('lists the invitations as the server says them, and passes over what is none', async () => {
    const send = answers(200, {
      invitations: [
        { id: 3, email_address: 'robin@example.com', state: 'waiting', expires_at: '2026-10-12T09:00:00.000Z' },
        { id: 2, email_address: 'kim@example.com', state: 'accepted', expires_at: '2026-10-01T09:00:00.000Z', name: 'Kim' },
        // An account that was accepted and has given no name since.
        { id: 1, email_address: 'lee@example.com', state: 'accepted', expires_at: '2026-09-20T09:00:00.000Z', name: null },
        { id: 'x', email_address: 'nobody@example.com', state: 'waiting' },
        null,
      ],
    })
    expect(await railsInvitationServer(send).list()).toEqual([
      WAITING,
      ACCEPTED,
      { id: 1, email: 'lee@example.com', state: 'accepted', expiresAt: '2026-09-20T09:00:00.000Z', name: null },
    ])
    const [path, init] = send.mock.calls[0]
    expect(path).toBe('/invitations')
    expect(init).toMatchObject({ method: 'GET', credentials: 'same-origin' })
    expect(init?.body).toBeUndefined()
  })

  it('asks for an invitation for an address as the signed-in person, and reads it back with its address', async () => {
    csrf('token-of-the-page')
    const send = answers(201, {
      id: 4,
      email_address: 'pat@example.com',
      state: 'waiting',
      expires_at: '2026-10-12T10:00:00.000Z',
      address: ADDRESS,
    })
    expect(await railsInvitationServer(send).make('Pat@Example.com')).toEqual(made(4, 'pat@example.com'))
    const [path, init] = send.mock.calls[0]
    expect(path).toBe('/invitations')
    expect(init).toMatchObject({ method: 'POST', body: JSON.stringify({ email_address: 'Pat@Example.com' }) })
    expect(init?.headers).toMatchObject({ 'X-CSRF-Token': 'token-of-the-page', Accept: 'application/json' })
  })

  it('cancels an invitation by its id, and takes an answer with no body', async () => {
    const send = answers(204, undefined)
    await expect(railsInvitationServer(send).cancel(3)).resolves.toBeUndefined()
    const [path, init] = send.mock.calls[0]
    expect(path).toBe('/invitations/3')
    expect(init?.method).toBe('DELETE')
  })

  it('throws what the server said when it refused, and says so when it made nothing it can show', async () => {
    const taken = answers(422, { error: 'That address has an account already, so it gets no invitation.' })
    await expect(railsInvitationServer(taken).make('kim@example.com')).rejects.toThrow(
      'That address has an account already, so it gets no invitation.',
    )
    const others = answers(403, { error: 'Only the site’s owner makes invitations.' })
    await expect(railsInvitationServer(others).list()).rejects.toThrow('Only the site’s owner makes invitations.')
    const gone = answers(404, { error: 'No invitation waits there any more.' })
    await expect(railsInvitationServer(gone).cancel(3)).rejects.toThrow('No invitation waits there any more.')
    // A 2xx with no address is no invitation anyone could send on.
    const bare = answers(201, { id: 4, email_address: 'pat@example.com', state: 'waiting', expires_at: '' })
    await expect(railsInvitationServer(bare).make('pat@example.com')).rejects.toThrow(
      'The server did not give the invitation’s address.',
    )
    const down = vi.fn<typeof fetch>(() => Promise.reject(new TypeError('Failed to fetch')))
    await expect(railsInvitationServer(down).list()).rejects.toThrow('The server could not be reached. Nothing was changed.')
  })
})
