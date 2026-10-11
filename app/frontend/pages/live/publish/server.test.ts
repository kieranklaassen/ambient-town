// The Rails app's endpoints for an account's published pieces: what each is
// asked, and how its answers and its refusals are read. And the one thing
// the server checks of the audio itself, held here against the page's own
// encoder: a file it writes begins as the server says an MP3 does.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { encodeMp3 } from '@/audio/mp3'
import { PLACE } from '@/lib/place'
import { ServerError } from '../saved-sessions'
import { WrongOffset } from '../soundcloud/server'
import { NoRoom, railsPublishServer } from './server'

afterEach(() => {
  vi.unstubAllGlobals()
})

function answering(...responses: (Response | Error)[]) {
  const asked: { path: string; init: RequestInit }[] = []
  const send = vi.fn(async (path: RequestInfo | URL, init?: RequestInit) => {
    asked.push({ path: String(path), init: init ?? {} })
    const next = responses.shift()
    if (!next) throw new Error('no more answers')
    if (next instanceof Error) throw next
    return next
  })
  return { server: railsPublishServer(send as typeof fetch), asked }
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })
}

const PLACE_ADDRESS = `https://ambient.town${PLACE.path}`
const ADDRESS = `${PLACE_ADDRESS}/low-tide-k3x9qa`

/** A piece as Rails answers with it. */
function served(patch: Record<string, unknown> = {}) {
  return {
    uid: 'c0ffee-0001',
    kind: 'audio',
    status: 'receiving',
    title: 'Low tide',
    duration: 361.2,
    byte_size: 14_448_000,
    bytes_received: 0,
    published_at: null,
    published_on: null,
    address: ADDRESS,
    ...patch,
  }
}

/** The same piece as the page holds it. */
function held(patch: Record<string, unknown> = {}) {
  return {
    uid: 'c0ffee-0001',
    kind: 'audio',
    status: 'receiving',
    title: 'Low tide',
    durationSec: 361.2,
    byteSize: 14_448_000,
    bytesReceived: 0,
    audioByteSize: null,
    audioBytesReceived: 0,
    publishedAt: null,
    publishedOn: null,
    address: ADDRESS,
    ...patch,
  }
}

const PUBLISHED = { status: 'published', bytes_received: 14_448_000, published_at: '2026-10-07T01:02:03Z', published_on: '7 October 2026' }
const PUBLISHED_HELD = { status: 'published', bytesReceived: 14_448_000, publishedAt: '2026-10-07T01:02:03Z', publishedOn: '7 October 2026' }

const LIMITS = { pieces: 20, bytes: 262_144_000, piece_bytes: 62_914_560 }

/** The list as Rails answers with it. */
function list(patch: Record<string, unknown> = {}) {
  return {
    pieces: [served(PUBLISHED)],
    limits: LIMITS,
    used: { pieces: 1, bytes: 14_448_000 },
    place: PLACE_ADDRESS,
    name: 'Ada',
    ...patch,
  }
}

