// @vitest-environment jsdom
import { act, renderHook, waitFor } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { ServerError, SessionConflict } from './saved-sessions'
import { WrongOffset, railsSoundcloudServer } from './soundcloud/server'
import {
  desktopSend,
  desktopSessionServer,
  findDesktopAccount,
  useDesktopAccount,
  type AccountStatus,
  type DesktopAccount,
} from './session-account'

afterEach(() => {
  vi.unstubAllGlobals()
})

const OWNER = { email: 'kieran@example.com' }
const text = (value: unknown) => new TextEncoder().encode(JSON.stringify(value))
const json = (value: unknown, status = 200) => ({ status, type: 'application/json; charset=utf-8', body: text(value) })

/** The shell's account, answering each request with the next of `answers`. */
function shell(...answers: ({ status: number; type: string; body: Uint8Array } | null)[]) {
  const asked: Parameters<DesktopAccount['request']>[0][] = []
  const status: AccountStatus = { server: 'ambient.town', available: true, account: OWNER }
  const account: DesktopAccount = {
    status: vi.fn(async () => status),
    look: vi.fn(async () => status),
    signIn: vi.fn(async (email: string, password: string) =>
      password === 'right'
        ? { account: { email } }
        : { error: 'Try another email address or password.', status: 401 },
    ),
    signOut: vi.fn(async () => ({ ...status, account: null })),
    request: vi.fn(async (request) => {
      asked.push(request)
      return answers.shift() ?? null
    }),
  }
  return { account, asked }
}

describe('the shell\'s account', () => {
  it('is there in a desktop app that has a server to ask, and nowhere else', () => {
    expect(findDesktopAccount()).toBeNull()
    vi.stubGlobal('ambientLiveDesktop', { platform: 'darwin' })
    expect(findDesktopAccount()).toBeNull()
    const { account } = shell()
    vi.stubGlobal('ambientLiveDesktop', { account })
    expect(findDesktopAccount()).toBe(account)
    // Half of one is none.
    vi.stubGlobal('ambientLiveDesktop', { account: { status: account.status } })
    expect(findDesktopAccount()).toBeNull()
  })
})

