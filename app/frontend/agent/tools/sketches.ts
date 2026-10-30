// Sketches: a sound drawn on the field before it exists. The person drags
// where a sound should be, up and down for how loud, and says what it should
// sound like; whoever makes the sound puts it there with fill_sketch, and the
// sketch becomes a stroke with the line that was drawn as its level. What the
// person does with the pointer an agent does with these tools: draw a sketch,
// read the ones that wait, fill one, let one go.

import { endsInTime, keepsTime } from '@/audio/factory-sounds'
import { MAX_LOOP_LENGTH_SEC } from '@/audio/tempo'
import {
  MAX_SKETCHES,
  SKETCH_MIN_ROWS,
  SKETCH_WORDS_MAX,
  sketchLength,
  sketchOnField,
  sketchPlace,
  sketchShape,
  sketchStroke,
  type Sketch,
} from '@/pages/live/sketches'
import { MIN_CLIP_SEC } from '@/pages/live/timeline-clips'
import {
  LOOP_LENGTH_SEC,
  MAX_STROKE_ROWS,
  gridSec,
  snapDropSec,
  snapLengthSec,
  type AutomationPoint,
  type SampleRegion,
} from '@/pages/live/timeline-model'

import type { AgentHost } from '../host'
import { NO_ARGUMENTS, agentName, boolean, fail, integer, list, number, object, round, string, type AgentTool } from '../tool'
import { NOTHING_SOUNDS, SOUND_ID, isHeard, paintSound, stillThere, variantToLayHere, withinLoop } from './shared'
import { describeIn, freeRow, laidAndOffered, rowLimit, sourceDuration, variantsRendered } from './strokes'

const SKETCH_ID = string('A sketch id from list_sketches or sketch_sound.')

const LEVELS = list(
  'The line of the sketch, which is the level of the sound to come: points of [position, level], position 0 (its start) to 1 (its end) in ascending order, level 0 (silent) to 1 (full). Left out or empty, the sound keeps one level.',
  { type: 'array', items: { type: 'number', minimum: 0, maximum: 1 }, minItems: 2, maxItems: 2 },
  { maxItems: 16 },
)

/** A sketch as the tools hand it over: where it is, in seconds and in bars, what was drawn and what was said. */
export function describeSketch(host: AgentHost) {
  const bpm = host.arrangement.bpm
  return (drawn: Sketch) => {
    // As it stands on the field: a piece made shorter since cuts it at its end.
    const onField = sketchOnField(drawn, LOOP_LENGTH_SEC)
    const sketch = onField ?? drawn
    return {
      sketchId: sketch.id,
      startSec: round(sketch.startSec),
      durationSec: round(sketch.durationSec),
      endSec: round(sketch.startSec + sketch.durationSec),
      at: sketchPlace(sketch.startSec, bpm),
      length: sketchLength(sketch.durationSec, bpm),
      row: sketch.row,
      rows: sketch.rows,
      shape: sketchShape(sketch.levels),
      levels: sketch.levels.map(([t, value]) => [round(t), round(value, 2)]),
      words: sketch.words,
      state: sketch.state,
      ...(sketch.note ? { note: sketch.note } : {}),
      drawnBy: sketch.by,
      ...(onField
        ? {}
        : {
            pastEnd:
              'It starts past the end of the piece as long as it is now, so it is not on the field and cannot be filled. A longer piece (set_length) has it again; drop_sketches lets it go.',
          }),
    }
  }
}

function findSketch(host: AgentHost, id: string): Sketch {
  return (
    host.sketches.find(id) ??
    fail(`No sketch "${id}" is on the field. Call list_sketches for the ones that are; a sketch that was filled is a stroke under the same id.`)
  )
}

/**
 * Fills a sketch with a sound: the sketch goes and a stroke of the sound
 * stands where it was drawn, with the drawn line as its level. One undo step.
 * Null, with nothing done, when `stopped` says it was called off meanwhile.
 */
