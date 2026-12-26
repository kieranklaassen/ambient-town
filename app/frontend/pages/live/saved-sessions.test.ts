// Sessions saved to the account: what the server is asked and how its answers
// are read, what is remembered about the session on the field, and how a
// saved session's made sounds are brought into the browser that opens it.

import { afterEach, describe, expect, it, vi } from 'vitest'

import {
  decodeWav,
  encodeWav,
  parseScore,
  readWavInfo,
  type Score,
  type StorageLike,
} from '@kieranklaassen/live-mix'

import { brushLaneId, brushTrackName, brushTrimId, sampleSourceId, withoutFolders } from '@/audio/arrangement-score'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'
import { takeSampleId, takeUrl } from '@/audio/takes'

import { memoryTakeShelf, tone } from '@/test/take-shelf'

import { Arrangement, soundsOf } from './arrangement'
import { MADE_LIBRARY_KEY, MADE_LIBRARY_VERSION, MadeLibrary } from './made-library'
import {
  SESSION_NAME_LENGTH,
  ServerError,
  SessionConflict,
  ShareEnded,
  adoptMadeSounds,
  fetchTakes,
  isReadableSession,
  isSavedTake,
  keepTakes,
  madeSoundsIn,
  packSession,
  railsSessionServer,
  renumberSounds,
  savedWhen,
  sessionName,
  takesIn,
  takesNamedBy,
  unpackSession,
  type SavedTake,
} from './saved-sessions'
import { SESSION_LINK_KEY, readSessionLink, storeSessionLink } from './session-link'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const MADE = MADE_SAMPLE_ID_BASE
/** The uid of an audio file: what a take kept from one goes by. */
const FILE_UID = '9f86d081884c7d659a2feaa0c55ad015'
/** The opaque id the server gives the account that asks. */
const SAM = '5a3c9e1b7d2f4a60'

function memoryStorage(initial: Record<string, string> = {}) {
  const items = new Map(Object.entries(initial))
  const storage: StorageLike = {
    getItem: (key) => items.get(key) ?? null,
    setItem: (key, value) => void items.set(key, value),
    removeItem: (key) => void items.delete(key),
  }
  return { storage, items }
}

function sound(sampleId: number, overrides: Partial<MadeSound> = {}): MadeSound {
  const name = `Sound ${sampleId - MADE}`
  return {
    sampleId,
    name,
    kind: 'pad',
    description: 'A held sine.',
    patch: {
      id: 'sound',
      name,
      category: 'made',
      description: '',
      instrument: { deviceId: 'sine' },
      effects: [],
    },
    notes: [{ note: 60, atSec: 0, durSec: 2, gain: 0.7 }],
    source: null,
    durationSec: 4,
    skipSec: 0,
    loopCrossfadeSec: 1,
    fadeOutSec: 0.05,
    peakDb: -6,
    ...overrides,
  }
}

function stroke(sampleId: number, id: string, url = `/sample-${sampleId}.wav`): SampleRegion {
  return {
    ...createSampleRegion({ sampleId, name: `Sound ${sampleId}`, url, startSec: 2, sourceDurationSec: 4 }),
    id,
  }
}

function urlOf(sampleId: number): string | undefined {
  if (sampleId >= takeSampleId(1)) return takeUrl(sampleId)
  return sampleId >= MADE ? madeSoundUrl(sampleId) : undefined
}

/** An arrangement with a stroke of each of these sounds. */
function arrangementOf(...sampleIds: number[]): Arrangement {
  const arrangement = new Arrangement()
  arrangement.commit(
    sampleIds.map((sampleId, index) => stroke(sampleId, `s${index}`, urlOf(sampleId))),
    'Paint',
  )
  return arrangement
}

/** The account's takes: uid to the WAV that was uploaded. */
function takeAccount(initial: Record<string, ArrayBuffer> = {}) {
  const kept = new Map<string, ArrayBuffer>(Object.entries(initial))
  const calls: string[] = []
  return {
    kept,
    calls,
    takes: async () => {
      calls.push('takes')
      return [...kept.keys()]
    },
    uploadTake: async (uid: string, wav: Blob) => {
      calls.push(`upload ${uid}`)
      kept.set(uid, await wav.arrayBuffer())
    },
    takeAudio: async (uid: string) => {
      calls.push(`fetch ${uid}`)
      const wav = kept.get(uid)
      if (!wav) throw new ServerError('The audio of that take is not in your account.', 404)
      return wav
    },
  }
}

function savedTake(number: number, uid: string, overrides: Partial<SavedTake> = {}): SavedTake {
  return {
    sampleId: takeSampleId(number),
    uid,
    name: `Take ${number}`,
    durationSec: 1,
    channelCount: 1,
    sampleRate: 48_000,
    createdAt: 1_000 + number,
    ...overrides,
  }
}

function scoreOf(arrangement: Arrangement): Score {
  return parseScore(arrangement.serialize())
}

afterEach(() => {
  vi.unstubAllGlobals()
})

