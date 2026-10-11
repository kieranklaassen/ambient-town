import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import type { ToolOutcome } from '@/agent/tool'
import { decodeAudioFile } from '@/audio/audio-file'
import { closeMicrophone, openMicrophone } from '@/audio/audio-session'
import type { LiveEngine } from '@/audio/live-engine'
import { voicePhraseKept } from '@/audio/record-voice'
import { WALK_MAX_BYTES, WALK_MAX_SEC, WalkInbox, walkClock, walkParts, type WalkPart } from '@/audio/walk-catch'
import type { Keep } from './use-keep'

// Walk: a phone that is a remote catches sounds with its own microphone, and
// each catch lands on the main station as a take, and with Auto place on as
// a stroke at the playhead.
//
// The phone records one small file a catch, as its browser records
// (`MediaRecorder`), and sends it in parts over the stations' line, each
// part the call of the tool `take_catch` like any press on a remote
// (`audio/walk-catch.ts` has why). The main station puts the parts together,
// decodes the file and keeps it like any take. The phone makes no audio
// context and plays nothing; the microphone is opened at a press on Catch
// and closed when the catch ends.

// The phone's side ------------------------------------------------------------------------

/** A catch being recorded. */
export interface WalkRecording {
  /** The kind of file it will be, as the recorder says. */
  mime: string
  /** Ends it and answers the file; the microphone is closed. */
  stop(): Promise<Uint8Array>
  /** Ends it and throws it away. */
  cancel(): void
}

/** How the phone records: its own in a test. */
export interface WalkMedia {
  /** Opens the microphone and starts recording. Rejects, with why, where it cannot. */
  record(): Promise<WalkRecording>
}

/** The kinds of file a recorder is asked for, the first it can make. */
const KINDS = ['audio/webm;codecs=opus', 'audio/mp4', 'audio/ogg;codecs=opus', 'audio/webm']

export const WALK_NO_MIC = 'This browser cannot record from a microphone here, so there is nothing to catch with.'
export const WALK_MIC_REFUSED = 'The microphone was not let through. Allow it for this page in the browser\'s settings, then press Catch again.'

/** The browser's own microphone and recorder; null where it has none. */
export function browserWalkMedia(): WalkMedia | null {
  if (typeof navigator === 'undefined' || !navigator.mediaDevices?.getUserMedia || typeof MediaRecorder === 'undefined') return null
  return {
    record: async () => {
      let stream: MediaStream
      try {
        // As it sounds: nothing taken out for speech.
        stream = await openMicrophone({ audio: { echoCancellation: false, noiseSuppression: false, autoGainControl: false } })
      } catch {
        throw new Error(WALK_MIC_REFUSED)
      }
      const close = () => closeMicrophone(stream)
      try {
        const kind = KINDS.find((each) => MediaRecorder.isTypeSupported(each))
        const recorder = new MediaRecorder(stream, kind ? { mimeType: kind, audioBitsPerSecond: 128_000 } : { audioBitsPerSecond: 128_000 })
        const chunks: Blob[] = []
        recorder.addEventListener('dataavailable', (event) => {
          if (event.data.size > 0) chunks.push(event.data)
        })
        recorder.start()
        return {
          mime: recorder.mimeType || kind || '',
          stop: () =>
            new Promise<Uint8Array>((resolve, reject) => {
              recorder.addEventListener('stop', () => {
                close()
                new Blob(chunks).arrayBuffer().then((buffer) => resolve(new Uint8Array(buffer)), reject)
              })
              recorder.addEventListener('error', () => {
                close()
                reject(new Error('The recorder stopped with an error, so the catch was lost.'))
              })
              if (recorder.state === 'inactive') {
                close()
                void new Blob(chunks).arrayBuffer().then((buffer) => resolve(new Uint8Array(buffer)), reject)
              } else recorder.stop()
            }),
          cancel: () => {
            try {
              if (recorder.state !== 'inactive') recorder.stop()
            } finally {
              close()
            }
          },
        }
      } catch (failure) {
        close()
        throw failure instanceof Error ? failure : new Error(WALK_NO_MIC)
      }
    },
  }
}

