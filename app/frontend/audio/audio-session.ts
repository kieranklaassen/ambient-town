/**
 * What the page tells the system its sound is. On an iPhone or an iPad a
 * page's sound is "ambient" unless it says otherwise: the ring switch on
 * silent mutes it, and other apps' sound goes on over it. This is an
 * instrument, so it asks for "playback", which sounds whatever the switch
 * says, like a music app.
 *
 * `navigator.audioSession` is Safari's (16.4 and later); other browsers have
 * none and need none.
 */
interface AudioSessionLike {
  type: string
}

/** Asks for the playback session where the browser has one. True when it was set. */
export function preferPlaybackSession(
  nav: { audioSession?: AudioSessionLike } | null = typeof navigator === 'undefined'
    ? null
    : (navigator as Navigator & { audioSession?: AudioSessionLike }),
): boolean {
  try {
    const session = nav?.audioSession
    if (!session) return false
    session.type = 'playback'
    return session.type === 'playback'
  } catch {
    // A browser that has the session and refuses the type: the sound stays ambient.
    return false
  }
}
