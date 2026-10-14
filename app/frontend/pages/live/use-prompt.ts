import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { LiveEngine } from '@/audio/live-engine'
import { loopSpanSec } from '@/audio/loop-brace'
import type { ScaleLock } from '@/audio/play-tools'
import { PROMPT_KINDS, PROMPT_SHAPES, anotherShape, makePrompt, shapeNamed, type PromptKind } from '@/audio/prompts'
import { BEAT_SEC } from '@/audio/tempo'
import { NO_MARKS, type FieldMarks, type FieldNote } from './record-marks'
import type { ValueStore } from './value-store'

// Play this: a chord, a pattern or a phrase to play, made by rule from the
// piece's key and the chord that sounds (`audio/prompts.ts`). It is shown
// three ways while its controls are the ones open: as notes on a stave in the
// panel, as ghost notes on the field at the playhead, and as marked keys on
// the keyboard. Nothing listens for it and nothing is scored: what is played
// is kept by Keep like anything else played.

/** Which shape of each kind is shown, and the kind picked: kept in the browser, not in the piece. */
export interface PromptSettings {
  kind: PromptKind
  index: Record<PromptKind, number>
}

export const DEFAULT_PROMPT: PromptSettings = { kind: 'chord', index: { chord: 0, pattern: 0, phrase: 0 } }
export const PROMPT_KEY = 'ambient-live.prompt'

export function readPrompt(storage: Pick<Storage, 'getItem'> | null): PromptSettings {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(PROMPT_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return DEFAULT_PROMPT
    const { kind, index } = stored as { kind?: unknown; index?: Partial<Record<PromptKind, unknown>> }
    const at = (of: PromptKind) => {
      const value = index?.[of]
      return typeof value === 'number' && Number.isInteger(value) && value >= 0 && value < PROMPT_SHAPES[of].length ? value : 0
    }
    return {
      kind: (PROMPT_KINDS as readonly unknown[]).includes(kind) ? (kind as PromptKind) : DEFAULT_PROMPT.kind,
      index: { chord: at('chord'), pattern: at('pattern'), phrase: at('phrase') },
    }
  } catch {
    return DEFAULT_PROMPT
  }
}

export const PROMPT_MARK_TITLE = 'Play this'
export const PROMPT_MARK_INFO =
  'The notes Play this suggests, drawn where the playhead was when it was made: higher notes higher, as long as each lasts. They are a suggestion: nothing plays them and nothing checks what you play. Keep keeps what you played.'

/** The prompt's notes as they lie on the field from `atSec`, each kept inside the loop. */
export function promptOnField(notes: readonly { note: number; atBeat: number; beats: number }[], atSec: number, loopSec: number): FieldNote[] {
  return notes.map((one) => {
    const startSec = (((atSec + one.atBeat * BEAT_SEC) % loopSec) + loopSec) % loopSec
    return { note: one.note, startSec, durationSec: Math.min(one.beats * BEAT_SEC, loopSec - startSec) }
  })
}

interface UsePromptOptions {
  engineRef: RefObject<LiveEngine | null>
  storage: Pick<Storage, 'getItem' | 'setItem'> | null
  /** The key of the piece. */
  scale: ScaleLock
  /** The chord that sounds now, as a degree of the key (0 is its own chord); null while no chord plays. */
  chord: () => number | null
  /** Play this is the way of recording that is shown: its notes are on the field and on the keys. */
  shown: boolean
  /** Where the marks of the field are put. */
  marks: ValueStore<FieldMarks>
  /** The lot Another draws; a test hands in its own. */
  random?: () => number
}

export function usePrompt(options: UsePromptOptions) {
  const optionsRef = useRef(options)
  optionsRef.current = options
  const { engineRef, storage, scale, shown, marks } = options
  const [settings, setSettings] = useState<PromptSettings>(() => readPrompt(storage))
  const settingsRef = useRef(settings)
  // The chord the prompt was made on, and where the playhead was then: a prompt stays as it was made while the chords move on.
  const [made, setMade] = useState<{ degree: number; atSec: number }>({ degree: 0, atSec: 0 })

  const remake = useCallback(
    (next: PromptSettings) => {
      settingsRef.current = next
      setSettings(next)
      try {
        storage?.setItem(PROMPT_KEY, JSON.stringify(next))
      } catch {
        // Full or blocked storage: the choice holds for this visit.
      }
      const engine = engineRef.current
      const at = engine ? engine.placeAt(engine.context.currentTime).positionSec : 0
      // On the beat at or after the playhead, so the notes lie on the grid.
      setMade({ degree: optionsRef.current.chord() ?? 0, atSec: Math.ceil(at / BEAT_SEC - 1e-6) * BEAT_SEC })
    },
    [engineRef, storage],
  )

  /** Picks a kind: the shape of that kind that was last shown, made afresh on the chord that sounds now. */
  const setKind = useCallback((kind: PromptKind) => remake({ ...settingsRef.current, kind }), [remake])

  /** Another shape of the kind shown, drawn by lot. */
  const another = useCallback(() => {
    const { kind, index } = settingsRef.current
    remake({ kind, index: { ...index, [kind]: anotherShape(kind, index[kind], optionsRef.current.random) } })
  }, [remake])

  /** A shape by its name, of the kind given or of the kind shown. Answers whether there is one. */
  const pick = useCallback(
    (name: string, kind: PromptKind = settingsRef.current.kind): boolean => {
      const at = shapeNamed(kind, name)
      if (at < 0) return false
      remake({ kind, index: { ...settingsRef.current.index, [kind]: at } })
      return true
    },
    [remake],
  )

  const prompt = useMemo(
    () => makePrompt(settings.kind, settings.index[settings.kind], scale, made.degree),
    [settings, scale, made.degree],
  )
  /** The notes to mark on the keyboard: each once, low to high. */
  const keys = useMemo(() => [...new Set(prompt.notes.map((one) => one.note))].sort((a, b) => a - b), [prompt])

  useEffect(() => {
    if (!shown) {
      marks.set(NO_MARKS)
      return
    }
    // Kept inside the loop that plays, which is the piece unless a loop brace is on.
    marks.set({ gaps: [], notes: promptOnField(prompt.notes, made.atSec, loopSpanSec()), title: PROMPT_MARK_TITLE, info: PROMPT_MARK_INFO })
    return () => marks.set(NO_MARKS)
  }, [shown, prompt, made.atSec, marks])

  return { prompt, kind: settings.kind, degree: made.degree, atSec: made.atSec, keys, setKind, another, pick }
}

export type PromptTools = ReturnType<typeof usePrompt>
