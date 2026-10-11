import type { Stage } from '@/player/stage'

import type { LivePiece, LivePieces } from './live'
import type { Stand } from './mix'
import type { RadioPiece } from './piece'
import type { Sound } from './radio'

/**
 * How long a piece played live takes to go quiet at a pause, and to come back at a play, in
 * seconds: a pause that is heard as one, and no click.
 */
export const HUSH_SECONDS = 0.2

/** What a play is refused with when another piece took its place, as an audio element says it. */
const overtaken = () => new DOMException('Another piece took its place.', 'AbortError')

/** A twentieth of a second of silence, as a WAV file in an address: 400 frames, one channel, 8 bits, 8 kHz. */
function silence(): string {
  const frames = 400
  const bytes = new Uint8Array(44 + frames).fill(128)
  const view = new DataView(bytes.buffer)
  const write = (at: number, text: string) => {
    for (let letter = 0; letter < text.length; letter += 1) bytes[at + letter] = text.charCodeAt(letter)
  }
  write(0, 'RIFF')
  view.setUint32(4, 36 + frames, true)
  write(8, 'WAVEfmt ')
  view.setUint32(16, 16, true)
  view.setUint16(20, 1, true)
  view.setUint16(22, 1, true)
  view.setUint32(24, 8000, true)
  view.setUint32(28, 8000, true)
  view.setUint16(32, 1, true)
  view.setUint16(34, 8, true)
  write(36, 'data')
  view.setUint32(40, frames, true)
  return `data:audio/wav;base64,${btoa(String.fromCharCode(...bytes))}`
}

/**
 * One of the radio's two decks, as the page has it: an audio element, which plays a
 * piece's audio, and the same deck playing a playable piece live in the element's place
 * (live.ts). To the radio it is one thing either way (`Sound`, radio.ts), and says what an
 * element says: that it plays, where it stands, that it has ended, that it cannot be played.
 *
 * A piece played live has no file and no end. Where it stands is how long it has sounded,
 * by the audio clock. It says so on each of its beats, which the engine keeps by a clock
 * that goes on in a tab nobody is looking at, as an element's own word does. A pause stops
 * it, and a play after that begins it again from its start: it is made anew as it plays,
 * and has no place to go on from. A piece that is stopped lets what was sounding ring
 * out, which its echoes and reverbs do for seconds. A pause is to be quiet as a file's is,
 * so the deck takes the piece's own level down at a pause, and brings it back at a play.
 *
 * A browser may let an element play by itself only once it has played in a press. The
 * radio starts both elements in its first press with the files they are to play. A deck
 * that has no file to play then, since it plays a piece live or waits for one, plays a
 * moment of silence in that press in its place (`pressed`), so a file can follow later.
 *
 * `at` is which of the mix's two levels the deck sounds through.
 */
