import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { LiveEngine } from '@/audio/live-engine'
import { NOTE_NAMES, TUNED_NOTE_BASE, type ScaleLock } from '@/audio/play-tools'
import { VowelLearner, dynamicsShare } from '@/audio/sing-expression'
import { chopPhrase, type HitBand } from '@/audio/sing-hits'
import { SING_MODES, SingListener, type SingMode, type SungNote } from '@/audio/sing-listener'
import { SING_FEELS, pulledNote, stepWait, sungNote, type SingFeel } from '@/audio/sing-notes'
import type { TakeRecorder } from '@/audio/take-recorder'
import { BEAT_SEC, LOOP_LENGTH_SEC } from '@/audio/tempo'
import type { VoiceSource } from '@/audio/voice-map'
import { vowelEndFrom, vowelFormants, type Formants, type VowelEnd } from '@/audio/vowel'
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
// Beside its notes the voice has a loudness and a vowel. How loud it is sets
// how loud each note plays, and both are handed on as they move, for the
// knobs they were given (`audio/voice-map.ts`).
//
// Nothing is kept here. What the sung notes play runs into Keep's buffer like
// any other playing: Keep in the panel keeps what Sing made, through
// `use-keep.ts`. The voice itself is in no take while it plays the Keys,
// unless it is asked for too (`voice`): the page tells the engine, which
// then holds the microphone out of Keep and records the Keys in its place
// (`LiveEngine.setVoiceOnly`). Sing asks for the live input when it is
// switched on, as Record does; Keep never does.

export { SING_FEELS, SING_MODES, type SingFeel, type SingMode }

/**
 * What a sung note is pulled to: nothing (it sounds where it was sung), the
 * nearest key of the keyboard, or the nearest note of the piece's key.
 */
export type SingPitch = 'free' | 'keys' | 'key'

export const SING_PITCHES: readonly SingPitch[] = ['free', 'keys', 'key']

/** The steps a sung note can wait for, as steps in a beat: none, a beat, half a beat, a quarter of one. */
export const SING_GRIDS: readonly number[] = [0, 1, 2, 4]
/** The steps a hit can be moved to, as steps in a beat. */
export const HIT_GRIDS: readonly number[] = [0, 2, 4]

/** How many steps of the grid a beat has for a hit, as it comes: a quarter of a beat each. */
export const SING_GRID_PER_BEAT = 4

/** What Sing is set to: kept in the browser, not in the piece. Whether it is on is not kept: it asks for the input. */
export interface SingSettings {
  /** Voice: sung notes play the instrument. Hits: mouth sounds become slices of the voice. */
  mode: SingMode
  /** Voice: what each note is pulled to. */
  pitch: SingPitch
  /** Voice: how far each note goes to what it is pulled to, 0 (it stays where it was sung) to 1 (all the way). */
  pull: number
  /** Voice: the step a note waits for, as steps in a beat; 0 for none. */
  grid: number
  /** Hits: the step a kept hit is moved to, as steps in a beat; 0 for none. */
  hitGrid: number
  /** How far a note or a hit goes towards its step, 0 to 1. */
  tight: number
  /** Voice: how readily a turn of the voice is a new note. */
  feel: SingFeel
  /** Voice: how much the loudness of the voice counts in how loud a note plays, 0 (every note the same) to 1. */
  dynamics: number
  /** Voice: sung notes play the instrument. Off, the voice only moves the knobs it was given. */
  notes: boolean
  /** Voice: the voice itself is kept too, as a take beside the notes. Off, its microphone is in no take while it plays the Keys. */
  voice: boolean
  /** The two vowels the voice is placed between: the first is where a knob starts, the second where it ends. */
  vowelFrom: VowelEnd
  vowelTo: VowelEnd
}

export const DEFAULT_SING: SingSettings = {
  mode: 'voice',
  pitch: 'key',
  pull: 1,
  grid: 0,
  hitGrid: SING_GRID_PER_BEAT,
  tight: 1,
  feel: 'even',
  dynamics: 0.5,
  notes: true,
  voice: false,
  vowelFrom: 'oh',
  vowelTo: 'ah',
}

export const SING_KEY = 'ambient-live.sing'

/** The step of a grid of so many steps in a beat, in seconds, at the tempo as it is now; the hits' own with none said. */
export function singGridSec(perBeat: number = SING_GRID_PER_BEAT): number {
  return BEAT_SEC / perBeat
}

