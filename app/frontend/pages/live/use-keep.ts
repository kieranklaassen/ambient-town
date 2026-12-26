import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio, WaveformPeaks } from '@kieranklaassen/live-mix'
import type { KeyTuning } from '@kieranklaassen/live-mix/dsp'

import { sameFingers } from '@/audio/finger-notes'
import type { KeepBuffer, KeepGhost, KeptNote, KeptPhrase } from '@/audio/keep-buffer'
import { loopFromSec, loopToSec, pieceSecOf, playedLoop } from '@/audio/loop-brace'
import { KEEP_CROSS_SEC } from '@/audio/keep-plan'
import {
  KEEP_SOURCES,
  type KeepChannel,
  type KeepSource,
  type LiveEngine,
  type LoadedSample,
} from '@/audio/live-engine'
import { takeNotes } from '@/audio/take-notes'
import { compactTake, type TakeSummary } from '@/audio/take-store'
import { nextTakeSampleId, takeNumber, takeUrl } from '@/audio/takes'
import type { Arrangement } from './arrangement'
import type { SampleItem } from './sample-library'
import { TAKE_ROWS, phraseRow } from './take-rows'
import { ROOM_ROWS, createSampleRegion, type SampleRegion } from './timeline-model'
import { worthKeeping } from './use-live-recording'
import { createValueStore, type ReadableValue } from './value-store'

export { KEEP_SOURCES, type KeepChannel, type KeepSource }

/** Where Keep stands: `keeping` while a section that still rings is waited for, and while it lands. */
export type KeepState = 'idle' | 'keeping'

/** Each thing Keep can listen to, as the transport names it and as its takes are named. */
export const KEEP_SOURCE_LABELS: Record<KeepSource, string> = {
  played: 'Played',
  keys: 'Keys',
  input: 'Input',
  strokes: 'Sounds',
  mix: 'Mix',
}

/** The same as the list beside Keep says them, each the end of one sentence: "Keep what I played". */
export const KEEP_SOURCE_ROWS: Record<KeepSource, string> = {
  played: 'what I played',
  keys: 'the keys',
  input: 'the mic',
  strokes: 'the sounds',
  mix: 'the mix',
}

/** What each channel is, for the picker's hint. */
export const KEEP_SOURCE_HINTS: Record<KeepSource, string> = {
  played: 'Everything you play by hand: the keys, a MIDI keyboard and the chords, and the live input while it is on. Each shows on the field as it is played and lands where it shows, as a sound of its own. A voice that plays the Keys is kept as the notes it played, and not as the microphone beside them, unless Sing is told to keep the voice too.',
  keys: 'What the keys, a MIDI keyboard and the chords play, after the instrument\'s effects. It shows on the field as it is played, notes and sound, and lands where it shows.',
  input: 'The live input, as takes are recorded. It shows on the field as it is played, and lands where it shows.',
  strokes: 'All painted sound, with every stroke\'s effects and room: the last pass becomes one new brush under Takes.',
  mix: 'Everything, as it leaves the master, before the limiter\'s Auto gain turns it up: the last pass becomes one new brush under Takes, which the limiter does not turn up a second time when it is played.',
}

/** What each choice is called in the middle of a sentence: "what … sounds", "3 s of …". */
export const KEEP_SOURCE_SAID: Record<KeepSource, string> = {
  played: 'your playing',
  keys: 'Keys',
  input: 'Input',
  strokes: 'Sounds',
  mix: 'Mix',
}

/**
 * Where the choice is remembered. Not the name it had while Keep listened to
 * one channel only: a choice made then does not hold the input out now.
 */
export const KEEP_SOURCE_KEY = 'ambient-live.keep-from'

/** The channels a choice listens to: one, or the keys and the live input for everything played. */
export function keepChannels(source: KeepSource): readonly KeepChannel[] {
  return source === 'played' ? ['keys', 'input'] : [source]
}

/** How long the line that says what Keep did stays up. */
export const KEEP_NOTE_MS = 6000

/**
 * Whether a channel's sections are shown and laid on the field. What the person played is;
 * a fold of the strokes or of the mix would play over the strokes it was made
 * from, so it becomes a brush instead.
 */
