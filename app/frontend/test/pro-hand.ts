// A hand on the elements of Pro UI, for component tests. What a test finds by
// its test id is the element; what has the keyboard, and says what the control
// is to a screen reader, is a part inside it, where the queries of a test do
// not look.

import { act } from '@testing-library/react'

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