describe('the Rails app, asked with fetch', () => {
  function answering(...responses: (Response | Error)[]) {
    const asked: { path: string; init: RequestInit }[] = []
    const send = vi.fn(async (path: RequestInfo | URL, init?: RequestInit) => {
      asked.push({ path: String(path), init: init ?? {} })
      const next = responses.shift()
      if (!next) throw new Error('no more answers')
      if (next instanceof Error) throw next
      return next
    })
    return { server: railsSessionServer(send as typeof fetch), asked }
  }

  function json(body: unknown, status = 200): Response {
    return new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })
  }

  it('signs in as JSON with the page’s CSRF token, and reads back who it is', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(json({ account: { email: 'kieran@example.com' } }, 201))

    // A server from before accounts had more than an address says the address alone.
    expect(await server.signIn('kieran@example.com', 'secret')).toEqual({
      email: 'kieran@example.com',
      name: null,
      id: null,
      invites: false,
    })
    expect(asked).toHaveLength(1)
    expect(asked[0].path).toBe('/session')
    expect(asked[0].init.method).toBe('POST')
    expect(asked[0].init.credentials).toBe('same-origin')
    expect(asked[0].init.headers).toEqual({
      Accept: 'application/json',
      'Content-Type': 'application/json',
      'X-CSRF-Token': 'token-1',
    })
    expect(JSON.parse(asked[0].init.body as string)).toEqual({
      email_address: 'kieran@example.com',
      password: 'secret',
    })
  })

  it('reads who signed in with their name, their id and whether they make invitations', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json({ account: { email: 'sam@example.com', name: 'Sam', id: SAM, invites: true } }, 201),
      json({ account: { email: 'robin@example.com', name: null, id: 'c41d8e06b2a97f35', invites: false } }, 201),
    )
    expect(await server.signIn('sam@example.com', 'secret')).toEqual({
      email: 'sam@example.com',
      name: 'Sam',
      id: SAM,
      invites: true,
    })
    // An account that has not been given a name yet.
    expect(await server.signIn('robin@example.com', 'secret')).toEqual({
      email: 'robin@example.com',
      name: null,
      id: 'c41d8e06b2a97f35',
      invites: false,
    })
  })

  it('says what the server said when it refuses, with the status', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json({ error: 'Try another email address or password.' }, 401),
      new Response('<h1>Bad gateway</h1>', { status: 502 }),
      json({}, 201),
    )

    const refused = await server.signIn('a@b.c', 'wrong').catch((error: unknown) => error)
    expect(refused).toBeInstanceOf(ServerError)
    expect(refused).toMatchObject({ message: 'Try another email address or password.', status: 401 })

    // No readable body: the status is what there is to say.
    await expect(server.list()).rejects.toMatchObject({ message: 'The server answered 502.', status: 502 })
    // An answer that names nobody is not a sign-in.
    await expect(server.signIn('a@b.c', 'x')).rejects.toMatchObject({
      message: 'The server did not say who signed in.',
    })
  })

  it('says the server could not be reached, as status 0, when the request never lands', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(new TypeError('Failed to fetch'))
    await expect(server.list()).rejects.toMatchObject({
      status: 0,
      message: expect.stringContaining('could not be reached') as string,
    })
  })

  it('lists, opens, saves and deletes at the arrangements paths', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const summary = { id: 4, name: 'Rain study', updated_at: '2026-10-02T03:40:00Z', revision: 2 }
    const { server, asked } = answering(
      json({ arrangements: [summary] }),
      json({ ...summary, score: { tracks: [] }, made: [{ sampleId: MADE }] }),
      json(summary, 201),
      json({ ...summary, name: 'Rain study 2', revision: 3 }),
      new Response(null, { status: 204 }),
      new Response(null, { status: 204 }),
    )
    const listed = { id: 4, name: 'Rain study', updatedAt: '2026-10-02T03:40:00Z', revision: 2 }

    expect(await server.list()).toEqual({ own: [listed], shared: null, account: null })
    // Saved before sessions kept their takes and their audio files: it has none.
    expect(await server.open(4)).toEqual({
      ...listed,
      score: { tracks: [] },
      made: [{ sampleId: MADE }],
      takes: [],
      files: [],
    })
    // Without an id it is a new saved session; with one, it is saved over.
    expect(await server.save({ name: 'Rain study', score: { tracks: [] }, made: [], takes: [] })).toEqual(listed)
    expect(
      await server.save({ id: 4, revision: 2, name: 'Rain study 2', score: { tracks: [] }, made: [], takes: [] }),
    ).toEqual({ ...listed, name: 'Rain study 2', revision: 3 })
    await server.remove(4)
    await server.signOut()

    expect(asked.map(({ path, init }) => `${init.method} ${path}`)).toEqual([
      'GET /arrangements',
      'GET /arrangements/4',
      'POST /arrangements',
      'PATCH /arrangements/4',
      'DELETE /arrangements/4',
      'DELETE /session',
    ])
    expect(asked[0].init.body).toBeUndefined()
    // The id is in the path, not the body; the revision it started from goes with it.
    expect(JSON.parse(asked[3].init.body as string)).toEqual({
      revision: 2,
      name: 'Rain study 2',
      score: { tracks: [] },
      made: [],
      takes: [],
    })
  })

  it('says who saved over it when a save is refused for starting from an older revision', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const theirs = { id: 4, name: 'Rain study', updated_at: '2026-10-02T05:00:00Z', revision: 5 }
    const { server } = answering(
      json({ error: 'This session was saved from somewhere else since it was opened here.', current: theirs }, 409),
      // A refusal of that status that names nothing is a refusal like any other.
      json({ error: 'No.' }, 409),
    )
    const draft = { id: 4, revision: 3, name: 'Rain study', score: { tracks: [] }, made: [], takes: [] }

    const refused = await server.save(draft).catch((error: unknown) => error)
    expect(refused).toBeInstanceOf(SessionConflict)
    expect((refused as SessionConflict).status).toBe(409)
    expect((refused as SessionConflict).message).toBe('This session was saved from somewhere else since it was opened here.')
    expect((refused as SessionConflict).theirs).toEqual({
      id: 4,
      name: 'Rain study',
      updatedAt: '2026-10-02T05:00:00Z',
      revision: 5,
    })

    const plain = await server.save(draft).catch((error: unknown) => error)
    expect(plain).toBeInstanceOf(ServerError)
    expect(plain).not.toBeInstanceOf(SessionConflict)
  })

  it('lists the account\'s own pieces and the ones shared with it apart, and says which account answered', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json({
        arrangements: [
          // Robin saved it three times since Sam last did: the row's own `revision` is Sam's last save.
          {
            id: 4,
            name: 'Rain study',
            updated_at: '2026-10-04T03:40:00Z',
            revision: 2,
            latest: 5,
            shared_with: 1,
            saved_by: { name: 'Robin', you: false },
          },
          { id: 3, name: 'Morning', updated_at: '2026-10-02T03:40:00Z', revision: 1, latest: 1, shared_with: 0, saved_by: null },
          // Saved by this account before it had a name.
          { id: 2, name: 'Dusk', updated_at: '2026-10-01T03:40:00Z', revision: 0, latest: 0, shared_with: 0, saved_by: { name: null, you: true } },
        ],
        shared: [
          {
            id: 9,
            name: 'Evening',
            updated_at: '2026-10-03T08:00:00Z',
            revision: 7,
            by: 'Robin',
            saved_by: { name: 'Robin', you: false },
            opened: false,
          },
        ],
        account: SAM,
      }),
    )

    expect(await server.list()).toEqual({
      own: [
        {
          id: 4,
          name: 'Rain study',
          updatedAt: '2026-10-04T03:40:00Z',
          // The piece's own count, which a save has to start from.
          revision: 5,
          sharedWith: 1,
          savedBy: { name: 'Robin', you: false },
        },
        { id: 3, name: 'Morning', updatedAt: '2026-10-02T03:40:00Z', revision: 1, sharedWith: 0, savedBy: null },
        { id: 2, name: 'Dusk', updatedAt: '2026-10-01T03:40:00Z', revision: 0, sharedWith: 0, savedBy: { name: null, you: true } },
      ],
      shared: [
        {
          id: 9,
          name: 'Evening',
          updatedAt: '2026-10-03T08:00:00Z',
          revision: 7,
          by: 'Robin',
          savedBy: { name: 'Robin', you: false },
          opened: false,
        },
      ],
      account: SAM,
    })
  })

  it('takes a server that lists no shared pieces at all for one from before pieces were shared', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(json({ arrangements: [] }), json({ arrangements: [], shared: [], account: SAM }))
    expect(await server.list()).toEqual({ own: [], shared: null, account: null })
    // Nothing is shared with the account: that is a list, with nothing in it.
    expect(await server.list()).toEqual({ own: [], shared: [], account: SAM })
  })

  it('says who saved over it, where the refusal names them', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const current = {
      id: 9,
      name: 'Evening',
      updated_at: '2026-10-03T08:00:00Z',
      revision: 8,
      saved_by: { name: 'Robin', you: false },
    }
    const { server } = answering(
      json({ error: 'This session was saved from somewhere else since it was opened here.', current }, 409),
    )
    const refused = await server
      .save({ id: 9, revision: 7, name: 'Evening', score: { tracks: [] }, made: [], takes: [] })
      .catch((error: unknown) => error)
    expect(refused).toBeInstanceOf(SessionConflict)
    expect((refused as SessionConflict).theirs).toEqual({
      id: 9,
      name: 'Evening',
      updatedAt: '2026-10-03T08:00:00Z',
      revision: 8,
      savedBy: { name: 'Robin', you: false },
    })
  })

  it('tells a share that ended from every other refusal of its status, whatever was asked of the piece', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const ended = { error: 'This piece is no longer shared with you.', share: 'ended' }
    const { server } = answering(
      json(ended, 403),
      json(ended, 403),
      json(ended, 403),
      // A site that is its owner's alone, the Mac app's shell, and a person a piece is shared with who asks to delete it.
      json({ error: "This site is set to be its owner's alone, so no other account signs in here." }, 403),
      json({ error: 'The app does not ask the account for that.' }, 403),
      json({ error: 'Only the person whose piece this is can do that.' }, 403),
    )
    const refusal = (asked: Promise<unknown>) => asked.then(() => null, (error: unknown) => error)
    const draft = { id: 9, revision: 7, name: 'Evening', score: { tracks: [] }, made: [], takes: [] }

    for (const refused of [
      await refusal(server.open(9)),
      await refusal(server.save(draft)),
      await refusal(server.forPiece(9).takes()),
    ]) {
      expect(refused).toBeInstanceOf(ShareEnded)
      // The piece the refused request named, with what the server said of it.
      expect(refused).toMatchObject({ id: 9, status: 403, message: 'This piece is no longer shared with you.' })
    }

    for (const [refused, said] of [
      [await refusal(server.list()), /owner's alone/],
      [await refusal(server.open(9)), /does not ask the account/],
      [await refusal(server.remove(9)), /Only the person whose piece this is/],
    ] as const) {
      expect(refused).toBeInstanceOf(ServerError)
      expect(refused).not.toBeInstanceOf(ShareEnded)
      expect(refused).toMatchObject({ status: 403, message: expect.stringMatching(said) as string })
    }
  })

  it('says which account has no such piece, where the server names it', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json({ error: 'That saved session is gone.', account: SAM }, 404),
      json({ error: 'That share has ended already.' }, 404),
      new Response('<h1>Not found</h1>', { status: 404 }),
    )
    const refusal = (asked: Promise<unknown>) => asked.then(() => null, (error: unknown) => error)

    const gone = await refusal(server.open(4))
    expect(gone).toBeInstanceOf(ServerError)
    expect(gone).toMatchObject({ status: 404, message: 'That saved session is gone.', account: SAM })
    // A refusal that names no account says nothing of one.
    expect(await refusal(server.endShare(4, 2))).toMatchObject({ status: 404, account: null })
    expect(await refusal(server.open(4))).toMatchObject({ status: 404, account: null })
  })

  it('asks for the audio of someone else\'s piece through the piece, and for an own piece\'s where it always did', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const wav = encodeWav(tone(0.25, -0.5), { bitDepth: 32 })
    const mp3 = Uint8Array.from([0x49, 0x44, 0x33, 64, 128, 32])
    const uid = '9f86d081884c7d659a2feaa0c55ad015'
    const summary = { id: 7, name: 'Evening', updated_at: '2026-10-03T08:00:00Z', revision: 3 }
    const { server, asked } = answering(
      json({ takes: ['uid-1'] }),
      json({ uid: 'uid-2' }),
      new Response(wav, { status: 200, headers: { 'Content-Type': 'audio/wav' } }),
      json({ sound_files: [uid] }),
      json({ uid }),
      new Response(mp3, { status: 200, headers: { 'Content-Type': 'application/octet-stream' } }),
      json(summary),
      json({ ...summary, score: { tracks: [] }, made: [], takes: [], files: [] }),
      json({ takes: [] }),
      json({ sound_files: [] }),
    )

    const piece = server.forPiece(7)
    expect(await piece.takes()).toEqual(['uid-1'])
    await piece.uploadTake('uid-2', new Blob([wav], { type: 'audio/wav' }))
    expect(decodeWav(await piece.takeAudio('uid 2/x')).channels[0]).toEqual(Float32Array.from([0.25, -0.5]))
    expect(await piece.soundFiles()).toEqual([uid])
    await piece.uploadSoundFile(uid, new Blob([mp3], { type: 'audio/mpeg' }))
    expect(new Uint8Array(await piece.soundFile(uid))).toEqual(mp3)
    // The piece itself is saved and opened where every piece is.
    expect(
      await piece.save({ id: 7, revision: 2, name: 'Evening', score: { tracks: [] }, made: [], takes: [] }),
    ).toMatchObject({ id: 7, revision: 3 })
    expect(await piece.open(7)).toMatchObject({ id: 7, score: { tracks: [] } })
    // And the account's own audio is asked for where it was.
    expect(await server.takes()).toEqual([])
    expect(await server.soundFiles()).toEqual([])

    expect(asked.map(({ path, init }) => `${init.method} ${path}`)).toEqual([
      'GET /arrangements/7/takes',
      'POST /arrangements/7/takes',
      'GET /arrangements/7/takes/uid%202%2Fx',
      'GET /arrangements/7/sound_files',
      'POST /arrangements/7/sound_files',
      `GET /arrangements/7/sound_files/${uid}`,
      'PATCH /arrangements/7',
      'GET /arrangements/7',
      'GET /takes',
      'GET /sound_files',
    ])
    // An upload through the piece is the same form as one to the account.
    const take = asked[1].init.body as FormData
    expect(take.get('uid')).toBe('uid-2')
    expect((take.get('audio') as File).name).toBe('uid-2.wav')
    const file = asked[4].init.body as FormData
    expect(file.get('uid')).toBe(uid)
    expect(new Uint8Array(await (file.get('audio') as File).arrayBuffer())).toEqual(mp3)
  })

  it('lists who a piece is shared with, shares it, ends a share, leaves one and takes a copy', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const shared =
      'This piece is shared with that address. An account that has it finds the piece under Shared with you. No mail is sent, so tell them yourself.'
    const { server, asked } = answering(
      json({
        shares: [
          { id: 2, hint: 'r…@example.com', since: '2026-10-03T08:00:00Z', opened: true, name: 'Robin' },
          // Nobody has opened it from that address: there is no name to show yet.
          { id: 3, hint: 'o…@example.com', since: '2026-10-04T08:00:00Z', opened: false },
        ],
      }),
      json({ message: shared }, 201),
      new Response(null, { status: 204 }),
      new Response(null, { status: 204 }),
      json({ id: 12, name: 'Evening 2', updated_at: '2026-10-05T08:00:00Z', revision: 0, left_out: ['Take 1', ''] }, 201),
    )

    expect(await server.shares(4)).toEqual([
      { id: 2, hint: 'r…@example.com', since: '2026-10-03T08:00:00Z', opened: true, name: 'Robin' },
      { id: 3, hint: 'o…@example.com', since: '2026-10-04T08:00:00Z', opened: false, name: null },
    ])
    // What the server says of it is for the person to read: it is the same whether or not the address has an account.
    expect(await server.share(4, 'robin@example.com')).toBe(shared)
    await server.endShare(4, 2)
    await server.leave(9)
    // A piece of this account's own, and the names of the sounds it was made without.
    expect(await server.copy(9)).toEqual({
      id: 12,
      name: 'Evening 2',
      updatedAt: '2026-10-05T08:00:00Z',
      revision: 0,
      leftOut: ['Take 1', ''],
    })

    expect(asked.map(({ path, init }) => `${init.method} ${path}`)).toEqual([
      'GET /arrangements/4/shares',
      'POST /arrangements/4/shares',
      'DELETE /arrangements/4/shares/2',
      'DELETE /arrangements/9/shares/mine',
      'POST /arrangements/9/copy',
    ])
    expect(JSON.parse(asked[1].init.body as string)).toEqual({ email_address: 'robin@example.com' })
    expect(asked[4].init.body).toBeUndefined()
  })

  it('lists the takes the account has, uploads one as a form and fetches one as it was uploaded', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const wav = encodeWav(tone(0.25, -0.5), { bitDepth: 32 })
    const { server, asked } = answering(
      json({ takes: ['uid-1', 7, 'uid-2'] }),
      json({ uid: 'uid-3' }, 201),
      new Response(wav, { status: 200, headers: { 'Content-Type': 'audio/wav' } }),
      json({ error: 'The audio of that take is not in your account.' }, 404),
    )

    expect(await server.takes()).toEqual(['uid-1', 'uid-2'])

    await server.uploadTake('uid-3', new Blob([wav], { type: 'audio/wav' }))
    expect(asked[1].path).toBe('/takes')
    expect(asked[1].init.method).toBe('POST')
    // The form names its own content type, boundary and all.
    expect(asked[1].init.headers).toEqual({ Accept: 'application/json', 'X-CSRF-Token': 'token-1' })
    const form = asked[1].init.body as FormData
    expect(form.get('uid')).toBe('uid-3')
    const file = form.get('audio') as File
    expect(file.name).toBe('uid-3.wav')
    expect(new Uint8Array(await file.arrayBuffer())).toEqual(new Uint8Array(wav))

    const fetched = await server.takeAudio('uid 3/x')
    expect(asked[2].path).toBe('/takes/uid%203%2Fx')
    expect(decodeWav(fetched).channels[0]).toEqual(Float32Array.from([0.25, -0.5]))

    await expect(server.takeAudio('gone')).rejects.toMatchObject({
      status: 404,
      message: 'The audio of that take is not in your account.',
    })
  })

  it('sends no take the server would refuse for its size, and says how large it is', async () => {
    const { server, asked } = answering()
    // 330 seconds in stereo at 48 kHz, as a 32-bit float WAV: only its size is read.
    const wav = { size: 330 * 48_000 * 2 * 4 + 44 } as Blob
    const refused = await server.uploadTake('uid-3', wav).catch((error: unknown) => error)
    expect(refused).toBeInstanceOf(ServerError)
    expect(refused).toMatchObject({
      status: 422,
      message: 'It comes to 121 MB as a recording, and the account takes none over 96 MB.',
    })
    expect(asked).toEqual([])
    // Through a piece that is someone else's it is the same.
    await expect(server.forPiece(7).uploadTake('uid-3', wav)).rejects.toMatchObject({ status: 422 })
    expect(asked).toEqual([])
  })

  it('lists the audio files the account has, uploads one as it is and fetches one as it was uploaded', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const mp3 = Uint8Array.from([0x49, 0x44, 0x33, 64, 128, 32])
    const uid = '9f86d081884c7d659a2feaa0c55ad015'
    const entry = { sampleId: -1, uid, name: 'drums/kick.mp3', type: 'audio/mpeg', file: `audio/files/${uid}.mp3` }
    const summary = { id: 4, name: 'Rain study', updated_at: '2026-10-02T03:40:00Z', revision: 2 }
    const { server, asked } = answering(
      json({ sound_files: [uid, 7] }),
      json({ uid }, 201),
      new Response(mp3, { status: 200, headers: { 'Content-Type': 'application/octet-stream' } }),
      json({ error: "That sound's file is not in your account." }, 404),
      json(summary),
      json({ ...summary, score: { tracks: [] }, made: [], takes: [], files: [entry] }),
    )

    expect(await server.soundFiles()).toEqual([uid])
    await server.uploadSoundFile(uid, new Blob([mp3], { type: 'audio/mpeg' }))
    expect(`${asked[1].init.method} ${asked[1].path}`).toBe('POST /sound_files')
    const form = asked[1].init.body as FormData
    expect(form.get('uid')).toBe(uid)
    const file = form.get('audio') as File
    expect(file.type).toBe('audio/mpeg')
    // Byte for byte: an MP3 stays an MP3.
    expect(new Uint8Array(await file.arrayBuffer())).toEqual(mp3)

    expect(new Uint8Array(await server.soundFile(uid))).toEqual(mp3)
    expect(asked[2].path).toBe(`/sound_files/${uid}`)
    await expect(server.soundFile('gone')).rejects.toMatchObject({ status: 404 })

    // A saved session says which audio files it carries, and is read back saying so.
    await server.save({ id: 4, name: 'Rain study', score: { tracks: [] }, made: [], takes: [], files: [entry] })
    expect(JSON.parse(asked[4].init.body as string)).toMatchObject({ files: [entry] })
    expect((await server.open(4)).files).toEqual([entry])
  })

  it('takes a server with no place for audio files to keep none', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(new Response('<h1>Not found</h1>', { status: 404 }), json({ error: 'No.' }, 500))

    expect(await server.soundFiles()).toBeNull()
    // Any other refusal is a refusal.
    await expect(server.soundFiles()).rejects.toMatchObject({ status: 500 })
  })

  it('takes a piece that is gone for gone when its audio files are asked for, not for a server that keeps none', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(json({ error: 'That saved session is gone.', account: SAM }, 404))
    // A server that names the account kept the place and answered for the piece: it is the piece that is not there.
    await expect(server.forPiece(7).soundFiles()).rejects.toMatchObject({ status: 404, account: SAM })
  })

  it('refuses an answer that is not a saved session', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(json({ arrangements: [{ id: 'four' }] }), json({ ok: true }))
    await expect(server.list()).rejects.toBeInstanceOf(ServerError)
    await expect(server.save({ name: 'x', score: {}, made: [], takes: [] })).rejects.toBeInstanceOf(ServerError)
  })
})

