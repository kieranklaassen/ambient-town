// The words that go up to SoundCloud with a piece: a title, a description
// and tags, written from facts about the piece and from nothing else. No
// model and no randomness, so the same piece reads the same every time and
// the text is there in the static build, which has no server. With a model
// key the server's draft is asked for better words from the same facts.
//
// The limits are here too. The server checks the same numbers
// (`Soundcloud` in Ruby), so what this page lets through is what Rails takes.

import { NOTE_NAMES, SCALES, type ScaleLock } from '@/audio/play-tools'
import { bpmLabel, loopLengthAt } from '@/audio/tempo'
import { formatDuration, localDay } from '../export-file'
import { isAudioFileName } from '../local-folder'

export const TITLE_LIMIT = 100
export const DESCRIPTION_LIMIT = 4000
export const TAG_COUNT_LIMIT = 12
export const TAG_LIMIT = 30
/** The cover is a square JPEG this many pixels a side, under 2 MB. */
export const COVER_SIZE = 1400
export const COVER_BYTE_LIMIT = 2_097_152
/** The audio goes up in slices of 8 MB; one that fails is sent again at half the size, down to 1 MB. */
export const SLICE_BYTES = 8_388_608
export const MIN_SLICE_BYTES = 1_048_576

/** What the page knows about the piece on the field, as the text needs it. */
export interface TextPiece {
  /** The saved session's name; null for a piece never saved. */
  sessionName: string | null
  /** The piece's key, as the scale bar has it. */
  key: ScaleLock
  /** The chords that play, by name and in order; none while the chords are off. */
  chords: readonly string[]
  /** The instrument under the keys, by name. */
  instrument: string
  /** The preset loaded on it, by name; null when it is not a preset's sound. */
  preset: string | null
  /** The arrangement's sounds, each with how many strokes it has on the field. */
  sounds: readonly { name: string; strokes: number }[]
  /** How many bars the field is, and its tempo in beats a minute: the loop is that many bars of it. */
  bars: number
  bpm: number
  /** How many passes of the loop the export holds. */
  passes: number
  seed: number
  /** When the text is written, in the clock the person is looking at. */
  date: Date
}

/** The facts the text is written from; plain JSON, since the server's draft is sent them too. */
export interface PieceFacts {
  name: string | null
  /** "D dorian". */
  key: string
  /** "dorian". */
  scale: string
  chords: string[]
  instrument: string
  preset: string | null
  /** The sounds that have strokes on the field, in the order they were first used. */
  sounds: { name: string; strokes: number }[]
  /** Every stroke on the field. */
  strokes: number
  /** The loop as the field has it: so many bars at a tempo, to a hundredth of a beat a minute. */
  bars: number
  bpm: number
  /** What those bars come to in seconds, to a hundredth: few tempos divide evenly. */
  loopSec: number
  passes: number
  seed: number
  /** The day as `2026-10-02`. */
  date: string
}

/** A title, a description and tags, as the panel edits them and the upload sends them. */
export interface TrackText {
  title: string
  description: string
  tags: string[]
}

const MONTHS = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
]

/** Gathers what the text is written from. */
export function pieceFacts(piece: TextPiece): PieceFacts {
  const scale = (SCALES.find((entry) => entry.id === piece.key.scale)?.label ?? piece.key.scale).toLowerCase()
  const sounds = piece.sounds
    .filter((sound) => sound.strokes > 0)
    .map((sound) => ({ name: sound.name, strokes: sound.strokes }))
  return {
    name: piece.sessionName?.trim() || null,
    key: `${NOTE_NAMES[piece.key.root]} ${scale}`,
    scale,
    chords: [...piece.chords],
    instrument: piece.instrument,
    preset: piece.preset,
    sounds,
    strokes: sounds.reduce((count, sound) => count + sound.strokes, 0),
    bars: piece.bars,
    bpm: hundredths(piece.bpm),
    loopSec: hundredths(loopLengthAt(piece.bpm, piece.bars)),
    passes: piece.passes,
    seed: piece.seed,
    date: localDay(piece.date),
  }
}

