// Filling sketches: a sketch that has its words gets its sound. Where the
// agent's model can be reached the words go to it, as a message of the
// conversation with a brief saying what the sketch asks for, and the agent
// makes the sound and puts it in the sketch with its own tools (create_sound,
// fill_sketch), so the steps show in the agent pane like any others. Where no
// model can be reached the words pick a kind of generated sound instead, in
// the key of the piece, and the question says that this is what happens.
// Sketches are made one after another, in the order they were drawn.

import { useCallback, useEffect, useEffectEvent, useRef, useSyncExternalStore } from 'react'

import type { AgentHost } from '@/agent/host'
import { onToolActivity } from '@/agent/run'
import { generateAndKeep } from '@/agent/tools/generating'
import { fillSketchWith } from '@/agent/tools/sketches'
import { chordKeyName } from '@/audio/chords'
import { LOOP_LENGTH_SEC, TEMPO_BPM, bpmLabel } from '@/audio/tempo'

import { ROOM_ROWS } from './timeline-model'
import {
  sketchKind,
  sketchLength,
  sketchOnField,
  sketchPlace,
  sketchShape,
  type Sketch,
  type Sketches,
} from './sketches'
import type { AgentWindowModel, SendResult } from './use-agent'
import { madeBy, makeUnavailable, nothingMade, stepWords } from './use-make'

/** The longest sound create_sound renders, in seconds: a longer sketch is filled with a loop. */
const LONGEST_SOUND_SEC = 60
/** The shortest it renders: a shorter sketch is filled with the start of one that long. */
const SHORTEST_SOUND_SEC = 0.25

export interface SketchFill {
  /** The sketches on the field, as they stand. */
  open: readonly Sketch[]
  /** Why the words go to the generator here and not to the agent's model; null where the model answers. */
  held: string | null
  /** A sketch's question was answered: it gets its sound when its turn comes. */
  ask: (id: string, words: string) => void
  /** Sketches are let go; one whose sound is being made stops being made. */
  drop: (ids: readonly string[]) => void
  /** Stop, on the sketch that is being made: its question opens again, the words kept. */
  stop: (id: string) => void
}

const rounded = (value: number, places = 2) => Math.round(value * 10 ** places) / 10 ** places
/**
 * How long a sound for a sketch is asked to be: to two places and never under the sketch's own length, since a
 * sound that ends a moment before the sketch does ends the stroke there (`sketchStroke`).
 */
const soundSec = (durationSec: number) => Math.max(SHORTEST_SOUND_SEC, Math.ceil(durationSec * 100 - 1e-6) / 100)

/** The words as the conversation shows them: which sketch, what was drawn, and what the person said of it. */
export function sketchMessage(sketch: Sketch, bpm: number): string {
  const shape = sketch.levels.length > 0 ? `, ${sketchShape(sketch.levels)}` : ''
  const drawn = `the sketch at ${sketchPlace(sketch.startSec, bpm)} (${sketchLength(sketch.durationSec, bpm)}${shape})`
  const said = sketch.words.trim()
  return said ? `Fill ${drawn}: ${said}` : `Fill ${drawn} with what fits there`
}

/** What goes to the model with the words, and is not the person's: what a sketch asks for. */
export function sketchBrief(sketch: Sketch, { bpm, key }: { bpm: number; key: string }): string {
  const { id, startSec, durationSec, row, rows, levels } = sketch
  const line =
    levels.length > 0
      ? `The line they drew is the level of the sound along the way, ${sketchShape(levels)}, as [position, level] points: ${JSON.stringify(levels.map(([t, value]) => [rounded(t), rounded(value)]))}.`
      : 'They drew it level: the sound keeps one level throughout.'
  const length =
    durationSec > LONGEST_SOUND_SEC
      ? `The sketch is longer than a sound can be rendered, so make one that loops (loop true, skipSec of a few seconds) of about ${LONGEST_SOUND_SEC / 2} seconds.`
      : `Give it durationSec ${soundSec(durationSec)}, so that it fills the sketch once; something sustained may loop instead (loop true, skipSec of a few seconds).`
  return [
    `This came from a sketch on the paint field: the person drew where a sound that does not exist yet should be, and wrote what it should sound like. The sketch has the id "${id}". It starts at ${rounded(startSec)} s (${sketchPlace(startSec, bpm)}) and is ${rounded(durationSec)} s long (${sketchLength(durationSec, bpm)}) at ${bpmLabel(bpm)} bpm, on rows ${row} to ${row + rows - 1} of ${ROOM_ROWS} (a lower row sounds further away). The key of the piece is ${key}.`,
    line,
    `Make exactly one sound for it with create_sound that fits the words, in the key of the piece unless they name another. ${length} Keep the sound itself at one level: the drawn line is laid over it as the level of the stroke, so do not build the swell or the fade into the sound. Leave brush and audition out.`,
    `Then put it in the sketch: use_tool with name "fill_sketch" and arguments {"sketchId": "${id}", "soundId": the id create_sound answered with}. That makes the sketch a stroke where it was drawn, with the line as its level. Do not paint it with add_strokes and do not propose it. If "note" in the answer says the stroke ended early, that is fine for a hit; for anything else make the sound again as a loop, remove that stroke and say so.`,
    'Do not ask back: where the words leave something open, or there are none, decide from what was drawn and from what is already on the field (list_strokes). Answer in one sentence: what you made.',
  ].join(' ')
}

interface Run {
  id: string
  /** Through the agent's model, and not the generator. */
  model: boolean
  /** The sounds the agent has made since the sketch was handed over, by id. */
  made: number[]
  stopped: boolean
}

