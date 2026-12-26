// Where the player finds the audio of a sound a piece names by its id alone:
// a cue's sound need not be on the field, so the piece carries no address for
// it, and a pack's sound has none until the packs' sounds have been fetched,
// which nothing else in the player does. The packs here are the test's own
// (test/fake-sound-packs.ts).
//
// And which audio a piece asks for as it is opened: a stroke that takes
// chords in turn plays one for each chord, so each is loaded. The piece is a
// file as the app writes one, opened by `openPiece` itself, with the loader
// of sounds and the app's engine stood in for.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

const library = vi.hoisted(() => ({ asked: 0, offline: false }))

/**
 * What stands in for the loader of sounds where a whole piece is opened: it
 * lists what it was asked for, by sample id and address, and makes no audio.
 */
const loader = vi.hoisted(() => ({
  asked: [] as [number, string][],
  /** What the piece told the loader to do when a sound's audio is in the engine. */
  /** The tuning it renders a sound's notes in. */
  tuning: null as ((sampleId: number) => { tuning: string; root: number }) | null,
  loaded: null as ((sampleId: number, sample: { buffer: { numberOfChannels: number } }, asked: boolean) => void) | null,
}))

vi.mock('@/audio/sample-loader', async (importOriginal) => ({
  ...(await importOriginal<typeof import('@/audio/sample-loader')>()),
  SampleLoader: class {
    constructor(host: { loaded: NonNullable<typeof loader.loaded>; tuning: NonNullable<typeof loader.tuning> }) {
      loader.loaded = host.loaded
      loader.tuning = host.tuning
    }
    load(sampleId: number, url: string) {
      loader.asked.push([sampleId, url])
      return Promise.resolve({ durationSec: 8 })
    }
  },
}))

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