const amount = (value: unknown, otherwise: number): number =>
  typeof value === 'number' && Number.isFinite(value) ? Math.max(0, Math.min(1, value)) : otherwise
const oneOf = <T,>(all: readonly T[], value: unknown, otherwise: T): T => (all.includes(value as T) ? (value as T) : otherwise)

/**
 * What was stored, with whatever is missing or wrong as it comes. What was
 * stored before the snap was more than a switch (`snap`) is read as it was
 * meant: on is the piece's key and the grid, off the keys and no grid.
 */
export function readSing(storage: Pick<Storage, 'getItem'> | null): SingSettings {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(SING_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return DEFAULT_SING
    const was = stored as Partial<Record<keyof SingSettings | 'snap', unknown>>
    const snap = typeof was.snap === 'boolean' ? was.snap : null
    return {
      mode: oneOf(SING_MODES, was.mode, DEFAULT_SING.mode),
      pitch: oneOf(SING_PITCHES, was.pitch, snap === false ? 'keys' : DEFAULT_SING.pitch),
      pull: amount(was.pull, DEFAULT_SING.pull),
      grid: oneOf(SING_GRIDS, was.grid, DEFAULT_SING.grid),
      hitGrid: oneOf(HIT_GRIDS, was.hitGrid, snap === false ? 0 : DEFAULT_SING.hitGrid),
      tight: amount(was.tight, DEFAULT_SING.tight),
      feel: oneOf(SING_FEELS, was.feel, DEFAULT_SING.feel),
      dynamics: amount(was.dynamics, DEFAULT_SING.dynamics),
      notes: typeof was.notes === 'boolean' ? was.notes : DEFAULT_SING.notes,
      voice: typeof was.voice === 'boolean' ? was.voice : DEFAULT_SING.voice,
      vowelFrom: vowelEndFrom(was.vowelFrom) ?? DEFAULT_SING.vowelFrom,
      vowelTo: vowelEndFrom(was.vowelTo) ?? DEFAULT_SING.vowelTo,
    }
  } catch {
    return DEFAULT_SING
  }
}

/** Whether what Sing makes is snapped, as the one switch it once was: Voice to the piece's key, Hits to the grid. */
export function singSnap(settings: Pick<SingSettings, 'mode' | 'pitch' | 'hitGrid'>): boolean {
  return settings.mode === 'hits' ? settings.hitGrid > 0 : settings.pitch === 'key'
}

/** A change of what Sing is set to, as it may be asked for: each part is taken if it is one it can be, and left if not. */
export type SingChange = Partial<Omit<SingSettings, 'vowelFrom' | 'vowelTo'>> & {
  vowelFrom?: unknown
  vowelTo?: unknown
  /** The one switch the snap once was: the piece's key or the keys in Voice, the grid or none in Hits. */
  snap?: boolean
}

/** What Sing is set to after a change. */
export function changedSing(now: SingSettings, change: SingChange): SingSettings {
  const mode = oneOf(SING_MODES, change.mode, now.mode)
  const next: SingSettings = {
    mode,
    pitch: oneOf(SING_PITCHES, change.pitch, now.pitch),
    pull: amount(change.pull, now.pull),
    grid: oneOf(SING_GRIDS, change.grid, now.grid),
    hitGrid: oneOf(HIT_GRIDS, change.hitGrid, now.hitGrid),
    tight: amount(change.tight, now.tight),
    feel: oneOf(SING_FEELS, change.feel, now.feel),
    dynamics: amount(change.dynamics, now.dynamics),
    notes: typeof change.notes === 'boolean' ? change.notes : now.notes,
    voice: typeof change.voice === 'boolean' ? change.voice : now.voice,
    vowelFrom: vowelEndFrom(change.vowelFrom) ?? now.vowelFrom,
    vowelTo: vowelEndFrom(change.vowelTo) ?? now.vowelTo,
  }
  // Two ends that are the same vowel move nothing. One end set to the vowel the other has turns the two
  // round: the other takes the vowel this one had. Both set to the same one changes neither.
  if (typeof next.vowelFrom === 'string' && next.vowelFrom === next.vowelTo) {
    const one = change.vowelFrom !== undefined && change.vowelTo === undefined
    const other = change.vowelTo !== undefined && change.vowelFrom === undefined
    if (one && now.vowelFrom !== next.vowelFrom) next.vowelTo = now.vowelFrom
    else if (other && now.vowelTo !== next.vowelTo) next.vowelFrom = now.vowelTo
    else {
      next.vowelFrom = now.vowelFrom
      next.vowelTo = now.vowelTo
    }
  }
  if (typeof change.snap === 'boolean') {
    if (mode === 'hits') {
      if (change.hitGrid === undefined) next.hitGrid = change.snap ? next.hitGrid || SING_GRID_PER_BEAT : 0
    } else if (change.pitch === undefined) {
      next.pitch = change.snap ? 'key' : next.pitch === 'key' ? 'keys' : next.pitch
    }
  }
  return next
}

