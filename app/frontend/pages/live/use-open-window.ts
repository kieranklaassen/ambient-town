import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { LiveEngine } from '@/audio/live-engine'
import type { TakeRecorder } from '@/audio/take-recorder'
import {
  WINDOW_MOMENTS_MAX,
  WINDOW_STAND_OUT_DEFAULT_DB,
  WindowListener,
  clampStandOut,
  joinMoments,
  type WindowMoment,
} from '@/audio/window-listen'
import type { Keep, KeepOutcome } from './use-keep'

// The open window: a switch beside Keep that leaves the live input listening
// for as long as it is on, and keeps only what stood out from the room's
// steady level, as short moments with the time each happened.
//
//   live input ──→ the window's ear ──→ WindowListener ──→ moments
//
// The ear is a tap: nothing of it is heard, and nothing leaves the computer.
// What the ear hands over is let go as soon as the listener has had it, so
// what is held is the moments and no more (`audio/window-listen.ts` has the
// caps). A moment becomes a take through Keep; the piece carries nothing.

/** One moment as the panel and the agent name it. */
export interface WindowMomentRow {
  id: number
  /** When it happened, by the clock on this computer, in milliseconds since 1970. */
  atMs: number
  durationSec: number
  byDb: number
}

export const WINDOW_KEY = 'ambient-live.window'
/** Frames in a chunk of the window's ear. */
export const WINDOW_CHUNK_FRAMES = 4096

export function readStandOut(storage: Pick<Storage, 'getItem'> | null): number {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(WINDOW_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return WINDOW_STAND_OUT_DEFAULT_DB
    return clampStandOut((stored as { standOut?: unknown }).standOut)
  } catch {
    return WINDOW_STAND_OUT_DEFAULT_DB
  }
}

/** A time by the clock as the screen writes it: 14:03:22. */
export function clockTime(ms: number): string {
  const date = new Date(ms)
  return [date.getHours(), date.getMinutes(), date.getSeconds()].map((part) => String(part).padStart(2, '0')).join(':')
}

interface UseOpenWindowOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** Makes sure there is a live input to listen to; false when there is none to be had. */
  ensureInput: () => Promise<boolean>
  /** What to say when there is none. */
  inputRefusal: (needs: string, again: string) => string
  keep: Pick<Keep, 'keep'>
  /** Opens a take in Grains. */
  toGrains: (soundId: number, name: string) => void
  /** The time now, in milliseconds since 1970: a test's own clock. */
  now?: () => number
}

export const WINDOW_NO_MOMENT = 'That moment is no longer held.'
export const WINDOW_NO_MOMENTS = 'Nothing has stood out yet: leave the window open a while.'
const NO_AUDIO = 'Audio has not started yet: click anywhere on the page once, then try again.'