export const WALK_AUTO_PLACE_KEY = 'ambient-live.walk.auto-place'

export type WalkPhase = 'idle' | 'opening' | 'recording' | 'sending'

/** A catch that reached the main station. */
export interface WalkKept {
  soundId: number
  name: string
  durationSec: number
  /** It was laid as a stroke at the playhead as well. */
  placed: boolean
}

/** What a press on Catch, or its tool, came to. */
export type WalkOutcome = { ok: true; kept: WalkKept | null } | { ok: false; reason: string }

export interface UseWalkOptions {
  /**
   * Has the main station run a tool (the remote's `commands.call`); null
   * where this station is no remote.
   */
  call: ((tool: string, args: unknown) => Promise<ToolOutcome>) | null
  /** The main station by name; null where there is none. */
  mainName: string | null
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** How it records; left out, the browser's own. A test's own. */
  media?: WalkMedia | null
  now?: () => number
}

export const WALK_NOT_REMOTE = 'Catch is for a station in control mode: a phone that is a remote of the station that plays. This station plays, and records with its own Record panel.'
export const WALK_BUSY = 'A catch is on its way to the main station. Wait for it, then catch again.'
export const WALK_NOT_RECORDING = 'No catch is being recorded.'
export const WALK_AGENT_MIC = 'The microphone of this station has not been opened by its person yet, and Catch does not open it for you: ask them to press Catch themselves once.'
export const WALK_EMPTY = 'Nothing was recorded, so nothing was sent.'

function readAutoPlace(storage: UseWalkOptions['storage']): boolean {
  try {
    return storage?.getItem(WALK_AUTO_PLACE_KEY) === 'on'
  } catch {
    return false
  }
}

