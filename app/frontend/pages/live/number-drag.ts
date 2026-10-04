/**
 * Every number field is dragged, as a number box in Ableton Live is: press
 * on it and move up to raise the value, down to lower it. A press that does
 * not move puts the caret in the field with its number selected, so typing
 * replaces it; while a field is being typed in, a drag selects text as in
 * any field.
 *
 * One listener on the page does it for every `<input type="number">`, so a
 * field added later is dragged without knowing of this. The field hears of
 * a dragged value as it hears of a typed one (an `input` event), so its own
 * range, rounding and undo are what they are for the keyboard.
 *
 * The moves of a pointer come faster than the screen draws. They are added up
 * as they come, outside React, and the value is handed to the field once a
 * frame, so the number under the hand never runs behind it and a slow page
 * never queues moves up.
 *
 * A field tunes it with `data-drag-step` (what one step adds; the `step`
 * attribute, which the arrow keys use, where it is left out),
 * `data-drag-px` (pixels of travel for a step) and `data-drag-decimals` (how
 * many decimals the dragged value is written with, for a step that is no
 * round number: a bar's worth of seconds; as many as the step has where it
 * is left out). A field that is not a number input asks for it with
 * `data-number-drag` and `min`, `max`.
 *
 * A field that was dragged was never entered, so when the drag ends it is
 * told it was left (`focusout`, which React hears as a blur). A field that
 * keeps what is typed until it is left, as Length does, so shows the number
 * moving and takes it where the hand lets go.
 */

/** How far a press may move and still be a press, not a drag. */
export const NUMBER_DRAG_SLOP_PX = 3
/** With Shift held a move counts for this much of itself: five times the travel for a step. */
export const NUMBER_DRAG_FINE = 0.2
/** The travel a drag over the whole range asks for, where the steps allow it. */
const RANGE_TRAVEL_PX = 200
const MIN_PX_PER_STEP = 2
const MAX_PX_PER_STEP = 8
/** For a field with no range to work a travel out from. */
const OPEN_PX_PER_STEP = 4

/** The line a dragged number adds to what the info view says of it. */
export const NUMBER_DRAG_INFO =
  'Drag it up or down to change it: Shift makes the drag finer, and Esc puts the number back. A click types a value.'

export interface NumberRange {
  min: number
  max: number
  /** What one step of a drag adds. */
  step: number
  /** Pixels of travel for one step; worked out from the range where it is left out. */
  px?: number
  /** How many decimals a dragged value is written with; as many as the step has where it is left out. */
  decimals?: number
}

/** Pixels of travel for one step: the whole range in about 200 px, and never so fast or so slow that a step is hard to land on. */
export function pxPerStep({ min, max, step, px }: NumberRange): number {
  if (px !== undefined && px > 0) return px
  const steps = (max - min) / step
  if (!Number.isFinite(steps) || steps <= 0) return OPEN_PX_PER_STEP
  return Math.min(MAX_PX_PER_STEP, Math.max(MIN_PX_PER_STEP, RANGE_TRAVEL_PX / steps))
}

/** How many decimals a step has, so a value made of steps is not 0.30000000000000004. */
function decimals(step: number): number {
  const text = String(step)
  const point = text.indexOf('.')
  return point < 0 ? 0 : text.length - point - 1
}

/** `value` on the field's own steps, counted from its least value (from 0 where it has none). */
function onStep(value: number, { min, step }: NumberRange): number {
  const base = Number.isFinite(min) ? min : 0
  return base + Math.round((value - base) / step) * step
}

/**
 * The value a drag of `travelPx` (up is more) from `start` comes to: on a step
 * and in range. An end of the range that lies between two steps (a fade's
 * room, say) is itself where the drag stops.
 */
export function dragValue(start: number, travelPx: number, range: NumberRange): number {
  const steps = Math.round(travelPx / pxPerStep(range))
  const value = onStep(start, range) + steps * range.step
  // With decimals asked for, an end is written with them like any other value.
  if (range.decimals !== undefined) return written(Math.min(range.max, Math.max(range.min, value)), range)
  return Math.min(range.max, Math.max(range.min, written(value, range)))
}

