// @vitest-environment jsdom
import { act, renderHook, waitFor } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { NoRoom, railsPublishServer } from './publish/server'
import { ServerError, SessionConflict, ShareEnded, type Account } from './saved-sessions'
import { railsLibraryServer } from './account-library'
import { railsKeptExportsServer } from './kept-exports/server'
import {
  desktopSend,
  desktopSessionServer,
  findDesktopAccount,
  useDesktopAccount,
  type AccountStatus,
  type DesktopAccount,
} from './session-account'
import { WrongOffset, railsSoundcloudServer } from './soundcloud/server'

afterEach(() => {
  vi.unstubAllGlobals()
})

const OWNER = { email: 'kieran@example.com' }
/** An account as a shell of this build tells it: all the server says of who is signed in. */
const SAM: Account = { email: 'sam@example.com', name: 'Sam', id: '5a3c9e1b7d2f4a60', invites: true }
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
    cable: vi.fn(async () => 'wss://ambient.town/cable'),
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
    // Nor is one that cannot say where the account's cable is: a station's line is opened from its answer.
    vi.stubGlobal('ambientLiveDesktop', { account: { ...account, cable: undefined } })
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

    expect(await server.list()).toEqual({ own: [listed], shared: null, account: null })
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
    expect(asked[1].form?.files).toHaveLength(1)
    expect(asked[1].form?.files[0]).toMatchObject({ field: 'audio', name: 'uid-2.wav', type: 'audio/wav' })
    expect([...asked[1].form!.files[0].bytes]).toEqual([...wav])

    expect([...new Uint8Array(await server.takeAudio('uid-2'))]).toEqual([...wav])
    expect(asked[2]).toMatchObject({ method: 'GET', path: '/takes/uid-2' })
  })

  it('reaches the account’s library and its kept exports the same way: a file as a form, a slice of one as it is', async () => {
    const { account, asked } = shell(
      json({ samples: [{ id: 12, name: 'Rain', url: '/library/12/audio' }] }),
      json({ sample: { id: 13, name: 'Bell', url: '/library/13/audio' }, samples: [] }, 201),
      json({ uid: 'made-up-export-0001', name: 'Dusk.wav', status: 'kept' }),
    )
    const send = desktopSend(account)
    const library = railsLibraryServer(send)
    expect(await library.list()).toEqual([{ id: 12, name: 'Rain', url: '/library/12/audio' }])
    await library.add('Bell', new File([new Uint8Array([82, 73, 70, 70])], 'bell.wav', { type: 'audio/wav' }))
    expect(asked[1]).toMatchObject({ method: 'POST', path: '/library' })
    expect(asked[1].form?.fields).toEqual({ name: 'Bell' })
    expect(asked[1].form?.files).toHaveLength(1)
    expect(asked[1].form?.files[0]).toMatchObject({ field: 'audio', name: 'bell.wav', type: 'audio/wav' })

    // A slice of a longer file: only its own bytes go to the shell, under no form.
    const whole = new Blob([new Uint8Array([9, 9, 82, 73, 70, 70, 9])])
    const kept = await railsKeptExportsServer(send).sendSlice('made-up-export-0001', 0, whole.slice(2, 6))
    expect(kept.status).toBe('kept')
    expect(asked[2]).toMatchObject({ method: 'PUT', path: '/exports/made-up-export-0001/audio?offset=0' })
    expect(asked[2].form).toBeUndefined()
    expect(asked[2].json).toBeUndefined()
    expect([...asked[2].bytes!]).toEqual([82, 73, 70, 70])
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
    expect(asked[1].form?.files[0]).toMatchObject({ field: 'audio', name: uid, type: 'audio/mpeg' })
    expect([...asked[1].form!.files[0].bytes]).toEqual([...mp3])

    expect([...new Uint8Array(await server.soundFile(uid))]).toEqual([...mp3])
    expect(asked[2]).toMatchObject({ method: 'GET', path: `/sound_files/${uid}` })
    // No such place on the server: it keeps no audio files, and the session is saved without them.
    expect(await server.soundFiles()).toBeNull()
  })

  it('asks for a shared piece\'s audio through the piece, and about shares and a copy, by the shell too', async () => {
    const wav = new Uint8Array([82, 73, 70, 70, 1, 2, 3, 4])
    const { account, asked } = shell(
      json({ takes: ['uid-1'] }),
      json({ uid: 'uid-2' }),
      json({ sound_files: [] }),
      json({ shares: [{ id: 2, hint: 'r…@example.com', since: '2026-10-03T08:00:00Z', opened: false }] }),
      json({ message: 'This piece is shared with that address.' }, 201),
      { status: 204, type: '', body: new Uint8Array() },
      { status: 204, type: '', body: new Uint8Array() },
      json({ ...summary, id: 12, revision: 0, left_out: [] }, 201),
    )
    const server = desktopSessionServer(account)
    const piece = server.forPiece(7)

    expect(await piece.takes()).toEqual(['uid-1'])
    await piece.uploadTake('uid-2', new Blob([wav], { type: 'audio/wav' }))
    expect(await piece.soundFiles()).toEqual([])
    expect(await server.shares(4)).toEqual([
      { id: 2, hint: 'r…@example.com', since: '2026-10-03T08:00:00Z', opened: false, name: null },
    ])
    expect(await server.share(4, 'robin@example.com')).toBe('This piece is shared with that address.')
    await server.endShare(4, 2)
    await server.leave(7)
    expect(await server.copy(7)).toEqual({ ...listed, id: 12, revision: 0, leftOut: [] })

    expect(asked.map(({ method, path }) => `${method} ${path}`)).toEqual([
      'GET /arrangements/7/takes',
      'POST /arrangements/7/takes',
      'GET /arrangements/7/sound_files',
      'GET /arrangements/4/shares',
      'POST /arrangements/4/shares',
      'DELETE /arrangements/4/shares/2',
      'DELETE /arrangements/7/shares/mine',
      'POST /arrangements/7/copy',
    ])
    expect(asked[1].form?.fields).toEqual({ uid: 'uid-2' })
    expect(JSON.parse(asked[4].json!)).toEqual({ email_address: 'robin@example.com' })

    // Signing in is the shell's for the piece's server as for the account's: nothing of it is a request of the page's.
    expect(await piece.signIn(OWNER.email, 'right')).toMatchObject(OWNER)
    await piece.signOut()
    expect(account.signIn).toHaveBeenCalledWith(OWNER.email, 'right')
    expect(account.signOut).toHaveBeenCalledTimes(1)
    expect(asked).toHaveLength(8)
  })

  it('tells a share that ended from what the shell itself will not ask', async () => {
    const { account } = shell(
      json({ error: 'This piece is no longer shared with you.', share: 'ended' }, 403),
      json({ error: 'The app does not ask the account for that.' }, 403),
    )
    const server = desktopSessionServer(account)
    const refused = (doing: Promise<unknown>) => doing.then(() => null, (error: unknown) => error)

    const ended = await refused(server.forPiece(7).takes())
    expect(ended).toBeInstanceOf(ShareEnded)
    expect(ended).toMatchObject({ id: 7, message: 'This piece is no longer shared with you.' })

    const own = await refused(server.forPiece(7).takes())
    expect(own).toBeInstanceOf(ServerError)
    expect(own).not.toBeInstanceOf(ShareEnded)
    expect(own).toMatchObject({ status: 403, message: 'The app does not ask the account for that.' })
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
    // A shell from before accounts had more than an address says the address alone.
    expect(await server.signIn(OWNER.email, 'right')).toEqual({ ...OWNER, name: null, id: null, invites: false })
    expect(account.signIn).toHaveBeenCalledWith(OWNER.email, 'right')
    // One of this build says everything the server said of who signed in.
    vi.mocked(account.signIn).mockResolvedValueOnce({ account: SAM })
    expect(await server.signIn(SAM.email, 'right')).toEqual(SAM)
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

describe('what the account publishes, asked through the shell', () => {
  const UID = '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11'
  const piece = {
    uid: UID,
    kind: 'audio',
    status: 'receiving',
    title: 'Rain study',
    duration: 53.3,
    byte_size: 6,
    bytes_received: 0,
    published_at: null,
    published_on: null,
    address: 'https://ambient.town/square/rain-study-1a2b',
  }
  const room = { limits: { pieces: 20, bytes: 262_144_000, piece_bytes: 62_914_560 }, used: { pieces: 0, bytes: 0 } }
  const list = { pieces: [], ...room, place: 'https://ambient.town/square', name: 'Sam' }

  it('announces a piece as a form with its lists and both covers, and sends its audio as bytes', async () => {
    const mp3 = new Uint8Array([0x49, 0x44, 0x33, 4, 0, 0])
    const { account, asked } = shell(
      json(list),
      json(piece, 201),
      json({ ...piece, bytes_received: 4 }),
      json({ ...piece, status: 'published', bytes_received: 6, published_on: '8 October 2026' }),
      json(list),
    )
    const server = railsPublishServer(desktopSend(account))

    expect(await server.list()).toMatchObject({ place: 'https://ambient.town/square', name: 'Sam' })
    const cover = new Blob([new Uint8Array([0xff, 0xd8, 1])], { type: 'image/jpeg' })
    const small = new Blob([new Uint8Array([0xff, 0xd8, 2])], { type: 'image/jpeg' })
    await server.announce({
      uid: UID,
      kind: 'audio',
      title: 'Rain study',
      description: 'Two lines.',
      tags: ['ambient', 'rain'],
      byteSize: 6,
      audioByteSize: null,
      durationSec: 53.3,
      wave: [0, 50, 100],
      cover,
      coverSmall: small,
    })
    expect(asked[1]).toMatchObject({ method: 'POST', path: '/published' })
    expect(asked[1].json).toBeUndefined()
    // A field given more than once is a list, so the tags and the wave arrive as the site's own page sends them.
    expect(asked[1].form?.fields).toEqual({
      uid: UID,
      kind: 'audio',
      title: 'Rain study',
      description: 'Two lines.',
      'tags[]': ['ambient', 'rain'],
      byte_size: '6',
      duration: '53.3',
      'wave[]': ['0', '50', '100'],
    })
    expect(asked[1].form?.files.map(({ field, name, type, bytes }) => [field, name, type, [...bytes]])).toEqual([
      ['cover', 'cover.jpg', 'image/jpeg', [0xff, 0xd8, 1]],
      ['cover_small', 'cover-small.jpg', 'image/jpeg', [0xff, 0xd8, 2]],
    ])

    await server.sendSlice(UID, 0, new Blob([mp3.subarray(0, 4)]))
    const published = await server.sendSlice(UID, 4, new Blob([mp3.subarray(4)]))
    expect(asked[2]).toMatchObject({ method: 'PUT', path: `/published/${UID}/audio?offset=0` })
    expect(asked[2].form).toBeUndefined()
    expect([...asked[2].bytes!]).toEqual([0x49, 0x44, 0x33, 4])
    expect(asked[3]).toMatchObject({ method: 'PUT', path: `/published/${UID}/audio?offset=4` })
    expect([...asked[3].bytes!]).toEqual([0, 0])
    expect(published).toMatchObject({ status: 'published', address: 'https://ambient.town/square/rain-study-1a2b' })

    await server.takeDown(UID)
    expect(asked[4]).toMatchObject({ method: 'DELETE', path: `/published/${UID}` })
    expect(asked[4].json).toBeUndefined()
    expect(asked[4].bytes).toBeUndefined()
  })

  it('announces a piece with no cover and one tag as a form of fields alone', async () => {
    const { account, asked } = shell(json({ ...piece, kind: 'playable' }, 201))
    await railsPublishServer(desktopSend(account)).announce({
      uid: UID,
      kind: 'playable',
      title: 'Rain study',
      description: '',
      tags: ['ambient'],
      byteSize: 6,
      audioByteSize: null,
      durationSec: 12,
      wave: [],
      cover: null,
      coverSmall: null,
    })
    expect(asked[0].form?.files).toEqual([])
    expect(asked[0].form?.fields).toMatchObject({ kind: 'playable', 'tags[]': 'ambient' })
    expect(asked[0].form?.fields).not.toHaveProperty('wave[]')
    expect(asked[0].form?.fields).not.toHaveProperty('audio_byte_size')
  })

  it('announces a piece published as both with the size of its audio, and sends its own file and the audio each to its address', async () => {
    const both = { ...piece, kind: 'playable', audio_byte_size: 3, audio_bytes_received: 0 }
    const { account, asked } = shell(
      json(both, 201),
      json({ ...both, bytes_received: 6 }),
      json({ ...both, status: 'published', bytes_received: 6, audio_bytes_received: 3, published_on: '8 October 2026' }),
    )
    const server = railsPublishServer(desktopSend(account))
    await server.announce({
      uid: UID,
      kind: 'playable',
      title: 'Rain study',
      description: '',
      tags: [],
      byteSize: 6,
      audioByteSize: 3,
      durationSec: 53.3,
      wave: [],
      cover: null,
      coverSmall: null,
    })
    expect(asked[0].form?.fields).toMatchObject({ kind: 'playable', byte_size: '6', audio_byte_size: '3' })

    const held = await server.sendSlice(UID, 0, new Blob([new Uint8Array([0x50, 0x4b, 3, 4, 0, 0])]), 'piece')
    expect(asked[1]).toMatchObject({ method: 'PUT', path: `/published/${UID}/piece?offset=0` })
    expect([...asked[1].bytes!]).toEqual([0x50, 0x4b, 3, 4, 0, 0])
    expect(held).toMatchObject({ status: 'receiving', bytesReceived: 6, audioByteSize: 3, audioBytesReceived: 0 })

    const published = await server.sendSlice(UID, 0, new Blob([new Uint8Array([0x49, 0x44, 0x33])]), 'audio')
    expect(asked[2]).toMatchObject({ method: 'PUT', path: `/published/${UID}/audio?offset=0` })
    expect([...asked[2].bytes!]).toEqual([0x49, 0x44, 0x33])
    expect(published).toMatchObject({ status: 'published', kind: 'playable', audioBytesReceived: 3 })
  })

  it('reads the server\'s refusals as the site\'s own page does', async () => {
    const { account } = shell(
      json({ error: 'The server has 4 bytes of this piece. Carry on from there.', bytes_received: 4 }, 409),
      json({ error: 'This account has no room for it.', ...room }, 422),
      json({ error: 'Sign in to publish a piece.' }, 401),
      null,
    )
    const server = railsPublishServer(desktopSend(account))
    const slice = new Blob([new Uint8Array([1, 2])])
    await expect(server.sendSlice(UID, 0, slice)).rejects.toMatchObject({ bytesReceived: 4 })
    await expect(server.sendSlice(UID, 0, slice)).rejects.toBeInstanceOf(NoRoom)
    await expect(server.list()).rejects.toMatchObject({ status: 401, message: 'Sign in to publish a piece.' })
    // No answer from the shell is the network being down.
    await expect(server.list()).rejects.toMatchObject({ status: 0 })
  })

  it('asks the account\'s SoundCloud the same way: who is connected, an upload, its audio, and no connecting', async () => {
    const status = {
      configured: true,
      setup: null,
      redirect_uri: 'https://ambient.town/soundcloud/callback',
      draft: true,
      connection: { username: 'kieran', permalink_url: 'https://soundcloud.com/kieran', needs_reconnect: false },
      upload: null,
    }
    const upload = { uid: UID, status: 'receiving', title: 'Rain study', byte_size: 6, bytes_received: 0 }
    const { account, asked } = shell(
      json(status),
      json({ title: 'Rain', description: 'Soft.', tags: ['ambient'] }),
      json(upload, 201),
      json({ error: 'Carry on.', bytes_received: 2 }, 409),
      json({ ...upload, status: 'queued', bytes_received: 6 }),
      json({ ...upload, status: 'done' }),
      json({ ...upload, status: 'queued' }),
      json({ ...status, connection: null }),
    )
    const server = railsSoundcloudServer(desktopSend(account))
    const words = { title: 'Rain study', description: 'Two lines.', tags: ['ambient', 'rain'] }

    expect((await server.status()).connection?.username).toBe('kieran')
    await server.draft({} as Parameters<typeof server.draft>[0], words)
    await server.create({
      uid: UID,
      ...words,
      sharing: 'private',
      byteSize: 6,
      contentType: 'audio/wav',
      durationSec: 53.3,
      cover: null,
    })
    await expect(server.sendSlice(UID, 0, new Blob([new Uint8Array([1, 2])]))).rejects.toBeInstanceOf(WrongOffset)
    await server.sendSlice(UID, 2, new Blob([new Uint8Array([3, 4, 5, 6])]))
    await server.read(UID)
    await server.retry(UID, words, 'private')
    await server.disconnect()

    expect(asked.map(({ method, path }) => `${method} ${path}`)).toEqual([
      'GET /soundcloud/connection',
      'POST /soundcloud/draft',
      'POST /soundcloud/uploads',
      `PUT /soundcloud/uploads/${UID}/audio?offset=0`,
      `PUT /soundcloud/uploads/${UID}/audio?offset=2`,
      `GET /soundcloud/uploads/${UID}`,
      `POST /soundcloud/uploads/${UID}/retry`,
      'DELETE /soundcloud/connection',
    ])
    expect(JSON.parse(asked[1].json!)).toMatchObject({ text: words })
    expect(asked[2].form?.fields).toMatchObject({ uid: UID, 'tags[]': ['ambient', 'rain'], sharing: 'private' })
    expect(asked[2].form?.files).toEqual([])
    expect([...asked[4].bytes!]).toEqual([3, 4, 5, 6])
    expect(JSON.parse(asked[6].json!)).toMatchObject({ sharing: 'private', tags: ['ambient', 'rain'] })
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

    // Signed in since: a look says who, with their name, their id and whether they make invitations.
    vi.mocked(account.look).mockResolvedValue({ ...answered, account: SAM })
    await act(async () => result.current.look())
    expect(result.current.account).toEqual(SAM)
  })

  it('offers the account at once to someone who signed in at an earlier launch, before the server has answered', async () => {
    const { account } = shell()
    vi.mocked(account.status).mockResolvedValue({ server: 'ambient.town', available: true, account: OWNER })
    vi.mocked(account.look).mockImplementation(() => new Promise(() => {}))
    const { result } = renderHook(() => useDesktopAccount(account))
    // The shell was signed in by a build that kept the address alone: no name, no id, no invitations.
    await waitFor(() => expect(result.current.account).toEqual({ ...OWNER, name: null, id: null, invites: false }))
    expect(result.current.reachable).toBe(true)
    // The same account for as long as the shell says the same: the page is not handed another at every look of its own.
    const told = result.current.account
    await act(async () => {})
    expect(result.current.account).toBe(told)
  })
})
