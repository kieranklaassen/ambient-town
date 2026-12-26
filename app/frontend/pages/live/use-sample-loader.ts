import { useCallback, useEffect, useRef, useState, type Dispatch, type RefObject, type SetStateAction } from 'react'

import type { LoadedSample, PlanarAudio } from '@kieranklaassen/live-mix'
import type { KeyTuning } from '@kieranklaassen/live-mix/dsp'

import { UnreadableAudio } from '@/audio/audio-file'
import { FACTORY_SAMPLES, lookAsListed } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { isLocalFileUrl } from '@/audio/local-file-url'
import type { MadeSound } from '@/audio/made-sounds'
import { EQUAL_TUNINGS, soundTunedAs, tunedAs, type PieceTunings } from '@/audio/own-tuning'
import { sameJobTuning, soundJob } from '@/audio/render-jobs'
import { createRenderRunner, type RenderRunner } from '@/audio/render-pool'
import { renderPrefix, rendersAreKept } from '@/audio/render-stamp'
import { NullRenderStore, openRenderStore } from '@/audio/render-store'
import { Renders } from '@/audio/renders'
import { SampleLoader, factoryTuning, lookOf, predictedBudgetBytes } from '@/audio/sample-loader'
import { Warmer, type Urgency } from '@/audio/warmer'
import { isAllowedSampleUrl } from './sample-drag'
import { withFault, withoutFaults, type SampleFaults } from './sample-faults'
import type { SampleInfo } from './timeline'

/** The engine's own devices take this share of real time before background preparation waits. */
export const CALM_LOAD = 0.6
/** How long sounds loaded on a prediction wait to be shown together, in milliseconds: one redraw for a burst of them. */
const LOOK_BATCH_MS = 80

/** Whether every factory sound renders the same under both: the piece's tuning is the same to a render, and so is each of the sounds' own. */
function rendersAlike(before: PieceTunings, now: PieceTunings): boolean {
  if (before === now) return true
  const holders = new Set([...Object.keys(before.own), ...Object.keys(now.own)])
  return sameJobTuning(before.piece, now.piece) && [...holders].every((holder) => sameJobTuning(tunedAs(before, holder), tunedAs(now, holder)))
}

interface UseSampleLoaderOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started: the ref holds an engine. */
  started: boolean
  /** The recipe of a made sound. */
  made: (sampleId: number) => MadeSound | undefined
  /** Where a sound's audio comes from now. */
  sampleUrl: (sampleId: number) => string | null
  takeAudio: (sampleId: number) => Promise<PlanarAudio | null>
  /** True while the piece or the brush uses the sound. */
  inUse: (sampleId: number) => boolean
  setSampleInfo: Dispatch<SetStateAction<ReadonlyMap<number, SampleInfo>>>
  /** Why each sound that could not be read has no audio (sample-faults.ts). */
  setSampleFaults: Dispatch<SetStateAction<SampleFaults>>
  /** Strokes of a sound were skipped while it had no audio: queue them now. */
  onAudio: () => void
  /** A sound's audio is in the engine, with this many channels (audio/one-channel.ts). */
  onHeard?: (sampleId: number, channels: number) => void
  /** How far the factory sounds are moved to sit in the key of the piece, in semitones (generated-sounds.ts). */
  factoryShift: number
  /** The shift the factory sound now in the engine was rendered at, where that was noted (use-generate.ts). */
  factoryShiftOf: (sampleId: number) => number | undefined
  /**
   * A factory sound rendered at this shift, and for one that keeps time at this tempo, is in the engine now;
   * `keyTuning` is the tuning it was rendered in, none under Equal.
   */
  factoryRendered: (sampleId: number, shift: number, bpm?: number, keyTuning?: KeyTuning) => void
  /** The tempo factory sounds that keep time are played at: the piece's, once it has stood still a moment (use-generate.ts). */
  factoryTempo: number
  /** The tempo the factory sound now in the engine was played at, as `factoryRendered` was told it. */
  factoryTempoOf: (sampleId: number) => number | undefined
  /**
   * The tunings of the piece: the factory sounds and the made sounds that play notes are rendered in it, or in
   * their own where they have one. Equal when left out.
   */
  tunings?: PieceTunings
  /** The tuning the factory sound now in the engine was rendered in, as `factoryRendered` was told it (use-generate.ts). */
  factoryTuningOf?: (sampleId: number) => KeyTuning | undefined
}