describe('which saved session is on the field', () => {
  it('is remembered across a reload, and forgotten when there is none', () => {
    const { storage, items } = memoryStorage()
    expect(readSessionLink(storage)).toBeNull()

    const link = {
      id: 4,
      file: null,
      name: 'Rain study',
      edited: true,
      revision: 3,
      behind: true,
      account: SAM,
      shared: null,
      mark: null,
    }
    storeSessionLink(storage, link)
    expect(readSessionLink(storage)).toEqual(link)

    storeSessionLink(storage, null)
    expect(items.has(SESSION_LINK_KEY)).toBe(false)
    expect(readSessionLink(storage)).toBeNull()
  })

  it('reads nothing from a store that is missing, broken or holds something else', () => {
    expect(readSessionLink(null)).toBeNull()
    expect(readSessionLink(memoryStorage({ [SESSION_LINK_KEY]: '{not json' }).storage)).toBeNull()
    expect(readSessionLink(memoryStorage({ [SESSION_LINK_KEY]: '{"id":"4","name":"x"}' }).storage)).toBeNull()
    // `edited` is true only when it says so.
    expect(readSessionLink(memoryStorage({ [SESSION_LINK_KEY]: '{"id":4,"name":"x"}' }).storage)).toEqual({
      id: 4,
      file: null,
      name: 'x',
      edited: false,
      // One linked before saves were counted: which revision it started from is not known.
      revision: null,
      behind: false,
      // Nor which account it was made under, and it is no piece of someone else's.
      account: null,
      shared: null,
      mark: null,
    })
    // A session on a file, in the account, or both; one on neither is no link.
    const linked = (link: object) => readSessionLink(memoryStorage({ [SESSION_LINK_KEY]: JSON.stringify(link) }).storage)
    expect(linked({ file: '/music/Rain.ambient', name: 'Rain', edited: true })).toEqual({
      id: null,
      file: '/music/Rain.ambient',
      name: 'Rain',
      edited: true,
      revision: null,
      behind: false,
      account: null,
      shared: null,
      mark: null,
    })
    // A revision and being behind are the account's: a session that is in none has neither.
    expect(linked({ file: '/music/Rain.ambient', name: 'Rain', revision: 3, behind: true })).toMatchObject({
      revision: null,
      behind: false,
    })
    expect(linked({ id: 4, file: '/music/Rain.ambient', name: 'Rain' })).toMatchObject({ id: 4, file: '/music/Rain.ambient' })
    expect(linked({ id: null, file: '', name: 'Rain' })).toBeNull()
    expect(linked({ name: 'Rain' })).toBeNull()
  })

  it('carries on when the browser will not store it', () => {
    const blocked: StorageLike = {
      getItem: () => {
        throw new Error('blocked')
      },
      setItem: () => {
        throw new Error('blocked')
      },
      removeItem: () => {
        throw new Error('blocked')
      },
    }
    expect(() =>
      storeSessionLink(blocked, {
        id: 1,
        file: null,
        name: 'x',
        edited: false,
        revision: 0,
        behind: false,
        account: null,
        shared: null,
        mark: null,
      }),
    ).not.toThrow()
    expect(() => storeSessionLink(blocked, null)).not.toThrow()
    expect(readSessionLink(blocked)).toBeNull()
  })
})

