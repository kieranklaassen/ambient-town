import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import type { LiveEngine } from '@/audio/live-engine'
import { SOUND_GAIN_MAX_DB, SOUND_GAIN_MIN_DB, isSoundEdited, soundAudio, soundEdit, type InstrumentSound, type MadeInstrument, type SoundEdit } from '@/audio/made-instruments'
import type { MadeLibrary } from './made-library'

// Edit sounds: the sounds of an instrument of the person's own, opened in a
// window, each as a wave. Where a sound starts and stops, how it fades in
// and out and how loud it is beside the others are set there, or by a tool.
// The instrument's take is never altered: an edit is a few numbers on the
// sound in the instrument's recipe (`SoundEdit`, made-instruments.ts), so
// every one can be put back. An edit is the instrument's from then on, for
// every piece that plays it.

/** An edit as a person or a tool says it: seconds from the start of the sound as it was made, and dB. */
export interface SoundEditSec {
  /** Where the sound starts. */
  startSec?: number
  /** Where it stops; 0 is its end as it was made. */
  endSec?: number
  fadeInSec?: number
  fadeOutSec?: number
  gainDb?: number
}

/** One sound as it plays, in seconds: what the window's fields and a tool's answer read. */
export interface SoundTimes {
  name: string
  /** How long it was made. */
  madeSec: number
  startSec: number
  endSec: number
  fadeInSec: number
  fadeOutSec: number
  gainDb: number
  edited: boolean
}

/** A sound's edit in seconds at `sampleRate`. */
export function soundTimes(sound: InstrumentSound, sampleRate: number): SoundTimes {
  const edit = soundEdit(sound)
  return {
    name: sound.name,
    madeSec: sound.frames / sampleRate,
    startSec: edit.start / sampleRate,
    endSec: edit.end / sampleRate,
    fadeInSec: edit.fadeIn / sampleRate,
    fadeOutSec: edit.fadeOut / sampleRate,
    gainDb: edit.gainDb,
    edited: isSoundEdited(sound),
  }
}

/** A change given in seconds as the frames of `SoundEdit`, at `sampleRate`; a field left out is left out. */
export function editFromSeconds(change: SoundEditSec, sampleRate: number): SoundEdit {
  const frames = (sec: number) => Math.max(0, Math.round(sec * sampleRate))
  const edit: SoundEdit = {}
  if (change.startSec !== undefined) edit.start = frames(change.startSec)
  if (change.endSec !== undefined) edit.end = frames(change.endSec)
  if (change.fadeInSec !== undefined) edit.fadeIn = frames(change.fadeInSec)
  if (change.fadeOutSec !== undefined) edit.fadeOut = frames(change.fadeOutSec)
  if (change.gainDb !== undefined) edit.gainDb = Math.min(SOUND_GAIN_MAX_DB, Math.max(SOUND_GAIN_MIN_DB, change.gainDb))
  return edit
}

/** What reading or editing an instrument's sounds came to: the instrument as it now is with its take's rate, or why not. */
export type SoundsOutcome = { instrument: MadeInstrument; sampleRate: number; refused?: undefined } | { refused: string }

export const EDIT_NO_INSTRUMENT = 'That instrument is not in the library.'
const NO_AUDIO = 'Audio has not started yet: click anywhere on the page once, then try again.'

const noTake = (instrument: MadeInstrument) => `The recording that holds the sounds of “${instrument.name}” is not in this browser, so its sounds cannot be read.`
const noSound = (instrument: MadeInstrument, sound: string) => `“${instrument.name}” has no sound called “${sound}”: it has ${instrument.sounds.map((one) => `“${one.name}”`).join(', ')}.`

interface UseInstrumentEditorOptions {
  engineRef: RefObject<LiveEngine | null>
  made: Pick<MadeLibrary, 'instrument' | 'editInstrumentSounds'>
  /** The library's instruments as they stand: the open one is read from them, so an edit shows as soon as it is kept. */
  instruments: readonly MadeInstrument[]
  /** The audio of a take; null when this browser does not have it. */
  takeAudio: (sampleId: number) => Promise<PlanarAudio | null>
  /** A sound is about to be heard: whatever else is auditioned stops. */
  onHear?: () => void
}

