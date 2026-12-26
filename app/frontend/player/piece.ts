// A piece made in Ambient Town, opened to be played and performed with no
// page around it: what the set player (`bridge.ts`, `standalone/player.ts`)
// plays for a game or another site.
//
// It is the app's own way from a `.ambient` file to sound (`session-file.ts`,
// `saved-sessions.ts`, the arrangement, `LiveEngine`, the sample loader) with
// two things different. Nothing is kept: the takes a file carries go on a
// shelf in memory, its recipes in a library with no storage, and renders are
// made again each visit, so the browser of whoever plays the game is left as
// it was. And nothing is edited: the piece is as it was saved, and the
// performance rides on top of it (`pages/live/perform.ts`).
//
// Not played here, as they are not when the app opens a piece either: the
// chord loop until it is started, and what ages as the loop turns.

import { createEngine } from '@kieranklaassen/live-mix'

import { factorySample, factorySampleKnown } from '@/audio/factory-sounds'
import { strokeAudio } from '@/audio/way-takes'
import { factoryShift } from '@/audio/generated-sounds'
import { LIVE_ENGINE_OPTIONS, LiveEngine } from '@/audio/live-engine'
import { isMadeSampleId, madeSoundUrl } from '@/audio/made-sounds'
import { soundTunedAs, tuningsOf } from '@/audio/own-tuning'
import { createRenderRunner } from '@/audio/render-pool'
import { NullRenderStore } from '@/audio/render-store'
import { Renders } from '@/audio/renders'
import { SampleLoader, predictedBudgetBytes } from '@/audio/sample-loader'
import { isTakeSampleId, takeUrl } from '@/audio/takes'
import { Warmer } from '@/audio/warmer'
import { Arrangement, soundsOf } from '@/pages/live/arrangement'
import { MadeLibrary } from '@/pages/live/made-library'
import { PerformRig, followPiece, soundTrack } from '@/pages/live/perform'
import { strokeAudioIds } from '@/pages/live/stroke-chords'
import { rigEngineOf } from '@/pages/live/perform-engine'
import { isAllowedSampleUrl } from '@/pages/live/sample-drag'
import {
  cueSoundIds,
  fetchTakes,
  isReadableSession,
  takesFromFile,
  takesNamedBy,
  unpackSession,
} from '@/pages/live/saved-sessions'
import { adoptSoundFiles, decodeSoundFile } from '@/pages/live/session-audio-files'
import { readSessionFile } from '@/pages/live/session-file'

import type { PlayedPiece } from './bridge'
import { memoryShelf } from './shelf'
import { workerClock } from './worker-clock'

/** Why a sound is silent that was given up on (`STALLED_SECONDS`). */
const TOO_LONG = 'It took too long to make ready.'

/** A sound of the piece that has no audio here, and why, in words for whoever put the piece in their page. */
export interface SilentSound {
  name: string
  why: string
}

export interface OpenedPiece {
  /** What the piece was saved as. */
  readonly name: string
  readonly arrangement: Arrangement
  readonly live: LiveEngine
  /** The performance: scenes, the sounds that are in, the dials and the cues. */
  readonly rig: PerformRig
  /** The sounds that could not be had. The rest of the piece plays without them. */
  readonly silent: readonly SilentSound[]
  /** How loud the piece is in the host's mix, 0 to 1, on top of its own Master. */
  setVolume(value: number): void
  /** Stops the piece and lets go of everything it holds, the audio context with it. */
  close(): Promise<void>
}

export interface OpenPieceOptions {
  /** Fetches a sound that is a file somewhere; the browser's own `fetch` unless given. */
  fetch?: (url: string) => Promise<ArrayBuffer>
  /**
   * The audio context to play on: one made in the press that asked for the
   * piece (`LiveEngine.openContext`), where a browser lets sound start only
   * from inside a press and the file is still to be fetched. The piece owns
   * it from here, and closes it. Unless given, one is made here.
   */
  context?: AudioContext
  /**
   * Where the piece sounds, in place of the context's own output: a node of `context`,
   * which is then the caller's own and has other sound on it. Such a context is left
   * open when the piece is closed, and when the piece cannot be opened. The radio plays
   * a piece into its mix this way (`pages/radio/live.ts`).
   */
  output?: AudioNode
  /** Told as the piece's sounds are made ready: how many are, and of how many. */
  progress?: (ready: number, of: number) => void
  /**
   * The most the file may unpack to, in bytes: given where the file is
   * anybody's, since a small file can say it unpacks to a great deal. One
   * that would pass it is refused before it is unpacked.
   */
  most?: number
  /**
   * How long the piece waits with none of its sounds made ready before it goes
   * on without the ones still on their way, in seconds. `STALLED_SECONDS`
   * unless given.
   */
  stalledSeconds?: number
}

