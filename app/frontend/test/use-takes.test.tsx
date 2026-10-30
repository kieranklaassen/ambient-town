// @vitest-environment jsdom
//
// The takes a browser keeps, as the page's hook hands them out: listed, given
// a uid when a saved session first names them, and taken in from another
// browser under an id that is free here. jsdom has no IndexedDB, so the store
// behind it is the one in memory.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, renderHook, waitFor } from '@testing-library/react'
import { IDBFactory } from 'fake-indexeddb'
import { afterEach, describe, expect, it, vi } from 'vitest'

import { MemoryTakeStore, type TakeSummary } from '@/audio/take-store'
import { nextTakeSampleId, takeSampleId, takeUrl } from '@/audio/takes'
import { takesNamed, useTakes } from '@/pages/live/use-takes'

import { tone } from './take-shelf'

afterEach(() => {
  cleanup()
  vi.restoreAllMocks()
  vi.unstubAllGlobals()
})

const UID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/
/** The uid of an audio file: what a take kept from one goes by. */
const FILE_UID = '9f86d081884c7d659a2feaa0c55ad015'

function summary(number: number, overrides: Partial<TakeSummary> = {}): TakeSummary {
  return {
    id: takeSampleId(number),
    name: `Take ${number}`,
    durationSec: 1,
    channelCount: 1,
    sampleRate: 48_000,
    createdAt: 1_000 + number,
    ...overrides,
  }
}

async function recorded(...numbers: number[]) {
  const hook = renderHook(() => useTakes())
  await act(async () => {
    await hook.result.current.ready()
    for (const number of numbers) await hook.result.current.add(summary(number), tone(number / 10))
  })
  return hook
}

describe('a take’s uid', () => {
  it('is given the first time it is asked for, and kept', async () => {
    const { result } = await recorded(1, 2)

    const first = await result.current.identify(takeSampleId(1))
    expect(first).toMatchObject({ id: takeSampleId(1), name: 'Take 1', sampleRate: 48_000 })
    expect(first?.uid).toMatch(UID)
    expect((await result.current.identify(takeSampleId(1)))?.uid).toBe(first?.uid)
    expect((await result.current.identify(takeSampleId(2)))?.uid).not.toBe(first?.uid)

    expect(await result.current.withUid(first!.uid)).toBe(takeSampleId(1))
    expect(await result.current.withUid('another')).toBeNull()
  })

  it('is not given to a take this browser does not have', async () => {
    const { result } = await recorded(1)
    expect(await result.current.identify(takeSampleId(5))).toBeNull()
    expect(await result.current.identifyAnew(takeSampleId(5))).toBeNull()

    await act(async () => void (await result.current.remove(takeSampleId(1))))
    expect(await result.current.identify(takeSampleId(1))).toBeNull()
    expect(await result.current.identifyAnew(takeSampleId(1))).toBeNull()
  })

  it('is given anew in place of the one it had, and that is the one it keeps, on a later page of this browser too', async () => {
    vi.stubGlobal('indexedDB', new IDBFactory())
    const { result } = await recorded(1)
    // Kept here from an audio file a session carried: it goes by that file's uid.
    const carried = { name: 'Rain', durationSec: 1, channelCount: 1, sampleRate: 48_000, createdAt: 9, uid: FILE_UID }
    let id = 0
    await act(async () => {
      id = await result.current.adopt(carried, tone(0.7))
    })

    const anew = await result.current.identifyAnew(id)
    expect(anew).toEqual({ ...carried, id, uid: expect.stringMatching(UID) })
    expect((await result.current.identify(id))?.uid).toBe(anew?.uid)
    expect(await result.current.withUid(anew!.uid)).toBe(id)
    expect(await result.current.withUid(FILE_UID)).toBeNull()
    // It is the take it was: listed once, with its audio.
    expect(result.current.takes.map((take) => take.id)).toEqual([takeSampleId(1), id])
    expect((await result.current.audio(id))?.channels[0][0]).toBeCloseTo(0.7)

    // One that has a UUID gets another.
    const first = await result.current.identify(takeSampleId(1))
    const second = await result.current.identifyAnew(takeSampleId(1))
    expect(second?.uid).toMatch(UID)
    expect(second?.uid).not.toBe(first?.uid)

    const later = renderHook(() => useTakes())
    await act(async () => void (await later.result.current.ready()))
    expect(await later.result.current.withUid(anew!.uid)).toBe(id)
    expect(await later.result.current.withUid(FILE_UID)).toBeNull()
  })

  it('is given anew for as long as the page where the store does not write it down', async () => {
    vi.spyOn(MemoryTakeStore.prototype, 'identify').mockRejectedValue(new DOMException('No room', 'QuotaExceededError'))
    const { result } = await recorded(1)

    const anew = await result.current.identifyAnew(takeSampleId(1))
    expect(anew?.uid).toMatch(UID)
    expect((await result.current.identify(takeSampleId(1)))?.uid).toBe(anew?.uid)
  })
})