export function useWalk(options: UseWalkOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { storage } = options
  const [phase, setPhaseState] = useState<WalkPhase>('idle')
  const phaseRef = useRef<WalkPhase>('idle')
  const [autoPlace, setAutoPlaceState] = useState(() => readAutoPlace(storage))
  const autoPlaceRef = useRef(autoPlace)
  const [note, setNote] = useState<{ text: string; error: boolean } | null>(null)
  /** Whole seconds of the catch being recorded. */
  const [seconds, setSeconds] = useState(0)
  const [sent, setSent] = useState<{ have: number; of: number } | null>(null)
  const [last, setLast] = useState<WalkKept | null>(null)
  /** The person has opened this station's microphone with a press of their own. */
  const [allowed, setAllowed] = useState(false)
  const allowedRef = useRef(false)
  const recording = useRef<{ recording: WalkRecording; since: number; ends: ReturnType<typeof setTimeout>; ticks: ReturnType<typeof setInterval> } | null>(null)
  const counter = useRef(0)

  const setPhase = useCallback((next: WalkPhase) => {
    phaseRef.current = next
    setPhaseState(next)
  }, [])
  const refuse = useCallback((reason: string): WalkOutcome => {
    setNote({ text: reason, error: true })
    return { ok: false, reason }
  }, [])
  const now = () => (optionsRef.current.now ?? Date.now)()

  const setAutoPlace = useCallback(
    (on: boolean) => {
      autoPlaceRef.current = on
      setAutoPlaceState(on)
      try {
        storage?.setItem(WALK_AUTO_PLACE_KEY, on ? 'on' : 'off')
      } catch {
        // Kept for this page load all the same.
      }
    },
    [storage],
  )

  /** Ends the catch and sends it. Answers when the main station has it, or with why it has not. */
  const stop = useCallback(async (): Promise<WalkOutcome> => {
    const held = recording.current
    if (!held || phaseRef.current !== 'recording') return refuse(WALK_NOT_RECORDING)
    recording.current = null
    clearTimeout(held.ends)
    clearInterval(held.ticks)
    setPhase('sending')
    setSent(null)
    try {
      const { call, mainName } = optionsRef.current
      const main = mainName ?? 'the main station'
      let bytes: Uint8Array
      try {
        bytes = await held.recording.stop()
      } catch (failure) {
        return refuse(failure instanceof Error ? failure.message : String(failure))
      }
      if (bytes.length === 0) return refuse(WALK_EMPTY)
      if (bytes.length > WALK_MAX_BYTES) return refuse(`The catch is ${(bytes.length / (1024 * 1024)).toFixed(1)} MB and one is at most ${(WALK_MAX_BYTES / (1024 * 1024)).toFixed(1)} MB, so it was not sent. Catch something shorter.`)
      if (!call) return refuse('This station left control mode while the catch was recorded, so it was not sent.')
      counter.current += 1
      const catchId = `w${now().toString(36)}-${counter.current}-${Math.random().toString(36).slice(2, 8)}`
      const parts = walkParts(bytes, { catchId, mime: held.recording.mime, autoPlace: autoPlaceRef.current })
      setSent({ have: 0, of: parts.length })
      let answer: unknown = null
      for (const part of parts) {
        const outcome = await call('take_catch', part)
        if (!outcome.ok) return refuse(`The catch did not reach ${main}: ${outcome.error}`)
        answer = outcome.result
        setSent({ have: part.part, of: parts.length })
      }
      const kept = (answer as { kept?: Partial<WalkKept> } | null)?.kept
      if (!kept || typeof kept.soundId !== 'number' || typeof kept.name !== 'string') return refuse(`${main} took the catch and did not say it kept it.`)
      const landed: WalkKept = { soundId: kept.soundId, name: kept.name, durationSec: typeof kept.durationSec === 'number' ? kept.durationSec : 0, placed: kept.placed === true }
      setLast(landed)
      setNote({ text: `${main} has it: ${landed.name}, ${landed.durationSec.toFixed(1)} s, ${landed.placed ? 'laid at the playhead' : 'under Takes'}.`, error: false })
      return { ok: true, kept: landed }
    } finally {
      setPhase('idle')
      setSent(null)
      setSeconds(0)
    }
  }, [refuse, setPhase])

  /** Opens the microphone and starts a catch. An agent's start is taken only once the person has opened the microphone themselves. */
  const start = useCallback(
    async (by: 'person' | 'agent' = 'person'): Promise<WalkOutcome> => {
      const { call } = optionsRef.current
      if (!call) return refuse(WALK_NOT_REMOTE)
      if (phaseRef.current === 'sending') return refuse(WALK_BUSY)
      if (phaseRef.current !== 'idle') return { ok: true, kept: null }
      if (by === 'agent' && !allowedRef.current) return refuse(WALK_AGENT_MIC)
      const media = optionsRef.current.media === undefined ? browserWalkMedia() : optionsRef.current.media
      if (!media) return refuse(WALK_NO_MIC)
      setPhase('opening')
      setNote(null)
      let made: WalkRecording
      try {
        made = await media.record()
      } catch (failure) {
        setPhase('idle')
        return refuse(failure instanceof Error ? failure.message : WALK_NO_MIC)
      }
      if (by === 'person') {
        allowedRef.current = true
        setAllowed(true)
      }
      const since = now()
      setSeconds(0)
      recording.current = {
        recording: made,
        since,
        // The longest a catch may be: it ends and is sent by itself.
        ends: setTimeout(() => void stop(), WALK_MAX_SEC * 1000),
        ticks: setInterval(() => setSeconds(Math.floor((now() - since) / 1000)), 250),
      }
      setPhase('recording')
      return { ok: true, kept: null }
    },
    [refuse, setPhase, stop],
  )

  /** Catch, pressed: starts a catch, or ends the one being recorded and sends it. */
  const press = useCallback((): Promise<WalkOutcome> => (phaseRef.current === 'recording' ? stop() : start('person')), [start, stop])

  const dismiss = useCallback(() => setNote(null), [])

  // The station plays here again, or the page goes: what is being recorded is thrown away and the microphone closed.
  const remote = options.call !== null
  useEffect(() => {
    if (remote) return
    const held = recording.current
    if (!held) return
    recording.current = null
    clearTimeout(held.ends)
    clearInterval(held.ticks)
    held.recording.cancel()
    setPhase('idle')
    setSeconds(0)
  }, [remote, setPhase])
  useEffect(
    () => () => {
      const held = recording.current
      if (!held) return
      recording.current = null
      clearTimeout(held.ends)
      clearInterval(held.ticks)
      held.recording.cancel()
    },
    [],
  )

  return { remote, phase, seconds, clock: walkClock(seconds), sent, autoPlace, note, last, allowed, setAutoPlace, start, stop, press, dismiss }
}

