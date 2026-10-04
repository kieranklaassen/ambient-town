// On a phone the browser is a drawer over the field, and an open bottom bar
// can leave it less height than its own parts take. The drawer then scrolls
// as one: what narrows the list (the tabs, the search, the chips, the kinds)
// goes up under the list, and the list and what stands under it (a line on
// what went wrong, the picked row's foot with its action) stay at the
// drawer's foot, in sight. The stylesheet holds them there; each needs to
// know how much stands under it, which only the page can measure. A drawer
// with room for all its parts is told nothing, and is drawn as it always was.

/** The custom property each held block reads: how far its foot stays from the drawer's. */
export const HELD_VAR = '--al-held'

/** On the pane while it holds its blocks: the stylesheet holds them only then. */
export const HELD_ATTR = 'data-held'

/** The list, and each block in the flow after it: the splitter that follows them is a button and lies over the pane. */
const HELD = ':scope > .al-list, :scope > .al-list ~ :is(p, div)'

/** What the held blocks leave of the drawer at the least, in px: two rows for what scrolls under them. */
export const HELD_LEAVES = 40

/**
 * How far the foot of each block stays from the drawer's foot: the heights
 * of the blocks under it, the list's first. Nothing is held in a drawer of
 * `room` px that the blocks would all but fill, since what scrolls under
 * them could then never be seen: there the drawer scrolls plainly, every
 * part in its own place.
 */
export function heldOffsets(heights: readonly number[], room: number): number[] {
  if (heights.reduce((sum, height) => sum + height, 0) + HELD_LEAVES > room) return []
  const offsets = heights.map(() => 0)
  for (let index = heights.length - 2; index >= 0; index--) offsets[index] = offsets[index + 1] + heights[index + 1]
  return offsets
}

/**
 * A ref for the browser's pane. While the pane is a drawer with more in it
 * than it has height for, it tells the list and each block under it how much
 * stands under them, and again whenever one of them comes, goes or changes
 * its height, or the drawer does. With room for everything, or as a pane
 * beside the field, it tells them nothing.
 */
export function holdDrawerFoot(pane: HTMLElement | null): (() => void) | undefined {
  if (!pane || typeof ResizeObserver === 'undefined' || typeof MutationObserver === 'undefined') return undefined
  let held: HTMLElement[] = []
  const measure = () => {
    const short = pane.classList.contains('al-drawer') && pane.scrollHeight > pane.clientHeight
    const offsets = short ? heldOffsets(held.map((block) => block.offsetHeight), pane.clientHeight) : []
    if (pane.hasAttribute(HELD_ATTR) !== offsets.length > 0) pane.toggleAttribute(HELD_ATTR, offsets.length > 0)
    held.forEach((block, index) => {
      const value = index in offsets ? `${offsets[index]}px` : ''
      if (block.style.getPropertyValue(HELD_VAR) !== value) block.style.setProperty(HELD_VAR, value)
    })
  }
  const sizes = new ResizeObserver(measure)
  const gather = () => {
    sizes.disconnect()
    held = [...pane.querySelectorAll<HTMLElement>(HELD)]
    sizes.observe(pane)
    for (const block of held) sizes.observe(block)
    measure()
  }
  // The blocks change with the list shown and with what is picked, and the pane is a drawer or not by its class.
  const changes = new MutationObserver(gather)
  changes.observe(pane, { childList: true, attributes: true, attributeFilter: ['class'] })
  gather()
  return () => {
    changes.disconnect()
    sizes.disconnect()
    pane.removeAttribute(HELD_ATTR)
  }
}
