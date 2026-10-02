// Guessing what will be asked for next, so it is ready when it is.
//
// Anything on the page that takes a moment to prepare says so with an
// attribute, `data-warm="<kind>:<key>"`: a sample row, a preset row, an
// effect in a picker. This module watches where the pointer is and where it
// is heading, which way the arrow keys are walking, and what is on screen,
// and tells whoever prepares that kind of thing (see use-warm-intent.ts):
//
//   near   the pointer is on it, heading for it, or next to it in a list
//          that is being gone through; an arrow key is walking towards it
//   idle   it is on screen
//
// Nothing here loads anything: it only says what to get ready and how soon.
// A guess that is wrong costs a render nobody hears, kept for next time.

/** How soon something guessed at is wanted: about to be, or just in view. */
export type WarmUrgency = 'near' | 'idle'

export const WARM_ATTRIBUTE = 'data-warm'
/** On the element that holds a list's rows: its rows are each other's neighbours. */
export const WARM_LIST_ATTRIBUTE = 'data-warm-list'

/** What goes in a row's `data-warm`. */
export function warmTarget(kind: string, key: string | number): string {
  return `${kind}:${key}`
}

export interface WarmTarget {
  kind: string
  key: string
}

export function parseWarmTarget(value: string | null | undefined): WarmTarget | null {
  if (!value) return null
  const at = value.indexOf(':')
  if (at <= 0 || at === value.length - 1) return null
  return { kind: value.slice(0, at), key: value.slice(at + 1) }
}

export interface Point {
  x: number
  y: number
}

/** Where the pointer was and when, in milliseconds. */
export interface PointerSample extends Point {
  t: number
}

/** Pixels per millisecond. */
export type Velocity = Point

/** How much of the newest movement the running speed takes on: enough to follow a turn within a few frames. */
const VELOCITY_BLEND = 0.5
/** A gap this long between two moves is a pause: the pointer starts again from still. */
const PAUSE_MS = 120

/** The pointer's running speed after one more move. */
export function nextVelocity(previous: Velocity, from: PointerSample, to: PointerSample): Velocity {
  const dt = to.t - from.t
  if (dt <= 0) return previous
  if (dt > PAUSE_MS) return { x: 0, y: 0 }
  const now = { x: (to.x - from.x) / dt, y: (to.y - from.y) / dt }
  return {
    x: previous.x + (now.x - previous.x) * VELOCITY_BLEND,
    y: previous.y + (now.y - previous.y) * VELOCITY_BLEND,
  }
}

export function speedOf(velocity: Velocity): number {
  return Math.hypot(velocity.x, velocity.y)
}

/** How far ahead the pointer is looked for, in milliseconds: about how long a hand takes to stop and press. */
export const LOOK_AHEAD_MS = [70, 140, 220] as const
/** No guess reaches further than this many pixels: a flick across the screen is not aimed at a row. */
export const LOOK_AHEAD_MAX_PX = 360
/** Below this speed, in pixels per millisecond, the pointer is going through a list, not crossing it. */
export const REVIEW_SPEED = 0.35
/** How many rows beside the one under the pointer are readied while a list is gone through. */
export const REVIEW_NEIGHBOURS = 2
/** How many rows ahead an arrow key readies. */
export const KEY_NEIGHBOURS = 3

/** Where the pointer will be if it keeps going as it is, at each look-ahead time. */
export function pointsAhead(
  at: Point,
  velocity: Velocity,
  horizonsMs: readonly number[] = LOOK_AHEAD_MS,
  maxPx: number = LOOK_AHEAD_MAX_PX,
): Point[] {
  const speed = speedOf(velocity)
  if (speed === 0) return []
  return horizonsMs.map((ms) => {
    const reach = Math.min(speed * ms, maxPx)
    return { x: at.x + (velocity.x / speed) * reach, y: at.y + (velocity.y / speed) * reach }
  })
}

/**
 * The rows next to row `index` of `count`, nearest first: `ahead` of them in
 * the direction of travel (1 down the list, -1 up) and `behind` the other way.
 * With no direction, the same number on both sides.
 */
export function neighbourIndexes(
  index: number,
  count: number,
  direction: 1 | -1 | 0,
  ahead: number,
  behind = 0,
): number[] {
  const found: number[] = []
  const push = (at: number) => {
    if (at >= 0 && at < count && at !== index && !found.includes(at)) found.push(at)
  }
  if (direction === 0) {
    for (let step = 1; step <= ahead; step += 1) {
      push(index + step)
      push(index - step)
    }
    return found
  }
  for (let step = 1; step <= ahead; step += 1) push(index + step * direction)
  for (let step = 1; step <= behind; step += 1) push(index - step * direction)
  return found
}