/**
 * How long a piece waits with no sound made ready before it plays without the
 * ones still on their way, in seconds. A fetch that never ends, or a render
 * that never comes back, would otherwise keep the whole piece from opening
 * with nothing said. A sound the engine is given after that is heard all the
 * same.
 */
export const STALLED_SECONDS = 45

/** What `Stall.late` resolves to. */
const LATE = Symbol('late')

/** A watch on loads that go on side by side: whether any of them still ends. */
export interface Stall {
  /** One of them ended: the wait starts again. */
  moved(): void
  /** Resolves once `seconds` have gone by with none ending. Never rejects. */
  readonly late: Promise<typeof LATE>
  /** Stops the watch. `late` is left as it is. */
  stop(): void
}

/**
 * Starts a watch. It counts seconds as the page lives them, not the clock's:
 * a machine that slept, or a page whose timers the browser held back, has not
 * waited, and a sound is not given up on for that.
 */
export function watchStall(seconds: number, everyMs = 1000): Stall {
  let quiet = 0
  let tell: (late: typeof LATE) => void = () => {}
  const late = new Promise<typeof LATE>((resolve) => (tell = resolve))
  const timer = setInterval(() => {
    quiet += 1
    if (quiet < seconds) return
    clearInterval(timer)
    tell(LATE)
  }, everyMs)
  return {
    moved: () => void (quiet = 0),
    late,
    stop: () => clearInterval(timer),
  }
}

/**
 * Where a sound the piece names has its audio, or null when it has none here.
 * `known` is what the piece as opened can say. A cue names its sound by id
 * alone and that sound need not be on the field, so a cue of a pack's sound
 * has no address until the packs' sounds are fetched, which nothing else here
 * does for it: they are asked for.
 */
export async function pieceSoundUrl(
  sampleId: number,
  known: (sampleId: number) => string | null,
): Promise<string | null> {
  return known(sampleId) ?? (await factorySampleKnown(sampleId))?.url ?? null
}

async function fetchBytes(url: string): Promise<ArrayBuffer> {
  // Nothing of the person's sign-in goes with it: the player plays for whichever page holds it.
  const response = await fetch(url, { credentials: 'omit' })
  if (!response.ok) throw new Error(`The file could not be fetched (${response.status}).`)
  return response.arrayBuffer()
}

/**
 * Opens the bytes of a `.ambient` file: reads it, builds the engine on a new
 * audio context, loads every sound a stroke or a cue plays, and stands a rig
 * on it. The context starts suspended where the browser wants a press first;
 * `live.context.resume()` from that press starts the sound.
 *
 * Throws what to tell the person when the file is not a piece this build can
 * play. A sound that cannot be had does not stop the piece: it is in `silent`.
 */
