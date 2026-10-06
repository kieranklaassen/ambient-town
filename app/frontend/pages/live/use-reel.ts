import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import type { LiveEngine, ModeSource } from '@/audio/live-engine'
import { voicePhraseKept } from '@/audio/record-voice'
import {
  REEL_BLOCK,
  REEL_MAX_SEC,
  clampReelSpeed,
  movingBlocks,
  renderReelPath,
  softenReelEnds,
  type ReelPass,
} from '@/audio/reel'
import type { ReelPlayer } from '@/audio/reel-player'
import {
  SHADOW_AFTER_DEFAULT,
  SHADOW_KINDS,
  SHADOW_MAX_SEC,
  clampShadowAfter,
  renderShadow,
  shadowOf,
  shadowTiming,
  soundingSpan,
  sounds,
  type ShadowKind,
} from '@/audio/shadow'
import type { TakeRecorder } from '@/audio/take-recorder'
import { LOOP_LENGTH_SEC } from '@/audio/tempo'
import type { BroughtPhrase, Keep, KeepOutcome } from './use-keep'
import { createValueStore, type ReadableValue } from './value-store'

// Tape: a reel in the Record panel. What sounds on the live input, the keys
// or the piece's own output is recorded onto it; while it plays, the speed
// is the hand's, and pitch follows speed as on a machine.
//
//   input / keys / piece ──→ the reel's ear ──→ the reel
//   the reel ──→ head (speed, wobble, either way) ──→ master
//                  └→ the path of the head ──→ Keep reads it again offline
//
// Shadow, inside it: what is played comes back a few seconds later, made
// slower, backwards or lower, and keeps coming back as the playing goes on.
//
//   input / keys ──→ the shadow's ear ──→ a stretch at a time ──→ its shadow ──→ master
//
// Nothing of either is in the piece: the reel, the speed and the shadow are
// gone when the page is. What is kept is rendered sound, a take with its
// stroke, through Keep (`use-keep.ts`).

/** What the reel can be recorded from. */
export const TAPE_SOURCES: readonly ModeSource[] = ['input', 'keys', 'piece']
export const TAPE_SOURCE_LABELS: Record<ModeSource, string> = { input: 'Input', keys: 'Keys', piece: 'Piece' }
/** What Keep keeps here: the pass of the reel that was heard, the line played under the shadow, its shadow, or those two. */
export type TapeKeeps = 'reel' | 'line' | 'shadow' | 'both'
export const TAPE_KEEPS: readonly TapeKeeps[] = ['reel', 'line', 'shadow', 'both']
export const TAPE_KEEPS_LABELS: Record<TapeKeeps, string> = { reel: 'Reel', line: 'Line', shadow: 'Shadow', both: 'Both' }

export interface TapeSettings {
  from: ModeSource
  /** The next recording is made with the reel running at double speed: played at normal speed it is slow and low. */
  fast: boolean
  /** 0 to 1. */
  wobble: number
  /** Seconds. */
  after: number
  kind: ShadowKind
  keeps: TapeKeeps
}

export const DEFAULT_TAPE: TapeSettings = { from: 'keys', fast: false, wobble: 0, after: SHADOW_AFTER_DEFAULT, kind: 'half', keeps: 'reel' }
export const TAPE_KEY = 'ambient-live.tape'
/** The shortest reel worth having, in seconds. */
export const TAPE_MIN_SEC = 0.2
/** How much of the line is kept ahead of its first sound and after its last. */
export const TAPE_LINE_LEAD_SEC = 0.02
export const TAPE_LINE_TAIL_SEC = 0.05
/** Frames in a chunk of the shadow's ear: a shadow begins soon after its stretch ends. */
export const SHADOW_CHUNK_FRAMES = 1024