describe('the account’s published pieces', () => {
  it('are read with the limits, what is used, the place’s address and the account’s name', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(json(list()))

    expect(await server.list()).toEqual({
      pieces: [held(PUBLISHED_HELD)],
      limits: { pieces: 20, bytes: 262_144_000, pieceBytes: 62_914_560 },
      used: { pieces: 1, bytes: 14_448_000 },
      place: PLACE_ADDRESS,
      name: 'Ada',
    })
    expect(asked).toHaveLength(1)
    expect(asked[0].path).toBe('/published')
    expect(asked[0].init.method).toBe('GET')
    expect(asked[0].init.credentials).toBe('same-origin')
    expect(asked[0].init.headers).toEqual({ Accept: 'application/json', 'X-CSRF-Token': 'token-1' })
  })

  it('are read for an account with no name and nothing published', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(json(list({ pieces: [], used: { pieces: 0, bytes: 0 }, name: null })))

    expect(await server.list()).toMatchObject({ pieces: [], used: { pieces: 0, bytes: 0 }, name: null })
  })

  it('are read with the size of the audio beside a playable piece and how much of it the server has', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const both = served({
      ...PUBLISHED,
      uid: 'c0ffee-0002',
      kind: 'playable',
      byte_size: 2_097_152,
      bytes_received: 2_097_152,
      audio_byte_size: 14_448_000,
      audio_bytes_received: 14_448_000,
    })
    // Still coming in: the piece's own file is there, and the audio beside it is part of the way.
    const coming = served({
      uid: 'c0ffee-0003',
      kind: 'playable',
      byte_size: 2_097_152,
      bytes_received: 2_097_152,
      audio_byte_size: 14_448_000,
      audio_bytes_received: 8_388_608,
    })
    const { server } = answering(json(list({ pieces: [both, coming, served(PUBLISHED)] })))

    const { pieces } = await server.list()
    expect(pieces[0]).toEqual(
      held({
        ...PUBLISHED_HELD,
        uid: 'c0ffee-0002',
        kind: 'playable',
        byteSize: 2_097_152,
        bytesReceived: 2_097_152,
        audioByteSize: 14_448_000,
        audioBytesReceived: 14_448_000,
      }),
    )
    expect(pieces[1]).toMatchObject({ bytesReceived: 2_097_152, audioByteSize: 14_448_000, audioBytesReceived: 8_388_608 })
    // The audio piece says nothing of audio beside it: it has none, and none of it has come.
    expect(pieces[2]).toMatchObject({ kind: 'audio', audioByteSize: null, audioBytesReceived: 0 })
  })

  it('take a piece to have no audio beside it where the server says null, nothing, or something that is no number', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const playable = served({ ...PUBLISHED, kind: 'playable', byte_size: 8192, bytes_received: 8192 })
    const { server } = answering(
      json(
        list({
          pieces: [
            { ...playable, uid: 'c0ffee-0002', audio_byte_size: null, audio_bytes_received: 0 },
            // A server from before a playable piece could have audio beside it.
            { ...playable, uid: 'c0ffee-0003' },
            { ...playable, uid: 'c0ffee-0004', audio_byte_size: '14448000', audio_bytes_received: 'all of it' },
          ],
        }),
      ),
    )

    const { pieces } = await server.list()
    expect(pieces.map((piece) => [piece.audioByteSize, piece.audioBytesReceived])).toEqual([
      [null, 0],
      [null, 0],
      [null, 0],
    ])
  })
})

