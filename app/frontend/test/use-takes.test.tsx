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
import { afterEach, describe, expect, it } from 'vitest'

import type { TakeSummary } from '@/audio/take-store'
import { nextTakeSampleId, takeSampleId, takeUrl } from '@/audio/takes'
import { cueSoundsOf } from '@/pages/live/saved-sessions'
import { takesNamed, useTakes } from '@/pages/live/use-takes'

import { tone } from './take-shelf'

afterEach(cleanup)

const UID = /^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/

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

    await act(async () => void (await result.current.remove(takeSampleId(1))))
    expect(await result.current.identify(takeSampleId(1))).toBeNull()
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
    const set = { cues: [{ sample: String(takeSampleId(3)) }, { sample: '7' }, { sample: 'bell' }, null, { sample: String(takeSampleId(2)) }] }
    expect(cueSoundsOf(set.cues)).toEqual([takeSampleId(3), 7, takeSampleId(2)])
    expect(takesNamed([{ sampleId: takeSampleId(2) }], [{ source: takeSampleId(5) }], cueSoundsOf(set.cues))).toEqual([
      takeSampleId(2),
      takeSampleId(3),
      takeSampleId(5),
    ])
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
