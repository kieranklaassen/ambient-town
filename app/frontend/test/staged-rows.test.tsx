// @vitest-environment jsdom
//
// A list drawn a part at a time (staged-rows.tsx): its first rows at once,
// and more whenever the row that stands for the rest nears the view.
//
// jsdom has no IntersectionObserver, so the one here is the test's own and
// reports when the test says so. Like the browser's, it speaks once for a row
// it is given and then only when that row comes or goes: a row that stays
// near the view is not reported twice.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page, and `entrypoints/` files are Vite entries.

import { act, cleanup, render, screen } from '@testing-library/react'
import { useRef } from 'react'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { ROWS_AT_A_TIME, ROWS_A_STEP } from '@/pages/live/patch-browser'
import { RestRow, useDrawAhead, useDrawnRows } from '@/pages/live/staged-rows'

import { undescribedControls } from './info-coverage'

/** Where the rest row is, as an observer is told: near the view (within what it looks ahead), or in the view itself. */
type Where = 'near' | 'in view'

class Watcher {
  static made: Watcher[] = []
  watched: Element | null = null
  spoken = false
  constructor(private readonly heard: IntersectionObserverCallback) {
    Watcher.made.push(this)
  }
  observe(element: Element) {
    this.watched = element
  }
  disconnect() {
    this.watched = null
  }
  /** The browser's one report for a row that is near the view when it is first watched. */
  speak(where: Where) {
    this.spoken = true
    // The observer looks 1200 px past the list's foot, at 500 px here.
    const top = where === 'in view' ? 480 : 900
    const seen = { isIntersecting: true, rootBounds: { bottom: 1700 }, boundingClientRect: { top } }
    this.heard([seen as IntersectionObserverEntry], this as unknown as IntersectionObserver)
  }
  /** The observers that still watch a row and have not said where it is. */
  static waiting() {
    return Watcher.made.filter((watcher) => watcher.watched !== null && !watcher.spoken)
  }
}

beforeEach(() => {
  Watcher.made = []
  vi.stubGlobal('IntersectionObserver', Watcher)
})

afterEach(() => {
  cleanup()
  vi.unstubAllGlobals()
})

const ROWS = Array.from({ length: 2000 }, (_, at) => at)

/** A list of two thousand rows under a search word, drawn as the browser's lists draw theirs. */
function Staged({ word }: { word: string }) {
  const list = useRef<HTMLDivElement>(null)
  const rest = useRef<HTMLButtonElement>(null)
  const { drawn, drawMore } = useDrawnRows([ROWS, word])
  const waiting = ROWS.length - drawn
  useDrawAhead(list, rest, waiting > 0, drawn, drawMore)
  return (
    <div ref={list} data-testid="list" data-drawn={drawn}>
      {waiting > 0 && <RestRow ref={rest} waiting={waiting} plural="rows" onDrawMore={() => drawMore(ROWS_AT_A_TIME)} testId="rest" />}
    </div>
  )
}

const drawn = () => Number(screen.getByTestId('list').dataset.drawn)

describe('a list drawn a part at a time', () => {
  it('draws a few more rows as the rest row nears the view, and a whole lot when it is in the view', () => {
    const { container } = render(<Staged word="" />)
    expect(drawn()).toBe(ROWS_AT_A_TIME)
    expect(Watcher.waiting()).toHaveLength(1)
    expect(Watcher.waiting()[0].watched).toBe(screen.getByTestId('rest'))
    act(() => Watcher.waiting()[0].speak('near'))
    expect(drawn()).toBe(ROWS_AT_A_TIME + ROWS_A_STEP)
    // The rows under it changed, so it is watched anew: still near, it draws on.
    expect(Watcher.waiting()).toHaveLength(1)
    act(() => Watcher.waiting()[0].speak('in view'))
    expect(drawn()).toBe(ROWS_AT_A_TIME * 2 + ROWS_A_STEP)
    expect(screen.getByTestId('rest').textContent).toContain(`${ROWS.length - drawn()} more below`)
    expect(undescribedControls(container)).toEqual([])
  })

  it('starts from its first rows again when what it shows changes', () => {
    const view = render(<Staged word="" />)
    act(() => Watcher.waiting()[0].speak('in view'))
    expect(drawn()).toBe(ROWS_AT_A_TIME * 2)
    view.rerender(<Staged word="pad" />)
    expect(drawn()).toBe(ROWS_AT_A_TIME)
  })

  it('asks after the rest row again when more rows were asked for under one search word and the next word came with them', () => {
    const view = render(<Staged word="p" />)
    const [first] = Watcher.waiting()
    // The rest row is in the view. The rows asked for are for the word as it stood, and the next letter lands in the same draw.
    act(() => {
      first.speak('in view')
      view.rerender(<Staged word="pa" />)
    })
    // They were for another list, so the first rows are all there is, with the rest row still in the view.
    expect(drawn()).toBe(ROWS_AT_A_TIME)
    // The observer that spoke will not speak again for a row that never left: one that has yet to speak must be watching it.
    expect(Watcher.waiting()).toHaveLength(1)
    expect(Watcher.waiting()[0].watched).toBe(screen.getByTestId('rest'))
    act(() => Watcher.waiting()[0].speak('in view'))
    expect(drawn()).toBe(ROWS_AT_A_TIME * 2)
  })
})
