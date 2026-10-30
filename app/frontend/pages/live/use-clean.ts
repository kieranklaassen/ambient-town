import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import {
  CLEAN_FADE_DEFAULT_MS,
  CLEAN_HAND_SEC,
  CLEAN_JOINS,
  CLEAN_MAX_SEC,
  CLEAN_MIN_SEC,
  clampCleanFade,
  cleanCuts,
  cleanedPlace,
  cleanedSec,
  findLoudParts,
  type CleanJoin,
} from '@/audio/clean'
import { grainWave } from '@/audio/grain-picture'
import type { LiveEngine, LoadedSample } from '@/audio/live-engine'
import type { Keep, KeepOutcome } from './use-keep'

// Clean: a sound opened in a window as a wave, with its sudden loud parts
// found and ringed. A press on a ring cuts that part; a press anywhere else
// cuts a part that was not found; the edges of a part are dragged. What is
// left is joined (`audio/clean.ts`), heard before and after, and kept as a
// copy: a take of its own. The sound that was opened is never altered, and
// nothing of this is in the piece.

/** A part of the open sound: found or made by hand, cut or left in. */
export interface CleanPart {
  id: number
  fromSec: number
  toSec: number
  /** It is cut out of the copy. */
  cut: boolean
  /** It was found; one made by hand goes when it is no longer cut. */
  found: boolean
}

/** The sound that is open: which, what it is called, how long, and its wave for the drawing. */
export interface CleanSound {
  soundId: number
  name: string
  durationSec: number
  wave: Float32Array
}

export interface CleanSettings {
  join: CleanJoin
  /** The crossfade at a join, in milliseconds. */
  fade: number
}

export const DEFAULT_CLEAN: CleanSettings = { join: 'close', fade: CLEAN_FADE_DEFAULT_MS }
export const CLEAN_KEY = 'ambient-live.clean'
/** How many columns the window's wave has. */
export const CLEAN_WAVE_COLUMNS = 900
/** How long ahead of the first cut Hear begins, in seconds. */
export const CLEAN_HEAR_LEAD_SEC = 1.5

export function readClean(storage: Pick<Storage, 'getItem'> | null): CleanSettings {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(CLEAN_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return DEFAULT_CLEAN
    const { join, fade } = stored as Partial<Record<keyof CleanSettings, unknown>>
    return {
      join: CLEAN_JOINS.includes(join as CleanJoin) ? (join as CleanJoin) : DEFAULT_CLEAN.join,
      fade: clampCleanFade(fade),
    }
  } catch {
    return DEFAULT_CLEAN
  }
}

interface UseCleanOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** Decodes a sound, or hands back the one already decoded; null when it cannot be had. */
  load: (soundId: number) => Promise<LoadedSample | null>
  keep: Pick<Keep, 'keep'>
}

export const CLEAN_NO_SOUND = 'No sound is open to clean: press Clean on a sound\'s row or on a selected stroke.'
export const CLEAN_NOTHING_CUT = 'Nothing is cut yet: press a ringed part, or anywhere on the wave, then Keep.'
const NO_AUDIO = 'Audio has not started yet: click anywhere on the page once, then try again.'

