// One key, pressed once or twice. Once, it is full screen and back. Twice
// quickly, it is focus mode and back: the field alone, with the hand under
// it (`focus-hand.ts`). The two are told apart here, with nothing of the page
// in it, so the rule can be tested as it is written.
//
// A press that enters full screen does so at once. A press that would leave
// it waits to see whether a second one follows: a double press out of full
// screen would otherwise leave it and come straight back.

/** How long after one press a second one still makes a double press. */
export const DOUBLE_PRESS_MS = 350

/** What the key acts on: the page's full screen and its focus mode, and a clock. */
export interface FocusKeysHost {
  now(): number
  /** The page can ask for the whole screen. Inside another page's frame, and on a phone's browser, it cannot. */
  canFullScreen(): boolean
  fullScreen(): boolean
  focus(): boolean
  setFullScreen(on: boolean): void
  setFocus(on: boolean): void
  /** Runs `run` after `ms`; what it returns calls it off. */
  later(run: () => void, ms: number): () => void
}

export interface FocusKeys {
  /** The key went down (a held key repeating is not a press). */
  press(): void
  /**
   * Focus mode was left some other way (its own cell, Esc, an agent): the
   * screen goes back to what it was before the double press that entered it.
   */
  leave(): void
  /** Lets go of a press still waiting for its second: the page is going away. */
  cancel(): void
}

interface Pending {
  at: number
  /** Whether the page was full screen before this press. */
  wasFullScreen: boolean
  callOff: (() => void) | null
}

export function createFocusKeys(host: FocusKeysHost): FocusKeys {
  let pending: Pending | null = null
  // What the screen was before the double press that entered focus mode: leaving puts it back.
  let before: boolean | null = null

  function settle() {
    pending?.callOff?.()
    pending = null
  }

  /** Asks for the screen only where it is not that already: the first press of a double press has asked. */
  function screenTo(on: boolean) {
    if (host.fullScreen() !== on) host.setFullScreen(on)
  }

  function toggleFocus(wasFullScreen: boolean) {
    if (host.focus()) {
      host.setFocus(false)
      screenTo(before ?? wasFullScreen)
      before = null
      return
    }
    before = wasFullScreen
    host.setFocus(true)
    screenTo(true)
  }

  return {
    press() {
      const now = host.now()
      const second = pending !== null && now - pending.at <= DOUBLE_PRESS_MS

      // With no full screen to be had, one press is the whole of it: focus mode, and out again.
      if (!host.canFullScreen()) {
        if (second) {
          // The second of a double press: the first has done it.
          settle()
          return
        }
        settle()
        pending = { at: now, wasFullScreen: false, callOff: null }
        before = null
        host.setFocus(!host.focus())
        return
      }

      if (second && pending) {
        const { wasFullScreen } = pending
        settle()
        toggleFocus(wasFullScreen)
        return
      }

      settle()
      const wasFullScreen = host.fullScreen()
      const press: Pending = { at: now, wasFullScreen, callOff: null }
      pending = press
      if (!wasFullScreen && !host.focus()) {
        host.setFullScreen(true)
        return
      }
      // Out of full screen, or into it from focus mode in a window: only once no second press has come.
      press.callOff = host.later(() => {
        if (pending !== press) return
        pending = null
        host.setFullScreen(!wasFullScreen)
      }, DOUBLE_PRESS_MS)
    },
    leave() {
      settle()
      if (before === false && host.fullScreen()) host.setFullScreen(false)
      before = null
    },
    cancel: settle,
  }
}
