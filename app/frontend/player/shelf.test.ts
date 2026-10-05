// The player's shelf of takes: what a piece brings with it, held in memory
// and nowhere else.

import { describe, expect, it } from 'vitest'

import { isTakeSampleId, takeSampleId } from '@/audio/takes'
import { tone } from '@/test/take-shelf'

import { memoryShelf } from './shelf'

const brought = (uid: string, name = 'Bell') => ({
  uid,
  name,
  durationSec: 1,
  channelCount: 1,
  sampleRate: 48_000,
  createdAt: 2_000,
})

describe('a shelf in memory', () => {
  it('has nothing on it to start with', async () => {
    const shelf = memoryShelf()
    expect(await shelf.identify(takeSampleId(1))).toBeNull()
    expect(await shelf.audio(takeSampleId(1))).toBeNull()
    expect(await shelf.withUid('uid-a')).toBeNull()
  })

  it('keeps a take that is brought to it, with its audio, under the first take’s number', async () => {
    const shelf = memoryShelf()
    const audio = tone(0.25, 0.5)
    const id = await shelf.adopt(brought('uid-a'), audio)
    expect(id).toBe(takeSampleId(1))
    expect(await shelf.withUid('uid-a')).toBe(id)
    expect(await shelf.audio(id)).toBe(audio)
    expect(await shelf.identify(id)).toEqual({ ...brought('uid-a'), id })
  })

  it('knows a take it already has by its uid, and keeps the audio it had', async () => {
    const shelf = memoryShelf()
    const first = tone(0.25)
    const id = await shelf.adopt(brought('uid-a'), first)
    expect(await shelf.adopt(brought('uid-a', 'Bell again'), tone(0.75))).toBe(id)
    expect(await shelf.audio(id)).toBe(first)
    expect((await shelf.identify(id))?.name).toBe('Bell')
    // Another take goes beside it.
    expect(await shelf.adopt(brought('uid-b'), tone(0.5))).toBe(takeSampleId(2))
  })

  it('gives a take a new uid in place of the one it was brought under, and knows it by that from then on', async () => {
    const shelf = memoryShelf()
    const audio = tone(0.25)
    const id = await shelf.adopt(brought('uid-a'), audio)

    const anew = await shelf.identifyAnew(id)
    expect(anew).toEqual({ ...brought('uid-a'), id, uid: expect.stringMatching(/^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/) })
    expect(await shelf.identify(id)).toEqual(anew)
    expect(await shelf.withUid(anew!.uid)).toBe(id)
    expect(await shelf.withUid('uid-a')).toBeNull()
    expect(await shelf.audio(id)).toBe(audio)
    // Nothing is given to a take that is not here.
    expect(await shelf.identifyAnew(takeSampleId(9))).toBeNull()
  })

  it('hands out a number no take here has had, each time another', async () => {
    const shelf = memoryShelf()
    const reserved = [await shelf.reserve(), await shelf.reserve()]
    expect(reserved).toEqual([takeSampleId(1), takeSampleId(2)])
    expect(reserved.every(isTakeSampleId)).toBe(true)
    // A number that was given away has nothing behind it, and no take is put under it later.
    expect(await shelf.identify(reserved[0])).toBeNull()
    expect(await shelf.audio(reserved[0])).toBeNull()
    expect(await shelf.adopt(brought('uid-a'), tone(0.25))).toBe(takeSampleId(3))
  })

  it('shares nothing with another shelf', async () => {
    const one = memoryShelf()
    const other = memoryShelf()
    await one.adopt(brought('uid-a'), tone(0.25))
    expect(await other.withUid('uid-a')).toBeNull()
    expect(await other.reserve()).toBe(takeSampleId(1))
  })
})