export function useClean(options: UseCleanOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, storage } = options
  const [settings, setSettings] = useState<CleanSettings>(() => readClean(storage))
  const settingsRef = useRef(settings)
  const [sound, setSound] = useState<CleanSound | null>(null)
  const soundRef = useRef<CleanSound | null>(null)
  const audioRef = useRef<PlanarAudio | null>(null)
  const [parts, setPartsState] = useState<readonly CleanPart[]>([])
  const partsRef = useRef<readonly CleanPart[]>([])
  const [busy, setBusy] = useState(false)
  const [keeping, setKeeping] = useState(false)
  const [hearing, setHearingState] = useState<'before' | 'after' | null>(null)
  const hearingRef = useRef<'before' | 'after' | null>(null)
  const [note, setNote] = useState<string | null>(null)
  const nextId = useRef(1)
  // Counts the opens: a slower, older one does not land last.
  const opens = useRef(0)

  const setParts = useCallback((next: readonly CleanPart[]) => {
    const sorted = [...next].sort((a, b) => a.fromSec - b.fromSec)
    partsRef.current = sorted
    setPartsState(sorted)
  }, [])

  const setHearing = useCallback((what: 'before' | 'after' | null) => {
    hearingRef.current = what
    setHearingState(what)
  }, [])

  const stopHearing = useCallback(() => {
    if (hearingRef.current === null) return
    engineRef.current?.stopPreview()
    setHearing(null)
  }, [engineRef, setHearing])

  const store = useCallback(
    (next: CleanSettings) => {
      settingsRef.current = next
      setSettings(next)
      try {
        storage?.setItem(CLEAN_KEY, JSON.stringify(next))
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [storage],
  )

  /** Opens a sound in the window: it is decoded if it is not, and its sudden loud parts are found. */
  const open = useCallback(
    async (soundId: number, name: string): Promise<boolean> => {
      const engine = engineRef.current
      if (!engine) {
        setNote(NO_AUDIO)
        return false
      }
      const mine = ++opens.current
      setNote(null)
      setBusy(true)
      stopHearing()
      try {
        const loaded = await optionsRef.current.load(soundId)
        if (mine !== opens.current) return false
        if (!loaded) {
          setNote(`"${name}" could not be read, so there is nothing to clean.`)
          return false
        }
        if (loaded.durationSec > CLEAN_MAX_SEC) {
          setNote(`"${name}" is ${Math.round(loaded.durationSec)} s long: Clean opens sounds of up to ${CLEAN_MAX_SEC} s.`)
          return false
        }
        const buffer = loaded.buffer
        const channels = Array.from({ length: Math.min(2, buffer.numberOfChannels) }, (_, index) => buffer.getChannelData(index))
        const audio = { sampleRate: buffer.sampleRate, channels }
        audioRef.current = audio
        const next = { soundId, name, durationSec: loaded.durationSec, wave: grainWave(channels, CLEAN_WAVE_COLUMNS) }
        soundRef.current = next
        setSound(next)
        setParts(findLoudParts(audio).map((part) => ({ ...part, id: nextId.current++, cut: false, found: true })))
        return true
      } catch (failure) {
        if (mine === opens.current) setNote(failure instanceof Error ? failure.message : String(failure))
        return false
      } finally {
        if (mine === opens.current) setBusy(false)
      }
    },
    [engineRef, setParts, stopHearing],
  )

  /** Shuts the window: the sound is let go, and what was cut with it. */
  const close = useCallback(() => {
    opens.current += 1
    stopHearing()
    audioRef.current = null
    soundRef.current = null
    setSound(null)
    setParts([])
    setBusy(false)
    setNote(null)
  }, [setParts, stopHearing])

  /** A part is pressed: cut if it was in, in again if it was cut. One made by hand goes when it is no longer cut. */
  const toggle = useCallback(
    (id: number): boolean => {
      const part = partsRef.current.find((one) => one.id === id)
      if (!part) return false
      stopHearing()
      setNote(null)
      setParts(part.cut && !part.found ? partsRef.current.filter((one) => one.id !== id) : partsRef.current.map((one) => (one.id === id ? { ...one, cut: !one.cut } : one)))
      return true
    },
    [setParts, stopHearing],
  )

  /** Sets whether a part is cut; answers false when there is no such part. */
  const setCut = useCallback(
    (id: number, cut: boolean): boolean => {
      const part = partsRef.current.find((one) => one.id === id)
      if (!part) return false
      return part.cut === cut ? true : toggle(id)
    },
    [toggle],
  )

  /** The edges of a part, moved: held inside the sound, and never closer than the shortest part. */
  const setEdges = useCallback(
    (id: number, fromSec: number, toSec: number): boolean => {
      const open = soundRef.current
      if (!open || !partsRef.current.some((one) => one.id === id)) return false
      const from = Math.min(Math.max(0, Math.min(fromSec, toSec)), Math.max(0, open.durationSec - CLEAN_MIN_SEC))
      const to = Math.min(open.durationSec, Math.max(from + CLEAN_MIN_SEC, Math.max(fromSec, toSec)))
      stopHearing()
      setParts(partsRef.current.map((one) => (one.id === id ? { ...one, fromSec: from, toSec: to } : one)))
      return true
    },
    [setParts, stopHearing],
  )

  /**
   * A stretch that was not found is cut by hand: `toSec` left out, a part of
   * a quarter of a second around `fromSec`. A press inside a part that is
   * there presses that part instead. Answers the part's id, or null with no
   * sound open.
   */
  const add = useCallback(
    (fromSec: number, toSec?: number): number | null => {
      const open = soundRef.current
      if (!open) {
        setNote(CLEAN_NO_SOUND)
        return null
      }
      if (toSec === undefined) {
        const inside = partsRef.current.find((one) => fromSec >= one.fromSec && fromSec <= one.toSec)
        if (inside) {
          toggle(inside.id)
          return inside.id
        }
      }
      const from = toSec === undefined ? fromSec - CLEAN_HAND_SEC / 2 : Math.min(fromSec, toSec)
      const to = toSec === undefined ? fromSec + CLEAN_HAND_SEC / 2 : Math.max(fromSec, toSec)
      const id = nextId.current++
      const heldFrom = Math.min(Math.max(0, from), Math.max(0, open.durationSec - CLEAN_MIN_SEC))
      stopHearing()
      setNote(null)
      setParts([...partsRef.current, { id, fromSec: heldFrom, toSec: Math.min(open.durationSec, Math.max(heldFrom + CLEAN_MIN_SEC, to)), cut: true, found: false }])
      return id
    },
    [setParts, stopHearing, toggle],
  )

  const setJoin = useCallback(
    (join: CleanJoin) => {
      stopHearing()
      store({ ...settingsRef.current, join })
    },
    [stopHearing, store],
  )

  const setFade = useCallback(
    (fade: number) => {
      stopHearing()
      store({ ...settingsRef.current, fade: clampCleanFade(fade) })
    },
    [stopHearing, store],
  )

  const cuts = useCallback(() => partsRef.current.filter((part) => part.cut), [])

  /** The cleaned copy as it stands: the sound with the cut parts out and joined. */
  const cleaned = useCallback((): PlanarAudio | null => {
    const audio = audioRef.current
    return audio ? cleanCuts(audio, cuts(), settingsRef.current.join, settingsRef.current.fade / 1000) : null
  }, [cuts])

  /**
   * Hear the sound as it is (before) or the cleaned copy (after), from a
   * little ahead of the first cut, into the master beside the piece. The
   * same press again, or null, stops it.
   */
  const hear = useCallback(
    (what: 'before' | 'after' | null): boolean => {
      const engine = engineRef.current
      const audio = audioRef.current
      const was = hearingRef.current
      stopHearing()
      if (what === null || what === was) return true
      if (!engine || !audio) {
        setNote(engine ? CLEAN_NO_SOUND : NO_AUDIO)
        return false
      }
      const cutNow = cuts()
      const fromSec = cutNow.length > 0 ? Math.max(0, cutNow[0]!.fromSec - CLEAN_HEAR_LEAD_SEC) : 0
      const source = what === 'before' ? audio : cleaned()
      if (!source) return false
      const from = Math.round(cleanedPlace(fromSec, what === 'before' ? [] : cutNow, settingsRef.current.join) * source.sampleRate)
      setNote(null)
      setHearing(what)
      engine.playPreview({ sampleRate: source.sampleRate, channels: source.channels.map((channel) => channel.subarray(from)) }, () => {
        if (hearingRef.current === what) setHearing(null)
      })
      return true
    },
    [cleaned, cuts, engineRef, setHearing, stopHearing],
  )

  /** Keeps the cleaned copy as a take of its own, named after the sound; the sound that was opened stays as it is. */
  const keepCleaned = useCallback(async (): Promise<KeepOutcome> => {
    const open = soundRef.current
    const refuse = (reason: string): KeepOutcome => {
      setNote(reason)
      return { kept: false, reason }
    }
    if (!open || !audioRef.current) return refuse(CLEAN_NO_SOUND)
    if (cuts().length === 0) return refuse(CLEAN_NOTHING_CUT)
    stopHearing()
    setNote(null)
    setKeeping(true)
    try {
      const outcome = await optionsRef.current.keep.keep(undefined, undefined, {
        bring: async () => {
          const copy = cleaned()
          const frames = copy?.channels[0]?.length ?? 0
          if (!copy || frames === 0) return []
          return [{ audio: copy, durationSec: frames / copy.sampleRate, layers: [], notes: [], label: `${open.name} clean`, lay: false }]
        },
        nothing: () => 'Everything was cut: there is nothing left to keep.',
      })
      if (!outcome.kept) setNote(outcome.reason)
      return outcome
    } finally {
      setKeeping(false)
    }
  }, [cleaned, cuts, stopHearing])

  // The engine went away: the sound it had decoded went with it.
  useEffect(() => {
    if (started) return
    audioRef.current = null
    soundRef.current = null
    setSound(null)
    setParts([])
    setHearing(null)
  }, [started, setHearing, setParts])

  useEffect(() => stopHearing, [stopHearing])

  const afterSec = useMemo(() => {
    if (!sound) return 0
    const rate = audioRef.current?.sampleRate ?? 48000
    return cleanedSec(sound.durationSec, parts.filter((part) => part.cut), settings.join, settings.fade / 1000, rate)
  }, [sound, parts, settings.join, settings.fade])

  return {
    sound,
    parts,
    busy,
    keeping,
    hearing,
    ...settings,
    /** How long the cleaned copy would be, in seconds. */
    afterSec,
    note,
    clearNote: useCallback(() => setNote(null), []),
    open,
    close,
    toggle,
    setCut,
    setEdges,
    add,
    setJoin,
    setFade,
    hear,
    keepCleaned,
  }
}

export type Clean = ReturnType<typeof useClean>
