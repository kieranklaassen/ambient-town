import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio, WaveformPeaks } from '@kieranklaassen/live-mix'

import type { KeepBuffer, KeepGhost, KeptNote, KeptPhrase } from '@/audio/keep-buffer'
import { KEEP_CROSS_SEC } from '@/audio/keep-plan'
import { KEEP_SOURCES, type KeepSource, type LiveEngine, type LoadedSample } from '@/audio/live-engine'
import { compactTake, type TakeSummary } from '@/audio/take-store'
import { nextTakeSampleId, takeNumber, takeUrl } from '@/audio/takes'
import type { Arrangement } from './arrangement'
import type { SampleItem } from './sample-library'
import { TAKE_ROWS, phraseRow } from './take-rows'
import { LOOP_LENGTH_SEC, ROOM_ROWS, createSampleRegion, type SampleRegion } from './timeline-model'
import { worthKeeping } from './use-live-recording'
import { createValueStore, type ReadableValue } from './value-store'

export { KEEP_SOURCES, type KeepSource }

/** Where Keep stands: `keeping` while a section that still rings is waited for, and while it lands. */
export type KeepState = 'idle' | 'keeping'

/** Each channel Keep can listen to, as the transport names it and as its takes are named. */
export const KEEP_SOURCE_LABELS: Record<KeepSource, string> = {
  keys: 'Keys',
  input: 'Input',
  strokes: 'Strokes',
  mix: 'Mix',
}

/** What each channel is, for the picker's hint. */
export const KEEP_SOURCE_HINTS: Record<KeepSource, string> = {
  keys: 'What the keys, a MIDI keyboard and the chords play, after the instrument\'s effects. It shows on the field as it is played, notes and sound, and lands where it shows.',
  input: 'The live input, as takes are recorded. It shows on the field as it is played, and lands where it shows.',
  strokes: 'All painted sound, with every stroke\'s effects and room: the last pass becomes one new brush under Takes.',
  mix: 'Everything, as it leaves the master: the last pass becomes one new brush under Takes.',
}

/** Where the choice of channel is remembered. */
export const KEEP_SOURCE_KEY = 'ambient-live.keep-source'

/** How long the line that says what Keep did stays up. */
export const KEEP_NOTE_MS = 6000

/**
 * Whether a channel's sections are shown and laid on the field. What the person played is;
 * a fold of the strokes or of the mix would play over the strokes it was made
 * from, so it becomes a brush instead.
 */
export function keepLands(source: KeepSource): boolean {
  return source === 'keys' || source === 'input'
}

export function readKeepSource(storage: Pick<Storage, 'getItem'> | null): KeepSource {
  try {
    const stored = storage?.getItem(KEEP_SOURCE_KEY)
    return (KEEP_SOURCES as readonly string[]).includes(stored ?? '') ? (stored as KeepSource) : 'keys'
  } catch {
    return 'keys'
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
  key: string
  /** Names its section: `keep(section)` keeps it. */
  section: number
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
  startSec: number
  durationSec: number
  notes: number
  newest: boolean
}

/** A stroke or a ghost that has been laid, as the search for a line reads it. */
interface Laid {
  startSec: number
  durationSec: number
  row: number
  rows: number
}

/** One section of what the buffer holds, and the line it takes. */
interface PlacedSection {
  row: number
  pieces: KeepGhost[]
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
  ghosts: readonly KeepGhost[],
  strokes: readonly SampleRegion[],
): Map<number, PlacedSection> {
  const sections = new Map<number, KeepGhost[]>()
  for (const ghost of ghosts) {
    const pieces = sections.get(ghost.section)
    if (pieces) pieces.push(ghost)
    else sections.set(ghost.section, [ghost])
  }
  const placed = new Map<number, PlacedSection>()
  const laid: Laid[] = []
  for (const [section, pieces] of sections) {
    const under = [...laid]
    const row = phraseRow([...strokes, ...under], pieces, ROOM_ROWS, TAKE_ROWS, KEEP_MEET_SEC)
    placed.set(section, { row, pieces, under })
    for (const piece of pieces) {
      laid.push({ startSec: piece.startSec, durationSec: piece.durationSec, row, rows: TAKE_ROWS })
    }
  }
  return placed
}

/** The ghosts of what the buffer holds, each section on the first line of the room that is free for it. */
export function keepGhostStrokes(
  ghosts: readonly KeepGhost[],
  keeping: number | null,
  strokes: readonly SampleRegion[],
  colour: number,
): KeepGhostStroke[] {
  const drawn: KeepGhostStroke[] = []
  // Where it is drawn is where it lands: the same line `keep` picks.
  for (const [section, { row, pieces }] of keepSections(ghosts, strokes)) {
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
        key: `${section}-${index}`,
        section,
        colour,
        row,
        rows: TAKE_ROWS,
        startSec: piece.startSec,
        durationSec: piece.durationSec,
        peaks: piece.peaks,
        notes: piece.notes,
        pitches: low <= high ? [low, high] : null,
        newest: piece.newest,
        landing: keeping === section,
      })
    })
  }
  return drawn
}