describe('names and dates', () => {
  it('saves a name the way the server will keep it', () => {
    expect(sessionName('  Rain   study \n')).toBe('Rain study')
    expect(sessionName('   ')).toBeNull()
    expect(sessionName('')).toBeNull()
    expect(sessionName('x'.repeat(200))).toHaveLength(SESSION_NAME_LENGTH)
    // Cut at a space: no trailing one is left behind.
    expect(sessionName(`${'x'.repeat(SESSION_NAME_LENGTH - 1)} tail`)).toBe('x'.repeat(SESSION_NAME_LENGTH - 1))
  })

  it('does not cut a name in the middle of a character', () => {
    // A cloud takes two places in a string, and the cut falls between them: half of one is no
    // character, and the server reads no name at all in a save that carries it.
    const cut = sessionName(`${'x'.repeat(SESSION_NAME_LENGTH - 1)}\u{1F327} tail`)
    expect(cut).toBe('x'.repeat(SESSION_NAME_LENGTH - 1))
    expect(JSON.stringify(cut)).not.toMatch(/\\ud83c/i)
    // One that fits whole is kept.
    const whole = `${'x'.repeat(SESSION_NAME_LENGTH - 2)}\u{1F327}`
    expect(sessionName(whole)).toBe(whole)
  })

  it('says when a session was saved in as little room as a list row has', () => {
    const now = new Date(2026, 9, 2, 15, 0)
    expect(savedWhen(new Date(2026, 9, 2, 14, 5).toISOString(), now)).toMatch(/05/)
    expect(savedWhen(new Date(2026, 9, 1, 14, 5).toISOString(), now)).toMatch(/^(1 Oct|Oct 1)$/)
    expect(savedWhen(new Date(2025, 2, 3, 9, 0).toISOString(), now)).toMatch(/2025/)
    expect(savedWhen('', now)).toBe('')
    expect(savedWhen('yesterday', now)).toBe('')
  })
})

describe('the made sounds a session needs', () => {
  it('are the ones it has strokes of, with what they are made from first', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE))
    made.saveSound(sound(MADE + 1, { source: MADE }))
    made.saveSound(sound(MADE + 2))
    made.saveSound(sound(MADE + 3, { source: MADE + 1 }))

    // A library sample and a sound made from one made from another.
    const score = scoreOf(arrangementOf(7, MADE + 3))
    expect(madeSoundsIn(score, made).map((entry) => entry.sampleId)).toEqual([MADE, MADE + 1, MADE + 3])
    // Nothing made in it: nothing to carry.
    expect(madeSoundsIn(scoreOf(arrangementOf(7)), made)).toEqual([])
  })

  it('leaves out one this browser no longer has the recipe for', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE + 1, { source: MADE }))
    const score = scoreOf(arrangementOf(MADE + 1, MADE + 5))
    expect(madeSoundsIn(score, made).map((entry) => entry.sampleId)).toEqual([MADE + 1])
  })
})

