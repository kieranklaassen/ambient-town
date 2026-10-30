import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import { grainWave } from '@/audio/grain-picture'
import { HITS_FIRST_KEY, hitKeys, layInstrument, placeNotes, type SoundedNote } from '@/audio/instrument-zones'
import type { LiveEngine, LoadedSample } from '@/audio/live-engine'
import { ZONE_BUDGET_BYTES, ZONE_CAPACITY, keyName, megabytes } from '@/audio/made-instruments'
import { catchNotes, type CaughtNote } from '@/audio/note-catcher'
import { makeInstrument, notesBytes, type InstrumentMaker, type MadeOutcome } from './use-sample-instrument'

// Pull an instrument out of a recording: a sound opened in a window as a
// wave, with every note and every hit in it found, marked and named. A press
// on a moment hears it, the next press keeps it; the kept notes land on
// their keys and the kept hits on keys of their own, and Make instrument
// makes an instrument of them. The sound that was opened is never altered.
//
//   sound ──→ catchNotes ──→ moments ──(pressed twice)──→ kept ──→ zones ──→ an instrument

/** One moment of the open sound: a note with a key, or a hit without one. */
export interface PullMoment {
  id: number
  fromSec: number
  toSec: number
  /** The key it is nearest; null for a hit. */
  key: number | null
  /** How far off that key it is, in cents. */
  cents: number
  levelDb: number
  /** It is kept: it will be in the instrument. */
  kept: boolean
  /** The key it lands on: its own for a note, one from Hits from up for a kept hit; null for a hit that is not kept. */
  landsOn: number | null
}

/** The sound that is open. */
export interface PullSound {
  soundId: number
  name: string
  durationSec: number
  wave: Float32Array
}

/** The longest sound Pull opens, in seconds. */
export const PULL_MAX_SEC = 600
/** How many columns the window's wave has. */
export const PULL_WAVE_COLUMNS = 900
/** The lowest and highest key hits can start from. */
export const PULL_HITS_FROM = { min: 0, max: 108 }

export const PULL_NO_SOUND = 'No sound is open: Pull instrument is in a sound\'s menu, a right-click on its row.'
export const PULL_NOTHING_KEPT = 'Nothing is kept yet: press a moment to hear it and again to keep it, or Keep all notes.'
export const PULL_NO_MOMENT = 'There is no such moment in the open sound.'
const NO_AUDIO = 'Audio has not started yet: click anywhere on the page once, then try again.'

interface UsePullInstrumentOptions extends InstrumentMaker {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  /** Decodes a sound, or hands back the one already decoded; null when it cannot be had. */
  load: (soundId: number) => Promise<LoadedSample | null>
}