export type WarmHandler = (key: string, urgency: WarmUrgency) => void

/** The parts of the page the watcher reads; a test hands it its own. */
export interface WarmIntentEnvironment {
  document: Document
  now: () => number
  /** Runs once before the next paint. */
  frame: (run: () => void) => void
  /** Runs when the page has a moment to spare. */
  spare: (run: () => void) => void
  setInterval: (run: () => void, ms: number) => unknown
  clearInterval: (handle: unknown) => void
}

export function browserWarmEnvironment(): WarmIntentEnvironment {
  const spare =
    typeof requestIdleCallback === 'function'
      ? (run: () => void) => void requestIdleCallback(run, { timeout: 1000 })
      : (run: () => void) => void setTimeout(run, 50)
  return {
    document,
    now: () => performance.now(),
    frame: (run) => void requestAnimationFrame(run),
    spare,
    setInterval: (run, ms) => setInterval(run, ms),
    clearInterval: (handle) => clearInterval(handle as ReturnType<typeof setInterval>),
  }
}

/** How often what is on screen is looked over, in milliseconds. */
export const SCAN_MS = 1200
/** How many rows on screen one look takes up. */
export const SCAN_LIMIT = 80
/** A thing is not said again as `near` within this long: its preparation is under way or done. */
const REPEAT_MS = 1500

/**
 * Watches the page and says what to get ready. One for the page: `handlers`
 * is asked each time, so whoever prepares a kind can change without the
 * watcher being started again.
 */
export class WarmIntent {
  private readonly env: WarmIntentEnvironment
  private readonly handlers: () => Readonly<Record<string, WarmHandler | undefined>>
  private last: PointerSample | null = null
  private velocity: Velocity = { x: 0, y: 0 }
  private framed = false
  private scanTimer: unknown = null
  private readonly saidNear = new Map<string, number>()
  private readonly saidIdle = new Set<string>()
  private stopListening: (() => void) | null = null

  constructor(
    handlers: () => Readonly<Record<string, WarmHandler | undefined>>,
    env: WarmIntentEnvironment = browserWarmEnvironment(),
  ) {
    this.handlers = handlers
    this.env = env
  }

  start(): void {
    if (this.stopListening) return
    const { document } = this.env
    const onMove = (event: PointerEvent) => this.moved(event)
    const onDown = (event: PointerEvent) => this.say(this.targetOf(event.target), 'near')
    const onKey = (event: KeyboardEvent) => this.keyed(event)
    const onFocus = (event: FocusEvent) => this.say(this.targetOf(event.target), 'near')
    const passive = { capture: true, passive: true } as const
    document.addEventListener('pointermove', onMove, passive)
    document.addEventListener('pointerdown', onDown, passive)
    document.addEventListener('keydown', onKey, passive)
    document.addEventListener('focusin', onFocus, passive)
    this.scanTimer = this.env.setInterval(() => this.env.spare(() => this.scan()), SCAN_MS)
    this.stopListening = () => {
      document.removeEventListener('pointermove', onMove, { capture: true })
      document.removeEventListener('pointerdown', onDown, { capture: true })
      document.removeEventListener('keydown', onKey, { capture: true })
      document.removeEventListener('focusin', onFocus, { capture: true })
    }
  }

  stop(): void {
    this.stopListening?.()
    this.stopListening = null
    if (this.scanTimer !== null) this.env.clearInterval(this.scanTimer)
    this.scanTimer = null
  }

  /** What is on screen may be worth saying again: a kind has somebody to prepare it now, or its sounds changed. */
  forget(): void {
    this.saidNear.clear()
    this.saidIdle.clear()
  }

  /** Looks over what is on screen now and says it, as background work. */
  scan(): void {
    const { document } = this.env
    const view = document.defaultView
    const height = view?.innerHeight ?? 0
    const width = view?.innerWidth ?? 0
    let said = 0
    for (const element of document.querySelectorAll<HTMLElement>(`[${WARM_ATTRIBUTE}]`)) {
      if (said >= SCAN_LIMIT) break
      const value = element.getAttribute(WARM_ATTRIBUTE)
      if (!value || this.saidIdle.has(value)) continue
      if (!onScreen(element, width, height)) continue
      this.saidIdle.add(value)
      this.tell(value, 'idle')
      said += 1
    }
  }

