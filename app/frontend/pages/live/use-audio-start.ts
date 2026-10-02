import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { ScoreDocument } from '@kieranklaassen/live-mix'

import type { OutputOptions } from '@/audio/audio-output'
import { LiveEngine, type LiveEngineDeviceOptions } from '@/audio/live-engine'

/**
 * Where the audio is on its way to sounding: `starting` while the engine is
 * built, `held` while the browser keeps the context suspended until the page
 * is used, `live` once it runs, `failed` when the engine could not be made.
 */
export type AudioStatus = 'starting' | 'held' | 'live' | 'failed'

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

export interface AudioProgress {
  /** The engine exists. */
  built: boolean
  /** The context's state, or null while there is no context. */
  contextState: AudioContextState | null
  failed: boolean
  /** The context has been open for `HELD_AFTER_MS`. */
  waited: boolean
}

export function audioStatus({ built, contextState, failed, waited }: AudioProgress): AudioStatus {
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
  /** More devices for the engine, waited for before its context opens (the desktop app's plug-ins). */
  devices?: () => Promise<LiveEngineDeviceOptions>
  /** The device to play to and the buffer to ask it for, read as the context is about to open. */
  output?: () => Promise<OutputOptions>
  /** Called once with the engine, before `started` turns true. */
  onEngine: (engine: LiveEngine) => void
}

/**
 * Starts the audio engine when the page opens, with no click. Where the
 * browser holds audio back the engine is built anyway, and the first press or
 * key anywhere on the page lets it sound.
 */
export function useAudioStart({ engineRef, document, devices, output, onEngine }: UseAudioStartOptions) {
  const [started, setStarted] = useState(false)
  const [contextState, setContextState] = useState<AudioContextState | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [waited, setWaited] = useState(false)
  const contextRef = useRef<AudioContext | null>(null)
  // One start at a time: an effect run twice, or Retry pressed twice, joins the one in flight.
  const startingRef = useRef(false)
  const mountedRef = useRef(false)
  const onEngineRef = useRef(onEngine)
  onEngineRef.current = onEngine
  const devicesRef = useRef(devices)
  devicesRef.current = devices
  const outputRef = useRef(output)
  outputRef.current = output

  const start = useCallback(async () => {
    if (engineRef.current || startingRef.current) return
    startingRef.current = true
    setError(null)
    setWaited(false)
    let context: AudioContext | null = null
    try {
      const [extra, where] = await Promise.all([devicesRef.current?.() ?? {}, outputRef.current?.()])
      const opened = LiveEngine.openContext(where)
      context = opened
      contextRef.current = opened
      setContextState(opened.state)
      opened.addEventListener('statechange', () => {
        if (contextRef.current === opened) setContextState(opened.state)
      })
      const engine = await LiveEngine.start(document, extra, opened)
      if (!mountedRef.current) {
        // The page went away while the engine was being built.
        contextRef.current = null
        void engine.close()
        return
      }
      engineRef.current = engine
      onEngineRef.current(engine)
      setStarted(true)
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
  }, [engineRef, document])

  useEffect(() => {
    mountedRef.current = true
    void start()
    return () => {
      mountedRef.current = false
    }
  }, [start])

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

  const status = audioStatus({ built: started, contextState, failed: error !== null, waited })

  return { started, status, error, retry: start }
}