export function useOpenWindow(options: UseOpenWindowOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, storage } = options
  const [standOut, setStandOutState] = useState(() => readStandOut(storage))
  const standOutRef = useRef(standOut)
  const [listening, setListeningState] = useState(false)
  const listeningRef = useRef(false)
  const [sinceMs, setSinceMs] = useState<number | null>(null)
  const [moments, setMoments] = useState<readonly WindowMomentRow[]>([])
  const [hearing, setHearingState] = useState<number | null>(null)
  const hearingRef = useRef<number | null>(null)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // The listening as it runs: its ear, its listener, and when it began by the clock.
  const run = useRef<{ engine: LiveEngine; ear: TakeRecorder; leave: () => void; listener: WindowListener; sinceMs: number } | null>(null)
  // What stood out: all that is held, and of it what an earlier listening left.
  const held = useRef<{ moment: WindowMoment; atMs: number }[]>([])
  const finished = useRef<{ moment: WindowMoment; atMs: number }[]>([])
  const nextId = useRef(1)

  const show = useCallback(() => {
    setMoments(held.current.map(({ moment, atMs }) => ({ id: moment.id, atMs, durationSec: moment.durationSec, byDb: moment.byDb })))
  }, [])

  /** What is held, from the listenings before and the one that runs: never more than may be held, the least outstanding going first. */
  const gather = useCallback(
    (always = false) => {
      const now = run.current
      if (!always && (!now || !now.listener.takeChanged())) return
      const rate = now?.listener.sampleRate ?? 1
      const current = now ? now.listener.moments.map((moment) => ({ moment, atMs: now.sinceMs + (moment.fromFrame / rate) * 1000 })) : []
      let all = [...finished.current, ...current]
      while (all.length > WINDOW_MOMENTS_MAX) {
        const least = all.reduce((low, one) => (one.moment.byDb < low.moment.byDb ? one : low))
        all = all.filter((one) => one !== least)
        finished.current = finished.current.filter((one) => one !== least)
        now?.listener.drop(least.moment.id)
      }
      held.current = all
      for (const { moment } of all) nextId.current = Math.max(nextId.current, moment.id + 1)
      show()
    },
    [show],
  )

  const stopHearing = useCallback(() => {
    if (hearingRef.current === null) return
    engineRef.current?.stopPreview()
    hearingRef.current = null
    setHearingState(null)
  }, [engineRef])

  /** Stops listening: the ear hears nothing, and what stood out so far stays. */
  const shut = useCallback(() => {
    const now = run.current
    if (now) {
      now.listener.end()
      gather(true)
      // What this listening heard is held on past it.
      finished.current = held.current
      now.leave()
      now.engine.setModeSource('window', null)
      void now.ear.stop().catch(() => {})
      now.ear.release(Number.MAX_SAFE_INTEGER)
    }
    run.current = null
    listeningRef.current = false
    setListeningState(false)
    setSinceMs(null)
  }, [gather])

  /**
   * Opens the window: the live input is listened to from here on. It opens
   * the live input if it is off, which is the person's own press; `mayOpen`
   * false (an agent) listens only to an input that is already on.
   * Answers whether it is listening.
   */
  const setListening = useCallback(
    async (on: boolean, mayOpen = true): Promise<boolean> => {
      setNote(null)
      if (!on) {
        shut()
        return false
      }
      if (listeningRef.current) return true
      const engine = engineRef.current
      if (!engine) {
        setNote(NO_AUDIO)
        return false
      }
      setBusy(true)
      try {
        if (mayOpen) {
          let open = false
          try {
            open = await optionsRef.current.ensureInput()
          } catch (failure) {
            setNote(failure instanceof Error ? failure.message : String(failure))
            return false
          }
          if (!open) {
            setNote(optionsRef.current.inputRefusal('The open window listens to the live input.', 'open the window again'))
            return false
          }
        }
        const ear = await engine.modeEar('window', { chunkFrames: WINDOW_CHUNK_FRAMES })
        if (engineRef.current !== engine) return false
        if (listeningRef.current) return true
        // An id is never given twice, whichever listening it came from.
        const listener = new WindowListener(ear.sampleRate, standOutRef.current, nextId.current)
        const since = (optionsRef.current.now ?? Date.now)()
        const leave = ear.onChunk((chunk) => {
          listener.push(chunk.channels)
          // What the ear handed over is the listener's now: the ear holds nothing of it.
          ear.release(ear.endFrame)
          gather()
        })
        run.current = { engine, ear, leave, listener, sinceMs: since }
        engine.setModeSource('window', 'input')
        ear.start()
        listeningRef.current = true
        setListeningState(true)
        setSinceMs(since)
        return true
      } catch (failure) {
        setNote(failure instanceof Error ? failure.message : String(failure))
        return false
      } finally {
        setBusy(false)
      }
    },
    [engineRef, gather, shut],
  )

  const setStandOut = useCallback(
    (db: number) => {
      const next = clampStandOut(db)
      standOutRef.current = next
      setStandOutState(next)
      run.current?.listener.setStandOut(next)
      try {
        storage?.setItem(WINDOW_KEY, JSON.stringify({ standOut: next }))
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [storage],
  )

  /** Hears a moment, into the master beside the piece; the same one again, or null, stops it. */
  const hear = useCallback(
    (id: number | null): boolean => {
      const was = hearingRef.current
      stopHearing()
      if (id === null || id === was) return true
      const engine = engineRef.current
      const found = held.current.find((one) => one.moment.id === id)
      if (!engine || !found) {
        setNote(engine ? WINDOW_NO_MOMENT : NO_AUDIO)
        return false
      }
      setNote(null)
      hearingRef.current = id
      setHearingState(id)
      engine.playPreview(found.moment.audio, () => {
        if (hearingRef.current !== id) return
        hearingRef.current = null
        setHearingState(null)
      })
      return true
    },
    [engineRef, stopHearing],
  )

  /** Lets a moment go. */
  const drop = useCallback(
    (id: number): boolean => {
      const before = held.current.length
      if (hearingRef.current === id) stopHearing()
      held.current = held.current.filter((one) => one.moment.id !== id)
      finished.current = finished.current.filter((one) => one.moment.id !== id)
      run.current?.listener.drop(id)
      show()
      return held.current.length !== before
    },
    [show, stopHearing],
  )

  /** Lets every moment go. */
  const clear = useCallback(() => {
    stopHearing()
    held.current = []
    finished.current = []
    run.current?.listener.clear()
    show()
  }, [show, stopHearing])

  /** Keeps one moment as a take of its own, under Takes; it leaves the list. */
  const keepMoment = useCallback(
    async (id: number): Promise<KeepOutcome> => {
      const found = held.current.find((one) => one.moment.id === id)
      if (!found) {
        setNote(WINDOW_NO_MOMENT)
        return { kept: false, reason: WINDOW_NO_MOMENT }
      }
      setNote(null)
      stopHearing()
      const { moment } = found
      const outcome = await optionsRef.current.keep.keep(undefined, undefined, {
        bring: async () => [{ audio: moment.audio, durationSec: moment.durationSec, layers: [], notes: [], label: 'Moment', lay: false }],
        nothing: () => WINDOW_NO_MOMENT,
      })
      if (outcome.kept) drop(id)
      else setNote(outcome.reason)
      return outcome
    },
    [drop, stopHearing],
  )

  /** Hands every moment to Grains: they are joined into one take, oldest first, which Grains opens. The list stays. */
  const allToGrains = useCallback(async (): Promise<KeepOutcome> => {
    const joined = joinMoments(held.current.map((one) => one.moment))
    if (!joined) {
      setNote(WINDOW_NO_MOMENTS)
      return { kept: false, reason: WINDOW_NO_MOMENTS }
    }
    setNote(null)
    stopHearing()
    const outcome = await optionsRef.current.keep.keep(undefined, undefined, {
      bring: async () => [{ audio: joined, durationSec: joined.channels[0]!.length / joined.sampleRate, layers: [], notes: [], label: 'Moments', lay: false }],
      nothing: () => WINDOW_NO_MOMENTS,
    })
    if (outcome.kept && outcome.takes[0]) optionsRef.current.toGrains(outcome.takes[0].soundId, outcome.takes[0].name)
    else if (!outcome.kept) setNote(outcome.reason)
    return outcome
  }, [stopHearing])

  // The engine went away: its ear went with it. What stood out stays.
  useEffect(() => {
    if (started) return
    run.current = null
    listeningRef.current = false
    setListeningState(false)
    setSinceMs(null)
  }, [started])

  useEffect(() => shut, [shut])

  /** How long it has listened, in seconds: read as it is asked for. */
  const heardSec = useCallback(() => run.current?.listener.heardSec ?? 0, [])

  return {
    listening,
    sinceMs,
    moments,
    standOut,
    hearing,
    busy,
    note,
    clearNote: useCallback(() => setNote(null), []),
    setListening,
    setStandOut,
    hear,
    drop,
    clear,
    keepMoment,
    allToGrains,
    heardSec,
  }
}

export type OpenWindow = ReturnType<typeof useOpenWindow>
