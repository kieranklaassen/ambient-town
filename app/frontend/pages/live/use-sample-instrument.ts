import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import {
  keyReach,
  layInstrument,
  nextUsefulKey,
  placeNotes,
  PLAYED_AGAIN,
  type LaidInstrument,
  type PlacedNote,
  type PlayedAgain,
  type SoundedNote,
} from '@/audio/instrument-zones'
import type { LiveEngine } from '@/audio/live-engine'
import {
  ZONE_BUDGET_BYTES,
  ZONE_CAPACITY,
  instrumentName,
  keyName,
  megabytes,
  newInstrumentId,
  type InstrumentOrigin,
  type MadeInstrument,
} from '@/audio/made-instruments'
import { NoteCatcher, type CaughtNote } from '@/audio/note-catcher'
import type { TakeRecorder } from '@/audio/take-recorder'
import { isTakeSampleId } from '@/audio/takes'
import type { MadeLibrary } from './made-library'
import type { Keep, KeepOutcome } from './use-keep'

// Sample an instrument: play its notes one at a time into the live input,
// and each is caught, named for its key and laid over the keyboard.
//
//   live input ──→ the instrument's ear ──→ NoteCatcher ──→ notes ──→ zones
//                                                             │
//                               Stop: one take + a recipe ←───┘──→ library ──→ under the keys
//
// It follows what is played: nothing has to be played in any order, and
// nothing is asked for unless Next key is pressed. The ear is a tap: nothing
// of it is heard, and what is not part of a note is let go as it passes.

/** One sampled key as the panel and the agent name it. */
export interface SampledKey {
  key: number
  name: string
  /** How many of its takes are kept: velocity layers, and takes that take turns. */
  takes: number
  layers: number
  /** The lowest and highest key it plays. */
  lo: number
  hi: number
}

/** The last note that was caught, as the panel says it. */
export interface LastNote {
  id: number
  key: number
  name: string
  cents: number
  durationSec: number
  levelDb: number
}

export const SAMPLE_INSTRUMENT_KEY = 'ambient-live.sample-instrument'
/** Frames in a chunk of the instrument's ear. */
export const SAMPLE_CHUNK_FRAMES = 2048
/** How long the ring of a key is, and how long the ear passes over the input for it, in seconds. */
export const RING_SEC = 0.9
export const RING_DEAF_SEC = 1.4

export const SAMPLE_NOTHING = 'No note was heard, so no instrument was made. Play one note at a time, and let each die away or stop it before the next.'
export const SAMPLE_FULL = `The instrument is full: the Zone Sampler holds ${megabytes(ZONE_BUDGET_BYTES)} of samples and ${ZONE_CAPACITY.maxZones} zones. Stop to make it, or let a note go.`
export const SAMPLE_COVERED = 'Every key between C2 and C6 is within two keys of a sampled one: there is no more useful key to ask for.'
const NO_AUDIO = 'Audio has not started yet: click anywhere on the page once, then try again.'

export function readPlayedAgain(storage: Pick<Storage, 'getItem'> | null): PlayedAgain {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(SAMPLE_INSTRUMENT_KEY) ?? 'null')
    const again = typeof stored === 'object' && stored !== null ? (stored as { again?: unknown }).again : null
    return (PLAYED_AGAIN as readonly unknown[]).includes(again) ? (again as PlayedAgain) : 'replace'
  } catch {
    return 'replace'
  }
}

/** The sample memory notes take in the device: four bytes a frame a channel. */
export function notesBytes(notes: readonly { audio: PlanarAudio }[]): number {
  return notes.reduce((bytes, note) => bytes + (note.audio.channels[0]?.length ?? 0) * note.audio.channels.length * 4, 0)
}

