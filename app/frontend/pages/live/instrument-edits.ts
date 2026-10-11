import type { Author } from '@kieranklaassen/live-mix'

import {
  isSoundEdited,
  newInstrumentId,
  playedInstrument,
  soundEdits,
  soundsThatDiffer,
  withEditedSounds,
  withSoundEdits,
  type MadeInstrument,
  type MadeInstrumentRef,
  type SoundEdit,
} from '@/audio/made-instruments'
import type { MadeLibrary } from './made-library'

// Where an edit of an instrument's sounds goes, as a set and its preset are
// in Ableton Live. While the open piece plays the instrument, an edit stays
// in the piece: it is written beside the instrument's name in the piece
// (`MadeInstrumentRef.edits`, one undo step), and the instrument in the
// library is left as it is. The library's instrument changes only when the
// piece's edits are saved to it (`saveSoundsToInstrument`), and a new one
// is added when they are saved as a new instrument (`saveSoundsAsNew`). An
// instrument the open piece does not play is edited in the library.
//
// These are plain functions over the library and the piece, so the page
// (use-instrument-editor.ts) and the agent's stand-in page do the same.

/** Whose edits of an instrument's sounds: the open piece's own, or the instrument's in the library. */
export type EditScope = 'piece' | 'library'

/** How the open piece stands to an instrument's sounds. */
export interface SoundsStanding {
  /** Whose edits these are: the ones that were read, or that were changed. */
  where: EditScope
  /** The open piece plays the instrument. */
  playing: boolean
  /** The piece keeps edits of its own for the instrument's sounds, in place of the library's. */
  own: boolean
  /** How many of its sounds play otherwise in the piece than the library's instrument has them. */
  differs: number
}

/** An instrument as it is edited in one of the two, and how the piece stands to it, or why it cannot be read there. */
export type Seen = ({ instrument: MadeInstrument; refused?: undefined } & SoundsStanding) | { refused: string }

/** What saving a piece's edits came to: the library's instrument they are in now, and how many of its sounds the save changed. */
export type SaveOutcome = ({ instrument: MadeInstrument; saved: number; refused?: undefined } & SoundsStanding) | { refused: string }

/** The library and the open piece, as an edit reaches them. */
export interface EditPlace {
  made: Pick<MadeLibrary, 'instrument' | 'editInstrumentSounds' | 'saveInstrument' | 'removeInstrument' | 'freeInstrumentName'>
  /** What the open piece says of the made instrument it plays, its own edits with it, this instant; null where it plays none. */
  playingNow: () => MadeInstrumentRef | null
  /**
   * Writes what the piece says of its instrument, as one undo step. False
   * where the piece plays no made instrument; an author who is held off is
   * thrown the reason.
   */
  namePlaying: (instrument: MadeInstrumentRef, label: string, author?: Author) => boolean
}

export const EDIT_NO_INSTRUMENT = 'That instrument is not in the library.'
const NOT_WRITTEN = 'The piece no longer plays that instrument, so the edit was not made.'

/** Why an edit asked for in the piece cannot be made there. */
export const notPlayed = (instrument: MadeInstrument) => `This piece does not play “${instrument.name}”, so it keeps no edits of its own for it. Load it onto the keys first, or edit the instrument in the library.`
const followsLibrary = (instrument: MadeInstrument) => `This piece keeps no edits of its own for “${instrument.name}”: it plays it as the library has it.`
export const noSound = (instrument: MadeInstrument, sound: string) => `“${instrument.name}” has no sound called “${sound}”: it has ${instrument.sounds.map((one) => `“${one.name}”`).join(', ')}.`

/** How the open piece stands to the library's instrument `kept`, and the instrument as it is `where`. */
export function standing(kept: MadeInstrument, playing: MadeInstrumentRef | null, where: EditScope): { instrument: MadeInstrument } & SoundsStanding {
  const plays = playing !== null && playing.id === kept.id
  const piece = plays ? playedInstrument(kept, playing) : kept
  return {
    instrument: where === 'piece' ? piece : kept,
    where,
    playing: plays,
    own: plays && playing.edits !== undefined,
    differs: plays ? soundsThatDiffer(piece, kept) : 0,
  }
}

/** What the undo history calls an edit of a piece's own sounds. */
function editLabel(instrument: MadeInstrument, sound: string | null, change: SoundEdit | null): string {
  return `${change === null ? 'Reset' : 'Edit'} ${sound === null ? 'the sounds' : `“${sound}”`} of ${instrument.name}`
}

/** Writes what the piece says of its instrument; why it was not written, or null. An author who is held off is told so in the same way. */
function write(place: EditPlace, named: MadeInstrumentRef, label: string, author?: Author): string | null {
  try {
    return place.namePlaying(named, label, author) ? null : NOT_WRITTEN
  } catch (error) {
    return error instanceof Error ? error.message : String(error)
  }
}