export function useInstrumentEditor(options: UseInstrumentEditorOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, instruments } = options
  /** The instrument that is open, by id, with the recording that holds its sounds. */
  const [open, setOpen] = useState<{ id: string; take: PlanarAudio } | null>(null)
  const [picked, setPicked] = useState<string | null>(null)
  /** The sound of the open instrument that is being heard: what Hear shows. */
  const [hearing, setHearing] = useState<string | null>(null)
  /** What was last heard from here and may still be sounding, window open or not: an edit stops it. */
  const sounding = useRef<symbol | null>(null)
  const [note, setNote] = useState<string | null>(null)
  /** Which opening is the latest: one overtaken by another opens nothing. */
  const asked = useRef(0)

  const stopHearing = useCallback(() => {
    if (sounding.current === null) return
    sounding.current = null
    engineRef.current?.stopPreview()
    setHearing(null)
  }, [engineRef])

  /** Plays `audio` beside the piece as what is heard from here; `shown` is the sound Hear shows it on, if the window is on its instrument. */
  const sound = useCallback((engine: LiveEngine, audio: PlanarAudio, shown: string | null) => {
    const mine = Symbol('heard')
    sounding.current = mine
    setHearing(shown)
    engine.playPreview(audio, () => {
      if (sounding.current !== mine) return
      sounding.current = null
      setHearing(null)
    })
  }, [])

  const instrument = open ? (instruments.find((one) => one.id === open.id) ?? null) : null
  const pickedSound = instrument ? (instrument.sounds.find((one) => one.name === picked) ?? instrument.sounds[0] ?? null) : null

  const close = useCallback(() => {
    asked.current += 1
    stopHearing()
    setOpen(null)
    setPicked(null)
    setNote(null)
  }, [stopHearing])

  // The open instrument was deleted from under the window: there is nothing left to edit.
  useEffect(() => {
    if (open && !instrument) close()
  }, [open, instrument, close])

  /** The recording that holds an instrument's sounds, or why its sounds cannot be read. */
  const read = useCallback(async (id: string): Promise<{ instrument: MadeInstrument; take: PlanarAudio; refused?: undefined } | { refused: string }> => {
    const found = optionsRef.current.made.instrument(id)
    if (!found) return { refused: EDIT_NO_INSTRUMENT }
    const take = await optionsRef.current.takeAudio(found.take).catch(() => null)
    if (!take || !take.channels[0]) return { refused: noTake(found) }
    return { instrument: found, take }
  }, [])

  /** Opens an instrument's sounds in the window, on `soundName` or else its first. Answers why not, or null. */
  const openInstrument = useCallback(
    async (id: string, soundName?: string): Promise<string | null> => {
      const mine = (asked.current += 1)
      const got = await read(id)
      if (asked.current !== mine) return null
      if (got.refused !== undefined) return got.refused
      if (soundName !== undefined && !got.instrument.sounds.some((one) => one.name === soundName)) return noSound(got.instrument, soundName)
      stopHearing()
      setOpen({ id, take: got.take })
      setPicked(soundName ?? got.instrument.sounds[0]?.name ?? null)
      setNote(null)
      return null
    },
    [read, stopHearing],
  )

  const pick = useCallback(
    (name: string) => {
      stopHearing()
      setPicked(name)
      setNote(null)
    },
    [stopHearing],
  )

  /** Changes the edit of one sound of the open instrument, or of every sound (`name` null); null puts it back as it was made. */
  const edit = useCallback(
    (name: string | null, change: SoundEdit | null): boolean => {
      if (!open) return false
      stopHearing()
      return optionsRef.current.made.editInstrumentSounds(open.id, name, change) !== undefined
    },
    [open, stopHearing],
  )

  /** Plays one sound of the open instrument as it is edited now, at its own pitch, beside the piece; null stops. */
  const hear = useCallback(
    (name: string | null): string | null => {
      if (name === null) {
        stopHearing()
        return null
      }
      const engine = engineRef.current
      if (!engine) return NO_AUDIO
      const at = open ? optionsRef.current.made.instrument(open.id) : undefined
      const one = at?.sounds.find((each) => each.name === name)
      if (!open || !at || !one) return 'No such sound is open.'
      const audio = soundAudio(one, open.take, true)
      if (!audio) {
        const reason = `“${name}” is not whole in the recording that holds it, so it cannot be heard.`
        setNote(reason)
        return reason
      }
      optionsRef.current.onHear?.()
      setNote(null)
      sound(engine, audio, name)
      return null
    },
    [engineRef, open, sound, stopHearing],
  )

  /** An instrument's sounds as they are edited, with the rate of the recording that holds them: what a tool reads. */
  const sounds = useCallback(
    async (id: string): Promise<SoundsOutcome> => {
      const got = await read(id)
      return got.refused !== undefined ? got : { instrument: got.instrument, sampleRate: got.take.sampleRate }
    },
    [read],
  )

  /**
   * An edit given in seconds, as a tool gives it, window open or not: of one
   * sound, or of every sound (`soundName` null); `change` null puts it back
   * as it was made.
   */
  const editInSeconds = useCallback(
    async (id: string, soundName: string | null, change: SoundEditSec | null): Promise<SoundsOutcome> => {
      const got = await read(id)
      if (got.refused !== undefined) return got
      if (soundName !== null && !got.instrument.sounds.some((one) => one.name === soundName)) return { refused: noSound(got.instrument, soundName) }
      const { sampleRate } = got.take
      stopHearing()
      const next = optionsRef.current.made.editInstrumentSounds(id, soundName, change === null ? null : editFromSeconds(change, sampleRate))
      return next ? { instrument: next, sampleRate } : { refused: EDIT_NO_INSTRUMENT }
    },
    [read, stopHearing],
  )

  /** Plays one sound of an instrument as it is edited now, window open or not: what a tool's `hear` does. */
  const hearSound = useCallback(
    async (id: string, soundName: string): Promise<string | null> => {
      const engine = engineRef.current
      if (!engine) return NO_AUDIO
      const got = await read(id)
      if (got.refused !== undefined) return got.refused
      const one = got.instrument.sounds.find((each) => each.name === soundName)
      if (!one) return noSound(got.instrument, soundName)
      const audio = soundAudio(one, got.take, true)
      if (!audio) return `“${soundName}” is not whole in the recording that holds it, so it cannot be heard.`
      stopHearing()
      optionsRef.current.onHear?.()
      sound(engine, audio, open?.id === id ? soundName : null)
      return null
    },
    [engineRef, open, read, sound, stopHearing],
  )

  return {
    /** The instrument whose sounds are open; null while the window is shut. */
    instrument,
    /** The recording that holds its sounds. */
    take: instrument && open ? open.take : null,
    /** The sound that is picked. */
    sound: pickedSound,
    hearing,
    note,
    open: openInstrument,
    close,
    pick,
    edit,
    hear,
    sounds,
    editInSeconds,
    hearSound,
  }
}

export type InstrumentEditor = ReturnType<typeof useInstrumentEditor>
