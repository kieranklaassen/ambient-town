// A clock that keeps time where the page's own is slowed down.
//
// The engine looks a fifth of a second ahead on a timer that fires every
// 40 ms. A browser slows the timers of a page nobody is looking at (a frame
// one pixel large, a tab in the background) to one a second or less, and the
// music then arrives late or not at all. A worker's timers are left alone, so
// the ticks are made there and sent to the page.
//
// Where a worker cannot be started (a page that forbids them), the same
// intervals run on the page's timers.

type Timer = ReturnType<typeof setInterval>

export interface WorkerClock {
  setIntervalFn: (callback: () => void, ms: number) => Timer
  clearIntervalFn: (id: Timer) => void
  dispose(): void
}

// What runs in the worker: one interval for each id it is told of.
const TICKER = `
const timers = new Map()
onmessage = ({ data }) => {
  if (data.start !== undefined) timers.set(data.start, setInterval(() => postMessage(data.start), data.ms))
  else if (data.stop !== undefined) { clearInterval(timers.get(data.stop)); timers.delete(data.stop) }
}
`

/** A clock driven from a worker, or null where one cannot be made. */
export function workerClock(): WorkerClock | null {
  if (typeof Worker === 'undefined' || typeof Blob === 'undefined' || typeof URL.createObjectURL !== 'function') {
    return null
  }
  let worker: Worker
  const url = URL.createObjectURL(new Blob([TICKER], { type: 'text/javascript' }))
  try {
    worker = new Worker(url)
  } catch {
    URL.revokeObjectURL(url)
    return null
  }
  // Every interval asked for, so the page's own timers can take them over if the worker never runs.
  const timers = new Map<number, { callback: () => void; ms: number; local: Timer | null }>()
  let next = 1
  let broken = false
  worker.onmessage = (event: MessageEvent<number>) => timers.get(event.data)?.callback()
  // A page that forbids workers says so here and not when one is made.
  worker.onerror = () => {
    if (broken) return
    broken = true
    for (const timer of timers.values()) timer.local = setInterval(timer.callback, timer.ms)
  }
  return {
    setIntervalFn(callback, ms) {
      const id = next
      next += 1
      timers.set(id, { callback, ms, local: broken ? setInterval(callback, ms) : null })
      if (!broken) worker.postMessage({ start: id, ms })
      return id as unknown as Timer
    },
    clearIntervalFn(id) {
      const key = id as unknown as number
      const timer = timers.get(key)
      if (!timer) return
      timers.delete(key)
      if (timer.local !== null) clearInterval(timer.local)
      if (!broken) worker.postMessage({ stop: key })
    },
    dispose() {
      for (const timer of timers.values()) if (timer.local !== null) clearInterval(timer.local)
      timers.clear()
      worker.terminate()
      URL.revokeObjectURL(url)
    },
  }
}
