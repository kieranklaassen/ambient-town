// A line that passes: said once, shown for a few seconds, then gone.
//
// A station says these when a press did not do what it was pressed for: the
// main station did not take it, the line was down, a take-back came too
// late. The words are in `station-words.ts`; this only holds the one that is
// showing. A line said while another shows takes its place and its own time.

import { useCallback, useEffect, useRef, useState } from 'react'

/** How long a passing line shows. */
export const PASSING_LINE_MS = 4000

export interface PassingLine {
  /** The line that is showing, or null. */
  line: string | null
  /** Shows a line for `PASSING_LINE_MS`, in place of one that was showing. */
  say: (line: string) => void
}

export function usePassingLine(showMs: number = PASSING_LINE_MS): PassingLine {
  const [line, setLine] = useState<string | null>(null)
  const timer = useRef<ReturnType<typeof setTimeout> | null>(null)

  const say = useCallback(
    (next: string) => {
      if (timer.current !== null) clearTimeout(timer.current)
      setLine(next)
      timer.current = setTimeout(() => {
        timer.current = null
        setLine(null)
      }, showMs)
    },
    [showMs],
  )

  useEffect(
    () => () => {
      if (timer.current !== null) clearTimeout(timer.current)
    },
    [],
  )

  return { line, say }
}
