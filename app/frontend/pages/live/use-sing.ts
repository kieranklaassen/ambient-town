import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { LiveEngine } from '@/audio/live-engine'
import { NOTE_NAMES, type ScaleLock } from '@/audio/play-tools'
import { chopPhrase, type HitBand } from '@/audio/sing-hits'
import { SING_MODES, SingListener, type SingMode } from '@/audio/sing-listener'
import { sungNote } from '@/audio/sing-notes'
import type { TakeRecorder } from '@/audio/take-recorder'
import { BEAT_SEC, LOOP_LENGTH_SEC } from '@/audio/tempo'
import { KEEP_SOURCE_LABELS, keepChannels, type Keep, type KeepChannel, type KeepOutcome } from './use-keep'

// Sing it in: hum, sing or whistle into the live input and it becomes notes
// that play the instrument under the keys; or, switched to Hits, make mouth
// sounds and they become chopped percussion made of the voice itself.
//
//   live input ──→ a capture of its own ──→ SingListener ──→ Voice: notes on
//                                                │            the instrument
//                                                └→ what was heard, for the
//                                                   panel to draw each frame
//
// Nothing is kept here. What the sung notes play runs into Keep's buffer like
// any other playing, and the voice itself is in Keep's buffer for the live
// input: Keep in the panel keeps what Sing made, through `use-keep.ts`.
// Sing asks for the live input when it is switched on, as Record does; Keep
// never does.

export { SING_MODES, type SingMode }

/** What Sing is set to: kept in the browser, not in the piece. Whether it is on is not kept: it asks for the input. */
export interface SingSettings {
  /** Voice: sung notes play the instrument. Hits: mouth sounds become slices of the voice. */
  mode: SingMode
  /** Voice: notes are snapped to the piece's key. Hits: slices are moved onto the grid. */
  snap: boolean
  /** Voice: Keep keeps the voice itself too, as a take beside the notes. */
  voice: boolean
}

export const DEFAULT_SING: SingSettings = { mode: 'voice', snap: true, voice: false }

export const SING_KEY = 'ambient-live.sing'

/** How many steps of the grid a beat has for a hit: a quarter of a beat each. */
export const SING_GRID_PER_BEAT = 4

/** The step a hit is moved to with the snap on, in seconds, at the tempo as it is now. */
export function singGridSec(): number {
  return BEAT_SEC / SING_GRID_PER_BEAT
}

export function readSing(storage: Pick<Storage, 'getItem'> | null): SingSettings {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(SING_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return DEFAULT_SING
    const { mode, snap, voice } = stored as Partial<Record<keyof SingSettings, unknown>>
    return {
      mode: (SING_MODES as readonly unknown[]).includes(mode) ? (mode as SingMode) : DEFAULT_SING.mode,
      snap: typeof snap === 'boolean' ? snap : DEFAULT_SING.snap,
      voice: typeof voice === 'boolean' ? voice : DEFAULT_SING.voice,
    }
  } catch {
    return DEFAULT_SING
  }
}

/** The channel of Keep that holds what a mode makes. */
export function singChannel(mode: SingMode): KeepChannel {
  return mode === 'voice' ? 'keys' : 'input'
}

/** A note by name: "E♭3". Middle C is C4. */
export function noteName(pitch: number): string {
  return `${NOTE_NAMES[((pitch % 12) + 12) % 12]}${Math.floor(pitch / 12) - 1}`
}

/** What Sing has heard lately, as the agent is told of it. */
export interface SingHeard {
  /** The notes sung, oldest first: how long ago each began, and how long it lasted (null while it sounds). */
  notes: readonly { pitch: number; name: string; agoSec: number; durationSec: number | null }[]
  /** The hits heard, oldest first. */
  hits: readonly { band: HitBand; agoSec: number }[]
}

/** What the panel draws from, read once a frame: the listener's own lists, and where the audio clock is. */
export interface SingView {
  read(): {
    listener: SingListener
    /** The frame of the audio clock now. */
    nowFrame: number
    sampleRate: number
  } | null
}

interface UseSingOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** The piece's key: what Voice snaps to. */
  scale: ScaleLock
  /** The live input is on. */
  inputOn: boolean
  /** Opens the live input if it is off; false when there is none to be had. */
  ensureInput: () => Promise<boolean>
  /** What to say when there is none: why, and what to do about it. */
  inputRefusal: () => string
  /** How far the live input's capture is behind what was played into it. */
  inputLatencySec: () => number
  /** A sung note plays the instrument, and lets go of it. */
  noteOn: (note: number) => void
  noteOff: (note: number) => void
  keep: Pick<Keep, 'keep' | 'source' | 'setSource'>
}

