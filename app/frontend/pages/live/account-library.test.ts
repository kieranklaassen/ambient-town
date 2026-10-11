// The account's library on its server: what each request asks, and how the
// answers and refusals are read. The hook that holds the list is tested
// beside the other hooks (`test/account-library.test.tsx`).

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { railsLibraryServer } from './account-library'

function answering(...responses: (Response | Error)[]) {
  const asked: { path: string; init: RequestInit }[] = []
  const send = vi.fn(async (path: RequestInfo | URL, init?: RequestInit) => {
    asked.push({ path: String(path), init: init ?? {} })
    const next = responses.shift()
    if (!next) throw new Error('no more answers')
    if (next instanceof Error) throw next
    return next
  })
  return { server: railsLibraryServer(send as typeof fetch), asked }
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } })
}

const RAIN = { id: 12, name: 'Rain', bytes: 2_000, type: 'audio/wav', url: '/library/12/audio' }

// The page's token against forged requests goes with each one: a page of the site has it in its head.
beforeEach(() => {
  vi.stubGlobal('document', { querySelector: () => ({ content: 'token-1' }) })
})
afterEach(() => {
  vi.unstubAllGlobals()
})

describe('the account’s library', () => {
  it('lists the sounds, each with the address its audio is fetched from', async () => {
    const { server, asked } = answering(json({ samples: [RAIN] }))
    expect(await server.list()).toEqual([{ id: 12, name: 'Rain', url: '/library/12/audio' }])
    expect(asked[0].path).toBe('/library')
    expect(asked[0].init.method).toBe('GET')
  })

  it('adds a file as a form, under the name given, and answers the list as it then stands', async () => {
    const { server, asked } = answering(json({ sample: RAIN, samples: [RAIN] }, 201))
    const file = new File([new Uint8Array(8)], 'rain take 3.wav', { type: 'audio/wav' })
    expect(await server.add('Rain', file)).toEqual([{ id: 12, name: 'Rain', url: '/library/12/audio' }])
    expect(asked[0].path).toBe('/library')
    expect(asked[0].init.method).toBe('POST')
    const form = asked[0].init.body as FormData
    expect(form.get('name')).toBe('Rain')
    expect((form.get('audio') as File).name).toBe('rain take 3.wav')
    // A form names its own type, with the boundary between its parts.
    expect(new Headers(asked[0].init.headers).has('Content-Type')).toBe(false)
  })

  it('deletes a sound by its id', async () => {
    const { server, asked } = answering(json({ samples: [] }))
    expect(await server.remove(12)).toEqual([])
    expect(asked[0].path).toBe('/library/12')
    expect(asked[0].init.method).toBe('DELETE')
  })

  it('throws what the server said, or that it could not be reached', async () => {
    const refused = answering(json({ error: 'Audio file must be an audio file' }, 422))
    await expect(refused.server.add('x', new File(['x'], 'x.txt'))).rejects.toMatchObject({ message: 'Audio file must be an audio file', status: 422 })
    const signedOut = answering(json({ error: 'Sign in to use your library.' }, 401))
    await expect(signedOut.server.list()).rejects.toMatchObject({ status: 401 })
    const down = answering(new TypeError('offline'))
    await expect(down.server.list()).rejects.toMatchObject({ message: 'The server could not be reached.', status: 0 })
    const odd = answering(json({ exports: [] }))
    await expect(odd.server.list()).rejects.toMatchObject({ message: 'The server answered with something that is not the library.' })
  })
})
