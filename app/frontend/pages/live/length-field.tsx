// Length, on the bar above the ruler ahead of Depth: how long the piece is,
// in seconds, and ×2 to duplicate the loop. The same length is the brace
// along the top of the ruler, whose end drags (`timeline.tsx`); this is where
// it is typed.
//
// The piece is whole bars at its tempo underneath (`audio/tempo.ts`), so a
// length asked for in seconds takes the nearest one there is, and the field
// then shows the length the piece really has. A piece read by tempo says its
// bars instead: the field is called Bars, and takes and shows a count of them.

import { useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { DEFAULT_BPM, MIN_BARS, barsLabel, clampBars, maxBars } from '@/audio/tempo'

import { keyLine } from './info-keys'
import { shortcutLabel } from './keymap'
import { barSecAt, barsForSeconds, lengthTyped, pieceSec, pieceSecRange, secondsFigure, secondsShort, secondsWords, typedSeconds } from './time-text'
import { LENGTH_SHIFT_STEP } from './use-length-drag'

/** Pixels of a drag on the Length field for one step: slow enough to land on a length. */
const LENGTH_DRAG_PX = 6
/** The most figures a length is typed with: "1535.5", "25:36.5". */
const LENGTH_TYPED_MOST = 7
/** The most figures the field makes room for. Past it a typed one scrolls: the row it is on has no more to give. */
const LENGTH_SHOWN_MOST = 5
/** From here up the field says whole seconds: a tenth of one is nothing on a piece this long. */
const LENGTH_WHOLE_FROM_SEC = 100

/** The length as the field says it: "32", "39.2", "122". */
export function lengthFigure(sec: number): string {
  return sec >= LENGTH_WHOLE_FROM_SEC ? String(Math.round(sec)) : secondsFigure(sec)
}

/** The bars typed into the field of a piece read by tempo: a whole number. NaN for anything else. */
export function typedBars(text: string): number {
  return /^\d+$/.test(text.trim()) ? Number(text.trim()) : Number.NaN
}

/** What the Length field says when hovered. */
export function lengthTitle(bars: number, bpm: number = DEFAULT_BPM, byTempo = false): string {
  if (byTempo) {
    return `The piece is ${barsLabel(bars)} long, ${MIN_BARS} to ${maxBars()}. Type a count of bars and press Return, drag it up or down, or step it with the arrow keys. Shorter cuts the piece off at the new end; longer adds empty room`
  }
  const { min, max } = pieceSecRange(bpm)
  return `The piece is ${secondsWords(pieceSec(bars, bpm))} long, ${secondsFigure(min)} to ${secondsFigure(max)}. Type a length in seconds and press Return, drag it up or down, or step it with the arrow keys. It takes the nearest length in steps of ${secondsShort(barSecAt(bpm))}. Shorter cuts the piece off at the new end; longer adds empty room`
}

/** What ×2 says when hovered, with why it is held when it is. */
export function doubleTitle(bars: number, bpm: number = DEFAULT_BPM, byTempo = false): string {
  if (bars * 2 > maxBars()) {
    return byTempo
      ? `Duplicate the loop: held, because twice ${barsLabel(bars)} is past the ${maxBars()} a piece can be`
      : `Duplicate the loop: held, because twice ${secondsWords(pieceSec(bars, bpm))} is past the ${secondsFigure(pieceSecRange(bpm).max)} a piece can be`
  }
  return `Duplicate the loop: ${byTempo ? barsLabel(bars * 2) : secondsWords(pieceSec(bars * 2, bpm))}, with everything painted again in the second half (${shortcutLabel('loop.duplicate')})`
}

interface LengthFieldProps {
  bars: number
  /** The piece's tempo: what a bar comes to in seconds. Left out, the tempo of a new piece. */
  bpm?: number
  /** The piece is read by tempo: the field says and takes bars, where it otherwise says seconds. */
  byTempo?: boolean
  onChange: (bars: number) => void
  /** Double the piece, with its strokes painted again in the second half. */
  onDuplicate: () => void
}

/** How long the piece is, typed in seconds (in bars, for a piece read by tempo), and the button that doubles it. */
export default function LengthField({ bars, bpm = DEFAULT_BPM, byTempo = false, onChange, onDuplicate }: LengthFieldProps) {
  // What is being typed. A length is only set when it is finished: "3" on the
  // way to "32" would cut the piece off at three seconds.
  const [draft, setDraft] = useState<string | null>(null)
  const sec = pieceSec(bars, bpm)
  const step = barSecAt(bpm)
  const range = pieceSecRange(bpm)
  const shown = draft ?? (byTempo ? String(bars) : lengthFigure(sec))
  const most = maxBars()
  const full = bars * 2 > most

  function commit() {
    // Emptied and left, the field shows the length again: nothing was asked for.
    const typed = draft === null ? Number.NaN : byTempo ? typedBars(draft) : typedSeconds(draft)
    setDraft(null)
    if (!Number.isFinite(typed)) return
    // The nearest length the piece can take; the field then shows that one.
    const next = byTempo ? clampBars(typed) : barsForSeconds(typed, bpm)
    if (next !== bars) onChange(next)
  }

  return (
    <div
      className="flex shrink-0 items-stretch border-l border-al-border text-al-muted"
      role="group"
      aria-label="Length"
    >
      <label
        className="flex items-center pl-1"
        title={lengthTitle(bars, bpm, byTempo)}
        {...infoProps(
          'Length',
          byTempo
            ? infoText(
                `How long the piece is: ${barsLabel(bars)} now, ${MIN_BARS} to ${most}. The loop, the ruler and an export all run to that end, and the brace along the top of the ruler shows it.`,
                'Longer adds empty room to paint in. Shorter takes away the strokes and markers that start past the new end and cuts a stroke that runs over it; one undo brings them back.',
                `Type a count of bars and press Return. The arrow keys step it by a bar (Shift for ${LENGTH_SHIFT_STEP}).`,
                'Drag it up or down and the piece takes the length where you let go: Shift makes the drag finer, and Esc puts the number back.',
              )
            : infoText(
            `How long the piece is: ${secondsWords(sec)} now, ${secondsFigure(range.min)} to ${secondsFigure(range.max)}. The loop, the ruler and an export all run to that end, and the brace along the top of the ruler shows it.`,
            'Longer adds empty room to paint in. Shorter takes away the strokes and markers that start past the new end and cuts a stroke that runs over it; one undo brings them back.',
            `Type a length in seconds (or as 1:30) and press Return: the piece takes the nearest length it can, in steps of ${secondsShort(step)}, and the field shows it. The arrow keys step it by ${secondsShort(step)} (Shift for ${secondsShort(step * LENGTH_SHIFT_STEP)}).`,
            'Drag it up or down and the piece takes the length where you let go: Shift makes the drag finer, and Esc puts the number back.',
          ),
        )}
      >
        <span className="pr-1 whitespace-nowrap">{byTempo ? 'Bars' : 'Length'}</span>
        <input
          type="text"
          inputMode={byTempo ? 'numeric' : 'decimal'}
          // Dragged as a number field is: the length is set where the drag ends, as a typed one is on Return.
          data-number-drag=""
          min={byTempo ? MIN_BARS : range.min}
          max={byTempo ? most : range.max}
          // A step of the piece's length is seldom a round number of seconds: the drag writes it as the field does.
          data-drag-step={byTempo ? 1 : step}
          data-drag-decimals={byTempo || sec >= LENGTH_WHOLE_FROM_SEC ? 0 : 1}
          data-drag-px={LENGTH_DRAG_PX}
          value={shown}
          // A comma stays as it is typed: it is the decimal key of many keyboards, and is read as the point.
          onChange={(event) => setDraft((byTempo ? event.target.value.replace(/\D/g, '') : lengthTyped(event.target.value)).slice(0, LENGTH_TYPED_MOST))}
          onBlur={commit}
          onKeyDown={(event) => {
            if (event.key === 'Enter') {
              event.currentTarget.blur()
            } else if (event.key === 'Escape') {
              setDraft(null)
              // Let go of the field without setting what was typed: the blur finds no draft.
              const field = event.currentTarget
              queueMicrotask(() => field.blur())
            } else if (event.key === 'ArrowUp' || event.key === 'ArrowDown') {
              event.preventDefault()
              const steps = (event.shiftKey ? LENGTH_SHIFT_STEP : 1) * (event.key === 'ArrowUp' ? 1 : -1)
              const next = clampBars(bars + steps)
              setDraft(null)
              if (next !== bars) onChange(next)
            }
          }}
          aria-label={byTempo ? 'Length in bars' : 'Length in seconds'}
          className="al-field px-1 text-right font-mono text-[10px] tabular-nums text-al-control-value"
          // As wide as what it says, from two figures to the most there is room for.
          style={{ width: `calc(${Math.min(LENGTH_SHOWN_MOST, Math.max(2, shown.length))}ch + 8px)` }}
          data-testid="length-field"
          data-bars={bars}
        />
        {byTempo ? <span className="w-1" aria-hidden="true" /> : <span className="font-mono text-[10px] text-al-dim">s</span>}
      </label>
      <button
        type="button"
        onClick={onDuplicate}
        disabled={full}
        className="al-cell w-5 border-r-0 font-mono text-[10px] disabled:opacity-45"
        aria-label="Duplicate the loop"
        title={doubleTitle(bars, bpm, byTempo)}
        data-testid="length-double"
        {...infoProps(
          'Duplicate the loop',
          infoText(
            `Makes the piece twice as long, ${byTempo ? barsLabel(Math.min(most, bars * 2)) : secondsWords(pieceSec(Math.min(most, bars * 2), bpm))}, and paints everything again in the second half as it stands in the first: Duplicate Time in Ableton Live. Markers stay where they are. One undo step.`,
            full && `Held now: a piece can be ${byTempo ? barsLabel(most) : secondsWords(range.max)} at most.`,
            keyLine('loop.duplicate'),
            `${shortcutLabel('stroke.duplicate')} does the same while no stroke is selected.`,
          ),
        )}
      >
        ×2
      </button>
    </div>
  )
}