/** The instrument as it is edited `where`: in the open piece if it plays it, unless the library's is asked for. */
export function seenSounds(place: EditPlace, id: string, where?: EditScope): Seen {
  const found = place.made.instrument(id)
  if (!found) return { refused: EDIT_NO_INSTRUMENT }
  const named = place.playingNow()
  const plays = named?.id === id
  if (where === 'piece' && !plays) return { refused: notPlayed(found) }
  return standing(found, named, where ?? (plays ? 'piece' : 'library'))
}

/**
 * Changes how one sound plays, or every sound (`name` null); a null `edit`
 * puts it back as it was made. In the open piece where it plays the
 * instrument (the library's instrument is left as it is), else in the
 * library; `where` asks for one of the two. An edit that changes nothing
 * writes nothing, so a piece is not given edits of its own by it.
 */
export function changeSounds(place: EditPlace, id: string, name: string | null, edit: SoundEdit | null, where?: EditScope, author?: Author): Seen {
  const before = seenSounds(place, id, where)
  if (before.refused !== undefined) return before
  if (name !== null && !before.instrument.sounds.some((one) => one.name === name)) return { refused: noSound(before.instrument, name) }
  if (before.where === 'library') {
    const next = place.made.editInstrumentSounds(id, name, edit)
    return next ? standing(next, place.playingNow(), 'library') : { refused: EDIT_NO_INSTRUMENT }
  }
  const next = withEditedSounds(before.instrument, name, edit)
  if (next === before.instrument) return before
  const found = place.made.instrument(id)
  if (!found) return { refused: EDIT_NO_INSTRUMENT }
  const named: MadeInstrumentRef = { id, name: found.name, edits: soundEdits(next) }
  const refused = write(place, named, editLabel(found, name, edit), author)
  return refused === null ? standing(found, named, 'piece') : { refused }
}

/**
 * Saves the open piece's own edits of an instrument's sounds to the
 * instrument in the library: every piece that plays it as the library has
 * it plays it so from then on. The piece keeps its own, so nothing of the
 * piece changes and there is no undo step.
 */
export function saveSoundsToInstrument(place: EditPlace, id: string, now = Date.now()): SaveOutcome {
  const before = seenSounds(place, id, 'piece')
  if (before.refused !== undefined) return before
  const found = place.made.instrument(id)
  const named = place.playingNow()
  if (!found || !named) return { refused: EDIT_NO_INSTRUMENT }
  if (named.edits === undefined) return { refused: followsLibrary(found) }
  if (before.differs === 0) return { ...standing(found, named, 'library'), saved: 0 }
  const next: MadeInstrument = { ...withSoundEdits(found, named.edits), editedAt: now }
  place.made.saveInstrument(next)
  return { ...standing(next, named, 'library'), saved: before.differs }
}

/**
 * Saves the instrument as the open piece plays it as a new instrument of
 * the library, on the same recording, and has the piece play that one: one
 * undo step for the piece, which keeps its Zone Sampler and its knobs. The
 * instrument it played is left as it is.
 */
export function saveSoundsAsNew(place: EditPlace, id: string, name?: string, author?: Author, now = Date.now()): SaveOutcome {
  const before = seenSounds(place, id, 'piece')
  if (before.refused !== undefined) return before
  const { editedAt: _before, ...played } = before.instrument
  const fresh: MadeInstrument = {
    ...played,
    id: newInstrumentId(),
    name: place.made.freeInstrumentName(name !== undefined && name.trim() !== '' ? name : before.instrument.name),
    createdAt: now,
    ...(before.instrument.sounds.some(isSoundEdited) ? { editedAt: now } : {}),
  }
  place.made.saveInstrument(fresh)
  const named: MadeInstrumentRef = { id: fresh.id, name: fresh.name }
  const refused = write(place, named, `Play ${fresh.name}`, author)
  if (refused !== null) {
    // An instrument the piece was not let play is not left in the library unasked for.
    place.made.removeInstrument(fresh.id)
    return { refused }
  }
  return { ...standing(fresh, named, 'piece'), saved: fresh.sounds.length }
}

/**
 * Lets go of the open piece's own edits of an instrument's sounds: it plays
 * it as the library has it again. One undo step. A piece that keeps none is
 * told so, as a save to the instrument is: nothing was let go of.
 */
export function revertSounds(place: EditPlace, id: string, author?: Author): Seen {
  const before = seenSounds(place, id, 'piece')
  if (before.refused !== undefined) return before
  const found = place.made.instrument(id)
  if (!found) return { refused: EDIT_NO_INSTRUMENT }
  if (!before.own) return { refused: followsLibrary(found) }
  const named: MadeInstrumentRef = { id, name: found.name }
  const refused = write(place, named, `Play ${found.name} as the library has it`, author)
  return refused === null ? standing(found, named, 'piece') : { refused }
}