/** The ring of a key: a plain plucked tone at its pitch, to play the same note after. */
export function ringOf(key: number, sampleRate: number): PlanarAudio {
  const frames = Math.round(RING_SEC * sampleRate)
  const channel = new Float32Array(frames)
  const hz = 440 * 2 ** ((key - 69) / 12)
  for (let index = 0; index < frames; index += 1) {
    const t = index / sampleRate
    const fade = Math.min(1, index / 96, (frames - index) / 960)
    channel[index] = 0.25 * fade * Math.exp(-t * 3) * (Math.sin(2 * Math.PI * hz * t) + 0.3 * Math.sin(4 * Math.PI * hz * t))
  }
  return { sampleRate, channels: [channel] }
}

/** What making an instrument answers: the instrument, or why there is none. */
export type MadeOutcome = { made: true; instrument: MadeInstrument; /** Why it is not under the keys, when it is not; it is in the library all the same. */ notLoaded: string | null } | { made: false; reason: string }

export interface InstrumentMaker {
  keep: Pick<Keep, 'keep'>
  made: Pick<MadeLibrary, 'freeInstrumentName' | 'saveInstrument'>
  /** Puts a made instrument under the keys; a sentence when it could not. */
  loadMadeInstrument: (id: string) => Promise<string | null>
}

/**
 * Makes an instrument of sounds and zones: its sounds become one take, its
 * recipe goes into the library, and it is put under the keys.
 */
export async function makeInstrument(
  laid: LaidInstrument,
  name: string,
  from: InstrumentOrigin,
  maker: InstrumentMaker,
  now: () => number = Date.now,
  /** Envelope times an imported file set for the whole instrument. */
  hints: Pick<MadeInstrument, 'attackSec' | 'releaseSec'> = {},
): Promise<MadeOutcome> {
  const called = maker.made.freeInstrumentName(instrumentName(name) || 'Instrument')
  const frames = laid.audio.channels[0]?.length ?? 0
  const outcome: KeepOutcome = await maker.keep.keep(undefined, undefined, {
    bring: async () => [{ audio: laid.audio, durationSec: frames / laid.audio.sampleRate, layers: [], notes: [], label: called, lay: false }],
    nothing: () => SAMPLE_NOTHING,
  })
  if (!outcome.kept) return { made: false, reason: outcome.reason }
  const take = outcome.takes[0]?.soundId
  if (take === undefined || !isTakeSampleId(take)) return { made: false, reason: 'The recording of the instrument\'s sounds could not be kept, so no instrument was made.' }
  const instrument: MadeInstrument = {
    kind: 'instrument',
    id: newInstrumentId(),
    name: called,
    from,
    take,
    sounds: laid.sounds,
    zones: laid.zones,
    ...(hints.attackSec !== undefined ? { attackSec: hints.attackSec } : {}),
    ...(hints.releaseSec !== undefined ? { releaseSec: hints.releaseSec } : {}),
    createdAt: now(),
  }
  maker.made.saveInstrument(instrument)
  const refused = await maker.loadMadeInstrument(instrument.id)
  return { made: true, instrument, notLoaded: refused ? `“${called}” is in your instruments, and was not put under the keys: ${refused}` : null }
}

interface UseSampleInstrumentOptions extends InstrumentMaker {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** Makes sure there is a live input to listen to; false when there is none to be had. */
  ensureInput: () => Promise<boolean>
  /** What to say when there is none. */
  inputRefusal: (needs: string, again: string) => string
}