/** `value` as the field is told it: with the decimals asked for, or the step's own. */
function written(value: number, range: NumberRange): number {
  return Number(value.toFixed(range.decimals ?? decimals(range.step)))
}

/** Whether a dragged value is an end of the range, as either end is written. */
function atEnd(value: number, range: NumberRange): boolean {
  if (range.decimals === undefined) return value === range.min || value === range.max
  return value === written(range.min, range) || value === written(range.max, range)
}

/** The travel that stands for `value`, so a drag held at an end of the range answers at once when it turns back. */
export function travelFor(start: number, value: number, range: NumberRange): number {
  return ((value - onStep(start, range)) / range.step) * pxPerStep(range)
}

/** What undo is told of a drag: everything between the two is one step. */
export interface NumberDragGestures {
  begin: () => void
  end: () => void
}

const FIELDS = 'input[type="number"], input[data-number-drag]'

function attribute(field: HTMLInputElement, name: string, otherwise: number): number {
  const text = field.getAttribute(name)
  if (text === null || text.trim() === '') return otherwise
  const value = Number(text)
  return Number.isFinite(value) ? value : otherwise
}

function rangeOf(field: HTMLInputElement): NumberRange {
  const step = attribute(field, 'data-drag-step', attribute(field, 'step', 1))
  const px = attribute(field, 'data-drag-px', 0)
  const places = attribute(field, 'data-drag-decimals', -1)
  return {
    min: attribute(field, 'min', -Infinity),
    max: attribute(field, 'max', Infinity),
    step: step > 0 ? step : 1,
    px: px > 0 ? px : undefined,
    decimals: Number.isInteger(places) && places >= 0 ? Math.min(20, places) : undefined,
  }
}

const setValue = typeof HTMLInputElement === 'undefined' ? undefined : Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value')?.set

/** Tells the field its new value the way typing would, so its own handler takes it. */
function hand(field: HTMLInputElement, value: number): void {
  setValue?.call(field, String(value))
  field.dispatchEvent(new Event('input', { bubbles: true }))
}

interface Drag {
  field: HTMLInputElement
  pointerId: number
  startY: number
  lastY: number
  /** Travel so far, in pixels, fine moves counted for less. */
  travel: number
  start: number
  /** The value last worked out, and the one the field was last told. */
  last: number
  told: number
  dragging: boolean
  frame: number | null
}

/**
 * Makes every number field under `root` a dragged one, until the function it
 * returns is called. `gestures` hears where a drag begins and ends.
 */