/** How Keep's source has to stand for a mode's channel to be held. */
function hears(source: Keep['source'], mode: SingMode): boolean {
  return keepChannels(source).includes(singChannel(mode))
}

export function useSing(options: UseSingOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, storage, inputOn } = options
  const [settings, setSettings] = useState<SingSettings>(() => readSing(storage))
  const settingsRef = useRef(settings)
  const [on, setOnState] = useState(false)
  const onRef = useRef(false)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // The listener and the capture it hears, for the engine that made them.
  const hearing = useRef<{ engine: LiveEngine; listener: SingListener; recorder: TakeRecorder; leave: () => void } | null>(null)
  const listenerRef = useRef<{ engine: LiveEngine; listener: SingListener } | null>(null)
  // When a sung note last struck the instrument, on the page's clock.
  const sungAt = useRef(-Infinity)

  const store = useCallback(
    (next: SingSettings) => {
      settingsRef.current = next
      setSettings(next)
      try {
        storage?.setItem(SING_KEY, JSON.stringify(next))
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [storage],
  )

  /** The listener of an engine, made on first use and kept while that engine is. */
  const listenerOf = useCallback((engine: LiveEngine): SingListener => {
    if (listenerRef.current?.engine === engine) return listenerRef.current.listener
    const listener = new SingListener({
      sampleRate: engine.context.sampleRate,
      snap: (midi) => sungNote(midi, settingsRef.current.snap ? optionsRef.current.scale : null),
      onNoteOn: (sung) => {
        sungAt.current = performance.now()
        optionsRef.current.noteOn(sung.pitch)
      },
      onNoteOff: (sung) => optionsRef.current.noteOff(sung.pitch),
      nowFrame: () => engine.context.currentTime * engine.context.sampleRate,
    })
    listener.setMode(settingsRef.current.mode)
    listenerRef.current = { engine, listener }
    return listener
  }, [])

  /** Stops listening: the note that sounds is let go, and what was heard stays drawn until it has run out. */
  const stop = useCallback(() => {
    const now = hearing.current
    hearing.current = null
    if (now) {
      now.leave()
      void now.recorder.stop().catch(() => {
        // An engine that has gone answers nothing: there is nothing left to stop.
      })
      now.listener.silence()
    }
    onRef.current = false
    setOnState(false)
  }, [])

  /** Points Keep at everything played when it does not hear what this mode makes. */
  const heardByKeep = useCallback((mode: SingMode) => {
    const { keep } = optionsRef.current
    if (!hears(keep.source, mode)) keep.setSource('played')
  }, [])

  /**
   * Sing on or off. On asks for the live input, as Record does, and says why
   * when there is none. Answers whether it is on.
   */
  const setOn = useCallback(
    async (next: boolean): Promise<boolean> => {
      setNote(null)
      if (!next) {
        stop()
        return false
      }
      if (onRef.current) return true
      const engine = engineRef.current
      if (!engine) {
        setNote('Audio has not started yet: click anywhere on the page once, then switch Sing on again.')
        return false
      }
      setBusy(true)
      try {
        let open = false
        try {
          open = await optionsRef.current.ensureInput()
        } catch (failure) {
          setNote(failure instanceof Error ? failure.message : String(failure))
          return false
        }
        if (!open) {
          setNote(optionsRef.current.inputRefusal())
          return false
        }
        const recorder = await engine.singRecorder()
        // The engine went away while the capture loaded, or Sing was switched on twice.
        if (engineRef.current !== engine) return false
        if (onRef.current) return true
        const listener = listenerOf(engine)
        const leave = recorder.onChunk((chunk) => {
          listener.heard(chunk)
          // Nothing is cut out of this capture: what has been heard is let go.
          recorder.release(chunk.startFrame + (chunk.channels[0]?.length ?? 0))
        })
        recorder.start()
        hearing.current = { engine, listener, recorder, leave }
        heardByKeep(settingsRef.current.mode)
        onRef.current = true
        setOnState(true)
        return true
      } catch (failure) {
        setNote(failure instanceof Error ? failure.message : String(failure))
        return false
      } finally {
        setBusy(false)
      }
    },
    [engineRef, heardByKeep, listenerOf, stop],
  )

  const setMode = useCallback(
    (mode: SingMode) => {
      if (mode === settingsRef.current.mode) return
      store({ ...settingsRef.current, mode })
      listenerRef.current?.listener.setMode(mode)
      if (onRef.current) heardByKeep(mode)
    },
    [heardByKeep, store],
  )
  const setSnap = useCallback((snap: boolean) => store({ ...settingsRef.current, snap }), [store])
  const setVoice = useCallback((voice: boolean) => store({ ...settingsRef.current, voice }), [store])

  // The engine went away: what listened to it is gone with it.
  useEffect(() => {
    if (started) return
    stop()
    listenerRef.current = null
  }, [started, stop])

  // The input was switched off under it: there is nothing to listen to, and Sing does not open it again by itself.
  const inputWasOn = useRef(inputOn)
  useEffect(() => {
    if (inputWasOn.current && !inputOn && onRef.current) stop()
    inputWasOn.current = inputOn
  }, [inputOn, stop])

  useEffect(() => stop, [stop])

  /**
   * Keeps what was sung. Voice: the notes as the instrument played them, each
   * section a take, and with `voice` on the voice itself beside it. Hits: each
   * section of the input chopped to its hits, a take of slices.
   */
  const keepSung = useCallback(async (): Promise<KeepOutcome> => {
    const { keep } = optionsRef.current
    const { mode, snap, voice } = settingsRef.current
    if (!hears(keep.source, mode)) {
      const was = KEEP_SOURCE_LABELS[keep.source]
      keep.setSource('played')
      const reason = `Keep was listening to ${was}, which holds nothing that is sung. It listens to Played now: sing it again, then Keep.`
      setNote(reason)
      return { kept: false, reason }
    }
    setNote(null)
    if (mode === 'voice') {
      return keep.keep(undefined, undefined, {
        only: voice ? ['keys', 'input'] : ['keys'],
        nothing: (window) => `Nothing was sung into notes in the last ${window} seconds.`,
      })
    }
    const gridSec = snap ? singGridSec() : null
    return keep.keep(undefined, undefined, {
      only: ['input'],
      shape: (phrase, from) => (from === 'input' ? (chopPhrase(phrase, gridSec)?.phrase ?? null) : phrase),
      label: () => 'Hits',
      nothing: (window) => `No hits were heard in the last ${window} seconds.`,
    })
  }, [])

  /**
   * How much earlier than it sounded a section of a channel lands: the notes
   * a sung line played were struck once its pitch had settled and the capture
   * had come in, and the line itself was sung that much before.
   */
  const earlierSec = useCallback((from: KeepChannel): number => {
    if (from !== 'keys') return 0
    const listener = listenerRef.current?.listener
    if (!listener) return 0
    // Only while something sung can still be in the buffer.
    if (performance.now() - sungAt.current > LOOP_LENGTH_SEC * 1000) return 0
    return listener.lagSec + Math.max(0, optionsRef.current.inputLatencySec())
  }, [])

  const view: SingView = useMemo(
    () => ({
      read() {
        const held = listenerRef.current
        if (!held) return null
        const { context } = held.engine
        return { listener: held.listener, nowFrame: context.currentTime * context.sampleRate, sampleRate: context.sampleRate }
      },
    }),
    [],
  )

  /** What was heard lately, for the agent. */
  const heard = useCallback((): SingHeard => {
    const now = view.read()
    if (!now) return { notes: [], hits: [] }
    const { listener, nowFrame, sampleRate } = now
    const ago = (frame: number) => Math.max(0, (nowFrame - frame) / sampleRate)
    return {
      notes: listener.notes.map((sung) => ({
        pitch: sung.pitch,
        name: noteName(sung.pitch),
        agoSec: ago(sung.fromFrame),
        durationSec: sung.toFrame === null ? null : (sung.toFrame - sung.fromFrame) / sampleRate,
      })),
      hits: listener.hits.map((hit) => ({ band: hit.band, agoSec: ago(hit.frame) })),
    }
  }, [view])

  return {
    on,
    busy,
    ...settings,
    note,
    clearNote: useCallback(() => setNote(null), []),
    setOn,
    setMode,
    setSnap,
    setVoice,
    keepSung,
    earlierSec,
    view,
    heard,
  }
}

export type Sing = ReturnType<typeof useSing>
