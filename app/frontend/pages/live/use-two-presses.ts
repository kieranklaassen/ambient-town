import { useCallback, useEffect, useState } from 'react'

/** How long a first press waits for its second. */
export const ARMED_MS = 3000

/** What the info view adds to a control that asks twice. */
export const TWO_PRESSES_INFO = 'On a touch screen it asks for a second press, so a finger that lands beside the star takes nothing away.'

/**
 * Whether a press that cannot be undone has to be made twice here. A pointer
 * reaches a row's × only by hovering over the row first; a finger just lands
 * on it, so on a screen with nothing to hover with the first press only arms.
 */
export function needsSecondPress(win: Pick<Window, 'matchMedia'> | null = typeof window === 'undefined' ? null : window): boolean {
  return win?.matchMedia?.('(hover: none)').matches ?? false
}

export interface TwoPresses {
  /** The key of the control whose first press was made and whose second is waited for. */
  armed: string | null
  /** A press on the control `key`: runs at once with a pointer, on the second press with a finger. */
  press: (key: string, run: () => void) => void
}

/** One list's presses that take something away for good: with a finger, each asks twice. */
export function useTwoPresses(twice: boolean = needsSecondPress()): TwoPresses {
  const [armed, setArmed] = useState<string | null>(null)

  // A first press that is not followed up is forgotten.
  useEffect(() => {
    if (armed === null) return
    const timer = setTimeout(() => setArmed(null), ARMED_MS)
    return () => clearTimeout(timer)
  }, [armed])

  const press = useCallback(
    (key: string, run: () => void) => {
      if (twice && armed !== key) {
        setArmed(key)
        return
      }
      setArmed(null)
      run()
    },
    [twice, armed],
  )

  return { armed, press }
}