export function usePullInstrument(options: UsePullInstrumentOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started } = options
  const [sound, setSound] = useState<PullSound | null>(null)
  const soundRef = useRef<PullSound | null>(null)
  /** What was found, in the order it sounds. */
  const caught = useRef<CaughtNote[]>([])
  const [keptIds, setKeptIds] = useState<readonly number[]>([])
  const keptRef = useRef<readonly number[]>([])
  const [found, setFound] = useState<readonly CaughtNote[]>([])
  const [hitsFrom, setHitsFromState] = useState(HITS_FIRST_KEY)
  const hitsFromRef = useRef(HITS_FIRST_KEY)
  const [armed, setArmedState] = useState<number | null>(null)
  const armedRef = useRef<number | null>(null)
  const [hearing, setHearingState] = useState<number | null>(null)
  const hearingRef = useRef<number | null>(null)
  const [name, setNameState] = useState('')
  const nameRef = useRef('')
  const [busy, setBusy] = useState(false)
  const [making, setMaking] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // Counts the opens: a slower, older one does not land last.
  const opens = useRef(0)

  const setKept = useCallback((next: readonly number[]) => {
    keptRef.current = next
    setKeptIds(next)
  }, [])
  const setArmed = useCallback((id: number | null) => {
    armedRef.current = id
    setArmedState(id)
  }, [])
  const setHearing = useCallback((id: number | null) => {
    hearingRef.current = id
    setHearingState(id)
  }, [])

  const stopHearing = useCallback(() => {
    if (hearingRef.current === null) return
    engineRef.current?.stopPreview()
    setHearing(null)
  }, [engineRef, setHearing])

  /** Opens a sound in the window: it is decoded if it is not, and its notes and hits are found. */
  const open = useCallback(
    async (soundId: number, soundName: string): Promise<boolean> => {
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
          setNote(`"${soundName}" could not be read, so there is nothing to pull an instrument out of.`)
          return false
        }
        if (loaded.durationSec > PULL_MAX_SEC) {
          setNote(`"${soundName}" is ${Math.round(loaded.durationSec)} s long: Pull instrument opens sounds of up to ${PULL_MAX_SEC} s.`)
          return false
        }
        const buffer = loaded.buffer
        const channels = Array.from({ length: Math.min(2, buffer.numberOfChannels) }, (_, index) => buffer.getChannelData(index))
        const moments = catchNotes({ sampleRate: buffer.sampleRate, channels }).slice(0, ZONE_CAPACITY.maxSamples)
        caught.current = moments
        setFound(moments)
        setKept([])
        setArmed(null)
        nameRef.current = ''
        setNameState('')
        const next = { soundId, name: soundName, durationSec: loaded.durationSec, wave: grainWave(channels, PULL_WAVE_COLUMNS) }
        soundRef.current = next
        setSound(next)
        return true
      } catch (failure) {
        if (mine === opens.current) setNote(failure instanceof Error ? failure.message : String(failure))
        return false
      } finally {
        if (mine === opens.current) setBusy(false)
      }
    },
    [engineRef, setArmed, setKept, stopHearing],
  )

  /** Shuts the window: the sound is let go, and what was kept with it. */
  const close = useCallback(() => {
    opens.current += 1
    stopHearing()
    caught.current = []
    soundRef.current = null
    setSound(null)
    setFound([])
    setKept([])
    setArmed(null)
    setBusy(false)
    setNote(null)
  }, [setArmed, setKept, stopHearing])

  /** Hears a moment, into the master beside the piece; null stops what plays. */
  const hear = useCallback(
    (id: number | null): boolean => {
      stopHearing()
      if (id === null) return true
      const engine = engineRef.current
      const moment = caught.current.find((one) => one.id === id)
      if (!engine || !moment) {
        setNote(engine ? PULL_NO_MOMENT : NO_AUDIO)
        return false
      }
      setNote(null)
      setHearing(id)
      engine.playPreview(moment.audio, () => {
        if (hearingRef.current === id) setHearing(null)
      })
      return true
    },
    [engineRef, setHearing, stopHearing],
  )

  /** Whether keeping one more moment still fits the Zone Sampler. */
  const fits = useCallback((ids: readonly number[]): boolean => {
    const moments = caught.current.filter((one) => ids.includes(one.id))
    return moments.length <= ZONE_CAPACITY.maxZones && notesBytes(moments) <= ZONE_BUDGET_BYTES
  }, [])

  /** Keeps a moment, or lets it go again; false when there is no such moment or it does not fit. */
  const keepMoment = useCallback(
    (id: number, kept: boolean): boolean => {
      if (!caught.current.some((one) => one.id === id)) {
        setNote(PULL_NO_MOMENT)
        return false
      }
      const has = keptRef.current.includes(id)
      if (has === kept) return true
      const next = kept ? [...keptRef.current, id] : keptRef.current.filter((one) => one !== id)
      if (kept && !fits(next)) {
        setNote(`That moment does not fit: the Zone Sampler holds ${megabytes(ZONE_BUDGET_BYTES)} of samples and ${ZONE_CAPACITY.maxZones} zones. Let another go first.`)
        return false
      }
      setNote(null)
      setKept(next)
      return true
    },
    [fits, setKept],
  )

  /**
   * A moment is pressed: the first press hears it, the next keeps it (or
   * lets it go, if it was kept). Pressed after that, it is heard again.
   */
  const press = useCallback(
    (id: number): void => {
      if (armedRef.current !== id) {
        setArmed(id)
        hear(id)
        return
      }
      stopHearing()
      setArmed(null)
      keepMoment(id, !keptRef.current.includes(id))
    },
    [hear, keepMoment, setArmed, stopHearing],
  )

  /** Keeps every note (a moment with a key) that fits, or lets every moment go. Answers how many are kept. */
  const keepAll = useCallback(
    (kept: boolean): number => {
      stopHearing()
      setArmed(null)
      setNote(null)
      if (!kept) {
        setKept([])
        return 0
      }
      let next = [...keptRef.current]
      for (const moment of caught.current) {
        if (moment.key === null || next.includes(moment.id)) continue
        if (!fits([...next, moment.id])) {
          setNote(`Not every note fits: the Zone Sampler holds ${megabytes(ZONE_BUDGET_BYTES)} of samples and ${ZONE_CAPACITY.maxZones} zones.`)
          break
        }
        next = [...next, moment.id]
      }
      setKept(next)
      return next.length
    },
    [fits, setArmed, setKept, stopHearing],
  )

  const setHitsFrom = useCallback((key: number) => {
    const next = Math.max(PULL_HITS_FROM.min, Math.min(PULL_HITS_FROM.max, Math.round(key)))
    hitsFromRef.current = next
    setHitsFromState(next)
  }, [])

  const setName = useCallback((next: string) => {
    nameRef.current = next
    setNameState(next)
  }, [])

  /** What is kept, as the instrument would have it: the notes, and the hits in the order they sound. */
  const keptParts = useCallback(() => {
    const kept = caught.current.filter((one) => keptRef.current.includes(one.id))
    const notes: SoundedNote[] = kept.filter((one) => one.key !== null).map((one) => ({ id: one.id, key: one.key!, cents: one.cents, levelDb: one.levelDb, audio: one.audio }))
    const hits = kept.filter((one) => one.key === null)
    return { notes, hits }
  }, [])

  /**
   * Make instrument: the kept notes on their keys (two of one key take
   * turns, or are a soft and a loud layer), the kept hits on keys of their
   * own. It goes into the library and under the keys, and the window shuts.
   */
  const make = useCallback(async (): Promise<MadeOutcome> => {
    const open = soundRef.current
    const refuse = (reason: string): MadeOutcome => {
      setNote(reason)
      return { made: false, reason }
    }
    if (!open) return refuse(PULL_NO_SOUND)
    const { notes, hits } = keptParts()
    const laid = layInstrument(notes, 'round-robin', hits, hitsFromRef.current)
    if (!laid) return refuse(PULL_NOTHING_KEPT)
    stopHearing()
    setNote(null)
    setMaking(true)
    try {
      const outcome = await makeInstrument(laid, nameRef.current || `${open.name} instrument`, 'pulled', optionsRef.current)
      if (!outcome.made) return refuse(outcome.reason)
      close()
      if (outcome.notLoaded) setNote(outcome.notLoaded)
      return outcome
    } finally {
      setMaking(false)
    }
  }, [close, keptParts, stopHearing])

  // The engine went away: the sound it had decoded went with it.
  useEffect(() => {
    if (started) return
    caught.current = []
    soundRef.current = null
    setSound(null)
    setFound([])
    setKept([])
    setHearing(null)
  }, [started, setHearing, setKept])

  useEffect(() => stopHearing, [stopHearing])

  const moments = useMemo((): PullMoment[] => {
    const kept = found.filter((one) => keptIds.includes(one.id))
    const noteKeys = kept.filter((one) => one.key !== null).map((one) => one.key!)
    const hits = kept.filter((one) => one.key === null)
    const keys = hitKeys(hits.length, noteKeys, hitsFrom)
    return found.map((one) => {
      const isKept = keptIds.includes(one.id)
      const hitAt = one.key === null ? hits.indexOf(one) : -1
      return {
        id: one.id,
        fromSec: one.fromFrame / one.audio.sampleRate,
        toSec: one.fromFrame / one.audio.sampleRate + one.durationSec,
        key: one.key,
        cents: one.cents,
        levelDb: one.levelDb,
        kept: isKept,
        landsOn: one.key !== null ? one.key : hitAt >= 0 ? (keys[hitAt] ?? null) : null,
      }
    })
  }, [found, keptIds, hitsFrom])

  const usedBytes = useMemo(() => {
    const kept = found.filter((one) => keptIds.includes(one.id))
    const notes: SoundedNote[] = kept.filter((one) => one.key !== null).map((one) => ({ id: one.id, key: one.key!, cents: one.cents, levelDb: one.levelDb, audio: one.audio }))
    return notesBytes(placeNotes(notes, 'round-robin').map((one) => one.note)) + notesBytes(kept.filter((one) => one.key === null))
  }, [found, keptIds])

  return {
    sound,
    moments,
    hitsFrom,
    armed,
    hearing,
    name,
    busy,
    making,
    usedBytes,
    budgetBytes: ZONE_BUDGET_BYTES,
    note,
    clearNote: useCallback(() => setNote(null), []),
    open,
    close,
    press,
    hear,
    keepMoment,
    keepAll,
    setHitsFrom,
    setName,
    make,
  }
}

export type PullInstrument = ReturnType<typeof usePullInstrument>

/** What a moment is called: its key, or "hit". */
export function momentName(moment: Pick<PullMoment, 'key'>): string {
  return moment.key === null ? 'hit' : keyName(moment.key)
}