/** The title, description and tags of a piece, from its facts alone. */
export function textFromFacts(facts: PieceFacts): TrackText {
  return { title: titleFrom(facts), description: descriptionFrom(facts), tags: tagsFrom(facts) }
}

/**
 * The start of a text, `length` units of it at most. An emoji, and a letter
 * from beyond the first plane, is two units: one that would be cut in two is
 * left off whole. Half of one is no character: it is drawn as a blank box,
 * and the server cannot read a request that holds it.
 */
export function startOf(text: string, length: number): string {
  const kept = text.slice(0, length)
  return /[\uD800-\uDBFF]$/.test(kept) ? kept.slice(0, -1) : kept
}

/** The text kept to a length, with an ellipsis where it was cut. */
export function cut(text: string, limit: number): string {
  if (text.length <= limit) return text
  return `${startOf(text, limit - 1).trimEnd()}…`
}

/** `2026-10-02` as "2 October 2026". */
function dayInWords(date: string): string {
  const [year, month, day] = date.split('-').map(Number)
  return `${day} ${MONTHS[month - 1]} ${year}`
}

/** A number as the facts carry it: no further than two places. */
function hundredths(value: number): number {
  return Math.round(value * 100) / 100
}

/** "3 strokes", "1 pass". */
function counted(count: number, noun: string, plural: string): string {
  return `${count} ${count === 1 ? noun : plural}`
}

/** The session's name; a piece never saved is called by its key and the day. */
function titleFrom(facts: PieceFacts): string {
  return cut(facts.name ?? `${facts.key}, ${dayInWords(facts.date)}`, TITLE_LIMIT)
}

/**
 * "4 passes of 0:32 each, at 120 bpm": the loop in minutes and seconds, as
 * the page and Export say a length, and the tempo it was made at. The bars
 * underneath are not said: nothing a person reads counts in them.
 */
function lengthFrom(facts: PieceFacts): string {
  const loop = `${formatDuration(facts.loopSec)}${facts.passes === 1 ? '' : ' each'}`
  return `${counted(facts.passes, 'pass', 'passes')} of ${loop}, at ${bpmLabel(facts.bpm)} bpm`
}

/** A sentence saying what it is, then one line for each fact the piece has. */
function descriptionFrom(facts: PieceFacts): string {
  const sounds = facts.sounds.map((sound) => `${sound.name} (${counted(sound.strokes, 'stroke', 'strokes')})`)
  const lines = [
    `An ambient piece in ${facts.key}, made in Ambient Town on ${dayInWords(facts.date)}.`,
    '',
    facts.chords.length > 0 ? `Chords: ${facts.chords.join(', ')}` : null,
    `Instrument: ${facts.instrument}${facts.preset ? `, preset ${facts.preset}` : ''}`,
    sounds.length > 0 ? `Sounds: ${sounds.join(', ')}` : null,
    `Length: ${lengthFrom(facts)}`,
    `Seed: ${facts.seed}`,
  ]
  return cut(lines.filter((line) => line !== null).join('\n'), DESCRIPTION_LIMIT)
}

/**
 * A tag is plain lower-case words. SoundCloud takes the tags as one line with
 * a tag of several words in double quotes, so a quote inside one would end it
 * early; a sound from the local folder is named by its file, so the ending
 * goes; and a sharp or a flat is spelled out, as people type it.
 */
function tagFrom(words: string): string {
  const name = isAudioFileName(words) ? words.slice(0, words.lastIndexOf('.')) : words
  const plain = name
    .toLowerCase()
    .replace(/♯/g, ' sharp')
    .replace(/♭/g, ' flat')
    .replace(/[^\p{L}\p{N}-]+/gu, ' ')
    .trim()
  return startOf(plain, TAG_LIMIT).trimEnd()
}

/** What it is, where it was made, its key, its instrument and its sounds: each once, the first twelve. */
function tagsFrom(facts: PieceFacts): string[] {
  const words = [
    'ambient',
    'ambient town',
    facts.key,
    facts.scale,
    facts.instrument,
    facts.preset ?? '',
    ...facts.sounds.map((sound) => sound.name),
  ]
  const tags = new Set(words.map(tagFrom).filter((tag) => tag.length > 0))
  return [...tags].slice(0, TAG_COUNT_LIMIT)
}