describe('announcing a piece', () => {
  it('posts a form: the uid, the kind, the text, the size, the length, the wave and both covers', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(json(served(), 201))
    const wave = Array.from({ length: 120 }, (_, point) => point % 101)

    const piece = await server.announce({
      uid: 'c0ffee-0001',
      kind: 'audio',
      title: 'Low tide',
      description: 'An ambient piece.\nIn D dorian.',
      tags: ['ambient', 'tape loop'],
      byteSize: 14_448_000,
      audioByteSize: null,
      durationSec: 361.2,
      wave,
      cover: new Blob(['large'], { type: 'image/jpeg' }),
      coverSmall: new Blob(['small'], { type: 'image/jpeg' }),
    })

    expect(piece).toEqual(held())
    expect(asked[0].path).toBe('/published')
    expect(asked[0].init.method).toBe('POST')
    // A form names its own type, with the boundary between its parts.
    expect(asked[0].init.headers).toEqual({ Accept: 'application/json', 'X-CSRF-Token': 'token-1' })
    const form = asked[0].init.body as FormData
    expect(form).toBeInstanceOf(FormData)
    expect([...new Set(form.keys())].sort()).toEqual(
      ['byte_size', 'cover', 'cover_small', 'description', 'duration', 'kind', 'tags[]', 'title', 'uid', 'wave[]'].sort(),
    )
    expect(form.get('uid')).toBe('c0ffee-0001')
    expect(form.get('kind')).toBe('audio')
    expect(form.get('title')).toBe('Low tide')
    expect(form.get('description')).toBe('An ambient piece.\nIn D dorian.')
    expect(form.getAll('tags[]')).toEqual(['ambient', 'tape loop'])
    expect(form.get('byte_size')).toBe('14448000')
    // An audio piece is its own audio: nothing is said of audio beside it.
    expect(form.has('audio_byte_size')).toBe(false)
    expect(form.get('duration')).toBe('361.2')
    expect(form.getAll('wave[]')).toEqual(wave.map(String))
    const large = form.get('cover') as File
    expect(large.type).toBe('image/jpeg')
    expect(await large.text()).toBe('large')
    const small = form.get('cover_small') as File
    expect(small.type).toBe('image/jpeg')
    expect(await small.text()).toBe('small')
  })

  it('announces a playable piece as that kind, with no wave, and reads the kind back', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server, asked } = answering(json(served({ kind: 'playable', duration: 32, byte_size: 8192 }), 201))

    const piece = await server.announce({
      uid: 'c0ffee-0002',
      kind: 'playable',
      title: 'A small town',
      description: '',
      tags: [],
      byteSize: 8192,
      audioByteSize: null,
      durationSec: 32,
      wave: [],
      cover: null,
      coverSmall: null,
    })

    const form = asked[0].init.body as FormData
    expect(form.get('kind')).toBe('playable')
    expect(form.get('duration')).toBe('32')
    expect(form.has('wave[]')).toBe(false)
    // It is one file: the form has no field for audio beside it.
    expect(form.has('audio_byte_size')).toBe(false)
    expect(piece).toMatchObject({ kind: 'playable', durationSec: 32, byteSize: 8192, audioByteSize: null, audioBytesReceived: 0 })
  })

  it('announces a playable piece with audio beside it by the size of that audio, with the audio’s length and wave', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server, asked } = answering(
      json(served({ kind: 'playable', byte_size: 2_097_152, audio_byte_size: 14_448_000, audio_bytes_received: 0 }), 201),
    )
    const wave = Array.from({ length: 120 }, (_, point) => point % 101)

    const piece = await server.announce({
      uid: 'c0ffee-0001',
      kind: 'playable',
      title: 'Low tide',
      description: '',
      tags: [],
      byteSize: 2_097_152,
      audioByteSize: 14_448_000,
      durationSec: 361.2,
      wave,
      cover: null,
      coverSmall: null,
    })

    const form = asked[0].init.body as FormData
    expect([...new Set(form.keys())].sort()).toEqual(
      ['audio_byte_size', 'byte_size', 'description', 'duration', 'kind', 'title', 'uid', 'wave[]'].sort(),
    )
    // One piece, announced as playable: the two sizes are its own file's and the audio's.
    expect(form.get('kind')).toBe('playable')
    expect(form.get('byte_size')).toBe('2097152')
    expect(form.get('audio_byte_size')).toBe('14448000')
    expect(form.getAll('audio_byte_size')).toHaveLength(1)
    expect(form.get('duration')).toBe('361.2')
    expect(form.getAll('wave[]')).toEqual(wave.map(String))
    expect(piece).toEqual(held({ kind: 'playable', byteSize: 2_097_152, audioByteSize: 14_448_000 }))
  })

  it('takes a piece for audio where the server says no kind, as one from before there were two', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { kind: _none, ...before } = served(PUBLISHED)
    const { server } = answering(json(list({ pieces: [before, { ...before, uid: 'c0ffee-0003', kind: 'something else' }] })))

    expect((await server.list()).pieces.map((piece) => piece.kind)).toEqual(['audio', 'audio'])
  })

  it('leaves the tags and the covers off when there are none', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server, asked } = answering(json(served(), 201))

    await server.announce({
      uid: 'c0ffee-0001',
      kind: 'audio',
      title: 'Low tide',
      description: '',
      tags: [],
      byteSize: 44,
      audioByteSize: null,
      durationSec: 1,
      wave: [],
      cover: null,
      coverSmall: null,
    })

    const form = asked[0].init.body as FormData
    expect(form.has('tags[]')).toBe(false)
    expect(form.has('wave[]')).toBe(false)
    expect(form.has('cover')).toBe(false)
    expect(form.has('cover_small')).toBe(false)
    expect(form.get('description')).toBe('')
  })

  it('reads the piece the server already has when the same uid is announced twice', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(json(served({ bytes_received: 8_388_608 })))

    const piece = await server.announce({
      uid: 'c0ffee-0001',
      kind: 'audio',
      title: 'Low tide',
      description: '',
      tags: [],
      byteSize: 14_448_000,
      audioByteSize: null,
      durationSec: 361.2,
      wave: [],
      cover: null,
      coverSmall: null,
    })
    expect(piece).toEqual(held({ bytesReceived: 8_388_608 }))
  })

  it('reads how much the server already has of each of the two files of a piece that is announced twice', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json(
        served({
          kind: 'playable',
          byte_size: 2_097_152,
          bytes_received: 2_097_152,
          audio_byte_size: 14_448_000,
          audio_bytes_received: 8_388_608,
        }),
      ),
    )

    const piece = await server.announce({
      uid: 'c0ffee-0001',
      kind: 'playable',
      title: 'Low tide',
      description: '',
      tags: [],
      byteSize: 2_097_152,
      audioByteSize: 14_448_000,
      durationSec: 361.2,
      wave: [],
      cover: null,
      coverSmall: null,
    })
    expect(piece).toEqual(
      held({
        kind: 'playable',
        byteSize: 2_097_152,
        bytesReceived: 2_097_152,
        audioByteSize: 14_448_000,
        audioBytesReceived: 8_388_608,
      }),
    )
  })

  it('hands on a refusal for want of room with the limits and what is used', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const full = 'This account holds 20 published pieces, which is the most it can. Take one down to make room.'
    const { server } = answering(
      json({ error: full, limits: LIMITS, used: { pieces: 20, bytes: 43_000_000 } }, 422),
      json({ error: 'Give the piece a title.' }, 422),
    )
    const announced = {
      uid: 'c0ffee-0001',
      kind: 'audio',
      title: 'Low tide',
      description: '',
      tags: [],
      byteSize: 14_448_000,
      audioByteSize: null,
      durationSec: 361.2,
      wave: [],
      cover: null,
      coverSmall: null,
    }

    const refused = await server.announce(announced).catch((error: unknown) => error)
    expect(refused).toBeInstanceOf(NoRoom)
    expect(refused).toBeInstanceOf(ServerError)
    expect(refused).toMatchObject({
      status: 422,
      message: full,
      limits: { pieces: 20, bytes: 262_144_000, pieceBytes: 62_914_560 },
      used: { pieces: 20, bytes: 43_000_000 },
    })

    // Any other refusal is the sentence and the status, no more.
    const bad = await server.announce({ ...announced, title: '' }).catch((error: unknown) => error)
    expect(bad).not.toBeInstanceOf(NoRoom)
    expect(bad).toMatchObject({ status: 422, message: 'Give the piece a title.' })
  })

  it('says what the server said when the disk is full, the account is asking too often, or nobody is signed in', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json({ error: 'The server has too little room left for another piece.' }, 507),
      json({ error: 'That is a lot of publishing. Try again in a minute.' }, 429),
      json({ error: 'Sign in to publish a piece.' }, 401),
    )
    const announced = {
      uid: 'c0ffee-0001',
      kind: 'audio',
      title: 'Low tide',
      description: '',
      tags: [],
      byteSize: 44,
      audioByteSize: null,
      durationSec: 1,
      wave: [],
      cover: null,
      coverSmall: null,
    }

    await expect(server.announce(announced)).rejects.toMatchObject({
      status: 507,
      message: 'The server has too little room left for another piece.',
    })
    await expect(server.announce(announced)).rejects.toMatchObject({
      status: 429,
      message: 'That is a lot of publishing. Try again in a minute.',
    })
    await expect(server.announce(announced)).rejects.toMatchObject({ status: 401, message: 'Sign in to publish a piece.' })
  })
})

