import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { ScoreDocument } from '@kieranklaassen/live-mix'

import type { OutputOptions } from '@/audio/audio-output'
import { LiveEngine, type LiveEngineDeviceOptions } from '@/audio/live-engine'

/**
 * Where the audio is on its way to sounding: `starting` while the engine is
 * built, `held` while the browser keeps the context suspended until the page
 * is used, `live` once it runs, `failed` when the engine could not be made,
 * `remote` while the page is switched off and has no engine or context of its own.
 */
export type AudioStatus = 'starting' | 'held' | 'live' | 'failed' | 'remote'

/**
 * A context opens suspended and runs a moment later where the browser allows
 * it; only one still suspended after this long is called held.
 */
export const HELD_AFTER_MS = 400

/**
 * What a browser counts as using the page: any of these lets a held context
 * run. A touch counts when the finger lifts, and Safari on a phone is only
 * sure to count it by `touchend` and the `click` that follows.
 */
export const WAKE_EVENTS = ['pointerdown', 'pointerup', 'touchend', 'click', 'keydown'] as const

/**
 * How long the next start waits for the context of the engine that was switched off to close. It closes in
 * well under a tenth of a second; one that never says so must not keep the sound from coming back.
 */
const CLOSE_WAIT_MS = 2000

/** Closes an engine and its context; resolves when that is done, or after `CLOSE_WAIT_MS`, and never rejects. */
function closed(engine: LiveEngine): Promise<void> {
  return new Promise((resolve) => {
    const timer = setTimeout(resolve, CLOSE_WAIT_MS)
    const done = () => {
      clearTimeout(timer)
      resolve()
    }
    engine.close().then(done, done)
  })
}

export interface AudioProgress {
  /** The engine exists. */
  built: boolean
  /** The context's state, or null while there is no context. */
  contextState: AudioContextState | null
  failed: boolean
  /** The context has been open for `HELD_AFTER_MS`. */
  waited: boolean
  /** The page is switched off: it is to have no engine, whatever is left of the last one. */
  off?: boolean
}

export function audioStatus({ built, contextState, failed, waited, off = false }: AudioProgress): AudioStatus {
  // Switched off, nothing is on its way to sounding and nothing failed: an engine still closing says nothing.
  if (off) return 'remote'
  if (failed) return 'failed'
  if (contextState === 'running') return built ? 'live' : 'starting'
  // Suspended, or interrupted by the system: a gesture is what it waits for.
  if (contextState !== null && (built || waited)) return 'held'
  return 'starting'
}

interface UseAudioStartOptions {
  engineRef: RefObject<LiveEngine | null>
  /** The arrangement the engine follows from its first moment. */
  document: ScoreDocument
  /** The same piece as its loop brace has it, which is what the engine plays (`played-piece.ts`); left out, the arrangement as it stands. */
  played?: ScoreDocument
  /** More devices for the engine, waited for before its context opens (the desktop app's plug-ins). */
  devices?: () => Promise<LiveEngineDeviceOptions>
  /** The device to play to and the buffer to ask it for, read as the context is about to open. */
  output?: () => Promise<OutputOptions>
  /** Called with each engine as it is built, before `started` turns true. */
  onEngine: (engine: LiveEngine) => void
  /**
   * The switch. On (the default), the engine is started as the page opens. Off, the engine is
   * disposed and its context closed, with the page left up, and the status is `remote`; on again,
   * a new engine is built on a new context.
   */
  on?: boolean
  /**
   * Called with the engine that is about to be closed because the switch went off, while it still
   * stands: what the page keeps of it (where the transport is) is taken over here. `started` was
   * false in the render before, so every effect that follows it has already let go.
   */
  onEngineGone?: (engine: LiveEngine) => void
}

/**
 * Starts the audio engine when the page opens, with no click. Where the
 * browser holds audio back the engine is built anyway, and the first press or
 * key anywhere on the page lets it sound.
 */
