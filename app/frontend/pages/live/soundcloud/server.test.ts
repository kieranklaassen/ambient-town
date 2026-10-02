// The Rails app's SoundCloud endpoints: what each is asked, and how its
// answers and its refusals are read.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { ServerError } from '../saved-sessions'
import { WrongOffset, railsSoundcloudServer } from './server'
import type { PieceFacts } from './track-text'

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
  return { server: railsSoundcloudServer(send as typeof fetch), asked }
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })
}

/** An upload as Rails answers with it. */
function served(patch: Record<string, unknown> = {}) {
  return {
    uid: 'c0ffee-0001',
    status: 'receiving',
    title: 'Drift in D dorian',
    description: 'An ambient piece.',
    tags: ['ambient', 'tape loop'],
    sharing: 'private',
    byte_size: 18_000_000,
    bytes_received: 8_388_608,
    duration: 124.5,
    permalink_url: null,
    cover: 'pending',
    error: null,
    can_retry: false,
    username: 'kieran',
    ...patch,
  }
}

/** The same upload as the page holds it. */
function held(patch: Record<string, unknown> = {}) {
  return {
    uid: 'c0ffee-0001',
    status: 'receiving',
    title: 'Drift in D dorian',
    description: 'An ambient piece.',
    tags: ['ambient', 'tape loop'],
    sharing: 'private',
    byteSize: 18_000_000,
    bytesReceived: 8_388_608,
    durationSec: 124.5,
    permalinkUrl: null,
    cover: 'pending',
    error: null,
    canRetry: false,
    username: 'kieran',
    ...patch,
  }
}

const STATUS = {
  configured: true,
  setup: null,
  redirect_uri: 'https://ambient.town/soundcloud/callback',
  draft: true,
  connection: { username: 'kieran', permalink_url: 'https://soundcloud.com/kieran', needs_reconnect: false },
  upload: null,
}

const FACTS: PieceFacts = {
  name: 'Low tide',
  key: 'D dorian',
  scale: 'dorian',
  chords: ['Dm', 'G'],
  instrument: 'Sine',
  preset: null,
  sounds: [{ name: 'Rain', strokes: 2 }],
  strokes: 2,
  bars: 16,
  bpm: 120,
  loopSec: 32,
  passes: 2,
  seed: 7,
  date: '2026-10-02',
}

const TEXT = { title: 'Low tide', description: 'An ambient piece.', tags: ['ambient', 'd dorian'] }

describe('the SoundCloud connection', () => {
  it('reads an account whose name SoundCloud did not give as connected', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server } = answering(
      json({ ...STATUS, connection: { username: null, permalink_url: null, needs_reconnect: false } }),
    )

    expect((await server.status()).connection).toEqual({ username: null, permalinkUrl: null, needsReconnect: false })
  })

  it('reads the status, with the account and the latest upload', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(json({ ...STATUS, upload: served({ status: 'sending' }) }))

    expect(await server.status()).toEqual({
      configured: true,
      setup: null,
      redirectUri: 'https://ambient.town/soundcloud/callback',
      draft: true,
      connection: { username: 'kieran', permalinkUrl: 'https://soundcloud.com/kieran', needsReconnect: false },
      upload: held({ status: 'sending' }),
    })
    expect(asked).toHaveLength(1)
    expect(asked[0].path).toBe('/soundcloud/connection')
    expect(asked[0].init.method).toBe('GET')
    expect(asked[0].init.credentials).toBe('same-origin')
    expect(asked[0].init.headers).toMatchObject({ Accept: 'application/json', 'X-CSRF-Token': 'token-1' })
  })

  it('reads a server with no client set up and nobody connected', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const setup = 'Set SOUNDCLOUD_CLIENT_ID and SOUNDCLOUD_CLIENT_SECRET in the server’s environment and restart it.'
    const { server } = answering(json({ ...STATUS, configured: false, setup, draft: false, connection: null }))

    expect(await server.status()).toMatchObject({
      configured: false,
      setup,
      redirectUri: 'https://ambient.town/soundcloud/callback',
      draft: false,
      connection: null,
      upload: null,
    })
  })

  it('disconnects with a DELETE and reads the status that comes back', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(
      json({ ...STATUS, connection: null }),
      json({ error: 'An upload is running. Disconnect when it has finished.' }, 409),
    )

    expect((await server.disconnect()).connection).toBeNull()
    expect(asked[0].path).toBe('/soundcloud/connection')
    expect(asked[0].init.method).toBe('DELETE')
    expect(asked[0].init.headers).toMatchObject({ 'X-CSRF-Token': 'token-1' })

    const refused = await server.disconnect().catch((error: unknown) => error)
    expect(refused).toBeInstanceOf(ServerError)
    expect(refused).toMatchObject({ status: 409, message: 'An upload is running. Disconnect when it has finished.' })
  })
})

