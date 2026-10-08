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
      durationSec: 32,
      wave: [],
      cover: null,
      coverSmall: null,
    })

    const form = asked[0].init.body as FormData
    expect(form.get('kind')).toBe('playable')
    expect(form.get('duration')).toBe('32')
    expect(form.has('wave[]')).toBe(false)
    expect(piece).toMatchObject({ kind: 'playable', durationSec: 32, byteSize: 8192 })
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
      durationSec: 361.2,
      wave: [],
      cover: null,
      coverSmall: null,
    })
    expect(piece).toEqual(held({ bytesReceived: 8_388_608 }))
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