export function useAudioStart({
  engineRef,
  document,
  played,
  devices,
  output,
  onEngine,
  on = true,
  onEngineGone,
}: UseAudioStartOptions) {
  // The engine exists. `started` is this and the switch: off, it is false in the very render the
  // switch is seen in, one commit before the engine is taken down.
  const [built, setBuilt] = useState(false)
  const [contextState, setContextState] = useState<AudioContextState | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [waited, setWaited] = useState(false)
  const contextRef = useRef<AudioContext | null>(null)
  // One start at a time: an effect run twice, or Retry pressed twice, joins the one in flight.
  const startingRef = useRef(false)
  const mountedRef = useRef(false)
  const onEngineRef = useRef(onEngine)
  onEngineRef.current = onEngine
  const onEngineGoneRef = useRef(onEngineGone)
  onEngineGoneRef.current = onEngineGone
  // The switch as the last commit had it: a start that is under way reads it when it gets somewhere.
  const wantedRef = useRef(on)
  // The last engine's context closing: the next one opens after it, so the page never holds two.
  const closingRef = useRef<Promise<void>>(Promise.resolve())
  const devicesRef = useRef(devices)
  devicesRef.current = devices
  const outputRef = useRef(output)
  outputRef.current = output

  const start = useCallback(async () => {
    // Switched off, nothing starts it: not Retry, not an agent's start_audio.
    if (!wantedRef.current || engineRef.current || startingRef.current) return
    startingRef.current = true
    setError(null)
    setWaited(false)
    let context: AudioContext | null = null
    try {
      // The engine that was switched off is gone, context and all, before another is opened.
      await closingRef.current
      const [extra, where] = await Promise.all([devicesRef.current?.() ?? {}, outputRef.current?.()])
      // Switched off, or the page gone, while it waited: no context is opened for nothing.
      if (!mountedRef.current || !wantedRef.current) return
      const opened = LiveEngine.openContext(where)
      context = opened
      contextRef.current = opened
      setContextState(opened.state)
      opened.addEventListener('statechange', () => {
        if (contextRef.current === opened) setContextState(opened.state)
      })
      const engine = await LiveEngine.start(document, { ...extra, played }, opened)
      if (!mountedRef.current || !wantedRef.current) {
        // The page went away, or was switched off, while the engine was being built.
        contextRef.current = null
        if (mountedRef.current) setContextState(null)
        closingRef.current = closed(engine)
        return
      }
      engineRef.current = engine
      onEngineRef.current(engine)
      setBuilt(true)
    } catch (failure) {
      if (contextRef.current === context) {
        contextRef.current = null
        setContextState(null)
      }
      void context?.close().catch(() => {})
      setError(failure instanceof Error ? failure.message : String(failure))
    } finally {
      startingRef.current = false
    }
  }, [engineRef, document, played])

  useEffect(() => {
    mountedRef.current = true
    return () => {
      mountedRef.current = false
    }
  }, [])

  // The switch. On: the start the page has always made. Off: the engine goes, here and not in a
  // cleanup, because every cleanup of the commit has run by now: what followed `started` (the rig,
  // the meters, the transport's listener, the keep buffers) let go of an engine that still stood.
  useEffect(() => {
    wantedRef.current = on
    if (on) {
      void start()
      return
    }
    setError(null)
    setWaited(false)
    const engine = engineRef.current
    // None yet: a start that is under way closes what it built when it sees the switch.
    if (!engine) return
    onEngineGoneRef.current?.(engine)
    engineRef.current = null
    contextRef.current = null
    setContextState(null)
    setBuilt(false)
    closingRef.current = closed(engine)
  }, [on, start])

  const started = built && on

  const suspended = contextState !== null && contextState !== 'running'

  useEffect(() => {
    if (!suspended || waited) return
    const timer = setTimeout(() => setWaited(true), HELD_AFTER_MS)
    return () => clearTimeout(timer)
  }, [suspended, waited])

  // While the context is not running, every press and key asks it to: the
  // browser grants that from inside a gesture and not before.
  useEffect(() => {
    if (!suspended) return
    const wake = () => {
      const context = contextRef.current
      if (!context || context.state === 'running' || context.state === 'closed') return
      void context.resume().catch(() => {})
    }
    for (const type of WAKE_EVENTS) window.addEventListener(type, wake, true)
    // A phone suspends the context when the page goes to the back, or a call comes in; coming back asks again at once.
    const page = window.document
    const back = () => {
      if (page.visibilityState === 'visible') wake()
    }
    page.addEventListener('visibilitychange', back)
    return () => {
      for (const type of WAKE_EVENTS) window.removeEventListener(type, wake, true)
      page.removeEventListener('visibilitychange', back)
    }
  }, [suspended])

  const status = audioStatus({ built: started, contextState, failed: error !== null, waited, off: !on })

  return { started, status, error, retry: start }
}
