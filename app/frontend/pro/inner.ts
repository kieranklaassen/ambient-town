// What stands inside an element of Pro UI.
//
// From outside a press or a key anywhere in one of the library's elements is
// seen on the element itself (`event.target`, `document.activeElement`), and
// what it is (a slider, a box that is typed in) is said by the part inside
// that has the keyboard. The page's questions about "the control in hand" ask
// that part.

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

/** The control a pointer let go of last, for as long as that is the last thing done on the page. */
let letGo: { host: HTMLElement; until: AbortController } | null = null

/**
 * A pointer let go of `host`, and the keyboard is the page's again. Delete is still about the control: a hand
 * that has just moved it means that one. So it is remembered until the next press anywhere, or the next key
 * but the two that put it back.
 */
export function wasLetGo(host: HTMLElement): void {
  forgetLetGo()
  const until = new AbortController()
  letGo = { host, until }
  const onTheWayDown = { capture: true, signal: until.signal }
  window.addEventListener('pointerdown', forgetLetGo, onTheWayDown)
  window.addEventListener('keydown', (event) => void (event.key !== 'Delete' && event.key !== 'Backspace' && forgetLetGo()), onTheWayDown)
}

function forgetLetGo(): void {
  letGo?.until.abort()
  letGo = null
}

/** The control a pointer has just let go of, or null when something else was done since, or it has left the page. */
export function lastLetGo(): HTMLElement | null {
  return letGo?.host.isConnected ? letGo.host : null
}
