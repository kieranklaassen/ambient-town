// The clock the player keeps time by where the page's own timers are slowed
// down: intervals made in a worker, or on the page where a worker cannot run.
// The worker here is a stand-in that runs the clock's own script on the
// test's timers, as a browser's would on its own.

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'

import { workerClock } from './worker-clock'

class FakeBlob {
  constructor(
    readonly parts: readonly string[],
    readonly options: { type?: string } = {},
  ) {}
}

/** What a page told its worker, or a worker its page. */
type Told = { start: number; ms: number } | { stop: number }

class FakeWorker {
  static made: FakeWorker[] = []
  /** Set for a page that forbids workers: making one throws. */
  static forbidden = false
  /** Set for a worker that is made and then never runs. */
  static dead = false

  onmessage: ((event: { data: number }) => void) | null = null
  onerror: (() => void) | null = null
  readonly posted: Told[] = []
  terminated = false
  private readonly hear: ((data: Told) => void) | null

  constructor(readonly url: string) {
    if (FakeWorker.forbidden) throw new Error('Workers are not allowed here.')
    FakeWorker.made.push(this)
    this.hear = FakeWorker.dead ? null : run(scripts.get(url) ?? '', (id) => this.onmessage?.({ data: id }))
  }

  postMessage(message: Told) {
    this.posted.push(message)
    if (!this.terminated) this.hear?.(message)
  }

  terminate() {
    this.terminated = true
  }
}

/** The scripts handed out as addresses, and the addresses given back. */
const scripts = new Map<string, string>()
const revoked: string[] = []
const blobs: FakeBlob[] = []

/** Runs a worker's script as a worker would: it hears what is posted to it and posts back through `post`. */
function run(source: string, post: (id: number) => void): (data: Told) => void {
  const scope: { onmessage: ((event: { data: Told }) => void) | null; postMessage: (id: number) => void } = {
    onmessage: null,
    postMessage: post,
  }
  new Function('scope', `with (scope) { ${source} }`)(scope)
  return (data) => scope.onmessage?.({ data })
}

function clock() {
  const made = workerClock()
  if (!made) throw new Error('No clock was made.')
  return { clock: made, worker: FakeWorker.made.at(-1)! }
}

beforeEach(() => {
  vi.useFakeTimers()
  FakeWorker.made = []
  FakeWorker.forbidden = false
  FakeWorker.dead = false
  scripts.clear()
  revoked.length = 0
  blobs.length = 0
  vi.stubGlobal('Worker', FakeWorker)
  vi.stubGlobal(
    'Blob',
    class extends FakeBlob {
      constructor(parts: readonly string[], options?: { type?: string }) {
        super(parts, options)
        blobs.push(this)
      }
    },
  )
  vi.stubGlobal('URL', {
    createObjectURL: (blob: FakeBlob) => {
      const url = `blob:ticker-${scripts.size + 1}`
      scripts.set(url, blob.parts.join(''))
      return url
    },
    revokeObjectURL: (url: string) => void revoked.push(url),
  })
})

afterEach(() => {
  vi.useRealTimers()
  vi.unstubAllGlobals()
})

