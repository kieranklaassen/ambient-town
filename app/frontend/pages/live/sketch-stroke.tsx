import { useEffect, useMemo, useRef, useState } from 'react'

import { automationPositions, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keysLine } from './info-keys'
import { secondsShort } from './time-text'
import {
  SKETCH_BY_PERSON,
  SKETCH_WORDS_MAX,
  sketchShape,
  type DrawnSketch,
  type Sketch,
} from './sketches'

/** How wide a sketch's question is, in px: sixteen cells, or as much of the loop as there is. */
export const SKETCH_QUESTION_PX = 320
/** A sketch that waits its turn says only that, and can be let go: five cells. */
const SKETCH_WAITING_PX = 100
/** How tall one row of it is: a cell. */
const QUESTION_ROW_PX = 20

/**
 * What a sketch left without words gets, where that is not the shape and the
 * piece deciding on a new sound: in focus mode the hand answers it.
 */
export interface SketchBlank {
  /** What Make reads while the words are empty. */
  label: string
  placeholder: string
  /** What happens then, in a sentence for the info view. */
  says: string
}

/** What the question says where no model reads the words, in the room a row has. */
export const NO_MODEL_LINE = 'No model here: the words pick a generated sound.'

interface SketchStrokeProps {
  sketch: DrawnSketch
  pxPerSec: number
  /** The height of one row of the room, which follows the pane. */
  rowPx: number
  /** Where it stands; a sketch still being drawn has none. */
  state?: Sketch['state'] | 'drawing'
  /** What it says on itself: the words it was given, when it has any. */
  label?: string
  id?: string
}

/** The px of a sketch's box. Never too thin to see. */
function sketchBox(sketch: DrawnSketch, pxPerSec: number, rowPx: number) {
  return {
    left: sketch.startSec * pxPerSec,
    top: sketch.row * rowPx,
    width: Math.max(sketch.durationSec * pxPerSec, 8),
    height: sketch.rows * rowPx,
  }
}

/**
 * A sketch on the field: the box a sound is to fill, with the line that was
 * drawn as its level and what is under the line filled in, since that is how
 * loud it is. It takes no pointer of its own: the tool in hand works on
 * whatever is under it, and what is done to the sketch is done from its question.
 */
export function SketchStroke({ sketch, pxPerSec, rowPx, state = 'drawing', label, id }: SketchStrokeProps) {
  const { left, top, width, height } = sketchBox(sketch, pxPerSec, rowPx)
  // Where the kit draws a stroke's level line, so the line stays where it is once the sketch is a stroke.
  const line = useMemo(() => {
    const drawn = sketch.levels.length >= 2 ? sketch.levels : ([[0, 1], [1, 1]] as const)
    return automationPositions(drawn, width, height)
  }, [sketch.levels, width, height])
  const first = line[0]
  const last = line[line.length - 1]
  const path = line.map(([x, y]) => `${x},${y}`).join(' ')
  return (
    <div
      aria-hidden="true"
      className="al-sketch"
      style={{ left, top, width, height }}
      data-testid="sketch"
      data-sketch={id}
      data-state={state}
    >
      <svg width={width} height={height} className="absolute inset-0 overflow-visible">
        <polygon className="al-sketch__fill" points={`0,${first[1]} ${path} ${width},${last[1]} ${width},${height} 0,${height}`} />
        <polyline className="al-sketch__line" points={`0,${first[1]} ${path} ${width},${last[1]}`} />
      </svg>
      {label && width >= 72 && <span className="al-sketch__label">{label}</span>}
    </div>
  )
}

interface SketchQuestionProps {
  sketch: Sketch
  pxPerSec: number
  rowPx: number
  /** How wide the loop is drawn, and how tall the field: the question stays inside both. */
  loopPx: number
  fieldPx: number
  /** Why the words go to the generator here and not to the agent's model; null where the model answers. */
  held: string | null
  /** What a sketch left without words gets, where it is not a new sound. */
  blank?: SketchBlank | null
  /** False for a sketch that was on the field before and is on it again (the piece was made long again): it is not asked a second time. */
  justDrawn?: boolean
  /** The words, with Enter or Make: the sketch is to be made. */
  onAsk: (id: string, words: string) => void
  /** The sketch is let go: Esc, or its close cell. */
  onDrop: (id: string) => void
  /** Stop, while its sound is made. */
  onStop: (id: string) => void
}