export async function fillSketchWith(host: AgentHost, sketchId: string, soundId: number, stopped?: () => boolean) {
  findSketch(host, sketchId)
  const sound = paintSound(host, soundId)
  const durationSec = await sourceDuration(host, sound)
  // A stroke of a factory sound plays a variant of it, as one painted does (stroke-variants.ts). Its audio is
  // waited for, as the sound's was: in focus mode the hand's next one was made ready ahead. On a remote it is the
  // sound as it is listed.
  const variant = variantToLayHere(host, () => laidAndOffered(host), sound.id, host.arrangement.snapshot.seed, host.state().vary)
  await variantsRendered(host, [{ variant, url: sound.url }])
  // Called off while the sound was measured (Stop on the sketch's question): nothing is put on the field.
  if (stopped?.()) return null
  stillThere(host, sound, 'nothing was put on the field')
  // A made sound says whether it comes round; of the others, a single hit ends, and so does a factory sound
  // that keeps time and ends (a fill, a rise), whatever its kind. A factory sound that keeps time says it
  // by its recipe: a bar of hats that comes round is a loop, though read alone it is taken for a hit.
  const made = host.made.sound(sound.id)
  const kind = host.state().sampleInfo.get(sound.id)?.analysis?.kind ?? sound.kind
  const ends = made ? made.loopCrossfadeSec === 0 : keepsTime(sound.id) ? endsInTime(sound.id) : kind === 'oneshot'
  // The sketch may have been let go while the sound was measured, or the tempo or the length of the piece
  // changed: it is read again, as it stands now. Gone because another call filled it first, it is a stroke
  // under its id, and the answer says that and not that it was let go.
  const drawn =
    host.sketches.find(sketchId) ??
    fail(
      host.arrangement.strokes.some((entry) => entry.id === sketchId)
        ? `Sketch "${sketchId}" was filled meanwhile and is a stroke under the same id: nothing more was put on the field.`
        : `Sketch "${sketchId}" was let go meanwhile: nothing was put on the field.`,
    )
  const sketch =
    sketchOnField(drawn, LOOP_LENGTH_SEC) ??
    fail(
      `Sketch "${sketchId}" starts at ${round(drawn.startSec, 2)} s, past the end of the piece, which is ${round(LOOP_LENGTH_SEC, 2)} s long now: nothing was put on the field. Make the piece longer (set_length) and fill it again, or let it go (drop_sketches).`,
    )
  const drawnStroke = sketchStroke(sketch, { id: sound.id, name: sound.name, url: sound.url, durationSec, ends })
  const stroke = variant === undefined ? drawnStroke : { ...drawnStroke, variant }
  host.fillSketch(sketch.id, stroke)
  await host.settle()
  const filled = host.arrangement.strokes.find((entry) => entry.id === sketch.id) ?? stroke
  // Shorter by less than the tools round seconds to, it was made as long as the sketch is listed: that is not ending early.
  const short = filled.durationSec < sketch.durationSec - 1e-3
  return {
    filled: describeIn(host)(filled),
    ...(short
      ? {
          note: `"${sound.name}" ends after ${round(filled.durationSec, 2)} s and the sketch was ${round(sketch.durationSec, 2)} s, so the stroke ends with the sound. For a sound that fills the whole sketch, make one that long or one that loops, delete this stroke and fill again.`,
        }
      : {}),
    sketches: host.sketches.snapshot.open.length,
    total: host.arrangement.strokes.length,
    ...(isHeard(host) ? {} : { audio: NOTHING_SOUNDS }),
  }
}