export function keepLands(source: KeepSource): boolean {
  return source === 'played' || source === 'keys' || source === 'input'
}

export function readKeepSource(storage: Pick<Storage, 'getItem'> | null): KeepSource {
  try {
    const stored = storage?.getItem(KEEP_SOURCE_KEY)
    return (KEEP_SOURCES as readonly string[]).includes(stored ?? '') ? (stored as KeepSource) : 'played'
  } catch {
    return 'played'
  }
}

/** A section that was kept: the take it became, and where it was laid. */
export interface KeptTake {
  soundId: number
  name: string
  durationSec: number
  /** The strokes it laid on the field; none when the section became a brush. */
  strokes: readonly SampleRegion[]
  /** How many notes were struck in it; 0 for a channel that is not played with notes. */
  notes: number
}

/** What a Keep did: the sections it kept, oldest first. */
export type KeepOutcome = { kept: true; takes: readonly KeptTake[] } | { kept: false; reason: string }

/**
 * Sections of one playing meet by a crossfade's length, and a stroke that
 * only meets another by that much shares its line: the two fade across there.
 */
export const KEEP_MEET_SEC = KEEP_CROSS_SEC + 0.05

/**
 * A section of what the buffer holds, as the field draws it: the sound and
 * the notes, where they would land. A section that runs past the end of the
 * loop is two of these.
 */
export interface KeepGhostStroke {
  /**
   * Names its section for as long as it is drawn, and never another: the window moves on under the oldest section,
   * which is called another thing each time it does (`lasting`), and what is drawn of it stays the same box on the
   * page. It ends in `-0` on the first piece of a section.
   */
  key: string
  /** Names its section on its channel: `keep(section, from)` keeps it. */
  section: number
  /** The channel it was played on. */
  from: KeepChannel
  colour: number
  row: number
  rows: number
  startSec: number
  durationSec: number
  peaks: WaveformPeaks
  notes: readonly KeptNote[]
  /** The lowest and highest note of its section, so its pieces are drawn to one scale. */
  pitches: readonly [number, number] | null
  /** The one that is still being played. */
  newest: boolean
  /** It is being kept: its ring is waited for, or it is on its way onto the field. */
  landing: boolean
}

/** A section as the agent is told of it. */
export interface KeepSection {
  /** The channel it was played on. */
  from: KeepChannel
  startSec: number
  durationSec: number
  notes: number
  newest: boolean
}

/**
 * A Keep that is not the plain one: Sing's, which keeps what was sung of one
 * channel and may make something else of it on the way (`use-sing.ts`).
 */
export interface KeepHow {
  /** Only what these channels hold is kept; left out, every channel Keep listens to. */
  only?: readonly KeepChannel[]
  /**
   * What a section becomes before it is a take: the same section, another
   * made from it, or null for one there is nothing to make of.
   */
  shape?: (phrase: KeptPhrase, from: KeepChannel) => KeptPhrase | null
  /** What a channel's takes are called here, in place of the channel's own name. */
  label?: (from: KeepChannel) => string | undefined
  /** What to say when there was nothing to keep. */
  nothing?: (windowSec: number) => string
  /**
   * What is kept was made elsewhere and is handed in here, in place of what
   * the buffers hold: a record mode's own voice (`record-voice.ts`). Each
   * lands as a take with its strokes like a section of the keys, under
   * `label`; the buffers and their ghosts are left as they are. One that
   * names itself (`label`) is called that; one with `lay` false is a take
   * with no stroke, under Takes, and the last such becomes the brush.
   */
  bring?: () => Promise<readonly BroughtPhrase[]>
}

/** A phrase handed to Keep ready-made: it may name itself, and may be a take with no stroke. */
export interface BroughtPhrase extends KeptPhrase {
  label?: string
  lay?: boolean
}

/** A stroke or a ghost that has been laid, as the search for a line reads it. */
interface Laid {
  startSec: number
  durationSec: number
  row: number
  rows: number
}