describe('a draft of the text', () => {
  it('posts the facts and the text as JSON and reads back the three fields', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const drafted = { title: 'Low tide, slowly', description: 'Rain over a held D.', tags: ['ambient', 'rain'] }
    const { server, asked } = answering(json(drafted))

    expect(await server.draft(FACTS, TEXT)).toEqual(drafted)
    expect(asked[0].path).toBe('/soundcloud/draft')
    expect(asked[0].init.method).toBe('POST')
    expect(asked[0].init.headers).toEqual({
      Accept: 'application/json',
      'Content-Type': 'application/json',
      'X-CSRF-Token': 'token-1',
    })
    expect(JSON.parse(asked[0].init.body as string)).toEqual({ facts: FACTS, text: TEXT })
  })

  it('says what the server said when it has no model key', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(json({ error: 'Set ANTHROPIC_API_KEY on the server to draft the text.' }, 503))

    await expect(server.draft(FACTS, TEXT)).rejects.toMatchObject({
      status: 503,
      message: 'Set ANTHROPIC_API_KEY on the server to draft the text.',
    })
  })
})

describe('an upload', () => {
  it('is created with a form: the text, the sharing, the size, the length and the cover', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(json(served({ bytes_received: 0 }), 201))
    const cover = new Blob(['jpeg'], { type: 'image/jpeg' })

    const upload = await server.create({
      uid: 'c0ffee-0001',
      title: 'Drift in D dorian',
      description: 'An ambient piece.',
      tags: ['ambient', 'tape loop'],
      sharing: 'private',
      byteSize: 18_000_000,
      contentType: 'audio/wav',
      durationSec: 124.5,
      cover,
    })

    expect(upload).toEqual(held({ bytesReceived: 0 }))
    expect(asked[0].path).toBe('/soundcloud/uploads')
    expect(asked[0].init.method).toBe('POST')
    // A form names its own type, with the boundary between its parts.
    expect(asked[0].init.headers).toEqual({ Accept: 'application/json', 'X-CSRF-Token': 'token-1' })
    const form = asked[0].init.body as FormData
    expect(form).toBeInstanceOf(FormData)
    expect(form.get('uid')).toBe('c0ffee-0001')
    expect(form.get('title')).toBe('Drift in D dorian')
    expect(form.get('description')).toBe('An ambient piece.')
    expect(form.getAll('tags[]')).toEqual(['ambient', 'tape loop'])
    expect(form.get('sharing')).toBe('private')
    expect(form.get('byte_size')).toBe('18000000')
    expect(form.get('content_type')).toBe('audio/wav')
    expect(form.get('duration')).toBe('124.5')
    const sent = form.get('cover') as File
    expect(sent.type).toBe('image/jpeg')
    expect(await sent.text()).toBe('jpeg')
  })

  it('is created without a cover when there is none', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server, asked } = answering(json(served({ cover: 'none' }), 201))

    const upload = await server.create({
      uid: 'c0ffee-0001',
      title: 'Drift in D dorian',
      description: '',
      tags: [],
      sharing: 'public',
      byteSize: 44,
      contentType: 'audio/wav',
      durationSec: 1,
      cover: null,
    })

    expect(upload.cover).toBe('none')
    const form = asked[0].init.body as FormData
    expect(form.has('cover')).toBe(false)
    expect(form.getAll('tags[]')).toEqual([])
    expect(form.get('sharing')).toBe('public')
  })

  it('takes a slice of the audio as raw bytes at its offset', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(json(served({ bytes_received: 8_388_612 })))
    const slice = new Blob(['RIFF'])

    const upload = await server.sendSlice('c0ffee-0001', 8_388_608, slice)

    expect(upload.bytesReceived).toBe(8_388_612)
    expect(asked[0].path).toBe('/soundcloud/uploads/c0ffee-0001/audio?offset=8388608')
    expect(asked[0].init.method).toBe('PUT')
    expect(asked[0].init.headers).toEqual({
      Accept: 'application/json',
      'Content-Type': 'application/octet-stream',
      'X-CSRF-Token': 'token-1',
    })
    expect(asked[0].init.body).toBe(slice)
  })

  it('says how many bytes the server has when a slice lands at the wrong offset', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      json({ error: 'The server has 4194304 bytes of this upload.', bytes_received: 4_194_304 }, 409),
      json({ error: 'That is more than the upload said it would be.' }, 422),
    )

    const wrong = await server.sendSlice('c0ffee-0001', 8_388_608, new Blob(['RIFF'])).catch((error: unknown) => error)
    expect(wrong).toBeInstanceOf(WrongOffset)
    expect(wrong).toBeInstanceOf(ServerError)
    expect(wrong).toMatchObject({ status: 409, bytesReceived: 4_194_304 })

    const past = await server.sendSlice('c0ffee-0001', 0, new Blob(['RIFF'])).catch((error: unknown) => error)
    expect(past).not.toBeInstanceOf(WrongOffset)
    expect(past).toMatchObject({ status: 422, message: 'That is more than the upload said it would be.' })
  })

  it('is read by its uid, with the link once it is done', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const link = 'https://soundcloud.com/kieran/drift-in-d-dorian'
    const { server, asked } = answering(
      json(served({ status: 'done', permalink_url: link, cover: 'skipped', bytes_received: 18_000_000 })),
      json({ error: 'That upload is not in your account.' }, 404),
    )

    expect(await server.read('c0ffee-0001')).toEqual(
      held({ status: 'done', permalinkUrl: link, cover: 'skipped', bytesReceived: 18_000_000 }),
    )
    expect(asked[0].path).toBe('/soundcloud/uploads/c0ffee-0001')
    expect(asked[0].init.method).toBe('GET')

    await expect(server.read('gone-0001')).rejects.toMatchObject({
      status: 404,
      message: 'That upload is not in your account.',
    })
  })

  it('is sent again with the text and the sharing as JSON', async () => {
    vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
    const { server, asked } = answering(json(served({ status: 'queued', sharing: 'public' })))

    const upload = await server.retry('c0ffee-0001', TEXT, 'public')

    expect(upload).toMatchObject({ status: 'queued', sharing: 'public' })
    expect(asked[0].path).toBe('/soundcloud/uploads/c0ffee-0001/retry')
    expect(asked[0].init.method).toBe('POST')
    expect(asked[0].init.headers).toMatchObject({ 'Content-Type': 'application/json', 'X-CSRF-Token': 'token-1' })
    expect(JSON.parse(asked[0].init.body as string)).toEqual({ ...TEXT, sharing: 'public' })
  })
})

describe('what goes wrong', () => {
  it('is status 0 when the request never lands', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(new TypeError('Failed to fetch'))

    await expect(server.status()).rejects.toMatchObject({
      status: 0,
      message: expect.stringContaining('could not be reached') as string,
    })
  })

  it('is the status alone when the refusal has no sentence, and 401 when nobody is signed in', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(
      new Response('<h1>Bad gateway</h1>', { status: 502 }),
      json({ error: 'Sign in to upload to SoundCloud.' }, 401),
    )

    await expect(server.read('c0ffee-0001')).rejects.toMatchObject({
      status: 502,
      message: 'The server answered 502.',
    })
    await expect(server.status()).rejects.toMatchObject({ status: 401, message: 'Sign in to upload to SoundCloud.' })
  })

  it('refuses an answer that is not an upload', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(json({ ok: true }), json(served({ status: 'paused' })))

    await expect(server.read('c0ffee-0001')).rejects.toBeInstanceOf(ServerError)
    // A status the page does not know would never read as finished.
    await expect(server.read('c0ffee-0001')).rejects.toBeInstanceOf(ServerError)
  })
})
