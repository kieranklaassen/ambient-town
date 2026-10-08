// The account's endpoints for the exports it keeps: what each is asked, and
// how its answers and its refusals are read.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { ServerError } from '../saved-sessions'
import { WrongOffset } from '../soundcloud/server'
import { NoRoom, railsKeptExportsServer } from './server'

function answering(...responses: (Response | Error)[]) {
  const asked: { path: string; init: RequestInit }[] = []
  const send = vi.fn(async (path: RequestInfo | URL, init?: RequestInit) => {
    asked.push({ path: String(path), init: init ?? {} })
    const next = responses.shift()
    if (!next) throw new Error('no more answers')
    if (next instanceof Error) throw next
    return next
  })
  const fetched: string[] = []
  const fetchFile = vi.fn(async (path: RequestInfo | URL) => {
    fetched.push(String(path))
    const next = responses.shift()
    if (!next) throw new Error('no more answers')
    if (next instanceof Error) throw next
    return next
  })
  return { server: railsKeptExportsServer(send as typeof fetch, fetchFile as typeof fetch), asked, fetched }
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })
}

const UID = 'made-up-export-0001'

/** An export as Rails answers with it. */
function served(patch: Record<string, unknown> = {}) {
  return {
    uid: UID,
    name: 'Dusk.wav',
    format: 'wav',
    status: 'receiving',
    byte_size: 2_000,
    bytes_received: 0,
    duration: 61.5,
    lufs: -16.4,
    peak: -1,
    piece: 'Dusk',
    made_on: 'Mac app',
    kept_at: null,
    url: `/exports/${UID}/audio`,
    ...patch,
  }
}

const LIMITS = { files: 100, bytes: 5_368_709_120, file_bytes: 1_258_291_200 }

// The page's token against forged requests goes with each one: a page of the site has it in its head.
beforeEach(() => {
  vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
})
afterEach(() => {
  vi.unstubAllGlobals()
})