/** A stretch of what a buffer holds, with the channel it was played on. */
export interface PlayedGhost extends KeepGhost {
  from: KeepChannel
}

/** A section by name: the channel it was played on, and what its buffer calls it. */
export interface SectionName {
  from: KeepChannel
  section: number
}

/** Two channels are heard on one audio clock: a section's number alone does not say which it is on. */
function sectionId({ from, section }: SectionName): string {
  return `${from}:${section}`
}

/** One section of what the buffer holds, and the line it takes. */
interface PlacedSection {
  from: KeepChannel
  section: number
  row: number
  pieces: PlayedGhost[]
  /** The sections drawn before it, where they were laid: it is placed clear of them. */
  under: readonly Laid[]
}

/**
 * Each section of what the buffer holds and the line it takes, oldest first:
 * a section is laid against the field and against the sections before it, as
 * `keep` lays them, so two that cover the same stretch of the loop stack
 * instead of sharing a line.
 */
function keepSections(
  ghosts: readonly PlayedGhost[],
  strokes: readonly SampleRegion[],
): Map<string, PlacedSection> {
  const sections = new Map<string, PlayedGhost[]>()
  for (const ghost of ghosts) {
    const pieces = sections.get(sectionId(ghost))
    if (pieces) pieces.push(ghost)
    else sections.set(sectionId(ghost), [ghost])
  }
  const placed = new Map<string, PlacedSection>()
  const laid: Laid[] = []
  for (const [id, pieces] of sections) {
    const under = [...laid]
    const row = phraseRow([...strokes, ...under], pieces, ROOM_ROWS, TAKE_ROWS, KEEP_MEET_SEC)
    const { from, section } = pieces[0]!
    placed.set(id, { from, section, row, pieces, under })
    for (const piece of pieces) {
      laid.push({ startSec: piece.startSec, durationSec: piece.durationSec, row, rows: TAKE_ROWS })
    }
  }
  return placed
}

/** The ghosts of what the buffer holds, each section on the first line of the room that is free for it. */
export function keepGhostStrokes(
  ghosts: readonly PlayedGhost[],
  keeping: readonly SectionName[],
  strokes: readonly SampleRegion[],
  colour: number,
): KeepGhostStroke[] {
  const drawn: KeepGhostStroke[] = []
  const landing = new Set(keeping.map(sectionId))
  // Where it is drawn is where it lands: the same line `keep` picks.
  for (const [id, { from, section, row, pieces }] of keepSections(ghosts, strokes)) {
    let low = Infinity
    let high = -Infinity
    for (const piece of pieces) {
      for (const note of piece.notes) {
        low = Math.min(low, note.pitch)
        high = Math.max(high, note.pitch)
      }
    }
    pieces.forEach((piece, index) => {
      drawn.push({
        key: `${from}-${piece.lasting ?? section}-${index}`,
        section,
        from,
        colour,
        row,
        rows: TAKE_ROWS,
        startSec: piece.startSec,
        durationSec: piece.durationSec,
        peaks: piece.peaks,
        notes: piece.notes,
        pitches: low <= high ? [low, high] : null,
        newest: piece.newest,
        landing: landing.has(id),
      })
    })
  }
  return drawn
}

/** Whether two outlines are drawn the same. */
function samePeaks(a: WaveformPeaks, b: WaveformPeaks): boolean {
  if (a === b) return true
  if (a.max.length !== b.max.length) return false
  for (let index = 0; index < a.max.length; index += 1) {
    if (a.max[index] !== b.max[index] || a.min[index] !== b.min[index]) return false
  }
  return true
}

function sameNotes(a: readonly KeptNote[], b: readonly KeptNote[]): boolean {
  if (a === b) return true
  return (
    a.length === b.length &&
    a.every((note, index) => {
      const other = b[index]!
      return note.pitch === other.pitch && note.startSec === other.startSec && note.durationSec === other.durationSec && note.gain === other.gain && sameFingers(note.fingers, other.fingers)
    })
  )
}

