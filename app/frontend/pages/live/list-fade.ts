// A list in the bottom bar that is longer than the bar is tall draws no
// scroll bar, as nothing in the bar does. What stands in for one is the edge
// it is cut at, faded: the list says which of its ends has more beyond it
// (`data-cut`), and the stylesheet fades that end. It follows the bar's
// height and what the list holds, which React need not hear of.

import { useLayoutEffect, type RefObject } from 'react'

import { chainCut, type ChainCut } from './chain-fit'

/** Which ends of a list its room cuts: there is more to scroll to that way. */
export type ListCut = ChainCut

/** Which ends a room `room` tall cuts of a list `needs` tall, scrolled `at` from its top. */
export const listCut = chainCut

/** Writes which ends of itself a list cuts onto it (`data-cut`), where the stylesheet fades them. */
function markCut(list: HTMLElement): void {
  const cut = listCut(list.scrollTop, list.clientHeight, list.scrollHeight)
  if (cut === (list.dataset.cut ?? null)) return
  if (cut) list.dataset.cut = cut
  else delete list.dataset.cut
}

/**
 * Keeps `list` saying which of its ends it cuts: as it is scrolled, as its room changes with the bar's
 * height, and as rows come and go. A wheel is the list's own, as it is for any list that scrolls up and
 * down, so nothing is done to it here. Answers how to leave off.
 */
export function followCut(list: HTMLElement): () => void {
  const mark = () => markCut(list)
  mark()
  list.addEventListener('scroll', mark, { passive: true })
  const stop = () => list.removeEventListener('scroll', mark)
  // Where nothing reports a height (a test's page), the ends are as they were first read.
  if (typeof ResizeObserver === 'undefined') return stop
  // What is in it is followed by the height of its parts, and not by each change inside them: a meter and a clock
  // write a figure on every frame.
  const resized = new ResizeObserver(mark)
  const follow = () => {
    resized.disconnect()
    resized.observe(list)
    for (const part of list.children) resized.observe(part)
  }
  follow()
  const changed = new MutationObserver(follow)
  changed.observe(list, { childList: true })
  return () => {
    stop()
    resized.disconnect()
    changed.disconnect()
  }
}

/** `followCut` for a list a component draws, for as long as it draws it. */
export function useListFade(list: RefObject<HTMLElement | null>): void {
  useLayoutEffect(() => (list.current ? followCut(list.current) : undefined), [list])
}
