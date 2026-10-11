import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { Author, PlanarAudio } from '@kieranklaassen/live-mix'

import type { LiveEngine } from '@/audio/live-engine'
import { SOUND_GAIN_MAX_DB, SOUND_GAIN_MIN_DB, isSoundEdited, soundAudio, soundEdit, type InstrumentSound, type MadeInstrument, type MadeInstrumentRef, type SoundEdit } from '@/audio/made-instruments'
import {
  EDIT_NO_INSTRUMENT,
  changeSounds,
  noSound,
  revertSounds,
  saveSoundsAsNew,
  saveSoundsToInstrument,
  seenSounds,
  standing,
  type EditPlace,
  type EditScope,
  type SaveOutcome,
  type Seen,
  type SoundsStanding,
} from './instrument-edits'
import type { MadeLibrary } from './made-library'

export { EDIT_NO_INSTRUMENT, notPlayed, standing, type EditScope, type SaveOutcome, type Seen, type SoundsStanding } from './instrument-edits'

// Edit sounds: the sounds of an instrument of the person's own, opened in a
// window, each as a wave. Where a sound starts and stops, how it fades in
// and out and how loud it is beside the others are set there, or by a tool.
// The instrument's take is never altered: an edit is a few numbers on the
// sound (`SoundEdit`, made-instruments.ts), so every one can be put back.
//
// Where an edit goes is as a set and its preset are in Ableton Live. While
// the open piece plays the instrument, an edit stays in the piece: it is
// written beside the instrument's name in the piece (one undo step), and
// the instrument in the library is left as it is. The library's instrument
// changes only when the piece's edits are saved to it (`saveToInstrument`),
// or when they are saved as a new instrument (`saveAsNew`), or when an
// instrument is edited that the open piece does not play.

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

/** What reading or editing an instrument's sounds came to: the instrument as it now is there, its take's rate and how the piece stands to it, or why not. */
export type SoundsOutcome = ({ instrument: MadeInstrument; sampleRate: number; refused?: undefined } & SoundsStanding) | { refused: string }

const NO_AUDIO = 'Audio has not started yet: click anywhere on the page once, then try again.'

const noTake = (instrument: MadeInstrument) => `The recording that holds the sounds of “${instrument.name}” is not in this browser, so its sounds cannot be read.`

interface UseInstrumentEditorOptions {
  engineRef: RefObject<LiveEngine | null>
  made: Pick<MadeLibrary, 'instrument' | 'editInstrumentSounds' | 'saveInstrument' | 'removeInstrument' | 'freeInstrumentName'>
  /** The library's instruments as they stand: the open one is read from them, so an edit shows as soon as it is kept. */
  instruments: readonly MadeInstrument[]
  /** What the open piece says of the made instrument it plays, its own edits with it, as the page shows it; null where it plays none. */
  playing: MadeInstrumentRef | null
  /** The same as it is this instant, for an edit that follows another before the page has drawn. */
  playingNow: () => MadeInstrumentRef | null
  /**
   * Writes what the piece says of its instrument, as one undo step. False
   * where the piece plays no made instrument; an author who is held off is
   * thrown the reason.
   */
  namePlaying: (instrument: MadeInstrumentRef, label: string, author?: Author) => boolean
  /** The audio of a take; null when this browser does not have it. */
  takeAudio: (sampleId: number) => Promise<PlanarAudio | null>
  /** A sound is about to be heard: whatever else is auditioned stops. */
  onHear?: () => void
}

