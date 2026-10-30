import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { LiveEngine } from '@/audio/live-engine'
import { VOICE_SCOPE_BINS, voicePhraseKept, type RecordVoice } from '@/audio/record-voice'
import type { Keep, KeepOutcome } from './use-keep'

// Freeze a moment: while the keys or the live input sound, a hold catches the
// sound of that instant and keeps it sounding, still, for as long as it is
// held, or with Latch on until it is pressed again.
//
//   the keys, as heard ─┐
//   the live input ─────┴→ Sustain (Latch) ──→ master
//                                    └→ a capture of its own ──→ Keep
//
// It stands on the engine's Sustain device (`sustainer`), set to Latch and to
// the held sound alone: Hold on catches the moment, Hold off lets it go.
// Sustain was built for exactly this ("catches the sound of that moment");
// the spectral blur's freeze drifts and smears on purpose, and the grain
// cloud's freeze replays the last eight seconds, which is a stretch of time
// and not an instant.
//
// The device is the engine's own, outside the arrangement: nothing of it is
// in the piece. Keep makes the last moment held a take with its stroke where
// the hold began.

/** What Sustain is set to for a frozen moment. */
export const FREEZE_PARAMS: Readonly<Record<string, number>> = {
  // Latch: nothing is caught until Hold is switched on.
  mode: 2,
  hold: 0,
  sensitivity: 0.5,
  // Under the sound it was caught from almost at once, and gone soon after it is let go.
  attack: 0.03,
  decay: 1.2,
  glide: 0.05,
  // Nearly still: a little movement keeps it from sounding like a stuck machine.
  motion: 0.1,
  ensemble: 0,
  tone: 0,
  lowCut: 20,
  // The held sound alone: what it listens to is heard where it already is.
  mix: 1,
}

/** How long Hold stays off between two moments, so the device sees the second as a new one. */
export const FREEZE_AGAIN_MS = 60

/**
 * How long Sustain has to have listened before it can catch a moment whole.
 * It catches from the last frame it heard and one half a hop earlier: 96 to
 * 105 ms of sound at the usual rates. A voice made by this very press, or
 * given a source it did not have, has heard less than that when Hold comes,
 * and the moment it catches is a sliver of the sound: near silent, at no
 * pitch, while the pad says Holding. So a hold waits until this much has
 * been heard: the first hold of a visit does, and the first after the live
 * input is switched on, and no other.
 */
export const FREEZE_LISTEN_SEC = 0.15
/** How often it looks again while it waits, at most: the audio clock can run behind the wall's. */
export const FREEZE_LISTEN_LOOKS = 8

/** What Freeze is set to: kept in the browser, not in the piece. */
export interface FreezeSettings {
  /** A press holds until the next press, in place of until it is let go. */
  latch: boolean
}

export const DEFAULT_FREEZE: FreezeSettings = { latch: false }
export const FREEZE_KEY = 'ambient-live.freeze'

export function readFreeze(storage: Pick<Storage, 'getItem'> | null): FreezeSettings {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(FREEZE_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return DEFAULT_FREEZE
    const { latch } = stored as Partial<Record<keyof FreezeSettings, unknown>>
    return { latch: typeof latch === 'boolean' ? latch : DEFAULT_FREEZE.latch }
  } catch {
    return DEFAULT_FREEZE
  }
}

/** What the panel draws from, read once a frame: how loud each band of the held sound is. */
export interface FreezeView {
  /** Fills `into` (`VOICE_SCOPE_BINS` long) and answers true; false when there is no voice yet. */
  read(into: Uint8Array<ArrayBuffer>): boolean
}

export { VOICE_SCOPE_BINS as FREEZE_BINS }

interface UseFreezeOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  keep: Pick<Keep, 'keep'>
}

export const FREEZE_NOTHING = 'Nothing has been frozen: hold Freeze while the keys or the input sound, then Keep.'

