import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { NoteDevice } from '@kieranklaassen/live-mix'

import { grainWave, type GrainCloud } from '@/audio/grain-picture'
import type { LiveEngine, LoadedSample } from '@/audio/live-engine'
import { midiToFrequency } from '@/audio/midi'
import { voicePhraseKept, type RecordVoice } from '@/audio/record-voice'
import type { Keep, KeepOutcome } from './use-keep'

// Grains: any sound, opened as a wave in the Record panel. A press on a spot
// of it plays grains from there, for as long as it is pressed, or with Hold
// on until Hold is switched off. The keys set the pitch of the grains.
//
//   the open sound ──→ Grain (scan 0, position = the spot) ──→ master
//                                     └→ a capture of its own ──→ Keep
//
// It stands on the engine's Grain instrument (`grain-synth`): it is loaded
// with the sound, its Position is the spot, its Scan is 0 so a key stands
// still on the spot, and one note plays it. The device is the engine's own,
// outside the arrangement: nothing of it is in the piece. Keep makes what
// was heard a take; Instrument puts the same device under the keys, on the
// same spot and settings, which is the arrangement's ordinary instrument.

/** The key that plays the sound at its own pitch. */
export const GRAIN_HOME_NOTE = 60
/** The note the cloud is played with on its voice. */
const GRAIN_NOTE_ID = 1
/** How hard that note is struck. */
export const GRAIN_GAIN = 0.8

/** What the person sets: how long a grain is, how far from the spot grains start, how many overlap. */
export interface GrainSettings {
  /** Milliseconds. */
  size: number
  /** 0 to 1. */
  spray: number
  /** Grains at once. */
  density: number
  /** A press goes on sounding after it is let go. */
  hold: boolean
}

export const GRAIN_RANGES = {
  size: { min: 10, max: 2000, step: 10 },
  spray: { min: 0, max: 1, step: 0.01 },
  density: { min: 1, max: 16, step: 1 },
} as const

export const DEFAULT_GRAINS: GrainSettings = { size: 180, spray: 0.15, density: 8, hold: false }
export const GRAINS_KEY = 'ambient-live.grains'

const within = (value: unknown, range: { min: number; max: number }, otherwise: number): number =>
  typeof value === 'number' && Number.isFinite(value) ? Math.min(range.max, Math.max(range.min, value)) : otherwise

export function readGrains(storage: Pick<Storage, 'getItem'> | null): GrainSettings {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(GRAINS_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return DEFAULT_GRAINS
    const { size, spray, density, hold } = stored as Partial<Record<keyof GrainSettings, unknown>>
    return {
      size: within(size, GRAIN_RANGES.size, DEFAULT_GRAINS.size),
      spray: within(spray, GRAIN_RANGES.spray, DEFAULT_GRAINS.spray),
      density: within(density, GRAIN_RANGES.density, DEFAULT_GRAINS.density),
      hold: typeof hold === 'boolean' ? hold : DEFAULT_GRAINS.hold,
    }
  } catch {
    return DEFAULT_GRAINS
  }
}

/**
 * What the Grain device is set to: the person's three settings and the spot,
 * and the rest fixed so the spot is heard as it is. Scan 0 stands still on
 * the spot; no stray octaves or backwards grains; a quick fade in, and a
 * ring of under a second once it is let go.
 */
export function grainParams(settings: Pick<GrainSettings, 'size' | 'spray' | 'density'>, spot: number): Record<string, number> {
  return {
    position: Math.min(1, Math.max(0, spot)),
    scan: 0,
    size: settings.size,
    density: settings.density,
    spray: settings.spray,
    detune: 3,
    octaves: 0,
    shape: 0,
    reverse: 0,
    attack: 0.03,
    release: 0.6,
    spread: 0.6,
    tone: 14000,
    volume: -9,
  }
}

/** The sound that is open: which, what it is called, how long, and its wave for the drawing. */
export interface GrainSound {
  soundId: number
  name: string
  durationSec: number
  wave: Float32Array
}

/** What the panel draws from, read once a frame. */
export interface GrainView {
  read(): {
    /** The cloud as it is set, or null while nothing sounds. */
    cloud: GrainCloud | null
    /** Seconds since the cloud began to sound. */
    sec: number
    /** Where the spot is, 0 to 1; null before the first press. */
    spot: number | null
  }
}

type SampleDevice = NoteDevice & { loadSample?: (channels: readonly Float32Array[], sampleRate: number) => void }

interface UseGrainsOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started. */
  started: boolean
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** Decodes a sound, or hands back the one already decoded; null when it cannot be had. */
  load: (soundId: number) => Promise<LoadedSample | null>
  /** Puts the Grain instrument under the keys on these settings, playing this sound. */
  asInstrument: (sound: GrainSound, params: Readonly<Record<string, number>>) => Promise<void>
  keep: Pick<Keep, 'keep'>
}

export const GRAINS_NOTHING = 'Nothing was played: open a sound, press a spot on it, then Keep.'
export const GRAINS_NO_SOUND = 'No sound is open: pick one in the browser or select a stroke, then Open.'

