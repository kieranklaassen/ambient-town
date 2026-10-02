import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { PlanarAudio } from '@kieranklaassen/live-mix'

import type { KeepBuffer, KeepGhost, KeptPhrase } from '@/audio/keep-buffer'
import { KEEP_SOURCES, type KeepSource, type LiveEngine, type LoadedSample } from '@/audio/live-engine'
import { compactTake, type TakeSummary } from '@/audio/take-store'
import { nextTakeSampleId, takeNumber, takeUrl } from '@/audio/takes'
import type { Arrangement } from './arrangement'
import type { SampleItem } from './sample-library'
import { TAKE_ROWS, phraseRow } from './take-rows'
import { LOOP_LENGTH_SEC, createSampleRegion, type SampleRegion } from './timeline-model'
import { worthKeeping, type RecordingStroke } from './use-live-recording'

export { KEEP_SOURCES, type KeepSource }

/** Where Keep stands: `keeping` while a phrase that still rings is waited for, and while it lands. */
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
  keys: 'What the keys, a MIDI keyboard and the chords play, after the instrument\'s effects. It lands on the field where it was played.',
  input: 'The live input, as takes are recorded. It lands on the field where it was played.',
  strokes: 'All painted sound, with every stroke\'s effects and room: the last pass becomes one new brush under Takes.',
  mix: 'Everything, as it leaves the master: the last pass becomes one new brush under Takes.',
}

/** Where the choice of channel is remembered. */
export const KEEP_SOURCE_KEY = 'ambient-live.keep-source'

/** How long the line that says what Keep did stays up. */
export const KEEP_NOTE_MS = 6000

/**
 * Whether a channel's phrase is laid on the field. What the person played is;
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

/** What a Keep did. */
export type KeepOutcome =
  | {
      kept: true
      soundId: number
      name: string
      durationSec: number
      /** The strokes it laid on the field; none when the phrase became a brush. */
      strokes: readonly SampleRegion[]
    }
  | { kept: false; reason: string }

/** The strokes a kept phrase lands as: one per pass of the loop it crossed, on one line of the field. */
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

interface UseKeepOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Audio has started: the buffer can be made and begins to listen. */
  started: boolean
  arrangement: Arrangement
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** How far the live input's capture is moved earlier, as takes are. */
  inputLatencySec: () => number
  /** How many rows the paint field shows. */
  fieldRows: () => number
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
 * buffer that holds the last pass of the loop, with nothing armed; Keep cuts
 * the phrase out of it and lays it on the field where it was played, as a
 * take with a stroke for each pass it crossed. What it would lay down is
 * drawn on the field as a ghost while it is still only in the buffer.
 */
