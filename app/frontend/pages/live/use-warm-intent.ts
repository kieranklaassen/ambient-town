import { useEffect, useRef, useState } from 'react'

import { WarmIntent, type WarmHandler } from './warm-intent'

/**
 * Watches the pointer, the arrow keys and what is on screen for the life of
 * the page, and tells `handlers` what to get ready (see warm-intent.ts): one
 * handler per kind of thing a row can name in its `data-warm`. `generation`
 * changes when what the handlers can prepare has changed (audio started, a
 * folder was opened): what is on screen is then said again.
 */
export function useWarmIntent(
  handlers: Readonly<Record<string, WarmHandler | undefined>>,
  generation: unknown,
): void {
  const handlersRef = useRef(handlers)
  handlersRef.current = handlers
  const [intent] = useState(() => new WarmIntent(() => handlersRef.current))

  useEffect(() => {
    intent.start()
    return () => intent.stop()
  }, [intent])

  useEffect(() => {
    intent.forget()
  }, [intent, generation])
}