export interface SampleLoading {
  /** The sound's audio, loaded if it is not; null when it cannot be loaded from there. */
  ensureSampleLoaded: (sampleId: number, url: string) => Promise<LoadedSample | null>
  /** Has a sound ready before it is asked for (see sample-loader.ts). */
  preloadSample: (sampleId: number, url: string, urgency?: Exclude<Urgency, 'now'>) => void
  /** The renders of the running engine: previews are rendered and kept through it. Null before audio has started. */
  renders: () => Renders | null
  /** A file may have changed or come back: predictions that failed are tried again. */
  retryFailed: () => void
  /** What tells a sound's audio from any other, when its recipe can (a factory sound, a made sound). */
  audioKey: (sampleId: number) => string | null
  /** True while the sound is on its way into the engine. */
  isLoading: (sampleId: number) => boolean
}

function spareMoment(): Promise<void> {
  return new Promise((resolve) => {
    if (typeof requestIdleCallback === 'function') requestIdleCallback(() => resolve(), { timeout: 400 })
    else setTimeout(resolve, 0)
  })
}

/** What a row says of a file that is listed and cannot be had. */
const GONE = 'The file could not be read. It may have been moved or deleted since it was listed.'

export async function fetchBytes(url: string): Promise<ArrayBuffer> {
  // Only a file of a folder (an opened one's, or the watched one's) is gone
  // for good when it will not be had; anything over the network may be out of
  // reach for a moment, which says nothing about the file.
  const ofAFolder = isLocalFileUrl(url)
  let response: Response
  try {
    response = await fetch(url)
  } catch (failure) {
    if (ofAFolder) throw new UnreadableAudio(GONE)
    throw failure
  }
  if (!response.ok) {
    if (ofAFolder) throw new UnreadableAudio(GONE)
    throw new Error(`Sample fetch failed (${response.status})`)
  }
  try {
    return await response.arrayBuffer()
  } catch (failure) {
    // It went while its bytes were read: the answer began and its body broke off.
    if (ofAFolder) throw new UnreadableAudio(GONE)
    throw failure
  }
}

/**
 * Loads sounds into the engine, when asked and ahead of being asked: a sound
 * is loaded once however often it is wanted, several load side by side, and
 * a factory sound rendered on an earlier visit is read back instead of
 * rendered again. The factory sounds are all made ready in the background
 * once audio runs, while the machine is calm, in the key of the piece, and
 * again when that key moves.
 */