export function useKeep(options: UseKeepOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, started, arrangement, storage } = options
  const [source, setSourceState] = useState<KeepSource>(() => readKeepSource(storage))
  const sourceRef = useRef(source)
  const [state, setState] = useState<KeepState>('idle')
  const stateRef = useRef(state)
  const [held, setHeld] = useState<{ ghosts: readonly KeepGhost[]; keeping: boolean }>({
    ghosts: [],
    keeping: false,
  })
  const [note, setNote] = useState<{ text: string; error: boolean } | null>(null)
  const bufferRef = useRef<KeepBuffer | null>(null)

  /** The engine's buffer, made on first use; it starts listening as soon as it exists. */
  const buffer = useCallback(async (): Promise<KeepBuffer | null> => {
    const engine = engineRef.current
    if (!engine) return null
    if (bufferRef.current) return bufferRef.current
    engine.setKeepSource(sourceRef.current)
    const made = await engine.keepBuffer({
      inputLatencySec: () => optionsRef.current.inputLatencySec(),
      onGhost: (ghosts, keeping) => setHeld({ ghosts, keeping }),
    })
    // The engine went away while the capture loaded.
    if (engineRef.current !== engine) return null
    bufferRef.current = made
    return made
  }, [engineRef])

  // Nothing is armed: the buffer listens from the moment there is sound.
  useEffect(() => {
    if (!started) return
    void buffer().catch(() => {
      // The capture did not load: Keep says so when it is pressed.
    })
    return () => {
      bufferRef.current = null
      setHeld({ ghosts: [], keeping: false })
    }
  }, [buffer, started])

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

  const keep = useCallback(async (): Promise<KeepOutcome> => {
    const refuse = (reason: string, error = false): KeepOutcome => {
      setNote({ text: reason, error })
      return { kept: false, reason }
    }
    if (stateRef.current !== 'idle') return { kept: false, reason: 'A phrase is already being kept.' }
    const engine = engineRef.current
    if (!engine) return refuse('Audio has not started yet.', true)
    const kept = sourceRef.current
    const label = KEEP_SOURCE_LABELS[kept]
    if (kept === 'input' && !engine.liveInputEnabled) {
      return refuse('The live input is off, so there is nothing of it to keep.')
    }
    stateRef.current = 'keeping'
    setState('keeping')
    try {
      const rolling = await buffer()
      if (!rolling) return refuse('Audio has not started yet.', true)
      const phrase = await rolling.keep()
      if (!phrase || !worthKeeping(phrase.durationSec, phrase.audio)) {
        return refuse(`Nothing sounded on ${label} in the last ${Math.round(rolling.windowSec)} seconds.`)
      }
      const { takeIds, takesReady, ensureSound, onTake, fieldRows, pickBrush } = optionsRef.current
      await takesReady()
      const sampleId = nextTakeSampleId(takeIds.current)
      takeIds.current.add(sampleId)
      const name = `${label} ${takeNumber(sampleId) ?? ''}`.trim()
      const url = takeUrl(sampleId)
      const loaded = await engine.adoptSample(sampleId, phrase.audio)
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
        const row = phraseRow(arrangement.strokes, phrase.layers, fieldRows())
        strokes = keptStrokes(
          phrase,
          { sampleId, name, url, sourceDurationSec: loaded.durationSec },
          row,
        )
        // One step: a phrase that ran past the end of the loop is two strokes of one take.
        arrangement.commit([...arrangement.strokes, ...strokes], 'Keep what was played')
        setNote({ text: `Kept ${phrase.durationSec.toFixed(1)} s as ${name}.`, error: false })
      } else {
        pickBrush({ id: sampleId, name, url })
        setNote({
          text: `Kept ${phrase.durationSec.toFixed(1)} s as ${name}, under Takes. It is the brush now.`,
          error: false,
        })
      }
      return { kept: true, soundId: sampleId, name, durationSec: phrase.durationSec, strokes }
    } catch (failure) {
      return refuse(failure instanceof Error ? failure.message : String(failure), true)
    } finally {
      stateRef.current = 'idle'
      setState('idle')
    }
  }, [arrangement, buffer, engineRef])

  // What Keep would lay down, drawn where it would land. A fold has no place on the field.
  const strokes = arrangement.strokes
  const { nextColour } = options
  const fieldRows = options.fieldRows()
  const ghosts: readonly RecordingStroke[] = useMemo(() => {
    if (!keepLands(source) || held.ghosts.length === 0) return []
    const row = phraseRow(strokes, held.ghosts, fieldRows)
    return held.ghosts.map((ghost, index) => ({
      pass: index,
      sampleId: 0,
      name: '',
      colour: nextColour,
      row,
      rows: TAKE_ROWS,
      startSec: ghost.startSec,
      durationSec: ghost.durationSec,
      peaks: ghost.peaks,
      landing: held.keeping,
      ghost: true,
    }))
  }, [source, held, strokes, fieldRows, nextColour])

  /** Seconds of what Keep would keep right now. */
  const heldSec = held.ghosts.reduce((total, ghost) => total + ghost.durationSec, 0)

  return {
    state,
    source,
    setSource,
    keep,
    ghosts,
    heldSec,
    note,
    clearNote: () => setNote(null),
  }
}

export type Keep = ReturnType<typeof useKeep>