export function installNumberDrag(root: Document | HTMLElement, gestures?: NumberDragGestures): () => void {
  const view = (root instanceof Document ? root : root.ownerDocument).defaultView ?? window
  const page = root instanceof Document ? root : root.ownerDocument
  const later: (run: () => void) => number =
    typeof view.requestAnimationFrame === 'function'
      ? (run) => view.requestAnimationFrame(run)
      : (run) => view.setTimeout(run, 0)
  const never: (id: number) => void =
    typeof view.cancelAnimationFrame === 'function' ? (id) => view.cancelAnimationFrame(id) : (id) => view.clearTimeout(id)

  let drag: Drag | null = null

  function fieldOf(target: EventTarget | null): HTMLInputElement | null {
    if (!(target instanceof view.HTMLInputElement) || !target.matches(FIELDS)) return null
    if (target.disabled || target.readOnly) return null
    return target
  }

  function tell(state: Drag) {
    state.frame = null
    if (state.told === state.last) return
    state.told = state.last
    hand(state.field, state.last)
  }

  function finish(put?: number) {
    const state = drag
    drag = null
    if (!state) return
    const { field } = state
    field.removeEventListener('pointermove', onMove)
    page.removeEventListener('pointerup', onUp, true)
    page.removeEventListener('pointercancel', onCancel, true)
    page.removeEventListener('lostpointercapture', onLost, true)
    view.removeEventListener('keydown', onKey, true)
    if (state.frame !== null) never(state.frame)
    if (put !== undefined) state.last = put
    if (state.dragging) {
      tell(state)
      delete field.dataset.dragging
      page.documentElement.classList.remove('al-number-dragging')
      // It was never entered, so it is told it was left: what it kept as typed text is let go or taken.
      if (page.activeElement !== field) field.dispatchEvent(new FocusEvent('focusout', { bubbles: true }))
      gestures?.end()
    }
    try {
      field.releasePointerCapture(state.pointerId)
    } catch {
      // It was let go already.
    }
  }

  function onMove(event: PointerEvent) {
    const state = drag
    if (!state || state.pointerId !== event.pointerId) return
    if (!state.dragging) {
      if (Math.abs(event.clientY - state.startY) < NUMBER_DRAG_SLOP_PX) return
      state.dragging = true
      // From here, so the number does not jump by the slop.
      state.lastY = event.clientY
      state.field.dataset.dragging = ''
      page.documentElement.classList.add('al-number-dragging')
      view.addEventListener('keydown', onKey, true)
      gestures?.begin()
    }
    // Read as it stands: a fade's room, say, changes with the stroke.
    const range = rangeOf(state.field)
    state.travel += (state.lastY - event.clientY) * (event.shiftKey ? NUMBER_DRAG_FINE : 1)
    state.lastY = event.clientY
    const next = dragValue(state.start, state.travel, range)
    if (atEnd(next, range)) state.travel = travelFor(state.start, next, range)
    if (next === state.last) return
    state.last = next
    if (state.frame === null) state.frame = later(() => drag === state && tell(state))
  }

  function onUp(event: PointerEvent) {
    const state = drag
    if (!state || state.pointerId !== event.pointerId) return
    const { field, dragging } = state
    finish()
    if (dragging) return
    // A press that did not move: the field is typed in, and what is typed replaces its number.
    field.focus()
    field.select()
  }

  function onCancel(event: PointerEvent) {
    if (drag?.pointerId === event.pointerId) finish()
  }

  function onLost(event: PointerEvent) {
    // Without the pointer its moves would never be heard, and the next press would find this one open.
    // For a field that has left the page the browser says so to the page itself.
    if (drag?.pointerId !== event.pointerId) return
    if (event.target === drag.field || !drag.field.isConnected) finish()
  }

  function onKey(event: KeyboardEvent) {
    if (event.key !== 'Escape' || !drag?.dragging) return
    // Esc is the drag's alone: it puts the number back and leaves no mode.
    event.preventDefault()
    event.stopImmediatePropagation()
    finish(drag.start)
  }

  function onDown(event: Event) {
    const press = event as PointerEvent
    const field = fieldOf(press.target)
    if (!field) return
    // A press whose lift was never heard is over now.
    finish()
    if (press.pointerType === 'mouse' && press.button !== 0) return
    // Being typed in: a press places the caret and a drag selects, as in any field.
    if (page.activeElement === field) return
    const start = Number(field.value)
    if (field.value.trim() === '' || !Number.isFinite(start)) return
    drag = {
      field,
      pointerId: press.pointerId,
      startY: press.clientY,
      lastY: press.clientY,
      travel: 0,
      start,
      last: start,
      told: start,
      dragging: false,
      frame: null,
    }
    field.addEventListener('pointermove', onMove)
    // On the page, not the field: a field taken off the page under the hand (its stroke deleted, say) hears no
    // more of the pointer, and the browser tells the page that it is no longer held and where it lifts.
    page.addEventListener('pointerup', onUp, true)
    page.addEventListener('pointercancel', onCancel, true)
    page.addEventListener('lostpointercapture', onLost, true)
    try {
      field.setPointerCapture(press.pointerId)
    } catch {
      // No such pointer to hold (a press made by a script): the moves over the field are enough.
    }
  }

  function onMouseDown(event: Event) {
    const press = event as MouseEvent
    const field = fieldOf(press.target)
    // The pointer decides what a press is: no caret and no selection until it is known to be a click.
    if (field && press.button === 0 && page.activeElement !== field) press.preventDefault()
  }

  root.addEventListener('pointerdown', onDown)
  root.addEventListener('mousedown', onMouseDown)
  return () => {
    finish()
    root.removeEventListener('pointerdown', onDown)
    root.removeEventListener('mousedown', onMouseDown)
  }
}
