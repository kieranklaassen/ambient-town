import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { NoteDevice } from '@kieranklaassen/live-mix'

import {
  ANSWER_BEATS,
  DEFAULT_ANSWER_BEATS,
  answerAsCall,
  callFromKey,
  inLoop,
  meets,
  type AnswerBeats,
  type PhraseNote,
  type Stretch,
} from '@/audio/answer'
import type { LiveEngine, LoadedSample } from '@/audio/live-engine'
import { type KeyTuning, tuneKey } from '@kieranklaassen/live-mix/dsp'

import { midiToFrequency } from '@/audio/midi'
import type { ScaleLock } from '@/audio/play-tools'
import { BEAT_SEC } from '@/audio/tempo'
import { NO_MARKS, type FieldMarks } from './record-marks'
import type { Keep, KeepOutcome } from './use-keep'
import type { ValueStore } from './value-store'

// Answer the piece: a short call sounds, then the same length is left empty
// for an answer, and round again until it is switched off.
//
//   the call: by rule from the key and the chord that sounds, on a second
//             copy of the instrument under the keys ──→ master
//         or: the start of the selected stroke's sound ──→ master
//   the answer: whatever is played, on the keys or into the live input,
//             as ever; Keep's own buffers hold it
//
// The call goes straight into the master on a voice of the engine's own, so
// it is heard and is not in what Keep holds of the keys: what is kept is the
// answer alone. Nothing is scored and nothing of it is in the piece.

/** Where the call comes from. */
export type AnswerFrom = 'key' | 'stroke'

/** What Answer is set to: kept in the browser, not in the piece. */
export interface AnswerSettings {
  from: AnswerFrom
  /** How long the call is, and the room left for the answer, in beats. */
  beats: AnswerBeats
  /** The answer just played is the next call. */
  lead: boolean
}

export const DEFAULT_ANSWER: AnswerSettings = { from: 'key', beats: DEFAULT_ANSWER_BEATS, lead: false }
export const ANSWER_KEY = 'ambient-live.answer'

export function readAnswer(storage: Pick<Storage, 'getItem'> | null): AnswerSettings {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(ANSWER_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return DEFAULT_ANSWER
    const { from, beats, lead } = stored as Partial<Record<keyof AnswerSettings, unknown>>
    return {
      from: from === 'key' || from === 'stroke' ? from : DEFAULT_ANSWER.from,
      beats: (ANSWER_BEATS as readonly unknown[]).includes(beats) ? (beats as AnswerBeats) : DEFAULT_ANSWER.beats,
      lead: typeof lead === 'boolean' ? lead : DEFAULT_ANSWER.lead,
    }
  } catch {
    return DEFAULT_ANSWER
  }
}

/** How long a call of so many beats is, in seconds, at the piece's tempo now. */
export function answerLengthSec(beats: number): number {
  return beats * BEAT_SEC
}

/** A stroke a call can be lifted from: its sound, and the stretch of it the stroke plays. */
export interface CallStroke {
  sampleId: number
  name: string
  offsetSec: number
  durationSec: number
}

/** Which half of a round it is. */
export type AnswerPhase = 'call' | 'answer'

/** What the panel draws from, read once a frame. */
export interface AnswerView {
  /** How far through the round it is, 0 to 1: the first half is the call, the second the answer. Null while off. */
  read(): number | null
}

interface UseAnswerOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** The key of the piece. */
  scale: () => ScaleLock
  /** The chord that sounds now, as a degree of the key (0 is its own chord); null while no chord plays. */
  chord: () => number | null
  /** What a note of the call is tuned against as it starts, as the keys are. */
  tuning: () => KeyTuning
  /** The selected stroke, for a call lifted from it; null with none selected. */
  stroke: () => CallStroke | null
  /** Decodes a sound, or hands back the one already decoded; null when it cannot be had. */
  load: (soundId: number) => Promise<LoadedSample | null>
  /** Where the marks of the field are put: the stretch left for the answer. */
  marks: ValueStore<FieldMarks>
  keep: Pick<Keep, 'keep'>
}

export const ANSWER_NOTHING = 'Nothing was played in answer: switch Answer on, play after the call, then Keep.'
export const ANSWER_NO_STROKE = 'No stroke is selected to call from: select one on the field, or call from the key.'
export const ANSWER_MARK_TITLE = 'Room for the answer'
export const ANSWER_MARK_INFO =
  'The stretch Answer has left empty after its call: play now, on the keys or into the live input. It is as long as the call was. Keep in the Record panel lays what was played here on the field.'