describe('the account, asked through the shell', () => {
  const summary = { id: 4, name: 'Rain study', updated_at: '2026-10-02T03:40:00Z', revision: 2 }
  const listed = { id: 4, name: 'Rain study', updatedAt: '2026-10-02T03:40:00Z', revision: 2 }

  it('asks for the same paths as the page of the Rails app does, with the body as JSON', async () => {
    const { account, asked } = shell(
      json({ arrangements: [summary] }),
      json({ ...summary, score: { tracks: [] }, made: [], takes: [] }),
      json(summary, 201),
      json({ ...summary, revision: 3 }),
      { status: 204, type: '', body: new Uint8Array() },
    )
    const server = desktopSessionServer(account)

    expect(await server.list()).toEqual([listed])
    expect(await server.open(4)).toEqual({ ...listed, score: { tracks: [] }, made: [], takes: [], files: [] })
    expect(await server.save({ name: 'Rain study', score: { tracks: [] }, made: [], takes: [] })).toEqual(listed)
    expect(
      await server.save({ id: 4, revision: 2, name: 'Rain study', score: { tracks: [] }, made: [], takes: [] }),
    ).toEqual({ ...listed, revision: 3 })
    await server.remove(4)

    expect(asked.map(({ method, path }) => `${method} ${path}`)).toEqual([
      'GET /arrangements',
      'GET /arrangements/4',
      'POST /arrangements',
      'PATCH /arrangements/4',
      'DELETE /arrangements/4',
    ])
    expect(asked[0].json).toBeUndefined()
    expect(JSON.parse(asked[3].json!)).toEqual({
      revision: 2,
      name: 'Rain study',
      score: { tracks: [] },
      made: [],
      takes: [],
    })
  })

  it('sends a take as a form with its file, and reads one back as it was uploaded', async () => {
    const wav = new Uint8Array([82, 73, 70, 70, 1, 2, 3, 4])
    const { account, asked } = shell(json({ takes: ['uid-1'] }), json({ uid: 'uid-2' }, 201), {
      status: 200,
      type: 'audio/wav',
      body: wav,
    })
    const server = desktopSessionServer(account)

    expect(await server.takes()).toEqual(['uid-1'])
    await server.uploadTake('uid-2', new Blob([wav], { type: 'audio/wav' }))
    expect(asked[1]).toMatchObject({ method: 'POST', path: '/takes' })
    expect(asked[1].json).toBeUndefined()
    expect(asked[1].form?.fields).toEqual({ uid: 'uid-2' })
    expect(asked[1].form?.file).toMatchObject({ field: 'audio', name: 'uid-2.wav', type: 'audio/wav' })
    expect([...asked[1].form!.file!.bytes]).toEqual([...wav])

    expect([...new Uint8Array(await server.takeAudio('uid-2'))]).toEqual([...wav])
    expect(asked[2]).toMatchObject({ method: 'GET', path: '/takes/uid-2' })
  })

  it('sends an audio file as it is, reads one back, and takes an older server to keep none', async () => {
    const mp3 = new Uint8Array([0x49, 0x44, 0x33, 64, 128, 32])
    const uid = '9f86d081884c7d659a2feaa0c55ad015'
    const { account, asked } = shell(
      json({ sound_files: [uid] }),
      json({ uid }, 201),
      { status: 200, type: 'application/octet-stream', body: mp3 },
      { status: 404, type: 'text/html', body: new Uint8Array() },
    )
    const server = desktopSessionServer(account)

    expect(await server.soundFiles()).toEqual([uid])
    await server.uploadSoundFile(uid, new Blob([mp3], { type: 'audio/mpeg' }))
    expect(asked[1]).toMatchObject({ method: 'POST', path: '/sound_files' })
    expect(asked[1].form?.fields).toEqual({ uid })
    expect(asked[1].form?.file).toMatchObject({ field: 'audio', name: uid, type: 'audio/mpeg' })
    expect([...asked[1].form!.file!.bytes]).toEqual([...mp3])

    expect([...new Uint8Array(await server.soundFile(uid))]).toEqual([...mp3])
    expect(asked[2]).toMatchObject({ method: 'GET', path: `/sound_files/${uid}` })
    // No such place on the server: it keeps no audio files, and the session is saved without them.
    expect(await server.soundFiles()).toBeNull()
  })

  it('takes an answer whose status says there is no body, whichever of them it is', async () => {
    const { account } = shell(
      { status: 204, type: '', body: new Uint8Array() },
      { status: 205, type: '', body: new Uint8Array() },
    )
    const server = desktopSessionServer(account)
    await server.remove(4)
    // 205 takes no body either: with one, the answer cannot be built, and that read as "could not be reached".
    await server.remove(4)
  })

  it('says what the server said when it refuses, and that it could not be reached when the shell got no answer', async () => {
    const theirs = { ...summary, revision: 5 }
    const { account } = shell(
      json({ error: 'Sign in to save sessions and open them again.' }, 401),
      json({ error: 'This session was saved from somewhere else since it was opened here.', current: theirs }, 409),
      { status: 0, type: '', body: new Uint8Array() },
      null,
    )
    const server = desktopSessionServer(account)
    const refused = (doing: Promise<unknown>) => doing.then(() => null, (error: unknown) => error)

    const signedOut = await refused(server.list())
    expect(signedOut).toBeInstanceOf(ServerError)
    expect(signedOut).toMatchObject({ status: 401, message: 'Sign in to save sessions and open them again.' })

    const draft = { id: 4, revision: 2, name: 'Rain study', score: {}, made: [], takes: [] }
    const conflict = await refused(server.save(draft))
    expect(conflict).toBeInstanceOf(SessionConflict)
    expect((conflict as SessionConflict).theirs).toEqual({ ...listed, revision: 5 })

    for (const down of [await refused(server.list()), await refused(server.list())]) {
      expect(down).toBeInstanceOf(ServerError)
      expect(down).toMatchObject({ status: 0 })
    }
  })

  it('signs in and out through the shell, which keeps the sign-in', async () => {
    const { account } = shell()
    const server = desktopSessionServer(account)
    expect(await server.signIn(OWNER.email, 'right')).toEqual(OWNER)
    expect(account.signIn).toHaveBeenCalledWith(OWNER.email, 'right')
    await expect(server.signIn(OWNER.email, 'wrong')).rejects.toMatchObject({
      status: 401,
      message: 'Try another email address or password.',
    })
    await server.signOut()
    expect(account.signOut).toHaveBeenCalledTimes(1)
    // Nothing of signing in goes to the server as a request of the page's.
    expect(account.request).not.toHaveBeenCalled()
  })
})