export function useSampleLoader({
  engineRef,
  started,
  made,
  sampleUrl,
  takeAudio,
  inUse,
  setSampleInfo,
  setSampleFaults,
  onAudio,
  onHeard,
  factoryShift,
  factoryShiftOf,
  factoryRendered,
  factoryTempo,
  factoryTempoOf,
  tunings = EQUAL_TUNINGS,
  factoryTuningOf,
}: UseSampleLoaderOptions): SampleLoading {
  const host = useRef({ made, sampleUrl, takeAudio, inUse, onAudio, onHeard, factoryShift, factoryShiftOf, factoryRendered, factoryTempo, factoryTempoOf, tunings, factoryTuningOf })
  host.current = { made, sampleUrl, takeAudio, inUse, onAudio, onHeard, factoryShift, factoryShiftOf, factoryRendered, factoryTempo, factoryTempoOf, tunings, factoryTuningOf }

  // One set of render workers for the page; the renders around them belong to an engine, since they are at its rate.
  const runnerRef = useRef<RenderRunner | null>(null)
  const rendersRef = useRef<{ engine: LiveEngine; renders: Renders } | null>(null)
  const rendersOf = useCallback((): Renders | null => {
    const engine = engineRef.current
    if (!engine) return null
    if (rendersRef.current?.engine === engine) return rendersRef.current.renders
    const runner = (runnerRef.current ??= createRenderRunner())
    const sampleRate = engine.context.sampleRate
    let glitches = engine.engine.stats.snapshot().glitches
    const calm = () => {
      const stats = engine.engine.stats.snapshot()
      // A dropout since the last look, or devices that already take most of real time: the background waits.
      const dropped = stats.glitches > glitches
      glitches = stats.glitches
      return !dropped && !(stats.supported && stats.averageLoad >= CALM_LOAD)
    }
    const renders = new Renders({
      runner,
      store: rendersAreKept()
        ? openRenderStore({ prefix: renderPrefix(sampleRate) })
        : Promise.resolve(new NullRenderStore()),
      warmer: new Warmer({ lanes: () => runner.lanes, calm }),
      sampleRate,
    })
    rendersRef.current = { engine, renders }
    return renders
  }, [engineRef])

  // What sounds loaded on a prediction look like, shown together a moment later.
  const pendingLooks = useRef(new Map<number, SampleInfo>())
  const lookTimer = useRef<ReturnType<typeof setTimeout> | null>(null)
  const showLooks = useCallback(() => {
    if (lookTimer.current !== null) clearTimeout(lookTimer.current)
    lookTimer.current = null
    const looks = pendingLooks.current
    if (looks.size === 0) return
    pendingLooks.current = new Map()
    setSampleInfo((previous) => {
      const next = new Map(previous)
      for (const [sampleId, look] of looks) next.set(sampleId, look)
      return next
    })
  }, [setSampleInfo])

  const [loader] = useState(
    () =>
      new SampleLoader(
        {
          engine: () => engineRef.current,
          renders: rendersOf,
          allowed: (url) => isAllowedSampleUrl(url),
          made: (sampleId) => host.current.made(sampleId),
          sampleUrl: (sampleId) => host.current.sampleUrl(sampleId),
          takeAudio: (sampleId) => host.current.takeAudio(sampleId),
          fetch: fetchBytes,
          inUse: (sampleId) => host.current.inUse(sampleId),
          spare: spareMoment,
          factoryShift: () => host.current.factoryShift,
          factoryShiftOf: (sampleId) => host.current.factoryShiftOf(sampleId),
          factoryRendered: (sampleId, shift, bpm, keyTuning) =>
            keyTuning === undefined
              ? host.current.factoryRendered(sampleId, shift, bpm)
              : host.current.factoryRendered(sampleId, shift, bpm, keyTuning),
          factoryTempo: () => host.current.factoryTempo,
          factoryTempoOf: (sampleId) => host.current.factoryTempoOf(sampleId),
          tuning: (sampleId) => soundTunedAs(host.current.tunings, sampleId),
          factoryTuningOf: (sampleId) => host.current.factoryTuningOf?.(sampleId),
          unreadable: (sampleId, reason) => setSampleFaults((faults) => withFault(faults, sampleId, reason)),
          loaded: (sampleId, sample, asked) => {
            // Before its strokes are queued: a sound of an older piece may be due its fader's turn down.
            host.current.onHeard?.(sampleId, sample.buffer.numberOfChannels)
            // It was refused before and reads now: a file put right, or a take brought back.
            setSampleFaults((faults) => withoutFaults(faults, [sampleId]))
            // A factory sound that keeps time is shown as the kind its recipe names, whatever was read from this render.
            pendingLooks.current.set(sampleId, lookAsListed(sampleId, lookOf(sample)))
            if (asked || host.current.inUse(sampleId)) {
              // Somebody waits for it, or its strokes do: they are queued and it is shown now.
              host.current.onAudio()
              showLooks()
            } else if (lookTimer.current === null) {
              lookTimer.current = setTimeout(showLooks, LOOK_BATCH_MS)
            }
          },
        },
        {
          budgetBytes: predictedBudgetBytes(
            typeof navigator === 'undefined' ? undefined : (navigator as { deviceMemory?: number }).deviceMemory,
          ),
        },
      ),
  )

  useEffect(
    () => () => {
      if (lookTimer.current !== null) clearTimeout(lookTimer.current)
      rendersRef.current?.renders.warmer.dispose()
      runnerRef.current?.dispose()
      runnerRef.current = null
      rendersRef.current = null
    },
    [],
  )

  // Once audio runs: what earlier visits kept is shown at once, and every factory sound is made ready in the background.
  useEffect(() => {
    if (!started) return
    const renders = rendersOf()
    if (!renders) return
    let gone = false
    void renders.ready().then(() => {
      if (gone) return
      const known = new Map<number, SampleInfo>()
      for (const sample of FACTORY_SAMPLES) {
        const { factoryShift: shift, factoryTempo: tempo, tunings: piece } = host.current
        const look = renders.look(soundJob(sample.sound, shift, tempo, factoryTuning(sample.url, shift, soundTunedAs(piece, sample.id))))
        if (look) known.set(sample.id, lookAsListed(sample.id, look))
      }
      if (known.size > 0) {
        // What is loaded says more than what was kept: it is not overwritten.
        setSampleInfo((previous) => {
          const next = new Map(previous)
          for (const [sampleId, look] of known) if (!next.has(sampleId)) next.set(sampleId, look)
          return next
        })
      }
      for (const sample of FACTORY_SAMPLES) loader.preload(sample.id, sample.url, 'idle')
    })
    return () => {
      gone = true
      // The engine these renders were for is going and the page may stay (it was switched off): what was
      // still waiting to be prepared for it is dropped, or the workers would go on rendering every factory
      // sound for an engine that is not there. What a worker is on runs to its end and is kept. The next
      // engine gets renders of its own, at its own rate.
      if (rendersRef.current?.renders === renders) {
        renders.warmer.dispose()
        rendersRef.current = null
      }
      // What was loaded and waits to be shown is shown now: its wave is all the field has of it while there is no engine.
      showLooks()
      loader.engineGone()
    }
  }, [started, rendersOf, loader, setSampleInfo, showLooks])

  // The key of the piece moved: what was made ready for the old key is made ready again for the new.
  const shiftBefore = useRef(factoryShift)
  useEffect(() => {
    if (shiftBefore.current === factoryShift) return
    shiftBefore.current = factoryShift
    loader.keyMoved()
  }, [factoryShift, loader])

  // So did its tempo: the sounds that keep time are made ready again where it is now.
  const tempoBefore = useRef(factoryTempo)
  useEffect(() => {
    if (tempoBefore.current === factoryTempo) return
    tempoBefore.current = factoryTempo
    loader.tempoMoved()
  }, [factoryTempo, loader])

  // And so did a tuning, the piece's or a sound's own, or the root one other than Equal stands on: what was made
  // ready for the one before is made ready again in the one it has now. A change of root under Equal moves no render.
  const tunedBefore = useRef(tunings)
  useEffect(() => {
    if (rendersAlike(tunedBefore.current, tunings)) return
    tunedBefore.current = tunings
    loader.tuningMoved()
  }, [tunings, loader])

  const ensureSampleLoaded = useCallback(
    (sampleId: number, url: string) => loader.load(sampleId, url),
    [loader],
  )
  const preloadSample = useCallback(
    (sampleId: number, url: string, urgency: Exclude<Urgency, 'now'> = 'near') =>
      loader.preload(sampleId, url, urgency),
    [loader],
  )
  const retryFailed = useCallback(() => loader.retryFailed(), [loader])
  const audioKey = useCallback((sampleId: number) => loader.audioKey(sampleId), [loader])
  const isLoading = useCallback((sampleId: number) => loader.isLoading(sampleId), [loader])

  return { ensureSampleLoaded, preloadSample, renders: rendersOf, retryFailed, audioKey, isLoading }
}