export function readTape(storage: Pick<Storage, 'getItem'> | null): TapeSettings {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(TAPE_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return DEFAULT_TAPE
    const { from, fast, wobble, after, kind, keeps } = stored as Partial<Record<keyof TapeSettings, unknown>>
    return {
      from: TAPE_SOURCES.includes(from as ModeSource) ? (from as ModeSource) : DEFAULT_TAPE.from,
      fast: typeof fast === 'boolean' ? fast : DEFAULT_TAPE.fast,
      wobble: typeof wobble === 'number' && Number.isFinite(wobble) ? Math.min(1, Math.max(0, wobble)) : DEFAULT_TAPE.wobble,
      after: clampShadowAfter(after),
      kind: SHADOW_KINDS.includes(kind as ShadowKind) ? (kind as ShadowKind) : DEFAULT_TAPE.kind,
      keeps: TAPE_KEEPS.includes(keeps as TapeKeeps) ? (keeps as TapeKeeps) : DEFAULT_TAPE.keeps,
    }
  } catch {
    return DEFAULT_TAPE
  }
}

/** The reel as the panel names it. */
export interface TapeReel {
  durationSec: number
  /** Recorded with the reel running at double speed. */
  fast: boolean
}

/** What the panel draws from, read once a frame. */
export interface TapeView {
  read(): {
    /** How long the reel is at normal speed, in seconds; 0 with none. */
    reelSec: number
    /** Where the head is in it, in seconds from its start. */
    headSec: number
    /** How long the recording being made is so far. */
    recordingSec: number
  }
}

type Place = { positionSec: number; loopSec: number | null }

interface UseReelOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** Makes sure there is a live input to record; false when there is none to be had. */
  ensureInput: () => Promise<boolean>
  /** What to say when there is none, for the thing that asked (`Tape`, `Shadow`) and the press to make again. */
  inputRefusal: (what: string, again: string) => string
  keep: Pick<Keep, 'keep'>
}

export const TAPE_NO_REEL = 'The reel is empty: press Rec, play or sing, and press it again.'
export const TAPE_NOTHING = 'Nothing was played from the reel: press Play, move the speed if you like, then Keep.'
export const SHADOW_NOTHING = 'Nothing was played under the shadow: switch Shadow on, play, then Keep.'
export const SHADOW_NEEDS_PLAYING = 'Shadow follows what is played: set From to Input or Keys, then switch Shadow on again.'
const NO_AUDIO = 'Audio has not started yet: click anywhere on the page once, then try again.'