describe('a take from another browser', () => {
  const theirs = { ...summary(1, { name: 'Left hand', createdAt: 5 }), uid: 'uid-theirs' }
  const { id: _id, ...take } = theirs

  it('is listed and kept under an id that is free here', async () => {
    const { result } = await recorded(1, 2)

    let id = 0
    await act(async () => {
      id = await result.current.adopt(take, tone(0.7))
    })
    expect(id).toBe(takeSampleId(3))
    await waitFor(() => expect(result.current.takes.map((item) => item.id)).toContain(id))
    expect(result.current.takes.find((item) => item.id === id)).toEqual({
      id,
      name: 'Left hand',
      url: takeUrl(id),
      durationSec: 1,
    })
    expect((await result.current.audio(id))?.channels[0][0]).toBeCloseTo(0.7)
    // This browser's own takes are as they were.
    expect((await result.current.audio(takeSampleId(1)))?.channels[0][0]).toBeCloseTo(0.1)
    expect(await result.current.withUid('uid-theirs')).toBe(id)
    expect(result.current.ids.current.has(id)).toBe(true)
  })

  it('is taken in once: again, it is the take already here', async () => {
    const { result } = await recorded(1)
    let first = 0
    let second = 0
    await act(async () => {
      first = await result.current.adopt(take, tone(0.7))
      second = await result.current.adopt(take, tone(0.2))
    })
    expect(second).toBe(first)
    expect(result.current.takes).toHaveLength(2)
    expect((await result.current.audio(first))?.channels[0][0]).toBeCloseTo(0.7)
  })

  it('is taken in once when it is brought twice at the same moment', async () => {
    const { result } = await recorded(1)

    // Two sessions that name the same take, opened together.
    let ids: number[] = []
    await act(async () => {
      ids = await Promise.all([result.current.adopt(take, tone(0.7)), result.current.adopt(take, tone(0.7))])
    })
    expect(ids).toEqual([takeSampleId(2), takeSampleId(2)])
    expect(result.current.takes.map((item) => item.id)).toEqual([takeSampleId(1), takeSampleId(2)])
  })

  it('never gets the id of a take that was here before, or one put aside', async () => {
    const { result } = await recorded(1, 2)
    await act(async () => void (await result.current.remove(takeSampleId(2))))

    const aside = await result.current.reserve()
    expect(aside).toBe(takeSampleId(3))
    let id = 0
    await act(async () => {
      id = await result.current.adopt(take, tone(0.7))
    })
    expect(id).toBe(takeSampleId(4))
    // The one put aside has nothing behind it.
    expect(await result.current.audio(aside)).toBeNull()
  })
})