describe('giving sounds other ids', () => {
  it('renames everything the score keeps for a sound, and nothing else', () => {
    const score = scoreOf(arrangementOf(7, MADE))
    const renamed = parseScore(renumberSounds(score, new Map([[MADE, MADE + 9]])))

    expect(soundsOf(renamed).map((entry) => entry.sampleId)).toEqual([7, MADE + 9])
    const text = JSON.stringify(renamed)
    for (const name of [
      `"${sampleSourceId(MADE)}"`,
      `"${brushTrackName(MADE)}"`,
      `"${brushTrimId(MADE)}"`,
      `"${brushLaneId(MADE)}"`,
      `"${madeSoundUrl(MADE)}"`,
    ]) {
      expect(text).not.toContain(name)
    }
    expect(text).toContain(`"${madeSoundUrl(MADE + 9)}"`)
    expect(text).toContain(`"${brushLaneId(MADE + 9)}"`)

    // The strokes are the ones that were painted, now of the renamed sound.
    const before = new Arrangement(score).strokes
    const after = new Arrangement(renamed).strokes
    expect(after).toEqual(
      before.map((entry) =>
        entry.sampleId === MADE ? { ...entry, sampleId: MADE + 9, url: madeSoundUrl(MADE + 9) } : entry,
      ),
    )
  })

  it('hands the same score back when nothing moves', () => {
    const score = scoreOf(arrangementOf(MADE))
    expect(renumberSounds(score, new Map())).toBe(score)
    expect(renumberSounds(score, new Map([[MADE, MADE]]))).toBe(score)
  })

  it('swaps two ids without one overwriting the other', () => {
    const score = scoreOf(arrangementOf(MADE, MADE + 1))
    const swapped = parseScore(
      renumberSounds(
        score,
        new Map([
          [MADE, MADE + 1],
          [MADE + 1, MADE],
        ]),
      ),
    )
    const sounds = (from: Score) =>
      Object.fromEntries(new Arrangement(from).strokes.map((entry) => [entry.id, entry.sampleId]))
    expect(sounds(score)).toEqual({ s0: MADE, s1: MADE + 1 })
    expect(sounds(swapped)).toEqual({ s0: MADE + 1, s1: MADE })
  })
})

describe('opening a session saved in another browser', () => {
  it('adds the recipes this browser lacks under their own ids', () => {
    const made = new MadeLibrary()
    const score = scoreOf(arrangementOf(MADE + 4))
    const adopted = adoptMadeSounds(score, [sound(MADE + 4)], made)

    expect(adopted).toBe(score)
    expect(made.sound(MADE + 4)).toEqual(sound(MADE + 4))
    // The next sound made here does not take an id the session uses.
    expect(made.nextSampleId()).toBe(MADE + 5)
  })

  it('leaves a recipe it already has alone', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE))
    const listener = vi.fn()
    made.onChange(listener)

    const score = scoreOf(arrangementOf(MADE))
    expect(adoptMadeSounds(score, [sound(MADE)], made)).toBe(score)
    expect(listener).not.toHaveBeenCalled()
    expect(made.snapshot.sounds).toHaveLength(1)
  })

  it('gives a recipe a fresh id where this browser made a different sound under the same one', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE, { name: 'Made here' }))
    made.saveSound(sound(MADE + 1, { name: 'Also made here' }))

    // The other browser's first two sounds, the second made from the first.
    const theirs = [sound(MADE, { name: 'Glass' }), sound(MADE + 1, { name: 'Glass, slowed', source: MADE })]
    const score = scoreOf(arrangementOf(MADE, MADE + 1))
    const opened = parseScore(adoptMadeSounds(score, theirs, made))

    expect(made.sound(MADE)?.name).toBe('Made here')
    expect(made.sound(MADE + 1)?.name).toBe('Also made here')
    expect(made.sound(MADE + 2)).toMatchObject({ name: 'Glass', source: null })
    // What it is made from moved too, and it follows.
    expect(made.sound(MADE + 3)).toMatchObject({ name: 'Glass, slowed', source: MADE + 2 })
    expect(new Arrangement(opened).strokes.map((entry) => [entry.sampleId, entry.url])).toEqual([
      [MADE + 2, madeSoundUrl(MADE + 2)],
      [MADE + 3, madeSoundUrl(MADE + 3)],
    ])

    // Opened a second time, the recipes are found where they were put.
    const again = parseScore(adoptMadeSounds(score, theirs, made))
    expect(made.snapshot.sounds).toHaveLength(4)
    expect(new Arrangement(again).strokes.map((entry) => entry.sampleId)).toEqual([MADE + 2, MADE + 3])
  })

  it('does not hand the id it just gave one recipe to the next, which was saved under it', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE, { name: 'Made here' }))

    // Glass moves to the next free id, which is the one Bell was saved under.
    const theirs = [sound(MADE, { name: 'Glass' }), sound(MADE + 1, { name: 'Bell' })]
    const opened = parseScore(adoptMadeSounds(scoreOf(arrangementOf(MADE, MADE + 1)), theirs, made))

    expect(made.snapshot.sounds.map((entry) => [entry.sampleId, entry.name])).toEqual([
      [MADE, 'Made here'],
      [MADE + 1, 'Glass'],
      [MADE + 2, 'Bell'],
    ])
    expect(new Arrangement(opened).strokes.map((entry) => entry.sampleId)).toEqual([MADE + 1, MADE + 2])
  })

  it('gives a recipe a fresh id where a sound still being rendered here has taken the same one', () => {
    const made = new MadeLibrary()
    // A sound is being made here (Generate, or an agent's): its id is taken, and it is kept under it when the render ends.
    const mine = made.claimSampleId()
    expect(mine).toBe(MADE)

    // Meanwhile a session saved in another browser is opened, and its first sound has that id too.
    const opened = parseScore(adoptMadeSounds(scoreOf(arrangementOf(MADE)), [sound(MADE, { name: 'Glass' })], made))
    made.saveSound(sound(mine, { name: 'Made here' }))

    // Both are kept, and the session's strokes play the session's sound.
    expect(made.snapshot.sounds.map((entry) => [entry.sampleId, entry.name])).toEqual([
      [MADE + 1, 'Glass'],
      [MADE, 'Made here'],
    ])
    expect(new Arrangement(opened).strokes.map((entry) => [entry.sampleId, entry.url])).toEqual([
      [MADE + 1, madeSoundUrl(MADE + 1)],
    ])
    // The next sound made here takes neither id.
    expect(made.claimSampleId()).toBe(MADE + 2)

    // A sound that was refused has given its id up: a session's recipe saved under it keeps it.
    const refused = made.claimSampleId()
    made.releaseSampleId(refused)
    const again = adoptMadeSounds(scoreOf(arrangementOf(refused)), [sound(refused, { name: 'Bell' })], made)
    expect(made.sound(refused)?.name).toBe('Bell')
    expect(new Arrangement(parseScore(again)).strokes.map((entry) => entry.sampleId)).toEqual([refused])
  })

  it('knows a sound saved before a device changed what its numbers mean as the one this browser carried over', () => {
    // A sound through a compressor, as a session saved before kept its recipe: nothing said of versions.
    const squeezed = (sampleId: number): MadeSound => {
      const made = sound(sampleId, { name: 'Squeezed' })
      return { ...made, patch: { ...made.patch, effects: [{ deviceId: 'compressor', params: { threshold: -30, makeupDb: 6 } }] } }
    }
    const carried = {
      ...squeezed(MADE).patch,
      effects: [{ deviceId: 'compressor', params: { threshold: -30, makeupDb: 12.55 } }],
      deviceVersions: { compressor: 2, filter: 2 },
    }
    const score = scoreOf(arrangementOf(MADE))

    // This browser kept the same sound before too: read back it is carried over, and the session's is that one.
    const { storage } = memoryStorage({
      [MADE_LIBRARY_KEY]: JSON.stringify({ version: MADE_LIBRARY_VERSION, nextSampleId: MADE + 1, sounds: [squeezed(MADE)] }),
    })
    const here = new MadeLibrary(storage)
    expect(here.sound(MADE)?.patch).toEqual(carried)
    expect(adoptMadeSounds(score, [squeezed(MADE)], here)).toBe(score)
    expect(here.snapshot.sounds).toHaveLength(1)

    // A browser without it keeps it carried over, saying so: the next session that brings it finds it.
    const elsewhere = new MadeLibrary()
    expect(adoptMadeSounds(score, [squeezed(MADE)], elsewhere)).toBe(score)
    expect(elsewhere.sound(MADE)?.patch).toEqual(carried)
    expect(adoptMadeSounds(score, [squeezed(MADE)], elsewhere)).toBe(score)
    expect(elsewhere.snapshot.sounds).toHaveLength(1)
  })

  it('knows a generated sound that has followed another key since as the same sound', () => {
    const from = { seed: 42, kind: 'pad', degree: 0, chord: 'C', pitched: true } as const
    const inC = { ...from, key: { root: 0, mode: 'major' } as const }
    const inE = { ...from, chord: 'Em', key: { root: 4, mode: 'minor' } as const }
    // Saved in C; this browser has had a piece in E minor open since, and the sound went there with it.
    const saved = sound(MADE, { name: 'Warm pad C', generated: inC })
    const made = new MadeLibrary()
    made.saveSound(sound(MADE, { name: 'Warm pad Em', notes: [{ note: 64, atSec: 0, durSec: 2 }], generated: inE }))
    made.saveSound(sound(MADE + 1, { name: 'By hand' }))

    const score = scoreOf(arrangementOf(MADE))
    expect(adoptMadeSounds(score, [saved], made)).toBe(score)
    expect(made.snapshot.sounds.map((entry) => entry.name)).toEqual(['Warm pad Em', 'By hand'])

    // Kept under another id here, it is found there, and the score follows it.
    const elsewhere = new MadeLibrary()
    elsewhere.saveSound(sound(MADE, { name: 'Made here' }))
    elsewhere.saveSound(sound(MADE + 3, { name: 'Warm pad Em', generated: inE }))
    const opened = parseScore(adoptMadeSounds(score, [saved], elsewhere))
    expect(new Arrangement(opened).strokes.map((entry) => entry.sampleId)).toEqual([MADE + 3])
    expect(elsewhere.snapshot.sounds).toHaveLength(2)

    // Another seed, kind or chord is another sound, and gets an id of its own.
    for (const other of [{ seed: 43 }, { kind: 'drone' as const }, { degree: 4 }]) {
      const mine = new MadeLibrary()
      mine.saveSound(sound(MADE, { name: 'Another', generated: { ...inE, ...other } }))
      const moved = parseScore(adoptMadeSounds(score, [saved], mine))
      expect(new Arrangement(moved).strokes.map((entry) => entry.sampleId)).toEqual([MADE + 1])
      expect(mine.sound(MADE + 1)).toEqual({ ...saved, sampleId: MADE + 1 })
    }
  })

  it('keeps two sounds generated from the same seed as two', () => {
    const from = { seed: 42, kind: 'pad', degree: 0, chord: 'C', pitched: true, key: { root: 0, mode: 'major' } } as const
    const inE = { ...from, chord: 'Em', key: { root: 4, mode: 'minor' } } as const
    const theirs = [
      sound(MADE, { name: 'Warm pad C', generated: from }),
      sound(MADE + 1, { name: 'Warm pad C 2', generated: from }),
    ]
    const score = scoreOf(arrangementOf(MADE, MADE + 1))
    const ids = (opened: unknown) => new Arrangement(parseScore(opened)).strokes.map((entry) => entry.sampleId)

    // This browser has one of the two, in another key and under another id: the other is added.
    const one = new MadeLibrary()
    one.saveSound(sound(MADE, { name: 'Made here' }))
    one.saveSound(sound(MADE + 5, { name: 'Warm pad Em', generated: inE }))
    expect(ids(adoptMadeSounds(score, theirs, one))).toEqual([MADE + 5, MADE + 1])
    expect(one.sound(MADE + 1)).toEqual(theirs[1])
    expect(one.snapshot.sounds).toHaveLength(3)

    // It has the first only, under its own id: the second is not folded onto it.
    const first = new MadeLibrary()
    first.saveSound(sound(MADE, { name: 'Warm pad Em', generated: inE }))
    expect(ids(adoptMadeSounds(score, theirs, first))).toEqual([MADE, MADE + 1])
    expect(first.sound(MADE + 1)).toEqual(theirs[1])

    // It has both, each moved to another key since: both are found where they are.
    const both = new MadeLibrary()
    both.saveSound(sound(MADE, { name: 'Warm pad Em', generated: inE }))
    both.saveSound(sound(MADE + 1, { name: 'Warm pad Em 2', generated: inE }))
    expect(adoptMadeSounds(score, theirs, both)).toBe(score)
    expect(both.snapshot.sounds).toHaveLength(2)
  })

  it('skips what is not a recipe', () => {
    const made = new MadeLibrary()
    const score = scoreOf(arrangementOf(7))
    expect(adoptMadeSounds(score, [null, 'sound', { sampleId: 3 }, { ...sound(MADE), notes: 'none' }], made)).toBe(score)
    expect(made.snapshot.sounds).toEqual([])
  })
})