export function useReel(options: UseReelOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, storage } = options
  const [settings, setSettings] = useState<TapeSettings>(() => readTape(storage))
  const settingsRef = useRef(settings)
  const [recording, setRecordingState] = useState(false)
  const recordingRef = useRef(false)
  const [playing, setPlayingState] = useState(false)
  const playingRef = useRef(false)
  const [reel, setReel] = useState<TapeReel | null>(null)
  const reelRef = useRef<{ audio: PlanarAudio; fast: boolean } | null>(null)
  const [busy, setBusy] = useState(false)
  const [shadow, setShadowState] = useState(false)
  const shadowRef = useRef(false)
  const [note, setNote] = useState<string | null>(null)
  // The speed the hand asks for: it moves with every drag, so only what draws it listens.
  const [speed] = useState(() => createValueStore(1))
  const deck = useRef<{ engine: LiveEngine; player: ReelPlayer; ear: TakeRecorder } | null>(null)
  // The recording being made: the frame it began on, and what stops it at the reel's end.
  const take = useRef<{ fromFrame: number; fast: boolean; timer: ReturnType<typeof setTimeout> } | null>(null)
  // The pass being played or last played: where the playhead was as it began, on which frame.
  const passPlace = useRef<{ place: Place; frame: number } | null>(null)
  const lastPass = useRef<{ pass: ReelPass; place: Place; frame: number; reel: PlanarAudio } | null>(null)
  // The shadow at work: its ear, where its line begins, and the stretches made so far.
  const shade = useRef<{
    engine: LiveEngine
    ear: TakeRecorder
    leave: () => void
    out: GainNode
    /** The frame the line begins on; null until the first chunk. */
    origin: number | null
    /** Stretches whose shadow has been made. */
    done: number
    /** Where the playhead was as each stretch began. */
    places: Place[]
    sources: Set<AudioBufferSourceNode>
  } | null>(null)

  const store = useCallback(
    (next: TapeSettings) => {
      settingsRef.current = next
      setSettings(next)
      try {
        storage?.setItem(TAPE_KEY, JSON.stringify(next))
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [storage],
  )

  /** The reel's head and ear, made on first use. */
  const deckOf = useCallback(
    async (engine: LiveEngine) => {
      if (deck.current?.engine === engine) return deck.current
      const [player, ear] = await Promise.all([engine.reelHead('tape'), engine.modeEar('reel')])
      if (engineRef.current !== engine) return null
      deck.current = { engine, player, ear }
      return deck.current
    },
    [engineRef],
  )

  /** How fast the head runs over the reel for a speed the hand asks: a reel recorded fast is twice as long. */
  const ratio = useCallback((asked: number) => asked / (reelRef.current?.fast ? 2 : 1), [])

  /** Stops the reel. The pass that was heard stays in hand for Keep. */
  const stopPlaying = useCallback(async (): Promise<void> => {
    const now = deck.current
    if (!now || !playingRef.current) return
    playingRef.current = false
    setPlayingState(false)
    const began = passPlace.current
    const audio = reelRef.current?.audio
    const pass = await now.player.stop()
    if (pass && began && audio) lastPass.current = { pass, place: began.place, frame: began.frame, reel: audio }
  }, [])

  /** Ends the recording: what sounded becomes the reel. */
  const finishRecording = useCallback(async (): Promise<boolean> => {
    const now = deck.current
    const made = take.current
    if (!now || !made || !recordingRef.current) return false
    clearTimeout(made.timer)
    take.current = null
    recordingRef.current = false
    setRecordingState(false)
    setBusy(true)
    try {
      const end = await now.ear.stop()
      now.engine.setModeSource('reel', null)
      const most = Math.round(REEL_MAX_SEC * now.ear.sampleRate)
      const from = Math.max(made.fromFrame, now.ear.firstFrame ?? made.fromFrame)
      const channels = now.ear.slice(from, Math.min(end, from + most))
      now.ear.release(end)
      const frames = channels[0]?.length ?? 0
      if (frames < TAPE_MIN_SEC * now.ear.sampleRate || !sounds(channels)) {
        setNote(`Nothing sounded on ${TAPE_SOURCE_LABELS[settingsRef.current.from]} while the reel recorded, so the reel is as it was.`)
        return false
      }
      const audio = softenReelEnds({ sampleRate: now.ear.sampleRate, channels })
      reelRef.current = { audio, fast: made.fast }
      lastPass.current = null
      now.player.load(audio, true)
      // At normal speed a reel recorded fast lasts twice as long.
      setReel({ durationSec: (frames / audio.sampleRate) * (made.fast ? 2 : 1), fast: made.fast })
      return true
    } catch (failure) {
      setNote(failure instanceof Error ? failure.message : String(failure))
      return false
    } finally {
      setBusy(false)
    }
  }, [])

  /**
   * Rec: records what sounds on the source onto the reel, until it is
   * pressed again or the reel is full. A reel that plays is stopped first.
   * Answers whether it is recording.
   */
  const record = useCallback(
    async (on: boolean): Promise<boolean> => {
      setNote(null)
      if (!on) {
        await finishRecording()
        return false
      }
      if (recordingRef.current) return true
      const engine = engineRef.current
      if (!engine) {
        setNote(NO_AUDIO)
        return false
      }
      setBusy(true)
      try {
        const { from, fast } = settingsRef.current
        if (from === 'input') {
          let open = false
          try {
            open = await optionsRef.current.ensureInput()
          } catch (failure) {
            setNote(failure instanceof Error ? failure.message : String(failure))
            return false
          }
          if (!open) {
            setNote(optionsRef.current.inputRefusal('Tape records the live input here.', 'press Rec again'))
            return false
          }
        }
        const now = await deckOf(engine)
        if (!now) return false
        if (recordingRef.current) return true
        await stopPlaying()
        engine.setModeSource('reel', from)
        now.ear.start()
        const fromFrame = Math.round(engine.context.currentTime * engine.context.sampleRate)
        take.current = {
          fromFrame,
          fast,
          // The reel is full: the recording ends there.
          timer: setTimeout(() => void finishRecording(), REEL_MAX_SEC * 1000),
        }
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
    [deckOf, engineRef, finishRecording, stopPlaying],
  )

  /** Play: the reel runs from where its head stands, round and round, until it is stopped. Answers whether it plays. */
  const play = useCallback(
    async (on: boolean): Promise<boolean> => {
      setNote(null)
      if (!on) {
        await stopPlaying()
        return false
      }
      if (playingRef.current) return true
      if (recordingRef.current) await finishRecording()
      const now = deck.current
      const loaded = reelRef.current
      if (!now || !loaded) {
        setNote(engineRef.current ? TAPE_NO_REEL : NO_AUDIO)
        return false
      }
      const { context } = now.engine
      passPlace.current = { place: now.engine.placeAt(context.currentTime), frame: Math.round(context.currentTime * context.sampleRate) }
      lastPass.current = null
      // Never more than one pass of the loop in hand: what Keep lays down comes round once.
      now.player.play(now.player.head, ratio(speed.get()), settingsRef.current.wobble, LOOP_LENGTH_SEC)
      playingRef.current = true
      setPlayingState(true)
      return true
    },
    [engineRef, finishRecording, ratio, speed, stopPlaying],
  )

  /** The speed the hand asks for, from twice backwards to twice forwards: the reel glides to it. */
  const setSpeed = useCallback(
    (asked: number) => {
      const next = clampReelSpeed(asked)
      speed.set(next)
      if (playingRef.current) deck.current?.player.set({ speed: ratio(next) })
    },
    [ratio, speed],
  )

  /** Half, Normal, Double: how fast, in the direction the reel already runs. */
  const setPace = useCallback((pace: number) => setSpeed((speed.get() < 0 ? -1 : 1) * Math.abs(pace)), [setSpeed, speed])

  /** Reverse: the reel runs the other way at the speed it has. */
  const reverse = useCallback(() => setSpeed(-speed.get()), [setSpeed, speed])

  const setWobble = useCallback(
    (wobble: number) => {
      const next = Number.isFinite(wobble) ? Math.min(1, Math.max(0, wobble)) : settingsRef.current.wobble
      store({ ...settingsRef.current, wobble: next })
      if (playingRef.current) deck.current?.player.set({ wobble: next })
    },
    [store],
  )

  const setFast = useCallback((fast: boolean) => store({ ...settingsRef.current, fast }), [store])
  const setKeeps = useCallback((keeps: TapeKeeps) => store({ ...settingsRef.current, keeps }), [store])

  // Shadow ---------------------------------------------------------------------------

  /** Lets go of the shadow: its ear hears nothing, and what still sounds of it fades. */
  const dropShadow = useCallback(() => {
    const now = shade.current
    shade.current = null
    shadowRef.current = false
    setShadowState(false)
    if (!now) return
    now.leave()
    now.engine.setModeSource('shadow', null)
    void now.ear.stop().catch(() => {})
    const { context } = now.engine
    now.out.gain.setValueAtTime(now.out.gain.value, context.currentTime)
    now.out.gain.linearRampToValueAtTime(0, context.currentTime + 0.05)
    const sources = [...now.sources]
    setTimeout(() => {
      for (const source of sources) {
        try {
          source.stop()
        } catch {
          // Already over.
        }
      }
      now.out.disconnect()
    }, 80)
  }, [])

  /** The line begins afresh from the next chunk: what was held of it is let go. */
  const freshLine = useCallback(() => {
    const now = shade.current
    if (!now) return
    now.origin = null
    now.done = 0
    now.places = []
    now.ear.release(now.ear.endFrame)
  }, [])

  /** A chunk of the line came in: the stretches that are over by now get their shadows. */
  const heard = useCallback((startFrame: number) => {
    const now = shade.current
    if (!now) return
    const { context } = now.engine
    const rate = context.sampleRate
    const { after, kind } = settingsRef.current
    const { stretch, lag } = shadowTiming(after, rate)
    if (now.origin === null) now.origin = startFrame
    const end = now.ear.endFrame
    // Where the playhead is as each stretch begins.
    while (now.places.length * stretch <= end - now.origin) {
      now.places.push(now.engine.placeAt((now.origin + now.places.length * stretch) / rate))
    }
    while (now.origin + (now.done + 1) * stretch <= end) {
      const from = now.origin + now.done * stretch
      const cut = now.ear.slice(from, from + stretch)
      now.done += 1
      if (!sounds(cut)) continue
      const made = shadowOf(cut, kind, rate)
      const buffer = context.createBuffer(made.length, made[0]!.length, rate)
      made.forEach((channel, index) => buffer.getChannelData(index).set(channel))
      const source = context.createBufferSource()
      source.buffer = buffer
      source.connect(now.out)
      const at = (from + stretch + lag) / rate
      const late = Math.max(0, context.currentTime - at)
      source.start(Math.max(at, context.currentTime), late)
      now.sources.add(source)
      source.onended = () => {
        now.sources.delete(source)
        source.disconnect()
      }
    }
    // The line is as long as it may be kept: its oldest stretch falls away.
    while (end - now.origin > SHADOW_MAX_SEC * rate + stretch) {
      now.origin += stretch
      now.done = Math.max(0, now.done - 1)
      now.places.shift()
      now.ear.release(now.origin)
    }
  }, [])

  /**
   * Shadow: what is played on the source comes back After seconds later,
   * made over. Answers whether it is on.
   */
  const setShadow = useCallback(
    async (on: boolean): Promise<boolean> => {
      setNote(null)
      if (!on) {
        dropShadow()
        return false
      }
      if (shadowRef.current) return true
      const engine = engineRef.current
      if (!engine) {
        setNote(NO_AUDIO)
        return false
      }
      const { from } = settingsRef.current
      if (from === 'piece') {
        setNote(SHADOW_NEEDS_PLAYING)
        return false
      }
      setBusy(true)
      try {
        if (from === 'input') {
          let open = false
          try {
            open = await optionsRef.current.ensureInput()
          } catch (failure) {
            setNote(failure instanceof Error ? failure.message : String(failure))
            return false
          }
          if (!open) {
            setNote(optionsRef.current.inputRefusal('Shadow follows the live input here.', 'switch Shadow on again'))
            return false
          }
        }
        const ear = await engine.modeEar('shadow', { chunkFrames: SHADOW_CHUNK_FRAMES })
        if (engineRef.current !== engine) return false
        if (shadowRef.current) return true
        const out = engine.context.createGain()
        out.connect(engine.engine.master.input)
        const leave = ear.onChunk((chunk) => heard(chunk.startFrame))
        shade.current = { engine, ear, leave, out, origin: null, done: 0, places: [], sources: new Set() }
        engine.setModeSource('shadow', from)
        ear.start()
        shadowRef.current = true
        setShadowState(true)
        // Keep is for the shadow now, unless it was already set for a part of it.
        if (settingsRef.current.keeps === 'reel') store({ ...settingsRef.current, keeps: 'both' })
        return true
      } catch (failure) {
        setNote(failure instanceof Error ? failure.message : String(failure))
        return false
      } finally {
        setBusy(false)
      }
    },
    [dropShadow, engineRef, heard, store],
  )

  /** After and the kind of shadow: either begins the line afresh, so that what is kept is what was heard. */
  const setAfter = useCallback(
    (after: number) => {
      const next = clampShadowAfter(after)
      if (next === settingsRef.current.after) return
      store({ ...settingsRef.current, after: next })
      freshLine()
    },
    [freshLine, store],
  )
  const setKind = useCallback(
    (kind: ShadowKind) => {
      if (kind === settingsRef.current.kind) return
      store({ ...settingsRef.current, kind })
      freshLine()
    },
    [freshLine, store],
  )

  /** Where the reel is recorded from, and what the shadow follows. */
  const setFrom = useCallback(
    (from: ModeSource) => {
      if (from === settingsRef.current.from) return
      store({ ...settingsRef.current, from })
      // A recording goes on from what it began on; the shadow follows the new source, or stops where it has none.
      const now = shade.current
      if (!now) return
      if (from === 'piece') {
        dropShadow()
        setNote(SHADOW_NEEDS_PLAYING)
        return
      }
      now.engine.setModeSource('shadow', from)
      freshLine()
    },
    [dropShadow, freshLine, store],
  )

  // Keep --------------------------------------------------------------------------------

  /** The pass of the reel that was heard, read again offline: one phrase, or none. */
  const reelPhrases = useCallback(async (): Promise<BroughtPhrase[]> => {
    await stopPlaying()
    const held = lastPass.current
    if (!held) return []
    const moved = movingBlocks(held.pass.positions)
    if (!moved) return []
    const rate = held.reel.sampleRate
    const channels = renderReelPath(held.reel.channels, held.pass.positions, true, 2, moved.from, moved.to)
    const fromFrame = held.pass.frame + moved.from * REEL_BLOCK
    const durationSec = (channels[0]?.length ?? 0) / rate
    lastPass.current = null
    return [
      {
        ...voicePhraseKept(
          { audio: { sampleRate: rate, channels }, fromFrame, durationSec },
          held.place.positionSec + (fromFrame - held.frame) / rate,
          held.place.loopSec,
        ),
        label: 'Tape',
      },
    ]
  }, [stopPlaying])

  /** The line played under the shadow, the shadow as it sounded, or both: each its own phrase. */
  const shadowPhrases = useCallback(
    async (what: 'line' | 'shadow' | 'both'): Promise<BroughtPhrase[]> => {
      const now = shade.current
      if (!now || now.origin === null) return []
      const rate = now.engine.context.sampleRate
      const { after, kind } = settingsRef.current
      const { stretch } = shadowTiming(after, rate)
      const origin = now.origin
      const places = [...now.places]
      const end = await now.ear.flush()
      const whole = now.ear.slice(origin, end)
      /** Where the playhead was on a frame of the line: by the stretch it lies in, counted on past the last one known. */
      const placeOf = (frame: number): Place | null => {
        if (places.length === 0) return null
        // With the transport standing still the playhead says nothing of when: time is counted on from where it stood, so the shadow lies After behind its line as it sounded.
        const first = places[0]!
        if (places.every((place) => Math.abs(place.positionSec - first.positionSec) < 0.001)) {
          return { positionSec: first.positionSec + (frame - origin) / rate, loopSec: first.loopSec }
        }
        const index = Math.min(places.length - 1, Math.max(0, Math.floor((frame - origin) / stretch)))
        const known = places[index]!
        return { positionSec: known.positionSec + (frame - (origin + index * stretch)) / rate, loopSec: known.loopSec }
      }
      const phrases: BroughtPhrase[] = []
      const phrase = (channels: Float32Array[], fromFrame: number, label: string) => {
        const at = placeOf(fromFrame)
        const durationSec = (channels[0]?.length ?? 0) / rate
        if (!at || durationSec <= 0) return
        phrases.push({ ...voicePhraseKept({ audio: { sampleRate: rate, channels }, fromFrame, durationSec }, at.positionSec, at.loopSec), label })
      }
      if (what !== 'shadow') {
        const span = soundingSpan(whole)
        if (span) {
          const from = Math.max(0, span.from - Math.round(TAPE_LINE_LEAD_SEC * rate))
          const to = Math.min(whole[0]!.length, span.to + Math.round(TAPE_LINE_TAIL_SEC * rate))
          phrase(whole.map((channel) => channel.slice(from, to)), origin + from, 'Line')
        }
      }
      if (what !== 'line') {
        const made = renderShadow(whole, rate, after, kind)
        const span = made ? soundingSpan(made.channels) : null
        if (made && span) phrase(made.channels.map((channel) => channel.slice(span.from, span.to)), origin + made.offset + span.from, 'Shadow')
      }
      // What was kept is not kept twice: the line begins afresh.
      if (phrases.length > 0) freshLine()
      return phrases
    },
    [freshLine],
  )

  /**
   * Keeps what was heard as takes with their strokes: the pass of the reel
   * with its speed moves, or the line, its shadow or both. Left out, `what`
   * is what the panel's picker says.
   */
  const keepTape = useCallback(
    async (what: TapeKeeps = settingsRef.current.keeps): Promise<KeepOutcome> => {
      setNote(null)
      const nothing = what === 'reel' ? (reelRef.current ? TAPE_NOTHING : TAPE_NO_REEL) : SHADOW_NOTHING
      const outcome = await optionsRef.current.keep.keep(undefined, undefined, {
        bring: () => (what === 'reel' ? reelPhrases() : shadowPhrases(what)),
        nothing: () => nothing,
      })
      if (!outcome.kept) setNote(outcome.reason)
      return outcome
    },
    [reelPhrases, shadowPhrases],
  )

  // The engine went away: its head and ears went with it, and the reel.
  useEffect(() => {
    if (started) return
    if (take.current) clearTimeout(take.current.timer)
    take.current = null
    deck.current = null
    shade.current = null
    reelRef.current = null
    lastPass.current = null
    recordingRef.current = false
    playingRef.current = false
    shadowRef.current = false
    setRecordingState(false)
    setPlayingState(false)
    setShadowState(false)
    setReel(null)
  }, [started])

  useEffect(
    () => () => {
      if (take.current) clearTimeout(take.current.timer)
      void deck.current?.player.stop()
      dropShadow()
    },
    [dropShadow],
  )

  const view: TapeView = useMemo(
    () => ({
      read() {
        const now = deck.current
        const loaded = reelRef.current
        const made = take.current
        const rate = now?.engine.context.sampleRate ?? 1
        const frames = loaded?.audio.channels[0]?.length ?? 0
        const stretch = loaded?.fast ? 2 : 1
        const head = now && frames > 0 ? ((now.player.head % frames) + frames) % frames : 0
        return {
          reelSec: (frames / rate) * stretch,
          headSec: (head / rate) * stretch,
          recordingSec: now && made ? Math.min(REEL_MAX_SEC, Math.max(0, now.engine.context.currentTime - made.fromFrame / rate)) : 0,
        }
      },
    }),
    [],
  )

  /** How much is in hand for Keep, read as it is asked for: of the reel's pass and of the line. */
  const now = useCallback(() => {
    const held = lastPass.current
    const at = deck.current
    const line = shade.current
    return {
      passSec: playingRef.current ? (at?.player.heldSec ?? 0) : held ? ((held.pass.positions.length - 1) * REEL_BLOCK) / held.reel.sampleRate : 0,
      lineSec: line && line.origin !== null ? Math.max(0, line.ear.endFrame - line.origin) / line.engine.context.sampleRate : 0,
    }
  }, [])

  return {
    recording,
    playing,
    reel,
    busy,
    shadow,
    ...settings,
    speed: speed as ReadableValue<number>,
    note,
    clearNote: useCallback(() => setNote(null), []),
    record,
    play,
    setSpeed,
    setPace,
    reverse,
    setWobble,
    setFrom,
    setFast,
    setKeeps,
    setShadow,
    setAfter,
    setKind,
    keepTape,
    view,
    now,
  }
}

export type Reel = ReturnType<typeof useReel>