export function useGrains(options: UseGrainsOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, storage } = options
  const [settings, setSettings] = useState<GrainSettings>(() => readGrains(storage))
  const settingsRef = useRef(settings)
  const [sound, setSound] = useState<GrainSound | null>(null)
  const soundRef = useRef<GrainSound | null>(null)
  const [sounding, setSoundingState] = useState(false)
  const soundingRef = useRef(false)
  const [pitch, setPitchState] = useState(GRAIN_HOME_NOTE)
  const pitchRef = useRef(GRAIN_HOME_NOTE)
  const [busy, setBusy] = useState(false)
  const [note, setNote] = useState<string | null>(null)
  // The pointer is down on the wave.
  const pressed = useRef(false)
  const spot = useRef<number | null>(null)
  // When the cloud began to sound, on the audio clock.
  const since = useRef(0)
  const voiceRef = useRef<{ engine: LiveEngine; voice: RecordVoice<SampleDevice>; soundId: number | null } | null>(null)
  // Where the playhead was as the phrase in hand began.
  const place = useRef<{ positionSec: number; loopSec: number | null } | null>(null)
  // Counts the opens: a slower, older one does not land last.
  const opens = useRef(0)

  const voiceOf = useCallback(
    async (engine: LiveEngine) => {
      if (voiceRef.current?.engine === engine) return voiceRef.current
      const voice = (await engine.recordVoice(
        'grains',
        grainParams(settingsRef.current, spot.current ?? 0),
      )) as RecordVoice<SampleDevice>
      if (engineRef.current !== engine) return null
      voiceRef.current = { engine, voice, soundId: null }
      return voiceRef.current
    },
    [engineRef],
  )

  const setSounding = useCallback((on: boolean) => {
    soundingRef.current = on
    setSoundingState(on)
  }, [])

  /** Lets the cloud go: it rings out and is silent. */
  const stop = useCallback(() => {
    pressed.current = false
    const now = voiceRef.current
    if (now && soundingRef.current) {
      now.voice.device.noteOff(GRAIN_NOTE_ID)
      now.voice.capture.rest()
    }
    setSounding(false)
  }, [setSounding])

  /**
   * Opens a sound as the wave: it is decoded if it is not, and the Grain
   * device is loaded with it. `at` (0 to 1) puts the spot there; left out, a
   * new sound has no spot until one is pressed.
   */
  const open = useCallback(
    async (soundId: number, name: string, at?: number): Promise<boolean> => {
      const engine = engineRef.current
      if (!engine) {
        setNote('Audio has not started yet: click anywhere on the page once, then Open again.')
        return false
      }
      const mine = ++opens.current
      setNote(null)
      setBusy(true)
      try {
        const [held, loaded] = await Promise.all([voiceOf(engine), optionsRef.current.load(soundId)])
        if (mine !== opens.current || !held) return false
        if (!loaded) {
          setNote(`"${name}" could not be read, so there is nothing to open.`)
          return false
        }
        stop()
        const buffer = loaded.buffer
        const channels = Array.from({ length: Math.min(2, buffer.numberOfChannels) }, (_, index) =>
          buffer.getChannelData(index),
        )
        if (!held.voice.device.loadSample) {
          setNote('The grain device does not take a sound here.')
          return false
        }
        held.voice.device.loadSample(channels, buffer.sampleRate)
        held.soundId = soundId
        spot.current = at === undefined ? null : Math.min(1, Math.max(0, at))
        if (spot.current !== null) held.voice.device.setParam('position', spot.current)
        const next = { soundId, name, durationSec: loaded.durationSec, wave: grainWave(channels) }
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
    [engineRef, stop, voiceOf],
  )

  /** Starts the one note the cloud is, at the pitch the keys last set. */
  const strike = useCallback((held: NonNullable<typeof voiceRef.current>) => {
    held.voice.capture.drive()
    if (!held.voice.capture.holding) place.current = held.engine.placeAt(held.engine.context.currentTime)
    held.voice.device.noteOn(GRAIN_NOTE_ID, midiToFrequency(pitchRef.current), GRAIN_GAIN)
    since.current = held.engine.context.currentTime
  }, [])

  /**
   * A spot of the wave is pressed (0 to 1 through the sound): grains play
   * from there. While they already sound, the spot moves under them.
   * Answers whether grains sound.
   */
  const press = useCallback(
    (at: number): boolean => {
      const held = voiceRef.current
      if (!held || soundRef.current === null || held.soundId !== soundRef.current.soundId) {
        setNote(GRAINS_NO_SOUND)
        return false
      }
      setNote(null)
      pressed.current = true
      spot.current = Math.min(1, Math.max(0, at))
      held.voice.device.setParam('position', spot.current)
      if (!soundingRef.current) {
        strike(held)
        setSounding(true)
      }
      return true
    },
    [setSounding, strike],
  )

  /** The pressed spot moves: the grains follow. */
  const move = useCallback((at: number) => {
    const held = voiceRef.current
    if (!held || !pressed.current) return
    spot.current = Math.min(1, Math.max(0, at))
    held.voice.device.setParam('position', spot.current)
  }, [])

  /** The press is let go: the grains ring out, unless Hold keeps them. */
  const release = useCallback(() => {
    pressed.current = false
    if (!settingsRef.current.hold) stop()
  }, [stop])

  const store = useCallback(
    (next: GrainSettings) => {
      settingsRef.current = next
      setSettings(next)
      try {
        storage?.setItem(GRAINS_KEY, JSON.stringify(next))
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [storage],
  )

  const setHold = useCallback(
    (hold: boolean) => {
      store({ ...settingsRef.current, hold })
      // Nothing is held that neither Hold nor a hand holds.
      if (!hold && !pressed.current) stop()
    },
    [stop, store],
  )

  /** Size, Spray or Density: heard at once in a cloud that sounds. */
  const set = useCallback(
    (name: 'size' | 'spray' | 'density', value: number) => {
      const range = GRAIN_RANGES[name]
      const next = { ...settingsRef.current, [name]: within(value, range, settingsRef.current[name]) }
      store(next)
      voiceRef.current?.voice.device.setParam(name, next[name])
    },
    [store],
  )

  /**
   * A key was played: it is the pitch of the grains from here. While grains
   * sound the key is theirs and does not play the instrument (true); while
   * none do it plays the instrument as ever, and the next press takes its
   * pitch (false).
   */
  const key = useCallback(
    (noteNumber: number): boolean => {
      if (soundRef.current === null) return false
      pitchRef.current = noteNumber
      setPitchState(noteNumber)
      const held = voiceRef.current
      if (!held || !soundingRef.current) return false
      // The same note again at another pitch: the cloud glides over in its own fades.
      held.voice.device.noteOff(GRAIN_NOTE_ID)
      held.voice.device.noteOn(GRAIN_NOTE_ID, midiToFrequency(noteNumber), GRAIN_GAIN)
      return true
    },
    [],
  )

  /** Whether a key played now would be the grains': they sound. */
  const takesKeys = useCallback(() => soundingRef.current && soundRef.current !== null, [])

  /**
   * Keeps what was heard: the grains are let go first, their ring is waited
   * for, and the phrase lands as a take with its stroke where it began.
   */
  const keepGrains = useCallback(async (): Promise<KeepOutcome> => {
    const now = voiceRef.current
    const refuse = (reason: string): KeepOutcome => {
      setNote(reason)
      return { kept: false, reason }
    }
    if (!now || !now.voice.capture.holding) return refuse(soundRef.current ? GRAINS_NOTHING : GRAINS_NO_SOUND)
    setNote(null)
    stop()
    const at = place.current
    const outcome = await optionsRef.current.keep.keep(undefined, undefined, {
      bring: async () => {
        const phrase = await now.voice.capture.cut()
        return phrase && at ? [voicePhraseKept(phrase, at.positionSec, at.loopSec)] : []
      },
      label: () => 'Grains',
      nothing: () => GRAINS_NOTHING,
    })
    if (!outcome.kept) setNote(outcome.reason)
    return outcome
  }, [stop])

  /** Puts the open sound under the keys as the Grain instrument, on the spot and settings it has here. */
  const makeInstrument = useCallback(async (): Promise<boolean> => {
    const open = soundRef.current
    if (!open) {
      setNote(GRAINS_NO_SOUND)
      return false
    }
    setNote(null)
    stop()
    try {
      await optionsRef.current.asInstrument(open, grainParams(settingsRef.current, spot.current ?? 0))
      return true
    } catch (failure) {
      setNote(failure instanceof Error ? failure.message : String(failure))
      return false
    }
  }, [stop])

  // The engine went away: its voice went with it, and the sound it was loaded with.
  useEffect(() => {
    if (started) return
    voiceRef.current = null
    pressed.current = false
    soundingRef.current = false
    setSoundingState(false)
    soundRef.current = null
    setSound(null)
  }, [started])

  useEffect(() => stop, [stop])

  const view: GrainView = useMemo(
    () => ({
      read() {
        const held = voiceRef.current
        const open = soundRef.current
        const at = spot.current
        if (!held || !open || at === null || !soundingRef.current) return { cloud: null, sec: 0, spot: at }
        const { size, density, spray } = settingsRef.current
        return {
          cloud: {
            spot: at,
            sizeSec: size / 1000,
            density,
            spray,
            durationSec: open.durationSec,
            speed: 2 ** ((pitchRef.current - GRAIN_HOME_NOTE) / 12),
          },
          sec: held.engine.context.currentTime - since.current,
          spot: at,
        }
      },
    }),
    [],
  )

  /** Where the spot is now, and how much is in hand for Keep: read as they are asked for. */
  const now = useCallback(
    () => ({ spot: spot.current, heldSec: voiceRef.current?.voice.capture.heldSec ?? 0 }),
    [],
  )

  return {
    sound,
    sounding,
    pitch,
    busy,
    ...settings,
    note,
    clearNote: useCallback(() => setNote(null), []),
    open,
    press,
    move,
    release,
    stop,
    setHold,
    set,
    key,
    takesKeys,
    keepGrains,
    makeInstrument,
    view,
    now,
  }
}

export type Grains = ReturnType<typeof useGrains>