describe('a take that is named here without its audio', () => {
  const MADE = 2_000_000_000

  it('is found on the piece and behind the made sounds', () => {
    const sounds = [{ sampleId: 7 }, { sampleId: takeSampleId(2) }, { sampleId: MADE }, { sampleId: takeSampleId(2) }]
    const made = [{ source: null }, { source: takeSampleId(5) }, { source: MADE + 1 }, { source: 7 }]
    expect(takesNamed(sounds, made)).toEqual([takeSampleId(2), takeSampleId(5)])
    expect(takesNamed([], [])).toEqual([])
  })

  it('is found behind a cue whose sound is on no stroke', () => {
    const cue = (id: string, sample: string) => ({ id, name: id, sample })
    const cues = [cue('a', String(takeSampleId(3))), cue('b', '7'), cue('c', 'bell'), cue('d', String(takeSampleId(2)))]
    expect(takesNamed([{ sampleId: takeSampleId(2) }], [{ source: takeSampleId(5) }], cues)).toEqual([
      takeSampleId(2),
      takeSampleId(5),
      takeSampleId(3),
    ])
    expect(takesNamed([], [], cues)).toEqual([takeSampleId(3), takeSampleId(2)])
  })

  it('keeps its number: what is recorded, kept or opened next gets another', async () => {
    // The piece has strokes of Take 2 and a made sound is made from Take 4;
    // this browser has the audio of neither, only its own Take 1.
    const named = [takeSampleId(2), takeSampleId(4)]
    const hook = renderHook(({ named }) => useTakes(named), { initialProps: { named } })
    await act(async () => {
      await hook.result.current.ready()
      await hook.result.current.add(summary(1), tone(0.1))
    })
    const { result } = hook

    // What recording and Keep pick from.
    expect(nextTakeSampleId(result.current.ids.current)).toBe(takeSampleId(5))
    // What opening a session picks.
    expect(await result.current.reserve()).toBe(takeSampleId(5))
    let adopted = 0
    await act(async () => {
      adopted = await result.current.adopt({ name: 'Theirs', durationSec: 1, channelCount: 1, sampleRate: 48_000, createdAt: 9, uid: 'uid-theirs' }, tone(0.7))
    })
    expect(adopted).toBe(takeSampleId(6))
    // They are held, not listed: there is nothing to play.
    expect(result.current.takes.map((take) => take.id)).toEqual([takeSampleId(1), takeSampleId(6)])
    expect(await result.current.audio(takeSampleId(2))).toBeNull()

    // One named later (a made sound made now, a piece changed) is held from then on.
    hook.rerender({ named: [...named, takeSampleId(9)] })
    expect(await result.current.reserve()).toBe(takeSampleId(10))
  })
})

describe('a take the browser would not store', () => {
  it('is held for as long as the page, so it plays and a save still has its audio', async () => {
    // Out of room: the store takes the request and drops it.
    vi.spyOn(MemoryTakeStore.prototype, 'put').mockRejectedValue(new DOMException('No room', 'QuotaExceededError'))
    const { result } = renderHook(() => useTakes())
    await act(async () => {
      await result.current.ready()
      await result.current.add(summary(1), tone(0.1))
    })
    expect(result.current.persistent).toBe(false)
    expect(result.current.takes.map((take) => take.id)).toEqual([takeSampleId(1)])
    // What a save reads to put in the account or the file, and what the engine plays.
    expect((await result.current.audio(takeSampleId(1)))?.channels[0][0]).toBeCloseTo(0.1)
    expect((await result.current.identify(takeSampleId(1)))?.uid).toMatch(UID)

    // One that came with a session opened here is held the same way.
    let adopted = 0
    await act(async () => {
      adopted = await result.current.adopt({ name: 'Theirs', durationSec: 1, channelCount: 1, sampleRate: 48_000, createdAt: 9, uid: 'uid-theirs' }, tone(0.7))
    })
    expect((await result.current.audio(adopted))?.channels[0][0]).toBeCloseTo(0.7)

    // Deleted, it is gone.
    await act(async () => void (await result.current.remove(takeSampleId(1))))
    expect(await result.current.audio(takeSampleId(1))).toBeNull()
  })
})