/** How far ahead of the clock a round is begun, so its first note is not late. */
const ROUND_LEAD_SEC = 0.05
/** The ids a call's notes are played under on its voice: far from any key's. */
const CALL_NOTE_BASE = 9000

export function useAnswer(options: UseAnswerOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, storage } = options
  const [settings, setSettings] = useState<AnswerSettings>(() => readAnswer(storage))
  const settingsRef = useRef(settings)
  const [on, setOnState] = useState(false)
  const onRef = useRef(false)
  const [phase, setPhase] = useState<AnswerPhase | null>(null)
  const [round, setRound] = useState(0)
  const [note, setNote] = useState<string | null>(null)
  // Everything of the round that is running, so that it can be called off.
  const timers = useRef(new Set<ReturnType<typeof setTimeout>>())
  const sounding = useRef<{ voice: NoteDevice; ids: Set<number> } | null>(null)
  const stopSound = useRef<(() => void) | null>(null)
  // When the round began on the audio clock, and how long each half of it is.
  const clock = useRef<{ engine: LiveEngine; at: number; lengthSec: number } | null>(null)
  // The answers' stretches of the field since Answer was switched on, for Keep.
  const windows = useRef<Stretch[]>([])
  const moving = useRef(false)
  // What is played while the answer has the floor, for the next call.
  const hearing = useRef<{ at: number; notes: PhraseNote[]; down: Map<number, PhraseNote> } | null>(null)
  const led = useRef<PhraseNote[] | null>(null)

  const later = useCallback((sec: number, run: () => void) => {
    const timer = setTimeout(() => {
      timers.current.delete(timer)
      run()
    }, Math.max(0, sec * 1000))
    timers.current.add(timer)
  }, [])

  const hush = useCallback(() => {
    for (const timer of timers.current) clearTimeout(timer)
    timers.current.clear()
    const now = sounding.current
    if (now) for (const id of now.ids) now.voice.noteOff(id)
    sounding.current = null
    stopSound.current?.()
    stopSound.current = null
  }, [])

  const stop = useCallback(() => {
    hush()
    onRef.current = false
    setOnState(false)
    setPhase(null)
    clock.current = null
    hearing.current = null
    optionsRef.current.marks.set(NO_MARKS)
  }, [hush])

  /** One round: the call, then as long again left empty, then the next. */
  const runRound = useCallback(
    async (engine: LiveEngine, count: number) => {
      const { scale, chord, stroke, load, marks } = optionsRef.current
      const { from, beats, lead } = settingsRef.current
      const lengthSec = answerLengthSec(beats)
      let lifted: CallStroke | null = null
      if (from === 'stroke') {
        lifted = stroke()
        if (!lifted) {
          setNote(ANSWER_NO_STROKE)
          stop()
          return
        }
        if (!(await load(lifted.sampleId).catch(() => null))) {
          setNote(`"${lifted.name}" could not be read, so there is nothing to call with.`)
          stop()
          return
        }
      }
      const voice = from === 'key' ? await engine.callVoice() : null
      // Switched off, or the engine went, while the call was made ready.
      if (!onRef.current || engineRef.current !== engine) return
      const at = engine.context.currentTime + ROUND_LEAD_SEC
      const until = (time: number) => time - engine.context.currentTime
      clock.current = { engine, at, lengthSec }
      setRound(count + 1)
      setPhase('call')
      marks.set(NO_MARKS)
      hearing.current = null

      if (lifted) {
        const sound = lifted
        later(until(at), () => {
          stopSound.current = engine.playCallSound(sound.sampleId, sound.offsetSec, Math.min(lengthSec, sound.durationSec))
        })
      } else if (voice) {
        const answer = lead ? led.current : null
        const call = answer && answer.length > 0 ? answer : callFromKey(scale(), chord() ?? 0, count, lengthSec)
        const ids = new Set<number>()
        sounding.current = { voice, ids }
        call.forEach((one, index) => {
          const id = CALL_NOTE_BASE + index
          later(until(at + one.atSec), () => {
            ids.add(id)
            voice.noteOn(id, midiToFrequency(tuneKey(one.note, optionsRef.current.tuning())), engine.callGain)
          })
          later(until(at + Math.min(lengthSec, one.atSec + one.durationSec)), () => {
            ids.delete(id)
            voice.noteOff(id)
          })
        })
      }

      // The call is over: the same length again is the answer's.
      later(until(at + lengthSec), () => {
        setPhase('answer')
        const place = engine.placeAt(at + lengthSec)
        const playing = engine.engine.transport.state === 'playing'
        moving.current = moving.current || playing
        // While the timeline stands still the answer has no stretch of it: the mark stands at the playhead.
        const room = inLoop({ startSec: place.positionSec, durationSec: lengthSec }, place.loopSec)
        if (playing) windows.current.push(...room)
        marks.set({ gaps: room, notes: [], title: ANSWER_MARK_TITLE, info: ANSWER_MARK_INFO })
        hearing.current = { at: at + lengthSec, notes: [], down: new Map() }
      })
      later(until(at + 2 * lengthSec), () => {
        const heard = hearing.current
        if (heard) led.current = answerAsCall(heard.notes, lengthSec)
        // An answer with nothing in it leaves the call as it was.
        if (led.current?.length === 0) led.current = null
        void runRound(engine, count + 1)
      })
    },
    [engineRef, later, stop],
  )

  /** Switches Answer on or off. Answers whether it is on. */
  const setOn = useCallback(
    (next: boolean): boolean => {
      setNote(null)
      if (!next) {
        stop()
        return false
      }
      if (onRef.current) return true
      const engine = engineRef.current
      if (!engine) {
        setNote('Audio has not started yet: click anywhere on the page once, then switch Answer on again.')
        return false
      }
      if (settingsRef.current.from === 'stroke' && !optionsRef.current.stroke()) {
        setNote(ANSWER_NO_STROKE)
        return false
      }
      onRef.current = true
      setOnState(true)
      windows.current = []
      moving.current = false
      led.current = null
      void runRound(engine, 0)
      return true
    },
    [engineRef, runRound, stop],
  )

  const set = useCallback(
    (change: Partial<AnswerSettings>) => {
      const next = { ...settingsRef.current, ...change }
      settingsRef.current = next
      setSettings(next)
      try {
        storage?.setItem(ANSWER_KEY, JSON.stringify(next))
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [storage],
  )

  /** A key went down or came up: while the answer has the floor it is heard, for the next call. */
  const heard = useCallback((noteNumber: number, down: boolean) => {
    const now = hearing.current
    const running = clock.current
    if (!now || !running) return
    const atSec = running.engine.context.currentTime - now.at
    if (down) {
      const one = { note: noteNumber, atSec, durationSec: 0.2 }
      now.down.set(noteNumber, one)
      now.notes.push(one)
    } else {
      const one = now.down.get(noteNumber)
      if (one) one.durationSec = Math.max(0.05, atSec - one.atSec)
      now.down.delete(noteNumber)
    }
  }, [])

  /**
   * Keeps what was played in answer: Answer is switched off, and what the
   * keys and the live input hold of the stretches left for an answer lands
   * as takes with their strokes. The call is not in it.
   */
  const keepAnswer = useCallback(async (): Promise<KeepOutcome> => {
    const rooms = windows.current
    const filter = moving.current && rooms.length > 0
    stop()
    setNote(null)
    const outcome = await optionsRef.current.keep.keep(undefined, undefined, {
      only: ['keys', 'input'],
      // With the timeline running, only what lies where an answer had the floor; standing still, all that was played.
      shape: (phrase) => (!filter || phrase.layers.some((layer) => meets(layer, rooms)) ? phrase : null),
      label: () => 'Answer',
      nothing: () => ANSWER_NOTHING,
    })
    if (outcome.kept) windows.current = []
    else setNote(outcome.reason)
    return outcome
  }, [stop])

  // The engine went away: the round went with it.
  useEffect(() => {
    if (!started && onRef.current) stop()
  }, [started, stop])
  useEffect(() => hush, [hush])

  const view: AnswerView = useMemo(
    () => ({
      read() {
        const running = clock.current
        if (!running || !onRef.current) return null
        const through = (running.engine.context.currentTime - running.at) / (2 * running.lengthSec)
        return Math.min(1, Math.max(0, through))
      },
    }),
    [],
  )

  return {
    on,
    phase,
    round,
    ...settings,
    lengthSec: answerLengthSec(settings.beats),
    note,
    clearNote: useCallback(() => setNote(null), []),
    setOn,
    set,
    heard,
    keepAnswer,
    view,
  }
}

export type Answer = ReturnType<typeof useAnswer>
