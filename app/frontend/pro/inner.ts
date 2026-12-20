// What stands inside an element of Pro UI.
//
// From outside a press or a key anywhere in one of the library's elements is
// seen on the element itself (`event.target`, `document.activeElement`), and
// what it is (a slider, a box that is typed in) is said by the part inside
// that has the keyboard. The page's questions about "the control in hand" ask
// that part.

/** The tags of the library's elements that the page draws. A page that draws another one adds it here. */
export const PRO_TAGS = ['pro-slider', 'pro-knob', 'pro-fader'] as const

/** The same as a selector, for a list of what counts as a control. */
export const PRO_CONTROLS = PRO_TAGS.join(', ')

/** The part that has the keyboard, where `target` is an element with parts of its own; else `target` as it is. */
export function inHand(target: EventTarget | null): EventTarget | null {
  let found = target
  while (typeof Element !== 'undefined' && found instanceof Element && found.shadowRoot?.activeElement) {
    found = found.shadowRoot.activeElement
  }
  return found
}

/** The library's element `part` stands in, or null where it stands in the page itself. */
export function proHost(part: Element): HTMLElement | null {
  const root = part.getRootNode()
  return typeof ShadowRoot !== 'undefined' && root instanceof ShadowRoot && root.host instanceof HTMLElement ? root.host : null
}