describe('a session, packed to be saved and unpacked to be opened', () => {
  it('comes back as it was saved, in a browser that has never seen it', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE))
    const arrangement = arrangementOf(7, MADE)

    const packed = packSession(arrangement.serialize(), made)
    expect(packed.made).toEqual([sound(MADE)])
    // Through the server and back: plain JSON.
    const saved = JSON.parse(JSON.stringify(packed)) as { score: unknown; made: unknown[] }

    const elsewhere = new MadeLibrary()
    const opened = unpackSession(saved, elsewhere)
    expect(new Arrangement(opened).strokes).toEqual(arrangement.strokes)
    expect(elsewhere.sound(MADE)).toEqual(sound(MADE))
  })

  it('leaves the folder a local sound was painted from on this computer: what is saved does not name it', () => {
    const arrangement = new Arrangement()
    arrangement.ensureSound({ sampleId: -2, name: 'Drums/Kick.wav', folder: 'Pack two' })
    arrangement.ensureSound({ sampleId: 7, name: 'Rain', url: '/rain.wav' })
    // The piece on the field keeps it, and so does what this browser stores of the field.
    expect(arrangement.serialize()).toContain('Pack two')
    const before = arrangement.serialize()

    const packed = packSession(arrangement.serialize(), new MadeLibrary())
    expect(JSON.stringify(packed)).not.toContain('Pack two')
    // Everything else of the sound is as it was: its name, and that it is a local file.
    const sources = (packed.score as { sources: { id: string; meta?: Record<string, unknown> }[] }).sources
    expect(sources.find((source) => source.id === sampleSourceId(-2))?.meta).toEqual({ name: 'Drums/Kick.wav', local: true })
    expect(sources.find((source) => source.id === sampleSourceId(7))).toEqual(arrangement.score.sources.find((source) => source.id === sampleSourceId(7)))
    // And the piece on the field is not touched by being packed.
    expect(arrangement.serialize()).toBe(before)
    // Opened again, the sound is known by its name alone, as one painted before pieces kept a folder.
    const opened = new Arrangement(unpackSession(JSON.parse(JSON.stringify(packed)) as { score: unknown; made: unknown[] }, new MadeLibrary()))
    expect(opened.snapshot.sounds.find((sound) => sound.sampleId === -2)).toMatchObject({ name: 'Drums/Kick.wav', local: true })
    expect(opened.snapshot.sounds.find((sound) => sound.sampleId === -2)).not.toHaveProperty('folder')
  })

  it('packs a score with no such folder as it is, and leaves what is no score alone', () => {
    const score = { tracks: [], sources: [{ id: '1', meta: { name: 'Rain' } }, { id: '2' }, 'odd'] }
    expect(withoutFolders(score)).toEqual(score)
    expect(withoutFolders(null)).toBeNull()
    expect(withoutFolders({ tracks: [] })).toEqual({ tracks: [] })
  })

  it('refuses what this app did not save, before anything is added to the library', () => {
    const made = new MadeLibrary()
    const unreadable = 'This saved session cannot be read by this version of the app.'
    expect(() => unpackSession({ score: { tracks: [] }, made: [sound(MADE)] }, made)).toThrow(unreadable)
    expect(() => unpackSession({ score: 'a string', made: [] }, made)).toThrow(unreadable)
    expect(() => unpackSession({ score: null, made: [] }, made)).toThrow(unreadable)
    expect(made.snapshot.sounds).toEqual([])
  })
})