interface UseSketchFillOptions {
  sketches: Sketches
  agent: AgentWindowModel
  /** The page as the agent's tools reach it, as it is at that moment. */
  host: () => AgentHost | null
  /** How long the piece is, in seconds: a sketch a shorter piece left past its end waits until the piece has it again. */
  loopSec?: number
}

export function useSketchFill({ sketches, agent, host, loopSec = LOOP_LENGTH_SEC }: UseSketchFillOptions): SketchFill {
  const open = useSyncExternalStore(
    useCallback((listener: () => void) => sketches.onChange(listener), [sketches]),
    () => sketches.snapshot,
  ).open
  const held = makeUnavailable(agent.server)
  // The sketch whose sound is being made; null while none is.
  const running = useRef<Run | null>(null)

  useEffect(
    () =>
      onToolActivity((activity) => {
        // The window's agent works on one message at a time: while a sketch waits on it, its calls are for the sketch.
        const run = running.current
        if (!run?.model || activity.caller !== 'window') return
        const thing = madeBy(activity)
        if (thing?.kind === 'sample' && typeof thing.id === 'number') run.made.push(thing.id)
      }),
    [],
  )

  const withModel = useEffectEvent(async (drawn: Sketch) => {
    // As it stands on the field: a piece made shorter since it was drawn cuts it at its end.
    const sketch = sketchOnField(drawn, LOOP_LENGTH_SEC) ?? drawn
    const run: Run = { id: sketch.id, model: true, made: [], stopped: false }
    running.current = run
    sketches.making(sketch.id, 'Thinking')
    const page = host()
    const bpm = page?.arrangement.bpm ?? TEMPO_BPM
    const key = page ? chordKeyName(page.arrangement.snapshot.key) : 'its own'
    let result: SendResult
    try {
      result = await agent.ask(sketchMessage(sketch, bpm), sketchBrief(sketch, { bpm, key }))
    } catch (failure) {
      result = { outcome: 'failed', error: failure instanceof Error ? failure.message : String(failure), said: null }
    }
    // Filled by the agent, or let go meanwhile: there is nothing left to do.
    if (sketches.find(sketch.id)) {
      const sound = run.made[run.made.length - 1]
      const now = host()
      if (result.outcome === 'held') {
        sketches.failed(sketch.id, 'The agent was at work on something else. Make asks it again.')
      } else if (run.stopped) {
        sketches.back(sketch.id)
      } else if (sound !== undefined && now) {
        // It made the sound and did not put it there: the sketch is filled with what it made.
        try {
          await fillSketchWith(now, sketch.id, sound)
        } catch (failure) {
          sketches.failed(sketch.id, failure instanceof Error ? failure.message : String(failure))
        }
      } else {
        sketches.failed(sketch.id, nothingMade(result))
      }
    }
    running.current = null
    pump()
  })

  const withGenerator = useEffectEvent(async (drawn: Sketch) => {
    const sketch = sketchOnField(drawn, LOOP_LENGTH_SEC) ?? drawn
    running.current = { id: sketch.id, model: false, made: [], stopped: false }
    sketches.making(sketch.id, 'Generating')
    try {
      const page = host()
      if (!page) throw new Error('The page is not ready yet. Make tries again.')
      // The sound goes to the sketch: the browser stays on what the person had open.
      const made = await generateAndKeep(page, {
        kind: sketchKind(sketch.words, sketch, page.arrangement.bpm),
        show: false,
      })
      // Let go while it rendered: the sound stays under Made, and nothing is laid down.
      if (sketches.find(sketch.id)) await fillSketchWith(host() ?? page, sketch.id, made.soundId)
    } catch (failure) {
      sketches.failed(sketch.id, failure instanceof Error ? failure.message : String(failure))
    }
    running.current = null
    pump()
  })

  /** The next sketch in line gets its sound, when nothing is in the way. */
  const pump = useEffectEvent(() => {
    if (running.current) return
    // One the piece no longer reaches is not on the field: it keeps its place in line until it is.
    const next = sketches.snapshot.open.find(
      (sketch) => sketch.state === 'waiting' && sketchOnField(sketch, LOOP_LENGTH_SEC) !== null,
    )
    if (!next) return
    if (held !== null) void withGenerator(next)
    // The agent is at work on something that is not a sketch's: the sketch waits its turn.
    else if (!agent.busy) void withModel(next)
  })

  // A sketch got its words, the agent came to rest, or the piece changed its length: see whether one can be made.
  useEffect(() => {
    pump()
  }, [open, agent.busy, held, loopSec])

  // How far the agent is with the sketch it is making, as its question says it.
  const step = running.current?.model && agent.busy ? stepWords(agent) : null
  useEffect(() => {
    const run = running.current
    if (run?.model && step !== null) sketches.making(run.id, step)
  }, [sketches, step])

  const { stop: stopAgent } = agent

  return {
    open,
    held,
    ask: useCallback((id: string, words: string) => void sketches.ask(id, words), [sketches]),
    drop: useCallback(
      (ids: readonly string[]) => {
        const run = running.current
        if (run?.model && ids.includes(run.id)) {
          run.stopped = true
          stopAgent()
        }
        sketches.take(ids)
      },
      [sketches, stopAgent],
    ),
    stop: useCallback(
      (id: string) => {
        const run = running.current
        if (!run || run.id !== id) return sketches.back(id)
        if (!run.model) return
        run.stopped = true
        stopAgent()
      },
      [sketches, stopAgent],
    ),
  }
}