  private moved(event: PointerEvent): void {
    // A finger has no path to follow: its press is the first the page hears of it.
    if (event.pointerType === 'touch') return
    const sample = { x: event.clientX, y: event.clientY, t: this.env.now() }
    if (this.last) this.velocity = nextVelocity(this.velocity, this.last, sample)
    this.last = sample
    // A button is down: the pointer is painting or dragging, not on its way to a row.
    if (event.buttons !== 0) return
    if (this.framed) return
    this.framed = true
    this.env.frame(() => {
      this.framed = false
      this.look()
    })
  }

  /**
   * Once a frame while the pointer moves: what is beside it, what it is
   * heading for, and what is under it. What is said last is prepared first,
   * so the likeliest comes last: the row under a pointer that goes through a
   * list slowly, the row just ahead of one that crosses it.
   */
  private look(): void {
    const at = this.last
    if (!at) return
    const { document } = this.env
    if (typeof document.elementFromPoint !== 'function') return
    const under = this.targetOf(document.elementFromPoint(at.x, at.y))
    const ahead = pointsAhead(at, this.velocity)
      .map((point) => this.targetOf(document.elementFromPoint(point.x, point.y)))
      .reverse()
    if (speedOf(this.velocity) >= REVIEW_SPEED) {
      this.say(under, 'near')
      for (const element of ahead) this.say(element, 'near')
      return
    }
    if (under) {
      const direction = Math.abs(this.velocity.y) < 0.02 ? 0 : this.velocity.y > 0 ? 1 : -1
      this.sayNeighbours(under, direction, REVIEW_NEIGHBOURS, 0)
    }
    for (const element of ahead) this.say(element, 'near')
    this.say(under, 'near')
  }

  private keyed(event: KeyboardEvent): void {
    const down = event.key === 'ArrowDown' || event.key === 'ArrowRight'
    const up = event.key === 'ArrowUp' || event.key === 'ArrowLeft'
    if (!down && !up) return
    const origin = event.target instanceof Element ? event.target : null
    if (!origin) return
    // After the list has moved to its next row: that row is where the walk is now.
    this.env.frame(() => {
      const list = origin.closest(`[${WARM_LIST_ATTRIBUTE}]`) ?? origin
      // The row the keys are on, which a list that also marks what is loaded (`aria-current` there) marks as the picked one.
      const current =
        list.querySelector<HTMLElement>(`[${WARM_ATTRIBUTE}][data-picked]`) ??
        list.querySelector<HTMLElement>(
          `[${WARM_ATTRIBUTE}][aria-current="true"], [${WARM_ATTRIBUTE}][aria-selected="true"]`,
        )
      if (!current) return
      this.sayNeighbours(current, down ? 1 : -1, KEY_NEIGHBOURS, 1)
      this.say(current, 'near')
    })
  }

  private sayNeighbours(element: HTMLElement, direction: 1 | -1 | 0, ahead: number, behind: number): void {
    const list = element.closest(`[${WARM_LIST_ATTRIBUTE}]`) ?? element.parentElement
    if (!list) return
    const rows = [...list.querySelectorAll<HTMLElement>(`[${WARM_ATTRIBUTE}]`)]
    const index = rows.indexOf(element)
    if (index < 0) return
    // Furthest first: the nearer a row, the likelier it is next.
    const indexes = neighbourIndexes(index, rows.length, direction, ahead, behind)
    for (const at of indexes.reverse()) this.say(rows[at], 'near')
  }

  private targetOf(node: EventTarget | null): HTMLElement | null {
    if (!(node instanceof Element)) return null
    return node.closest<HTMLElement>(`[${WARM_ATTRIBUTE}]`)
  }

  private say(element: HTMLElement | null, urgency: WarmUrgency): void {
    const value = element?.getAttribute(WARM_ATTRIBUTE)
    if (!value) return
    const now = this.env.now()
    const before = this.saidNear.get(value)
    if (before !== undefined && now - before < REPEAT_MS) return
    this.saidNear.set(value, now)
    this.tell(value, urgency)
  }

  private tell(value: string, urgency: WarmUrgency): void {
    const target = parseWarmTarget(value)
    if (!target) return
    this.handlers()[target.kind]?.(target.key, urgency)
  }
}

/** True when some of the element can be seen: inside the window, and not scrolled out of the list that holds it. */
function onScreen(element: HTMLElement, width: number, height: number): boolean {
  const rect = element.getBoundingClientRect()
  if (rect.width === 0 && rect.height === 0) return false
  if (rect.bottom <= 0 || rect.right <= 0 || rect.top >= height || rect.left >= width) return false
  const holder = element.closest<HTMLElement>(`[${WARM_LIST_ATTRIBUTE}]`)
  if (!holder) return true
  const within = holder.getBoundingClientRect()
  return rect.bottom > within.top && rect.top < within.bottom
}
