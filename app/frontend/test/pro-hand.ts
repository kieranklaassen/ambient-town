// A hand on the elements of Pro UI, for component tests. What a test finds by
// its test id is the element; what has the keyboard, and says what the control
// is to a screen reader, is a part inside it, where the queries of a test do
// not look.

import { act, fireEvent } from '@testing-library/react'

/** What the library's controls of a number answer to in script. */
interface NumberHost extends HTMLElement {
  value: number
  /** Changes it as a hand does: a grab, the value, and once that it is done. */
  change(value: number): void
  reset(): void
  /** A press on it that moves nothing, and its end. */
  begin(): void
  commit(): void
}

export function numberHost(element: HTMLElement): NumberHost {
  if (!('change' in element)) throw new Error(`${element.tagName.toLowerCase()} is no control of a number`)
  return element as NumberHost
}

/** The part of it that is the slider: it has the value in numbers and in words, and takes the keys. */
export function sliderPart(element: HTMLElement): HTMLElement {
  const part = element.shadowRoot?.querySelector<HTMLElement>('[role="slider"]')
  if (!part) throw new Error(`${element.tagName.toLowerCase()} has drawn no slider yet`)
  return part
}

/** A hand leaves the control at `value`, in one gesture. */
export async function handSets(element: HTMLElement, value: number): Promise<void> {
  await act(async () => numberHost(element).change(value))
}

/** The elements draw a moment after they are given something new. */
export async function drawn(): Promise<void> {
  await act(async () => new Promise((resolve) => setTimeout(resolve, 20)))
}

/**
 * The slider of the control, in a page that can capture a pointer, and show the value over a finger that
 * hides it: jsdom has none of these.
 */
function pressable(element: HTMLElement): HTMLElement {
  for (const name of ['setPointerCapture', 'releasePointerCapture', 'hasPointerCapture', 'showPopover', 'hidePopover']) {
    if (!(name in element)) Object.assign(HTMLElement.prototype, { [name]: () => false })
  }
  return sliderPart(element)
}

/**
 * A place no press of a test was near: for half a second after a double click a press at the same place
 * is taken for a third one, whatever control is under it.
 */
let spots = 0
const freshSpot = () => {
  spots += 1
  return { x: 100 + (spots % 40) * 50, y: 300 }
}

const pointer = (x: number, y: number, pointerType = 'mouse') => ({ pointerId: 1, pointerType, isPrimary: true, button: 0, buttons: 1, clientX: x, clientY: y })

/**
 * A pointer goes down on the control and is moved by so much. It is held until
 * a test lets go of it: `fireEvent.pointerUp(window, …)`, or `pointerCancel`
 * where the browser takes the press away. jsdom lays nothing out, so how far a
 * value goes for a move is not to be read here, but which way it goes is.
 */
export function pulls(element: HTMLElement, by: { x?: number; y?: number }, how?: 'mouse' | 'touch'): void {
  const part = pressable(element)
  const { x, y } = freshSpot()
  fireEvent.pointerDown(part, pointer(x, y, how))
  fireEvent.pointerMove(window, pointer(x + (by.x ?? 0) / 2, y + (by.y ?? 0) / 2, how))
  fireEvent.pointerMove(window, pointer(x + (by.x ?? 0), y + (by.y ?? 0), how))
}

/**
 * A click of a mouse on the control, with all a browser makes of one: the press gives it the keyboard, and
 * its coming up is heard on the control itself. On the line of a slider the value goes there; jsdom lays
 * nothing out, so that is its far end. `at` is where, for a second click at the place of the first.
 */
export function clicks(element: HTMLElement, at = freshSpot()): { x: number; y: number } {
  const part = pressable(element)
  fireEvent.pointerDown(part, pointer(at.x, at.y))
  act(() => part.focus())
  fireEvent.pointerUp(part, pointer(at.x, at.y))
  fireEvent.click(part, { detail: 1 })
  return at
}

/** Real time goes by, for what the library or the page waits with. */
export async function waits(ms: number): Promise<void> {
  await act(async () => new Promise((resolve) => setTimeout(resolve, ms)))
}

/** A double click on the control, which puts it back to its usual value. */
export async function doubleClicks(element: HTMLElement): Promise<void> {
  const part = pressable(element)
  const { x, y } = freshSpot()
  for (let press = 0; press < 2; press++) {
    fireEvent.pointerDown(part, pointer(x, y))
    fireEvent.pointerUp(window, pointer(x, y))
  }
  await drawn()
}

/** A figure typed for the control, as one is with the keyboard: Enter on its slider opens the number beside it, and Enter again leaves it there. */
export async function types(element: HTMLElement, text: string): Promise<void> {
  fireEvent.keyDown(sliderPart(element), { key: 'Enter' })
  const field = element.shadowRoot?.querySelector<HTMLInputElement>('.typed input')
  if (!field) throw new Error(`${element.tagName.toLowerCase()} has opened no number to type in`)
  fireEvent.input(field, { target: { value: text } })
  fireEvent.keyDown(field, { key: 'Enter' })
  await drawn()
}
