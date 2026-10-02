// Sessions saved to the account: what the server is asked and how its answers
// are read, what is remembered about the session on the field, and how a
// saved session's made sounds are brought into the browser that opens it.

import { afterEach, describe, expect, it, vi } from 'vitest'

import { parseScore, type Score, type StorageLike } from '@kieranklaassen/live-mix'

import { brushLaneId, brushTrackName, brushTrimId, sampleSourceId } from '@/audio/arrangement-score'
import { MADE_SAMPLE_ID_BASE, madeSoundUrl, type MadeSound } from '@/audio/made-sounds'

import { Arrangement, soundsOf } from './arrangement'
import { MadeLibrary } from './made-library'
import {
  SESSION_LINK_KEY,
  SESSION_NAME_LENGTH,
  ServerError,
  adoptMadeSounds,
  madeSoundsIn,
  packSession,
  railsSessionServer,
  readSessionLink,
  renumberSounds,
  savedWhen,
  sessionName,
  storeSessionLink,
  unpackSession,
} from './saved-sessions'
import { createSampleRegion, type SampleRegion } from './timeline-model'

const MADE = MADE_SAMPLE_ID_BASE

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

/** An arrangement with a stroke of each of these sounds. */
function arrangementOf(...sampleIds: number[]): Arrangement {
  const arrangement = new Arrangement()
  arrangement.commit(
    sampleIds.map((sampleId, index) =>
      stroke(sampleId, `s${index}`, sampleId >= MADE ? madeSoundUrl(sampleId) : undefined),
    ),
    'Paint',
  )
  return arrangement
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

    expect(await server.signIn('kieran@example.com', 'secret')).toEqual({ email: 'kieran@example.com' })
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
    const summary = { id: 4, name: 'Rain study', updated_at: '2026-10-02T03:40:00Z' }
    const { server, asked } = answering(
      json({ arrangements: [summary] }),
      json({ ...summary, score: { tracks: [] }, made: [{ sampleId: MADE }] }),
      json(summary, 201),
      json({ ...summary, name: 'Rain study 2' }),
      new Response(null, { status: 204 }),
      new Response(null, { status: 204 }),
    )
    const listed = { id: 4, name: 'Rain study', updatedAt: '2026-10-02T03:40:00Z' }

    expect(await server.list()).toEqual([listed])
    expect(await server.open(4)).toEqual({ ...listed, score: { tracks: [] }, made: [{ sampleId: MADE }] })
    // Without an id it is a new saved session; with one, it is saved over.
    expect(await server.save({ name: 'Rain study', score: { tracks: [] }, made: [] })).toEqual(listed)
    expect(await server.save({ id: 4, name: 'Rain study 2', score: { tracks: [] }, made: [] })).toEqual({
      ...listed,
      name: 'Rain study 2',
    })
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
    // The id is in the path, not the body.
    expect(JSON.parse(asked[3].init.body as string)).toEqual({
      name: 'Rain study 2',
      score: { tracks: [] },
      made: [],
    })
  })

  it('refuses an answer that is not a saved session', async () => {
    vi.stubGlobal('document', { querySelector: () => null })
    const { server } = answering(json({ arrangements: [{ id: 'four' }] }), json({ ok: true }))
    await expect(server.list()).rejects.toBeInstanceOf(ServerError)
    await expect(server.save({ name: 'x', score: {}, made: [] })).rejects.toBeInstanceOf(ServerError)
  })
})

describe('which saved session is on the field', () => {
  it('is remembered across a reload, and forgotten when there is none', () => {
    const { storage, items } = memoryStorage()
    expect(readSessionLink(storage)).toBeNull()

    storeSessionLink(storage, { id: 4, name: 'Rain study', edited: true })
    expect(readSessionLink(storage)).toEqual({ id: 4, name: 'Rain study', edited: true })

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
      name: 'x',
      edited: false,
    })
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
    expect(() => storeSessionLink(blocked, { id: 1, name: 'x', edited: false })).not.toThrow()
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

  it('refuses what this app did not save, before anything is added to the library', () => {
    const made = new MadeLibrary()
    const unreadable = 'This saved session cannot be read by this version of the app.'
    expect(() => unpackSession({ score: { tracks: [] }, made: [sound(MADE)] }, made)).toThrow(unreadable)
    expect(() => unpackSession({ score: 'a string', made: [] }, made)).toThrow(unreadable)
    expect(() => unpackSession({ score: null, made: [] }, made)).toThrow(unreadable)
    expect(made.snapshot.sounds).toEqual([])
  })
})
