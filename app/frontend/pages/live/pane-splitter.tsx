import type { PointerEvent } from 'react'

import { infoProps } from '@kieranklaassen/live-mix/react'

interface PaneSplitterProps {
  orientation: 'vertical' | 'horizontal'
  /** The edge of its pane a vertical divider sits on: the right one unless said. */
  edge?: 'left' | 'right'
  label: string
  /** What dragging it resizes, for the info view; left out, it is said by where the divider sits. */
  info?: string
  testId: string
  onPointerDown: (event: PointerEvent<HTMLButtonElement>) => void
  onPointerMove: (event: PointerEvent<HTMLButtonElement>) => void
  onPointerUp: (event: PointerEvent<HTMLButtonElement>) => void
}

export default function PaneSplitter({
  orientation,
  edge = 'right',
  label,
  info,
  testId,
  onPointerDown,
  onPointerMove,
  onPointerUp,
}: PaneSplitterProps) {
  const vertical = orientation === 'vertical'
  return (
    <button
      type="button"
      aria-label={label}
      data-testid={testId}
      // Dragged, not pressed: a key could do nothing with it.
      data-map-skip=""
      {...infoProps(
        label,
        info ??
          (vertical
            ? `Drag left or right to make the pane on its ${edge === 'left' ? 'right' : 'left'} wider or narrower. The pane on the other side takes the room that is left.`
            : 'Drag up or down to make the pane under it taller or shorter. The pane above takes the room that is left.'),
      )}
      onPointerDown={onPointerDown}
      onPointerMove={onPointerMove}
      onPointerUp={onPointerUp}
      onPointerCancel={onPointerUp}
      // Grabbed on six pixels along the whole edge; what shows of it under the pointer is a short grip (`look/top.css`).
      className={`al-splitter ${vertical ? `al-splitter--${edge}` : 'al-splitter--top'}`}
    />
  )
}