describe('a slice of the audio', () => {
  it('goes as raw bytes at its offset, and the answer says how far the piece is', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(json(served({ bytes_received: 8_388_608 })), json(served(PUBLISHED)))
    const slice = new Blob(['ID3'])

    expect(await server.sendSlice('c0ffee-0001', 0, slice)).toEqual(held({ bytesReceived: 8_388_608 }))
    expect(asked[0].path).toBe('/published/c0ffee-0001/audio?offset=0')
    expect(asked[0].init.method).toBe('PUT')
    expect(asked[0].init.headers).toEqual({
      Accept: 'application/json',
      'Content-Type': 'application/octet-stream',
      'X-CSRF-Token': 'token-1',
    })
    expect(asked[0].init.body).toBe(slice)

    // The last byte publishes it.
    expect(await server.sendSlice('c0ffee-0001', 8_388_608, slice)).toEqual(held(PUBLISHED_HELD))
    expect(asked[1].path).toBe('/published/c0ffee-0001/audio?offset=8388608')
  })

  it('says how many bytes the server has when it lands at the wrong offset', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json({ error: 'The server has 4194304 bytes of this piece.', bytes_received: 4_194_304 }, 409),
    )

    const wrong = await server.sendSlice('c0ffee-0001', 8_388_608, new Blob(['x'])).catch((error: unknown) => error)
    expect(wrong).toBeInstanceOf(WrongOffset)
    expect(wrong).toMatchObject({ status: 409, bytesReceived: 4_194_304 })
  })

  it('goes to the audio’s address when nothing says which file it is of, and when audio is said', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server, asked } = answering(json(served({ bytes_received: 3 })), json(served({ bytes_received: 6 })))
    const slice = new Blob(['ID3'])

    await server.sendSlice('c0ffee-0001', 0, slice)
    await server.sendSlice('c0ffee-0001', 3, slice, 'audio')
    expect(asked.map((each) => each.path)).toEqual([
      '/published/c0ffee-0001/audio?offset=0',
      '/published/c0ffee-0001/audio?offset=3',
    ])
  })

  it('says what the server said when the bytes are not an MP3’s, the piece is gone, or the disk refused them', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json({ error: 'That is not an MP3. Nothing was published.' }, 422),
      json({ error: 'That piece is no longer being received. Press Publish to send it again.' }, 404),
      json({ error: 'The server’s disk is full. Nothing was published.' }, 507),
    )
    const slice = new Blob(['x'])

    const not = await server.sendSlice('c0ffee-0001', 0, slice).catch((error: unknown) => error)
    expect(not).not.toBeInstanceOf(NoRoom)
    expect(not).toMatchObject({ status: 422, message: 'That is not an MP3. Nothing was published.' })
    await expect(server.sendSlice('c0ffee-0001', 0, slice)).rejects.toMatchObject({
      status: 404,
      message: 'That piece is no longer being received. Press Publish to send it again.',
    })
    await expect(server.sendSlice('c0ffee-0001', 0, slice)).rejects.toMatchObject({
      status: 507,
      message: 'The server’s disk is full. Nothing was published.',
    })
  })
})