/** The section drawn at a time on the loop: the newest of them where two overlap. */
export function sectionAt(ghosts: readonly KeepGhost[], atSec: number): number | null {
  for (let index = ghosts.length - 1; index >= 0; index -= 1) {
    const ghost = ghosts[index]!
    if (atSec >= ghost.startSec && atSec <= ghost.startSec + ghost.durationSec) return ghost.section
  }
  return null
}

/** The strokes a kept section lands as: one per pass of the loop it crossed, on one line of the field. */
export function keptStrokes(
  phrase: KeptPhrase,
  sound: { sampleId: number; name: string; url: string; sourceDurationSec: number },
  row: number,
): SampleRegion[] {
  return phrase.layers.map((layer) => ({
    ...createSampleRegion({
      sampleId: sound.sampleId,
      name: sound.name,
      url: sound.url,
      startSec: layer.startSec,
      durationSec: Math.min(layer.durationSec, LOOP_LENGTH_SEC - layer.startSec),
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

/** What the buffer holds: its sections, and the one that is being kept. */
interface Held {
  ghosts: readonly KeepGhost[]
  keeping: number | null
}

const NOTHING_HELD: Held = { ghosts: [], keeping: null }

interface UseKeepOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started: the buffer can be made and begins to listen. */
  started: boolean
  arrangement: Arrangement
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** How far the live input's capture is moved earlier, as takes are. */
  inputLatencySec: () => number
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
}

/**
 * Keep: what was just played becomes paint. One channel always runs into a
 * buffer that holds the last pass of the loop, with nothing armed, and what
 * it holds is drawn on the field as it is played: each section of the
 * playing as a ghost, its sound and its notes, where it would land. Pressing
 * a ghost keeps that section; the Keep button keeps everything that is
 * drawn. A kept section is a take with a stroke for each pass of the loop it
 * crossed.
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
  // Counts the sessions this page has held: a Keep begun in one does not land in the next.
  const sessionRef = useRef(0)

  /** The engine's buffer, made on first use; it starts listening as soon as it exists. */
  const buffer = useCallback(async (): Promise<KeepBuffer | null> => {
    const engine = engineRef.current
    if (!engine) return null
    if (bufferRef.current) return bufferRef.current
    engine.setKeepSource(sourceRef.current)
    const made = await engine.keepBuffer({
      inputLatencySec: () => optionsRef.current.inputLatencySec(),
      onGhost: (ghosts, keeping) => held.set({ ghosts, keeping }),
    })
    // The engine went away while the capture loaded.
    if (engineRef.current !== engine) return null
    bufferRef.current = made
    return made
  }, [engineRef, held])

  // Nothing is armed: the buffer listens from the moment there is sound.
  useEffect(() => {
    if (!started) return
    void buffer().catch(() => {
      // The capture did not load: Keep says so when it is pressed.
    })
    return () => {
      bufferRef.current = null
      held.set(NOTHING_HELD)
    }
  }, [buffer, held, started])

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
      try {
        storage?.setItem(KEEP_SOURCE_KEY, next)
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
    },
    [engineRef, storage],
  )

  /**
   * The session was replaced (New, or a saved one opened): what was played
   * belonged to the one that left. The ghosts go, a Keep that is waiting
   * keeps nothing, and what still rings is not heard as new playing.
   */
  const clear = useCallback(() => {
    sessionRef.current += 1
    bufferRef.current?.clear()
    held.set(NOTHING_HELD)
    setNote(null)
  }, [held])

  /** Keeps one section, the one a ghost names, or with none named everything the buffer holds. */
  const keep = useCallback(async (section?: number): Promise<KeepOutcome> => {
    const refuse = (reason: string, error = false): KeepOutcome => {
      setNote({ text: reason, error })
      return { kept: false, reason }
    }
    // A button hands its click here: only a ghost names a section.
    const named = typeof section === 'number' ? section : undefined
    if (stateRef.current !== 'idle') return { kept: false, reason: 'A section is already being kept.' }
    const engine = engineRef.current
    if (!engine) return refuse('Audio has not started yet.', true)
    const kept = sourceRef.current
    const label = KEEP_SOURCE_LABELS[kept]
    if (kept === 'input' && !engine.liveInputEnabled) {
      return refuse('The live input is off, so there is nothing of it to keep.')
    }
    // The sections its ghost is drawn under, read before the cut takes it out of the buffer.
    const under: readonly Laid[] =
      named === undefined
        ? []
        : (keepSections(held.get().ghosts, arrangement.strokes).get(named)?.under ?? [])
    const session = sessionRef.current
    const left = (): KeepOutcome | null =>
      sessionRef.current === session ? null : { kept: false, reason: 'The session was replaced, so nothing was kept.' }
    stateRef.current = 'keeping'
    setState('keeping')
    try {
      const rolling = await buffer()
      if (!rolling) return refuse('Audio has not started yet.', true)
      const cut = named === undefined ? await rolling.keepAll() : [await rolling.keep(named)]
      const gone = left()
      if (gone) return gone
      const phrases = cut.filter(
        (phrase): phrase is KeptPhrase => phrase !== null && worthKeeping(phrase.durationSec, phrase.audio),
      )
      if (phrases.length === 0) {
        return refuse(
          named === undefined
            ? `Nothing sounded on ${label} in the last ${Math.round(rolling.windowSec)} seconds.`
            : 'That section is no longer in the buffer.',
        )
      }
      const { takeIds, takesReady, ensureSound, onTake, pickBrush } = optionsRef.current
      await takesReady()
      const late = left()
      if (late) return late
      const takes: KeptTake[] = []
      const laid: SampleRegion[] = []
      for (const phrase of phrases) {
        const sampleId = nextTakeSampleId(takeIds.current)
        takeIds.current.add(sampleId)
        const name = `${label} ${takeNumber(sampleId) ?? ''}`.trim()
        const url = takeUrl(sampleId)
        const loaded = await engine.adoptSample(sampleId, phrase.audio)
        const swapped = left()
        if (swapped) return swapped
        const stored = compactTake(phrase.audio)
        onTake(
          {
            id: sampleId,
            name,
            durationSec: loaded.durationSec,
            channelCount: stored.channels.length,
            sampleRate: stored.sampleRate,
            createdAt: Date.now(),
          },
          stored,
          loaded,
        )
        let strokes: SampleRegion[] = []
        if (keepLands(kept)) {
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
          strokes = keptStrokes(phrase, { sampleId, name, url, sourceDurationSec: loaded.durationSec }, row)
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

  /** Keeps the section drawn at a time on the loop; everything that is drawn when no time is given. */
  const keepAt = useCallback(
    async (atSec?: number): Promise<KeepOutcome> => {
      if (typeof atSec !== 'number') return keep()
      const section = sectionAt(held.get().ghosts, atSec)
      if (section === null) {
        const reason = `No section of what was played is drawn at ${atSec.toFixed(1)} s.`
        setNote({ text: reason, error: false })
        return { kept: false, reason }
      }
      return keep(section)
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
