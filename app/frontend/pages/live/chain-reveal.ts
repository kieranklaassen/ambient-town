// A block that joins a chain of the bottom bar is brought into the bar: an
// effect added from the browser, or by the agent, goes to the chain's end,
// and the end of a chain wider than the bar is out of sight. One that is
// moved along its chain is followed the same way, and so is one that takes
// another's place: a swap made, undone or made again from elsewhere in the chain.

import { useEffect, type RefObject } from 'react'

/** The room kept between a block brought into view and the bar's edge. */
const REVEAL_MARGIN = 8

/**
 * How far the bar scrolls for a block to stand whole in it, between the
 * bar's `left` and `right` edge: nothing when it does already, to the left
 * as a negative. A block wider than the bar is brought to the bar's left
 * edge, where it starts; `byItsEnd`, to the bar's right edge, where it ends:
 * a plate in hand has its tools there, under the finger that moved it.
 */
export function revealScroll(left: number, right: number, blockLeft: number, blockRight: number, byItsEnd = false): number {
  if (!(right - left > 0)) return 0
  const room = right - left - 2 * REVEAL_MARGIN
  if (blockRight - blockLeft > room)
    return byItsEnd ? Math.round(blockRight - (right - REVEAL_MARGIN)) : Math.round(blockLeft - (left + REVEAL_MARGIN))
  if (blockRight > right - REVEAL_MARGIN) return Math.round(blockRight - (right - REVEAL_MARGIN))
  if (blockLeft < left + REVEAL_MARGIN) return Math.round(blockLeft - (left + REVEAL_MARGIN))
  return 0
}

/**
 * Which blocks to show after a chain changed from `before` to `now`, each in
 * its order along the bar, or none:
 *
 * - One block more than before, whatever else was drawn anew, is an effect
 *   that was added (or brought back by an undo): the first new one. The
 *   effects after a new one are taken down and put up again, so on the master
 *   a new effect comes with a new limiter after it.
 * - The same blocks in another order is one that was moved: the block that
 *   went to another place. Two neighbours that changed places both did, as
 *   far as their order says: the one in hand (`held`) if either is, else both.
 * - Anything else stays as it is: a chain loaded whole, an effect swapped for
 *   another where it stands (`blockSwappedIn` tells that one, for the piece
 *   to say whether a swap is what happened), one taken out.
 */
export function blocksToReveal<T>(before: readonly T[], now: readonly T[], held: (block: T) => boolean = () => false): T[] {
  const known = new Set(before)
  const there = new Set(now)
  const fresh = now.filter((block) => !known.has(block))
  const gone = before.filter((block) => !there.has(block))
  if (fresh.length > 0) return fresh.length === gone.length + 1 ? [fresh[0]] : []
  if (gone.length > 0 || now.every((block, index) => block === before[index])) return []
  // Taking the moved block out leaves both orders the same.
  const without = (list: readonly T[], block: T) => list.filter((entry) => entry !== block)
  const moved = now.filter((block) => {
    const rest = without(before, block)
    return without(now, block).every((entry, index) => entry === rest[index])
  })
  if (moved.length <= 1) return moved
  const inHand = moved.filter(held)
  return inHand.length === 1 ? inHand : moved
}

/**
 * The block that took another's place between `before` and `now`: the first
 * new one, where as many came as went. The effects after a swapped one are
 * taken down and put up again with it, so they are new as well. A chain
 * loaded whole over one as long looks the same, which is why only an edit
 * the piece calls a swap is read this way.
 */
export function blockSwappedIn<T>(before: readonly T[], now: readonly T[]): T | undefined {
  const known = new Set(before)
  const there = new Set(now)
  const fresh = now.filter((block) => !known.has(block))
  const gone = before.filter((block) => !there.has(block))
  return fresh.length > 0 && fresh.length === gone.length ? fresh[0] : undefined
}

const BLOCK = '.lm-chain__item'

/** An edit as the piece's document tells of it: the operation it applied, where there was one. */
export interface Edit {
  entry?: { op: { type: string } }
}

/** What tells of an edit to the piece: its document. */
export interface Edits {
  onChange(listener: (edit?: Edit) => void): () => void
}

/** The operation that adds an effect to a chain; an undo that brings one back applies it too. */
const ADDS_EFFECT = 'device.add'

/** The operation that puts one effect in another's place; undoing a swap, and making it again, apply it too. */
const SWAPS_EFFECT = 'device.replace'

/**
 * How long after an edit of the piece a change to the bar's blocks counts as
 * that edit showing: an effect that is slow to make (a hosted plug-in) takes
 * its time. Past it, blocks that come are the bar being drawn, not the chain
 * being changed.
 */
const EDIT_SHOWS_MS = 3000

/** How long a block that left the bar may be on its way back: the effects after a new one are put up again a moment after they were taken down. */
const REBUILD_MS = 400

function addsBlock(records: readonly MutationRecord[]): boolean {
  return records.some((record) =>
    [...record.addedNodes].some(
      (node) => node instanceof HTMLElement && (node.matches(BLOCK) || node.querySelector(BLOCK) !== null),
    ),
  )
}

/** The last block that is not the master's limiter: where an effect added to a chain goes. */
function lastAdded(blocks: readonly HTMLElement[]): HTMLElement | undefined {
  const free = blocks.filter((block) => block.querySelector('[data-effect-swap="limiter"]') === null)
  return free[free.length - 1] ?? blocks[blocks.length - 1]
}

/** A plate a finger pressed last is in hand: the kit says so on the plate. */
function inHand(block: HTMLElement): boolean {
  return block.querySelector('.lm-plate--held') !== null
}