describe('a slice of the piece’s own file, where audio goes beside it', () => {
  /** A playable piece of 12 MB that was announced with 14,448,000 bytes of audio beside it. */
  const both = { kind: 'playable', byte_size: 12_582_912, audio_byte_size: 14_448_000, audio_bytes_received: 0 }
  const bothHeld = { kind: 'playable', byteSize: 12_582_912, audioByteSize: 14_448_000, audioBytesReceived: 0 }

  it('goes as raw bytes to an address of its own, at its offset, and the answer says how far each file is', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(
      json(served({ ...both, bytes_received: 8_388_608 })),
      json(served({ ...both, bytes_received: 12_582_912 })),
      json(served({ ...both, bytes_received: 12_582_912, audio_bytes_received: 8_388_608 })),
    )
    const slice = new Blob(['PK'])

    expect(await server.sendSlice('c0ffee-0001', 0, slice, 'piece')).toEqual(held({ ...bothHeld, bytesReceived: 8_388_608 }))
    expect(asked[0].path).toBe('/published/c0ffee-0001/piece?offset=0')
    expect(asked[0].init.method).toBe('PUT')
    expect(asked[0].init.headers).toEqual({
      Accept: 'application/json',
      'Content-Type': 'application/octet-stream',
      'X-CSRF-Token': 'token-1',
    })
    expect(asked[0].init.body).toBe(slice)

    // Its last byte leaves the audio to come: the piece is not published yet.
    expect(await server.sendSlice('c0ffee-0001', 8_388_608, slice, 'piece')).toEqual(
      held({ ...bothHeld, bytesReceived: 12_582_912 }),
    )
    expect(asked[1].path).toBe('/published/c0ffee-0001/piece?offset=8388608')

    // The audio beside it goes where audio goes, counted from its own first byte.
    expect(await server.sendSlice('c0ffee-0001', 0, new Blob(['ID3']), 'audio')).toEqual(
      held({ ...bothHeld, bytesReceived: 12_582_912, audioBytesReceived: 8_388_608 }),
    )
    expect(asked[2].path).toBe('/published/c0ffee-0001/audio?offset=0')
  })

  it('reads the piece as published from the answer to the byte that leaves nothing of either file to come', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server, asked } = answering(
      json(served({ ...both, ...PUBLISHED, bytes_received: 12_582_912, audio_bytes_received: 14_448_000 })),
    )

    expect(await server.sendSlice('c0ffee-0001', 8_388_608, new Blob(['x']), 'audio')).toEqual(
      held({ ...bothHeld, ...PUBLISHED_HELD, bytesReceived: 12_582_912, audioBytesReceived: 14_448_000 }),
    )
    expect(asked[0].path).toBe('/published/c0ffee-0001/audio?offset=8388608')
  })

  it('says how many bytes of that file the server has when it lands at the wrong offset', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server, asked } = answering(
      json({ error: 'The server has 4194304 bytes of this file. Carry on from there.', bytes_received: 4_194_304 }, 409),
    )

    const wrong = await server.sendSlice('c0ffee-0001', 8_388_608, new Blob(['x']), 'piece').catch((error: unknown) => error)
    expect(asked[0].path).toBe('/published/c0ffee-0001/piece?offset=8388608')
    expect(wrong).toBeInstanceOf(WrongOffset)
    expect(wrong).toMatchObject({
      status: 409,
      bytesReceived: 4_194_304,
      message: 'The server has 4194304 bytes of this file. Carry on from there.',
    })
  })

  it('says what the server said when the piece was announced as audio, and has no file but that', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const alone = 'This piece was announced as audio, and has no file but its audio. Publish the piece again.'
    const { server } = answering(json({ error: alone }, 422))

    const refused = await server.sendSlice('c0ffee-0001', 0, new Blob(['x']), 'piece').catch((error: unknown) => error)
    expect(refused).not.toBeInstanceOf(WrongOffset)
    expect(refused).not.toBeInstanceOf(NoRoom)
    expect(refused).toMatchObject({ status: 422, message: alone })
  })
})