describe('the account\'s SoundCloud, asked through the shell', () => {
  const UID = '3f2b8c1e-7a4d-4e0b-9c6f-1d2e3f4a5b6c'
  const status = {
    configured: true,
    setup: null,
    redirect_uri: 'https://ambient.town/soundcloud/callback',
    draft: false,
    connection: { username: 'kieran', permalink_url: 'https://soundcloud.com/kieran', needs_reconnect: false },
    upload: null,
  }
  const upload = { uid: UID, status: 'receiving', title: 'Low tide', byte_size: 12, bytes_received: 0 }

  it('reads who is connected and has the account let go, as the page of the site does', async () => {
    const { account, asked } = shell(json(status), json({ ...status, connection: null }))
    const server = railsSoundcloudServer(desktopSend(account))

    expect((await server.status()).connection).toEqual({
      username: 'kieran',
      permalinkUrl: 'https://soundcloud.com/kieran',
      needsReconnect: false,
    })
    expect((await server.disconnect()).connection).toBeNull()
    expect(asked).toEqual([
      { method: 'GET', path: '/soundcloud/connection' },
      { method: 'DELETE', path: '/soundcloud/connection' },
    ])
  })

  it('creates an upload with each tag and the cover in the form, and one with neither', async () => {
    const cover = new Uint8Array([0xff, 0xd8, 0xff, 0, 13, 10])
    const { account, asked } = shell(json(upload, 201), json(upload, 201))
    const server = railsSoundcloudServer(desktopSend(account))
    const made = {
      uid: UID,
      title: 'Low tide',
      description: 'An ambient piece.',
      sharing: 'private' as const,
      byteSize: 12,
      contentType: 'audio/wav',
      durationSec: 32,
    }

    await server.create({ ...made, tags: ['ambient', 'low tide'], cover: new Blob([cover], { type: 'image/jpeg' }) })
    expect(asked[0]).toMatchObject({ method: 'POST', path: '/soundcloud/uploads' })
    expect(asked[0].form?.fields).toEqual({
      uid: UID,
      title: 'Low tide',
      description: 'An ambient piece.',
      'tags[]': ['ambient', 'low tide'],
      sharing: 'private',
      byte_size: '12',
      content_type: 'audio/wav',
      duration: '32',
    })
    expect(asked[0].form?.file).toMatchObject({ field: 'cover', name: 'cover.jpg', type: 'image/jpeg' })
    expect([...asked[0].form!.file!.bytes]).toEqual([...cover])

    // One tag stays text, and a form with no cover is still the form.
    await server.create({ ...made, tags: ['ambient'], cover: null })
    expect(asked[1].form?.fields).toMatchObject({ uid: UID, 'tags[]': 'ambient' })
    expect(asked[1].form?.file).toBeUndefined()
    expect(asked[1].json).toBeUndefined()
  })

  it('puts a slice of the audio as bytes at its offset, and hears where the server is', async () => {
    const audio = new Uint8Array([82, 73, 70, 70, 0, 13, 10, 255])
    const { account, asked } = shell(
      json({ ...upload, bytes_received: 8 }),
      json({ error: 'The server has 4 bytes of this upload. Carry on from there.', bytes_received: 4 }, 409),
      json({ ...upload, status: 'done', permalink_url: 'https://soundcloud.com/kieran/low-tide' }),
      json({ ...upload, status: 'queued' }),
    )
    const server = railsSoundcloudServer(desktopSend(account))

    expect((await server.sendSlice(UID, 0, new Blob([audio]))).bytesReceived).toBe(8)
    expect(asked[0]).toMatchObject({ method: 'PUT', path: `/soundcloud/uploads/${UID}/audio?offset=0` })
    expect([...asked[0].bytes!]).toEqual([...audio])
    expect(asked[0].form).toBeUndefined()

    const refused = await server.sendSlice(UID, 8, new Blob([audio])).catch((error: unknown) => error)
    expect(refused).toBeInstanceOf(WrongOffset)
    expect((refused as WrongOffset).bytesReceived).toBe(4)

    expect((await server.read(UID)).permalinkUrl).toBe('https://soundcloud.com/kieran/low-tide')
    expect(asked[2]).toEqual({ method: 'GET', path: `/soundcloud/uploads/${UID}` })
    await server.retry(UID, { title: 'Low tide', description: '', tags: [] }, 'private')
    expect(asked[3]).toEqual({
      method: 'POST',
      path: `/soundcloud/uploads/${UID}/retry`,
      json: '{"title":"Low tide","description":"","tags":[],"sharing":"private"}',
    })
  })

  it('says the server could not be reached when the shell got no answer, and what the shell refused', async () => {
    const { account } = shell(null, json({ error: 'Sign in to save sessions and open them again.' }, 401))
    const server = railsSoundcloudServer(desktopSend(account))
    await expect(server.status()).rejects.toMatchObject({ message: 'The server could not be reached.', status: 0 })
    await expect(server.status()).rejects.toMatchObject({ status: 401 })
  })
})