/** Whether two ghosts are drawn the same and do the same: the buffer says all of them again for each that has changed. */
export function sameGhostStroke(a: KeepGhostStroke, b: KeepGhostStroke): boolean {
  return (
    a === b ||
    (a.key === b.key &&
      a.section === b.section &&
      a.from === b.from &&
      a.colour === b.colour &&
      a.row === b.row &&
      a.rows === b.rows &&
      a.startSec === b.startSec &&
      a.durationSec === b.durationSec &&
      a.newest === b.newest &&
      a.landing === b.landing &&
      a.pitches?.[0] === b.pitches?.[0] &&
      a.pitches?.[1] === b.pitches?.[1] &&
      sameNotes(a.notes, b.notes) &&
      samePeaks(a.peaks, b.peaks))
  )
}

/**
 * The section drawn at a time on the loop: the newest of them where two
 * overlap, of the channel `from` names when it names one.
 */
export function sectionAt(
  ghosts: readonly PlayedGhost[],
  atSec: number,
  from?: KeepChannel,
): SectionName | null {
  for (let index = ghosts.length - 1; index >= 0; index -= 1) {
    const ghost = ghosts[index]!
    if (from !== undefined && ghost.from !== from) continue
    if (atSec >= ghost.startSec && atSec <= ghost.startSec + ghost.durationSec) {
      return { from: ghost.from, section: ghost.section }
    }
  }
  return null
}

/**
 * What a keep buffer or a record mode says, put on the piece's timeline. They
 * count with the transport, from the start of the loop that plays; under a
 * loop brace that is the brace's start (`audio/loop-brace.ts`), and where it
 * comes onto the field each start is a time of the timeline. With no brace on
 * these are the same seconds, and the list is handed back as it came.
 */
function onTimeline<T extends { startSec: number }>(placed: readonly T[]): T[] {
  return playedLoop() ? placed.map((each) => ({ ...each, startSec: pieceSecOf(each.startSec) })) : (placed as T[])
}

/** The strokes a kept section lands as: one per pass of the loop it crossed, on one line of the field. */
export function keptStrokes(
  phrase: KeptPhrase,
  sound: { sampleId: number; name: string; url: string; sourceDurationSec: number },
  row: number,
  earlierSec = 0,
): SampleRegion[] {
  return phrase.layers.map((layer) => ({
    ...createSampleRegion({
      sampleId: sound.sampleId,
      name: sound.name,
      url: sound.url,
      // Moved earlier where it sounded late, as far as the start of the loop that plays: of the field, unless a loop brace is on.
      startSec: Math.max(loopFromSec(), layer.startSec - Math.max(0, earlierSec)),
      durationSec: Math.min(layer.durationSec, loopToSec() - layer.startSec),
      sourceDurationSec: sound.sourceDurationSec,
      row,
      rows: TAKE_ROWS,
      fixedLength: true,
    }),
    offsetSec: layer.offsetSec,
    fadeInSec: layer.fadeInSec,
    fadeOutSec: layer.fadeOutSec,
  }))
}

/** What one buffer last said it holds: its sections, and the one that is being kept. */
interface Heard {
  ghosts: readonly KeepGhost[]
  keeping: number | null
}

const NOTHING_HEARD: Heard = { ghosts: [], keeping: null }

/** What Keep holds: the sections of every channel it listens to, and the ones that are being kept. */
interface Held {
  ghosts: readonly PlayedGhost[]
  keeping: readonly SectionName[]
}

const NOTHING_HELD: Held = { ghosts: [], keeping: [] }

/**
 * What Keep holds, from what its buffers last said: the first buffer's
 * channel, and the live input from the buffer of its own that holds it in
 * both the choices that listen to it.
 */
function heldBy(source: KeepSource, first: Heard, input: Heard): Held {
  const heard: [KeepChannel, Heard][] =
    source === 'played'
      ? [['keys', first], ['input', input]]
      : source === 'input'
        ? [['input', input]]
        : [[source, first]]
  const ghosts: PlayedGhost[] = []
  const keeping: SectionName[] = []
  for (const [from, { ghosts: sections, keeping: section }] of heard) {
    for (const ghost of sections) ghosts.push({ ...ghost, from })
    if (section !== null) keeping.push({ from, section })
  }
  return ghosts.length === 0 && keeping.length === 0 ? NOTHING_HELD : { ghosts, keeping }
}