describe('taking a piece down', () => {
  it('asks with a DELETE and reads the list as it now stands', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(
      json(list({ pieces: [], used: { pieces: 0, bytes: 0 } })),
      json({ error: 'That piece is not one of yours.' }, 404),
    )

    expect(await server.takeDown('c0ffee-0001')).toMatchObject({ pieces: [], used: { pieces: 0, bytes: 0 }, name: 'Ada' })
    expect(asked[0].path).toBe('/published/c0ffee-0001')
    expect(asked[0].init.method).toBe('DELETE')
    expect(asked[0].init.headers).toEqual({ Accept: 'application/json', 'X-CSRF-Token': 'token-1' })

    await expect(server.takeDown('gone-0001')).rejects.toMatchObject({
      status: 404,
      message: 'That piece is not one of yours.',
    })
  })
})

describe('what goes wrong', () => {
  it('is status 0 when the request never lands, and the status alone when a refusal has no sentence', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(new TypeError('Failed to fetch'), new Response('<h1>Bad gateway</h1>', { status: 502 }))

    await expect(server.list()).rejects.toMatchObject({
      status: 0,
      message: expect.stringContaining('could not be reached') as string,
    })
    await expect(server.list()).rejects.toMatchObject({ status: 502, message: 'The server answered 502.' })
  })

  it('refuses an answer that is not a piece, or not the list', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json({ ok: true }),
      // A status the page does not know would never read as published.
      json(served({ status: 'checking' })),
      json({ pieces: [served(PUBLISHED)] }),
    )

    await expect(server.sendSlice('c0ffee-0001', 0, new Blob(['x']))).rejects.toBeInstanceOf(ServerError)
    await expect(server.sendSlice('c0ffee-0001', 0, new Blob(['x']))).rejects.toBeInstanceOf(ServerError)
    await expect(server.list()).rejects.toBeInstanceOf(ServerError)
  })
})

describe('the file the page’s encoder writes', () => {
  /**
   * The server's rule for the first bytes of a piece's audio: an ID3 tag, or a
   * frame sync, which is a byte FF and then a byte whose top three bits are set.
   */
  function beginsAsAnMp3(bytes: Uint8Array): boolean {
    const tagged = bytes[0] === 0x49 && bytes[1] === 0x44 && bytes[2] === 0x33
    const framed = bytes[0] === 0xff && (bytes[1] & 0xe0) === 0xe0
    return tagged || framed
  }

  it('begins as the server says an MP3 does, at every rate a render may have', async () => {
    for (const sampleRate of [48000, 44100, 96000, 24000]) {
      const tone = Float32Array.from({ length: sampleRate / 2 }, (_, frame) =>
        0.5 * Math.sin((2 * Math.PI * 220 * frame) / sampleRate),
      )
      const file = new Uint8Array(await encodeMp3({ channels: [tone, tone], sampleRate }))
      expect(beginsAsAnMp3(file), `${sampleRate} Hz begins ${[...file.slice(0, 3)].join(' ')}`).toBe(true)
    }
    // One channel, as a render of a mono output is.
    const mono = new Uint8Array(await encodeMp3({ channels: [new Float32Array(24000).fill(0.1)], sampleRate: 48000 }))
    expect(beginsAsAnMp3(mono)).toBe(true)

    // The rule tells such a file from a WAV, which is what the server would refuse.
    expect(beginsAsAnMp3(new TextEncoder().encode('RIFF....WAVE'))).toBe(false)
    expect(beginsAsAnMp3(Uint8Array.from([0xff, 0x1b, 0xe4]))).toBe(false)
    expect(beginsAsAnMp3(new TextEncoder().encode('ID3'))).toBe(true)
  })
})