/**
 * Scrolls the bar to a block the moment it joins the chain that shows, or
 * goes to another place in it: one added, moved or brought back by an undo
 * (`blocksToReveal`), or put in another's place (`blockSwappedIn`, after an
 * edit the piece calls a swap: an undo of one made at the chain's start,
 * pressed with its end in sight, would otherwise change nothing that shows).
 * Only an edit of the piece does it. Blocks that come
 * with no edit are the bar being drawn (the page opening, the chain coming
 * back from under the mix), and another channel or sound coming up
 * (`data-chain` on the bar) is no edit of this chain: the bar stays where it
 * is. A block added while the bar is folded or under the mix is shown when
 * the bar next has a width. The bar's own scroll position, not state: nothing
 * renders for it.
 *
 * Under the mix the chain's blocks are not drawn at all, and all of them are
 * drawn anew when it is back. An effect added meanwhile (from the browser,
 * which turns the bar to the chain to show it) is then told by the count: one
 * more than were put away, after an edit, is that effect, at the chain's end.
 * A chain that was never drawn has no count to go by: the mix is what the
 * page opens on, and another channel may come up under it. There an effect
 * that the piece says was added just before the blocks come is taken for the
 * one to show. An edit of another kind is not: a fader moved in the mix a
 * moment before the chain is opened leaves the bar at its start.
 */
export function useRevealAdded(scroller: RefObject<HTMLElement | null>, edits: Edits | null): void {
  useEffect(() => {
    const bar = scroller.current
    if (!bar || !edits || typeof MutationObserver === 'undefined') return
    const blocks = () => [...bar.querySelectorAll<HTMLElement>(BLOCK)]
    let chain = bar.dataset.chain
    let before = blocks()
    // Whether the bar is away under the mix, and how many blocks the chain had
    // when it went: none for a chain that was never drawn, away before the bar
    // was watched or when its channel came up under the mix.
    let away = bar.hidden
    let putAway: number | null = null
    // Back from under the mix, with its blocks still to come.
    let back = false
    let waiting: HTMLElement[] = []
    let editedAt = Number.NEGATIVE_INFINITY
    let addedAt = Number.NEGATIVE_INFINITY
    let swappedAt = Number.NEGATIVE_INFINITY
    let settling: ReturnType<typeof setTimeout> | undefined
    const stopHearing = edits.onChange((edit) => {
      editedAt = performance.now()
      if (edit?.entry?.op.type === ADDS_EFFECT) addedAt = editedAt
      if (edit?.entry?.op.type === SWAPS_EFFECT) swappedAt = editedAt
    })
    const reveal = (shown: HTMLElement[]) => {
      const box = bar.getBoundingClientRect()
      if (!(box.width > 0)) {
        waiting = shown
        return
      }
      waiting = []
      const at = shown.map((block) => block.getBoundingClientRect())
      const by = revealScroll(
        box.left,
        box.right,
        Math.min(...at.map((rect) => rect.left)),
        Math.max(...at.map((rect) => rect.right)),
        // On a phone a plate is wider than the bar: the one in hand keeps its move cells in sight.
        shown.length === 1 && inHand(shown[0]),
      )
      if (by !== 0) bar.scrollLeft += by
    }
    const changes = new MutationObserver((records) => {
      clearTimeout(settling)
      const now = blocks()
      if (bar.dataset.chain !== chain) {
        chain = bar.dataset.chain
        before = now
        away = bar.hidden
        putAway = null
        back = false
        waiting = []
        // A swap made on the chain that showed is not one on this chain.
        swappedAt = Number.NEGATIVE_INFINITY
        return
      }
      if (bar.hidden) {
        if (!away) putAway = before.length
        away = true
        back = false
      } else if (away) {
        back = true
      }
      const added = addsBlock(records)
      const justAdded = performance.now() - addedAt <= EDIT_SHOWS_MS
      // Back with nothing to wait for: a chain that had no blocks, or one never
      // drawn with no effect on its way. It is as it shows, and what joins it
      // from here on is told as on any chain in sight.
      if (away && back && !added && (putAway === null ? !justAdded : putAway === 0)) {
        away = false
        putAway = null
        before = now
      }
      if (!added) {
        // Taken out for good, unless it is on its way back: what is here is the chain once nothing follows.
        // Under the mix nothing is here, and nothing was taken out.
        if (!away) {
          settling = setTimeout(() => {
            before = blocks()
          }, REBUILD_MS)
        }
        return
      }
      const edited = performance.now() - editedAt <= EDIT_SHOWS_MS
      let shown: HTMLElement[] = []
      if (away) {
        const joined = putAway === null ? justAdded : edited && now.length === putAway + 1
        const last = joined ? lastAdded(now) : undefined
        if (last) shown = [last]
        away = false
        putAway = null
        back = false
      } else if (edited) {
        shown = blocksToReveal(before, now, inHand)
        // One swap shows once: what comes after it is another edit's.
        const swapped = performance.now() - swappedAt <= EDIT_SHOWS_MS ? blockSwappedIn(before, now) : undefined
        swappedAt = Number.NEGATIVE_INFINITY
        if (shown.length === 0 && swapped) shown = [swapped]
      }
      before = now
      if (shown.length > 0) reveal(shown)
    })
    changes.observe(bar, { childList: true, subtree: true, attributes: true, attributeFilter: ['hidden', 'data-chain'] })
    const sizes =
      typeof ResizeObserver === 'undefined'
        ? null
        : new ResizeObserver(() => {
            const still = waiting.filter((block) => block.isConnected)
            if (still.length > 0) reveal(still)
          })
    sizes?.observe(bar)
    return () => {
      clearTimeout(settling)
      stopHearing()
      changes.disconnect()
      sizes?.disconnect()
    }
  }, [scroller, edits])
}