export function useSampleInstrument(options: UseSampleInstrumentOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, storage } = options
  const [recording, setRecordingState] = useState(false)
  const recordingRef = useRef(false)
  const [busy, setBusy] = useState(false)
  const [again, setAgainState] = useState<PlayedAgain>(() => readPlayedAgain(storage))
  const againRef = useRef(again)
  const [name, setNameState] = useState('')
  const nameRef = useRef('')
  const [keys, setKeys] = useState<readonly SampledKey[]>([])
  const [last, setLast] = useState<LastNote | null>(null)
  const [asked, setAsked] = useState<number | null>(null)
  const [usedBytes, setUsedBytes] = useState(0)
  const [skipped, setSkipped] = useState(0)
  const [note, setNote] = useState<string | null>(null)
  const run = useRef<{ engine: LiveEngine; ear: TakeRecorder; leave: () => void; catcher: NoteCatcher } | null>(null)
  /** Every note that is kept, in the order it was played. */
  const held = useRef<SoundedNote[]>([])
  const nextId = useRef(1)

  /** What is held, placed: the newest of a key, or its last few, by the switch. */
  const placed = useCallback((): PlacedNote<SoundedNote>[] => placeNotes(held.current, againRef.current), [])

  const show = useCallback(() => {
    const now = placed()
    // What a note played again replaced is let go, so memory is what is shown.
    const kept = new Set(now.map((one) => one.note.id))
    held.current = held.current.filter((one) => kept.has(one.id))
    const reach = new Map<number, SampledKey>(
      keyReach(now.map((one) => one.note.key)).map((one) => [one.key, { key: one.key, name: keyName(one.key), takes: 0, layers: 0, lo: one.lo, hi: one.hi }]),
    )
    for (const one of now) {
      const row = reach.get(one.note.key)!
      row.takes += 1
      row.layers = one.layers
    }
    setKeys([...reach.values()])
    setUsedBytes(notesBytes(now.map((one) => one.note)))
  }, [placed])

  /** Takes what the catcher has finished: a note with a pitch is kept, on its key. */
  const gather = useCallback(() => {
    const now = run.current
    if (!now) return
    const caught: CaughtNote[] = now.catcher.takeNotes()
    setSkipped(now.catcher.unpitched)
    if (caught.length === 0) return
    for (const one of caught) {
      if (one.key === null) continue
      const sounded: SoundedNote = { id: nextId.current, key: one.key, cents: one.cents, levelDb: one.levelDb, audio: one.audio }
      nextId.current += 1
      const would = placeNotes([...held.current, sounded], againRef.current)
      if (notesBytes(would.map((each) => each.note)) > ZONE_BUDGET_BYTES || would.length > ZONE_CAPACITY.maxZones) {
        setNote(SAMPLE_FULL)
        continue
      }
      held.current = [...held.current, sounded]
      setLast({ id: sounded.id, key: one.key, name: keyName(one.key), cents: one.cents, durationSec: one.durationSec, levelDb: one.levelDb })
      // The key that was asked for has been played, or one beside it.
      setAsked((was) => (was !== null && Math.abs(was - one.key!) <= 1 ? null : was))
    }
    show()
  }, [show])

  /** Stops listening. What was caught stays until it is made into an instrument or cleared. */
  const shut = useCallback(() => {
    const now = run.current
    if (now) {
      now.catcher.end()
      gather()
      now.leave()
      now.engine.setModeSource('instrument', null)
      void now.ear.stop().catch(() => {})
      now.ear.release(Number.MAX_SAFE_INTEGER)
    }
    run.current = null
    recordingRef.current = false
    setRecordingState(false)
  }, [gather])

  const clear = useCallback(() => {
    held.current = []
    setLast(null)
    setAsked(null)
    setSkipped(0)
    show()
  }, [show])

  /**
   * Record: the live input is listened to for notes from here on. It opens
   * the live input if it is off, which is the person's own press; `mayOpen`
   * false (an agent) listens only to an input that is already on. A new
   * recording starts with nothing caught.
   */
  const record = useCallback(
    async (mayOpen = true): Promise<boolean> => {
      setNote(null)
      if (recordingRef.current) return true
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
            setNote(optionsRef.current.inputRefusal('Instrument listens to the live input for notes.', 'press Record again'))
            return false
          }
        }
        const ear = await engine.modeEar('instrument', { chunkFrames: SAMPLE_CHUNK_FRAMES })
        if (engineRef.current !== engine) return false
        if (recordingRef.current) return true
        const catcher = new NoteCatcher(ear.sampleRate)
        const leave = ear.onChunk((chunk) => {
          catcher.push(chunk.channels)
          // What the ear handed over is the catcher's now: the ear holds nothing of it.
          ear.release(ear.endFrame)
          gather()
        })
        clear()
        run.current = { engine, ear, leave, catcher }
        engine.setModeSource('instrument', 'input')
        ear.start()
        recordingRef.current = true
        setRecordingState(true)
        return true
      } catch (failure) {
        setNote(failure instanceof Error ? failure.message : String(failure))
        return false
      } finally {
        setBusy(false)
      }
    },
    [engineRef, gather, clear],
  )

  /**
   * Stop: what was caught becomes an instrument in the library, under the
   * name in the field or a free one, and it is put under the keys.
   */
  const stop = useCallback(async (): Promise<MadeOutcome> => {
    shut()
    const laid = layInstrument(held.current, againRef.current)
    if (!laid) {
      setNote(SAMPLE_NOTHING)
      return { made: false, reason: SAMPLE_NOTHING }
    }
    setBusy(true)
    try {
      const outcome = await makeInstrument(laid, nameRef.current, 'played', optionsRef.current)
      if (!outcome.made) {
        setNote(outcome.reason)
        return outcome
      }
      // It is an instrument now: the panel starts again with nothing caught.
      clear()
      nameRef.current = ''
      setNameState('')
      setNote(outcome.notLoaded)
      return outcome
    } finally {
      setBusy(false)
    }
  }, [shut, clear])

  const setAgain = useCallback(
    (next: PlayedAgain) => {
      againRef.current = next
      setAgainState(next)
      show()
      try {
        storage?.setItem(SAMPLE_INSTRUMENT_KEY, JSON.stringify({ again: next }))
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [storage, show],
  )

  const setName = useCallback((next: string) => {
    nameRef.current = next
    setNameState(next)
  }, [])

  /**
   * Next key: names the key that would be the most use to play next, and
   * rings it. The ear passes over the input while it rings, so the ring is
   * not taken for a note. Answers the key, or null when none is of use.
   */
  const ringNext = useCallback((): number | null => {
    const key = nextUsefulKey(placed().map((one) => one.note.key))
    setAsked(key)
    if (key === null) {
      setNote(SAMPLE_COVERED)
      return null
    }
    setNote(null)
    const engine = engineRef.current
    if (engine) {
      run.current?.catcher.mute(RING_DEAF_SEC)
      engine.playPreview(ringOf(key, engine.context.sampleRate))
    }
    return key
  }, [engineRef, placed])

  /** Lets the last note that was caught go; with a key, every take of that key. Answers whether anything went. */
  const drop = useCallback(
    (key?: number): boolean => {
      const before = held.current.length
      if (key === undefined) held.current = held.current.slice(0, -1)
      else held.current = held.current.filter((one) => one.key !== key)
      if (held.current.length === before) return false
      const newest = held.current[held.current.length - 1]
      setLast(newest ? { id: newest.id, key: newest.key, name: keyName(newest.key), cents: newest.cents, durationSec: (newest.audio.channels[0]?.length ?? 0) / newest.audio.sampleRate, levelDb: newest.levelDb } : null)
      setNote(null)
      show()
      return true
    },
    [show],
  )

  // The engine went away: its ear went with it. What was caught stays.
  useEffect(() => {
    if (started) return
    run.current = null
    recordingRef.current = false
    setRecordingState(false)
  }, [started])

  useEffect(() => shut, [shut])

  return {
    recording,
    busy,
    again,
    name,
    keys,
    last,
    asked,
    usedBytes,
    budgetBytes: ZONE_BUDGET_BYTES,
    skipped,
    note,
    clearNote: useCallback(() => setNote(null), []),
    record,
    stop,
    setAgain,
    setName,
    ringNext,
    drop,
    /** A note sounds now: read as it is asked for. */
    sounding: useCallback(() => run.current?.catcher.sounding ?? false, []),
  }
}

export type SampleInstrument = ReturnType<typeof useSampleInstrument>