describe('a clock driven from a worker', () => {
  it('is none where the page has no worker, or nothing to make its script from', () => {
    vi.stubGlobal('Worker', undefined)
    expect(workerClock()).toBeNull()
    vi.stubGlobal('Worker', FakeWorker)
    vi.stubGlobal('Blob', undefined)
    expect(workerClock()).toBeNull()
    vi.stubGlobal('Blob', FakeBlob)
    vi.stubGlobal('URL', {})
    expect(workerClock()).toBeNull()
    expect(FakeWorker.made).toEqual([])
  })

  it('is none where a worker may not be made, and gives the script’s address back', () => {
    FakeWorker.forbidden = true
    expect(workerClock()).toBeNull()
    expect(revoked).toEqual(['blob:ticker-1'])
  })

  it('makes its worker from a script of its own', () => {
    const { worker } = clock()
    expect(blobs).toHaveLength(1)
    expect(blobs[0].options).toEqual({ type: 'text/javascript' })
    expect(worker.url).toBe('blob:ticker-1')
    expect(revoked).toEqual([])
    expect(worker.posted).toEqual([])
  })

  it('has the worker tick each interval it is told of, until told to stop it', () => {
    clock()
    const heard: number[] = []
    const tell = run(scripts.get('blob:ticker-1')!, (id) => heard.push(id))
    tell({ start: 1, ms: 40 })
    tell({ start: 2, ms: 100 })
    vi.advanceTimersByTime(100)
    expect(heard).toEqual([1, 1, 2])
    tell({ stop: 1 })
    vi.advanceTimersByTime(100)
    expect(heard).toEqual([1, 1, 2, 2])
    // Stopping one it never had does nothing.
    tell({ stop: 9 })
    vi.advanceTimersByTime(100)
    expect(heard).toEqual([1, 1, 2, 2, 2])
  })

  it('calls back as often as it was asked, on the worker’s ticks and not the page’s timers', () => {
    const { clock: made, worker } = clock()
    const tick = vi.fn()
    made.setIntervalFn(tick, 40)
    expect(worker.posted).toEqual([{ start: 1, ms: 40 }])
    vi.advanceTimersByTime(120)
    // Once for each tick: nothing on the page counts beside the worker.
    expect(tick).toHaveBeenCalledTimes(3)
    // A tick is the worker's word alone.
    worker.onmessage?.({ data: 1 })
    expect(tick).toHaveBeenCalledTimes(4)
  })

  it('keeps several intervals apart', () => {
    const { clock: made, worker } = clock()
    const fast = vi.fn()
    const slow = vi.fn()
    const ids = [made.setIntervalFn(fast, 40), made.setIntervalFn(slow, 100)]
    expect(new Set(ids).size).toBe(2)
    expect(worker.posted).toEqual([
      { start: 1, ms: 40 },
      { start: 2, ms: 100 },
    ])
    vi.advanceTimersByTime(200)
    expect([fast.mock.calls.length, slow.mock.calls.length]).toEqual([5, 2])
  })

  it('stops an interval when told, and tells the worker', () => {
    const { clock: made, worker } = clock()
    const tick = vi.fn()
    const other = vi.fn()
    const id = made.setIntervalFn(tick, 40)
    made.setIntervalFn(other, 40)
    vi.advanceTimersByTime(40)
    made.clearIntervalFn(id)
    expect(worker.posted.at(-1)).toEqual({ stop: 1 })
    vi.advanceTimersByTime(80)
    expect([tick.mock.calls.length, other.mock.calls.length]).toEqual([1, 3])
    // A tick that was already on its way is not passed on.
    worker.onmessage?.({ data: 1 })
    expect(tick).toHaveBeenCalledTimes(1)
    // Stopped twice, the worker is told once.
    made.clearIntervalFn(id)
    expect(worker.posted.filter((told) => 'stop' in told)).toHaveLength(1)
  })

  it('stops its worker and gives the script’s address back when it is done with', () => {
    const { clock: made, worker } = clock()
    const tick = vi.fn()
    made.setIntervalFn(tick, 40)
    made.dispose()
    expect(worker.terminated).toBe(true)
    expect(revoked).toEqual(['blob:ticker-1'])
    worker.onmessage?.({ data: 1 })
    expect(tick).not.toHaveBeenCalled()
  })
})

describe('where the worker never runs', () => {
  beforeEach(() => {
    FakeWorker.dead = true
  })

  it('hands the intervals it was asked for to the page’s timers when the worker says so', () => {
    const { clock: made, worker } = clock()
    const fast = vi.fn()
    const slow = vi.fn()
    made.setIntervalFn(fast, 40)
    made.setIntervalFn(slow, 100)
    vi.advanceTimersByTime(200)
    expect([fast.mock.calls.length, slow.mock.calls.length]).toEqual([0, 0])
    expect(vi.getTimerCount()).toBe(0)

    worker.onerror?.()
    expect(vi.getTimerCount()).toBe(2)
    vi.advanceTimersByTime(200)
    expect([fast.mock.calls.length, slow.mock.calls.length]).toEqual([5, 2])
  })

  it('takes them over once, however often the worker fails', () => {
    const { clock: made, worker } = clock()
    const tick = vi.fn()
    made.setIntervalFn(tick, 40)
    worker.onerror?.()
    worker.onerror?.()
    expect(vi.getTimerCount()).toBe(1)
    vi.advanceTimersByTime(40)
    expect(tick).toHaveBeenCalledTimes(1)
  })

  it('runs an interval asked for after that on the page’s timers, and asks the worker nothing', () => {
    const { clock: made, worker } = clock()
    worker.onerror?.()
    const tick = vi.fn()
    const id = made.setIntervalFn(tick, 40)
    expect(worker.posted).toEqual([])
    vi.advanceTimersByTime(80)
    expect(tick).toHaveBeenCalledTimes(2)

    made.clearIntervalFn(id)
    expect(vi.getTimerCount()).toBe(0)
    expect(worker.posted).toEqual([])
    vi.advanceTimersByTime(80)
    expect(tick).toHaveBeenCalledTimes(2)
  })

  it('stops an interval that the page took over', () => {
    const { clock: made, worker } = clock()
    const tick = vi.fn()
    const other = vi.fn()
    const id = made.setIntervalFn(tick, 40)
    made.setIntervalFn(other, 40)
    worker.onerror?.()
    vi.advanceTimersByTime(40)
    made.clearIntervalFn(id)
    vi.advanceTimersByTime(80)
    expect([tick.mock.calls.length, other.mock.calls.length]).toEqual([1, 3])
  })

  it('leaves no timer on the page when it is done with', () => {
    const { clock: made, worker } = clock()
    const tick = vi.fn()
    made.setIntervalFn(tick, 40)
    worker.onerror?.()
    made.dispose()
    expect(vi.getTimerCount()).toBe(0)
    expect(worker.terminated).toBe(true)
    vi.advanceTimersByTime(200)
    expect(tick).not.toHaveBeenCalled()
  })
})