/**
 * The small question a sketch asks: what it should sound like. One row, hung
 * from the sketch's lower left corner (or stood on its upper one, where the
 * field has no room under it): a field for the words, what was drawn read
 * back, Make and a close cell. While the sound is made the row says how far
 * that is, and a line under it says why when nothing came of it.
 */
export function SketchQuestion({
  sketch,
  pxPerSec,
  rowPx,
  loopPx,
  fieldPx,
  held,
  blank = null,
  justDrawn = true,
  onAsk,
  onDrop,
  onStop,
}: SketchQuestionProps) {
  // What is being typed stays here: the page does not render again for a letter.
  const [words, setWords] = useState(sketch.words)
  const inputRef = useRef<HTMLInputElement>(null)
  const { id, state } = sketch
  const asking = state === 'asking' || state === 'failed'
  // The one who drew it is the one who is asked, as it is drawn: a sketch an agent put there waits to be clicked
  // into, and so does one that a longer piece has again, since the keyboard is somewhere else by then.
  const fresh = justDrawn && sketch.by === SKETCH_BY_PERSON && state === 'asking' && sketch.words === ''
  useEffect(() => {
    if (fresh) inputRef.current?.focus({ preventScroll: true })
    // Once, when the question opens.
  }, [])
  // Words written into it from outside (an agent's, with the tool) are the words it shows.
  const given = useRef(sketch.words)
  if (given.current !== sketch.words) {
    given.current = sketch.words
    setWords(sketch.words)
  }

  const box = sketchBox(sketch, pxPerSec, rowPx)
  // In line, its words are on the sketch itself and the row is out of the way of the ones being asked.
  const waiting = state === 'waiting'
  const width = Math.min(waiting ? SKETCH_WAITING_PX : SKETCH_QUESTION_PX, Math.max(loopPx, 0))
  const note = state === 'failed' ? sketch.note : asking && held !== null ? NO_MODEL_LINE : null
  const rows = note ? 2 : 1
  const under = box.top + box.height + rows * QUESTION_ROW_PX <= fieldPx
  const left = Math.max(0, Math.min(box.left, loopPx - width))
  const top = under ? box.top + box.height : Math.max(0, box.top - rows * QUESTION_ROW_PX)
  // The row has room for how long it is; how its level moves is on the sketch itself, and in what the info view says.
  // With no words it is not made at all, where something else answers it.
  const answered = blank !== null && words.trim() === ''
  // In seconds, as every length on the page reads.
  const length = secondsShort(sketch.durationSec)
  const drawn = `${length}${sketch.levels.length > 0 ? `, ${sketchShape(sketch.levels)}` : ''}`
  const how =
    held === null
      ? 'The agent makes that sound, as long as the sketch, and puts it there with the line you drew as its level: one undo step. It cannot hear, so it measures what it made.'
      : `${held} Until then the words pick the nearest kind of generated sound (a drone, a pad, a texture, a hit or a phrase) in the key of the piece, and with no words the shape of the sketch picks.`

  return (
    <form
      className="al-sketch-question"
      style={{ left, top, width }}
      data-testid="sketch-question"
      data-sketch={id}
      data-state={state}
      data-placed={under ? 'under' : 'over'}
      // The field under it hears none of this: a press here is not a stroke.
      onPointerDown={(event) => event.stopPropagation()}
      onPointerMove={(event) => event.stopPropagation()}
      onPointerUp={(event) => event.stopPropagation()}
      onDoubleClick={(event) => event.stopPropagation()}
      onSubmit={(event) => {
        event.preventDefault()
        if (asking) onAsk(id, words)
      }}
      {...infoProps(
        'Sketch',
        infoText(
          `A sound that is not there yet: ${drawn}, drawn by ${sketch.by === SKETCH_BY_PERSON ? 'you' : sketch.by}. It does not sound and is not saved until a sound fills it.`,
          how,
        ),
      )}
    >
      <div className="al-bar flex items-stretch" style={{ height: QUESTION_ROW_PX }}>
        {asking ? (
          <input
            ref={inputRef}
            type="text"
            value={words}
            onChange={(event) => setWords(event.target.value)}
            onKeyDown={(event) => {
              if (event.key !== 'Escape' || event.nativeEvent.isComposing) return
              // The sketch's own key here: the page's Escape is for its overlays.
              event.preventDefault()
              event.stopPropagation()
              onDrop(id)
            }}
            maxLength={SKETCH_WORDS_MAX}
            placeholder={blank?.placeholder ?? 'Describe the sound'}
            aria-label="What the sketch should sound like"
            className="al-field min-w-0 flex-1 text-ellipsis placeholder:text-ellipsis"
            data-testid="sketch-words"
            {...infoProps(
              'Describe the sound',
              infoText(
                `Say in a few words what the sketch should sound like: a distant bell, warm low strings, rain. ${blank?.says ?? 'Left empty, the shape you drew and the piece decide.'}`,
                how,
                keysLine('Enter'),
                'Esc lets the sketch go.',
              ),
            )}
          />
        ) : (
          <span
            className="flex min-w-0 flex-1 items-center bg-al-sunken px-1.5 text-al-text"
            role="status"
            data-testid="sketch-step"
            {...infoProps(
              waiting ? 'Waiting' : 'Making',
              waiting
                ? `This sketch has its words (${sketch.words || 'none: its shape decides'}) and waits its turn: sketches are made one after another, and the agent finishes what it is at first.`
                : 'How far the sound for this sketch is: thinking, or the step the agent is on. The agent pane lists every step.',
            )}
          >
            <span className="truncate">{waiting ? 'Waiting' : sketch.note}</span>
          </span>
        )}
        {!waiting && (
          <span
            className="flex shrink-0 items-center border-l border-al-border px-1.5 font-mono text-[10px] whitespace-nowrap text-al-muted"
            title={drawn}
            data-testid="sketch-drawn"
            {...infoProps(
              'What was drawn',
              `How long the sketch is, in seconds: ${drawn}. The line on it is how its level moves along the way: its highest point is the sound at its full level, the foot of the box silence.`,
            )}
          >
            {length}
          </span>
        )}
        {asking ? (
          <button
            type="submit"
            className="al-cell al-cell--on w-10 border-l border-r-0"
            data-testid="sketch-make"
            {...infoProps(
              answered ? blank.label : 'Make',
              infoText(
                answered
                  ? blank.says
                  : held === null
                    ? 'Hands the sketch and your words to the agent. Each thing it does is a step in the agent pane.'
                    : 'Makes a generated sound for the sketch from your words and puts it there.',
                keysLine('Enter'),
              ),
            )}
          >
            {answered ? blank.label : 'Make'}
          </button>
        ) : (
          state === 'making' &&
          held === null && (
            <button
              type="button"
              onClick={() => onStop(id)}
              className="al-cell w-10 border-l border-r-0"
              data-testid="sketch-stop"
              {...infoProps('Stop', 'Stops the agent where it is. The sketch stays, with its words, to ask again or let go.')}
            >
              Stop
            </button>
          )
        )}
        <button
          type="button"
          onClick={() => onDrop(id)}
          aria-label="Let the sketch go"
          className="al-cell w-5 border-l border-r-0"
          data-testid="sketch-drop"
          {...infoProps('Let go', 'Takes the sketch off the field. Nothing was laid down, so there is nothing to undo.')}
        >
          ×
        </button>
      </div>
      {note && (
        <p
          className={`truncate border-t border-al-line px-1.5 text-[10px] ${state === 'failed' ? 'text-al-danger' : 'text-al-muted'}`}
          style={{ height: QUESTION_ROW_PX, lineHeight: `${QUESTION_ROW_PX - 1}px` }}
          role={state === 'failed' ? 'alert' : 'note'}
          title={state === 'failed' ? (sketch.note ?? undefined) : (held ?? undefined)}
          data-testid="sketch-note"
          {...infoProps(
            state === 'failed' ? 'Not made' : 'No model',
            state === 'failed'
              ? `Why no sound came of the sketch: ${sketch.note} The words are still in the field to try again.`
              : how,
          )}
        >
          {note}
        </p>
      )}
    </form>
  )
}