describe('the takes a session needs', () => {
  const TAKE = takeSampleId(1)

  it('are the ones it has strokes of and the ones its made sounds are made from', () => {
    const made = new MadeLibrary()
    made.saveSound(sound(MADE, { source: takeSampleId(2) }))
    made.saveSound(sound(MADE + 1, { source: takeSampleId(3) }))

    const score = scoreOf(arrangementOf(7, TAKE, MADE))
    expect(takesIn(score, made)).toEqual([TAKE, takeSampleId(2)])
    expect(takesIn(scoreOf(arrangementOf(7, MADE + 9)), made)).toEqual([])
  })

  it('tells a take a saved session lists from anything else', () => {
    expect(isSavedTake(savedTake(1, 'uid-1'))).toBe(true)
    expect(isSavedTake({ ...savedTake(1, 'uid-1'), sampleId: 7 })).toBe(false)
    expect(isSavedTake({ ...savedTake(1, 'uid-1'), uid: '' })).toBe(false)
    expect(isSavedTake({ ...savedTake(1, 'uid-1'), durationSec: '1' })).toBe(false)
    expect(isSavedTake({ uid: 'uid-1' })).toBe(false)
    expect(isSavedTake(null)).toBe(false)
  })
})

describe('saving a session that uses takes', () => {
  it('uploads the audio the account lacks, as 32-bit float at the rate it was recorded at', async () => {
    const { shelf } = memoryTakeShelf([
      { number: 1, audio: tone(0.25, -0.5, 1.5) },
      { number: 2, audio: tone(0.1) },
    ])
    const account = takeAccount()

    const kept = await keepTakes(account, shelf, [takeSampleId(1), takeSampleId(2)])
    expect(kept).toEqual([savedTake(1, 'uid-1'), savedTake(2, 'uid-2')])
    expect(account.calls).toEqual(['takes', 'upload uid-1', 'upload uid-2'])

    const wav = account.kept.get('uid-1')!
    expect(readWavInfo(wav)).toMatchObject({ format: 'float', bitDepth: 32, sampleRate: 48_000, channelCount: 1 })
    // Sample for sample, over full scale included.
    expect(decodeWav(wav).channels[0]).toEqual(Float32Array.from([0.25, -0.5, 1.5]))
  })

  it('uploads a take once: saved again, or in another session, it is only named', async () => {
    const { shelf } = memoryTakeShelf([{ number: 1, audio: tone(0.25) }])
    const account = takeAccount()
    await keepTakes(account, shelf, [takeSampleId(1)])
    account.calls.length = 0

    expect(await keepTakes(account, shelf, [takeSampleId(1)])).toEqual([savedTake(1, 'uid-1')])
    expect(account.calls).toEqual(['takes'])
  })

  it('asks the account nothing for a session with no takes', async () => {
    const account = takeAccount()
    expect(await keepTakes(account, memoryTakeShelf().shelf, [])).toEqual([])
    expect(account.calls).toEqual([])
  })

  it('leaves out a take this browser no longer has, or has no audio for', async () => {
    const { shelf } = memoryTakeShelf([
      { number: 1, audio: null },
      { number: 3, audio: tone(0.3) },
    ])
    const account = takeAccount()
    expect(await keepTakes(account, shelf, [takeSampleId(1), takeSampleId(2), takeSampleId(3)])).toEqual([
      savedTake(3, 'uid-2'),
    ])
    expect([...account.kept.keys()]).toEqual(['uid-2'])
  })

  it('still names a take whose audio is gone here but is in the account', async () => {
    const { shelf } = memoryTakeShelf([{ number: 1, audio: null, uid: 'uid-a' }])
    const account = takeAccount({ 'uid-a': encodeWav(tone(0.5), { bitDepth: 32 }) })
    expect(await keepTakes(account, shelf, [takeSampleId(1)])).toEqual([savedTake(1, 'uid-a')])
  })

  it('does not save the session when an upload fails, and names the take the account would not store', async () => {
    const { shelf } = memoryTakeShelf([
      { number: 1, audio: tone(0.25) },
      { number: 2, audio: tone(0.5) },
    ])
    const account = takeAccount()
    const upload = account.uploadTake
    account.uploadTake = async (uid, wav) => {
      if (uid === 'uid-2') throw new ServerError('Audio must be smaller than 96MB', 422)
      await upload(uid, wav)
    }
    const refused = await keepTakes(account, shelf, [takeSampleId(1), takeSampleId(2)]).catch((error: unknown) => error)
    expect(refused).toBeInstanceOf(ServerError)
    expect(refused).toMatchObject({
      status: 422,
      message: '“Take 2” could not be stored. Audio must be smaller than 96MB',
    })
  })

  it('sends a take kept from an audio file to the account’s own under that file’s uid, as it is', async () => {
    const { shelf } = memoryTakeShelf([{ number: 1, audio: tone(0.25), uid: FILE_UID }])
    const account = takeAccount()

    expect(await keepTakes(account, shelf, [takeSampleId(1)])).toEqual([savedTake(1, FILE_UID)])
    expect(account.calls).toEqual(['takes', `upload ${FILE_UID}`])
    expect(await shelf.withUid(FILE_UID)).toBe(takeSampleId(1))
  })

  it('passes on a share that ended, and a server that could not be reached, as they were said', async () => {
    const { shelf } = memoryTakeShelf([{ number: 1, audio: tone(0.25) }])
    const account = takeAccount()
    const ended = new ShareEnded('This piece is no longer shared with you.', 7)
    account.uploadTake = async () => {
      throw ended
    }
    await expect(keepTakes(account, shelf, [takeSampleId(1)])).rejects.toBe(ended)

    const unreachable = new ServerError('The server could not be reached.', 0)
    account.uploadTake = async () => {
      throw unreachable
    }
    await expect(keepTakes(account, shelf, [takeSampleId(1)])).rejects.toBe(unreachable)
  })
})

describe('saving someone else’s piece that uses takes', () => {
  const UUID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/
  const RECORDED = '0b0e7f52-5d0c-4d53-9d58-0c9f4f6f2a11'

  it('gives a take kept from an audio file a uid of its own before it goes up, and names it by that', async () => {
    const { shelf } = memoryTakeShelf([
      { number: 1, audio: tone(0.25, -0.5), uid: FILE_UID },
      { number: 2, audio: tone(0.5), uid: `${FILE_UID}-2` },
    ])
    // The audio the piece names, in its owner's account.
    const account = takeAccount()

    const kept = await keepTakes(account, shelf, [takeSampleId(1), takeSampleId(2)], { theirs: true })
    const [first, second] = kept.map((take) => take.uid)
    expect(first).toMatch(UUID)
    expect(second).toMatch(UUID)
    expect(second).not.toBe(first)
    expect(kept).toEqual([savedTake(1, first), savedTake(2, second)])
    expect(account.calls).toEqual(['takes', `upload ${first}`, `upload ${second}`])
    expect([...account.kept.keys()]).toEqual([first, second])
    expect(decodeWav(account.kept.get(first)!).channels[0]).toEqual(Float32Array.from([0.25, -0.5]))

    // The shelf has each under that uid from here on: saved again, it is only named.
    expect(await shelf.withUid(first)).toBe(takeSampleId(1))
    expect(await shelf.withUid(second)).toBe(takeSampleId(2))
    expect(await shelf.withUid(FILE_UID)).toBeNull()
    expect(await shelf.withUid(`${FILE_UID}-2`)).toBeNull()
    account.calls.length = 0
    expect(await keepTakes(account, shelf, [takeSampleId(1), takeSampleId(2)], { theirs: true })).toEqual(kept)
    expect(account.calls).toEqual(['takes'])
  })

  it('leaves a take the piece lists under the uid it has, and sends nothing for it', async () => {
    const { shelf } = memoryTakeShelf([{ number: 1, audio: tone(0.25), uid: FILE_UID }])
    // Its owner put it there under the file's uid.
    const account = takeAccount({ [FILE_UID]: encodeWav(tone(0.25), { bitDepth: 32 }) })

    expect(await keepTakes(account, shelf, [takeSampleId(1)], { theirs: true })).toEqual([savedTake(1, FILE_UID)])
    expect(account.calls).toEqual(['takes'])
    expect(await shelf.withUid(FILE_UID)).toBe(takeSampleId(1))
  })

  it('sends a recorded take under the uid it has', async () => {
    const { shelf } = memoryTakeShelf([{ number: 1, audio: tone(0.25), uid: RECORDED }])
    const account = takeAccount()

    expect(await keepTakes(account, shelf, [takeSampleId(1)], { theirs: true })).toEqual([savedTake(1, RECORDED)])
    expect(account.calls).toEqual(['takes', `upload ${RECORDED}`])
  })

  it('leaves a take with no audio here out, under the uid it had', async () => {
    const { shelf } = memoryTakeShelf([{ number: 1, audio: null, uid: FILE_UID }])
    const account = takeAccount()

    expect(await keepTakes(account, shelf, [takeSampleId(1)], { theirs: true })).toEqual([])
    expect(account.calls).toEqual(['takes'])
    expect(await shelf.withUid(FILE_UID)).toBe(takeSampleId(1))
  })
})

