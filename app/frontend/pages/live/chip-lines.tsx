import { Chevron, infoProps } from '@kieranklaassen/live-mix/react'
import { useCallback, useEffect, useLayoutEffect, useRef, useState, type HTMLAttributes } from 'react'

/** The line that says how many more there are, in pixels: its room is kept under the last whole line. */
const MORE_PX = 20

/** What of a cut list shows: how tall it is, in whole lines, and how many of its chips are under them. */
interface Cut {
  height: number
  below: number
}

/** Where the lines are cut, for chips that end at these places in a list scrolled this far down; null where they all fit. */
export function cutLines(chips: readonly { bottom: number }[], room: number, scrolled = 0): Cut | null {
  const whole = Math.max(0, ...chips.map((chip) => chip.bottom))
  if (whole <= room) return null
  // One line at the least, in a panel too low for that and the words under it.
  const first = Math.min(...chips.map((chip) => chip.bottom))
  const height = Math.max(first, ...chips.map((chip) => chip.bottom).filter((bottom) => bottom <= room - MORE_PX))
  return { height, below: chips.filter((chip) => chip.bottom > scrolled + height + 1).length }
}

/**
 * Chips on as many lines as they need. In a panel with no room for all of
 * them they are cut under a whole line, which says that nothing of it is
 * missing, and the count of those below stands under it. They are reached by
 * scrolling the list, by going on to the next chip with the keys, or by a
 * press on that count, which brings the next lines.
 */
export default function ChipLines({ as: List = 'div', className, children, ...rest }: HTMLAttributes<HTMLElement> & { as?: 'ul' | 'div' }) {
  const boxRef = useRef<HTMLDivElement>(null)
  const listRef = useRef<HTMLElement>(null)
  const [cut, setCut] = useState<Cut | null>(null)
  const measure = useCallback(() => {
    const box = boxRef.current
    const list = listRef.current
    if (!box || !list) return
    const chips = [...list.children].map((el) => {
      const { offsetTop, offsetHeight } = el as HTMLElement
      return { bottom: offsetTop + offsetHeight }
    })
    const next = cutLines(chips, box.clientHeight, list.scrollTop)
    setCut((was) => (was?.height === next?.height && was?.below === next?.below ? was : next))
  }, [])
  // After every render: another effect under the cursor brings other chips.
  useLayoutEffect(measure)
  useEffect(() => {
    const box = boxRef.current
    if (!box || typeof ResizeObserver === 'undefined') return
    const watch = new ResizeObserver(measure)
    watch.observe(box)
    return () => watch.disconnect()
  }, [measure])
  return (
    <div ref={boxRef} className="al-chip-lines">
      <List
        // One element or the other, read for its places alone.
        ref={listRef as never}
        className={className}
        style={cut ? { blockSize: cut.height } : undefined}
        onScroll={measure}
        {...rest}
      >
        {children}
      </List>
      {/* For the pointer alone: the list itself is whole for a screen reader, and the keys go through its chips. The focus stays where it was. */}
      {cut && (
        <button
          type="button"
          tabIndex={-1}
          aria-hidden="true"
          className="al-chip-lines__more"
          data-end={cut.below > 0 ? undefined : ''}
          onMouseDown={(event) => event.preventDefault()}
          onClick={() => {
            const list = listRef.current
            if (!list) return
            // To the top of the first chip that is under the lines in sight.
            const next = [...list.children].find((el) => (el as HTMLElement).offsetTop >= list.scrollTop + cut.height) as HTMLElement | undefined
            list.scrollTop = cut.below > 0 && next ? next.offsetTop : 0
          }}
          {...infoProps('More below', 'There are more of them than the lines there is room for. A press brings the next lines, and at the end the first again; the list scrolls too.')}
        >
          {cut.below > 0 ? `${cut.below} more below` : 'The last of them'}
          <Chevron />
        </button>
      )}
    </div>
  )
}