/** The pitch a sung note plays at: what it is pulled to, as far as it is pulled. */
export function sungPitch(midi: number, settings: Pick<SingSettings, 'pitch' | 'pull'>, scale: ScaleLock): number {
  if (settings.pitch === 'free') return pulledNote(midi, midi, 0)
  return pulledNote(midi, sungNote(midi, settings.pitch === 'key' ? scale : null), settings.pull)
}

/**
 * Whether the voice plays the Keys: Sing listens for a voice, and its notes
 * play the instrument. Voice in the Play block of the Keys says this, and
 * switches it.
 */
export function voicePlays(sing: { on: boolean } & Pick<SingSettings, 'mode' | 'notes'>): boolean {
  return sing.on && sing.mode === 'voice' && sing.notes
}

/**
 * What Keep and Record take while the voice plays the Keys: the Keys alone,
 * the microphone being in no take; the first input without the voice, which
 * is sung into a second device; or, with the voice asked for too (`voice`),
 * the microphone as ever beside the notes.
 */
export type VoiceTakes = 'keys' | 'first' | 'voice'

/**
 * What Keep and Record take while the voice plays the Keys, as the engine
 * has it (`LiveEngine.setVoiceOnly`, `takeSource`). A second device only
 * plays in beside a first, and is the voice's microphone: out of the channel
 * as a voice over, or while the voice is not asked for itself.
 */
export function voiceTakes(voice: boolean, second: { enabled: boolean; voiceOver: boolean }): VoiceTakes {
  if (second.enabled && (!voice || second.voiceOver)) return 'first'
  return voice ? 'voice' : 'keys'
}

/** The channel of Keep that holds what a mode makes. */
export function singChannel(mode: SingMode): KeepChannel {
  return mode === 'voice' ? 'keys' : 'input'
}

/**
 * A note by name: "E♭3". Middle C is C4. A pitch between two keys is named
 * by the nearer one and how far from it, in cents: "E♭3 +20".
 */
export function noteName(pitch: number): string {
  const key = Math.round(pitch)
  const cents = Math.round((pitch - key) * 100)
  const name = `${NOTE_NAMES[((key % 12) + 12) % 12]}${Math.floor(key / 12) - 1}`
  return cents === 0 ? name : `${name} ${cents > 0 ? '+' : '−'}${Math.abs(cents)}`
}

/** What Sing has heard lately, as the agent is told of it. */
export interface SingHeard {
  /**
   * The notes sung, oldest first: how long ago each began, how long it
   * lasted (null while it sounds), and how loud the voice was as it began
   * (0 to 1 of the range it has sung in).
   */
  notes: readonly { pitch: number; name: string; agoSec: number; durationSec: number | null; loud: number }[]
  /** The hits heard, oldest first. */
  hits: readonly { band: HitBand; agoSec: number }[]
  /** How loud the voice is now, 0 (none) to 1 (as loud as it has been). */
  loudness: number
  /** Where the vowel stands between the two ends, 0 to 1; null before one was heard. */
  vowel: number | null
  /** The sound of the mouth now, as its two lowest formants in Hz; null while no vowel is sung. */
  formants: Formants | null
}

/** What Learn is doing: waiting for the first vowel, for the second, or nothing. */
export type SingLearning = 'from' | 'to' | null

/** How often Learn looks at the mouth, in seconds. */
const LEARN_EVERY_SEC = 0.05
/** A wait shorter than this is not worth a timer: the note plays at once. */
const WAIT_LEAST_SEC = 0.004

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
  /**
   * A sung note plays the instrument, and lets go of it. `id` names the note
   * until it is let go; it sounds at `pitch` (a MIDI number, which may lie
   * between two keys) at `share` of a key press's level.
   */
  noteOn: (id: number, share: number, pitch: number) => void
  noteOff: (id: number) => void
  /** How loud the voice is, or where its vowel stands, has moved: 0 to 1. */
  onExpression?: (source: VoiceSource, value: number) => void
  keep: Pick<Keep, 'keep' | 'source' | 'setSource'>
}