describe('two tabs of one browser, with one take store between them', () => {
  it('give a take recorded in one a number the other has not used', async () => {
    // Both tabs open the same database, as two tabs of one browser do.
    vi.stubGlobal('indexedDB', new IDBFactory())
    const here = renderHook(() => useTakes())
    const there = renderHook(() => useTakes())
    await act(async () => {
      await here.result.current.ready()
      await there.result.current.ready()
    })
    // A take is recorded in the other tab while this one is put away.
    await act(async () => void (await there.result.current.add(summary(1), tone(0.1))))

    // Back at this tab, the next take is recorded here: under the next number free in this browser.
    await act(async () => {
      window.dispatchEvent(new Event('focus'))
      await here.result.current.ready()
    })
    const next = nextTakeSampleId(here.result.current.ids.current)
    expect(next).toBe(takeSampleId(2))
    await act(async () => void (await here.result.current.add({ ...summary(2), id: next }, tone(0.9))))
    // The other tab's take is still its own recording.
    expect((await there.result.current.audio(takeSampleId(1)))?.channels[0][0]).toBeCloseTo(0.1)
    // And it is listed here, as every take this browser keeps is.
    expect(here.result.current.takes.map((take) => take.id)).toEqual([takeSampleId(1), takeSampleId(2)])
    expect(await here.result.current.reserve()).toBe(takeSampleId(3))
  })

  it('leave a take the piece names without its audio silent, whatever the other tab records under its number', async () => {
    vi.stubGlobal('indexedDB', new IDBFactory())
    // This tab's piece has strokes of Take 2, whose audio is not in this browser.
    const here = renderHook(() => useTakes([takeSampleId(2)]))
    const there = renderHook(() => useTakes())
    await act(async () => {
      await here.result.current.ready()
      await there.result.current.ready()
    })
    // The other tab, which cannot know that, records its own Take 1 and Take 2.
    await act(async () => {
      await there.result.current.add(summary(1), tone(0.1))
      await there.result.current.add(summary(2), tone(0.2))
    })

    // Asked for while this tab is still put away (it may be playing), the take the piece names has nothing behind it.
    expect(await here.result.current.audio(takeSampleId(2))).toBeNull()
    await act(async () => {
      window.dispatchEvent(new Event('focus'))
      await here.result.current.ready()
    })
    // Back here the other tab's Take 1 is listed, as every take this browser keeps is. Its Take 2 is
    // not what this piece names: it is not listed, does not sound, and a save does not take it along.
    expect(here.result.current.takes.map((take) => take.id)).toEqual([takeSampleId(1)])
    expect(await here.result.current.audio(takeSampleId(2))).toBeNull()
    expect(await here.result.current.identify(takeSampleId(2))).toBeNull()
    expect((await here.result.current.audio(takeSampleId(1)))?.channels[0][0]).toBeCloseTo(0.1)
    // And once more, as on every return to the tab.
    await act(async () => {
      window.dispatchEvent(new Event('focus'))
      await here.result.current.ready()
    })
    expect(here.result.current.takes.map((take) => take.id)).toEqual([takeSampleId(1)])
    expect(await here.result.current.reserve()).toBe(takeSampleId(3))
    // The other tab's take is still its own recording.
    expect((await there.result.current.audio(takeSampleId(2)))?.channels[0][0]).toBeCloseTo(0.2)
  })

  it('still plays a take the piece names when its audio is in the browser as the page opens', async () => {
    vi.stubGlobal('indexedDB', new IDBFactory())
    const there = renderHook(() => useTakes())
    await act(async () => {
      await there.result.current.ready()
      await there.result.current.add(summary(2), tone(0.2))
    })
    // A page opened on a piece with strokes of Take 2, which this browser has kept.
    const here = renderHook(() => useTakes([takeSampleId(2)]))
    expect((await here.result.current.audio(takeSampleId(2)))?.channels[0][0]).toBeCloseTo(0.2)
    await act(async () => {
      window.dispatchEvent(new Event('focus'))
      await here.result.current.ready()
    })
    expect(here.result.current.takes.map((take) => take.id)).toEqual([takeSampleId(2)])
    expect((await here.result.current.audio(takeSampleId(2)))?.channels[0][0]).toBeCloseTo(0.2)
  })
})
