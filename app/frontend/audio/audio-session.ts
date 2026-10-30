/**
 * What the page tells the system its sound is. On an iPhone or an iPad a
 * page's sound is "ambient" unless it says otherwise: the ring switch on
 * silent mutes it, and other apps' sound goes on over it. This is an
 * instrument, so it asks for "playback", which sounds whatever the switch
 * says, like a music app.
 *
 * A playback session has no microphone: Safari refuses `getUserMedia` under
 * it (an `InvalidStateError`, which is no refusal the person can do anything
 * about). So for as long as a microphone is asked for or open the session is
 * "play-and-record", which sounds whatever the switch says too, and it goes
 * back to what it was once the last microphone is closed (`openMicrophone`,
 * `closeMicrophone`).
 *
 * `navigator.audioSession` is Safari's (16.4 and later); other browsers have
 * none and need none.
 */
interface AudioSessionLike {
  type: string
}

type SessionHost = { audioSession?: AudioSessionLike } | null

const PLAYBACK = 'playback'
const RECORDING = 'play-and-record'
/** Safari picks the session itself, from what the page plays and captures. */
const AUTO = 'auto'

function browser(): SessionHost {
  return typeof navigator === 'undefined' ? null : (navigator as Navigator & { audioSession?: AudioSessionLike })
}

/** Sets the session's type where the browser has one. True when it took it. */
function ask(nav: SessionHost, type: string): boolean {
  try {
    const session = nav?.audioSession
    if (!session) return false
    session.type = type
    return session.type === type
  } catch {
    // A browser that has the session and refuses the type: the sound stays as it is.
    return false
  }
}

/** The microphones that are asked for or open: an ask in flight, or the stream it gave. */
const captures = new Set<object>()
/**
 * What the session goes back to once none is: what it was before the first,
 * or playback where that was asked for since. Null while there is nothing to
 * put back.
 */
let resting: string | null = null

/** An ask is open until the browser answers it; a stream for as long as one of its tracks is live, whoever stops them. */
function open(capture: object): boolean {
  const tracks = (capture as Partial<MediaStream>).getTracks?.()
  return tracks === undefined || tracks.some((track) => track.readyState === 'live')
}

function capturing(): boolean {
  for (const capture of captures) if (!open(capture)) captures.delete(capture)
  return captures.size > 0
}

/** The session's type as it stands; null where the browser has none, or does not say. */
function typeOf(nav: SessionHost): string | null {
  try {
    return nav?.audioSession?.type ?? null
  } catch {
    return null
  }
}

function hold(capture: object, nav: SessionHost): void {
  // What is still to be put back stands: a microphone that ended by itself left the recording session behind.
  resting ??= typeOf(nav)
  captures.add(capture)
  ask(nav, RECORDING)
}

function release(capture: object, nav: SessionHost): void {
  if (!captures.delete(capture) || capturing()) return
  const back = resting
  resting = null
  if (back !== null) ask(nav, back)
}

/**
 * Asks for the playback session where the browser has one. True when it was
 * set. While a microphone is open the session stays the recording one, and
 * becomes playback when the microphone closes.
 */
export function preferPlaybackSession(nav: SessionHost = browser()): boolean {
  if (capturing()) {
    resting = PLAYBACK
    return false
  }
  resting = null
  return ask(nav, PLAYBACK)
}

/** Safari's own way of saying the session it was given cannot record. */
function sessionRefused(error: unknown, nav: SessionHost): boolean {
  const name = error instanceof Error || error instanceof DOMException ? error.name : ''
  return name === 'InvalidStateError' && typeOf(nav) !== null
}

/**
 * Asks the browser for a microphone, under a session that can record. The
 * stream is let go of with `closeMicrophone`, which puts the session back.
 * Rejects as `getUserMedia` does.
 */
export async function openMicrophone(
  constraints: MediaStreamConstraints,
  media: Pick<MediaDevices, 'getUserMedia'> = navigator.mediaDevices,
  nav: SessionHost = browser(),
): Promise<MediaStream> {
  const asking = {}
  hold(asking, nav)
  try {
    let stream: MediaStream
    try {
      stream = await media.getUserMedia(constraints)
    } catch (error) {
      // Refused for the session's sake all the same: left to Safari, the session follows the microphone.
      if (!sessionRefused(error, nav) || !ask(nav, AUTO)) throw error
      stream = await media.getUserMedia(constraints)
    }
    captures.add(stream)
    return stream
  } finally {
    release(asking, nav)
  }
}

/** Stops a microphone's tracks; the session goes back to what it was once no microphone is left open. */
export function closeMicrophone(stream: MediaStream, nav: SessionHost = browser()): void {
  for (const track of stream.getTracks()) track.stop()
  release(stream, nav)
}
