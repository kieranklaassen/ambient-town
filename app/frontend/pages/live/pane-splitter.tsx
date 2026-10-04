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
      className={
        vertical
          ? // It is grabbed on six pixels and lit on the four against the gap, so the light is clear of the pane's last cells.
            `absolute top-0 ${edge === 'left' ? 'left-0 hover:shadow-[inset_4px_0_0_var(--color-al-accent)]' : 'right-0 hover:shadow-[inset_-4px_0_0_var(--color-al-accent)]'} z-20 h-full w-1.5 cursor-col-resize touch-none border-0 bg-transparent p-0`
          : // Grabbed on six pixels too, and lit on the two at the bar's top edge: the row it lies on keeps its words.
            'absolute top-0 right-0 left-0 z-20 h-1.5 w-full cursor-row-resize touch-none border-0 bg-transparent p-0 hover:shadow-[inset_0_2px_0_var(--color-al-accent)]'
      }
    />
  )
}
