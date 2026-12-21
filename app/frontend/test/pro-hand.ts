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

/** The slider of the control, in a page that can capture a pointer: jsdom has none of the three. */
function pressable(element: HTMLElement): HTMLElement {
  for (const name of ['setPointerCapture', 'releasePointerCapture', 'hasPointerCapture']) {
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

const pointer = (x: number, y: number) => ({ pointerId: 1, pointerType: 'mouse', isPrimary: true, button: 0, buttons: 1, clientX: x, clientY: y })

/**
 * A pointer goes down on the control and is moved by so much. It is held until
 * a test lets go of it: `fireEvent.pointerUp(window, …)`, or `pointerCancel`
 * where the browser takes the press away. jsdom lays nothing out, so how far a
 * value goes for a move is not to be read here, but which way it goes is.
 */
export function pulls(element: HTMLElement, by: { x?: number; y?: number }): void {
  const part = pressable(element)
  const { x, y } = freshSpot()
  fireEvent.pointerDown(part, pointer(x, y))
  fireEvent.pointerMove(window, pointer(x + (by.x ?? 0) / 2, y + (by.y ?? 0) / 2))
  fireEvent.pointerMove(window, pointer(x + (by.x ?? 0), y + (by.y ?? 0)))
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