export function createDeck(element: HTMLAudioElement, at: number, pieces: LivePieces, stand: Stand): Sound {
  /** The deck plays a piece live, from when it is handed one until it is handed a file. */
  let playsLive = false
  /** The element holds the moment of silence it played in a press, and no file of the radio's. */
  let silent = false
  let held: LivePiece | null = null
  /** The piece's stage, once it is open. */
  let stage: Stage | null = null
  /** It is to sound: play was asked for, and pause has not been since. */
  let wanted = false
  /** A play that waits for the piece to be open and to sound. */
  let asked: { resolve: () => void; reject: (refusal: unknown) => void } | null = null
  /** When it began to sound, on the audio clock, and how long it had sounded before that. */
  let since: number | null = null
  let before = 0
  /** It came to an end by itself: a piece whose loop is off plays through once. */
  let over = false
  /** The piece that is being started: a second play of it in that time waits on the first. */
  let starting: LivePiece | null = null
  /** How many times it was paused. */
  let pauses = 0
  /** Where the piece's own level was last sent, from where, and when: a browser does not always say where a level stands on its way. */
  let sent = { from: 1, to: 1, at: 0 }
  let leave: (() => void)[] = []
  const hearing = new Map<string, Map<() => void, () => void>>()

  const now = () => stand.context()?.currentTime ?? 0

  function tell(type: string) {
    for (const heard of [...(hearing.get(type)?.keys() ?? [])]) heard()
  }

  function refuse() {
    asked?.reject(overtaken())
    asked = null
  }

  /** The piece cannot be played. The play that waited for it is no news: the radio is told as an element tells it. */
  function fail() {
    refuse()
    wanted = false
    tell('error')
  }

  /** Moves the piece's own level, under the deck's, which is the radio's to move. */
  function level(to: number) {
    const gain = held?.output.gain
    if (!gain) return
    const at = now()
    const part = Math.min(Math.max((at - sent.at) / HUSH_SECONDS, 0), 1)
    const from = sent.from + (sent.to - sent.from) * part
    gain.cancelScheduledValues(at)
    gain.setValueAtTime(from, at)
    gain.linearRampToValueAtTime(to, at + HUSH_SECONDS)
    sent = { from, to, at }
  }

  /** Stops counting, stops the piece where it plays, and takes what rings on after it down. */
  function hold() {
    if (since !== null) before += Math.max(0, now() - since)
    since = null
    pauses += 1
    if (stage?.state.playing) void stage.stop()
    level(0)
  }

  /** Lets go of the piece that was played live, and closes it. */
  function drop() {
    const live = held
    refuse()
    for (const stop of leave.splice(0)) stop()
    held = null
    stage = null
    wanted = false
    since = null
    live?.close()
  }

  /** Starts the piece that is open, from its start, and says so once it plays. */
  async function sound() {
    const live = held
    const opened = stage
    if (!live || !opened || starting === live) return
    starting = live
    const paused = pauses
    await opened.play().finally(() => {
      if (starting === live) starting = null
    })
    if (held !== live) return
    // Paused while it was starting.
    if (!wanted) return void opened.stop()
    // Paused and played again in that time: the pause may have stopped it, and it is started anew.
    if (!opened.state.playing && pauses !== paused) return sound()
    if (!opened.state.playing) return fail()
    over = false
    since = now()
    asked?.resolve()
    asked = null
    tell('playing')
  }

  function listen(opened: Stage) {
    leave = [
      opened.subscribe(() => {
        // It was sounding and no longer plays, and nobody here stopped it: it has played through.
        if (stage !== opened || since === null || opened.state.playing) return
        before += Math.max(0, now() - since)
        since = null
        wanted = false
        over = true
        tell('ended')
      }),
      opened.onBeat(() => {
        if (stage === opened && since !== null) tell('timeupdate')
      }),
    ]
  }

  return {
    get src() {
      return playsLive || silent ? '' : element.src
    },
    set src(source: string) {
      drop()
      playsLive = false
      silent = false
      element.src = source
    },

    get preload() {
      return element.preload
    },
    set preload(preload: string) {
      element.preload = preload as HTMLMediaElement['preload']
    },

    get currentTime() {
      if (!playsLive) return element.currentTime
      return before + (since === null ? 0 : Math.max(0, now() - since))
    },
    set currentTime(seconds: number) {
      if (!playsLive) {
        element.currentTime = seconds
        return
      }
      before = seconds
      if (since !== null) since = now()
    },

    get duration() {
      return playsLive ? Infinity : element.duration
    },

    get ended() {
      return playsLive ? over : element.ended
    },

    open(piece: RadioPiece) {
      drop()
      playsLive = true
      silent = false
      // The element lets go of its file: nothing of it is fetched or heard under the piece.
      element.pause()
      element.removeAttribute('src')
      element.load()
      before = 0
      over = false
      // A piece is opened with its level up.
      sent = { from: 1, to: 1, at: 0 }
      const live = pieces.claim(piece)
      held = live
      if (!live) return
      const into = stand.input(at)
      if (into) live.output.connect(into)
      live.stage.then(
        (opened) => {
          if (held !== live) return
          stage = opened
          listen(opened)
          if (wanted) void sound()
        },
        () => {
          if (held === live) fail()
        },
      )
    },

    letGo() {
      if (playsLive) drop()
    },

    pressed() {
      // Only where the element has no file of the radio's to play: one it holds is played by the radio itself.
      if (!playsLive && !silent && element.getAttribute('src')) return
      silent = true
      element.src = silence()
      void element.play().then(
        () => {
          if (silent || playsLive) element.pause()
        },
        () => {},
      )
    },

    play() {
      if (!playsLive) return element.play()
      if (!held) {
        // Nothing can be played live here. Said after the radio has done what it was doing.
        queueMicrotask(() => {
          if (playsLive && !held) tell('error')
        })
        return Promise.reject(overtaken())
      }
      refuse()
      wanted = true
      level(1)
      if (since !== null) return Promise.resolve()
      return new Promise<void>((resolve, reject) => {
        asked = { resolve, reject }
        if (stage) void sound()
      })
    },

    pause() {
      if (!playsLive) return element.pause()
      wanted = false
      refuse()
      hold()
    },

    // The element's own word is passed on only while the deck plays a file: one that was
    // just emptied for a piece played live still says that it paused, and the moment of
    // silence is nothing the radio handed over.
    addEventListener(type, heard) {
      const passed = () => {
        if (!playsLive && !silent) heard()
      }
      const of = hearing.get(type) ?? new Map<() => void, () => void>()
      hearing.set(type, of)
      of.set(heard, passed)
      element.addEventListener(type, passed)
    },
    removeEventListener(type, heard) {
      const passed = hearing.get(type)?.get(heard)
      if (!passed) return
      hearing.get(type)?.delete(heard)
      element.removeEventListener(type, passed)
    },
  }
}