export function useFreeze(options: UseFreezeOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, storage } = options
  const [settings, setSettings] = useState<FreezeSettings>(() => readFreeze(storage))
  const settingsRef = useRef(settings)
  const [held, setHeldState] = useState(false)
  const heldRef = useRef(false)
  // The newest wish of the hand: a press that is let go while the voice loads holds nothing.
  const wanted = useRef(false)
  const [note, setNote] = useState<string | null>(null)
  const voiceRef = useRef<{ engine: LiveEngine; voice: RecordVoice } | null>(null)
  // Where the playhead was as the moment in hand was caught.
  const place = useRef<{ positionSec: number; loopSec: number | null } | null>(null)

  const voiceOf = useCallback(async (engine: LiveEngine): Promise<RecordVoice | null> => {
    if (voiceRef.current?.engine === engine) return voiceRef.current.voice
    const voice = await engine.recordVoice('freeze', FREEZE_PARAMS)
    if (engineRef.current !== engine) return null
    voiceRef.current = { engine, voice }
    return voice
  }, [engineRef])

  const letGo = useCallback(() => {
    wanted.current = false
    const now = voiceRef.current
    if (now && heldRef.current) {
      now.voice.device.setParam('hold', 0)
      now.voice.capture.rest()
    }
    heldRef.current = false
    setHeldState(false)
  }, [])

  /**
   * Holds the sound of this moment, or lets it go. Answers whether a moment
   * is held. A hold begun while one is held catches the moment anew.
   */
  const hold = useCallback(
    async (on: boolean): Promise<boolean> => {
      setNote(null)
      if (!on) {
        letGo()
        return false
      }
      const engine = engineRef.current
      if (!engine) {
        setNote('Audio has not started yet: click anywhere on the page once, then hold Freeze again.')
        return false
      }
      wanted.current = true
      let voice: RecordVoice | null
      try {
        voice = await voiceOf(engine)
      } catch (failure) {
        setNote(failure instanceof Error ? failure.message : String(failure))
        return false
      }
      // Let go, or the engine went, while it loaded.
      if (!voice || !wanted.current) return false
      voice.feed(engine.freezeSources())
      // A voice that has only just begun to listen has no whole moment to catch yet: it hears first.
      for (let looks = 0; looks < FREEZE_LISTEN_LOOKS && voice.heardSec < FREEZE_LISTEN_SEC; looks += 1) {
        const short = FREEZE_LISTEN_SEC - voice.heardSec
        await new Promise((done) => setTimeout(done, Math.max(10, short * 1000)))
        if (!wanted.current || engineRef.current !== engine) return false
      }
      // Off and on again: a moment that is held gives way to this one, once the device has seen it let go.
      if (heldRef.current) {
        voice.device.setParam('hold', 0)
        await new Promise((done) => setTimeout(done, FREEZE_AGAIN_MS))
        if (!wanted.current || engineRef.current !== engine) return false
      }
      voice.capture.drive(true)
      place.current = engine.placeAt(engine.context.currentTime)
      voice.device.setParam('hold', 1)
      heldRef.current = true
      setHeldState(true)
      return true
    },
    [engineRef, letGo, voiceOf],
  )

  const setLatch = useCallback(
    (latch: boolean) => {
      const next = { ...settingsRef.current, latch }
      settingsRef.current = next
      setSettings(next)
      // With the latch off nothing is held that no hand holds.
      if (!latch) letGo()
      try {
        storage?.setItem(FREEZE_KEY, JSON.stringify(next))
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [letGo, storage],
  )

  /** The cell was pressed, or let go: with the latch a press holds and the next lets go; without, it holds while down. */
  const press = useCallback(
    (down: boolean) => {
      if (settingsRef.current.latch) {
        if (down) void hold(!heldRef.current)
        return
      }
      void hold(down)
    },
    [hold],
  )

  /**
   * Keeps the last moment held: it is let go first, its sound is waited for
   * while it dies away, and it lands as a take with its stroke where the
   * hold began.
   */
  const keepFrozen = useCallback(async (): Promise<KeepOutcome> => {
    const now = voiceRef.current
    const refuse = (reason: string): KeepOutcome => {
      setNote(reason)
      return { kept: false, reason }
    }
    if (!now || !now.voice.capture.holding) return refuse(FREEZE_NOTHING)
    setNote(null)
    letGo()
    const at = place.current
    const outcome = await optionsRef.current.keep.keep(undefined, undefined, {
      bring: async () => {
        const phrase = await now.voice.capture.cut()
        return phrase && at ? [voicePhraseKept(phrase, at.positionSec, at.loopSec)] : []
      },
      label: () => 'Freeze',
      nothing: () => FREEZE_NOTHING,
    })
    if (!outcome.kept) setNote(outcome.reason)
    return outcome
  }, [letGo])

  // The engine went away: its voice went with it.
  useEffect(() => {
    if (started) return
    voiceRef.current = null
    wanted.current = false
    heldRef.current = false
    setHeldState(false)
  }, [started])

  useEffect(() => letGo, [letGo])

  const view: FreezeView = useMemo(
    () => ({
      read(into) {
        const now = voiceRef.current
        if (!now) return false
        now.voice.spectrum(into)
        return true
      },
    }),
    [],
  )

  /** Seconds of the moment in hand: what Keep would keep now. */
  const heldSec = useCallback(() => voiceRef.current?.voice.capture.heldSec ?? 0, [])

  return {
    held,
    ...settings,
    note,
    clearNote: useCallback(() => setNote(null), []),
    hold,
    press,
    setLatch,
    keepFrozen,
    heldSec,
    view,
  }
}

export type Freeze = ReturnType<typeof useFreeze>
