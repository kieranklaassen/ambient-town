import { useLayoutEffect, useReducer, useRef } from 'react'
import { flushSync } from 'react-dom'

// A value kept outside React, for what changes many times a second and is
// shown in one small place: how far the timeline's pane is scrolled, what the
// keep buffer holds. Held in a component's state, each change rendered that
// component and everything in it again. Held here, only what shows the value
// listens for it, and everything else reads it at the moment it needs it.
// (The playhead has a store of its own, `playhead-store`, for its two numbers.)

/** A value that can be read and listened for. Something worked out from a store is one too: it reads the store and listens to it. */
export interface ReadableValue<T> {
  get(): T
  /** Calls `listener` after every change, until what it returns is called. */
  subscribe(listener: () => void): () => void
}

export interface ValueStore<T> extends ReadableValue<T> {
  /** Listeners only hear of a change. */
  set(value: T): void
}

export function createValueStore<T>(initial: T): ValueStore<T> {
  let value = initial
  const listeners = new Set<() => void>()
  return {
    get: () => value,
    set(next) {
      if (Object.is(next, value)) return
      value = next
      // A listener that leaves while the others are told is not told after it has left.
      for (const listener of [...listeners]) if (listeners.has(listener)) listener()
    },
    subscribe(listener) {
      listeners.add(listener)
      return () => {
        listeners.delete(listener)
      }
    },
  }
}

/** What is read in place of a store that is not there: null, and it never changes. */
export const NO_VALUE: ReadableValue<null> = createValueStore(null)

/**
 * Something worked out from the value: renders again only when that changes.
 * What `select` answers has to be the same value for as long as it means the
 * same: a number, a text, or something the store itself holds, not a list or
 * an object made on each call.
 *
 * As with the playhead, a change is told to React as a state change of the
 * component's own and not through `useSyncExternalStore`, so that it is
 * rendered in the same turn as what changed with it. It listens from the
 * layout effect on, before the component above it runs its own: a value that
 * component sets as it lays itself out is on the page before the page is painted.
 */
export function useValueSelector<T, S>(store: ReadableValue<T>, select: (value: T) => S): S {
  const value = select(store.get())
  // What this render shows and how it was worked out: what a change is held against.
  const shown = useRef({ value, select })
  shown.current = { value, select }
  const [, renderAgain] = useReducer((renders: number) => renders + 1, 0)
  useLayoutEffect(() => {
    const changed = () => {
      const { value, select } = shown.current
      if (!Object.is(select(store.get()), value)) renderAgain()
    }
    // It may have changed between the render and here.
    changed()
    return store.subscribe(changed)
  }, [store])
  return value
}

/**
 * As `useValueSelector`, for what must be on the page in the frame the value
 * changed in: what is made only for the part of the loop the pane shows. A
 * change told as a state change is rendered when React next gets a turn, and
 * from a frame of the playhead or a scroll that is after the page was
 * painted: a far jump showed one frame of a pane with nothing made for it.
 *
 * Here a change is rendered at the end of the turn it came in, before the
 * page is painted, wherever it came from: a frame, a scroll, a tool, or the
 * component above laying itself out. By then React is never in the middle of
 * a render, so it can be told to render at once; and if what else changed in
 * the turn has rendered the component meanwhile, there is nothing left to do.
 * The price is the one named above: this render does not wait for a state
 * change still on its way. Take it only where a frame late is seen.
 * (`useSyncExternalStore` renders at once too, but holds a change against the
 * way the value was worked out a render ago: a zoom step, which changes that
 * and the scroll together, was rendered more often than it is here.)
 */
export function useValueSelectorAtOnce<T, S>(store: ReadableValue<T>, select: (value: T) => S): S {
  const value = select(store.get())
  // What this render shows and how it was worked out: what a change is held against.
  const shown = useRef({ value, select })
  shown.current = { value, select }
  const [, renderAgain] = useReducer((renders: number) => renders + 1, 0)
  useLayoutEffect(() => {
    let asked = false
    let gone = false
    const behind = () => {
      const { value, select } = shown.current
      return !Object.is(select(store.get()), value)
    }
    const render = () => {
      asked = false
      if (!gone && behind()) flushSync(renderAgain)
    }
    const changed = () => {
      if (asked || !behind()) return
      asked = true
      queueMicrotask(render)
    }
    // It may have changed between the render and here.
    changed()
    const leave = store.subscribe(changed)
    return () => {
      gone = true
      leave()
    }
  }, [store])
  return value
}

const whole = <T>(value: T) => value

/** The value itself: renders again every time it changes. Only for what shows it. */
export function useValue<T>(store: ReadableValue<T>): T {
  return useValueSelector(store, whole)
}