export async function openPiece(bytes: Uint8Array, options: OpenPieceOptions = {}): Promise<OpenedPiece> {
  const given = options.context
  // A context with other sound on it is its owner's to close.
  const lent = given !== undefined && options.output !== undefined
  let file: Awaited<ReturnType<typeof readSessionFile>>
  try {
    file = await readSessionFile(bytes, options.most === undefined ? {} : { most: options.most })
    if (!isReadableSession(file)) throw new Error('This file is not a piece this player can read.')
  } catch (failure) {
    // A context that was handed over is this piece's to give back, whether or not there is a piece.
    if (given && !lent && given.state !== 'closed') await given.close().catch(() => {})
    throw failure
  }

  const context = given ?? LiveEngine.openContext()
  const closers: (() => void | Promise<void>)[] = []
  const closeAll = async () => {
    for (const close of closers.reverse()) await close()
    closers.length = 0
  }
  try {
    // What the file carries, onto a shelf and into a library that nothing outlives.
    const shelf = memoryShelf()
    const made = new MadeLibrary(null)
    const moved = await fetchTakes(takesFromFile(file), shelf, file.takes, takesNamedBy(file))
    const brought = await adoptSoundFiles(file, shelf, (audio) => decodeSoundFile(audio, context), moved)
    const arrangement = new Arrangement(unpackSession(brought, made, brought.moved))

    // The engine keeps time from a worker, so a frame nobody sees is not slowed down.
    const clock = workerClock()
    if (clock) closers.push(() => clock.dispose())
    const engine = createEngine({
      context,
      ...LIVE_ENGINE_OPTIONS,
      ...(clock ? { setIntervalFn: clock.setIntervalFn, clearIntervalFn: clock.clearIntervalFn } : {}),
    })
    const live = await LiveEngine.build(engine, {}, arrangement.document)
    let closed = false
    closers.push(async () => {
      closed = true
      if (lent) live.dispose()
      else await live.close()
    })
    if (options.output) live.soundInto(options.output)
    if (live.unplayable !== null) throw new Error('This piece was saved by a version this player cannot play.')

    // The sounds: rendered or decoded here, each time, and kept nowhere.
    const runner = createRenderRunner()
    closers.push(() => runner.dispose())
    const warmer = new Warmer({ lanes: () => runner.lanes })
    closers.push(() => warmer.dispose())
    const renders = new Renders({
      runner,
      store: Promise.resolve(new NullRenderStore()),
      warmer,
      sampleRate: context.sampleRate,
    })
    const sounds = soundsOf(arrangement.score)
    const named = new Map(sounds.map((sound) => [sound.sampleId, sound]))
    const urlOf = (sampleId: number): string | null => {
      const url = named.get(sampleId)?.url
      if (url) return url
      const factory = factorySample(sampleId)
      if (factory) return factory.url
      if (isMadeSampleId(sampleId)) return made.sound(sampleId) ? madeSoundUrl(sampleId) : null
      return isTakeSampleId(sampleId) ? takeUrl(sampleId) : null
    }
    const shift = factoryShift(arrangement.snapshot.key)
    const tunings = tuningsOf(arrangement.score)
    const deviceMemory = (navigator as { deviceMemory?: number }).deviceMemory
    const loader = new SampleLoader(
      {
        engine: () => (closed ? null : live),
        renders: () => renders,
        allowed: isAllowedSampleUrl,
        made: (sampleId) => made.sound(sampleId),
        sampleUrl: urlOf,
        takeAudio: (sampleId) => shelf.audio(sampleId),
        fetch: options.fetch ?? fetchBytes,
        // A piece saved before a pan took one channel as it takes two listens for its sounds (audio/one-channel.ts).
        loaded: (sampleId, sample) => arrangement.heard(sampleId, sample.buffer.numberOfChannels),
        // Everything loaded here is the piece's: none of it is let go.
        inUse: () => true,
        spare: () => Promise.resolve(),
        factoryShift: () => shift,
        factoryShiftOf: () => undefined,
        factoryRendered: () => {},
        // A drum loop or a pulse is played at the tempo the piece was saved at.
        factoryTempo: () => arrangement.bpm,
        factoryTempoOf: () => undefined,
        // In the piece's tuning, or in the one a sound has for itself, as the page it was made on renders it.
        tuning: (sampleId) => soundTunedAs(tunings, sampleId),
      },
      { budgetBytes: predictedBudgetBytes(deviceMemory) },
    )

    const silent: SilentSound[] = brought.unread.map(({ name, why }) => ({ name, why }))
    const quiet = new Set(silent.map((sound) => sound.name))
    const wanted = new Set([
      ...sounds.filter((sound) => sound.strokes > 0).map((sound) => sound.sampleId),
      ...cueSoundIds(arrangement.score),
    ])
    // A stroke may play a variant of its sound (stroke-variants.ts): audio of its own, under the sound's name.
    // One that takes chords in turn (stroke-chords.ts) plays one for each chord, and one played a way
    // (stroke-ways.ts) one for each pass of the way.
    const variants = new Map<number, { name: string; url: string }>()
    for (const stroke of arrangement.strokes) {
      for (const id of strokeAudioIds(stroke)) {
        const audio = id === stroke.sampleId || variants.has(id) ? null : strokeAudio(stroke, id)
        if (audio) variants.set(id, { name: stroke.name, url: audio.url })
      }
    }
    const cueNames = new Map(
      arrangement.snapshot.perform.cues.map((cue) => [cue.sample, cue.name] as const),
    )
    const all = [...wanted, ...variants.keys()]
    let ready = 0
    options.progress?.(0, all.length)
    const stall = watchStall(options.stalledSeconds ?? STALLED_SECONDS)
    closers.push(() => stall.stop())
    await Promise.all(
      all.map(async (sampleId) => {
        const variant = variants.get(sampleId)
        const name =
          variant?.name ?? named.get(sampleId)?.name ?? cueNames.get(String(sampleId)) ?? `Sound ${sampleId}`
        const miss = (why: string) => {
          if (!quiet.has(name)) silent.push({ name, why })
          quiet.add(name)
        }
        try {
          const url = variant?.url ?? (await Promise.race([pieceSoundUrl(sampleId, urlOf), stall.late]))
          if (url === LATE) return miss(TOO_LONG)
          if (url === null) return miss('Its audio is not with the piece.')
          const loaded = await Promise.race([loader.load(sampleId, url), stall.late])
          // The piece goes on without a sound that never comes, and says which.
          if (loaded === LATE) return miss(TOO_LONG)
          // A variant is as long as its sound: only the sound tells the piece its length.
          if (loaded && !variant) arrangement.sourceLoaded(sampleId, loaded.durationSec)
          else if (!loaded) miss('Its audio is somewhere this player cannot fetch it from.')
        } catch (failure) {
          miss(failure instanceof Error && failure.message ? failure.message : 'Its audio could not be read.')
        } finally {
          ready += 1
          stall.moved()
          options.progress?.(ready, all.length)
        }
      }),
    )
    stall.stop()
    live.engine.scheduler.refresh()
    await live.whenRendered()

    // The performance, on the piece as it was saved.
    const rig = new PerformRig(arrangement.snapshot.perform, {
      bpm: () => arrangement.bpm,
      seed: () => arrangement.snapshot.seed,
    })
    closers.push(() => rig.dispose())
    closers.push(followPiece(rig, arrangement))
    rig.attach(rigEngineOf(live))

    let volume = 1
    const applyVolume = () => live.setMasterGain(arrangement.snapshot.controls['master.gain'] * volume)
    closers.push(
      live.onRendered(() => {
        rig.refresh()
        // A render puts the Master where the piece has it: the host's volume goes back on top.
        if (volume !== 1) applyVolume()
      }),
    )

    return {
      name: file.name,
      arrangement,
      live,
      rig,
      silent,
      setVolume(value) {
        volume = Math.min(1, Math.max(0, Number.isFinite(value) ? value : 1))
        applyVolume()
      },
      close: closeAll,
    }
  } catch (failure) {
    await closeAll()
    // With no engine made yet there is still a context to give back.
    if (!lent && context.state !== 'closed') await context.close().catch(() => {})
    throw failure
  }
}

/** An open piece as the bridge plays it (`bridge.ts`). */
export function playedPiece(opened: OpenedPiece): PlayedPiece {
  const { arrangement, live, rig } = opened
  const context = live.context
  const transport = live.engine.transport
  return {
    name: opened.name,
    rig,
    silent: opened.silent,
    bpm: () => arrangement.bpm,
    sounds: () =>
      arrangement.snapshot.sounds
        .filter((sound) => sound.strokes > 0)
        .map((sound) => ({ track: soundTrack(sound.sampleId), name: sound.name })),
    now: () => context.currentTime,
    soundOn: () => context.state === 'running',
    resume: () => context.resume(),
    onSound(listener) {
      context.addEventListener('statechange', listener)
      return () => context.removeEventListener('statechange', listener)
    },
    transport: {
      get state() {
        return transport.state
      },
      start: (at) => {
        // A piece that does not loop stands at its end once it has played through, and a start from there
        // is over at once: it goes back to its start first.
        if (transport.state !== 'playing') transport.stop()
        transport.start(at)
      },
      stop: () => transport.stop(),
      onChange: (listener) => transport.onChange(() => listener()),
    },
    setVolume: (value) => opened.setVolume(value),
    close: () => opened.close(),
  }
}
