import { router } from '@inertiajs/react'
import { useEffect, useRef, useState } from 'react'

/**
 * An invite link: an address of the site that ends in the early access code after a #, as
 * `https://ambient.town/#code=the-code`. What follows a # is sent to no server, so the code
 * is in no log of the site's on its way, as it would be in a query. The page reads it here,
 * in the browser, takes it out of the address bar, and gives it for the visitor.
 *
 * The code is written as `encodeURIComponent` writes it: a space as `%20`, and so on. The
 * link is the code: whoever has it is let in, until the code is changed.
 */
const CARRIES = '#code='

/** Where the code is sent, as the pages that ask for it send it (EarlyAccessesController). */
const CODE_PATH = '/early-access'

/** The code the address carried when the page was opened, until a page that asks for one takes it. */
let carried: string | null = null

/** What gives a code to the page that asks for one and is on the screen now, if one is. */
let asking: ((code: string) => void) | null = null

let listening = false

/**
 * The code in what follows an address's #, or null where that carries none. `#code` alone is
 * the landing page's field. Each run of escapes is read by itself, so a % that begins no
 * escape (a link written by hand) stays a % and the escapes around it are still read.
 */
export function codeIn(fragment: string): string | null {
  if (!fragment.startsWith(CARRIES)) return null

  const written = fragment.slice(CARRIES.length)
  if (!written) return null
  return written.replace(/(?:%[0-9a-f]{2})+/gi, (escapes) => {
    try {
      return decodeURIComponent(escapes)
    } catch {
      return escapes
    }
  })
}

/**
 * Reads the code off the address and takes it out of the address bar. An entry calls this
 * before it starts Inertia, which keeps the address it starts on and writes it into the
 * browser's history, what follows the # included. The landing page's entry and the
 * instrument's both call it, so the code leaves the address on every page of theirs,
 * whether the page asks for one or not. The Square and the radio have entries of their own
 * and stand in front of the door: a link is not made to them.
 *
 * A link can also be pasted over a page that is already open. The browser loads nothing
 * then, and only says that what follows the # has changed: that is heard from here on.
 */
export function takeCodeFromAddress(): void {
  if (!listening) {
    listening = true
    window.addEventListener('hashchange', takeCodeFromOpenPage)
  }

  const code = codeIn(window.location.hash)
  if (code === null) return

  carried = code
  try {
    const address = new URL(window.location.href)
    address.hash = ''
    // The whole address, not its path: a path that begins with two slashes would be read as another site's.
    window.history.replaceState(window.history.state, '', address.href)
  } catch {
    // An address the browser will not rewrite keeps its code. The page still starts.
  }

  // The code is for the page the link opened, which takes it as it is first drawn. On a page
  // that asks for none it is dropped when the browser first goes to the server for a page,
  // so a page reached later never sends it. What Inertia fetches beside the page that is
  // drawn (a page ahead of a visit, more of this one, this one again) is not that.
  const stop = router.on('start', ({ detail: { visit } }) => {
    if (visit.async || visit.prefetch) return

    carried = null
    stop()
  })
}

/**
 * A link pasted over a page that is open. Inertia has heard of the new address already and
 * is writing it into the browser's history, so it is Inertia that is told the address is the
 * page's own again: a bare `history.replaceState` would be written over. The code goes to
 * the page if it asks for one, and nowhere if it does not.
 */
function takeCodeFromOpenPage(): void {
  const code = codeIn(window.location.hash)
  if (code === null) return

  // One slash at the head of the path: Inertia would read two as another site's address.
  const path = window.location.pathname.replace(/^\/{2,}/, '/')
  router.replace({ url: path + window.location.search, preserveState: true, preserveScroll: true })
  asking?.(code)
}

/** What a page that asks for the code says of itself to have a link's code given for it. */
interface AsksForCode {
  /** Puts the code in the page's field. */
  fill: (code: string) => void
  /** What the page's form says of itself with a code, if anything. */
  from?: string
  /** The server refused the link's code: the page is still here, and the visitor has the field to correct. */
  refused?: () => void
}

/**
 * For a page that asks for the code. Where the address carried one, it is put in the page's
 * field and sent, once, as the page's own form sends it: the visitor is let in without
 * typing or pressing anything, and a code that is wrong comes back to the field with what
 * the server said (in the page's `errors.password`). True while the code is on its way.
 *
 * It is sent with `link`, which the form never says: the server counts those tries apart
 * from the ones a visitor types, since another site can have this one made (its link opens
 * this page) and must not spend those.
 */
export function useCarriedCode(page: AsksForCode): boolean {
  const [sending, setSending] = useState(false)
  // The page as it was last drawn: a link pasted later is given to that one, not to the first.
  const drawn = useRef(page)
  useEffect(() => {
    drawn.current = page
  })

  useEffect(() => {
    const give = (code: string) => {
      const { fill, from } = drawn.current
      fill(code)
      setSending(true)
      router.post(
        CODE_PATH,
        { password: code, link: true, ...(from ? { from } : {}) },
        { preserveScroll: true, onError: () => drawn.current.refused?.(), onFinish: () => setSending(false) },
      )
    }

    const code = carried
    carried = null
    if (code !== null) give(code)

    asking = give
    return () => {
      if (asking === give) asking = null
    }
  }, [])

  return sending
}
