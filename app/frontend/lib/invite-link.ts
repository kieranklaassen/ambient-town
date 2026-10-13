import { router } from '@inertiajs/react'
import { useEffect, useState } from 'react'

/**
 * An invite link: an address of the site that ends in the early access code after a #, as
 * `https://ambient.town/#code=the-code`. What follows a # is sent to no server, so the code
 * is in no log on its way, as it would be in a query. The page reads it here, in the
 * browser, takes it out of the address bar, and gives it for the visitor.
 *
 * The code is written as `encodeURIComponent` writes it: a space as `%20`, and so on. The
 * link is the code: whoever has it is let in, until the code is changed.
 */
const CARRIES = '#code='

/** Where the code is sent, as the pages that ask for it send it (EarlyAccessesController). */
const CODE_PATH = '/early-access'

/** The code this browser's address carried when the page was opened, until a page that asks for one takes it. */
let carried: string | null = null

/** The code in what follows an address's #, or null where that carries none. `#code` alone is the landing page's field. */
export function codeIn(fragment: string): string | null {
  if (!fragment.startsWith(CARRIES)) return null

  const written = fragment.slice(CARRIES.length)
  if (!written) return null
  try {
    return decodeURIComponent(written)
  } catch {
    // A % that begins no escape: the code is taken as it was written.
    return written
  }
}

/**
 * Reads the code off the address and takes it out of the address bar. An entry calls this
 * before it starts Inertia, which keeps the address it starts on and writes it into the
 * browser's history, what follows the # included. The landing page's entry and the
 * instrument's both call it, so it is taken out on every page of theirs: one that asks for
 * no code, as the instrument of a browser already let in, would otherwise show it in its
 * address bar for as long as it is open. The Square and the radio have entries of their
 * own and are in front of the door: a link is not made to them.
 */
export function takeCodeFromAddress(): void {
  const code = codeIn(window.location.hash)
  if (code === null) return

  carried = code
  window.history.replaceState(window.history.state, '', window.location.pathname + window.location.search)

  // The code is for the page the link opened, which takes it as it is first drawn. On a page
  // that asks for none it is dropped when the browser first asks the server for another, so
  // a page reached later never sends it.
  router.once('start', () => {
    carried = null
  })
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
export function useCarriedCode({ fill, from, refused }: AsksForCode): boolean {
  const [sending, setSending] = useState(false)

  useEffect(() => {
    const code = carried
    if (code === null) return

    carried = null
    fill(code)
    setSending(true)
    router.post(
      CODE_PATH,
      { password: code, link: true, ...(from ? { from } : {}) },
      { preserveScroll: true, onError: () => refused?.(), onFinish: () => setSending(false) },
    )
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [])

  return sending
}