describe('useDesktopAccount', () => {
  it('has no account to offer in a browser', () => {
    const { result } = renderHook(() => useDesktopAccount(null))
    expect(result.current).toMatchObject({
      server: null,
      reachable: false,
      account: null,
      serverName: null,
      serverAddress: null,
    })
  })

  it('says what the shell has on file first, then what the server answers', async () => {
    const { account } = shell()
    const onFile: AccountStatus = { server: 'ambient.town', available: false, account: null }
    const answered: AccountStatus = {
      server: 'ambient.town',
      address: 'https://ambient.town',
      available: true,
      account: null,
    }
    let finishLook: (status: AccountStatus) => void = () => {}
    vi.mocked(account.status).mockResolvedValue(onFile)
    vi.mocked(account.look).mockImplementation(() => new Promise((resolve) => (finishLook = resolve)))

    const { result } = renderHook(() => useDesktopAccount(account))
    expect(result.current.server).not.toBeNull()
    // The server has never answered: nothing says there is an account.
    await waitFor(() => expect(result.current.serverName).toBe('ambient.town'))
    expect(result.current.reachable).toBe(false)
    // A shell that says no address gives none: the page then names the app's own site.
    expect(result.current.serverAddress).toBeNull()

    await waitFor(() => expect(account.look).toHaveBeenCalledTimes(1))
    await act(async () => finishLook(answered))
    expect(result.current).toMatchObject({ reachable: true, account: null, serverAddress: 'https://ambient.town' })

    // Signed in since: a look says who.
    vi.mocked(account.look).mockResolvedValue({ ...answered, account: OWNER })
    await act(async () => result.current.look())
    expect(result.current.account).toEqual(OWNER)
  })

  it('offers the account at once to someone who signed in at an earlier launch, before the server has answered', async () => {
    const { account } = shell()
    vi.mocked(account.status).mockResolvedValue({ server: 'ambient.town', available: true, account: OWNER })
    vi.mocked(account.look).mockImplementation(() => new Promise(() => {}))
    const { result } = renderHook(() => useDesktopAccount(account))
    await waitFor(() => expect(result.current.account).toEqual(OWNER))
    expect(result.current.reachable).toBe(true)
  })
})