describe('the account’s kept exports', () => {
  it('lists what the account keeps, with what it may hold and what it holds', async () => {
    const { server, asked } = answering(
      json({ exports: [served({ status: 'kept', bytes_received: 2_000, kept_at: '2026-10-08T21:30:00Z' })], limits: LIMITS, used: { files: 1, bytes: 2_000 } }),
    )
    expect(await server.list()).toEqual({
      exports: [
        {
          uid: UID,
          name: 'Dusk.wav',
          format: 'wav',
          status: 'kept',
          byteSize: 2_000,
          bytesReceived: 2_000,
          durationSec: 61.5,
          lufs: -16.4,
          peakDb: -1,
          piece: 'Dusk',
          madeOn: 'Mac app',
          keptAt: '2026-10-08T21:30:00Z',
          url: `/exports/${UID}/audio`,
        },
      ],
      limits: { files: 100, bytes: 5_368_709_120, fileBytes: 1_258_291_200 },
      used: { files: 1, bytes: 2_000 },
    })
    expect(asked[0].path).toBe('/exports')
    expect(asked[0].init.method).toBe('GET')
    expect(new Headers(asked[0].init.headers).get('X-CSRF-Token')).toBe('token-1')
  })

  it('announces an export with what was measured of it, as JSON', async () => {
    const { server, asked } = answering(json(served(), 201))
    const said = await server.announce({
      uid: UID,
      name: 'Dusk.wav',
      contentType: 'audio/wav',
      byteSize: 2_000,
      durationSec: 61.5,
      lufs: -16.4,
      peakDb: -1,
      piece: 'Dusk',
      madeOn: 'Mac app',
    })
    expect(said).toMatchObject({ uid: UID, status: 'receiving', bytesReceived: 0 })
    expect(asked[0].path).toBe('/exports')
    expect(asked[0].init.method).toBe('POST')
    expect(new Headers(asked[0].init.headers).get('Content-Type')).toBe('application/json')
    expect(JSON.parse(asked[0].init.body as string)).toEqual({
      uid: UID,
      name: 'Dusk.wav',
      content_type: 'audio/wav',
      byte_size: 2_000,
      duration: 61.5,
      lufs: -16.4,
      peak: -1,
      piece: 'Dusk',
      made_on: 'Mac app',
    })
  })

  it('sends a slice as raw bytes at its offset, and reads the last one’s answer as the kept export', async () => {
    const { server, asked } = answering(json(served({ status: 'kept', bytes_received: 2_000 })))
    const slice = new Blob([new Uint8Array(1_000)])
    expect((await server.sendSlice(UID, 1_000, slice)).status).toBe('kept')
    expect(asked[0].path).toBe(`/exports/${UID}/audio?offset=1000`)
    expect(asked[0].init.method).toBe('PUT')
    expect(new Headers(asked[0].init.headers).get('Content-Type')).toBe('application/octet-stream')
    expect(asked[0].init.body).toBe(slice)
  })

  it('reads a refusal as what it is: no room, another count, or the server’s sentence', async () => {
    const full = answering(json({ error: 'Your account has no room for it.', limits: LIMITS, used: { files: 100, bytes: 9 } }, 422))
    const noRoom = await full.server.announce({ uid: UID, name: 'a.wav', contentType: 'audio/wav', byteSize: 2_000, durationSec: 1, lufs: null, peakDb: null, piece: null, madeOn: 'Website' }).catch((error: unknown) => error)
    expect(noRoom).toBeInstanceOf(NoRoom)
    expect((noRoom as NoRoom).used.files).toBe(100)

    const elsewhere = answering(json({ error: 'The server has 500 bytes of this file. Carry on from there.', bytes_received: 500 }, 409))
    const wrong = await elsewhere.server.sendSlice(UID, 0, new Blob(['x'])).catch((error: unknown) => error)
    expect(wrong).toBeInstanceOf(WrongOffset)
    expect((wrong as WrongOffset).bytesReceived).toBe(500)

    const signedOut = answering(json({ error: 'Sign in to keep exports in your account.' }, 401))
    await expect(signedOut.server.list()).rejects.toMatchObject({ message: 'Sign in to keep exports in your account.', status: 401 })

    const down = answering(new TypeError('offline'))
    await expect(down.server.list()).rejects.toMatchObject({ message: 'The server could not be reached.', status: 0 })

    const odd = answering(json({ pieces: [] }))
    await expect(odd.server.list()).rejects.toBeInstanceOf(ServerError)
  })

  it('fetches a kept file whole at its own address, and says how much of it has arrived', async () => {
    const bytes = Uint8Array.from({ length: 2_000 }, (_, at) => at % 251)
    const { server, fetched, asked } = answering(new Response(bytes, { headers: { 'Content-Type': 'audio/wav' } }))
    const heard: number[] = []
    const blob = await server.fetch({ url: `/exports/${UID}/audio`, byteSize: 2_000 }, (fraction) => heard.push(fraction))
    expect(fetched).toEqual([`/exports/${UID}/audio`])
    // Never by the way the account's server is asked: in the desktop app that is the shell, which hands back whole answers.
    expect(asked).toEqual([])
    expect(blob.type).toBe('audio/wav')
    expect(new Uint8Array(await blob.arrayBuffer())).toEqual(bytes)
    expect(heard.at(-1)).toBe(1)
  })

  it('does not hand over a file that stopped short, or one the server refused', async () => {
    const short = answering(new Response(new Uint8Array(500), { headers: { 'Content-Type': 'audio/wav' } }))
    await expect(short.server.fetch({ url: `/exports/${UID}/audio`, byteSize: 2_000 })).rejects.toMatchObject({ message: 'The file stopped arriving. Try again.' })

    const away = answering(json({ error: 'The server could not reach where your audio is kept. Try again in a moment.' }, 503))
    await expect(away.server.fetch({ url: `/exports/${UID}/audio`, byteSize: 2_000 })).rejects.toMatchObject({ status: 503, message: 'The server could not reach where your audio is kept. Try again in a moment.' })
  })

  it('deletes a kept export, and answers the list as it then stands', async () => {
    const { server, asked } = answering(json({ exports: [], limits: LIMITS, used: { files: 0, bytes: 0 } }))
    expect((await server.remove(UID)).exports).toEqual([])
    expect(asked[0].path).toBe(`/exports/${UID}`)
    expect(asked[0].init.method).toBe('DELETE')
  })
})
