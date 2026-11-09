// Which published pieces are the visitor's own, and the delete, against a stand-in for the
// server: it keeps every request it was sent, and answers as a test tells it to.

import { describe, expect, it } from 'vitest'

import { OWN } from './copy'
import { createOwn } from './own'

type Answer = { status?: number; body?: unknown } | Error

/** A server that answers each request with the next of `answers`, and the last one from then on. */
function server(...answers: Answer[]) {
  const asked: { path: string; method: string; headers: Record<string, string>; credentials: string | undefined }[] = []
  const send = (async (path: RequestInfo | URL, init?: RequestInit) => {
    asked.push({ path: String(path), method: init?.method ?? 'GET', headers: init?.headers as Record<string, string>, credentials: init?.credentials })
    const answer = answers[Math.min(asked.length, answers.length) - 1]
    if (answer instanceof Error) throw answer
    const body = answer.body === undefined ? null : JSON.stringify(answer.body)
    return new Response(body, { status: answer.status ?? 200 })
  }) as typeof fetch
  return { asked, own: createOwn(send) }
}

const MINE = { body: { pieces: [{ slug: 'low-tide-k3x9qa', uid: 'uid-tide' }, { slug: 'fog-b2m4zt', uid: 'uid-fog' }], token: 'a token' } }

describe('asking which pieces are the visitor’s own', () => {
  it('asks the server once, with the visitor’s sign-in, and marks the pieces it names', async () => {
    const { asked, own } = server(MINE)
    const before = own.owned()
    expect([...before.mine]).toEqual([])
    let told = 0
    own.subscribe(() => (told += 1))

    await own.ask()
    await own.ask()

    expect(asked).toEqual([{ path: '/published/mine', method: 'GET', headers: { Accept: 'application/json' }, credentials: 'same-origin' }])
    expect([...own.owned().mine]).toEqual(['low-tide-k3x9qa', 'fog-b2m4zt'])
    expect([...own.owned().gone]).toEqual([])
    expect(own.owned().said).toBeNull()
    expect(own.owned()).not.toBe(before)
    expect(told).toBe(1)
  })

  it('marks nothing, and tells nobody, for a stranger: no pieces and no token', async () => {
    const { own } = server({ body: { pieces: [] } })
    const before = own.owned()
    let told = 0
    own.subscribe(() => (told += 1))

    await own.ask()

    expect(own.owned()).toBe(before)
    expect(told).toBe(0)
  })

  it.each<[string, Answer]>([
    ['a refusal', { status: 403, body: { error: "This site is set to be its owner's alone, so no other account signs in here." } }],
    ['an answer that is not JSON', { status: 200 }],
    ['an answer that is not the list', { body: { pieces: 'none', token: 'a token' } }],
    ['pieces with no token to delete them with', { body: { pieces: MINE.body.pieces } }],
    ['no answer at all', new TypeError('Failed to fetch')],
  ])('leaves the pages as a stranger has them after %s', async (_what, answer) => {
    const { own } = server(answer)

    await own.ask()

    expect([...own.owned().mine]).toEqual([])
  })

  it('passes over an entry that is no piece, and keeps the rest', async () => {
    const { own } = server({ body: { pieces: [{ slug: 'fog-b2m4zt' }, null, { slug: 'low-tide-k3x9qa', uid: 'uid-tide' }], token: 'a token' } })

    await own.ask()

    expect([...own.owned().mine]).toEqual(['low-tide-k3x9qa'])
  })
})

describe('deleting a piece of one’s own', () => {
  it('sends the delete for the piece’s uid with the token it was handed, and the piece is then gone and no longer the visitor’s', async () => {
    const { asked, own } = server(MINE, { body: { pieces: [] } })
    await own.ask()

    await own.remove('low-tide-k3x9qa')

    expect(asked[1]).toEqual({
      path: '/published/uid-tide',
      method: 'DELETE',
      headers: { Accept: 'application/json', 'X-CSRF-Token': 'a token' },
      credentials: 'same-origin',
    })
    expect([...own.owned().mine]).toEqual(['fog-b2m4zt'])
    expect([...own.owned().gone]).toEqual(['low-tide-k3x9qa'])
  })

  it('writes a uid into the address as one part of it', async () => {
    const { asked, own } = server({ body: { pieces: [{ slug: 'odd-a1b2c3', uid: 'a/b?c' }], token: 'a token' } }, { body: {} })
    await own.ask()

    await own.remove('odd-a1b2c3')

    expect(asked[1].path).toBe('/published/a%2Fb%3Fc')
  })

  it('takes a piece the server no longer has as deleted: it went from the instrument, or from another tab', async () => {
    const { own } = server(MINE, { status: 404, body: { error: 'That piece is not among your published pieces. It may have been taken down already.' } })
    await own.ask()

    await own.remove('fog-b2m4zt')

    expect([...own.owned().gone]).toEqual(['fog-b2m4zt'])
    expect([...own.owned().mine]).toEqual(['low-tide-k3x9qa'])
  })

  it.each<[string, Answer, string]>([
    ['the server’s own sentence', { status: 422, body: { error: 'This page is out of date. Reload it and try again.' } }, 'This page is out of date. Reload it and try again.'],
    ['the status where the server said nothing to read', { status: 500 }, OWN.answered(500)],
    ['that the visitor is signed out, in these pages’ own words', { status: 401, body: { error: 'Sign in to publish a piece.' } }, OWN.signedOut],
    ['that the server could not be reached', new TypeError('Failed to fetch'), OWN.unreachable],
  ])('refuses with %s, and the piece stays the visitor’s', async (_what, answer, sentence) => {
    const { own } = server(MINE, answer)
    await own.ask()
    const before = own.owned()

    await expect(own.remove('fog-b2m4zt')).rejects.toThrow(sentence)

    expect(own.owned()).toBe(before)
  })

  it('sends nothing for a piece that is not the visitor’s, or before the server has said whose the pieces are', async () => {
    const { asked, own } = server(MINE)

    await expect(own.remove('low-tide-k3x9qa')).rejects.toThrow(OWN.notYours)
    expect(asked).toEqual([])

    await own.ask()
    await expect(own.remove('someone-elses-9z8y7x')).rejects.toThrow(OWN.notYours)
    expect(asked).toHaveLength(1)
  })

  it('deletes a piece once: a second delete of it sends nothing', async () => {
    const { asked, own } = server(MINE, { body: {} })
    await own.ask()
    await own.remove('fog-b2m4zt')

    await expect(own.remove('fog-b2m4zt')).rejects.toThrow(OWN.notYours)

    expect(asked).toHaveLength(2)
  })
})

describe('what is said of a delete', () => {
  it('is kept until it is taken away, and tells the page only when it changes', () => {
    const { own } = server(MINE)
    let told = 0
    own.subscribe(() => (told += 1))

    own.say(null)
    expect(told).toBe(0)

    own.say('gone')
    own.say('gone')
    expect(own.owned().said).toBe('gone')
    expect(told).toBe(1)

    own.say(null)
    expect(own.owned().said).toBeNull()
    expect(told).toBe(2)
  })

  it('stops telling a page that no longer listens', () => {
    const { own } = server(MINE)
    let told = 0
    const stop = own.subscribe(() => (told += 1))

    stop()
    own.say('gone')

    expect(told).toBe(0)
  })
})