describe('the audio a piece loads for its strokes', () => {
  afterEach(() => {
    vi.restoreAllMocks()
  })

  /**
   * A player that is handed pieces. The engine under a piece is the library's
   * own over its mocks; the app's engine on top of it needs a browser to be
   * built, so it is the little of one that opening a piece touches.
   */
  async function player() {
    vi.resetModules()
    loader.asked = []
    const sounds = await import('@/audio/factory-sounds')
    const { LiveEngine } = await import('@/audio/live-engine')
    const { Arrangement } = await import('@/pages/live/arrangement')
    const { MadeLibrary } = await import('@/pages/live/made-library')
    const { packSession } = await import('@/pages/live/saved-sessions')
    const { packSessionFile } = await import('@/pages/live/session-file')
    const chords = await import('@/pages/live/stroke-chords')
    const ways = await import('@/pages/live/stroke-ways')
    const passes = await import('@/audio/way-takes')
    const { createSampleRegion } = await import('@/pages/live/timeline-model')
    const { asAudioContext, createMockContext } = await import('@kieranklaassen/live-mix/testing')
    const { openPiece } = await import('./piece')
    vi.spyOn(LiveEngine, 'build').mockImplementation(
      async (engine) =>
        ({
          engine,
          context: engine.context,
          unplayable: null,
          synth: { strip: null },
          clips: {},
          brushTrack: () => undefined,
          toneStage: { set: () => {} },
          setPerformSpace: () => {},
          whenRendered: () => Promise.resolve(),
          onRendered: () => () => {},
          setMasterGain: () => {},
          close: async () => engine.dispose(),
        }) as unknown as import('@/audio/live-engine').LiveEngine,
    )
    // A sound of the bank that can be put on two chords besides its own, and those two.
    const bank = sounds.FACTORY_SAMPLES.find((sample) => chords.chordChoices(sample.id).length >= 3)
    if (!bank) throw new Error('no sound of the bank has three chords to choose from')
    const [second, third] = chords.chordChoices(bank.id).filter((step) => step !== 0)
    type Says = { variant?: number; chords?: { steps: number[]; every: number } }
    /** A stroke of that sound from `startSec`, with whatever else it says. */
    const stroke = (id: string, startSec: number, says: Says = {}) => ({
      ...createSampleRegion({ id, sampleId: bank.id, name: bank.name, url: bank.url, startSec, sourceDurationSec: 4 }),
      ...says,
    })
    /** A stroke of a file, which is audio and has no chord to move. */
    const rain = (id: string, startSec: number, says: Says = {}) => ({
      ...createSampleRegion({ id, sampleId: 7, name: 'Rain', url: '/rain.wav', startSec, sourceDurationSec: 4 }),
      ...says,
    })
    /**
     * Saves a piece of these strokes to a file as the app does, and opens the file. With `flatBefore` it is a
     * piece saved with its Depth at 0 by a build from before a piece said which pan its levels are written for.
     */
    const save = async (
      strokes: ReturnType<typeof stroke>[],
      flatBefore = false,
      also: (arrangement: InstanceType<typeof Arrangement>) => void = () => {},
    ) => {
      const arrangement = new Arrangement()
      arrangement.commit(strokes, 'Paint')
      also(arrangement)
      if (flatBefore) arrangement.setDepth(0)
      let saved = arrangement.serialize()
      if (flatBefore) {
        const score = JSON.parse(saved) as { meta: Record<string, unknown> }
        delete score.meta.oneChannel
        saved = JSON.stringify(score)
      }
      return packSessionFile({ name: 'Evening', ...packSession(saved, new MadeLibrary(null)) }, new Map())
    }
    /** Opens a file of a piece, as it was saved here or by another player. */
    const openFile = async (bytes: Uint8Array) => {
      const told: [number, number][] = []
      const piece = await openPiece(bytes, {
        context: asAudioContext(createMockContext({ sampleRate: 48_000 })) as AudioContext,
        progress: (ready, of) => told.push([ready, of]),
      })
      // What the loader was asked for, in the order of the sample ids: the loads go side by side.
      const asked = [...loader.asked].sort(([a], [b]) => a - b)
      return { piece, asked, told }
    }
    const open = async (strokes: ReturnType<typeof stroke>[], flatBefore = false) => openFile(await save(strokes, flatBefore))
    /** What loading a variant of the bank's sound asks for: the variant's own id, at the address that says how it is played. */
    const variantLoad = (sampleId: number): [number, string] => {
      const variant = sounds.variantOf(sampleId)
      if (!variant) throw new Error(`${sampleId} is no variant`)
      return [sampleId, sounds.variantUrl(bank.url, variant)]
    }
    const inOrder = (loads: [number, string][]) => [...loads].sort(([a], [b]) => a - b)
    return { sounds, chords, ways, passes, bank, second, third, stroke, rain, createSampleRegion, save, openFile, open, variantLoad, inOrder }
  }

  it('turns down a sound in one channel of a piece saved with its Depth at 0 before a pan took one channel as it takes two', async () => {
    const { rain, open } = await player()
    const { piece } = await open([rain('a', 0)], true)
    expect(piece.arrangement.score.meta?.oneChannel).toEqual({ pan: 2, unheard: ['brush-7'] })
    // The loader says the sound's audio is in the engine, in one channel (`audio/one-channel.ts`).
    loader.loaded?.(7, { buffer: { numberOfChannels: 1 } }, true)
    expect(piece.arrangement.soundLevel(7)).toBe(0.707107)
    expect(piece.arrangement.score.meta?.oneChannel).toEqual({ pan: 2 })
    await piece.close()

    // A piece of today is left where it is.
    const today = await open([rain('a', 0)])
    loader.loaded?.(7, { buffer: { numberOfChannels: 1 } }, true)
    expect(today.piece.arrangement.soundLevel(7)).toBe(1)
    await today.piece.close()
  })

  it('has each sound rendered in the tuning of the piece, or in the one it has there for itself', async () => {
    const { save, openFile, rain } = await player()
    const { piece } = await openFile(
      await save([rain('a', 0)], false, (arrangement) => {
        arrangement.setKey({ root: 9, scale: 'minor' })
        arrangement.setTuning('just')
        arrangement.setOwnTuning('brush-8', { tuning: 'overtones', root: 2 })
      }),
    )
    expect(loader.tuning?.(7)).toMatchObject({ tuning: 'just', root: 9 })
    expect(loader.tuning?.(8)).toMatchObject({ tuning: 'overtones', root: 2 })
    await piece.close()
  })

  it('loads the audio of every chord a stroke takes in turn, not only the one it starts on', async () => {
    const { sounds, chords, bank, second, third, stroke, open, variantLoad, inOrder } = await player()
    const pad = stroke('pad', 0, { chords: { steps: [0, second, third], every: 4 } })
    const [own, onSecond, onThird] = chords.strokeAudioIds(pad)
    // Three chords are three sounds: the sound's own chord is the sound as it is listed.
    expect(own).toBe(bank.id)
    expect(new Set([own, onSecond, onThird]).size).toBe(3)
    expect([onSecond, onThird].map((id) => sounds.variantOf(id)?.chord)).toEqual([second, third])

    const { piece, asked, told } = await open([pad])
    expect(piece.arrangement.strokes.map((each) => [each.id, each.chords])).toEqual([
      ['pad', { steps: [0, second, third], every: 4 }],
    ])
    expect(asked).toEqual(inOrder([[bank.id, bank.url], variantLoad(onSecond), variantLoad(onThird)]))
    // Each is audio of its own, at an address of its own.
    expect(new Set(asked.map(([, url]) => url)).size).toBe(3)
    expect(piece.silent).toEqual([])
    // The piece is ready when all three are, and says so.
    expect(told[0]).toEqual([0, 3])
    expect(told[told.length - 1]).toEqual([3, 3])
    await piece.close()
  })

  it('loads the chords of the variant a stroke plays, and a chord two strokes share once', async () => {
    const { sounds, chords, bank, second, third, stroke, open, variantLoad, inOrder } = await player()
    const variant = sounds.variantSampleId(bank.sound, 5, { touch: 50 })
    expect(sounds.variantOf(variant)).not.toBeNull()
    // A stroke of a variant that starts on another chord than its sound's.
    const varied = stroke('varied', 0, { variant, chords: { steps: [third, 0], every: 2 } })
    const audio = chords.strokeAudioIds(varied)
    expect(new Set([variant, ...audio]).size).toBe(3)
    // Two strokes on the same chords of the sound as it is listed, the other way round.
    const pad = stroke('pad', 4, { chords: { steps: [0, second], every: 1 } })
    const again = stroke('again', 8, { chords: { steps: [second, 0], every: 8 } })
    const [, onSecond] = chords.strokeAudioIds(pad)
    expect(chords.strokeAudioIds(again)).toEqual([onSecond, bank.id])

    const { piece, asked } = await open([varied, pad, again])
    expect(piece.arrangement.strokes.map((each) => [each.id, each.variant, each.chords])).toEqual([
      ['varied', variant, { steps: [third, 0], every: 2 }],
      ['pad', undefined, { steps: [0, second], every: 1 }],
      ['again', undefined, { steps: [second, 0], every: 8 }],
    ])
    // The variant with its chord left to the seed is what no pass plays: it is not loaded.
    expect(asked).toEqual(inOrder([[bank.id, bank.url], variantLoad(onSecond), ...audio.map(variantLoad)]))
    expect(asked.map(([sampleId]) => sampleId)).not.toContain(variant)
    expect(piece.silent).toEqual([])
    await piece.close()
  })

  it('loads the audio of every pass of the way a stroke is played, each at the address that says how it is played', async () => {
    const first = await player()
    const { sounds, ways } = first
    const laid = (sample: (typeof sounds.FACTORY_SAMPLES)[number]) =>
      first.createSampleRegion({ id: 'way', sampleId: sample.id, name: sample.name, url: sample.url, startSec: 0, sourceDurationSec: 4 })
    const listed = (sample: (typeof sounds.FACTORY_SAMPLES)[number]) =>
      ways.waysOffered(laid(sample), { seed: 7 }).families.flatMap((family) => family.ways)
    const sample = sounds.FACTORY_SAMPLES.find((each) => listed(each).length > 0)
    if (!sample) throw new Error('no sound of the bank has a way to be played')
    const { given } = ways.strokesGivenWay([laid(sample)], ['way'], { way: listed(sample)[0].id, holds: 2 }, { seed: 7 })
    const [stroke] = given
    const way = stroke.way!
    // The pass of each place of the way's order, by the address it is rendered from: an id is that address's.
    const places = ways.wayPlaces(way)!.map((take) => first.passes.wayTakeUrl(sample.url, { way: way.id, seed: way.seed, far: way.far, take }))
    const loads = new Map(places.map((url): [number, string] => [first.passes.wayTakeSampleId(url), url]))
    expect(loads.size).toBeGreaterThan(1)
    expect(first.chords.strokeAudioIds(stroke)).toEqual(places.map((url) => first.passes.wayTakeSampleId(url)))
    const expected = first.inOrder([[sample.id, sample.url], ...loads])
    const bytes = await first.save([stroke])
    const here = await first.openFile(bytes)
    expect(here.asked).toEqual(expected)
    expect(here.piece.silent).toEqual([])
    expect(here.told[here.told.length - 1]).toEqual([expected.length, expected.length])
    await here.piece.close()

    // A player that has met no pass of any way: the file says the way in the stroke's paint, and that is enough.
    const fresh = await player()
    for (const [id] of loads) expect(fresh.passes.wayTakeUrlOf(id)).toBeUndefined()
    const there = await fresh.openFile(bytes)
    expect(there.piece.arrangement.strokes.map((each) => [each.id, each.way])).toEqual([['way', way]])
    expect(there.asked).toEqual(expected)
    expect(there.piece.silent).toEqual([])
    await there.piece.close()
  })

  it('loads for a piece with no chords exactly what it did before there were any', async () => {
    const { sounds, bank, stroke, rain, open, variantLoad } = await player()
    const variant = sounds.variantSampleId(bank.sound, 5, { touch: 50 })
    const { piece, asked, told } = await open([
      stroke('plain', 0),
      stroke('varied', 4, { variant }),
      stroke('same', 8, { variant }),
      rain('rain', 12),
      // What a stroke of a file says of chords is not read: it plays its file.
      rain('said', 16, { chords: { steps: [0, 2], every: 2 } }),
    ])
    expect(piece.arrangement.strokes.map((each) => each.id)).toEqual(['plain', 'varied', 'same', 'rain', 'said'])
    expect(piece.arrangement.strokes.every((each) => each.chords === undefined)).toBe(true)
    // The file, the sound, and the one variant of it two strokes play.
    expect(asked).toEqual([[7, '/rain.wav'], [bank.id, bank.url], variantLoad(variant)])
    expect(told[told.length - 1]).toEqual([3, 3])
    expect(piece.silent).toEqual([])
    await piece.close()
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

describe('a piece played inside another page’s mix', () => {
  afterEach(() => {
    vi.restoreAllMocks()
  })

  /** A player whose engine writes down what was asked of it, and an audio context that says when it was closed. */
  async function lent() {
    vi.resetModules()
    const { LiveEngine } = await import('@/audio/live-engine')
    const { Arrangement } = await import('@/pages/live/arrangement')
    const { MadeLibrary } = await import('@/pages/live/made-library')
    const { packSession } = await import('@/pages/live/saved-sessions')
    const { packSessionFile } = await import('@/pages/live/session-file')
    const { createSampleRegion } = await import('@/pages/live/timeline-model')
    const { asAudioContext, createMockContext } = await import('@kieranklaassen/live-mix/testing')
    const { openPiece } = await import('./piece')
    const asked = { into: [] as unknown[], disposed: 0, closed: 0 }
    vi.spyOn(LiveEngine, 'build').mockImplementation(
      async (engine) =>
        ({
          engine,
          context: engine.context,
          unplayable: null,
          synth: { strip: null },
          clips: {},
          brushTrack: () => undefined,
          toneStage: { set: () => {} },
          setPerformSpace: () => {},
          whenRendered: () => Promise.resolve(),
          onRendered: () => () => {},
          setMasterGain: () => {},
          soundInto: (node: unknown) => void asked.into.push(node),
          dispose: () => {
            asked.disposed += 1
            engine.dispose()
          },
          close: async () => {
            asked.closed += 1
            engine.dispose()
          },
        }) as unknown as import('@/audio/live-engine').LiveEngine,
    )
    const arrangement = new Arrangement()
    arrangement.commit(
      [createSampleRegion({ id: 'a', sampleId: 7, name: 'Rain', url: '/rain.wav', startSec: 0, sourceDurationSec: 4 })],
      'Paint',
    )
    const bytes = await packSessionFile(
      { name: 'Evening', ...packSession(arrangement.serialize(), new MadeLibrary(null)) },
      new Map(),
    )
    const mock = createMockContext({ sampleRate: 48_000 })
    const context = asAudioContext(mock) as AudioContext
    const closes = vi.spyOn(context, 'close')
    return { openPiece, bytes, context, closes, asked, output: mock.createGain() as unknown as AudioNode }
  }

  it('sounds into the node it was handed, and leaves the audio context open when it is closed', async () => {
    const { openPiece, bytes, context, closes, asked, output } = await lent()

    const piece = await openPiece(bytes, { context, output })
    expect(asked.into).toEqual([output])

    await piece.close()
    expect([asked.disposed, asked.closed]).toEqual([1, 0])
    expect(closes).not.toHaveBeenCalled()
  })

  it('leaves the audio context open when what it was handed is not a piece', async () => {
    const { openPiece, context, closes, output } = await lent()

    await expect(openPiece(Uint8Array.from([1, 2, 3]), { context, output })).rejects.toThrow()
    expect(closes).not.toHaveBeenCalled()
  })

  it('closes a context that is its own to close, as it did: one handed over with nowhere named to sound', async () => {
    const { openPiece, bytes, context, asked } = await lent()

    const piece = await openPiece(bytes, { context })
    expect(asked.into).toEqual([])
    await piece.close()
    expect([asked.disposed, asked.closed]).toEqual([0, 1])

    const again = await lent()
    await expect(again.openPiece(Uint8Array.from([1, 2, 3]), { context: again.context })).rejects.toThrow()
    expect(again.closes).toHaveBeenCalledTimes(1)
  })
})