export function useInstrumentEditor(options: UseInstrumentEditorOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, instruments, playing } = options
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

  const kept = open ? (instruments.find((one) => one.id === open.id) ?? null) : null
  // The open piece plays it: the window shows it, and edits it, as the piece has it.
  const state = useMemo(() => (kept ? standing(kept, playing, playing?.id === kept.id ? 'piece' : 'library') : null), [kept, playing])
  const instrument = state?.instrument ?? null
  const pickedSound = instrument ? (instrument.sounds.find((one) => one.name === picked) ?? instrument.sounds[0] ?? null) : null

  const close = useCallback(() => {
    asked.current += 1
    stopHearing()
    setOpen(null)
    setPicked(null)
    setNote(null)
  }, [stopHearing])

  // The open instrument was deleted from under the window: there is nothing left to edit. One that was
  // saved this instant (Save as new) is in the library before it is in the list the page has drawn.
  useEffect(() => {
    if (open && !instrument && !optionsRef.current.made.instrument(open.id)) close()
  }, [open, instrument, close])

  // The window goes with the piece. While it is on the instrument the piece plays and the piece comes to play
  // another on the same recording (Save as new, and that step undone or done again), it is on that one from then
  // on: the next edit is still the piece's, and not the library's of an instrument the piece has just let go of.
  const playingId = playing?.id ?? null
  const wasPlaying = useRef(playingId)
  useEffect(() => {
    const before = wasPlaying.current
    wasPlaying.current = playingId
    if (!open || playingId === null || before !== open.id || playingId === open.id) return
    const from = optionsRef.current.made.instrument(open.id)
    const to = optionsRef.current.made.instrument(playingId)
    if (!from || !to || from.take !== to.take) return
    stopHearing()
    setOpen({ ...open, id: playingId })
    setNote(null)
  }, [open, playingId, stopHearing])

  /** The recording that holds an instrument's sounds, or why its sounds cannot be read. */
  const read = useCallback(async (id: string): Promise<{ instrument: MadeInstrument; take: PlanarAudio; refused?: undefined } | { refused: string }> => {
    const found = optionsRef.current.made.instrument(id)
    if (!found) return { refused: EDIT_NO_INSTRUMENT }
    const take = await optionsRef.current.takeAudio(found.take).catch(() => null)
    if (!take || !take.channels[0]) return { refused: noTake(found) }
    return { instrument: found, take }
  }, [])

  /** The library and the open piece, as the plain functions of `instrument-edits.ts` take them: read when asked, so never stale. */
  const place = useMemo<EditPlace>(
    () => ({
      made: {
        instrument: (id) => optionsRef.current.made.instrument(id),
        editInstrumentSounds: (id, sound, change, now) => optionsRef.current.made.editInstrumentSounds(id, sound, change, now),
        saveInstrument: (instrument) => optionsRef.current.made.saveInstrument(instrument),
        removeInstrument: (id) => optionsRef.current.made.removeInstrument(id),
        freeInstrumentName: (name) => optionsRef.current.made.freeInstrumentName(name),
      },
      playingNow: () => optionsRef.current.playingNow(),
      namePlaying: (instrument, label, author) => optionsRef.current.namePlaying(instrument, label, author),
    }),
    [],
  )

  /** Save as new, as a tool or the window asks for it: the window goes with the piece, to the instrument it plays now. */
  const saveAsNew = useCallback(
    (id: string, name?: string, author?: Author): SaveOutcome => {
      const outcome = saveSoundsAsNew(place, id, name, author)
      if (outcome.refused !== undefined) return outcome
      stopHearing()
      setOpen((at) => (at && at.id === id ? { ...at, id: outcome.instrument.id } : at))
      return outcome
    },
    [place, stopHearing],
  )

  /** Revert, as a tool or the window asks for it. */
  const revert = useCallback(
    (id: string, author?: Author): Seen => {
      const outcome = revertSounds(place, id, author)
      if (outcome.refused === undefined) stopHearing()
      return outcome
    },
    [place, stopHearing],
  )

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
    (name: string | null, to: SoundEdit | null): boolean => {
      if (!open) return false
      stopHearing()
      const outcome = changeSounds(place, open.id, name, to)
      setNote(outcome.refused ?? null)
      return outcome.refused === undefined
    },
    [open, place, stopHearing],
  )

  /** Save to instrument, for the open instrument: what it came to is said in the window. */
  const save = useCallback((): boolean => {
    if (!open) return false
    const outcome = saveSoundsToInstrument(place, open.id)
    // Done, the line over the wave says so: the piece's sounds are then the same as the library's.
    setNote(outcome.refused ?? null)
    return outcome.refused === undefined
  }, [open, place])

  /** Save as new, for the open instrument, under `name`. */
  const saveNew = useCallback(
    (name: string): boolean => {
      if (!open) return false
      const outcome = saveAsNew(open.id, name)
      setNote(outcome.refused ?? null)
      return outcome.refused === undefined
    },
    [open, saveAsNew],
  )

  /** Revert, for the open instrument. */
  const revertOpen = useCallback((): boolean => {
    if (!open) return false
    const outcome = revert(open.id)
    setNote(outcome.refused ?? null)
    return outcome.refused === undefined
  }, [open, revert])

  /** Plays one sound of the open instrument as it is edited now, at its own pitch, beside the piece; null stops. */
  const hear = useCallback(
    (name: string | null): string | null => {
      if (name === null) {
        stopHearing()
        return null
      }
      const engine = engineRef.current
      if (!engine) return NO_AUDIO
      const at = open ? seenSounds(place, open.id) : null
      const one = at && at.refused === undefined ? at.instrument.sounds.find((each) => each.name === name) : undefined
      if (!open || !one) return 'No such sound is open.'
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
    [engineRef, open, place, sound, stopHearing],
  )

  /**
   * An instrument's sounds as they are edited, with the rate of the
   * recording that holds them: what a tool reads. As the open piece plays
   * them where it plays the instrument, unless the library's are asked for.
   */
  const sounds = useCallback(
    async (id: string, where?: EditScope): Promise<SoundsOutcome> => {
      const got = await read(id)
      if (got.refused !== undefined) return got
      const at = seenSounds(place, id, where)
      return at.refused !== undefined ? at : { ...at, sampleRate: got.take.sampleRate }
    },
    [read, place],
  )

  /**
   * An edit given in seconds, as a tool gives it, window open or not: of one
   * sound, or of every sound (`soundName` null); `to` null puts it back as it
   * was made. In the open piece where it plays the instrument, else in the
   * library; `where` asks for one of the two.
   */
  const editInSeconds = useCallback(
    async (id: string, soundName: string | null, to: SoundEditSec | null, where?: EditScope, author?: Author): Promise<SoundsOutcome> => {
      const got = await read(id)
      if (got.refused !== undefined) return got
      const { sampleRate } = got.take
      const outcome = changeSounds(place, id, soundName, to === null ? null : editFromSeconds(to, sampleRate), where, author)
      if (outcome.refused !== undefined) return outcome
      stopHearing()
      return { ...outcome, sampleRate }
    },
    [read, place, stopHearing],
  )

  /** Plays one sound of an instrument as it is edited now, window open or not: what a tool's `hear` does. */
  const hearSound = useCallback(
    async (id: string, soundName: string, where?: EditScope): Promise<string | null> => {
      const engine = engineRef.current
      if (!engine) return NO_AUDIO
      const got = await read(id)
      if (got.refused !== undefined) return got.refused
      const at = seenSounds(place, id, where)
      if (at.refused !== undefined) return at.refused
      const one = at.instrument.sounds.find((each) => each.name === soundName)
      if (!one) return noSound(at.instrument, soundName)
      const audio = soundAudio(one, got.take, true)
      if (!audio) return `“${soundName}” is not whole in the recording that holds it, so it cannot be heard.`
      stopHearing()
      optionsRef.current.onHear?.()
      sound(engine, audio, open?.id === id ? soundName : null)
      return null
    },
    [engineRef, open, read, place, sound, stopHearing],
  )

  return {
    /** The instrument whose sounds are open, as it is edited where the window edits it; null while the window is shut. */
    instrument,
    /** Where an edit made in the window goes: the open piece if it plays the instrument, else the library. */
    where: state?.where ?? 'library',
    /** The open piece keeps edits of its own for the open instrument. */
    own: state?.own ?? false,
    /** How many sounds of the open instrument play otherwise in the piece than in the library. */
    differs: state?.differs ?? 0,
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
    save,
    saveNew,
    revert: revertOpen,
    sounds,
    editInSeconds,
    hearSound,
    saveToInstrument: (id: string) => saveSoundsToInstrument(place, id),
    saveAsNew,
    revertSounds: revert,
  }
}

export type InstrumentEditor = ReturnType<typeof useInstrumentEditor>