/**
 * The name a sung note is played under. One that stands on a key has the
 * key's own, so it shares its voice with that key held down or latched, as
 * every note the app plays does. One between two keys has no key to share
 * with: its name is one no key has, and no other sung note that still sounds.
 */
function sungName(sung: SungNote): number {
  return Number.isInteger(sung.pitch) ? sung.pitch : TUNED_NOTE_BASE + (sung.id % 100000)
}

/** A sung note that plays or waits to. */
interface Playing {
  /** What it is played under (`sungName`). */
  name: number
  /** How long it was held back for its step. */
  waitMs: number
  /** When it sounds, or sounded, on the audio clock, in seconds. */
  atSec: number
  /** What it waits on until it sounds; null once it does. */
  timer: ReturnType<typeof setTimeout> | null
  /** What its end waits on once the voice let go of it. */
  off: ReturnType<typeof setTimeout> | null
}

/** Two notes that would sound this close together were sung into one step: the later one is the step's. */
const SAME_STEP_SEC = 0.03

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
  // The sung notes that play or wait to, by the number the listener gave each.
  const playing = useRef(new Map<number, Playing>())
  const [learning, setLearning] = useState<SingLearning>(null)
  const learner = useRef<{ timer: ReturnType<typeof setInterval>; learner: VowelLearner } | null>(null)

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

  /**
   * How long a note that was just found waits before it sounds, in seconds:
   * with a grid on and the piece playing, until the step it was sung ahead of.
   */
  const waitFor = useCallback((engine: LiveEngine, listener: SingListener, sung: SungNote): number => {
    const { grid, tight } = settingsRef.current
    // A piece that stands still has no step to wait for.
    if (grid <= 0 || tight <= 0 || engine.engine.transport.state !== 'playing') return 0
    // The steps are the timeline's, and it runs at the tape's speed: a second of the voice is `rate` of its.
    const rate = engine.speed
    if (!(rate > 0) || !Number.isFinite(rate)) return 0
    const { context } = engine
    const latency = Math.max(0, optionsRef.current.inputLatencySec())
    const nowSec = engine.placeAt(context.currentTime).positionSec
    // How long ago it was sung: since its first frame came in, and the way in before that.
    const sinceSung = context.currentTime - sung.fromFrame / context.sampleRate + latency
    const wait = stepWait({
      sungSec: nowSec - sinceSung * rate,
      nowSec,
      earlierSec: (listener.lagSec + latency) * rate,
      gridSec: singGridSec(grid),
      amount: tight,
    })
    return wait / rate
  }, [])

  /** The listener of an engine, made on first use and kept while that engine is. */
  const listenerOf = useCallback(
    (engine: LiveEngine): SingListener => {
      if (listenerRef.current?.engine === engine) return listenerRef.current.listener
      const listener: SingListener = new SingListener({
        sampleRate: engine.context.sampleRate,
        snap: (midi) => sungPitch(midi, settingsRef.current, optionsRef.current.scale),
        onNoteOn: (sung) => {
          const { notes, dynamics } = settingsRef.current
          // The voice only moves its knobs: the note is drawn and not played.
          if (!notes) return
          sungAt.current = performance.now()
          const name = sungName(sung)
          const share = dynamicsShare(sung.loud, dynamics)
          const waitSec = waitFor(engine, listener, sung)
          const waitMs = waitSec < WAIT_LEAST_SEC ? 0 : waitSec * 1000
          const held: Playing = { name, waitMs, atSec: engine.context.currentTime + waitMs / 1000, timer: null, off: null }
          // A voice sings one note at a time. A note that still waits for the step this one lands on was
          // sung into the same step: it never sounds, and this one is the step's.
          for (const [id, was] of playing.current) {
            if (was.timer === null || was.atSec < held.atSec - SAME_STEP_SEC) continue
            clearTimeout(was.timer)
            if (was.off !== null) clearTimeout(was.off)
            playing.current.delete(id)
          }
          const strike = () => {
            held.timer = null
            // A note the voice let go of rings on for as long as it waited, and ends as the next one
            // begins; so does one under the same name, whose end would take this note with it.
            for (const [id, was] of playing.current) {
              if (was === held || was.timer !== null) continue
              if (was.off === null && was.name !== name) continue
              if (was.off !== null) clearTimeout(was.off)
              playing.current.delete(id)
              optionsRef.current.noteOff(was.name)
            }
            optionsRef.current.noteOn(name, share, sung.pitch)
          }
          playing.current.set(sung.id, held)
          if (waitMs > 0) held.timer = setTimeout(strike, waitMs)
          else strike()
        },
        onNoteOff: (sung) => {
          const held = playing.current.get(sung.id)
          if (!held) return
          const end = () => {
            // Ended already, as the note after it began.
            if (playing.current.get(sung.id) !== held) return
            playing.current.delete(sung.id)
            optionsRef.current.noteOff(held.name)
          }
          // A note that waited for its step is as long as it was sung: it ends as much later.
          if (held.waitMs > 0) held.off = setTimeout(end, held.waitMs)
          else end()
        },
        nowFrame: () => engine.context.currentTime * engine.context.sampleRate,
        vowelEnds: () => [vowelFormants(settingsRef.current.vowelFrom), vowelFormants(settingsRef.current.vowelTo)],
        onExpression: (now) => {
          const say = optionsRef.current.onExpression
          if (!say) return
          say('loudness', now.loudness)
          if (now.vowel !== null) say('vowel', now.vowel)
        },
      })
      listener.setMode(settingsRef.current.mode)
      listener.setFeel(settingsRef.current.feel)
      listenerRef.current = { engine, listener }
      return listener
    },
    [waitFor],
  )

  /** Lets go of every sung note at once: one that still waits for its step never sounds. */
  const letGo = useCallback(() => {
    for (const held of playing.current.values()) {
      if (held.off !== null) clearTimeout(held.off)
      if (held.timer !== null) clearTimeout(held.timer)
      else optionsRef.current.noteOff(held.name)
    }
    playing.current.clear()
  }, [])

  const endLearning = useCallback(() => {
    if (learner.current) clearInterval(learner.current.timer)
    learner.current = null
    setLearning(null)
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
    // What still sounds or waits is let go now, whatever step it waited for.
    letGo()
    endLearning()
    onRef.current = false
    setOnState(false)
  }, [endLearning, letGo])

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

  /**
   * Changes what Sing is set to: any of its parts, each taken if it is one
   * it can be. A change of what a note is (the mode, the feel, whether notes
   * play) lets go of the note that sounds; the rest holds from the next note.
   */
  const change = useCallback(
    (asked: SingChange) => {
      const was = settingsRef.current
      const next = changedSing(was, asked)
      if ((Object.keys(next) as (keyof SingSettings)[]).every((key) => Object.is(next[key], was[key]))) return
      store(next)
      const listener = listenerRef.current?.listener
      if (next.mode !== was.mode) {
        listener?.setMode(next.mode)
        if (onRef.current) heardByKeep(next.mode)
        // Learn listens to a sung vowel: hits have none.
        if (next.mode !== 'voice') endLearning()
      }
      if (next.feel !== was.feel) listener?.setFeel(next.feel)
      // The listener ends the note it hears, and one that still waits for its step goes with it.
      if (next.mode !== was.mode || next.feel !== was.feel || (was.notes && !next.notes)) letGo()
    },
    [endLearning, heardByKeep, letGo, store],
  )
  /**
   * The voice plays the Keys, or stops: Voice in the Play block. On is Sing
   * listening for a voice with its notes playing, whatever it was set to
   * hear before; off stops the listening, as Sing's own switch does.
   * Answers whether the voice plays.
   */
  const play = useCallback(
    async (next: boolean): Promise<boolean> => {
      if (!next) return setOn(false)
      change({ mode: 'voice', notes: true })
      return setOn(true)
    },
    [change, setOn],
  )
  const setMode = useCallback((mode: SingMode) => change({ mode }), [change])
  const setSnap = useCallback((snap: boolean) => change({ snap }), [change])
  const setVoice = useCallback((voice: boolean) => change({ voice }), [change])

  /**
   * Learns the two ends of the vowel from the voice: hold one vowel, then
   * the other, and each is taken as it is held. Sing has to be listening.
   * Answers whether it began.
   */
  const learn = useCallback((): boolean => {
    const listener = hearing.current?.listener
    if (!listener || settingsRef.current.mode !== 'voice') {
      setNote('Learn listens to your voice: switch Sing on, set to Voice, then press Learn and hold one vowel, then the other.')
      return false
    }
    setNote(null)
    if (learner.current) clearInterval(learner.current.timer)
    const learning = new VowelLearner(LEARN_EVERY_SEC)
    const timer = setInterval(() => {
      const before = learning.step
      const step = learning.push(listener.vowelSung)
      if (step === before) return
      if (step === 'to') {
        setLearning('to')
        return
      }
      const { from, to } = learning.ends
      if (step === 'done' && from && to) change({ vowelFrom: from, vowelTo: to })
      else setNote('Learn heard no vowel held long enough: sing a vowel on one note for a moment, then another, and it takes each as it is held.')
      endLearning()
    }, LEARN_EVERY_SEC * 1000)
    learner.current = { timer, learner: learning }
    setLearning('from')
    return true
  }, [change, endLearning])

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

  // While the voice plays the Keys and was not asked for itself, its microphone is in no take: the engine is told.
  const voiceOnly = voicePlays({ on, mode: settings.mode, notes: settings.notes }) && !settings.voice
  useEffect(() => {
    if (started) engineRef.current?.setVoiceOnly(voiceOnly)
  }, [engineRef, started, voiceOnly])

  /**
   * Keeps what was sung. Voice: the notes as the instrument played them, each
   * section a take, and with `voice` on the voice itself beside it. Hits: each
   * section of the input chopped to its hits, a take of slices.
   */
  const keepSung = useCallback(async (): Promise<KeepOutcome> => {
    const { keep } = optionsRef.current
    const { mode, hitGrid, tight, voice } = settingsRef.current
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
    const gridSec = hitGrid > 0 ? singGridSec(hitGrid) : null
    return keep.keep(undefined, undefined, {
      only: ['input'],
      shape: (phrase, from) => (from === 'input' ? (chopPhrase(phrase, gridSec, tight)?.phrase ?? null) : phrase),
      label: () => 'Hits',
      nothing: (window) => `No hits were heard in the last ${window} seconds.`,
    })
  }, [])

  /**
   * How long after it was sung a note the voice plays is heard: the notes a
   * sung line plays are struck once its pitch has settled and the capture
   * has come in. A take of what the voice plays is placed by it. 0 until
   * Sing has listened once.
   */
  const lagSec = useCallback((): number => {
    const listener = listenerRef.current?.listener
    if (!listener) return 0
    // Before a note has been measured, as it is expected to be: a recording may begin ahead of the first note,
    // and is laid by one number from its first layer to its last.
    return (listener.lagSec || listener.expectedLagSec) + Math.max(0, optionsRef.current.inputLatencySec())
  }, [])

  /**
   * How much earlier than it sounded a section of a channel lands: the notes
   * a sung line played sounded that much after the line itself was sung.
   */
  const earlierSec = useCallback(
    (from: KeepChannel): number => {
      if (from !== 'keys') return 0
      // Only while something sung can still be in the buffer.
      if (performance.now() - sungAt.current > LOOP_LENGTH_SEC * 1000) return 0
      return lagSec()
    },
    [lagSec],
  )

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
    if (!now) return { notes: [], hits: [], loudness: 0, vowel: null, formants: null }
    const { listener, nowFrame, sampleRate } = now
    const ago = (frame: number) => Math.max(0, (nowFrame - frame) / sampleRate)
    return {
      notes: listener.notes.map((sung) => ({
        pitch: sung.pitch,
        name: noteName(sung.pitch),
        agoSec: ago(sung.fromFrame),
        durationSec: sung.toFrame === null ? null : (sung.toFrame - sung.fromFrame) / sampleRate,
        loud: sung.loud,
      })),
      hits: listener.hits.map((hit) => ({ band: hit.band, agoSec: ago(hit.frame) })),
      loudness: listener.expression.loudness,
      vowel: listener.expression.vowel,
      formants: listener.vowelSung,
    }
  }, [view])

  return {
    on,
    busy,
    ...settings,
    /** The one switch the snap once was: Voice to the piece's key, Hits to the grid. */
    snap: singSnap(settings),
    /** The voice plays the Keys. */
    plays: voicePlays({ on, mode: settings.mode, notes: settings.notes }),
    learning,
    note,
    clearNote: useCallback(() => setNote(null), []),
    /** Says something where Sing says why it did not do what was asked. */
    say: useCallback((said: string) => setNote(said), []),
    setOn,
    play,
    change,
    setMode,
    setSnap,
    setVoice,
    learn,
    cancelLearn: endLearning,
    keepSung,
    lagSec,
    earlierSec,
    view,
    heard,
  }
}

export type Sing = ReturnType<typeof useSing>