interface UseKeepOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started: the buffer can be made and begins to listen. */
  started: boolean
  arrangement: Arrangement
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** How far the live input's capture is moved earlier, as takes are. */
  inputLatencySec: () => number
  /** The live input is on: with everything played kept, it gets a buffer of its own. */
  inputOn?: boolean
  /** A take is being recorded: the input is not offered to Keep as well, the take keeps it. */
  recording?: boolean
  /** Every take id in use, and a promise that the stored ones are among them. */
  takeIds: RefObject<Set<number>>
  takesReady: () => Promise<void>
  /** The colour the next new sound will be given, for the ghost. */
  nextColour: number
  ensureSound: (sampleId: number, name: string, url: string) => void
  /** A phrase has been kept and decoded: list it, keep it, show its waveform. */
  onTake: (summary: TakeSummary, audio: PlanarAudio, loaded: LoadedSample) => void
  /** Makes a kept fold the brush. */
  pickBrush: (sample: SampleItem) => void
  /**
   * How much earlier than it sounded a channel's section lands, in seconds:
   * notes that a sung line played were struck a moment after they were sung.
   * Left out, a section lands where it sounded.
   */
  earlierSec?: (from: KeepChannel) => number
  /** What the keys are tuned against now: a take's notes are written as the keys that were struck. Left out, Equal. */
  keysTuning?: () => KeyTuning
}

/**
 * Keep: what was just played becomes paint. What is played always runs into
 * a buffer that holds the last pass of the loop, with nothing armed: the
 * keys into one and, while it is on, the live input into another. What they
 * hold is drawn on the field as it is played: each section of the playing as
 * a ghost, its sound and its notes, where it would land. Pressing a ghost
 * keeps that section; the Keep button keeps everything that is drawn. A kept
 * section is a take with a stroke for each pass of the loop it crossed.
 */
