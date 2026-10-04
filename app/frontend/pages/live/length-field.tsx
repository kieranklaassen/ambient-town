// Bars, on the bar above the ruler ahead of Depth: how long the piece is, and
// ×2 to duplicate the loop. The same length is the brace along the top of the
// ruler, whose end drags (`timeline.tsx`); this is where it is typed.

import { useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { MAX_BARS, MIN_BARS, barsLabel, clampBars } from '@/audio/tempo'

import { keyLine } from './info-keys'
import { shortcutLabel } from './keymap'
import { LENGTH_SHIFT_STEP } from './use-length-drag'

/** Pixels of a drag on the Bars field for one bar: slow enough to land on a length. */
const BARS_DRAG_PX = 6

/** What the Bars field says when hovered. */
export function barsTitle(bars: number): string {
  return `The piece is ${barsLabel(bars)} long, ${MIN_BARS} to ${MAX_BARS}. Type a length and press Return, drag it up or down, or step it with the arrow keys. Shorter cuts the piece off at the new end; longer adds empty bars`
}

/** What ×2 says when hovered, with why it is held when it is. */
export function doubleTitle(bars: number): string {
  if (bars * 2 > MAX_BARS) {
    return `Duplicate the loop: held, because twice ${barsLabel(bars)} is past the ${MAX_BARS} a piece can be`
  }
  return `Duplicate the loop: ${barsLabel(bars * 2)}, with everything painted again in the second half (${shortcutLabel('loop.duplicate')})`
}

interface LengthFieldProps {
  bars: number
  onChange: (bars: number) => void
  /** Double the piece, with its strokes painted again in the second half. */
  onDuplicate: () => void
}

/** How long the piece is, typed in bars, and the button that doubles it. */
export default function LengthField({ bars, onChange, onDuplicate }: LengthFieldProps) {
  // What is being typed. A length is only set when it is finished: "3" on the
  // way to "32" would cut the piece off at bar 3.
  const [draft, setDraft] = useState<string | null>(null)
  const shown = draft ?? String(bars)
  const full = bars * 2 > MAX_BARS

  function commit() {
    // Emptied and left, the field shows the length again: nothing was asked for.
    const typed = draft === null || draft === '' ? Number.NaN : Number(draft)
    setDraft(null)
    if (Number.isFinite(typed) && clampBars(typed) !== bars) onChange(clampBars(typed))
  }

  return (
    <div
      className="flex shrink-0 items-stretch border-l border-al-border text-al-muted"
      role="group"
      aria-label="Length"
    >
      <label
        className="flex items-center pl-1"
        title={barsTitle(bars)}
        {...infoProps(
          'Bars',
          infoText(
            `How long the piece is: ${barsLabel(bars)} now, ${MIN_BARS} to ${MAX_BARS}. The loop, the ruler and an export all run to that end, and the brace along the top of the ruler shows it.`,
            'Longer adds empty bars to paint in. Shorter takes away the strokes and markers that start past the new end and cuts a stroke that runs over it; one undo brings them back.',
            `Type a length and press Return, or step it with the arrow keys (Shift for ${LENGTH_SHIFT_STEP} bars).`,
            'Drag it up or down and the piece takes the length where you let go: Shift makes the drag finer, and Esc puts the number back.',
          ),
        )}
      >
        <span className="pr-1 whitespace-nowrap">Bars</span>
        <input
          type="text"
          inputMode="numeric"
          // Dragged as a number field is: the length is set where the drag ends, as a typed one is on Return.
          data-number-drag=""
          min={MIN_BARS}
          max={MAX_BARS}
          data-drag-px={BARS_DRAG_PX}
          value={shown}
          onChange={(event) => setDraft(event.target.value.replace(/[^0-9]/g, '').slice(0, 3))}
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
              const step = (event.shiftKey ? LENGTH_SHIFT_STEP : 1) * (event.key === 'ArrowUp' ? 1 : -1)
              const next = clampBars(bars + step)
              setDraft(null)
              if (next !== bars) onChange(next)
            }
          }}
          aria-label="Bars"
          className="al-field px-1 text-right font-mono text-[10px] tabular-nums text-al-control-value"
          // As wide as what it says, and never narrower than two figures.
          style={{ width: `calc(${Math.max(2, shown.length)}ch + 8px)` }}
          data-testid="length-bars"
        />
      </label>
      <button
        type="button"
        onClick={onDuplicate}
        disabled={full}
        className="al-cell w-6 border-r-0 font-mono text-[10px] disabled:opacity-45"
        aria-label="Duplicate the loop"
        title={doubleTitle(bars)}
        data-testid="length-double"
        {...infoProps(
          'Duplicate the loop',
          infoText(
            `Makes the piece twice as long, ${barsLabel(Math.min(MAX_BARS, bars * 2))}, and paints everything again in the second half as it stands in the first: Duplicate Time in Ableton Live. Markers stay where they are. One undo step.`,
            full && `Held now: a piece can be ${MAX_BARS} bars at most.`,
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
