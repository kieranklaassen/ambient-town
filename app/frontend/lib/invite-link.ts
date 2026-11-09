/**
 * An invite link from the days the site asked for an early access code: an address of the
 * site with the code after a #, as `https://ambient.town/#code=the-code`. The site asks for
 * no code now, so the link simply opens the page it names. What it carried is taken out of
 * the address bar all the same, so the browser keeps no copy of it in its history and a
 * visitor who copies the address passes none on.
 *
 * Inertia keeps the address it starts on and writes it into the browser's history, so each
 * entry that starts Inertia calls this first.
 */
const CARRIES = '#code='

export function dropCodeFromAddress(): void {
  if (!window.location.hash.startsWith(CARRIES)) return

  try {
    const address = new URL(window.location.href)
    address.hash = ''
    // The whole address, not its path: a path that begins with two slashes would be read as another site's.
    window.history.replaceState(window.history.state, '', address.href)
  } catch {
    // An address the browser will not rewrite keeps what it carried. The page still starts.
  }
}