export type Walk = ReturnType<typeof useWalk>

// The main station's side --------------------------------------------------------------------

/** What taking a part of a catch came to on the main station. */
export type WalkTakeOutcome =
  | { state: 'waiting'; have: number; of: number }
  | { state: 'kept'; kept: WalkKept }
  | { state: 'refused'; reason: string }

export interface UseWalkInboxOptions {
  engineRef: RefObject<LiveEngine | null>
  keep: Pick<Keep, 'keep'>
  /** Decodes a file; left out, the engine's context does. A test's own. */
  decode?: (bytes: ArrayBuffer) => Promise<PlanarAudio>
  /** Where the playhead is; left out, the engine says. A test's own. */
  place?: () => { positionSec: number; loopSec: number | null }
  now?: () => number
}

export const WALK_MAIN_NO_AUDIO = 'Audio has not started on the main station, so the catch could not be decoded there. Click anywhere on its page once, then catch again.'

/** The main station takes the parts of catches, and keeps each whole one as a take. */
export function useWalkInbox(options: UseWalkInboxOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const inbox = useRef<WalkInbox | null>(null)
  inbox.current ??= new WalkInbox()

  const take = useCallback(async (part: WalkPart): Promise<WalkTakeOutcome> => {
    const { engineRef, keep, decode, place, now } = optionsRef.current
    const taken = inbox.current!.take(part, (now ?? Date.now)())
    if (taken.state !== 'whole') return taken
    const engine = engineRef.current
    if (!decode && !engine) return { state: 'refused', reason: WALK_MAIN_NO_AUDIO }
    let audio: PlanarAudio
    try {
      const copy = taken.bytes.slice().buffer as ArrayBuffer
      if (decode) audio = await decode(copy)
      else {
        const buffer = await decodeAudioFile(engine!.context, copy)
        audio = { sampleRate: buffer.sampleRate, channels: Array.from({ length: Math.min(2, buffer.numberOfChannels) }, (_, index) => buffer.getChannelData(index).slice()) }
      }
    } catch (failure) {
      const kind = taken.mime ? ` (${taken.mime.split(';')[0]})` : ''
      return { state: 'refused', reason: `The main station could not decode the file the phone recorded${kind}: ${failure instanceof Error ? failure.message : 'its browser does not read that kind'}` }
    }
    // Never longer than a catch may be, whatever the file says.
    const frames = Math.min(audio.channels[0]?.length ?? 0, Math.round(WALK_MAX_SEC * audio.sampleRate))
    if (frames === 0) return { state: 'refused', reason: 'The catch held no sound.' }
    const cut: PlanarAudio = { sampleRate: audio.sampleRate, channels: audio.channels.map((channel) => channel.subarray(0, frames)) }
    const durationSec = frames / cut.sampleRate
    const label = taken.name ?? 'Walk'
    const at = taken.autoPlace ? (place ? place() : engine ? engine.placeAt(engine.context.currentTime) : null) : null
    const outcome = await keep.keep(undefined, undefined, {
      bring: async () => [at ? { ...voicePhraseKept({ audio: cut, fromFrame: 0, durationSec }, at.positionSec, at.loopSec), label } : { audio: cut, durationSec, layers: [], notes: [], label, lay: false }],
      nothing: () => 'The catch held no sound.',
    })
    if (!outcome.kept) return { state: 'refused', reason: outcome.reason }
    const made = outcome.takes[0]
    if (!made) return { state: 'refused', reason: 'The catch was not kept.' }
    return { state: 'kept', kept: { soundId: made.soundId, name: made.name, durationSec: made.durationSec, placed: made.strokes.length > 0 } }
  }, [])

  return { take }
}

export type WalkInboxHook = ReturnType<typeof useWalkInbox>
