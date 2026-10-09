// Where the player finds the audio of a sound a piece names by its id alone:
// a cue's sound need not be on the field, so the piece carries no address for
// it, and a pack's sound has none until the packs' sounds have been fetched,
// which nothing else in the player does. The packs here are the test's own
// (test/fake-sound-packs.ts).

import { beforeEach, describe, expect, it, vi } from 'vitest'

const library = vi.hoisted(() => ({ asked: 0, offline: false }))

vi.mock('@kieranklaassen/live-mix/dsp', async (importOriginal) => {
  const original = await importOriginal<typeof import('@kieranklaassen/live-mix/dsp')>()
  const { fakeSoundPacks: fake } = await import('../test/fake-sound-packs')
  const { FACTORY_PACKS, sounds } = fake(original)
  return {
    ...original,
    FACTORY_PACKS,
    loadFactoryPackSounds: () => {
      library.asked += 1
      return library.offline ? Promise.reject(new Error('offline')) : Promise.resolve(sounds)
    },
  }
})

/** A player that has just opened a piece: nothing of the packs is fetched. */
async function opened() {
  vi.resetModules()
  const dsp = await import('@kieranklaassen/live-mix/dsp')
  const sounds = await import('@/audio/factory-sounds')
  const { pieceSoundUrl } = await import('./piece')
  const { fakeSoundPacks } = await import('../test/fake-sound-packs')
  const fake = fakeSoundPacks(dsp).sounds
  // What `openPiece` knows of a sound with no stroke: a factory sound that is listed, and nothing else here.
  const known = (sampleId: number) => sounds.factorySample(sampleId)?.url ?? null
  return { sounds, fake, known, pieceSoundUrl }
}

describe('where the player finds a sound the piece names by id alone', () => {
  beforeEach(() => {
    library.asked = 0
    library.offline = false
  })

  it('fetches the packs for a cue of a pack’s sound, which has no stroke to name its audio', async () => {
    const { sounds, fake, known, pieceSoundUrl } = await opened()
    const sampleId = sounds.factorySampleId(fake[4])
    expect(known(sampleId)).toBeNull()
    expect(await pieceSoundUrl(sampleId, known)).toBe(`factory:${fake[4].id}`)
    expect(library.asked).toBe(1)
  })

  it('answers at once for a sound that is known, and does not fetch the packs for one that is no factory sound’s', async () => {
    const { sounds, known, pieceSoundUrl } = await opened()
    const [bank] = sounds.FACTORY_SAMPLES
    expect(await pieceSoundUrl(bank.id, known)).toBe(bank.url)
    expect(await pieceSoundUrl(7, () => '/samples/7.wav')).toBe('/samples/7.wav')
    // An upload that did not come with the piece, a made sound whose recipe is gone, a take with no audio.
    for (const gone of [7, -3, 2_000_000_004, 3_000_000_001]) expect(await pieceSoundUrl(gone, known)).toBeNull()
    expect(library.asked).toBe(0)
  })

  it('says a pack’s sound has no audio here when the packs cannot be fetched or do not hold it', async () => {
    const { sounds, fake, known, pieceSoundUrl } = await opened()
    library.offline = true
    expect(await pieceSoundUrl(sounds.factorySampleId(fake[0]), known)).toBeNull()
    library.offline = false
    // A sound of a pack this build does not have.
    expect(await pieceSoundUrl(1_000_099_999, known)).toBeNull()
  })
})

describe('a piece whose sounds stop coming', () => {
  /** What the watch says, as the test waits on it. */
  async function watched(seconds: number) {
    vi.resetModules()
    const { watchStall } = await import('./piece')
    const stall = watchStall(seconds)
    let late = false
    void stall.late.then(() => (late = true))
    const isLate = async () => {
      await Promise.resolve()
      return late
    }
    return { stall, isLate }
  }

  it('is late once that many seconds have gone by with no sound made ready, and not before', async () => {
    vi.useFakeTimers()
    try {
      const { stall, isLate } = await watched(3)
      await vi.advanceTimersByTimeAsync(2900)
      expect(await isLate()).toBe(false)
      await vi.advanceTimersByTimeAsync(200)
      expect(await isLate()).toBe(true)
      stall.stop()
    } finally {
      vi.useRealTimers()
    }
  })

  it('starts its wait again at each sound that is made ready, however long they take together', async () => {
    vi.useFakeTimers()
    try {
      const { stall, isLate } = await watched(3)
      for (let sound = 0; sound < 6; sound += 1) {
        await vi.advanceTimersByTimeAsync(2000)
        stall.moved()
      }
      expect(await isLate()).toBe(false)
      await vi.advanceTimersByTimeAsync(3100)
      expect(await isLate()).toBe(true)
    } finally {
      vi.useRealTimers()
    }
  })

  it('counts the seconds the page lived, so a machine that slept has not waited', async () => {
    vi.useFakeTimers()
    try {
      const { isLate } = await watched(3)
      await vi.advanceTimersByTimeAsync(1100)
      // The clock goes on an hour with no timer run: asleep, or a page whose timers were held back.
      vi.setSystemTime(Date.now() + 3_600_000)
      await vi.advanceTimersByTimeAsync(1000)
      expect(await isLate()).toBe(false)
      await vi.advanceTimersByTimeAsync(1000)
      expect(await isLate()).toBe(true)
    } finally {
      vi.useRealTimers()
    }
  })

  it('says nothing once it is stopped', async () => {
    vi.useFakeTimers()
    try {
      const { stall, isLate } = await watched(2)
      stall.stop()
      await vi.advanceTimersByTimeAsync(10_000)
      expect(await isLate()).toBe(false)
    } finally {
      vi.useRealTimers()
    }
  })
})