describe('opening a session that uses takes', () => {
  const wav = (...values: number[]) => encodeWav(tone(...values), { bitDepth: 32 })

  it('uses a take this browser already has where it is, and fetches nothing', async () => {
    const { shelf } = memoryTakeShelf([{ number: 1, audio: tone(0.25), uid: 'uid-a' }])
    const account = takeAccount({ 'uid-a': wav(0.25) })

    const moved = await fetchTakes(account, shelf, [savedTake(1, 'uid-a')])
    expect([...moved]).toEqual([[takeSampleId(1), takeSampleId(1)]])
    expect(account.calls).toEqual([])
  })

  it('brings what was played in a take with it, and only where it is notes', async () => {
    const notes = [{ note: 60, atSec: 0, durSec: 1, gain: 0.5, fingers: { bend: [[0, 0], [0.5, 2]] } }]
    for (const [said, kept] of [[notes, notes], ['notes', undefined]] as const) {
      const { shelf, summaries } = memoryTakeShelf([])
      const account = takeAccount({ 'uid-a': wav(0.25) })
      await fetchTakes(account, shelf, [{ ...savedTake(1, 'uid-a'), notes: said }])
      const [take] = [...summaries.values()]
      expect(take?.notes).toEqual(kept)
    }
  })

  it('fetches a take recorded elsewhere and keeps it under an id that is free here', async () => {
    // This browser has a Take 1 of its own.
    const { shelf, summaries, audio } = memoryTakeShelf([{ number: 1, audio: tone(0.9) }])
    const account = takeAccount({ 'uid-a': wav(0.25, -0.5) })

    const moved = await fetchTakes(account, shelf, [savedTake(1, 'uid-a', { name: 'Left hand', sampleRate: 44_100 })])
    expect([...moved]).toEqual([[takeSampleId(1), takeSampleId(2)]])
    expect(summaries.get(takeSampleId(2))).toEqual({
      id: takeSampleId(2),
      uid: 'uid-a',
      name: 'Left hand',
      durationSec: 1,
      channelCount: 1,
      // What the file says, not what the session said of it.
      sampleRate: 48_000,
      createdAt: 1_001,
    })
    expect(audio.get(takeSampleId(2))?.channels[0]).toEqual(Float32Array.from([0.25, -0.5]))
    expect(audio.get(takeSampleId(1))?.channels[0]).toEqual(Float32Array.from([0.9]))

    // Opened again, it is here already.
    account.calls.length = 0
    expect([...(await fetchTakes(account, shelf, [savedTake(1, 'uid-a')]))]).toEqual([
      [takeSampleId(1), takeSampleId(2)],
    ])
    expect(account.calls).toEqual([])
  })

  it('gives a take the account no longer has an id with nothing behind it', async () => {
    const { shelf, audio } = memoryTakeShelf([{ number: 1, audio: tone(0.9) }])
    const account = takeAccount({ 'uid-b': new ArrayBuffer(12) })

    const moved = await fetchTakes(account, shelf, [savedTake(1, 'uid-gone'), savedTake(2, 'uid-b')])
    // Not this browser's own Take 1, which is another recording.
    expect([...moved]).toEqual([
      [takeSampleId(1), takeSampleId(2)],
      [takeSampleId(2), takeSampleId(3)],
    ])
    expect(audio.has(takeSampleId(2))).toBe(false)
    expect(audio.has(takeSampleId(3))).toBe(false)
  })

  it('gives a take the session names but lists nothing for an id with nothing behind it', async () => {
    const TAKE = takeSampleId(1)
    const theirs = new MadeLibrary()
    theirs.saveSound(sound(MADE, { source: takeSampleId(2) }))
    // Saved with the audio of both takes gone there: `keepTakes` left them out.
    const packed = JSON.parse(JSON.stringify(packSession(arrangementOf(TAKE, MADE).serialize(), theirs))) as {
      score: unknown
      made: unknown[]
      takes: unknown[]
    }
    expect(packed.takes).toEqual([])
    expect(takesNamedBy(packed)).toEqual([TAKE, takeSampleId(2)])

    // This browser has a Take 1 of its own, which is another recording.
    const { shelf } = memoryTakeShelf([{ number: 1, audio: tone(0.9) }])
    const account = takeAccount()
    const moved = await fetchTakes(account, shelf, packed.takes, takesNamedBy(packed))
    expect([...moved]).toEqual([
      [TAKE, takeSampleId(2)],
      [takeSampleId(2), takeSampleId(3)],
    ])
    expect(account.calls).toEqual([])

    const mine = new MadeLibrary()
    expect(JSON.stringify(unpackSession(packed, mine, moved))).not.toContain(`"${takeUrl(TAKE)}"`)
    expect(mine.sound(MADE)?.source).toBe(takeSampleId(3))
  })

  it('stops when the account cannot be reached, with nothing half opened', async () => {
    const { shelf } = memoryTakeShelf()
    const account = takeAccount()
    account.takeAudio = async () => {
      throw new ServerError('The server could not be reached.', 0)
    }
    await expect(fetchTakes(account, shelf, [savedTake(1, 'uid-a')])).rejects.toMatchObject({ status: 0 })
  })

  it('passes over what is not a take, and a take listed twice', async () => {
    const { shelf } = memoryTakeShelf()
    const account = takeAccount({ 'uid-a': wav(0.25) })
    const moved = await fetchTakes(account, shelf, [null, { uid: 'uid-a' }, savedTake(1, 'uid-a'), savedTake(1, 'uid-a')])
    expect([...moved]).toEqual([[takeSampleId(1), takeSampleId(1)]])
    expect(account.calls).toEqual(['fetch uid-a'])
  })

  it('renumbers the score, and a made sound made from a take, to where the takes went', async () => {
    const TAKE = takeSampleId(1)
    const theirs = new MadeLibrary()
    theirs.saveSound(sound(MADE, { source: TAKE }))
    const arrangement = arrangementOf(TAKE, MADE)
    const packed = JSON.parse(
      JSON.stringify(packSession(arrangement.serialize(), theirs, [savedTake(1, 'uid-a')])),
    ) as { score: unknown; made: unknown[]; takes: unknown[] }
    expect(packed.takes).toEqual([savedTake(1, 'uid-a')])

    const { shelf } = memoryTakeShelf([{ number: 1, audio: tone(0.9) }])
    const moved = await fetchTakes(takeAccount({ 'uid-a': wav(0.25) }), shelf, packed.takes)
    const mine = new MadeLibrary()
    const opened = new Arrangement(unpackSession(packed, mine, moved))

    expect(opened.strokes.map((entry) => [entry.sampleId, entry.url])).toEqual([
      [takeSampleId(2), takeUrl(takeSampleId(2))],
      [MADE, madeSoundUrl(MADE)],
    ])
    expect(JSON.stringify(opened.score)).not.toContain(`"${takeUrl(TAKE)}"`)
    expect(mine.sound(MADE)?.source).toBe(takeSampleId(2))
  })

  it('knows a session this app saved before anything is fetched for it', () => {
    expect(isReadableSession({ score: JSON.parse(arrangementOf(7).serialize()) })).toBe(true)
    expect(isReadableSession({ score: { tracks: [] } })).toBe(false)
    expect(isReadableSession({ score: 'a string' })).toBe(false)
  })
})