export const sketchTools: AgentTool[] = [
  {
    name: 'sketch_sound',
    title: 'Sketch a sound to be made',
    description: `Draws a sketch on the field: the place of a sound that does not exist yet, as the person does with the Sketch tool (or the sketch key and a drag). It says where the sound starts and how long it is, and its line says how loud it is along the way. A sketch does not sound, is not saved and is no undo step; it shows as a dashed box with its line, and asks the person what it should sound like. Use it to mark where something is missing and leave the words to the person, or give words and then make the sound yourself (create_sound or generate_sound) and put it there with fill_sketch. Up to ${MAX_SKETCHES} sketches can be on the field at once.`,
    area: 'strokes',
    input: object(
      {
        startSec: number('Where the sound should start, in seconds from 0 up to the loop\'s length.', {
          minimum: 0,
          maximum: MAX_LOOP_LENGTH_SEC,
        }),
        durationSec: number('How long the sound should be, in seconds.', {
          minimum: MIN_CLIP_SEC,
          maximum: MAX_LOOP_LENGTH_SEC,
        }),
        row: integer(
          'The top row it sits on, 0 at the top; lower plays further away. Left out, the first row that is free there.',
          { minimum: 0 },
        ),
        rows: integer(`How many rows tall, ${SKETCH_MIN_ROWS} to ${MAX_STROKE_ROWS}: a taller stroke plays louder (default ${SKETCH_MIN_ROWS}).`, {
          minimum: SKETCH_MIN_ROWS,
          maximum: MAX_STROKE_ROWS,
        }),
        levels: LEVELS,
        words: string('What it should sound like, as far as you can say: the person sees it in the question and can change it.', {
          maxLength: SKETCH_WORDS_MAX,
        }),
        snap: boolean('Snap the start and the length to the beat (default true).'),
      },
      ['startSec', 'durationSec'],
    ),
    run: async (
      args: {
        startSec: number
        durationSec: number
        row?: number
        rows?: number
        levels?: [number, number][]
        words?: string
        snap?: boolean
      },
      host,
      context,
    ) => {
      withinLoop('startSec', args.startSec)
      withinLoop('durationSec', args.durationSec)
      if (host.sketches.room <= 0) {
        fail(`The field holds ${MAX_SKETCHES} sketches at once and it is full. Fill one (fill_sketch) or let one go (drop_sketches).`)
      }
      const snap = args.snap !== false
      const stepSec = snap ? gridSec() : 0
      // Read by time a start on the end of the piece is refused, below; on a grid it takes the last line inside the piece.
      const startSec = snapDropSec(args.startSec, stepSec)
      // Room for the shortest sound is the least a sketch needs: a start off the grid a hair before the end has none either.
      if (startSec > LOOP_LENGTH_SEC - MIN_CLIP_SEC) fail(`startSec ${args.startSec} is at the end of the loop, which is ${round(LOOP_LENGTH_SEC, 2)} seconds long.`)
      const wanted = snapLengthSec(startSec, args.durationSec, stepSec)
      const durationSec = Math.min(wanted, LOOP_LENGTH_SEC - startSec)
      const levels = args.levels ?? []
      for (let index = 1; index < levels.length; index += 1) {
        if (levels[index][0] < levels[index - 1][0]) fail('The points of levels have to be in ascending order of position.')
      }
      if (levels.length === 1) fail('A line needs two points at least: give levels none, for one level throughout, or two or more.')
      const rows = args.rows ?? SKETCH_MIN_ROWS
      // Clear of what is painted and of the other sketches, so they do not pile up.
      const taken: Pick<SampleRegion, 'startSec' | 'durationSec' | 'row' | 'rows'>[] = [
        ...host.arrangement.strokes,
        ...host.sketches.snapshot.open,
      ]
      const row = Math.min(
        args.row ?? freeRow(taken as SampleRegion[], startSec, startSec + durationSec, rows, rowLimit(rows)),
        rowLimit(rows),
      )
      const sketch = host.sketches.add(
        { startSec, durationSec, row, rows, levels: levels.map(([t, value]): AutomationPoint => [t, value]) },
        agentName(context),
        args.words,
      )
      if (!sketch) fail(`The field holds ${MAX_SKETCHES} sketches at once and it is full.`)
      await host.settle()
      return {
        sketched: describeSketch(host)(sketch),
        sketches: host.sketches.snapshot.open.length,
        note: 'Nothing sounds or is saved yet. Its question is open on the field for the person. To fill it yourself: make the sound (create_sound, as long as the sketch) and call fill_sketch.',
      }
    },
  },
  {
    name: 'list_sketches',
    title: 'Read the sketches',
    description:
      'The sketches on the field: sounds that were drawn and do not exist yet. For each, where it starts and how long it is (in seconds, and in bars and beats), its rows, the line that was drawn as [position, level] points with a word for its shape (steady, swells, fades, swells and fades, dips, wavers), what the person said it should sound like, who drew it, and where it stands: asking (its question is open), waiting or making (a sound is on its way) or failed (nothing came of it; the note says why).',
    area: 'strokes',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: async (_args: Record<string, never>, host) => ({
      sketches: host.sketches.snapshot.open.map(describeSketch(host)),
      room: host.sketches.room,
    }),
  },
  {
    name: 'fill_sketch',
    title: 'Fill a sketch with a sound',
    description:
      'Puts a sound in a sketch: the sketch goes and a stroke of that sound stands where it was drawn, on its rows, as long as it was drawn, with the drawn line as the stroke\'s level. One undo step, and the stroke has the id the sketch had. Filled with a factory sound it plays a variant of it, as a painted stroke does (set_brush, vary). This is what the sketch\'s own Make does once its sound is made. Make the sound first with create_sound (or generate_sound), as long as the sketch (its durationSec) or as a loop, and at one level: the line is laid over it here, so do not build the swell or the fade into the sound. A sound that ends before the sketch does is not played twice: the stroke ends with it, and the result says so.',
    area: 'strokes',
    input: object({ sketchId: SKETCH_ID, soundId: SOUND_ID }, ['sketchId', 'soundId']),
    run: (args: { sketchId: string; soundId: number }, host) => fillSketchWith(host, args.sketchId, args.soundId),
  },
  {
    name: 'drop_sketches',
    title: 'Let sketches go',
    description:
      'Takes sketches off the field, as the close cell of a sketch\'s question or Esc in it does. Nothing was laid down, so there is nothing to undo. Name the sketches, or leave sketchIds out for every one. A sketch is the person\'s own drawing: let theirs go only when they have said so, and yours whenever it is out of date.',
    area: 'strokes',
    input: object({
      sketchIds: list('Only these sketches; left out, every one on the field.', SKETCH_ID, { minItems: 1, maxItems: 64 }),
    }),
    run: async (args: { sketchIds?: string[] }, host) => {
      const open = host.sketches.snapshot.open
      if (open.length === 0) fail('No sketches are on the field.')
      // Named twice, a sketch is still one.
      const ids = [...new Set(args.sketchIds ?? open.map((sketch) => sketch.id))]
      for (const id of ids) findSketch(host, id)
      host.dropSketches(ids)
      await host.settle()
      return { dropped: ids.length, sketches: host.sketches.snapshot.open.length }
    },
  },
]
