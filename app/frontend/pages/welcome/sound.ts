/**
 * The page's sound: a piece going round, or one phrase played once. It is the Web Audio API
 * and nothing of the instrument's engine: the files were rendered by the engine beforehand.
 * Nothing here runs until a visitor presses something, since a browser gives a page sound
 * only after a press, and no file is fetched before it is asked for.
 *
 * One thing sounds at a time. Starting another fades out what was sounding and tells it so.
 */

export interface Sounding {
  /** Seconds since it began to sound. Negative for the moment before it does. */
  at(): number
  stop(): void
}

let context: AudioContext | undefined
const decoded = new Map<string, Promise<AudioBuffer>>()
/** What sounds now, and how to end it. */
let current: { end: () => void } | undefined
/** Counts what was asked for, so a file that arrives after another was asked for stays silent. */
let asked = 0

function audio(): AudioContext {
  if (!context) {
    const Context = window.AudioContext ?? (window as unknown as { webkitAudioContext: typeof AudioContext }).webkitAudioContext
    context = new Context()
  }
  if (context.state === 'suspended') void context.resume()
  return context
}

function buffer(url: string): Promise<AudioBuffer> {
  let found = decoded.get(url)
  if (!found) {
    const into = audio()
    found = fetch(url)
      .then((answer) => {
        if (!answer.ok) throw new Error(`${url}: ${answer.status}`)
        return answer.arrayBuffer()
      })
      // The older form, with two functions: every browser that has Web Audio takes it.
      .then((bytes) => new Promise<AudioBuffer>((done, failed) => void into.decodeAudioData(bytes, done, failed)))
    found.catch(() => decoded.delete(url))
    decoded.set(url, found)
  }
  return found
}

/** Ends what sounds now, if anything does. */
export function hush(): void {
  asked += 1
  current?.end()
}

/**
 * A turn for something that sounds by other means than these: the town, which is a page of
 * its own in a frame. What was sounding ends, and `end` is called when anything else starts.
 * The function it returns gives the turn back, for when the thing has ended by itself.
 */
export function takeTurn(end: () => void): () => void {
  hush()
  const mine = {
    end: () => {
      if (current === mine) current = undefined
      end()
    },
  }
  current = mine
  return () => {
    if (current === mine) current = undefined
  }
}

/**
 * What every way of sounding shares: an output that fades when it ends, one ending however
 * it comes about (a stop, another sound starting, the file running out), and the telling.
 */
function sounding(into: AudioContext, startsAt: number, onEnd: () => void) {
  const out = into.createGain()
  out.connect(into.destination)
  let ended = false
  const cleanups: (() => void)[] = []
  const end = () => {
    if (ended) return
    ended = true
    if (current === mine) current = undefined
    out.gain.setTargetAtTime(0, into.currentTime, 0.04)
    setTimeout(() => out.disconnect(), 400)
    for (const cleanup of cleanups) cleanup()
    onEnd()
  }
  const mine = { end }
  current?.end()
  current = mine
  const handle: Sounding = { at: () => into.currentTime - startsAt, stop: end }
  return { out, handle, end, isEnded: () => ended, onCleanup: (cleanup: () => void) => cleanups.push(cleanup) }
}

/**
 * Plays a file round and round. The file is `seconds` long and `overlap` more: each pass
 * starts `seconds` after the last and fades in across the overlap while the last fades out.
 * The two are the same sound there, so the sum is that sound, whole, and no seam is heard.
 * Resolves once it sounds, or to nothing when something else was asked for meanwhile.
 */
export async function playRound(url: string, seconds: number, overlap: number, onEnd: () => void): Promise<Sounding | undefined> {
  hush()
  const mine = asked
  const into = audio()
  const sound = await buffer(url)
  if (mine !== asked) return undefined

  const startsAt = into.currentTime + 0.06
  const { out, handle, isEnded, onCleanup } = sounding(into, startsAt, onEnd)
  let pass = 0
  let timer: ReturnType<typeof setTimeout> | undefined
  onCleanup(() => clearTimeout(timer))

  const next = () => {
    if (isEnded()) return
    const at = startsAt + pass * seconds
    const source = into.createBufferSource()
    source.buffer = sound
    const level = into.createGain()
    if (pass === 0) {
      level.gain.setValueAtTime(1, at)
    } else {
      level.gain.setValueAtTime(0, at)
      level.gain.linearRampToValueAtTime(1, at + overlap)
    }
    level.gain.setValueAtTime(1, at + seconds)
    level.gain.linearRampToValueAtTime(0, at + seconds + overlap)
    source.connect(level).connect(out)
    source.start(at)
    source.stop(at + seconds + overlap + 0.1)
    pass += 1
    // The next pass is put in place well before it is due: a tab in the background runs its timers late.
    timer = setTimeout(next, Math.max(0, startsAt + pass * seconds - into.currentTime - 10) * 1000)
  }
  next()
  return handle
}

/** Plays a file once, and says when it has ended. Resolves as playRound does. */
export async function playOnce(url: string, onEnd: () => void): Promise<Sounding | undefined> {
  hush()
  const mine = asked
  const into = audio()
  const sound = await buffer(url)
  if (mine !== asked) return undefined

  const startsAt = into.currentTime + 0.03
  const { out, handle, end } = sounding(into, startsAt, onEnd)
  const source = into.createBufferSource()
  source.buffer = sound
  source.connect(out)
  source.onended = end
  source.start(startsAt)
  return handle
}