export function useKeep(options: UseKeepOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, arrangement, storage } = options
  const [source, setSourceState] = useState<KeepSource>(() => readKeepSource(storage))
  const sourceRef = useRef(source)
  const [state, setState] = useState<KeepState>('idle')
  const stateRef = useRef(state)
  // What the buffer holds. It says so again every moment something is in it,
  // so this is kept out of the page's state: what draws it listens for it, and
  // the page is not rendered again each time.
  const [held] = useState(() => createValueStore<Held>(NOTHING_HELD))
  const [note, setNote] = useState<{ text: string; error: boolean } | null>(null)
  const bufferRef = useRef<KeepBuffer | null>(null)
  const inputBufferRef = useRef<KeepBuffer | null>(null)
  // What each buffer last said it holds; the store is put together from the two.
  const heardRef = useRef({ first: NOTHING_HEARD, input: NOTHING_HEARD })
  // Counts the sessions this page has held: a Keep begun in one does not land in the next.
  const sessionRef = useRef(0)

  const say = useCallback(() => {
    held.set(heldBy(sourceRef.current, heardRef.current.first, heardRef.current.input))
  }, [held])

  /** The engine's buffer, made on first use; it starts listening as soon as it exists. */
  const buffer = useCallback(async (): Promise<KeepBuffer | null> => {
    const engine = engineRef.current
    if (!engine) return null
    if (bufferRef.current) return bufferRef.current
    engine.setKeepSource(sourceRef.current)
    const made = await engine.keepBuffer({
      inputLatencySec: () => optionsRef.current.inputLatencySec(),
      onGhost: (ghosts, keeping) => {
        heardRef.current.first = { ghosts: onTimeline(ghosts), keeping }
        say()
      },
    })
    // The engine went away while the capture loaded.
    if (engineRef.current !== engine) return null
    bufferRef.current = made
    return made
  }, [engineRef, say])

  /** The live input's own buffer, which holds it in both the choices that listen to it. */
  const inputBuffer = useCallback(async (): Promise<KeepBuffer | null> => {
    const engine = engineRef.current
    if (!engine) return null
    if (inputBufferRef.current) return inputBufferRef.current
    const made = await engine.keepInputBuffer({
      inputLatencySec: () => optionsRef.current.inputLatencySec(),
      onGhost: (ghosts, keeping) => {
        heardRef.current.input = { ghosts: onTimeline(ghosts), keeping }
        say()
      },
    })
    if (engineRef.current !== engine) return null
    inputBufferRef.current = made
    return made
  }, [engineRef, say])

  // Nothing is armed: the buffer listens from the moment there is sound.
  useEffect(() => {
    if (!started) return
    void buffer().catch(() => {
      // The capture did not load: Keep says so when it is pressed.
    })
    return () => {
      bufferRef.current = null
      inputBufferRef.current = null
      heardRef.current = { first: NOTHING_HEARD, input: NOTHING_HEARD }
      held.set(NOTHING_HELD)
    }
  }, [buffer, held, started])

  // And the live input from the moment it is on, once it has been on at all.
  const { inputOn = false, recording = false } = options
  useEffect(() => {
    if (!started || !inputOn || !keepChannels(source).includes('input')) return
    void inputBuffer().catch(() => {
      // Without it the keys are still kept.
    })
  }, [inputBuffer, inputOn, source, started])

  // What a take is recording it keeps: Keep does not offer the same playing again.
  useEffect(() => {
    if (!started) return
    engineRef.current?.holdKeepInput(recording)
  }, [engineRef, recording, started])

  useEffect(() => {
    if (!note) return
    const timer = setTimeout(() => setNote(null), KEEP_NOTE_MS)
    return () => clearTimeout(timer)
  }, [note])

  const setSource = useCallback(
    (next: KeepSource) => {
      sourceRef.current = next
      setSourceState(next)
      engineRef.current?.setKeepSource(next)
      // The engine has let go of what no longer belongs; what is shown follows what the buffers say next.
      say()
      try {
        storage?.setItem(KEEP_SOURCE_KEY, next)
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [engineRef, say, storage],
  )

  /**
   * The session was replaced (New, or a saved one opened): what was played
   * belonged to the one that left. The ghosts go, a Keep that is waiting
   * keeps nothing, and what still rings is not heard as new playing.
   */
  const clear = useCallback(() => {
    sessionRef.current += 1
    bufferRef.current?.clear()
    inputBufferRef.current?.clear()
    heardRef.current = { first: NOTHING_HEARD, input: NOTHING_HEARD }
    held.set(NOTHING_HELD)
    setNote(null)
  }, [held])

  /**
   * Keeps one section, the one a ghost names (its number, and the channel it
   * was played on), or with none named everything that is held.
   */
  const keep = useCallback(async (section?: number, from?: KeepChannel, how?: KeepHow): Promise<KeepOutcome> => {
    const refuse = (reason: string, error = false): KeepOutcome => {
      setNote({ text: reason, error })
      return { kept: false, reason }
    }
    if (stateRef.current !== 'idle') return { kept: false, reason: 'A section is already being kept.' }
    const engine = engineRef.current
    if (!engine) return refuse('Audio has not started yet.', true)
    const kept = sourceRef.current
    const [first] = keepChannels(kept) as [KeepChannel, ...KeepChannel[]]
    // A button hands its click here: only a ghost names a section.
    const named: SectionName | undefined =
      typeof section === 'number' ? { section, from: typeof from === 'string' ? from : first } : undefined
    if (!how?.bring && kept === 'input' && !engine.liveInputEnabled) {
      return refuse('The live input is off, so there is nothing of it to keep.')
    }
    // The sections its ghost is drawn under, read before the cut takes it out of the buffer.
    const under: readonly Laid[] =
      named === undefined
        ? []
        : (keepSections(held.get().ghosts, arrangement.strokes).get(sectionId(named))?.under ?? [])
    const session = sessionRef.current
    const left = (): KeepOutcome | null =>
      sessionRef.current === session ? null : { kept: false, reason: 'The session was replaced, so nothing was kept.' }
    stateRef.current = 'keeping'
    setState('keeping')
    try {
      const rolling = await buffer()
      if (!rolling) return refuse('Audio has not started yet.', true)
      // The live input's own buffer, once the input has been on while Keep listens to it.
      const beside = keepChannels(kept).includes('input') ? inputBufferRef.current : null
      let cut: { phrase: BroughtPhrase | null; from: KeepChannel }[]
      if (how?.bring) {
        // Made by a voice of its own: it lands as the keys' playing does, whatever Keep listens to.
        cut = (await how.bring()).map((phrase) => ({ phrase, from: 'keys' as const }))
      } else if (named === undefined) {
        // Each channel waits for its own sound to die away, side by side.
        const wanted = (channel: KeepChannel) => how?.only === undefined || how.only.includes(channel)
        const [keys, input] = await Promise.all([
          wanted(first) ? rolling.keepAll() : [],
          beside && wanted('input') ? beside.keepAll() : [],
        ])
        cut = [
          ...keys.map((phrase) => ({ phrase, from: first })),
          ...input.map((phrase) => ({ phrase, from: 'input' as const })),
        ]
      } else {
        const holder = named.from === 'input' && beside ? beside : rolling
        cut = [{ phrase: holder ? await holder.keep(named.section) : null, from: named.from }]
      }
      const gone = left()
      if (gone) return gone
      const phrases = cut
        .filter(
          (one): one is { phrase: BroughtPhrase; from: KeepChannel } =>
            one.phrase !== null && worthKeeping(one.phrase.durationSec, one.phrase.audio),
        )
        .flatMap((one) => {
          const shaped: BroughtPhrase | null = how?.shape ? how.shape(one.phrase, one.from) : one.phrase
          // Cut and shaped where the transport counts; laid where that is on the piece's timeline.
          return shaped ? [{ phrase: { ...shaped, layers: onTimeline(shaped.layers) }, from: one.from }] : []
        })
      if (phrases.length === 0) {
        const window = Math.round(rolling.windowSec)
        return refuse(
          named !== undefined
            ? 'That section is no longer in the buffer.'
            : how?.nothing
              ? how.nothing(window)
              : kept === 'played'
                ? `Nothing was played in the last ${window} seconds.`
                : `Nothing was heard on ${KEEP_SOURCE_LABELS[kept]} in the last ${window} seconds.`,
        )
      }
      const { takeIds, takesReady, ensureSound, onTake, pickBrush } = optionsRef.current
      await takesReady()
      const late = left()
      if (late) return late
      const takes: KeptTake[] = []
      const laid: SampleRegion[] = []
      for (const { phrase, from: channel } of phrases) {
        const sampleId = nextTakeSampleId(takeIds.current)
        takeIds.current.add(sampleId)
        const name = `${phrase.label ?? how?.label?.(channel) ?? KEEP_SOURCE_LABELS[channel]} ${takeNumber(sampleId) ?? ''}`.trim()
        const url = takeUrl(sampleId)
        // The engine holds the take as it is stored. A stroke off the middle is panned by one law
        // for one channel and another for two: held as it was heard, it would sound here unlike
        // it does once the page has read it back.
        const stored = compactTake(phrase.audio)
        const loaded = await engine.adoptSample(sampleId, stored).catch((failure: unknown) => {
          // Nothing was made of it: its number goes back, as a recorded layer's does.
          takeIds.current.delete(sampleId)
          throw failure
        })
        const played = takeNotes(phrase.notes, optionsRef.current.keysTuning?.())
        const swapped = left()
        if (swapped) {
          // No take is made for the session that left either.
          takeIds.current.delete(sampleId)
          return swapped
        }
        onTake(
          {
            id: sampleId,
            name,
            durationSec: loaded.durationSec,
            channelCount: stored.channels.length,
            sampleRate: stored.sampleRate,
            createdAt: Date.now(),
            ...(played ? { notes: played } : {}),
          },
          stored,
          loaded,
        )
        let strokes: SampleRegion[] = []
        if (keepLands(channel) && phrase.lay !== false) {
          ensureSound(sampleId, name, url)
          // The line its ghost was drawn on: laid against the field and the
          // sections before it, but over what it was finally cut to, which a
          // ring waited for may have carried past the end of the loop.
          const row = phraseRow(
            [...arrangement.strokes, ...under, ...laid],
            phrase.layers,
            ROOM_ROWS,
            TAKE_ROWS,
            KEEP_MEET_SEC,
          )
          strokes = keptStrokes(
            phrase,
            { sampleId, name, url, sourceDurationSec: loaded.durationSec },
            row,
            optionsRef.current.earlierSec?.(channel) ?? 0,
          )
          laid.push(...strokes)
        } else {
          pickBrush({ id: sampleId, name, url })
        }
        takes.push({ soundId: sampleId, name, durationSec: phrase.durationSec, strokes, notes: phrase.notes.length })
      }
      const seconds = takes.reduce((total, take) => total + take.durationSec, 0).toFixed(1)
      const what = takes.length === 1 ? takes[0]!.name : `${takes.length} takes`
      if (laid.length > 0) {
        // One step, however many sections: a section that ran past the end of the loop is two strokes of one take.
        arrangement.commit([...arrangement.strokes, ...laid], 'Keep what was played')
        setNote({ text: `Kept ${seconds} s as ${what}.`, error: false })
      } else {
        setNote({ text: `Kept ${seconds} s as ${what}, under Takes. It is the brush now.`, error: false })
      }
      return { kept: true, takes }
    } catch (failure) {
      return refuse(failure instanceof Error ? failure.message : String(failure), true)
    } finally {
      stateRef.current = 'idle'
      setState('idle')
    }
  }, [arrangement, buffer, engineRef, held])

  /**
   * Keeps the section drawn at a time on the loop, of the channel `from`
   * names when it names one; everything that is drawn when no time is given.
   */
  const keepAt = useCallback(
    async (atSec?: number, from?: KeepChannel): Promise<KeepOutcome> => {
      if (typeof atSec !== 'number') return keep()
      const named = sectionAt(held.get().ghosts, atSec, from)
      if (named === null) {
        const reason = `No section of what was played is drawn at ${atSec.toFixed(1)} s.`
        setNote({ text: reason, error: false })
        return { kept: false, reason }
      }
      return keep(named.section, named.from)
    },
    [held, keep],
  )

  // What the buffer holds, drawn where it would land. A fold has no place on the field.
  // Read and listened for where it is drawn: it is worked out once for each thing the buffer says.
  const strokes = arrangement.strokes
  const { nextColour } = options
  const ghosts: ReadableValue<readonly KeepGhostStroke[]> = useMemo(() => {
    let from: Held | null = null
    let drawn: readonly KeepGhostStroke[] = NO_GHOSTS
    return {
      get() {
        const now = held.get()
        if (now !== from) {
          from = now
          drawn =
            !keepLands(source) || now.ghosts.length === 0
              ? NO_GHOSTS
              : keepGhostStrokes(now.ghosts, now.keeping, strokes, nextColour)
        }
        return drawn
      },
      subscribe: held.subscribe,
    }
  }, [source, held, strokes, nextColour])

  /** Seconds of everything the buffer holds: what the Keep button would keep right now. */
  const heldSec: ReadableValue<number> = useMemo(
    () => ({
      get: () => held.get().ghosts.reduce((total, ghost) => total + ghost.durationSec, 0),
      subscribe: held.subscribe,
    }),
    [held],
  )

  /** The sections the buffer holds now, as the agent is told of them. */
  const sections = useCallback(
    (): readonly KeepSection[] =>
      held.get().ghosts.map((ghost) => ({
        from: ghost.from,
        startSec: ghost.startSec,
        durationSec: ghost.durationSec,
        notes: ghost.notes.length,
        newest: ghost.newest,
      })),
    [held],
  )

  return {
    state,
    source,
    setSource,
    keep,
    keepAt,
    clear,
    ghosts,
    sections,
    heldSec,
    note,
    clearNote: () => setNote(null),
  }
}

const NO_GHOSTS: readonly KeepGhostStroke[] = []

export type Keep = ReturnType<typeof useKeep>
